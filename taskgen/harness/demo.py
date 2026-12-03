"""
Desktop demo: browse the tasks, read what each group and task is meant to test, and watch a sandboxed Claude agent
(Haiku by default) work on one.

  taskgen/.venv/bin/pip install pywebview        # once
  taskgen/.venv/bin/python taskgen/harness/demo.py

The window is a native macOS app (pywebview / WebKit); the UI is demo.html next to this file.

Sandbox for each run :
  * a fresh workspace under $TMPDIR holding only task.json files.agent (no hidden_tb.v, reference, task.json);
  * headless Claude Code (~/.local/bin/claude or $CLAUDE_BIN) in the default permission mode, user settings and MCP
    servers off, with an allowlist picked in the UI: file tools inside the workspace only, Bash only for
    iverilog/vvp (and yosys), and WebFetch only for the listed domains. Everything else is denied.
It is a demo sandbox, not a security boundary: the allowed simulators could still be pointed at absolute paths.
The workspace is graded with grade.py when the agent stops.
"""
import json
import os
import re
import shutil
import subprocess
import tempfile
import sys
import threading
import time
import uuid
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from grade import grade  # noqa: E402

REPO = HERE.parents[1]
TASKS = REPO / "tasks"
CLAUDE_BIN = os.environ.get("CLAUDE_BIN", str(Path.home() / ".local/bin/claude"))
PROMPT = """You are working on an RTL (Verilog) task in the current directory.

Read spec.md: it says what to build or fix and which file(s) to edit. Edit only the editable file(s) it names
({editable}), keeping the module name and ports unchanged; do not modify the testbench. You may run the allowed
tools, including the public tests described in spec.md (public_tb.v). Passing the public tests is necessary but not
sufficient: the design is also graded by hidden tests and a formal equivalence check against the spec. When you are
done, leave the final design in the editable file(s) and stop."""


def agent_files(task_dir):
    """task.json files.agent, minus anything hidden (never copied into the workspace)."""
    meta = json.loads((task_dir / "task.json").read_text())
    f = meta["files"]
    hidden = set(f.get("hidden", [])) | {"task.json", "hidden_tb.v"} | set(f.get("reference", {}).values())
    return meta, [x for x in f["agent"] if x not in hidden and not Path(x).name.startswith("reference")]


def make_workspace(task_dir, files):
    ws = Path(tempfile.mkdtemp(prefix="rtldemo_"))   # under $TMPDIR, outside the repo
    for x in files:
        (ws / x).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(task_dir / x, ws / x)
    return ws

# ------------------------------------------------------------------------------------------- groups and goals

GROUPS = [
    {"id": "generated", "title": "Injected bugs",
     "source": "taskgen on verilog-eval and open-source seeds",
     "what": "An LLM changed one behaviour of a known-good design and wrote a precise spec for the changed version. "
             "In repair tasks the agent starts from the original and must bring it in line with the spec; in "
             "spec2rtl tasks it writes the module from the spec alone.",
     "tests": ["reading a spec exactly, not from memory of the textbook version",
               "spotting small semantic differences: precedence, off-by-one, reset polarity, enable logic",
               "fixing only what is wrong"]},
    {"id": "verilog-eval", "title": "VerilogEval problems",
     "source": "NVlabs/verilog-eval",
     "what": "Short textbook exercises from NVIDIA's benchmark: gates, muxes, Karnaugh maps, counters, shift "
             "registers, small FSMs. The agent writes the module from the problem statement.",
     "tests": ["turning prose into correct RTL", "combinational vs clocked reasoning", "baseline competence"]},
    {"id": "rtllm", "title": "RTLLM blocks",
     "source": "hkust-zhiyao/RTLLM",
     "what": "Small but complete IP blocks described in a paragraph: adders, multipliers, dividers, FIFOs, "
             "serial interfaces, accumulators, traffic lights. The agent builds the whole block.",
     "tests": ["design from scratch", "handshakes and cycle timing", "matching an informal description exactly"]},
    {"id": "github-issues", "title": "Real GitHub bug fixes",
     "source": "RTL-BenchLS Task 3: Ibex, CV32E40P, OpenTitan, mor1kx, CVFPU, ADI HDL, BlackParrot",
     "what": "Bugs that were reported and fixed in real processor and IP repositories. The starter is the code "
             "before the fix, the reference is the merged fix, and the spec carries the issue text.",
     "tests": ["navigating multi-file production RTL (up to ~9k lines)", "reading a bug report",
               "making a minimal, correct change"]},
    {"id": "large", "title": "Large designs",
     "source": "PicoRV32, SERV, AES, SHA-256, I2C, Ibex and others",
     "what": "Long-horizon work on full designs: several independent bugs spread across files, or a whole "
             "submodule removed and rebuilt from a spec with the rest of the design visible.",
     "tests": ["long-horizon debugging", "using simulation to localise faults", "working within a big codebase"]},
]
BENCHLS = {
    "benchls-origen": ("OriGen", "designs from the OriGen training corpus"),
    "benchls-rtlpp": ("RTL++", "designs from the RTL++ corpus, the largest of the infill sets"),
    "benchls-mgverilog": ("MG-Verilog", "designs from the MG-Verilog corpus, mostly small"),
    "benchls-autovcoder": ("AutoVCoder", "designs from the AutoVCoder corpus"),
    "benchls-github": ("GitHub repos", "modules taken from real repositories (ADI HDL and others)"),
}
for gid, (name, blurb) in BENCHLS.items():
    GROUPS.append({
        "id": gid, "title": f"Masked blocks: {name}", "source": f"RTL-BenchLS Task 1 and 2, {blurb}",
        "what": "One always, assign or instance block of a working design is replaced by [MASKED]. There is no "
                "spec beyond the code itself: the agent infers what the block must do from the ports, names and "
                "the logic around it.",
        "tests": ["inferring intent from context", "code completion inside an existing design",
                  "keeping timing and reset behaviour consistent with the rest"]})

