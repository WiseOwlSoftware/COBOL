#!/usr/bin/env python3
"""cli.py — THE `pipeline` COMMAND (DESIGN-pipeline.md section 5). Its verbs are the pipeline's own commands; this file
carries the verbs built so far.

    python scripts/pipeline/cli.py run --cases <case> [<case> …] [--repeat N]   # test cases, under the governor
    python scripts/pipeline/cli.py run --build [--repeat N] -- <command> [args…] # a reproduction or a stress run
    python scripts/pipeline/cli.py gate [--worktree <path>] [--base <sha>]       # the gate of a worktree (validation)

`pipeline run` (section 5.6, the `run` class) is the one way an agent or a person at a tool call builds and tests: the
PreToolUse hook refuses every command `run_rule.refused` names outside it. It governs this process (`capacity.govern`:
BelowNormal, the CPU hard cap of the host's budget, inherited by every process it starts), takes a slot of the run pool
(`capacity.hold("run", …)`) and holds it until every step has run, then prints one verdict line:

    === PIPELINE RUN: GREEN (<n> step(s), <repeat> round(s))
    === PIPELINE RUN: RED (<the first failing step and its exit code>)

A CASE is `<target>[:<filter>]`, a test target of scripts/build_targets.json (`kind: test`) run as `dotnet test
<its project>` with `--filter <filter>` when one is given (a filter term with no property matches nothing and is refused,
`run_rule.bare_filter_terms`), or `selftest:<path>`, one self-test run by the self-tests' runner (`--only <path>`).
`--build` builds the solution first. After `--`, one COMMAND, run as given in the repository root; a command the run
rule refuses is refused here too (use `--cases` or `--build`), so `pipeline run` is no second way around it. `--repeat N`
runs the whole list N times and stops at the first red round (a stress run).

`pipeline gate` (DESIGN-pipeline.md sections 5.1 and 5.6) is the gate as the pipeline's stage: validation is the
pipeline's, so its gate is a pipeline verb. It governs this process (BelowNormal, the host's CPU cap, inherited by the
detached gate and everything it starts) and runs the worktree's OWN `scripts/gate.py` in the worktree (`--worktree`,
default this checkout), followed to its verdict, whose exit code it returns; the gate's build and test hosts hold a slot
of the governor's `gate` class (`gate_host.Host.take_slot`, `capacity.hold("gate", …)`). The run rule keeps refusing
`build-local` and `gate.py` at a tool call, so this verb is the one way a session starts a gate.
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
from dataclasses import dataclass
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.append(str(REPO / "scripts"))
import capacity  # noqa: E402  (this directory's: the governor)
import run_rule  # noqa: E402  (this directory's: what only `pipeline run` may start)
from standard_streams import ensure_utf8  # noqa: E402

TARGETS = REPO / "scripts" / "build_targets.json"
SOLUTION = "WiseOwl.Cobol.sln"
SELFTEST = "selftest"
VERDICT = "=== PIPELINE RUN: "


@dataclass(frozen=True)
class Step:
    """One command `pipeline run` runs, and how its verdict line names it."""
    name: str
    argv: tuple[str, ...]


def test_projects(targets: Path = TARGETS) -> dict[str, str]:
    """Each test target of the build targets file and its project directory."""
    data = json.loads(targets.read_text(encoding="utf-8"))
    return {name: t["project"] for name, t in data["targets"].items() if t.get("kind") == "test"}


def case_step(case: str, projects: dict[str, str]) -> Step:
    """The step that runs `case` (the module docstring, A CASE). ValueError for a case it cannot run."""
    target, _, rest = case.partition(":")
    if target == SELFTEST:
        if not rest:
            raise ValueError(f"case {case!r}: name the self-test, `{SELFTEST}:<path>`")
        return Step(case, (sys.executable, "scripts/self_tests.py", "--only", rest))
    if target not in projects:
        raise ValueError(f"case {case!r}: {target!r} is no test target of {TARGETS.relative_to(REPO).as_posix()} "
                         f"({', '.join(sorted(projects))}) and not `{SELFTEST}:<path>`")
    if bare := run_rule.bare_filter_terms(rest):
        raise ValueError(f"case {case!r}: filter term(s) {bare} name no property, so they match nothing and the run "
                         "passes having run no test; write `FullyQualifiedName~X` for every term")
    return Step(case, ("dotnet", "test", projects[target], *(("--filter", rest) if rest else ())))


def plan(cases: list[str], build: bool, command: list[str], projects: dict[str, str]) -> list[Step]:
    """Every step of one round, in order: the build, the cases, the command. ValueError when there is nothing to run or
    the command is one only `--cases` or `--build` may start."""
    if command and (started := run_rule.refused(command)) is not None:
        raise ValueError(f"the command starts `{started}`: run test cases with `--cases`, and build with `--build`")
    steps = [Step("build", ("dotnet", "build", SOLUTION))] if build else []
    steps += [case_step(c, projects) for c in cases]
    if command:
        steps.append(Step(" ".join(command)[:120], tuple(command)))
    if not steps:
        raise ValueError("nothing to run: give `--cases`, `--build` or a command after `--`")
    return steps


def run(steps: list[Step], repeat: int, slot: capacity.Slot, say=lambda s: print(s, flush=True)) -> int:
    """Run every step `repeat` times inside `slot`, in the repository root; stop at the first red. The verdict line."""
    for round_ in range(1, repeat + 1):
        for step in steps:
            say(f"pipeline run: round {round_} of {repeat}: {step.name}")
            started = time.monotonic()
            rc = subprocess.run(list(step.argv), cwd=REPO, **slot.spawn_kwargs()).returncode
            if rc != 0:
                say(f"{VERDICT}RED ({step.name} exited {rc} in round {round_} of {repeat}, "
                    f"{time.monotonic() - started:.0f} s)")
                return 1
    say(f"{VERDICT}GREEN ({len(steps)} step(s), {repeat} round(s))")
    return 0


def _cmd_run(args: argparse.Namespace) -> int:
    command = args.command[1:] if args.command[:1] == ["--"] else args.command
    if args.repeat < 1:
        raise ValueError(f"--repeat {args.repeat}: at least 1")
    steps = plan(args.cases or [], args.build, command, test_projects())
    label = args.label or f"pipeline run {' '.join(s.name for s in steps)}"[:120]
    with capacity.hold("run", label, say=lambda s: print(s, flush=True), root=args.slot_dir) as slot:
        return run(steps, args.repeat, slot)


#: The gate a worktree carries, by its path in the worktree: `pipeline gate` runs the worktree's own copy.
GATE_SCRIPT = ("scripts", "gate.py")


def gate_argv(worktree: Path, base: str | None) -> list[str]:
    """The command that runs `worktree`'s own gate (the module docstring, `pipeline gate`). ValueError when `worktree`
    carries no gate."""
    script = worktree.joinpath(*GATE_SCRIPT)
    if not script.is_file():
        raise ValueError(f"{worktree} carries no {'/'.join(GATE_SCRIPT)}: give --worktree a checkout of this repository")
    return [sys.executable, str(script), *(("--base", base) if base else ())]


def _cmd_gate(args: argparse.Namespace) -> int:
    worktree = (args.worktree or REPO).resolve()
    argv = gate_argv(worktree, args.base)
    capacity.govern()
    print(f"pipeline gate: {worktree} (governed: BelowNormal under the host's CPU cap; the gate class holds its slot)",
          flush=True)
    return subprocess.run(argv, cwd=worktree).returncode


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(prog="pipeline", description=__doc__.split("\n")[0])
    sub = ap.add_subparsers(dest="verb", required=True)
    r = sub.add_parser("run", help="build and test under the governor (DESIGN-pipeline.md section 5.6)")
    r.add_argument("--cases", nargs="+", metavar="CASE", help="`<target>[:<filter>]` or `selftest:<path>`")
    r.add_argument("--build", action="store_true", help=f"build {SOLUTION} first")
    r.add_argument("--repeat", type=int, default=1, help="run every step N times, stopping at the first red")
    r.add_argument("--label", help="who holds the run slot, as `capacity.py status` shows it")
    r.add_argument("--slot-dir", type=Path, help=argparse.SUPPRESS)   # a test's own slot directory
    r.add_argument("command", nargs=argparse.REMAINDER, help="after `--`: one command, run as given")
    g = sub.add_parser("gate", help="the gate of a worktree, governed (DESIGN-pipeline.md sections 5.1, 5.6)")
    g.add_argument("--worktree", type=Path, help="the checkout to gate (default: this one); its own gate runs")
    g.add_argument("--base", help="the change's cut point (default: the gate's, git merge-base HEAD origin/main)")
    args = ap.parse_args(argv)
    try:
        return _cmd_gate(args) if args.verb == "gate" else _cmd_run(args)
    except ValueError as e:
        print(f"pipeline {args.verb}: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
