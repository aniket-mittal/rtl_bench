"""
Short human titles for task designs whose folder names come from upstream ids (verilog-eval's `2012_q1g`,
RTLLM's `JC_counter`, and the generated tasks built on them). Haiku (headless `claude -p`, no tools) reads the
spec of one task per design and returns a title such as "4-input Karnaugh map" or "64-bit Johnson counter".
Cached in taskgen/runs/task_titles.json (design key -> title); the demo app shows these titles.

  python3 title_tasks.py [--jobs 6] [--batch 25]
"""
import argparse
import json
import re
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from name_designs import CLAUDE  # same headless CLI binary
import subprocess

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
TASKS = REPO / "tasks"
OUT = REPO / "taskgen/runs/task_titles.json"
GROUPS = ("verilog-eval", "rtllm", "generated")

PROMPT = """You title hardware design tasks. For each design below (id, then the start of its spec), reply with a
short, plain English title of 2 to 6 words saying what the hardware is, the way a datasheet would name it,
e.g. "4-input Karnaugh map", "64-bit Johnson counter", "Serial-to-parallel converter", "Lemmings walker FSM",
"8-bit ripple-carry adder". Sentence case, no ids, no quotes, no trailing period, never the words "module" or
"Verilog". Reply with only a JSON object mapping each id to its title.

"""


def design_key(path):
    """generated/repair-2012_q1g-bug1 -> 2012_q1g ; rtllm/spec2rtl-JC_counter -> JC_counter"""
    name = path.split("/", 1)[1]
    return re.sub(r"-bug\d+$", "", re.sub(r"^(repair|spec2rtl)-", "", name))


def spec_excerpt(task_dir):
    text = (task_dir / "spec.md").read_text(errors="replace")
    text = text.split("\n## Files")[0]
    return "\n".join(l for l in text.splitlines() if l.strip())[:1400]


def ask(batch):
    text = PROMPT + "\n\n".join(f"### id: {k}\n{s}" for k, s in batch)
    for _ in range(3):
        try:
            r = subprocess.run([CLAUDE, "-p", "--model", "haiku", "--tools", "", "--no-session-persistence",
                                "--strict-mcp-config", "--setting-sources", ""],
                               input=text, capture_output=True, text=True, timeout=300, cwd="/tmp")
            got = json.loads(r.stdout[r.stdout.find("{"): r.stdout.rfind("}") + 1])
            return {k: str(got[k]).strip().rstrip(".") for k, _ in batch if got.get(k)}
        except (subprocess.TimeoutExpired, ValueError):
            continue
    return {}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--jobs", type=int, default=6)
    ap.add_argument("--batch", type=int, default=25)
    a = ap.parse_args()
    titles = json.loads(OUT.read_text()) if OUT.exists() else {}
    todo = {}
    paths = [json.loads(l)["task"] for l in (TASKS / "index.jsonl").read_text().splitlines() if l.strip()]
    # title from the upstream spec when there is one: generated specs describe the injected bug
    paths.sort(key=lambda p: p.startswith("generated/"))
    for path in paths:
        if path.split("/")[0] not in GROUPS:
            continue
        k = design_key(path)
        if k in titles or k in todo:
            continue
        todo[k] = spec_excerpt(TASKS / path)
    items = list(todo.items())
    batches = [items[i:i + a.batch] for i in range(0, len(items), a.batch)]
    print(f"{len(titles)} cached, {len(items)} to title in {len(batches)} batches", flush=True)
    with ThreadPoolExecutor(a.jobs) as ex:
        for got in ex.map(ask, batches):
            titles.update(got)
            OUT.write_text(json.dumps(titles, indent=0, sort_keys=True) + "\n")
    print(f"done: {len(titles)} titled, {sum(1 for k, _ in items if k not in titles)} missing")


if __name__ == "__main__":
    sys.exit(main())
