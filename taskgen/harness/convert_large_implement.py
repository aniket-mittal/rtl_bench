#!/usr/bin/env python3
"""Large-design "implement one module" tasks (kind = "implement").

Input : multi-module designs from sources/ (serv, secworks-aes, secworks-sha256, verilog-i2c, verilog-uart, picorv32)
        and from bare clones in ~/.cache/rtl_bench_repos (ibex, cv32e40p, mor1kx, cvfpu; cloned by
        convert_rtlbenchls_task3.py, read with git at the clone's HEAD).
Output: taskgen/build/large-implement/large-implement__<design>__<module>.json   (FORMAT.md; export_tasks.py
        writes them to tasks/large/implement-<design>-<module>/)

For each design configuration in DESIGNS (a top module, optionally with top-level parameter overrides):

  1. The files the top needs are collected (modules it instantiates, packages, `include targets, recursively;
     the resolver of convert_rtlbenchls_task3.py). Verilog designs keep their files as they are. SystemVerilog
     designs are converted with sv2v (--top) into Verilog-2005, one file per module, because Yosys and iverilog
     cannot read the originals.
  2. Yosys elaborates the top (`hierarchy`, with the overrides applied by `chparam`). Every module in the
     elaborated hierarchy whose source is 40-1400 lines is a candidate. The parameter values the design uses
     come from Yosys's derived modules; when they differ from the module's defaults, the defaults in the
     extracted module are rewritten to them (so the module is graded at the values the design uses).
  3. The candidate module moves into its own editable file rtl/<module>.v. The starter keeps only the module
     header, its port and parameter declarations (and the localparams/functions those need). Every other file
     of the design is read-only under rtl/design/ (a file that held several modules keeps the others).
  4. Cheap checks before any LLM call: the reference elaborates with the module as top, has no inout ports and
     one clock at most, its outputs on 300 random cycles are not constant and mostly not x, and the empty
     starter compiles but mismatches.
  5. Claude Sonnet (headless `claude -p`, no tools) writes a functional spec of the module from the reference
     (and the original SystemVerilog, for sv2v designs) plus where it is instantiated. A spec that copies a
     line of the reference is rejected and retried once. Specs are cached in taskgen/runs/large_implement_specs.json.

export_tasks.py then checks each task (reference scores reward 1, starter scores 0) and falls back to
sim_only when formal times out on the reference.

Usage:
  python3 convert_large_implement.py [--out DIR] [--jobs 6] [--claude-jobs 6] [--only DESIGN ...] [--no-spec]
"""
from __future__ import annotations

import argparse
import collections
import concurrent.futures
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
import rtltask as rt  # noqa: E402
import convert_rtlbenchls_task3 as t3  # noqa: E402
from convert_rtlbenchls import blank_comments, tokenize  # noqa: E402

SOURCES = REPO / "sources"
DEFAULT_OUT = REPO / "taskgen" / "build" / "large-implement"
SPEC_CACHE = REPO / "taskgen" / "runs" / "large_implement_specs.json"
CACHE = Path.home() / ".cache" / "rtl_bench_repos"
CLAUDE = os.environ.get("CLAUDE_BIN", str(Path.home() / ".local/bin/claude"))

SUITE = "large-implement"
TOOLS = ["iverilog", "vvp", "yosys"]
LIMITS = {"max_agent_steps": 120, "wall_time_s": 3600, "tool_timeout_s": 300}
FORMAL = {"method": "yosys_sat_tempinduct", "max_steps": 20, "timeout_s": 180, "accept_bounded": True}
MIN_LINES, MAX_LINES = 40, 1400
CHECK_CYCLES = 300
MIN_KNOWN = 0.25          # at least this fraction of reference output hex digits must be non-x
ELAB_TIMEOUT = 300

EDIT_DIR = "rtl"
DESIGN_DIR = "rtl/design"

# One entry per design configuration. Modules are de-duplicated per design: the first configuration that
# elaborates a module wins. `chparam` overrides top-level parameters (to reach modules behind generate ifs).
# `targets` (regex) limits which modules become tasks.
DESIGNS = [
    {"design": "serv", "local": "serv", "top": "serv_rf_top"},
    {"design": "serv", "local": "serv", "top": "serv_rf_top", "chparam": {"COMPRESSED": "1", "ALIGN": "1"}},
    {"design": "secworks_aes", "local": "secworks-aes", "top": "aes"},
    {"design": "secworks_sha256", "local": "secworks-sha256", "top": "sha256"},
    {"design": "verilog_i2c", "local": "verilog-i2c", "top": "i2c_master_axil"},
    {"design": "verilog_i2c", "local": "verilog-i2c", "top": "i2c_slave_axil_master"},
    {"design": "verilog_i2c", "local": "verilog-i2c", "top": "i2c_master_wbs_16"},
    {"design": "verilog_i2c", "local": "verilog-i2c", "top": "i2c_slave_wbm"},
    {"design": "verilog_uart", "local": "verilog-uart", "top": "uart"},
    {"design": "picorv32", "local": "picorv32", "top": "picorv32_axi",
     "chparam": {"ENABLE_MUL": "1", "ENABLE_DIV": "1"}},
    {"design": "picorv32", "local": "picorv32", "top": "picorv32_axi", "chparam": {"ENABLE_FAST_MUL": "1"}},
    {"design": "mor1kx", "repo": "openrisc/mor1kx", "top": "mor1kx"},
    {"design": "mor1kx", "repo": "openrisc/mor1kx", "top": "mor1kx", "chparam": {"OPTION_CPU0": '"ESPRESSO"'}},
    {"design": "mor1kx", "repo": "openrisc/mor1kx", "top": "mor1kx",
     "chparam": {"OPTION_CPU0": '"PRONTO_ESPRESSO"'}},
    {"design": "mor1kx", "repo": "openrisc/mor1kx", "top": "mor1kx",
     "chparam": {"FEATURE_DATACACHE": '"ENABLED"', "FEATURE_INSTRUCTIONCACHE": '"ENABLED"',
                 "FEATURE_DMMU": '"ENABLED"', "FEATURE_IMMU": '"ENABLED"'}},
    # ibex: the parent of the commit that added the CHERIoT sources (sv2v cannot resolve the two packages)
    # (feature-rich configurations first, so shared modules are graded with their features on)
    {"design": "ibex", "repo": "lowRISC/ibex", "commit": "e4bcf749", "top": "ibex_core", "sv2v": True,
     "chparam": {"RV32M": "1", "RV32B": "1", "PMPEnable": "1", "BranchTargetALU": "1", "WritebackStage": "1"}},
    {"design": "ibex", "repo": "lowRISC/ibex", "commit": "e4bcf749", "top": "ibex_core", "sv2v": True},
    {"design": "cv32e40p", "repo": "openhwgroup/cv32e40p", "top": "cv32e40p_core", "sv2v": True,
     "chparam": {"COREV_PULP": "1"}},
    {"design": "cv32e40p", "repo": "openhwgroup/cv32e40p", "top": "cv32e40p_core", "sv2v": True},
    {"design": "cvfpu", "repo": "openhwgroup/cvfpu", "top": "fpnew_top", "sv2v": True,
     "mounts": {"src/common_cells": "pulp-platform/common_cells"}, "targets": r"^fpnew_"},
    # common_cells is not used: its stand-alone tops instantiate their submodules with default parameters
    # (1-bit lzc, 1-input arbiter, depth-1 FIFO, 1x1 crossbar), which makes every module trivial, and sv2v
    # leaves sibling specializations of a module (the same code) in the read-only design files.
]
# Pure lookup tables (constants from a standard): not an implementation task.
SKIP = {"aes_sbox": "lookup table", "aes_inv_sbox": "lookup table", "sha256_k_constants": "lookup table"}
PREFIX = {"serv": "serv_", "picorv32": "picorv32_", "mor1kx": "mor1kx_", "ibex": "ibex_", "cv32e40p": "cv32e40p_",
          }

