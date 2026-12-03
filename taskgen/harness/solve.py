"""
Run an agent on tasks and grade what it leaves behind (agent eval, for measuring task difficulty).

  python3 solve.py --backend claude:haiku --sample 10 --seed 0            # ~10 tasks per group from tasks/index.jsonl
  python3 solve.py --backend claude:haiku tasks/generated/repair-foo-bug1  # explicit task folders
  python3 solve.py --backend openai:Qwen/Qwen3-32B --sample 5 --attempts 4

For each attempt: copy only the files in task.json files.agent into a fresh temp workspace outside the repo, run the
agent there with the task prompt, then grade the workspace with grade.grade(). Hidden files (hidden_tb.v, reference*,
task.json) never enter the workspace. One JSONL row per attempt goes to taskgen/runs/eval_<backend>_<date>.jsonl
(or --out); the agent transcript of each attempt goes to <out stem>_logs/<task>__<k>.jsonl.

Backends (--backend <kind>:<model>):
  claude:<model>  headless Claude Code (~/.local/bin/claude, or $CLAUDE_BIN) in the default permission mode with a
                  narrow allowlist: file tools, and Bash only for iverilog/vvp/yosys/ls/cat. Anything else is denied.
  openai:<model>  minimal tool-calling loop against an OpenAI-compatible chat endpoint ($OPENAI_BASE_URL,
                  $OPENAI_API_KEY), e.g. vLLM or Bedrock. Tools: read_file, write_file, list_files, run (iverilog, vvp,
                  yosys only), all confined to the workspace. Not yet tried against a live endpoint.

Limits come from task.json: max_agent_steps -> max turns, wall_time_s -> agent timeout, tool_timeout_s -> per command.
"""
import argparse
import datetime
import json
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import urllib.error
import urllib.request
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from grade import grade  # noqa: E402

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
TASKS = REPO / "tasks"
RUNS = REPO / "taskgen" / "runs"
MAX_JOBS = 6
CLAUDE_BIN = os.environ.get("CLAUDE_BIN", str(Path.home() / ".local/bin/claude"))
SIM_TOOLS = ("iverilog", "vvp", "yosys")

PROMPT = """You are working on an RTL (Verilog) task in the current directory.

Read spec.md: it says what to build or fix and which file(s) to edit. Edit only the editable file(s) it names
({editable}), keeping the module name and ports unchanged; do not modify the testbench. You may run iverilog, vvp and
yosys, including the public tests described in spec.md (public_tb.v). Passing the public tests is necessary but not
sufficient: the design is also graded by hidden tests and a formal equivalence check against the spec. When you are
done, leave the final design in the editable file(s) and stop."""


# ----------------------------------------------------------------------------------------------- workspace

def agent_files(task_dir):
    meta = json.loads((task_dir / "task.json").read_text())
    hidden = set(meta["files"].get("hidden", [])) | {"task.json", "hidden_tb.v"} | set(meta["files"].get("reference", {}).values())
    files = [f for f in meta["files"]["agent"] if f not in hidden and not Path(f).name.startswith("reference")]
    return meta, files


def make_workspace(task_dir, files):
    ws = Path(tempfile.mkdtemp(prefix="rtlsolve_"))   # under $TMPDIR, outside the repo
    for f in files:
        dst = ws / f
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(task_dir / f, dst)
    return ws


# ----------------------------------------------------------------------------------------------- claude backend

