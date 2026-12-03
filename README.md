# rtl_bench

RTL tasks for TrainRTL: an agent gets a spec and starter Verilog, edits it, runs public tests, and is graded by hidden
tests plus Yosys formal equivalence against a reference.

```
rtl_bench/
  tasks/      the tasks, one folder each, grouped by source (spec.md, starter .v, public_tb.v, hidden_tb.v, reference.v, task.json)
  taskgen/    everything that builds tasks: the LLM bug-injection generator (forked from liveverilogeval) and
              harness/, which converts every source into the task format, validates tasks, and grades submissions
  sources/    the open-source designs and benchmarks tasks are built from, each with its upstream license
```

- `tasks/README.md`: the task format, task kinds, and how to grade a submission.
- `taskgen/README.md`: how tasks are generated and how to regenerate or add them.
- `sources/README.md`: where each design collection comes from, its license, and the pinned commit.

## Where the tasks come from

There are 8,498 tasks. They come from two places:

- **Existing public benchmarks**, converted into our task format.
- **Open-source chip designs**, where the tasks are made here by injecting bugs or removing code with Claude.

Every task, whatever its source, passes the same final check before it is kept (see "The final check" below).

### Groups

| Group | Tasks | Where the design came from | How the task was made |
|---|---|---|---|
| `benchls-*` (5 groups) | 7,527 | [RTL-BenchLS](https://github.com/hkust-zhiyao/RTL-BenchLS), an academic benchmark of about 10,000 Verilog designs | One block (an `always`, `assign` or instance) is removed; the agent fills it back in. There is no spec, only the surrounding code. |
| `generated` | 518 | Small open-source designs: FIFOs, UART, I2C, SHA-256, AES, SERV and PicoRV32 parts, verilog-eval problems | The generator (below) changes the design's behaviour and writes a spec for the changed version. |
| `verilog-eval` | 150 | NVIDIA's [verilog-eval](https://github.com/NVlabs/verilog-eval) | Its problem statements are the specs: write the module from scratch. |
| `rtllm` | 45 | [RTLLM](https://github.com/hkust-zhiyao/RTLLM) | Its design descriptions are the specs: write the module from scratch. |
| `github-issues` | 42 | Real bug reports from GitHub repos, collected by RTL-BenchLS | The starter is the code before the real fix; the reference is the code after it. |
| `large` | 216 | Ten real projects: CPUs ([Ibex](https://github.com/lowRISC/ibex), [CV32E40P](https://github.com/openhwgroup/cv32e40p), [SERV](https://github.com/olofk/serv), [PicoRV32](https://github.com/YosysHQ/picorv32), [mor1kx](https://github.com/openrisc/mor1kx)), crypto ([AES](https://github.com/secworks/aes), [SHA-256](https://github.com/secworks/sha256)), peripherals ([I2C](https://github.com/alexforencich/verilog-i2c), [UART](https://github.com/alexforencich/verilog-uart)) and a floating-point unit ([FPnew](https://github.com/openhwgroup/cvfpu)) | 118 repair tasks with 2-4 bugs planted by Sonnet, and 98 implement tasks where one module's body is removed and must be rebuilt from a spec. |

Where the files live:

- `sources/` holds the small designs and the three benchmarks as read-only copies (`sources/README.md` lists each one's
  source, license and pinned commit).
- The big CPUs (Ibex, CV32E40P, mor1kx, FPnew) are cloned from GitHub at pinned commits into
  `~/.cache/rtl_bench_repos` when the converters run; the repos and commits are listed in
  `taskgen/harness/convert_large_repair.py` and `convert_large_implement.py`.
- Every task's `task.json` records its source repo, commit and license.

### How the generated tasks are made

The generator in `taskgen/` is adapted from [LiveVerilogEval](https://github.com/agctute/liveverilogeval). For each
seed design:

1. **Bug ideas:** Sonnet lists ways this particular design could plausibly be wrong.
2. **Mutants:** Sonnet writes one changed version per idea. Yosys must prove each version behaves differently from
   the original and from the others; otherwise it is thrown away.
3. **Spec:** Sonnet writes a spec describing the changed version.
4. **Solvability check:** Haiku sees only the spec and writes the design several times. If none of its attempts is
   formally equivalent, the spec is rejected. The fraction it gets right becomes the difficulty label.

Each mutant gives two tasks. In **repair**, the agent gets the original design and must change it to match the spec.
In **spec-to-RTL**, it writes the design from the spec alone.

### How the large tasks are made

- **Repair** (`taskgen/harness/convert_large_repair.py`)
  - Sonnet proposes bugs as small edits to the real design.
  - Each bug is kept only if the hidden test catches it on its own. Then 2-4 kept bugs are combined into one starter.
  - Sonnet writes the spec from the correct design.
- **Implement** (`taskgen/harness/convert_large_implement.py`)
  - One module's body is removed, leaving only its ports.
  - Sonnet writes a spec that describes only the ports and timing. An automatic check rejects any spec that leaks
    internal names or code.
  - Sonnet must be able to solve the task from that spec; otherwise the spec is rewritten once, and the task is
    dropped if it still fails.

### The final check

`taskgen/harness/export_tasks.py` builds each task folder. A task is kept only if all of these hold:

- the reference (correct answer) compiles;
- the reference passes its own public and hidden tests;
- Yosys proves the reference equivalent to itself, which shows the formal check can finish on this design (designs
  where it cannot are graded by simulation only);
- for repair tasks, the starter **fails**.

Anything else is dropped, so no task has a broken reference or a starter that passes for free.

### Making more tasks

All of it is scripted and repeatable; the commands are in `taskgen/README.md`. There are three ways to add tasks:

1. **New small designs.** Add an open-source Verilog project to `sources/`, then run `prepare_sources.py`, then
   `main.py --profile claude`, then `convert_open_source.py`, then `export_tasks.py`. The `claude` profile runs
   headless Claude Code, so no API keys are needed.
2. **New big designs**, the best route to hard tasks. Add an entry (repo URL, commit, top module, file list) to the
   design list in `convert_large_repair.py` or `convert_large_implement.py`, rerun it, and export. Each new CPU gives
   about 10-20 repair tasks and 10 or more implement tasks.
3. **New benchmarks.** Write a converter in `taskgen/harness/` that turns the benchmark into the intermediate format
   (`taskgen/harness/FORMAT.md`), then export.

Known limits:

- The pipeline reliably produces *correct* tasks, but not reliably *hard* ones. Small and well-known designs come out
  easy; the hard tasks come from big CPUs.
- The big CPUs are tested with random inputs. Program-based tests would let deeper bugs through the filter, but they
  do not exist yet.
- The `benchls-*` tasks have no spec. When the removed block holds arbitrary choices (a clock edge, a magic number),
  nothing in the remaining code determines the answer, so some of them cannot be solved.

## Quick start

```bash
brew install yosys icarus-verilog
python3 taskgen/harness/grade.py tasks/<group>/<task> <dir with your edited files>
```

The harness is standard-library Python. Only the LLM generator needs `taskgen/requirements.txt`.

## Credits

`taskgen/` is adapted from [agctute/liveverilogeval](https://github.com/agctute/liveverilogeval). Task sources:
[RTL-BenchLS](https://github.com/hkust-zhiyao/RTL-BenchLS), [RTLLM](https://github.com/hkust-zhiyao/RTLLM),
[verilog-eval](https://github.com/NVlabs/verilog-eval), the open-source cores listed in `sources/README.md`, and the
large designs linked above.
Each task's `task.json` records its source and license.