_print_lock = threading.Lock()


def log(*a):
    with _print_lock:
        print(*a, flush=True)


# --------------------------------------------------------------------------- sources

def local_provenance(folder):
    """Upstream repo, license and commit of a sources/ folder, from the table in sources/README.md."""
    for line in (SOURCES / "README.md").read_text().splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) >= 6 and cells[0] == "`%s/`" % folder:      # folder | what | files | source | license | commit
            m = re.search(r"\((https://github.com/[^)]+)\)", cells[3])
            return {"repository": m.group(1).split("github.com/")[1] if m else cells[3],
                    "url": m.group(1) if m else None, "license": cells[4], "commit": cells[5],
                    "source_folder": "sources/" + folder}
    return {"source_folder": "sources/" + folder}


class PoolIndex:
    """Duck-typed convert_rtlbenchls_task3.Index over an in-memory {path: text} pool."""

    def __init__(self, pool):
        self.pool = pool
        self.defs = collections.defaultdict(list)
        self.by_base = collections.defaultdict(list)
        for path, text in pool.items():
            if not path.endswith(t3.HDL_EXT):
                continue
            self.by_base[path.rsplit("/", 1)[-1]].append(path)
            if t3.excluded_path(path) or not path.endswith(t3.SRC_EXT):
                continue
            for kind, name, *_ in t3.parse(text).defs:
                self.defs[name].append((kind, path))

    def text(self, path):
        return self.pool.get(path)


_GITS = {}


def git_for(repository):
    if repository not in _GITS:
        g = t3.Git(CACHE, repository)
        err = g.ensure_clone()
        if err:
            raise RuntimeError(err)
        _GITS[repository] = g
    return _GITS[repository]


def load_pool(cfg):
    """({path: text}, provenance) for a design configuration."""
    if "local" in cfg:
        root = SOURCES / cfg["local"]
        pool = {str(p.relative_to(root)): p.read_text(errors="replace")
                for p in sorted(root.rglob("*")) if p.is_file() and p.suffix in t3.HDL_EXT}
        return pool, local_provenance(cfg["local"])
    g = git_for(cfg["repo"])
    commit = g.git("rev-parse", cfg.get("commit", "HEAD"))[1].decode().strip()
    pool = {p: g.blob(o) for p, o in g.tree(commit).items() if p.endswith(t3.HDL_EXT)}
    prov = {"repository": cfg["repo"], "url": "https://github.com/" + cfg["repo"], "commit": commit,
            "license": t3.repo_license(g, commit, [])["spdx"]}
    for mount, repo in (cfg.get("mounts") or {}).items():
        sub = g.git("ls-tree", commit, mount)[1].decode().split()
        sha = sub[2]
        gs = git_for(repo)
        gs.ensure_commits([sha])
        for p, o in gs.tree(sha).items():
            if p.endswith(t3.HDL_EXT):
                pool[mount + "/" + p] = gs.blob(o)
        prov.setdefault("submodules", {})[mount] = {"repository": repo, "commit": sha,
                                                    "license": t3.repo_license(gs, sha, [])["spdx"]}
    return pool, prov


def collect_tree(cfg, pool):
    """Closure of the top: ({task path: text}, {task path: repo path}, notes)."""
    idx = PoolIndex(pool)
    top = cfg["top"]
    cands = [p for k, p in idx.defs.get(top, []) if k == "module"]
    if not cands:
        raise RuntimeError("top %s not found" % top)
    top_path = t3.pick_path(cands, cands[0])
    cl = t3.resolve_closure(idx, top, top_path, {})
    pkgs = {p for p, r in cl.entries.items() if r == "pkg"}
    order = t3.topo_packages(pkgs, cl.pkg_deps)
    layout = t3.layout_paths(set(cl.entries), cl.entries, cl.inc_names, order, cl.shims)
    notes = set()
    tds = {}
    for p in pkgs:
        tds.update(t3.package_typedefs(idx.text(p)))
    tree, origin = {}, {}
    for rp in sorted(cl.entries, key=lambda p: layout[p]):
        if rp.startswith("primgen:"):
            txt = t3.normalize(cl.shims[rp][1], cl.shims[rp][0], notes)
        else:
            txt = t3.normalize(rp, idx.text(rp), notes)
        if cfg.get("sv2v"):
            txt, nq = t3.qualify_types(txt, tds)
        tree[layout[rp]] = txt
        origin[layout[rp]] = cl.shims[rp][1] if rp.startswith("primgen:") else rp
    if any(re.search(r"`(ifn?def|elsif)\s+SYNTHESIS\b", t or "") for t in tree.values()):
        tree[t3.SYNTH_DEFINE_PATH] = t3.SYNTH_DEFINE_TEXT
        notes.add("define_synthesis")
    return tree, origin, sorted(notes), sorted(cl.unresolved)


def module_index(tree):
    """{module name: path} over the source files of a tree."""
    out = {}
    for p, txt in sorted(tree.items()):
        if p.endswith(t3.SRC_EXT):
            for nm in t3.parse(txt).names(("module",)):
                out.setdefault(nm, p)
    return out


def flatten_native(tree, origin):
    """Verilog design: sources under rtl/design/<basename>, includes kept at their include paths."""
    out, org = {}, {}
    for p, txt in tree.items():
        if p.startswith("rtl/src/"):
            np = DESIGN_DIR + "/" + p[len("rtl/src/"):]
        elif p.startswith("rtl/pkg/"):
            np = DESIGN_DIR + "/" + p[len("rtl/pkg/"):]
        else:
            np = p
        out[np] = txt
        org[np] = origin.get(p, p)
    return out, org


def sv2v_tree(tree, origin, top):
    mods, err = t3.sv2v_convert(tree, top)
    if mods is None:
        raise RuntimeError("sv2v: " + err)
    known = {}
    for p, txt in tree.items():
        if p.endswith(t3.SRC_EXT):
            for nm in t3.parse(txt).names(("module", "interface")):
                known.setdefault(nm, origin.get(p, p))
    out, org = {}, {}
    for nm, txt in mods.items():
        p = "%s/%s.v" % (DESIGN_DIR, nm)
        # sv2v writes $fatal in functions as $display($time, ...) + $finish, which Yosys rejects there; both only
        # fire on a configuration error, so they are dropped. sv2v also puts its temporary input path in messages.
        txt = re.sub(r"\$finish\s*(\(\s*\d*\s*\))?\s*;", ";", txt)
        txt = re.sub(r"(?m)^(\s*)\$display\(\"(Fatal|Error) \[.*\);[ \t]*$", r"\1;", txt)
        txt = re.sub(r"[^\"\s]*/t3_sv2v_[^/\"]+/in/", "", txt)
        out[p] = txt
        rp, derived = t3.module_origin(nm, known)
        org[p] = (rp or "generated by sv2v") + (" (sv2v specialization)" if derived and rp else "")
    return out, org


# --------------------------------------------------------------------------- yosys hierarchy / parameters

def yosys_rtlil(tree, top, chparam=None, timeout=ELAB_TIMEOUT):
    """Elaborate `top` (hierarchy only) and return the RTLIL text, or raise."""
    with tempfile.TemporaryDirectory(prefix="li_hier_") as td:
        rt.write_tree(td, rt.rtl_only(tree))
        files = rt.hdl_files(td)
        ch = "".join("chparam -set %s %s %s\n" % (k, v, top) for k, v in (chparam or {}).items())
        out = os.path.join(td, "h.il")
        sp = os.path.join(td, "h.ys")
        Path(sp).write_text("%s\n%shierarchy -check -top %s\nwrite_rtlil %s\n"
                            % (rt._yosys_read_cmds(td, files), ch, top, out))
        rc, log_ = rt.run([rt.YOSYS, "-q", "-s", sp], cwd=td, timeout=timeout)
        if rc is None:
            raise RuntimeError("yosys hierarchy timeout")
        if rc != 0 or not os.path.exists(out):
            raise RuntimeError("yosys hierarchy failed: " + rt._error_excerpt(log_))
        return Path(out).read_text()


