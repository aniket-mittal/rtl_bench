#!/usr/bin/env python3
"""Multi-bug repair tasks on large designs (CPUs, crypto cores, bus peripherals).

Unlike generated/ tasks, the reference is the ORIGINAL upstream design and the starter is that design with
2-4 independent bugs injected, spread over its modules and files. The agent sees every design file (all of them
editable, so the edited files are no giveaway), a functional spec of the design, and how many bugs there are.

Pipeline (every stage is cached under taskgen/build/large-repair/_work/<design>/; delete a file to redo it):

  1. prepare  The design's files are read from sources/ or from a bare clone in ~/.cache/rtl_bench_repos
              (git show at a pinned commit; SystemVerilog goes through sv2v, one Verilog file per module, as in
              convert_rtlbenchls_task3.py). Files that define no module reachable from the top are dropped. The top
              must elaborate in Yosys and compile in iverilog -g2012; the interface comes from Yosys.
  2. bugs     Claude (Sonnet, headless `claude -p`, no tools) proposes realistic, subtle bugs as exact search/replace
              edits on the task's files, a few files per call so they spread over the design.
  3. screen   Each bug alone: the edited design must compile in iverilog, elaborate in Yosys, and make the hidden
              random testbench (export_tasks.hidden_tb, 5000 cycles) mismatch the reference on SCREEN_SEEDS seeds.
              Bugs the testbench cannot see are dropped.
  4. spec     Claude writes a functional spec of the design from the reference code (interface, registers,
              protocol, timing). It never sees the bugs.
  5. tasks    Bug sets of 2-4 non-overlapping bugs, in different files (or modules) where possible. For each set:
              starter compiles and elaborates; every bug alone fails the task's own hidden testbench (its exact
              seed); the combined starter fails it; the public tests (64 cycles, more for designs that need it)
              must catch at least one bug. The spec gets a "Bugs" section: how many, and which outputs mismatch on
              the public tests. Written to taskgen/build/large-repair/<design>__<n>bugs_<k>.json (FORMAT.md).

Then export with:  python3 export_tasks.py --out ../../tasks --jobs 6 ../build/large-repair   (group `large/`)

  python3 convert_large_repair.py [--designs picorv32 aes ...] [--jobs 6] [--stage prepare|bugs|screen|spec|tasks]
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
import rtltask as rt  # noqa: E402
import grade as gr  # noqa: E402
import export_tasks as ex  # noqa: E402

SOURCES = REPO / "sources"
CACHE = Path.home() / ".cache" / "rtl_bench_repos"
OUT = REPO / "taskgen" / "build" / "large-repair"
WORK = OUT / "_work"
CLAUDE = os.environ.get("CLAUDE_BIN", str(Path.home() / ".local/bin/claude"))
SV2V = os.environ.get("SV2V", "sv2v")

SUITE = "large-repair"
LIMITS = {"max_agent_steps": 150, "wall_time_s": 5400, "tool_timeout_s": 300}
FORMAL = {"method": "yosys_sat_tempinduct", "max_steps": 60, "timeout_s": 120, "accept_bounded": True}
HIDDEN_CYCLES = ex.HIDDEN_CYCLES          # 5000, what export_tasks writes into hidden_tb.v
SCREEN_SEEDS = (11, 12345)
PUBLIC_CYCLE_STEPS = (64, 256, 1024)      # public tests grow until they catch at least one bug of the starter
TOOL_TIMEOUT = 300

# name -> how to get it. `src`: folder in sources/ (files relative to it), or `repo` + `commit` (bare clone in
# CACHE; `extra` = [(repo, commit, [paths])] for files from other repos). `sv2v`: convert with sv2v.
# `incdirs`: include directories (repo paths) for sv2v. `defines`: sv2v -D. `include_only`: files only `include`d.
DESIGNS = {
    "picorv32": dict(src="picorv32", files=["picorv32.v"], top="picorv32",
                     upstream="https://github.com/YosysHQ/picorv32", commit="ef203c2", license="ISC",
                     what="PicoRV32, a size-optimized RISC-V RV32I CPU (default parameters) with a native "
                          "valid/ready memory interface"),
    "serv": dict(src="serv", files=["serv_rf_top.v", "serv_top.v", "serv_rf_ram_if.v", "serv_rf_ram.v",
                                    "serv_rf_if.v", "serv_state.v", "serv_decode.v", "serv_immdec.v",
                                    "serv_bufreg.v", "serv_bufreg2.v", "serv_ctrl.v", "serv_alu.v",
                                    "serv_mem_if.v", "serv_csr.v", "serv_aligner.v", "serv_compdec.v",
                                    "serv_debug.v"],
                 top="serv_rf_top", upstream="https://github.com/olofk/serv", commit="f200eb2", license="ISC",
                 what="SERV, a bit-serial RISC-V RV32I CPU, with its SRAM-based register file"),
    "aes": dict(src="secworks-aes", files=["aes_core.v", "aes_key_mem.v", "aes_encipher_block.v",
                                           "aes_decipher_block.v", "aes_sbox.v", "aes_inv_sbox.v"],
                top="aes_core", upstream="https://github.com/secworks/aes", commit="80dc471", license="BSD-2-Clause",
                what="AES-128/256 block cipher core (encryption and decryption, iterative, with key expansion)"),
    "sha256": dict(src="secworks-sha256", files=["sha256_core.v", "sha256_w_mem.v", "sha256_k_constants.v"],
                   top="sha256_core", upstream="https://github.com/secworks/sha256", commit="837c5cc",
                   license="BSD-2-Clause", what="SHA-224/SHA-256 hash core (iterative, one round per cycle)"),
    "i2c-master": dict(src="verilog-i2c", files=["i2c_master_axil.v", "i2c_master.v", "axis_fifo.v"],
                       top="i2c_master_axil", upstream="https://github.com/alexforencich/verilog-i2c",
                       commit="a65be40", license="MIT",
                       what="I2C master with an AXI4-Lite register interface and command/data FIFOs"),
    "i2c-slave": dict(src="verilog-i2c", files=["i2c_slave_axil_master.v", "i2c_slave.v"],
                      top="i2c_slave_axil_master", upstream="https://github.com/alexforencich/verilog-i2c",
                      commit="a65be40", license="MIT",
                      what="I2C slave that bridges I2C reads and writes to an AXI4-Lite master interface"),
    "uart": dict(src="verilog-uart", files=["uart.v", "uart_tx.v", "uart_rx.v"], top="uart",
                 upstream="https://github.com/alexforencich/verilog-uart", commit="1b867e5", license="MIT",
                 what="UART transmitter and receiver with AXI4-Stream interfaces and a runtime prescaler"),
    "ibex": dict(repo="lowRISC__ibex", commit="3d524f19ee8e464b3fb0e29c77dc9ff45934815a", top="ibex_core",
                 upstream="https://github.com/lowRISC/ibex", license="Apache-2.0", license_file="LICENSE",
                 sv2v=True,
                 files=["rtl/ibex_pkg.sv", "rtl/ibex_alu.sv", "rtl/ibex_compressed_decoder.sv",
                        "rtl/ibex_controller.sv", "rtl/ibex_counter.sv", "rtl/ibex_cs_registers.sv",
                        "rtl/ibex_csr.sv", "rtl/ibex_decoder.sv", "rtl/ibex_ex_block.sv", "rtl/ibex_id_stage.sv",
                        "rtl/ibex_if_stage.sv", "rtl/ibex_load_store_unit.sv", "rtl/ibex_multdiv_slow.sv",
                        "rtl/ibex_multdiv_fast.sv", "rtl/ibex_prefetch_buffer.sv", "rtl/ibex_fetch_fifo.sv",
                        "rtl/ibex_wb_stage.sv", "rtl/ibex_pmp.sv", "rtl/ibex_branch_predict.sv",
                        "rtl/ibex_dummy_instr.sv", "rtl/ibex_core.sv",
                        "vendor/lowrisc_ip/ip/prim_generic/rtl/prim_buf.sv",
                        "vendor/lowrisc_ip/ip/prim_generic/rtl/prim_flop.sv",
                        "vendor/lowrisc_ip/ip/prim/rtl/prim_secded_inv_39_32_enc.sv",
                        "vendor/lowrisc_ip/ip/prim/rtl/prim_secded_inv_39_32_dec.sv",
                        "vendor/lowrisc_ip/ip/prim/rtl/prim_secded_inv_64_57_enc.sv",
                        "vendor/lowrisc_ip/ip/prim/rtl/prim_secded_inv_64_57_dec.sv"],
                 glob_files=["rtl/ibex_cheriot*.sv", "rtl/ibex_trvk.sv"],
                 incdirs=["vendor/lowrisc_ip/ip/prim/rtl", "vendor/lowrisc_ip/dv/sv/dv_utils", "rtl"],
                 defines=["SYNTHESIS"],
                 what="Ibex, a 2-stage in-order RISC-V RV32IMC CPU core (default parameters; register file and "
                      "memories are outside the core)"),
    "cv32e40p": dict(repo="openhwgroup__cv32e40p", commit="b353438ff469c030c89f6804f3b24a2852880e8b",
                     top="cv32e40p_core", upstream="https://github.com/openhwgroup/cv32e40p",
                     license="SHL-0.51", license_file="LICENSE", sv2v=True,
                     files=["rtl/include/cv32e40p_apu_core_pkg.sv", "rtl/include/cv32e40p_fpu_pkg.sv",
                            "rtl/include/cv32e40p_pkg.sv", "rtl/cv32e40p_if_stage.sv",
                            "rtl/cv32e40p_cs_registers.sv", "rtl/cv32e40p_register_file_ff.sv",
                            "rtl/cv32e40p_load_store_unit.sv", "rtl/cv32e40p_id_stage.sv", "rtl/cv32e40p_aligner.sv",
                            "rtl/cv32e40p_decoder.sv", "rtl/cv32e40p_compressed_decoder.sv", "rtl/cv32e40p_fifo.sv",
                            "rtl/cv32e40p_prefetch_buffer.sv", "rtl/cv32e40p_hwloop_regs.sv", "rtl/cv32e40p_mult.sv",
                            "rtl/cv32e40p_int_controller.sv", "rtl/cv32e40p_ex_stage.sv", "rtl/cv32e40p_alu_div.sv",
                            "rtl/cv32e40p_alu.sv", "rtl/cv32e40p_ff_one.sv", "rtl/cv32e40p_popcnt.sv",
                            "rtl/cv32e40p_apu_disp.sv", "rtl/cv32e40p_controller.sv", "rtl/cv32e40p_obi_interface.sv",
                            "rtl/cv32e40p_prefetch_controller.sv", "rtl/cv32e40p_sleep_unit.sv",
                            "rtl/cv32e40p_core.sv", "bhv/cv32e40p_sim_clock_gate.sv"],
                     incdirs=["rtl/include"], defines=["SYNTHESIS"],
                     what="CV32E40P (RI5CY), a 4-stage in-order RISC-V RV32IMC CPU core (default parameters: no "
                          "FPU, no PULP extensions)"),
    "mor1kx": dict(repo="openrisc__mor1kx", commit="f46074a88576e1d7e2fc6cfae14a664dc593a2d8", top="mor1kx",
                   upstream="https://github.com/openrisc/mor1kx", license="CERN-OHL-W-2.0", license_file="LICENSE",
                   glob_files=["rtl/verilog/*.v", "rtl/verilog/*.vh"], include_only=["rtl/verilog/mor1kx-defines.v",
                                                                "rtl/verilog/mor1kx-sprs.v"],
                   what="mor1kx, an OpenRISC 1000 CPU (Cappuccino 6-stage pipeline, default parameters) with "
                        "Wishbone instruction and data buses"),
    "fpnew-fma": dict(repo="openhwgroup__cvfpu", commit="532f0f88b45758ae4d39abd58b1489a4ce6f2812",
                      top="fpnew_fma", upstream="https://github.com/openhwgroup/cvfpu",
                      license="SHL-0.51 / Apache-2.0", license_file="README.license.md", sv2v=True,
                      files=["src/fpnew_pkg.sv", "src/fpnew_classifier.sv", "src/fpnew_rounding.sv",
                             "src/fpnew_fma.sv"],
                      extra=[("pulp-platform__common_cells", "1281545696eb3fcba50ec5b4275993476a3c710e",
                              ["src/cf_math_pkg.sv", "src/lzc.sv"], ["include"])],
                      what="FPnew fused multiply-add unit for IEEE-754 single precision (FMADD/FNMSUB/ADD/MUL, all "
                           "rounding modes, status flags), from the CVFPU floating-point unit"),
}

MODULE_DEF_RE = re.compile(r"^\s*(?:module|macromodule)\s+([A-Za-z_][A-Za-z0-9_$]*)", re.M)


def log(*a):
    print(*a, flush=True)


def sha(text):
    return hashlib.sha256(text.encode()).hexdigest()


def run(cmd, cwd=None, timeout=TOOL_TIMEOUT, inp=None):
    try:
        p = subprocess.run(cmd, cwd=cwd, input=inp, capture_output=True, text=True, timeout=timeout)
        return p.returncode, p.stdout + p.stderr
    except subprocess.TimeoutExpired:
        return None, "timeout"


def nlines(tree):
    return sum(v.count("\n") for k, v in tree.items() if k.endswith((".v", ".sv")))


# --------------------------------------------------------------------------- 1. prepare

def git_show(repo, commit, path):
    rc, out = run(["git", "-C", str(CACHE / repo), "show", f"{commit}:{path}"], timeout=60)
    if rc != 0:
        raise RuntimeError(f"git show {repo} {commit}:{path} failed: {out[:200]}")
    return out


def git_ls(repo, commit):
    rc, out = run(["git", "-C", str(CACHE / repo), "ls-tree", "-r", "--name-only", commit], timeout=60)
    return out.split()


def used_modules(tree, top):
    """Module names Yosys keeps after `hierarchy -top` (parametrized copies mapped back to their base names)."""
    with tempfile.TemporaryDirectory(prefix="lr_hier_") as td:
        rt.write_tree(td, rt.rtl_only(tree))
        files = rt.hdl_files(td)
        sp = Path(td) / "h.ys"
        sp.write_text("%s\nhierarchy -check -top %s\nls\n" % (rt._yosys_read_cmds(td, files), top))
        rc, out = run([rt.YOSYS, "-s", str(sp)], cwd=td)
    if rc != 0:
        raise RuntimeError("yosys hierarchy failed: " + rt._error_excerpt(out or ""))
    mods = set()
    for line in out.splitlines():
        m = re.match(r"^\s+(\S+)$", line)
        if m:
            name = m.group(1)
            pm = re.match(r"^\$paramod(?:\$[0-9a-f]+)?\\([^\\]+)", name)
            mods.add(pm.group(1) if pm else name.lstrip("\\"))
    return mods


def textual_closure(tree, top):
    """Keep headers and the files whose modules are reachable from `top` by name (instantiations are looked
    up textually, so modules referenced only in generate branches that are switched off stay in: Yosys still
    wants them to exist)."""
    defs = {}
    for k, v in tree.items():
        for m in MODULE_DEF_RE.findall(v):
            defs.setdefault(m, k)
    keep, todo = set(), [defs[top]]
    while todo:
        k = todo.pop()
        if k in keep:
            continue
        keep.add(k)
        body = re.sub(r"//[^\n]*|/\*.*?\*/", " ", tree[k], flags=re.S)
        words = set(re.findall(r"[A-Za-z_][A-Za-z0-9_$]*", body))
        todo += [f for m, f in defs.items() if m in words and f not in keep]
    return {k: v for k, v in tree.items() if k in keep or not MODULE_DEF_RE.search(v)}


def sv2v_tree(files, top, incdirs, defines):
    """files: [(repo path, text)] in compile order -> {rtl/<module>.v: text}."""
    with tempfile.TemporaryDirectory(prefix="lr_sv2v_") as td:
        src = Path(td) / "in"
        paths = []
        for p, text in files:
            dst = src / p
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_text(text)
            if p.endswith((".sv", ".v")) and not p.endswith(".svh"):
                paths.append(str(dst))
        outd = Path(td) / "out"
        outd.mkdir()
        cmd = [SV2V, "--top=" + top, "-w", str(outd)]
        cmd += ["-I" + str(src / d) for d in incdirs] + ["-D" + d for d in defines] + paths
        rc, out = run(cmd, cwd=str(src))
        if rc != 0:
            raise RuntimeError("sv2v failed: " + (out or "")[:600])
        return {f"rtl/{f.name}": f.read_text() for f in sorted(outd.glob("*.v"))}


def load_files(d):
    """[(path, text)] of the design's source files, plus provenance."""
    if "src" in d:
        root = SOURCES / d["src"]
        files = [(f, (root / f).read_text()) for f in d["files"]]
        prov = {"source": f"sources/{d['src']}", "upstream": d["upstream"], "commit": d["commit"],
                "license": d["license"], "license_file": f"sources/{d['src']}/LICENSE"}
        return files, prov
    repo, commit = d["repo"], d["commit"]
    allp = git_ls(repo, commit)
    paths = list(d.get("files", []))
    for g in d.get("glob_files", []):
        rx = re.compile("^" + re.escape(g).replace(r"\*", "[^/]*") + "$")
        paths += [p for p in allp if rx.match(p) and p not in paths]
    for inc in d.get("incdirs", []):            # every header in an include dir
        paths += [p for p in allp if p.startswith(inc.rstrip("/") + "/") and p.endswith((".svh", ".vh"))
                  and p not in paths]
    if "SYNTHESIS" in d.get("defines", []) or d.get("sv2v"):
        paths += [p for p in allp if re.search(r"prim_assert[^/]*\.svh?$", p) and p not in paths]
    files = [(p, git_show(repo, commit, p)) for p in paths]
    incs = [i.rstrip("/") for i in d.get("incdirs", [])]
    k = 0
    while k < len(files):                         # `include targets, recursively, from the include dirs
        for name in re.findall(r'`include\s+"([^"]+)"', files[k][1]):
            cand = [f"{i}/{name}" for i in incs] + [str(Path(files[k][0]).parent / name)]
            hit = next((c for c in cand if c in allp), None)
            if hit and hit not in [f for f, _ in files]:
                files.append((hit, git_show(repo, commit, hit)))
        k += 1
    for erepo, ecommit, epaths, eincs in d.get("extra", []):
        eall = git_ls(erepo, ecommit)
        for inc in eincs:
            epaths = epaths + [p for p in eall if p.startswith(inc + "/") and p.endswith((".svh", ".vh"))]
        files = [(p, git_show(erepo, ecommit, p)) for p in epaths] + files
    prov = {"source": f"{d['upstream']} (bare clone ~/.cache/rtl_bench_repos/{repo})", "upstream": d["upstream"],
            "commit": commit, "license": d["license"], "license_file": d.get("license_file")}
    if d.get("extra"):
        prov["extra_sources"] = [{"repo": r, "commit": c, "files": f} for r, c, f, _ in d["extra"]]
    return files, prov