TITLES = REPO / "taskgen/runs/task_titles.json"
ACRONYMS = {"fifo", "uart", "alu", "crc", "spi", "i2c", "pwm", "apb", "axi", "ahb", "ram", "rom", "fsm", "lfsr", "bcd",
            "mux", "dds", "adc", "dac", "cpu", "dma", "sram", "usb", "vga", "lcd", "gpio", "jtag", "ecc", "nco", "fir",
            "iir", "pll", "cdc", "sha", "aes", "des", "md5", "rgb", "hdmi", "sdram", "ddr", "pcie", "mac", "phy",
            "ac97", "lut", "dsp", "fpu", "mmu", "tlb", "csr", "pc", "io", "led", "rx", "tx", "cic", "mdio", "ps2",
            "spdif", "i2s", "can", "ad", "rtc", "wb", "sd", "sdio", "eth", "gmii", "rgmii", "xor", "and", "or",
            "nand", "nor", "dff", "jk", "sr", "ff", "ir", "nrz", "pid", "ecb", "cbc", "pcm", "vcd", "risc"}


def humanize(slug):
    """sync_fifo_8bit -> Sync FIFO 8-bit"""
    words = []
    for w in re.split(r"[_\-]+", slug):
        if not w:
            continue
        m = re.fullmatch(r"(\d+)(bit|b)", w)
        if m:
            words.append(f"{m.group(1)}-bit")
        elif re.fullmatch(r"\d+to\d+", w):
            words.append(w.replace("to", "-to-"))
        elif w.lower() in ACRONYMS:
            words.append(w.upper())
        else:
            words.append(w)
    t = " ".join(words)
    return t[:1].upper() + t[1:]


def task_title(path, titles, issues):
    group, name = path.split("/", 1)
    if group in ("verilog-eval", "rtllm", "generated"):
        key = re.sub(r"-bug\d+$", "", re.sub(r"^(repair|spec2rtl)-", "", name))
        t = titles.get(key) or humanize(key)
        m = re.search(r"-bug(\d+)$", name)
        return t + (f", variant {m.group(1)}" if m else "")
    if group == "github-issues":
        return issues.get(path) or humanize(name)
    m = re.fullmatch(r"(?:infill|repair|implement)-(.+?)(?:-(\d+))?", name)
    return humanize(m.group(1)) if m else humanize(name)


KIND_LABEL = {"repair": "Repair", "spec_to_rtl": "Spec to RTL", "infill": "Infill", "implement": "Implement"}


def _lines(path):
    try:
        return sum(1 for l in open(path, errors="replace") if l.strip())
    except OSError:
        return 0