def rtlil_modules(text):
    """[(module name as written in the source, {param: rtlil value})] for every module in an RTLIL dump."""
    mods, attrs, cur = [], {}, None
    for line in text.splitlines():
        if cur is None:
            if line.startswith("attribute "):
                k, _, v = line[len("attribute "):].partition(" ")
                attrs[k] = v
            elif line.startswith("module "):
                raw = line[len("module "):].strip()
                name = attrs.get("\\hdlname", "").strip('"') or raw.lstrip("\\")
                cur = (name, {})
                attrs = {}
            else:
                attrs = {}
        else:
            if line.startswith("  parameter \\"):      # module parameters (cell parameters are indented more)
                k, _, v = line[len("  parameter \\"):].partition(" ")
                cur[1][k] = v.strip()
            elif line == "end":
                mods.append(cur)
                cur = None
    return mods


def norm_value(v):
    """Comparable form of an RTLIL parameter value."""
    v = (v or "").strip()
    if re.fullmatch(r"-?\d+", v):
        return int(v)
    m = re.fullmatch(r"(\d+)'([01]+)", v)
    if m:
        return int(m.group(2), 2)
    return v


def verilog_literal(v):
    v = v.strip()
    if re.fullmatch(r"-?\d+", v):
        return v
    m = re.fullmatch(r"(\d+)'([01xz]+)", v)
    if m:
        return "%s'b%s" % (m.group(1), m.group(2))
    return v


OPEN, CLOSE = set("([{"), set(")]}")
IDENT = re.compile(r"^[A-Za-z_][A-Za-z0-9_$]*$")


def param_spans(text):
    """{name: (start, end)} of the default-value expression of every `parameter` (not localparam)."""
    toks = tokenize(blank_comments(text))
    out, i, n = {}, 0, len(toks)
    while i < n:
        if toks[i][0] != "parameter":
            i += 1
            continue
        i += 1
        depth = 0
        while i < n:
            t = toks[i][0]
            if t in OPEN:
                depth += 1
            elif t in CLOSE:
                if depth == 0:
                    break
                depth -= 1
            elif depth == 0 and t in (";", "parameter", "localparam"):
                break
            elif depth == 0 and t == "=" and IDENT.match(toks[i - 1][0]):
                name, j, d = toks[i - 1][0], i + 1, 0
                while j < n:
                    tj = toks[j][0]
                    if tj in OPEN:
                        d += 1
                    elif tj in CLOSE:
                        if d == 0:
                            break
                        d -= 1
                    elif d == 0 and tj in (",", ";"):
                        break
                    j += 1
                if j > i + 1:
                    out.setdefault(name, (toks[i + 1][1], toks[j - 1][2]))
                i = j
                continue
            i += 1
    return out


def set_param_defaults(text, values):
    """Rewrite the default of each parameter in `values` ({name: verilog literal}). Returns (text, missing)."""
    spans = param_spans(text)
    missing = [k for k in values if k not in spans]
    edits = sorted(((spans[k], v) for k, v in values.items() if k in spans), reverse=True)
    for (s, e), v in edits:
        text = text[:s] + v + text[e:]
    return text, missing


# --------------------------------------------------------------------------- module extraction

DIRECTIVE_RE = re.compile(r"^\s*`(include|timescale|default_nettype|define|undef|ifdef|ifndef|else|elsif|endif)\b")
COND_RE = re.compile(r"^\s*`(ifdef|ifndef|else|elsif|endif)\b")


def module_span(text, name):
    for d in t3.Parsed(text).defs:
        if d[1] == name and d[0] == "module":
            return d[2], d[3]
    return None


def preamble(text, start, other_spans):
    """Top-level compiler directives of a file (outside module bodies), for a module extracted from it."""
    keep, pos, cont = [], 0, False
    for line in text.splitlines(keepends=True):
        a, pos = pos, pos + len(line)
        if a >= start:
            break
        if any(s <= a < e for s, e in other_spans):
            continue
        if cont or DIRECTIVE_RE.match(line):
            keep.append(line if line.endswith("\n") else line + "\n")
            cont = line.rstrip("\n").endswith("\\")
    depth = 0
    for line in keep:
        m = COND_RE.match(line)
        if m:
            depth += {"ifdef": 1, "ifndef": 1, "endif": -1}.get(m.group(1), 0)
    if depth != 0:          # the module sits inside a conditional: keep the defines only
        keep = [l for l in keep if not COND_RE.match(l)]
    return "".join(keep)


def header_and_decls(modtext):
    """Starter text for a module: its header and the declarations its ports need, body removed."""
    clean = blank_comments(modtext)
    toks = tokenize(clean)
    depth, hdr_end, in_import = 0, None, False
    for k, (t, s, e) in enumerate(toks):
        if t == "import":
            in_import = True
        if t in OPEN:
            depth += 1
        elif t in CLOSE:
            depth -= 1
        elif t == ";" and depth == 0:
            if in_import:
                in_import = False
                continue
            hdr_end = e
            break
    if hdr_end is None:
        raise RuntimeError("module header not found")
    end_kw = [s for t, s, e in toks if t == "endmodule"]
    body_end = end_kw[-1]
    # function / task blocks (kept only when a declaration needs them)
    blocks = []
    for m in re.finditer(r"\b(function|task)\b.*?\bend\1\b", clean[hdr_end:body_end], re.S):
        blocks.append((hdr_end + m.start(), hdr_end + m.end()))
    btoks = [x for x in tokenize(clean[hdr_end:body_end])]
    stmts = []          # (kind, start, end, declared names)
    prev_end_tok = ";"
    i = 0
    while i < len(btoks):
        t, s, e = btoks[i]
        s += hdr_end
        if any(a <= s < b for a, b in blocks):
            prev_end_tok = ";"
            i += 1
            continue
        if t in ("input", "output", "inout", "parameter", "localparam") and prev_end_tok in (";", "begin", "end",
                                                                                         "endgenerate", "generate"):
            j, d = i, 0
            while j < len(btoks):
                tj = btoks[j][0]
                if tj in OPEN:
                    d += 1
                elif tj in CLOSE:
                    d -= 1
                elif tj == ";" and d == 0:
                    break
                j += 1
            seg = btoks[i:j]
            names = set()
            if t in ("parameter", "localparam"):
                names = {seg[k - 1][0] for k in range(1, len(seg)) if seg[k][0] == "=" and IDENT.match(seg[k - 1][0])}
            stmts.append((t, s, hdr_end + btoks[min(j, len(btoks) - 1)][2], names))
            prev_end_tok = ";"
            i = j + 1
            continue
        prev_end_tok = t
        i += 1
    keep = [x for x in stmts if x[0] in ("input", "output", "inout", "parameter")]
    locs = [x for x in stmts if x[0] == "localparam"]
    funcs = []
    for a, b in blocks:
        m = re.search(r"\b(?:function|task)\b(?:\s+automatic)?(?:\s*\[[^\]]*\])?(?:\s+\w+)*?\s+(\w+)\s*[;(]",
                      clean[a:b])
        if m:
            funcs.append((m.group(1), a, b))
    used_text = clean[:hdr_end] + "".join(clean[s:e] for _, s, e, _ in keep)
    chosen_l, chosen_f = set(), set()
    changed = True
    while changed:
        changed = False
        for k, (kind, s, e, names) in enumerate(locs):
            if k not in chosen_l and any(re.search(r"\b%s\b" % re.escape(nm), used_text) for nm in names):
                chosen_l.add(k)
                used_text += clean[s:e]
                changed = True
        for k, (nm, a, b) in enumerate(funcs):
            if k not in chosen_f and re.search(r"\b%s\b" % re.escape(nm), used_text):
                chosen_f.add(k)
                used_text += clean[a:b]
                changed = True
    pieces = [(s, e) for _, s, e, _ in keep] + [(locs[k][1], locs[k][2]) for k in chosen_l] + \
             [(funcs[k][1], funcs[k][2]) for k in chosen_f]
    pieces.sort()
    out = modtext[:hdr_end] + "\n"
    if pieces:
        out += "\n" + "".join("\t" + modtext[s:e].strip() + "\n" for s, e in pieces)
    out += "\n\t// TODO: implement the module body (see spec.md).\n\nendmodule\n"
    return out