def prepare(name):
    out = WORK / name / "design.json"
    if out.exists():
        return json.loads(out.read_text())
    d = DESIGNS[name]
    files, prov = load_files(d)
    top = d["top"]
    if d.get("sv2v"):
        incdirs = list(d.get("incdirs", []))
        for _, _, _, eincs in d.get("extra", []):
            incdirs += eincs
        incdirs += sorted({str(Path(p).parent) for p, _ in files if re.search(r"prim_assert", p)})
        tree = sv2v_tree(files, top, incdirs, d.get("defines", []))
        r = run([SV2V, "--numeric-version"])[1].strip()
        prov["sv2v"] = {"version": r, "defines": d.get("defines", []),
                        "note": "SystemVerilog converted to Verilog-2005 by sv2v (one file per module); the "
                                "task files are the converted text"}
        prov["upstream_files"] = [p for p, _ in files]
    else:
        inc_only = set(d.get("include_only", []))
        tree = {}
        for p, text in files:
            base = Path(p).name
            if p in inc_only:
                tree[f"rtl/{base}h" if base.endswith(".v") else f"rtl/{base}"] = text
            else:
                tree[f"rtl/{base}"] = text
        if inc_only:   # `include "x.v"` -> the header is shipped as x.vh so it is not compiled on its own
            for k in list(tree):
                for p in inc_only:
                    b = Path(p).name
                    tree[k] = tree[k].replace(f'`include "{b}"', f'`include "{b}h"')
            prov["normalizations"] = ["include-only files renamed .v -> .vh (and their `include lines) so the "
                                      "harness does not compile them as separate units"]
    mods = used_modules(tree, top)
    tree = textual_closure(tree, top)
    ok, err = rt.yosys_elaborates(tree, top, TOOL_TIMEOUT)
    if not ok:
        raise RuntimeError("yosys: " + err)
    ok, err = iverilog_ok(tree, top)
    if not ok:
        raise RuntimeError("iverilog: " + err)
    iface = rt.derive_interface(tree, top, TOOL_TIMEOUT)
    stim = rt.gen_stimulus(iface, 256, 1)
    compiled, words, logt = rt.run_vectors(tree, iface, top, stim, TOOL_TIMEOUT)
    if not words:
        raise RuntimeError("reference simulation failed: " + (logt or "")[-300:])
    xfrac = sum(w.count("x") for w in words) / max(1, sum(len(w) for w in words))
    distinct = len(set(words))
    info = {"name": name, "top": top, "tree": tree, "interface": iface, "provenance": prov,
            "lines": nlines(tree), "modules": sorted(mods), "x_fraction": round(xfrac, 3),
            "distinct_output_words_256": distinct}
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(info, indent=1))
    return info