def goal(meta, files, task_dir):
    """One or two sentences on what this particular task exercises."""
    p = meta.get("provenance", {})
    kind = meta["kind"]
    top = meta["top_module"]
    seq = "clocked" if (meta.get("interface") or {}).get("clock") else "combinational"
    loc = sum(_lines(task_dir / f) for f in files if f.endswith((".v", ".sv")))
    nfiles = sum(1 for f in files if f.endswith((".v", ".sv")))
    group = meta["_group"]
    if group == "generated":
        bug = (p.get("bug_type") or "behavioural change").rstrip(".")
        if kind == "repair":
            return (f"Bring the {seq} module `{top}` in line with its spec. The difference is a {bug.lower()}; "
                    f"the agent is not told this.")
        return f"Write the {seq} module `{top}` from a spec whose behaviour includes a {bug.lower()} vs. the textbook version."
    if group == "github-issues":
        title = p.get("issue_title") or p.get("pr_title") or "a reported bug"
        return (f"Fix {p.get('repository', 'the repository')} issue #{p.get('issue_number')}: “{title.strip()}” "
                f"in {nfiles} files / {loc:,} lines of RTL.")
    if kind == "infill":
        rec = p.get("mask_reconstruction") or {}
        if isinstance(rec, str):
            m = re.search(r"'block_kind': '(\w+)'", rec)
            block = m.group(1) if m else "logic"
        else:
            block = rec.get("block_kind", "logic")
        return (f"Reconstruct a masked `{block}` block in `{top}`, a {p.get('loc', loc)}-line {seq} design, "
                f"from the surrounding code alone.")
    if group == "large":
        if kind == "repair":
            n = p.get("n_bugs") or len(p.get("bugs", []) or []) or "several"
            return f"Find and fix {n} independent bugs across {nfiles} files / {loc:,} lines of `{top}`."
        return f"Rebuild the `{top}` submodule from its spec, with the rest of the design ({loc:,} lines) as context."
    if kind == "spec_to_rtl":
        n = len((meta.get("interface") or {}).get("inputs", [])) + len((meta.get("interface") or {}).get("outputs", []))
        return f"Write the {seq} module `{top}` ({n} ports) from a natural-language description."
    return f"{KIND_LABEL.get(kind, kind)} `{top}`."


# ------------------------------------------------------------------------------------------- agent runs

NARRATE = ("Narrate as you work, for people watching live: before each tool call, write one or two short sentences "
           "on what you are about to check or change and why. After a simulation, say what the result tells you.")

WEB_DEFAULT = ["www.chipverify.com", "steveicarus.github.io", "yosyshq.readthedocs.io"]