# --------------------------------------------------------------------------- candidates

def code_lines(text):
    return sum(1 for l in blank_comments(text).splitlines() if l.strip())


def lines(text):
    return len(text.rstrip("\n").splitlines())


def build_design(cfg):
    """Elaborate one design configuration. Returns (design dict, [candidate dict])."""
    pool, prov = load_pool(cfg)
    tree, origin, notes, unresolved = collect_tree(cfg, pool)
    native_src = {}
    if cfg.get("sv2v"):
        # original SystemVerilog text of every module, for the spec writer and line counts
        for p, txt in tree.items():
            if p.endswith(t3.SRC_EXT):
                pr = t3.Parsed(txt)
                for d in pr.defs:
                    if d[0] == "module":
                        native_src.setdefault(d[1], (origin.get(p, p), txt[d[2]:d[3]]))
        tree, origin = sv2v_tree(tree, origin, cfg["top"])
    else:
        tree, origin = flatten_native(tree, origin)
    il = yosys_rtlil(tree, cfg["top"], cfg.get("chparam"))
    sets = collections.defaultdict(list)
    for name, params in rtlil_modules(il):
        sets[name].append(params)
    mods = module_index(tree)
    design = {"cfg": cfg, "tree": tree, "origin": origin, "prov": prov, "notes": notes,
              "unresolved": unresolved, "native_src": native_src}
    cands = []
    rx = re.compile(cfg["targets"]) if cfg.get("targets") else None
    for name in sorted(sets):
        if name not in mods or (rx and not rx.search(name)):
            continue
        path = mods[name]
        sp = module_span(tree[path], name)
        modtext = tree[path][sp[0]:sp[1]]
        orig = native_src.get(name) or native_src.get(re.sub(r"(_[0-9A-F]{5})+$", "", name), (None, modtext))
        n_orig = lines(orig[1])
        cands.append({"design": cfg["design"], "module": name, "path": path, "span": sp,
                      "param_sets": sets[name], "orig_lines": n_orig, "ref_lines": lines(modtext),
                      "ok_size": MIN_LINES <= n_orig <= MAX_LINES and code_lines(modtext) >= 25,
                      "orig_path": orig[0] or origin.get(path), "orig_text": orig[1] if cfg.get("sv2v") else None})
    return design, cands


def short_name(design, module):
    pre = PREFIX.get(design)
    m = re.sub(r"(_[0-9A-F]{5})+$", "", module)
    if pre and m.startswith(pre) and len(m) > len(pre):
        m = m[len(pre):]
    return re.sub(r"[^A-Za-z0-9_]+", "_", m)


def choose_params(param_sets, defaults):
    """The parameter set the module is graded at: the defaults if the design uses them, else the most common."""
    norm = lambda d: tuple(sorted((k, norm_value(v)) for k, v in d.items()))
    if any(norm(p) == norm(defaults) for p in param_sets):
        return dict(defaults), len({norm(p) for p in param_sets})
    cnt = collections.Counter(norm(p) for p in param_sets)
    best = cnt.most_common(1)[0][0]
    for p in param_sets:
        if norm(p) == best:
            return dict(p), len(cnt)


def prepare_candidate(design, c):
    """Build starter / reference trees for one module and run the cheap checks.
    Returns (candidate with task parts, None) or (None, reason)."""
    tree, name = design["tree"], c["module"]
    path, (s, e) = c["path"], c["span"]
    text = tree[path]
    modtext = text[s:e]
    others = [(d[2], d[3]) for d in t3.Parsed(text).defs if d[1] != name]
    pre = preamble(text, s, others + [(s, e)])
    # parameter values the design uses
    timeout = ELAB_TIMEOUT
    probe = dict(tree)
    defaults = {}
    try:
        for nm, ps in rtlil_modules(yosys_rtlil(probe, name, None, timeout)):
            if nm == name:
                defaults = ps
    except RuntimeError as ex:
        return None, "module does not elaborate alone: %s" % str(ex)[:200]
    chosen, n_sets = choose_params(c["param_sets"], defaults)
    declared = param_spans(modtext)       # RTLIL also lists localparams; only parameters can be set
    diff = {k: verilog_literal(v) for k, v in chosen.items()
            if k in declared and norm_value(defaults.get(k)) != norm_value(v)}
    if diff:    # pin every parameter, so defaults computed from a rewritten one cannot drift
        diff = {k: verilog_literal(v) for k, v in chosen.items() if k in declared}
    ref_mod = modtext
    if diff:
        ref_mod, missing = set_param_defaults(modtext, diff)
        if missing:
            return None, "cannot rewrite parameter defaults %s" % missing
    try:
        starter_mod = header_and_decls(ref_mod)
    except Exception as ex:  # noqa: BLE001
        return None, "header extraction failed: %s" % ex
    edit = "%s/%s.v" % (EDIT_DIR, name)
    rest = (text[:s] + "// module %s: implemented in %s.v (the editable file)\n" % (name, name)
            + text[e:])
    files = {k: v for k, v in tree.items() if k != path}
    if t3.Parsed(rest).names(("module", "interface", "package")):
        files[path] = rest
    if edit in files:
        return None, "file name clash for %s" % edit
    base = re.sub(r"(_[0-9A-F]{5})+$", "", name)
    twins = [m for m in module_index(files) if m != name and re.sub(r"(_[0-9A-F]{5})+$", "", m) == base]
    if twins:       # another sv2v specialization of the same module is visible: it would give the answer away
        return None, "read-only design contains another specialization of the module (%s)" % ", ".join(twins)
    reference = pre + ref_mod.rstrip() + "\n"
    starter = pre + starter_mod
    ref_tree = dict(files, **{edit: reference})
    st_tree = dict(files, **{edit: starter})
    # parameters as graded
    try:
        got = {}
        for nm, ps in rtlil_modules(yosys_rtlil(ref_tree, name, None, timeout)):
            if nm == name:
                got = ps
    except RuntimeError as ex:
        return None, "reference does not elaborate: %s" % str(ex)[:200]
    if {k: norm_value(v) for k, v in got.items()} != {k: norm_value(v) for k, v in chosen.items()}:
        return None, "parameter rewrite did not take effect"
    try:
        iface = rt.derive_interface(ref_tree, name, timeout)
    except rt.TaskError as ex:
        return None, str(ex)[:200]
    if not iface["outputs"]:
        return None, "no outputs"
    if iface["reset"] and not re.search(r"(^|_)n?a?(rst|reset)", iface["reset"]["name"], re.I):
        iface["reset"] = None       # rtltask's name match also catches e.g. instr_first_cycle_i
    clocks = [p["name"] for p in iface["inputs"] if p["width"] == 1 and re.search(r"cl(oc)?k", p["name"], re.I)
              and not re.search(r"(en|gate|gating|req|ack|div|cnt|count)", p["name"], re.I)]
    if clocks:
        return None, "more than one clock (%s, %s)" % (iface["clock"], ", ".join(clocks))
    seed = rt.stable_seed("%s/%s/%s/check" % (SUITE, c["design"], name))
    stim = rt.gen_stimulus(iface, CHECK_CYCLES, seed)
    ok, ref_words, lg = rt.run_vectors(ref_tree, iface, name, stim, timeout)
    if not ok or ref_words is None:
        return None, "reference does not simulate: %s" % rt._error_excerpt(lg or "", iverilog=True)[:200]
    digits = "".join(ref_words)
    known = 1 - digits.count("x") / max(1, len(digits))
    if known < MIN_KNOWN:
        return None, "reference outputs mostly x (%.0f%% known)" % (100 * known)
    if len(set(ref_words[rt.RESET_HOLD_CYCLES:])) < 2:
        return None, "outputs constant on random inputs"
    ok, st_words, lg = rt.run_vectors(st_tree, iface, name, stim, timeout)
    if not ok:
        return None, "starter does not compile: %s" % rt._error_excerpt(lg or "", iverilog=True)[:200]
    if st_words is not None and rt.compare_words(st_words, ref_words) == len(ref_words):
        return None, "empty starter already matches the reference"
    sat = sat_self_check(ref_tree, name)
    c = dict(c)
    c.update({"sat_self_check": sat, "files": files, "starter": starter, "reference": reference, "edit": edit,
              "iface": iface,
              "params": {k: verilog_literal(v) for k, v in chosen.items()}, "params_rewritten": sorted(diff),
              "n_param_sets": n_sets, "known_fraction": round(known, 3)})
    return c, None