def iverilog_ok(tree, top):
    with tempfile.TemporaryDirectory(prefix="lr_iv_") as td:
        rt.write_tree(td, rt.rtl_only(tree))
        files = rt.hdl_files(td)
        cmd = [rt.IVERILOG, "-g2012", "-s", top, "-o", str(Path(td) / "a.vvp")]
        cmd += ["-I" + d for d in rt.include_dirs(td, files)] + [str(f) for f in files]
        rc, out = run(cmd, cwd=td)
        return rc == 0, rt._error_excerpt(out or "", iverilog=True)


# --------------------------------------------------------------------------- claude

def claude(prompt, model="sonnet", timeout=1500):
    """One headless Claude call (no tools, no session, no MCP, no settings), prompt on stdin, cwd an empty dir."""
    with tempfile.TemporaryDirectory(prefix="lr_claude_") as td:
        for _ in range(3):
            rc, out = run([CLAUDE, "-p", "--model", model, "--tools", "", "--no-session-persistence",
                           "--strict-mcp-config", "--setting-sources", ""], cwd=td, timeout=timeout, inp=prompt)
            if rc == 0 and out.strip():
                return out
    raise RuntimeError("claude call failed: " + (out or "")[-300:])


def parse_json(text):
    i, j = text.find("{"), text.rfind("}")
    return json.loads(text[i:j + 1])