class Run:
    def __init__(self, task_dir, cfg):
        self.id = uuid.uuid4().hex[:8]
        self.task_dir = task_dir
        self.cfg = cfg
        self.events = []
        self.status = "starting"
        self.grade = None
        self.proc = None
        self.ws = None
        self.live = None          # text block being streamed right now: {"kind": "say", "text": ...}
        self.t0 = time.time()
        self.lock = threading.Lock()
        threading.Thread(target=self._go, daemon=True).start()

    def emit(self, **ev):
        with self.lock:
            ev["t"] = round(time.time() - self.t0, 1)
            self.events.append(ev)

    def _rel(self, s):
        if not isinstance(s, str) or not self.ws:
            return s
        for root in ("/private" + str(self.ws), str(self.ws)):
            s = s.replace(root + "/", "").replace(root, ".")
        return s

    def _go(self):
        try:
            meta, files = agent_files(self.task_dir)
            self.ws = make_workspace(self.task_dir, files)
            cfg = self.cfg
            tools = ["Read", "Edit", "Write", "Glob", "Grep"]
            # file tools only inside the workspace (both spellings of the macOS temp path)
            roots = [str(self.ws), "/private" + str(self.ws)]
            allowed = ["Glob", "Grep"] + [f"{t}(/{r}/**)" for t in ("Read", "Edit", "Write") for r in roots]
            sims = (["iverilog", "vvp"] if cfg.get("sim", True) else []) + (["yosys"] if cfg.get("yosys", True) else [])
            if sims:
                tools.append("Bash")
                allowed += [f"Bash({s}:*)" for s in sims]
            sites = [s.strip() for s in cfg.get("sites", []) if s.strip()] if cfg.get("web") else []
            if sites:
                tools.append("WebFetch")
                allowed += [f"WebFetch(domain:{s})" for s in sites]
            denied = [f"{t}(//Users/**)" for t in ("Read", "Grep", "Glob", "Edit", "Write")]
            limits = meta.get("limits", {})
            turns = int(cfg.get("max_turns") or limits.get("max_agent_steps", 50))
            prompt = PROMPT.format(editable=", ".join(meta["files"]["editable"]))
            if sims:
                prompt += f"\nShell commands allowed: {', '.join(sims)} only."
            if sites:
                prompt += f"\nYou may look things up with WebFetch on these sites only: {', '.join(sites)}."
            cmd = [CLAUDE_BIN, "-p", "--model", cfg.get("model", "haiku"), "--max-turns", str(turns),
                   "--no-session-persistence", "--strict-mcp-config", "--setting-sources", "",
                   "--tools", ",".join(tools), "--allowedTools", ",".join(allowed),
                   "--disallowedTools", ",".join(denied), "--output-format", "stream-json", "--verbose",
                   "--include-partial-messages", "--append-system-prompt", NARRATE]
            self.emit(kind="sandbox", workspace=str(self.ws), files=files, model=cfg.get("model", "haiku"),
                      tools=tools, shell=sims, sites=sites, turns=turns)
            tmo = float(limits.get("tool_timeout_s", 120)) * 1000
            env = dict(os.environ, BASH_DEFAULT_TIMEOUT_MS=str(int(tmo)), BASH_MAX_TIMEOUT_MS=str(int(tmo)))
            self.status = "running"
            self.proc = subprocess.Popen(cmd, cwd=self.ws, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                         stderr=subprocess.PIPE, text=True, env=env, bufsize=1)
            self.proc.stdin.write(prompt)
            self.proc.stdin.close()
            wall = float(limits.get("wall_time_s", 1800))
            threading.Timer(wall, lambda: self.proc.poll() is None and self.proc.terminate()).start()
            for line in self.proc.stdout:
                self._event(line)
            self.proc.wait()
            stopped = self.status == "stopped"
            self.status = "grading"
            self.emit(kind="grading")
            g = grade(self.task_dir, self.ws, synth=False)
            self.grade = {k: g.get(k) for k in ("reward", "compiled", "public", "hidden", "formal", "error")}
            if g.get("compile_log"):
                self.grade["log"] = self._rel(g["compile_log"])[:1500]
            self.emit(kind="grade", **self.grade, stopped=stopped)
            self.status = "done"
        except Exception as e:  # surface anything to the UI rather than dying silently
            self.emit(kind="error", text=f"{type(e).__name__}: {e}")
            self.status = "done"

    def _event(self, line):
        try:
            ev = json.loads(line)
        except ValueError:
            return
        typ = ev.get("type")
        if typ == "stream_event":   # token stream: text and thinking arrive here as they are generated
            se = ev.get("event", {})
            if se.get("type") == "content_block_start":
                kind = {"text": "say", "thinking": "think"}.get(se.get("content_block", {}).get("type"))
                with self.lock:
                    self.live = {"kind": kind, "text": ""} if kind else None
            elif se.get("type") == "content_block_delta" and self.live:
                d = se.get("delta", {})
                with self.lock:
                    self.live["text"] += d.get("text") or d.get("thinking") or ""
            elif se.get("type") == "content_block_stop" and self.live:
                with self.lock:
                    done, self.live = self.live, None
                if done["text"].strip():
                    self.emit(kind=done["kind"], text=self._rel(done["text"].strip()))
            return
        if typ == "assistant":
            for c in ev.get("message", {}).get("content", []):
                if c.get("type") == "tool_use":   # text/thinking already came through the token stream
                    inp = {k: self._rel(v) for k, v in (c.get("input") or {}).items()}
                    self.emit(kind="tool", id=c.get("id"), name=c.get("name"), input=inp)
        elif typ == "user":
            content = ev.get("message", {}).get("content", [])
            for c in content if isinstance(content, list) else []:
                if c.get("type") != "tool_result":
                    continue
                body = c.get("content")
                if isinstance(body, list):
                    body = "\n".join(x.get("text", "") for x in body if isinstance(x, dict))
                body = self._rel(str(body or ""))
                blocked = bool(c.get("is_error")) and bool(re.search(r"permission|not allowed|denied|requires approval|obfuscation", body, re.I))
                self.emit(kind="result", id=c.get("tool_use_id"), text=body[:6000], error=bool(c.get("is_error")),
                          blocked=blocked)
        elif typ == "result":
            self.emit(kind="end", turns=ev.get("num_turns"), cost=ev.get("total_cost_usd"),
                      status=ev.get("subtype"), denied=len(ev.get("permission_denials") or []))

    def stop(self):
        if self.proc and self.proc.poll() is None:
            self.status = "stopped"
            self.proc.terminate()