def sat_self_check(tree, top):
    """Yosys SAT equivalence of the reference against itself, without rtltask's structural pass (which proves
    identical designs instantly but not a differently written submission). A timeout here means a correct
    submission would time out too, so the task is graded by simulation only."""
    with tempfile.TemporaryDirectory(prefix="li_sat_") as td:
        g, s = Path(td) / "gold", Path(td) / "gate"
        rt.write_tree(g, rt.rtl_only(tree))
        rt.write_tree(s, rt.rtl_only(tree))
        script = (rt._load_pair_script(g, top, s, top) + "clk2fflogic\n"
                  + "miter -equiv -flatten -ignore_gold_x rtltask_gold rtltask_gate rtltask_miter\n"
                  + "hierarchy -top rtltask_miter\n"
                  + "sat -tempinduct -verify -prove trigger 0 -set-init-zero -maxsteps %d rtltask_miter\n"
                  % FORMAL["max_steps"])
        sp = Path(td) / "sat.ys"
        sp.write_text(script)
        rc, out = rt.run([rt.YOSYS, "-s", str(sp)], cwd=td, timeout=FORMAL["timeout_s"])
        return "unknown" if rc is None else rt.classify_sat(rc, out)


# --------------------------------------------------------------------------- spec

SPEC_VERSION = "v3"         # v1 described internals; v2 port-level; v3 also forbids aliases for internal storage
SPEC_MIN_WORDS, SPEC_MAX_WORDS = 150, 1500
SPEC_MAX_WORDS_LARGE = 2200   # modules of 800+ lines (wide decoders, ALUs): their port encodings alone are long

PROMPT = """You are writing the specification for a hardware design task.

An engineer receives a large open-source design ({design}) in which the body of one module, `{module}`, has
been deleted; only its header (parameters and ports) is left, and the rest of the design is available to them
read-only. They must design the module themselves from your specification. Write it the way a datasheet or an
interface specification describes a block: what it does as seen from its ports, not how it is built inside.

Their module is graded by simulation against the original on thousands of cycles of random inputs (every
input, including reset, is randomized every cycle; reset is held for the first two cycles and then asserted
about 2% of the time) with every output compared every cycle, and by a formal equivalence check. So the
observable contract must be exact: an engineer who follows it must produce the same value on every output in
every cycle. Make sure the contract covers what a random-input test exercises: behaviour for unused, illegal
or reserved input encodings, simultaneous requests and their priority, back-to-back operations, what outputs
show when nothing valid is happening (held, zero, or a function of inputs), and what reset does to outputs.

Write Markdown, starting at heading level 2 (`##`), with these sections:
- Purpose: what the module does and its role in the design.
- Parameters: meaning of each; it is graded at {params}.
- Ports: what each port means (group them; widths are listed elsewhere).
- Behaviour and timing contract, at the ports: for each output, what it carries and when; latency in cycles
  from an input event to the output effect; which outputs are combinational functions of the current inputs
  and which change only after a clock edge; handshakes, stalls, flushes and kills; reset values of outputs.
- Port encodings: opcode, command and field formats that a user of the module must know, with numeric values;
  the arithmetic or logical function computed, precisely (widths, signedness, rounding, overflow, priority).
- Corner cases.
- Where it is used: {where}

Rules (a spec that breaks them is rejected):
- Do not name or describe anything inside the module: no internal register, wire, state, counter, instance or
  generate-block names, no state machine state lists, no per-register update tables, no description of how the
  original is structured (pipelines, sub-blocks, which submodules it uses). Do not get around this by inventing
  your own names or letters for internal storage ("group U", "register A", "the shift window", "stage 2") and
  then describing how they update: that is still a description of the implementation. Where observable
  behaviour depends on history, state it as a relation between port events, for example "`o_x` equals the
  value `i_y` had at the most recent rising edge where `i_load` was 1" or "after a load, successive enabled
  cycles present bits 0, 1, 2, ... of the decoded immediate on `o_imm`".
- No code, no pseudocode, no code blocks, no line-by-line paraphrase. Use prose, tables of port encodings,
  and short formulas over port names.
- Use port and parameter names exactly as in the header below{sv2v_note}.
- Aim for 300-700 words; go longer only when the port contract genuinely needs it. Reply with only the spec.

### Header the engineer starts from
```
{starter}
```

### Original module (graded reference; for you only, never quote it)
```
{reference}
```
{original}
### How the design instantiates it
{context}
{feedback}"""

FEEDBACK = """
### Problems with an earlier version of this spec
{text}
Fix these, still at the port level and without naming anything inside the module.
"""


def instantiation_context(files, name, limit=3):
    """[(file, parent module, snippet)] around up to `limit` instantiations of `name`."""
    out = []
    for p, txt in sorted(files.items()):
        if not p.endswith(t3.SRC_EXT):
            continue
        pr = t3.Parsed(txt)
        for d in pr.defs:
            if d[0] != "module" or name not in d[4]:
                continue
            body = txt[d[2]:d[3]]
            m = re.search(r"(?m)^.*\b%s\b\s*(#|[A-Za-z_]\w*\s*\()" % re.escape(name), body)
            if not m:
                continue
            out.append((p, d[1], "\n".join(body[m.start():].splitlines()[:60])))
            if len(out) >= limit:
                return out
    return out


def children(files, reference, name):
    mods = module_index(files)
    return sorted(i for d in t3.Parsed(reference).defs if d[1] == name for i in d[4] if i in mods)


def flat(p):
    return p[4:] if p.startswith("rtl/") else p


def leaked_lines(spec, reference, starter):
    """Lines of the reference body (not in the starter, not a lone identifier) that appear verbatim in the spec."""
    sq = lambda s: re.sub(r"\s+", " ", s).strip()
    st = {sq(l) for l in blank_comments(starter).splitlines()}
    sp = sq(spec)
    bad = []
    for l in blank_comments(reference).splitlines():
        l = sq(l)
        if len(l) >= 30 and l not in st and not IDENT.match(l.rstrip(";,")) and l in sp:
            bad.append(l)
    return bad


def internal_names(reference, starter, design_modules):
    """Identifiers used in the reference module that are not ports, parameters or anything else in the starter
    header: internal signals, registers, localparams, functions, instance and generate-block labels."""
    def idents(text):
        out = set()
        for t, s, e in tokenize(blank_comments(text)):
            if IDENT.match(t) and t not in t3.KEYWORDS:
                out.add(t)
        return out
    visible = idents(starter) | set(design_modules)
    names = set()
    toks = tokenize(blank_comments(reference))
    for k, (t, s, e) in enumerate(toks):
        if not IDENT.match(t) or t in t3.KEYWORDS or t in visible:
            continue
        if k and toks[k - 1][0] in (".", "`", "'"):
            continue            # submodule port names, macros
        names.add(t)
    return names