def iface_text(iface):
    rows = []
    if iface.get("clock"):
        rows.append(f"  input  {iface['clock']} (clock)")
    rst = (iface.get("reset") or {}).get("name")
    for p in iface["inputs"]:
        rows.append(f"  input  [{p['width'] - 1}:0] {p['name']}" + (" (reset)" if p["name"] == rst else ""))
    for p in iface["outputs"]:
        rows.append(f"  output [{p['width'] - 1}:0] {p['name']}")
    return "\n".join(rows)


# --------------------------------------------------------------------------- 2. bugs

BUG_PROMPT = """You are building a hardware-debugging benchmark. Below are Verilog files of {what}. The top module is
`{top}`, instantiated with its DEFAULT parameters. Modules actually elaborated under the top: {mods}.

Propose {n} realistic, subtle bugs, the kind an experienced RTL designer could plausibly introduce: an off-by-one,
a wrong bit index or slice, an inverted or wrong condition, a wrong operator, swapped operands, a wrong constant or
reset value, a missing or wrong FSM transition, the wrong (but similarly named) signal used, a wrong priority, a
missing enable or clear. Prefer bugs in the core function of the design (datapath, control, protocol handling).

Hard rules:
- Each bug is ONE exact search/replace edit in ONE of the files below. `search` is copied verbatim from that file
  (same whitespace and indentation), 1 to 3 whole lines, and occurs exactly once in that file. `replace` is the
  buggy version of exactly those lines.
- Do not edit comments, port lists, module names or parameter defaults; do not add new signals, `initial` blocks or
  delays. The result must still compile in iverilog -g2012 and elaborate in Yosys.
- The bug must change behaviour visible at the outputs of `{top}` under this test: every input of `{top}` gets
  uniformly random values every clock cycle; reset is asserted for the first 2 cycles and then on about 1 cycle in 64
  at random; all outputs are compared every cycle against the correct design. So target logic that random inputs
  exercise within a few dozen cycles after reset. Code switched off by the default parameters (generate branches,
  `if (PARAM)` paths, modules not in the list above) is dead: never edit it.
- Bugs must be independent of each other, at different places, and spread over the files given (several files if
  more than one is given). Each must be a genuine functional error, not a change only to debug/trace outputs.
- Keep the code style; nothing may hint at the bug (no comments, no odd names).

Ports of `{top}`:
{ports}

Reply with ONLY a JSON object, no prose:
{{"bugs": [{{"file": "<file name as given>", "search": "<exact original lines>", "replace": "<buggy lines>",
  "description": "<one sentence: what is wrong>", "symptom": "<one sentence: how it shows at the outputs>"}}]}}

{files}"""