def run_claude(model, ws, prompt, max_turns, wall_s, tool_timeout_s, log_path):
    """Headless Claude Code in ws. Default permission mode + allowlist; stream-json so the transcript can be kept."""
    # file writes are scoped to the workspace (./** is relative to cwd); unscoped Write let the agent write anywhere
    allowed = "Read,Edit(./**),Write(./**),Glob,Grep," + ",".join(f"Bash({t}:*)" for t in SIM_TOOLS + ("ls", "cat"))
    # keep file tools off the repo (hidden files live there); the workspace has no path back to it anyway
    denied = ",".join(f"{t}(/{REPO}/**)" for t in ("Read", "Grep", "Glob", "Edit", "Write"))
    cmd = [CLAUDE_BIN, "-p", "--model", model, "--max-turns", str(max_turns), "--no-session-persistence",
           "--strict-mcp-config", "--setting-sources", "", "--tools", "Read,Edit,Write,Glob,Grep,Bash",
           "--output-format", "stream-json", "--verbose",
           "--allowedTools", allowed, "--disallowedTools", denied]
    env = dict(os.environ, BASH_DEFAULT_TIMEOUT_MS=str(int(tool_timeout_s * 1000)),
               BASH_MAX_TIMEOUT_MS=str(int(tool_timeout_s * 1000)))
    t0 = time.time()
    timed_out = False
    try:
        p = subprocess.run(cmd, input=prompt, cwd=ws, capture_output=True, text=True, timeout=wall_s, env=env)
        out, err, rc = p.stdout, p.stderr, p.returncode
    except subprocess.TimeoutExpired as e:
        out = e.stdout.decode() if isinstance(e.stdout, bytes) else (e.stdout or "")
        err, rc, timed_out = "agent timeout", None, True
    wall = time.time() - t0
    log_path.write_text(out + ("\n" + json.dumps({"type": "stderr", "text": err[-2000:]}) if err else ""))
    info = {"turns": None, "cost_usd": None, "agent_status": "timeout" if timed_out else f"exit {rc}",
            "denied": 0, "agent_wall_s": round(wall, 1)}
    tool_calls = 0
    for line in out.splitlines():
        try:
            ev = json.loads(line)
        except ValueError:
            continue
        if ev.get("type") == "assistant":
            tool_calls += sum(1 for c in ev.get("message", {}).get("content", []) if c.get("type") == "tool_use")
        if ev.get("type") == "result":
            info["turns"] = ev.get("num_turns")
            info["cost_usd"] = ev.get("total_cost_usd")
            info["agent_status"] = ev.get("subtype", info["agent_status"])
            info["denied"] = len(ev.get("permission_denials") or [])
    info["tool_calls"] = tool_calls
    return info


# ----------------------------------------------------------------------------------------------- openai backend

OPENAI_TOOLS = [
    {"type": "function", "function": {
        "name": "list_files", "description": "List files in the workspace.",
        "parameters": {"type": "object", "properties": {}}}},
    {"type": "function", "function": {
        "name": "read_file", "description": "Read a file in the workspace.",
        "parameters": {"type": "object", "properties": {"path": {"type": "string"}}, "required": ["path"]}}},
    {"type": "function", "function": {
        "name": "write_file", "description": "Overwrite a file in the workspace with new content.",
        "parameters": {"type": "object", "properties": {"path": {"type": "string"}, "content": {"type": "string"}},
                       "required": ["path", "content"]}}},
    {"type": "function", "function": {
        "name": "run", "description": "Run one command in the workspace. Only iverilog, vvp and yosys are allowed; "
                                      "chain them with && (no other shell syntax).",
        "parameters": {"type": "object", "properties": {"command": {"type": "string"}}, "required": ["command"]}}},
]


def _confine(ws, rel):
    p = (ws / rel).resolve()
    if p != ws.resolve() and ws.resolve() not in p.parents:
        raise ValueError(f"path outside workspace: {rel}")
    return p


def _tool(ws, name, args, tool_timeout_s):
    try:
        if name == "list_files":
            return "\n".join(str(p.relative_to(ws)) for p in sorted(ws.rglob("*")) if p.is_file())
        if name == "read_file":
            return _confine(ws, args["path"]).read_text(errors="replace")[:60000]
        if name == "write_file":
            p = _confine(ws, args["path"])
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(args["content"])
            return f"wrote {len(args['content'])} bytes to {args['path']}"
        if name == "run":
            out = []
            for part in args["command"].split("&&"):
                argv = shlex.split(part)
                if not argv or argv[0] not in SIM_TOOLS:
                    return f"denied: only {', '.join(SIM_TOOLS)} may be run"
                for a in argv[1:]:   # file arguments must stay in the workspace
                    if not a.startswith("-") and ("/" in a or a.startswith("..")):
                        _confine(ws, a)
                r = subprocess.run(argv, cwd=ws, capture_output=True, text=True, timeout=tool_timeout_s)
                out.append(f"$ {part.strip()}\n{r.stdout}{r.stderr}[exit {r.returncode}]")
                if r.returncode:
                    break
            return "\n".join(out)[-20000:]
        return f"unknown tool {name}"
    except Exception as e:   # tool errors go back to the model
        return f"error: {e}"