def named_internals(spec, names):
    """Internal identifiers that the spec names: any in `backticks`; bare ones only when they cannot be an
    ordinary word (they contain an underscore or digit, or are camelCase)."""
    ticked = set()
    for chunk in re.findall(r"`([^`\n]+)`", spec):
        ticked |= set(re.findall(r"[A-Za-z_][A-Za-z0-9_$]*", chunk))
    words = set(re.findall(r"[A-Za-z_][A-Za-z0-9_$]*", spec))
    bad = []
    for n in sorted(names):
        if (n in ticked and len(n) > 2) or (n in words and ("_" in n or re.search(r"\d", n)
                                                            or re.search(r"[a-z][A-Z]", n))):
            bad.append(n)
    return bad


def ask_claude(prompt):
    with tempfile.TemporaryDirectory(prefix="li_claude_") as td:
        for _ in range(3):
            try:
                r = subprocess.run([CLAUDE, "-p", "--model", "sonnet", "--tools", "", "--no-session-persistence",
                                    "--strict-mcp-config", "--setting-sources", ""],
                                   input=prompt, capture_output=True, text=True, timeout=900, cwd=td)
            except subprocess.TimeoutExpired:
                continue
            out = r.stdout.strip()
            if r.returncode == 0 and len(out) > 400:
                return out
    return None


def original_source(t):
    """Original SystemVerilog text of the module (sv2v designs), read from the repo clone, for the spec writer."""
    p = t["provenance"]
    if not p.get("sv2v") or not p.get("repository") or not p.get("commit"):
        return None
    try:
        g = git_for(p["repository"])
        txt = g.show(p["commit"], p["module_file"].split(" (")[0])
    except Exception:  # noqa: BLE001
        return None
    if not txt:
        return None
    base = re.sub(r"(_[0-9A-F]{5})+$", "", p["module"])
    sp = module_span(txt, base)
    return txt[sp[0]:sp[1]] if sp else None


def spec_problems(spec, ref, starter, names, cap=SPEC_MAX_WORDS):
    probs = []
    bad = leaked_lines(spec, ref, starter)
    if bad:
        probs.append("It copies lines of the original code, e.g.: " + " | ".join(bad[:4]))
    if re.search(r"```", spec):
        probs.append("It contains a code block.")
    leak = named_internals(spec, names)
    if leak:
        probs.append("It names signals or blocks inside the original module (the engineer cannot know them and "
                     "must not be told them): " + ", ".join("`%s`" % n for n in leak[:20]))
    n = len(spec.split())
    if n > cap:
        probs.append("It is %d words; keep it under %d by describing only the port contract." % (n, cap))
    if n < SPEC_MIN_WORDS:
        probs.append("It is too short (%d words)." % n)
    return probs


def write_spec(t, cache, cache_lock, feedback=None, tries=3):
    """Port-level spec body for task JSON `t`. Returns (spec, None) or (None, reason)."""
    edit = t["editable"][0]
    ref, starter, module = t["hidden"]["reference_files"][edit], t["files"][edit], t["top_module"]
    key = "%s/%s/%s/%s" % (SPEC_VERSION, t["provenance"]["design"], module,
                           hashlib.sha256((ref + (feedback or "")).encode()).hexdigest()[:16])
    with cache_lock:
        if key in cache:
            return cache[key], None
    files = {k: v for k, v in t["files"].items() if k != edit}
    where = instantiation_context(files, module)
    if where:
        where_txt = ("say which file(s) and module(s) instantiate it (%s) and what drives its inputs there"
                     % "; ".join("`%s` (module `%s`)" % (flat(p), m) for p, m, _ in where))
        ctx = "\n".join("From `%s` (module `%s`):\n```\n%s\n```\n" % (flat(p), m, s) for p, m, s in where)
    else:
        where_txt = "it is the top module of this design configuration"
        ctx = "(not instantiated: `%s` is the top module of this design configuration)\n" % module
    params = ", ".join("%s = %s" % kv for kv in t["provenance"]["graded_parameters"].items()) or "no parameters"
    orig = original_source(t)
    original = ("\n### Original SystemVerilog source, for naming and intent (for you only; the graded module "
                "above is its sv2v conversion)\n```\n%s\n```\n" % orig) if orig else ""
    sv2v_note = ("; the design was converted from SystemVerilog by sv2v, so enumerated port values are plain "
                 "numbers: give them numerically") if t["provenance"].get("sv2v") else ""
    names = internal_names(ref, starter, module_index(t["files"]))
    base = PROMPT.format(design=t["provenance"].get("repository") or t["provenance"]["design"], module=module,
                         params=params, where=where_txt, sv2v_note=sv2v_note, starter=starter, reference=ref,
                         original=original, context=ctx,
                         feedback=FEEDBACK.format(text=feedback) if feedback else "")
    prompt, probs = base, []
    for _ in range(tries):
        spec = ask_claude(prompt)
        if spec is None:
            return None, "claude gave no spec"
        spec = re.sub(r"^```(?:markdown|md)?\n|\n```$", "", spec.strip())
        big = max(lines(ref), t["provenance"].get("module_lines") or 0) >= 800
        probs = spec_problems(spec, ref, starter, names, SPEC_MAX_WORDS_LARGE if big else SPEC_MAX_WORDS)
        if not probs:
            with cache_lock:
                cache[key] = spec
                SPEC_CACHE.write_text(json.dumps(cache, indent=1, sort_keys=True) + "\n")
            return spec, None
        prompt = base + "\n### Your previous answer was rejected\n" + "\n".join("- " + p for p in probs) + \
            "\nWrite the specification again, fixing these.\n"
    return None, "spec rejected: " + "; ".join(probs)[:300]


def spec_head(t):
    p = t["provenance"]
    module, edit = t["top_module"], flat(t["editable"][0])
    head = ["# Implement `%s` in %s" % (module, p["design"]), "",
            "This folder holds a large design, %s (%s), with the body of one module, `%s`, removed. `%s` keeps "
            "only the module header: its parameters and ports. Design the body so the module behaves exactly as "
            "specified below." % (p.get("repository") or p["design"], p.get("url") or "", module, edit), "",
            "The rest of the design is in `design/` and is read-only: read it to see how `%s` is used. You may "
            "instantiate modules from `design/`." % module, ""]
    if p["instantiated_in"]:
        head.append("It is instantiated in " + ", ".join("`%s` (module `%s`)" % (w["file"], w["module"])
                                                         for w in p["instantiated_in"]) + ".")
    else:
        head.append("It is the top module of this design configuration.")
    if p["graded_parameters"]:
        head += ["", "Graded at parameter values: " + ", ".join("`%s = %s`" % kv
                                                                for kv in p["graded_parameters"].items())
                 + " (the defaults in the header). The module only has to be correct at these values."]
    if p.get("sv2v"):
        head += ["", "The original is SystemVerilog; every file here was converted to Verilog-2005 with sv2v, so "
                 "packages, enums and structs appear as plain parameters and bit vectors."]
    return "\n".join(head) + "\n\n"


def respec_all(paths, cjobs, feedback=None, report=None):
    """(Re)write the spec of every task JSON in `paths`. feedback: {task_id: text}. Tasks whose spec is rejected
    move to <out>.rejected/ (so export skips them)."""
    cache = json.loads(SPEC_CACHE.read_text()) if SPEC_CACHE.exists() else {}
    cache = {k: v for k, v in cache.items() if k.startswith(SPEC_VERSION + "/")}
    lock = threading.Lock()
    feedback = feedback or {}

    def one(path):
        t = json.loads(Path(path).read_text())
        fb = feedback.get(t["task_id"])
        spec, why = write_spec(t, cache, lock, fb)
        return path, t, spec, why, fb
    kept = 0
    with concurrent.futures.ThreadPoolExecutor(cjobs) as ex:
        for path, t, spec, why, fb in ex.map(one, paths):
            if spec is None:
                log("  no spec %s: %s" % (t["task_id"], why))
                rej = Path(str(Path(path).parent) + ".rejected")       # kept aside, outside the export input
                rej.mkdir(exist_ok=True)
                t["rejected"] = why
                rt.write_json_atomic(rej / Path(path).name, t)
                Path(path).unlink()
                if report is not None:
                    report["dropped"].append({"task_id": t["task_id"], "reason": why})
                continue
            t["spec"] = spec_head(t) + spec.strip() + "\n"
            t["provenance"]["spec_writer"] = ("claude -p --model sonnet (headless, no tools), port-level spec "
                                              "written from the reference module (%s)" % SPEC_VERSION)
            t["provenance"]["spec_words"] = len(spec.split())
            if fb:
                t["provenance"]["spec_feedback"] = fb
            rt.write_json_atomic(path, t)
            kept += 1
            log("  spec %s (%d words)" % (t["task_id"], len(spec.split())))
    return kept