GROUP_BYTES = 110_000


def target_files(info):
    mods = set(info["modules"])
    out = []
    for k, v in info["tree"].items():
        defs = MODULE_DEF_RE.findall(v)
        if k.endswith((".v", ".sv")) and any(m in mods for m in defs):
            out.append(k)
    return out


def file_groups(info):
    files = sorted(target_files(info), key=lambda k: -len(info["tree"][k]))
    groups = []
    for k in files:
        n = len(info["tree"][k])
        g = next((g for g in groups if g[1] + n <= GROUP_BYTES), None)
        if g is None:
            groups.append([[k], n])
        else:
            g[0].append(k)
            g[1] += n
    return [g[0] for g in groups]


def ask_bugs(name, info, group, per, feedback=""):
    files = "\n\n".join(f"===== file: {Path(k).name} =====\n{info['tree'][k]}" for k in group)
    prompt = BUG_PROMPT.format(what=DESIGNS[name]["what"], top=info["top"], mods=", ".join(info["modules"]),
                               n=per, ports=iface_text(info["interface"]), files=files)
    if feedback:
        prompt = prompt.replace("\nPorts of `", feedback + "\n\nPorts of `", 1)
    try:
        bugs = parse_json(claude(prompt)).get("bugs", [])
    except (RuntimeError, ValueError) as e:
        log(f"  {name}: bug call failed: {e}")
        return []
    byname = {Path(k).name: k for k in group}
    res = []
    for b in bugs:
        if isinstance(b, dict) and b.get("file") in byname and b.get("search") and "replace" in b:
            b["file"] = byname[b["file"]]
            res.append(b)
    return res


def propose_all(infos, pool):
    """Stage 2 for every design at once (one Claude call per file group, at most --jobs at a time)."""
    jobs = []
    for name, info in infos.items():
        if (WORK / name / "bugs_raw.json").exists():
            continue
        groups = file_groups(info)
        per = max(4, min(16, round(24 / len(groups))))
        jobs += [(name, g, per) for g in groups]
    got = list(pool.map(lambda j: (j[0], ask_bugs(j[0], infos[j[0]], j[1], j[2])), jobs))
    for name in {j[0] for j in jobs}:
        bugs = [b for n, bs in got if n == name for b in bs]
        for i, b in enumerate(bugs):
            b["id"] = f"{name}-b{i + 1:02d}"
        (WORK / name / "bugs_raw.json").write_text(json.dumps(bugs, indent=1))
        log(f"  {name}: {len(bugs)} bugs proposed")
    return {n: json.loads((WORK / n / "bugs_raw.json").read_text()) for n in infos}


def apply_edits(tree, bugs):
    """Apply search/replace bugs. Returns new tree or raises ValueError (search not unique / spans overlap)."""
    tree = dict(tree)
    spans = {}
    for b in bugs:
        text = tree[b["file"]]
        if text.count(b["search"]) != 1:
            raise ValueError(f"{b['id']}: search text occurs {text.count(b['search'])} times")
    for b in bugs:                                   # spans in the ORIGINAL text must not overlap
        orig = tree[b["file"]]
        s = orig.index(b["search"])
        for (s2, e2) in spans.get(b["file"], []):
            if s < e2 and s2 < s + len(b["search"]):
                raise ValueError(f"{b['id']}: overlaps another bug")
        spans.setdefault(b["file"], []).append((s, s + len(b["search"])))
    for f in spans:
        text = tree[f]
        for b in sorted([b for b in bugs if b["file"] == f], key=lambda b: -text.index(b["search"])):
            i = text.index(b["search"])
            text = text[:i] + b["replace"] + text[i + len(b["search"]):]
        tree[f] = text
    return tree


# --------------------------------------------------------------------------- 3. screen

def build_ok(tree, top):
    ok, err = iverilog_ok(tree, top)
    if not ok:
        return False, "iverilog: " + err
    ok, err = rt.yosys_elaborates(tree, top, TOOL_TIMEOUT)
    if not ok:
        return False, "yosys: " + err
    return True, ""