def _chat(base, key, body, timeout):
    req = urllib.request.Request(base.rstrip("/") + "/chat/completions", data=json.dumps(body).encode(),
                                 headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read())


def run_openai(model, ws, prompt, max_turns, wall_s, tool_timeout_s, log_path):
    """One chat request per turn; each tool call is executed and answered until the model stops calling tools."""
    base = os.environ.get("OPENAI_BASE_URL", "http://localhost:8000/v1")
    key = os.environ.get("OPENAI_API_KEY", "EMPTY")
    msgs = [{"role": "user", "content": prompt}]
    t0, turns, status, usage = time.time(), 0, "max_turns", {"prompt_tokens": 0, "completion_tokens": 0}
    with log_path.open("w") as log:
        while turns < max_turns:
            if time.time() - t0 > wall_s:
                status = "timeout"
                break
            turns += 1
            try:
                resp = _chat(base, key, {"model": model, "messages": msgs, "tools": OPENAI_TOOLS},
                             timeout=max(30, wall_s - (time.time() - t0)))
            except (urllib.error.URLError, TimeoutError, ValueError) as e:
                status = f"api error: {e}"
                break
            for k in usage:
                usage[k] += (resp.get("usage") or {}).get(k, 0)
            msg = resp["choices"][0]["message"]
            msgs.append({k: v for k, v in msg.items() if k in ("role", "content", "tool_calls")})
            log.write(json.dumps({"type": "assistant", "message": msg}) + "\n")
            calls = msg.get("tool_calls") or []
            if not calls:
                status = "success"
                break
            for c in calls:
                try:
                    args = json.loads(c["function"].get("arguments") or "{}")
                except ValueError:
                    args = {}
                result = _tool(ws, c["function"]["name"], args, tool_timeout_s)
                msgs.append({"role": "tool", "tool_call_id": c["id"], "content": result})
                log.write(json.dumps({"type": "tool", "name": c["function"]["name"], "args": args,
                                      "result": result[-2000:]}) + "\n")
    return {"turns": turns, "cost_usd": None, "agent_status": status, "denied": 0,
            "agent_wall_s": round(time.time() - t0, 1), "tokens": usage}


BACKENDS = {"claude": run_claude, "openai": run_openai}


# ----------------------------------------------------------------------------------------------- driver

def attempt(task_dir, backend, k, log_dir, keep):
    kind, model = backend.split(":", 1)
    meta, files = agent_files(task_dir)
    lim = meta.get("limits", {})
    ws = make_workspace(task_dir, files)
    tid = meta["task_id"]
    row = {"task": tid, "group": tid.split("/")[0], "kind": meta["kind"], "difficulty": meta.get("difficulty"),
           "verification": meta["grading"].get("verification"), "backend": backend, "attempt": k}
    t0 = time.time()
    try:
        prompt = PROMPT.format(editable=", ".join(meta["files"]["editable"]))
        log_path = log_dir / f"{tid.replace('/', '__')}__{k}.jsonl"
        row.update(BACKENDS[kind](model, ws, prompt, int(lim.get("max_agent_steps", 50)),
                                  float(lim.get("wall_time_s", 1800)), float(lim.get("tool_timeout_s", 120)), log_path))
        g = grade(task_dir, ws, synth=False)
        row.update({"reward": g["reward"], "compiled": g["compiled"], "public": g["public"], "hidden": g["hidden"],
                    "formal": g["formal"]})
        if g.get("error"):
            row["grade_error"] = g["error"]
        for k in ("compile_log", "public_log", "hidden_log", "formal_detail"):   # short, for failure triage
            if g.get(k):
                row[k] = str(g[k])[-400:]
        # did the agent leave the testbench alone?
        row["tb_modified"] = any((ws / f).read_bytes() != (task_dir / f).read_bytes()
                                 for f in meta["files"].get("public", []) if (ws / f).exists())
    except Exception as e:
        row.update({"reward": 0.0, "error": f"{type(e).__name__}: {e}"})
    row["wall_s"] = round(time.time() - t0, 1)
    if keep:
        row["workspace"] = str(ws)
    else:
        shutil.rmtree(ws, ignore_errors=True)
    return row