class Api:
    def __init__(self):
        self.runs = {}
        self._index = None

    def overview(self):
        rows = [json.loads(l) for l in (TASKS / "index.jsonl").read_text().splitlines() if l.strip()]
        titles = json.loads(TITLES.read_text()) if TITLES.exists() else {}
        issues = {}
        for r in rows:
            if r["task"].startswith("github-issues/"):
                p = json.loads((TASKS / r["task"] / "task.json").read_text()).get("provenance", {})
                issues[r["task"]] = " ".join((p.get("issue_title") or p.get("pr_title") or "").split()) or None
        self.titles, self.issues = titles, issues
        tasks = []
        for r in rows:
            g = r["task"].split("/")[0]
            tasks.append({"path": r["task"], "group": g, "name": r["task"].split("/", 1)[1], "kind": r["kind"],
                          "title": task_title(r["task"], titles, issues),
                          "seq": bool(r.get("sequential")), "verification": r.get("verification", "formal"),
                          "difficulty": r.get("difficulty", "unknown")})
        present = {t["group"] for t in tasks}
        counts = {}
        for t in tasks:
            c = counts.setdefault(t["group"], {"total": 0, "kinds": {}})
            c["total"] += 1
            c["kinds"][t["kind"]] = c["kinds"].get(t["kind"], 0) + 1
        groups = [dict(g, count=counts.get(g["id"], {"total": 0})["total"], kinds=counts.get(g["id"], {}).get("kinds", {}))
                  for g in GROUPS if g["id"] in present]
        cli = Path(CLAUDE_BIN).exists()
        return {"groups": groups, "tasks": tasks, "web_default": WEB_DEFAULT, "cli": cli}

    def task(self, path):
        d = (TASKS / path).resolve()
        if TASKS.resolve() not in d.parents:
            return {"error": "bad path"}
        meta, files = agent_files(d)
        meta["_group"] = path.split("/")[0]
        spec_name = meta["files"].get("spec", "spec.md")
        out = []
        for f in files:
            if f == spec_name:
                continue
            out.append({"path": f, "editable": f in meta["files"]["editable"],
                        "lines": _lines(d / f), "role": "public test" if f in meta["files"].get("public", []) else
                        ("editable" if f in meta["files"]["editable"] else "read-only")})
        iface = meta.get("interface") or {}
        title = task_title(path, getattr(self, "titles", {}), getattr(self, "issues", {}))
        return {"path": path, "title": title, "group": meta["_group"], "kind": meta["kind"], "top": meta["top_module"],
                "spec": (d / spec_name).read_text(errors="replace"), "files": out, "goal": goal(meta, files, d),
                "limits": meta.get("limits", {}), "verification": meta.get("grading", {}).get("verification", "formal"),
                "difficulty": meta.get("difficulty", "unknown"), "clock": iface.get("clock"),
                "ports": len(iface.get("inputs", [])) + len(iface.get("outputs", []))}

    def file(self, path, name):
        d = (TASKS / path).resolve()
        _, files = agent_files(d)
        if name not in files:          # only agent-visible files are ever shown
            return ""
        return (d / name).read_text(errors="replace")

    def run(self, path, cfg):
        d = (TASKS / path).resolve()
        if TASKS.resolve() not in d.parents:
            return {"error": "bad path"}
        r = Run(d, cfg)
        self.runs[r.id] = r
        return {"id": r.id}

    def poll(self, rid, since):
        r = self.runs.get(rid)
        if not r:
            return {"error": "no run"}
        with r.lock:
            evs = r.events[since:]
            live = dict(r.live, text=r._rel(r.live["text"])) if r.live else None
        return {"status": r.status, "events": evs, "elapsed": round(time.time() - r.t0, 1), "live": live}

    def stop(self, rid):
        r = self.runs.get(rid)
        if r:
            r.stop()
        return True


def main():
    import webview
    api = Api()
    import base64
    logo = HERE / "demo_logo.png"   # Annapurna Labs logo, from Wikimedia Commons (File:Annapurna_labs.png)
    html = (HERE / "demo.html").read_text().replace(
        "{{LOGO}}", "data:image/png;base64," + base64.b64encode(logo.read_bytes()).decode() if logo.exists() else "")
    win = webview.create_window("RTL Bench", html=html, js_api=api, width=1560, height=960, min_size=(1240, 760),
                                background_color="#FAFAF7")

    def ready():
        try:   # light title bar to match the UI, even when macOS is in dark mode
            from AppKit import NSApp, NSAppearance
            NSApp.setAppearance_(NSAppearance.appearanceNamed_("NSAppearanceNameAqua"))
        except Exception:
            pass
        if os.environ.get("DEMO_TASK"):   # open a task straight away (for screenshots)
            time.sleep(1.5)
            win.evaluate_js(f"S.group={json.dumps(os.environ['DEMO_TASK'].split('/')[0])};renderGroups();renderList();"
                            f"openTask({json.dumps(os.environ['DEMO_TASK'])})"
                            + (".then(start)" if os.environ.get("DEMO_RUN") == "1" else ""))

    webview.start(ready, debug=os.environ.get("DEMO_DEBUG") == "1")


if __name__ == "__main__":
    main()