def hidden_compare(ref_tree, sub_tree, iface, top, seed, cycles=HIDDEN_CYCLES):
    """Run export_tasks' hidden testbench: submission vs reference. Returns (mismatched cycles or None, log)."""
    tb = ex.hidden_tb(iface, top, cycles, seed)
    with tempfile.TemporaryDirectory(prefix="lr_hid_") as td:
        td = Path(td)
        rt.write_tree(td / "design", rt.rtl_only(sub_tree))
        ref = {k: v for k, v in rt.rtl_only(ref_tree).items() if k.endswith(rt.HDL_EXTS)}   # as grade.py does
        names = gr.module_names(ref.values())
        rt.write_tree(td / "ref", {k: gr.renamed_reference(v, names) for k, v in ref.items()})
        (td / "tb.v").write_text(tb)
        design = [str(p) for p in rt.hdl_files(td / "design")]
        ref = [str(p) for p in rt.hdl_files(td / "ref")]
        incs = ["-I" + d for d in rt.include_dirs(td / "design" / "rtl", [Path(x) for x in design])]
        rc, out = run([rt.IVERILOG, "-g2012", "-s", "tb", "-o", str(td / "sim")] + incs
                      + [str(td / "tb.v")] + design + ref)
        if rc != 0:
            return None, "compile: " + rt._error_excerpt(out or "", iverilog=True)
        rc, out = run([rt.VVP, "-n", str(td / "sim")], cwd=str(td))
        m = gr.RESULT_RE.search(out or "")
        if not m:
            return None, "sim: " + (out or "")[-300:]
        return (0 if m.group(1) else int(m.group(3))), ""


def screen_one(info, bug):
    top = info["top"]
    try:
        tree = apply_edits(info["tree"], [bug])
    except ValueError as e:
        return dict(bug, ok=False, why=str(e))
    if tree[bug["file"]] == info["tree"][bug["file"]]:
        return dict(bug, ok=False, why="edit changes nothing")
    ok, err = build_ok(tree, top)
    if not ok:
        return dict(bug, ok=False, why=err)
    hits = {}
    for seed in SCREEN_SEEDS:
        n, err = hidden_compare(info["tree"], tree, info["interface"], top, seed)
        if n is None:
            return dict(bug, ok=False, why=err)
        hits[seed] = n
    if not all(hits.values()):
        return dict(bug, ok=False, why=f"not detected by the hidden testbench (mismatches per seed {hits})",
                    hidden_mismatches=hits)
    return dict(bug, ok=True, hidden_mismatches=hits)


def screen_all(infos, raw, pool):
    jobs = [(n, b) for n in infos if not (WORK / n / "bugs_screened.json").exists() for b in raw[n]]
    res = list(pool.map(lambda j: (j[0], screen_one(infos[j[0]], j[1])), jobs))
    for name in {j[0] for j in jobs}:
        rs = [r for n, r in res if n == name]
        (WORK / name / "bugs_screened.json").write_text(json.dumps(rs, indent=1))
        log(f"  {name}: {sum(r['ok'] for r in rs)}/{len(rs)} bugs pass screening")
    return {n: json.loads((WORK / n / "bugs_screened.json").read_text()) for n in infos}


REFILL_BELOW = 10      # designs with fewer screened bugs than this get a second round of proposals

FEEDBACK = """
A first round of bugs was already tried on this design with that random test. These were DETECTED (good; do not
repeat them, but bugs in similar logic are likely to be detected too):
{good}
These were NOT detected (the random test never exercises that logic; avoid similar places):
{bad}
Propose NEW bugs, different from all of the above."""


def refill(infos, scr, pool):
    """Second round of proposals, with the first round's screening results as feedback, for low-yield designs."""
    jobs = []
    for name, info in infos.items():
        if sum(b["ok"] for b in scr[name]) >= REFILL_BELOW or (WORK / name / "bugs_raw2.json").exists():
            continue
        fmt = lambda bs: "\n".join(f"- {Path(b['file']).name}: {b.get('description', '')}" for b in bs) or "- (none)"
        fb = FEEDBACK.format(good=fmt([b for b in scr[name] if b["ok"]]),
                             bad=fmt([b for b in scr[name] if not b["ok"]]))
        groups = file_groups(info)
        per = max(6, min(20, round(32 / len(groups))))
        jobs += [(name, g, per, fb) for g in groups]
    got = list(pool.map(lambda j: (j[0], ask_bugs(j[0], infos[j[0]], j[1], j[2], j[3])), jobs))
    for name in sorted({j[0] for j in jobs}):
        old = scr[name]
        new = [b for n, bs in got if n == name for b in bs]
        known = {(b["file"], b["search"]) for b in old}
        new = [b for b in new if (b["file"], b["search"]) not in known]
        for i, b in enumerate(new):
            b["id"] = f"{name}-b{len(old) + i + 1:02d}"
        (WORK / name / "bugs_raw2.json").write_text(json.dumps(new, indent=1))
        res = list(pool.map(lambda b: screen_one(infos[name], b), new))
        scr[name] = old + res
        (WORK / name / "bugs_screened.json").write_text(json.dumps(scr[name], indent=1))
        log(f"  {name}: refill {sum(r['ok'] for r in res)}/{len(res)} new bugs pass screening")
    return scr


# --------------------------------------------------------------------------- 4. spec

SPEC_PROMPT = """Write the functional specification of the hardware design below: {what}. Top module `{top}`, used
with its default parameters. The reader is an engineer who gets a copy of this code in which a few bugs were
introduced, and who must find and fix them using only this spec, the code and a simulator. So describe the INTENDED
behaviour precisely enough to judge the code against it:

- purpose and architecture: the main blocks/modules and how data and control flow between them
- the interface of `{top}`: port groups, their protocols and handshakes (valid/ready, request/grant, bus cycles),
  what each output means
- parameters in effect (the defaults) and which optional features they enable or disable
- registers, register maps or programmer-visible state, with reset values
- the operation: FSM states and transitions, instruction/command semantics, arithmetic and bit-level formats,
  ordering and priority rules, error/exception behaviour
- timing: latencies, how many cycles operations take, when outputs become valid, what happens on reset

Rules: write Markdown, starting with a level-1 heading naming the design. Use prose, tables and lists; do not paste
code and do not quote code lines. Name modules and files only where it helps orient the reader. Be accurate: describe
what this code does, not what a typical design of this kind does. Do not mention bugs, tests, testbenches or this
prompt. About {words} words. Reply with only the Markdown.

Ports of `{top}`:
{ports}

{files}"""