def sample_tasks(n, seed, groups=None):
    """n tasks per group from tasks/index.jsonl, spread evenly over kinds within a group."""
    by = defaultdict(lambda: defaultdict(list))
    for line in (TASKS / "index.jsonl").read_text().splitlines():
        r = json.loads(line)
        g = r["task"].split("/")[0]
        if groups and g not in groups:
            continue
        by[g][r["kind"]].append(r["task"])
    rng = random.Random(seed)
    out = []
    for g in sorted(by):
        pools = [rng.sample(v, len(v)) for _, v in sorted(by[g].items())]
        picked, i = [], 0
        while len(picked) < n and any(pools):
            if pools[i % len(pools)]:
                picked.append(pools[i % len(pools)].pop())
            i += 1
        out += picked
    return [TASKS / t for t in out]


def summarize(rows):
    def med(xs):
        xs = sorted(x for x in xs if x is not None)
        return xs[len(xs) // 2] if xs else None
    by = defaultdict(list)
    for r in rows:
        by[(r["group"], r["kind"])].append(r)
    print(f"\n{'group':22} {'kind':12} {'n':>3} {'solved':>6} {'rate':>5} {'med turns':>9} {'med s':>6}")
    for (g, kd), rs in sorted(by.items()):
        s = sum(r.get("reward", 0) for r in rs)
        print(f"{g:22} {kd:12} {len(rs):3d} {s:6.0f} {s / len(rs):5.2f} {str(med(r.get('turns') for r in rs)):>9} "
              f"{str(med(r.get('wall_s') for r in rs)):>6}")
    s = sum(r.get("reward", 0) for r in rows)
    cost = sum(r.get("cost_usd") or 0 for r in rows)
    print(f"{'all':35} {len(rows):3d} {s:6.0f} {s / max(1, len(rows)):5.2f} {str(med(r.get('turns') for r in rows)):>9} "
          f"{str(med(r.get('wall_s') for r in rows)):>6}   cost ${cost:.2f}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("tasks", nargs="*", help="task folders (default: --sample from tasks/index.jsonl)")
    ap.add_argument("--backend", default="claude:haiku", help="claude:<model> or openai:<model>")
    ap.add_argument("--sample", type=int, help="tasks per group, stratified by group (and kind within a group)")
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--groups", nargs="*", help="limit --sample to these groups")
    ap.add_argument("--attempts", type=int, default=1)
    ap.add_argument("--jobs", type=int, default=4, help=f"parallel attempts (max {MAX_JOBS})")
    ap.add_argument("--out", help="results JSONL (default taskgen/runs/eval_<backend>_<date>.jsonl, appended)")
    ap.add_argument("--keep", action="store_true", help="keep workspaces (path recorded in each row)")
    a = ap.parse_args()
    if a.backend.split(":")[0] not in BACKENDS or ":" not in a.backend:
        ap.error(f"--backend must be <{'|'.join(BACKENDS)}>:<model>")
    tasks = [Path(t).resolve() for t in a.tasks]
    if a.sample:
        tasks += sample_tasks(a.sample, a.seed, a.groups)
    if not tasks:
        ap.error("give task folders or --sample N")
    jobs = max(1, min(a.jobs, MAX_JOBS))
    tag = re.sub(r"[^A-Za-z0-9._-]+", "-", a.backend.replace(":", "_"))
    out = Path(a.out) if a.out else RUNS / f"eval_{tag}_{datetime.date.today():%Y%m%d}.jsonl"
    log_dir = out.with_name(out.stem + "_logs")
    log_dir.mkdir(parents=True, exist_ok=True)
    print(f"{len(tasks)} tasks x {a.attempts} attempts, {jobs} jobs, backend {a.backend} -> {out}", flush=True)

    rows, lock = [], threading.Lock()
    with ThreadPoolExecutor(jobs) as ex, out.open("a") as fh:
        futs = [ex.submit(attempt, t, a.backend, k, log_dir, a.keep) for t in tasks for k in range(a.attempts)]
        for f in as_completed(futs):
            r = f.result()
            with lock:
                rows.append(r)
                fh.write(json.dumps(r) + "\n")
                fh.flush()
            print(f"[{len(rows)}/{len(futs)}] {r['task']} reward={r.get('reward')} turns={r.get('turns')} "
                  f"{r.get('wall_s')}s {r.get('agent_status', r.get('error', ''))}", flush=True)
    summarize(rows)


if __name__ == "__main__":
    main()