TRIAGE = """An engineer (an AI model) tried to implement a Verilog module from a specification and failed the
grader. Decide whether the failure was caused by the SPECIFICATION (it leaves out, or gets wrong, observable
port-level behaviour the grader checks, so no careful engineer could have known it) or by the ENGINEER (the
spec states the behaviour clearly enough and the engineer got it wrong, ran out of turns, or gave up).

The grader compares every output every cycle against the original on random inputs (reset held for the first
two cycles, then asserted about 2% of the time), and then runs a formal equivalence check.

Reply with one JSON object and nothing else:
{{"verdict": "spec" or "engineer", "reason": "<one or two sentences>",
  "missing": "<if verdict is spec: the observable port-level contract detail(s) the spec must add or correct,
  stated as behaviour at the ports, without naming anything inside the original module; else empty>"}}

### Specification the engineer was given
{spec}

### Original module (reference)
```
{reference}
```

### Engineer's final module
```
{submission}
```

### Grader result
{grade}

### Engineer's final message
{final}
"""


def final_message(log_path):
    msg = ""
    try:
        for line in Path(log_path).read_text().splitlines():
            try:
                ev = json.loads(line)
            except ValueError:
                continue
            if ev.get("type") == "result":
                msg = str(ev.get("result") or ev.get("subtype") or "")
            elif ev.get("type") == "assistant":
                for c in (ev.get("message") or {}).get("content") or []:
                    if c.get("type") == "text":
                        msg = c["text"]
    except OSError:
        pass
    return msg[-2000:]


def triage(eval_path, feedback_path, cjobs):
    """Classify failed attempts of an eval JSONL (solve.py --keep); write {source task_id: missing} feedback for
    spec failures and a .triage.jsonl next to it with every verdict."""
    rows = [json.loads(l) for l in Path(eval_path).read_text().splitlines() if l.strip()]
    rows = [r for r in rows if r.get("reward") != 1.0 and r["task"].startswith("large/implement-")]
    log_dir = Path(eval_path).with_name(Path(eval_path).stem + "_logs")

    def one(r):
        d = REPO / "tasks" / r["task"]
        meta = json.loads((d / "task.json").read_text())
        edit = meta["files"]["editable"][0]
        ws = Path(r.get("workspace") or "/nonexistent")
        sub = (ws / edit).read_text(errors="replace") if (ws / edit).exists() else "(missing)"
        grade = {k: r.get(k) for k in ("agent_status", "turns", "compiled", "public", "hidden", "formal",
                                       "compile_log", "public_log", "hidden_log", "formal_detail", "error")
                 if r.get(k) is not None}
        prompt = TRIAGE.format(spec=(d / "spec.md").read_text(), reference=(d / "reference.v").read_text(),
                               submission=sub[:60000], grade=json.dumps(grade, indent=1),
                               final=final_message(log_dir / ("%s__%s.jsonl" % (r["task"].replace("/", "__"),
                                                                                  r.get("attempt", 0)))))
        out = ask_claude(prompt) or ""
        try:
            v = json.loads(out[out.find("{"): out.rfind("}") + 1])
        except ValueError:
            v = {"verdict": "engineer", "reason": "triage gave no JSON", "missing": ""}
        v.update({"task": r["task"], "source_task_id": meta["source_task_id"]})
        return v
    with concurrent.futures.ThreadPoolExecutor(cjobs) as ex:
        verdicts = list(ex.map(one, rows))
    fb = {v["source_task_id"]: v["missing"] for v in verdicts if v.get("verdict") == "spec" and v.get("missing")}
    feedback_path.write_text(json.dumps(fb, indent=1) + "\n")
    Path(str(feedback_path) + ".triage.jsonl").write_text("".join(json.dumps(v) + "\n" for v in verdicts))
    log(json.dumps({"failed": len(rows), "spec": len(fb), "engineer": len(rows) - len(fb)}))
    return 0


def label(out, sonnet_evals, haiku_eval, triage_files):
    """Solvability gate + difficulty from single attempts (solve.py rows, keyed by exported task).
    sonnet_evals: first-spec run, then the run after spec feedback (latest row per task wins within a file).
    Keep a task if Sonnet solved it, or if its last Sonnet failure was triaged as the engineer's mistake.
    easy = Haiku solved; medium = Haiku failed and Sonnet solved first time within half its turn budget;
    hard = otherwise (Sonnet needed the spec retry, more than half its turns, or failed on its own mistake)."""
    def rows(p):
        d = {}
        logs = Path(p).with_name(Path(p).stem + "_logs")
        for l in Path(p).read_text().splitlines():
            if l.strip():
                r = json.loads(l)
                fm = final_message(logs / ("%s__%s.jsonl" % (r["task"].replace("/", "__"), r.get("attempt", 0))))
                if r.get("reward") != 1.0 and (r.get("error") or fm.startswith("API Error")):
                    continue            # infrastructure failure (API error, machine asleep): not an attempt
                d[r["task"]] = r
        return d
    son = [rows(p) for p in sonnet_evals]
    hai = rows(haiku_eval) if haiku_eval else {}
    verdict = {}
    for p in triage_files:
        for l in Path(p).read_text().splitlines():
            if l.strip():
                v = json.loads(l)
                verdict[v["task"]] = v
    rej = Path(str(Path(out)) + ".rejected")
    stats = collections.Counter()
    for path in sorted(Path(out).glob("*.json")):
        t = json.loads(path.read_text())
        group, name = "large", "implement-%s-%s" % (t["provenance"]["design"].replace("_", "-"),
                                                   t["task_id"].split("/")[-1])
        task = "%s/%s" % (group, name)
        attempts = [s[task] for s in son if task in s]
        if not attempts:
            stats["no sonnet run"] += 1
            continue
        last = attempts[-1]
        solved = [a for a in attempts if a.get("reward") == 1.0]
        budget = int(t["limits"]["max_agent_steps"])
        if not solved and verdict.get(task, {}).get("verdict") != "engineer":
            t["rejected"] = "unsolved by Sonnet; triage: %s" % verdict.get(task, {}).get("reason", "none")
            rej.mkdir(exist_ok=True)
            rt.write_json_atomic(rej / path.name, t)
            path.unlink()
            stats["dropped"] += 1
            continue
        h = hai.get(task)
        if h and h.get("reward") == 1.0:
            diff = "easy"
        elif solved and solved[0] is attempts[0] and (solved[0].get("turns") or 0) <= budget // 2:
            diff = "medium"
        else:
            diff = "hard"
        brief = lambda r: {k: r.get(k) for k in ("reward", "turns", "agent_status", "formal", "cost_usd")}
        t["difficulty"] = diff
        t["provenance"]["solve_results"] = {
            "note": "single attempt per model (solve.py, max %d turns); difficulty is a single-attempt label: "
                    "easy = Haiku solved, medium = Haiku failed and Sonnet solved on the first spec within half "
                    "its turn budget, hard = otherwise" % budget,
            "sonnet": [brief(a) for a in attempts],
            "sonnet_failure_triage": verdict.get(task, {}).get("verdict"),
            "haiku": brief(h) if h else None,
        }
        rt.write_json_atomic(path, t)
        stats[diff] += 1
    log(json.dumps(stats))
    return 0


# --------------------------------------------------------------------------- task json