SPEC_BYTES = 330_000


def write_spec(name, info):
    out = WORK / name / "spec.md"
    if out.exists():
        return out.read_text()
    tree, top = info["tree"], info["top"]
    targets = set(target_files(info))
    topfile = next(k for k, v in tree.items() if re.search(r"^\s*module\s+%s\b" % re.escape(top), v, re.M))
    order = [topfile] + sorted((k for k in tree if k != topfile and k in targets), key=lambda k: len(tree[k]))
    order += [k for k in tree if k not in order and not MODULE_DEF_RE.search(tree[k])]   # headers
    parts, size, left = [], 0, []
    for k in order:
        if size + len(tree[k]) > SPEC_BYTES:
            left.append(Path(k).name)
            continue
        parts.append(f"===== file: {Path(k).name} =====\n{tree[k]}")
        size += len(tree[k])
    files = "\n\n".join(parts)
    if left:
        files += "\n\n(Not shown for length: " + ", ".join(left) + ")"
    words = 1500 if info["lines"] < 2500 else 2500
    text = claude(SPEC_PROMPT.format(what=DESIGNS[name]["what"], top=top, ports=iface_text(info["interface"]),
                                     files=files, words=words)).strip()
    if text.startswith("```"):
        text = re.sub(r"^```[a-z]*\n|\n```$", "", text)
    if not text.startswith("#"):
        raise RuntimeError(f"{name}: spec does not look like Markdown: {text[:200]}")
    out.write_text(text + "\n")
    log(f"  {name}: spec written ({len(text.split())} words)")
    return text + "\n"


# --------------------------------------------------------------------------- 5. tasks

def port_mismatches(iface, expected, actual):
    """Output ports that differ in at least one cycle (expected x bits are don't care)."""
    ow = rt.out_width(iface)
    bits = lambda w: "".join("xxxx" if c == "x" else format(int(c, 16), "04b") for c in w)[-ow:]
    bad = set()
    for e, a in zip(expected, actual):
        if e == a:
            continue
        eb, ab = bits(e), bits(a)
        lo = 0
        for p in iface["outputs"]:                   # MSB-first packing
            seg = slice(lo, lo + p["width"])
            if any(x != "x" and x != y for x, y in zip(eb[seg], ab[seg])):
                bad.add(p["name"])
            lo += p["width"]
    return [p["name"] for p in iface["outputs"] if p["name"] in bad]


def public_check(info, tree, task_id):
    """Smallest public cycle count in PUBLIC_CYCLE_STEPS whose tests catch the starter; (cycles, ports)."""
    iface, top = info["interface"], info["top"]
    for n in PUBLIC_CYCLE_STEPS:
        stim = rt.gen_stimulus(iface, n, rt.stable_seed(task_id))
        _, exp, _ = rt.run_vectors(info["tree"], iface, top, stim, TOOL_TIMEOUT)
        _, act, _ = rt.run_vectors(tree, iface, top, stim, TOOL_TIMEOUT)
        if exp is None or act is None:
            return None, None
        bad = port_mismatches(iface, exp, act)
        if bad:
            return n, bad
    return PUBLIC_CYCLE_STEPS[0], []


def bugs_section(n, ports, top):
    s = (f"\n\n## Bugs\n\nThis copy of the design has **{n} independent bugs**, in different places. Each one on its "
         f"own makes `{top}` behave differently from this spec at its outputs. Find and fix all of them; fixing only "
         f"some is not enough.\n\n")
    if ports:
        s += ("On the public tests (`public_tb.v`), these outputs mismatch: "
              + ", ".join(f"`{p}`" for p in ports) + ". Not every bug necessarily shows up in the public tests.\n")
    else:
        s += "The public tests (`public_tb.v`) do not expose these bugs; only the hidden tests do.\n"
    s += ("\nGrading compares every output with the correct design, cycle by cycle, over thousands of cycles of "
          "random inputs (with occasional resets).\n")
    return s


def pick_sets(info, bugs, rng):
    """Candidate bug sets: 2-4 bugs, different files where possible, each bug in at most 3 sets, sets overlapping
    in at most one bug, no two bugs whose edits overlap. The caller sends back True (accepted) or the ids of the
    bugs that made the set fail; a bug that fails 3 times is not used again. Yields lists of bugs."""
    use = {b["id"]: 0 for b in bugs}
    strikes = {b["id"]: 0 for b in bugs}
    clash = set()
    for i, x in enumerate(bugs):
        for y in bugs[i + 1:]:
            try:
                apply_edits(info["tree"], [x, y])
            except ValueError:
                clash.add(frozenset((x["id"], y["id"])))
    chosen, tried = [], set()
    sizes = [3, 2, 4, 3, 2, 3, 4]
    for attempt in range(400):
        live = [b for b in bugs if use[b["id"]] < 3 and strikes[b["id"]] < 3]
        size = min(sizes[attempt % len(sizes)], len(live))
        if size < 2:
            return
        pool = sorted(live, key=lambda b: (strikes[b["id"]], use[b["id"]], rng.random()))
        pick = []
        for same_file_ok in (False, True):               # different files first, then anything left
            for b in pool:
                if len(pick) == size:
                    break
                if b in pick or any(frozenset((b["id"], c["id"])) in clash for c in pick):
                    continue
                if not same_file_ok and b["file"] in {c["file"] for c in pick}:
                    continue
                pick.append(b)
        ids = frozenset(b["id"] for b in pick)
        if len(pick) < 2 or ids in tried or any(len(ids & c) > 1 for c in chosen):
            if len(pick) >= 2:
                rng.shuffle(bugs)
            continue
        tried.add(ids)
        result = yield pick
        if result is True:
            chosen.append(ids)
            for b in pick:
                use[b["id"]] += 1
        else:
            for i in result or ():
                strikes[i] = strikes.get(i, 0) + 1


def make_tasks(name, info, bugs, spec, max_tasks, pool):
    good = [b for b in bugs if b.get("ok")]
    rng = random.Random(name)
    gen = pick_sets(info, good, rng)
    made, rejected, k = [], [], {}
    try:
        cand = next(gen)
    except StopIteration:
        return made, rejected
    while len(made) < max_tasks and len(rejected) < 40:
        n = len(cand)
        idx = k.get(n, 0) + 1
        task_id = f"{SUITE}/{name}/{n}bugs-{idx}"
        res = check_set(info, cand, task_id, pool)
        if res["ok"]:
            k[n] = idx
            made.append(write_task(name, info, cand, spec, task_id, res))
        else:
            rejected.append({"bugs": [b["id"] for b in cand], "why": res["why"]})
        try:
            cand = gen.send(True if res["ok"] else res.get("bad", []))
        except StopIteration:
            break
    return made, rejected


def check_set(info, bugs, task_id, pool):
    top, iface = info["top"], info["interface"]
    try:
        tree = apply_edits(info["tree"], bugs)
    except ValueError as e:
        return {"ok": False, "why": str(e)}
    ok, err = build_ok(tree, top)
    if not ok:
        return {"ok": False, "why": "starter: " + err}
    seed = rt.stable_seed(task_id + "/hidden")
    jobs = [tree] + [apply_edits(info["tree"], [b]) for b in bugs]
    counts = list(pool.map(lambda t: hidden_compare(info["tree"], t, iface, top, seed)[0], jobs))
    if any(c is None for c in counts):
        return {"ok": False, "why": "simulation failed"}
    if not counts[0]:
        return {"ok": False, "why": "combined starter passes the hidden tests"}
    missed = [b["id"] for b, c in zip(bugs, counts[1:]) if not c]
    if missed:
        return {"ok": False, "why": f"hidden tests (seed {seed}) miss {missed}", "bad": missed}
    cycles, ports = public_check(info, tree, task_id)
    if cycles is None:
        return {"ok": False, "why": "public simulation failed"}
    return {"ok": True, "tree": tree, "hidden_mismatches": counts, "public_cycles": cycles, "public_ports": ports}


def write_task(name, info, bugs, spec, task_id, res):
    d = DESIGNS[name]
    tree, top = res["tree"], info["top"]
    files = sorted(tree)
    prov = dict(info["provenance"])
    prov.update({
        "design": name,
        "design_lines": info["lines"],
        "design_files": len([f for f in files if f.endswith((".v", ".sv"))]),
        "generator": "convert_large_repair.py: bugs proposed by Claude (sonnet), each validated alone against the "
                     "hidden testbench; spec written by Claude from the reference",
        "n_bugs": len(bugs),
        "bugs": [{"id": b["id"], "file": b["file"][4:], "search": b["search"], "replace": b["replace"],
                  "description": b.get("description", ""), "symptom": b.get("symptom", "")} for b in bugs],
        "hidden_mismatched_cycles": {"combined": res["hidden_mismatches"][0],
                                     **{b["id"]: c for b, c in zip(bugs, res["hidden_mismatches"][1:])}},
        "public_cycles": res["public_cycles"],
        "public_mismatched_outputs": res["public_ports"],
    })
    t = {
        "schema_version": 1,
        "task_id": task_id,
        "suite": SUITE,
        "kind": "repair",
        "difficulty": "unknown",
        "spec": spec.rstrip() + bugs_section(len(bugs), res["public_ports"], top),
        "top_module": top,
        "interface": info["interface"],
        "files": {k: tree[k] for k in files},
        "editable": files,
        "tools": ["iverilog", "vvp", "yosys"],
        "limits": dict(LIMITS),
        "public_tests": {"cycles": res["public_cycles"]},
        "hidden": {"reference_files": {k: info["tree"][k] for k in files}, "reference_top": top,
                   "formal": dict(FORMAL)},
        "provenance": prov,
    }
    slug = task_id.split("/", 1)[1].replace("/", "__")
    (OUT / f"{slug}.json").write_text(json.dumps(t, indent=1) + "\n")
    del d
    return {"task_id": task_id, "bugs": [b["id"] for b in bugs], "public_cycles": res["public_cycles"],
            "public_ports": res["public_ports"]}


# --------------------------------------------------------------------------- main

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--designs", nargs="*", default=list(DESIGNS))
    ap.add_argument("--jobs", type=int, default=6, help="parallel claude calls and simulations (keep <= 6)")
    ap.add_argument("--stage", choices=["prepare", "bugs", "screen", "spec", "tasks"], default="tasks",
                    help="run the pipeline up to this stage")
    ap.add_argument("--max-tasks", type=int, default=12, help="tasks per design")
    a = ap.parse_args()
    upto = ["prepare", "bugs", "screen", "spec", "tasks"].index(a.stage)
    OUT.mkdir(parents=True, exist_ok=True)
    summary = {}
    infos = {}
    for name in a.designs:
        try:
            infos[name] = prepare(name)
            summary[name] = {"lines": infos[name]["lines"], "files": len(infos[name]["tree"])}
        except Exception as e:  # noqa: BLE001
            summary[name] = {"error": f"prepare: {type(e).__name__}: {str(e)[:400]}"}
            log(f"{name}: {summary[name]['error']}")
    with ThreadPoolExecutor(a.jobs) as pool:
        if upto >= 1:
            raw = propose_all(infos, pool)
        if upto >= 2:
            scr = screen_all(infos, raw, pool)
            scr = refill(infos, scr, pool)
            for n in infos:
                summary[n].update(proposed=len(scr[n]), valid=sum(b["ok"] for b in scr[n]))
        if upto >= 3:
            specs = dict(zip(infos, pool.map(lambda n: write_spec(n, infos[n]), infos)))
        if upto >= 4:
            for name, info in infos.items():
                for old in OUT.glob(f"{name}__*.json"):
                    old.unlink()
                made, rejected = make_tasks(name, info, scr[name], specs[name], a.max_tasks, pool)
                (WORK / name / "tasks.json").write_text(json.dumps({"made": made, "rejected": rejected}, indent=1))
                log(f"{name}: {len(made)} tasks ({len(rejected)} bug sets rejected)")
                summary[name].update(tasks=len(made), rejected_sets=len(rejected))
    print(json.dumps(summary, indent=1))


if __name__ == "__main__":
    main()