def formal_ok(status):
    return status == "equivalent" or (status == "bounded" and FORMAL["accept_bounded"])


def make_task(design, c):
    cfg, prov = design["cfg"], design["prov"]
    short = short_name(c["design"], c["module"])
    task_id = "%s/%s/%s" % (SUITE, c["design"], short)
    kids = children(c["files"], c["reference"], c["module"])
    where = instantiation_context(c["files"], c["module"])
    files = dict(c["files"])
    files[c["edit"]] = c["starter"]
    file_map = {flat(k): (design["origin"].get(k) or k) for k in sorted(c["files"])}
    file_map[flat(c["edit"])] = c["orig_path"]
    provenance = {
        "source": "%s:%s" % (prov.get("repository", cfg["design"]), c["orig_path"]),
        "design": cfg["design"],
        "design_top": cfg["top"],
        "design_top_overrides": cfg.get("chparam") or {},
        "module": c["module"],
        "module_file": c["orig_path"],
        "module_lines": c["orig_lines"],
        "reference_lines": lines(c["reference"]),
        "starter_lines": lines(c["starter"]),
        "design_files": len(files),
        "design_lines": sum(lines(v) for v in files.values()),
        "graded_parameters": c["params"],
        "parameters_rewritten": c["params_rewritten"],
        "parameter_sets_in_design": c["n_param_sets"],
        "sat_self_check": c["sat_self_check"],
        "submodules": kids,
        "instantiated_in": [{"file": flat(p), "module": m} for p, m, _ in where],
        "repository": prov.get("repository"),
        "url": prov.get("url"),
        "commit": prov.get("commit"),
        "license": prov.get("license"),
        **({"source_folder": prov["source_folder"]} if prov.get("source_folder") else {}),
        **({"submodules_repos": prov["submodules"]} if prov.get("submodules") else {}),
        **({"sv2v": {"version": t3.sv2v_version(), "applied": True}} if cfg.get("sv2v") else {}),
        "normalizations": design["notes"],
        "file_map": file_map,
        "converter": "harness/convert_large_implement.py",
    }
    return {
        "schema_version": 1,
        "task_id": task_id,
        "suite": SUITE,
        "kind": "implement",
        "difficulty": "unknown",
        "spec": "",                         # written by respec_all
        "top_module": c["module"],
        "interface": c["iface"],
        "files": files,
        "editable": [c["edit"]],
        "tools": list(TOOLS),
        "limits": dict(LIMITS),
        "public_tests": None,
        "hidden": {
            "reference_files": {c["edit"]: c["reference"]},
            "reference_top": c["module"],
            "hidden_vectors": {"cycles": 1000, "seed": rt.stable_seed(task_id + "/hidden")},
            "formal": dict(FORMAL),
            **({} if formal_ok(c["sat_self_check"]) else {"verification": "sim_only"}),
        },
        "provenance": provenance,
    }


# --------------------------------------------------------------------------- main

def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", default=str(DEFAULT_OUT))
    ap.add_argument("--jobs", type=int, default=6)
    ap.add_argument("--claude-jobs", type=int, default=6)
    ap.add_argument("--only", nargs="*", help="design names")
    ap.add_argument("--no-spec", action="store_true", help="stop after the checks (no Claude calls)")
    ap.add_argument("--report", default=str(REPO / "taskgen" / "build" / "large-implement.report.json"))
    ap.add_argument("--respec", action="store_true",
                    help="only rewrite the specs of the task JSONs already in --out (no design rebuild)")
    ap.add_argument("--tasks", nargs="*", help="with --respec: only these task ids")
    ap.add_argument("--feedback", help="with --respec: JSON {task_id: what the earlier spec left out}")
    ap.add_argument("--triage", help="eval JSONL from solve.py --keep: classify each failure (Sonnet) and write "
                                     "missing-information feedback for --respec to --feedback")
    ap.add_argument("--label", action="store_true", help="apply the Sonnet solvability gate and set difficulty "
                                                          "in --out from --sonnet-evals, --haiku-eval, --triage-files")
    ap.add_argument("--sonnet-evals", nargs="*", default=[])
    ap.add_argument("--haiku-eval")
    ap.add_argument("--triage-files", nargs="*", default=[])
    a = ap.parse_args(argv)
    jobs, cjobs = min(a.jobs, 6), min(a.claude_jobs, 6)
    if a.label:
        return label(a.out, a.sonnet_evals, a.haiku_eval, a.triage_files)
    if a.triage:
        return triage(a.triage, Path(a.feedback), cjobs)
    if a.respec:
        paths = sorted(Path(a.out).glob("*.json"))
        if a.tasks:
            paths = [p for p in paths if json.loads(p.read_text())["task_id"] in a.tasks]
        fb = json.loads(Path(a.feedback).read_text()) if a.feedback else None
        n = respec_all(paths, cjobs, fb)
        log(json.dumps({"respecced": n, "failed": len(paths) - n}))
        return 0

    designs, cands, report = [], [], {"dropped": [], "kept": []}
    seen = set()
    for cfg in DESIGNS:
        if a.only and cfg["design"] not in a.only:
            continue
        try:
            d, cs = build_design(cfg)
        except Exception as ex:  # noqa: BLE001
            log("design %s (%s) failed: %s" % (cfg["design"], cfg["top"], str(ex)[:300]))
            report["dropped"].append({"design": cfg["design"], "top": cfg["top"], "reason": str(ex)[:300]})
            continue
        designs.append(d)
        n = 0
        for c in cs:
            key = (c["design"], short_name(c["design"], c["module"]))
            if key in seen:
                continue
            seen.add(key)
            if c["module"] in SKIP:
                report["dropped"].append({"design": c["design"], "module": c["module"],
                                          "reason": SKIP[c["module"]]})
                continue
            if not c["ok_size"]:
                report["dropped"].append({"design": c["design"], "module": c["module"],
                                          "reason": "size %d lines (want %d-%d)" % (c["orig_lines"], MIN_LINES,
                                                                                    MAX_LINES)})
                continue
            cands.append((d, c))
            n += 1
        log("design %s top %s %s: %d modules in hierarchy, %d new candidates, %d files"
            % (cfg["design"], cfg["top"], cfg.get("chparam") or "", len(cs), n, len(d["tree"])))

    prepared = []
    with concurrent.futures.ThreadPoolExecutor(jobs) as ex:
        futs = {ex.submit(prepare_candidate, d, c): (d, c) for d, c in cands}
        for f in concurrent.futures.as_completed(futs):
            d, c = futs[f]
            try:
                pc, why = f.result()
            except Exception as e:  # noqa: BLE001
                pc, why = None, "%s: %s" % (type(e).__name__, str(e)[:200])
            if pc is None:
                log("  drop %s/%s: %s" % (c["design"], c["module"], why))
                report["dropped"].append({"design": c["design"], "module": c["module"], "reason": why})
            else:
                log("  ok   %s/%s (%d lines)" % (c["design"], c["module"], c["orig_lines"]))
                prepared.append((d, pc))
    prepared.sort(key=lambda x: (x[1]["design"], x[1]["module"]))
    log("%d candidates pass the checks" % len(prepared))
    if a.no_spec:
        for d, c in prepared:
            report["kept"].append({"design": c["design"], "module": c["module"], "lines": c["orig_lines"]})
        Path(a.report).write_text(json.dumps(report, indent=1) + "\n")
        return 0

    out = Path(a.out)
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    for d, c in prepared:
        t = make_task(d, c)
        rt.write_json_atomic(out / (t["task_id"].replace("/", "__") + ".json"), t)
    respec_all(sorted(out.glob("*.json")), cjobs, report=report)
    report["kept"] = [json.loads(p.read_text())["task_id"] for p in sorted(out.glob("*.json"))]
    Path(a.report).write_text(json.dumps(report, indent=1) + "\n")
    log(json.dumps({"tasks": len(report["kept"]), "dropped": len(report["dropped"])}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
