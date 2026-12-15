#!/usr/bin/env python3
"""gate_watchdog.py - THE GATE'S HANG WATCHDOG (docs/rearchitecture/DESIGN-test-build-ci.md section 3.14.16): a test
host whose tree has used next to no CPU, and whose files have not moved, over a window its own assembly's committed weights set is
HUNG. The watchdog says so, the host samples the tree's stacks (`dotnet-stack report`), the tree is killed and the test is named.

WHY. A gate can print `tests running, 2 of 3 test host(s) finished` for hours while a Unit host sits at 0 CPU in one
blocked test. `Host.run_host` waits on the host with a bound, so the gate, and through the train lane's one-train cycle
every landing, does not wait for ever; a hand kill would read RED and the train lane's attribution would blame
the train's one member for a failure its diff cannot reach.

THE RULE.
  * The WINDOW (`window_for`): HANG_FACTOR times the heaviest class of the host's assembly in the committed weights file
    (tests/_shared/test-weights.json, each class's median merge-group seconds, scripts/shard_weights.py). No case of a class
    can wait longer than the whole class takes, so a stretch the heaviest class could hold, stretched by load, is never
    read as a hang; and the window grows with the suite, never a fixed wall-clock limit.
  * IDLE: the tree's CPU (`process_job.ProcessJob.cpu_seconds`, every member's, the test host's child processes' included)
    rose by at most IDLE_CPU_FRACTION of one core over the window, and no PROGRESS file (the host's log, trx and
    observation log) changed size or time. A host starved by load still runs (Windows boosts a starved thread every few
    seconds), so it uses CPU above that floor; a host blocked in a wait uses none (measured: a .NET process blocked in
    `WaitOne` used 0.0 s in 20 s). A tree whose CPU cannot be read is never judged HUNG: the watchdog says so once.
  * The TEST (`named_tests`): the outermost frame of a test assembly (`WiseOwl.Cobol.Tests.*`, less the shared gate
    framework) on each sampled thread, the frame the test framework invoked; the CODE (`stack_modules`): every repository
    assembly on those threads, which the train lane reads to decide which members' diffs can reach the hang."""
from __future__ import annotations

import json
import re
import time
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Callable

#: How many times the heaviest class's merge-group median the window is: the gate runs its hosts side by side under
#: other gates' load, which the merge group's runners do not share.
HANG_FACTOR = 4.0
#: The CPU a tree may use over the window, as a fraction of one core, and still be idle (0.1 %: 0.28 s over Unit's window).
IDLE_CPU_FRACTION = 0.001
#: How often the watchdog reads the tree and the progress files.
POLL_S = 5.0

#: A frame of a `dotnet-stack report`: `<module>!<namespace>.<type>.<method>(<arguments>)`.
FRAME = re.compile(r"^\s+(?P<module>[A-Za-z_][\w.]*)!(?P<frame>[^(]+)")
#: The repository's own assemblies (src/ and tests/ project names).
OWN = re.compile(r"^WiseOwl\.Cobol(\.|$)")
#: A test assembly's module; its shared gate framework (tests/_shared/Gate/) is no test.
TEST_MODULE = re.compile(r"^WiseOwl\.Cobol\.Tests\.")
NOT_A_TEST = ("WiseOwl.Cobol.Tests.Shared.Gate.",)


@dataclass(frozen=True)
class Window:
    """How long a host may be idle before it is HUNG, and why that long."""
    seconds: float
    why: str


def window_for(asm: str, weights: Path) -> Window:
    """The idle window of `asm`'s host: HANG_FACTOR times its heaviest class in `weights`. Raises ValueError when the
    weights file has no measurement of the assembly: the gate cannot bound a host it has no measurement of, and says so."""
    try:
        classes = json.loads(weights.read_text(encoding="utf-8"))["assemblies"][asm]
        name, heaviest = max(classes.items(), key=lambda kv: float(kv[1]))
    except (OSError, ValueError, KeyError, TypeError) as e:
        raise ValueError(f"{weights.name} gives no class weight for {asm} ({type(e).__name__}: {e})") from None
    return Window(round(HANG_FACTOR * float(heaviest), 1),
                  f"{HANG_FACTOR:g} x {float(heaviest):g} s, {name.rsplit('.', 1)[-1]}'s merge-group median in {weights.name}")


@dataclass
class Hang:
    """A HUNG host: its file stem, the window and what it read over it, the tree's pids, the tests, repository assemblies
    and their directories its stacks name, the stacks file's name in the run directory, and why no stacks were found
    ("" when they were)."""
    name: str
    window_s: float
    window_why: str
    idle_s: float
    cpu_s: float
    pids: list[int] = field(default_factory=list)
    tests: list[str] = field(default_factory=list)
    modules: list[str] = field(default_factory=list)
    paths: list[str] = field(default_factory=list)   # the repository directories of `modules` (`module_paths`)
    stacks: str = ""
    sampled: str = ""

    def record(self) -> dict:
        return asdict(self)

    def said(self) -> str:
        tests = ", ".join(self.tests) if self.tests else "no test frame on its stacks (" + (self.sampled or "an awaited test holds no thread") + ")"
        return (f"{self.name} HUNG: {tests}; its tree used {self.cpu_s:.2f} s CPU and wrote nothing for {self.idle_s:.0f} s "
                f"(window {self.window_s:g} s = {self.window_why}); stacks in {self.stacks or '(none)'}")


class Watchdog:
    """Waits on one host's tree (`wait`) and answers its exit code, or None when the tree went idle for the window."""

    def __init__(self, window: Window, poll_s: float = POLL_S, clock: Callable[[], float] = time.monotonic,
                 sleep: Callable[[float], None] = time.sleep):
        self.window, self.poll_s, self.clock, self.sleep = window, poll_s, clock, sleep
        self.idle_s = 0.0
        self.cpu_s = 0.0

    @staticmethod
    def progress(paths: list[Path]) -> tuple:
        """What the host has written: each progress file's size and modification time (None while it is absent)."""
        out = []
        for p in paths:
            try:
                st = p.stat()
                out.append((st.st_size, st.st_mtime_ns))
            except OSError:
                out.append(None)
        return tuple(out)

    def wait(self, poll: Callable[[], int | None], cpu: Callable[[], float | None], paths: list[Path],
             say: Callable[[str], None]) -> int | None:
        """`poll` the root's exit code (None while it runs) until it ends, and return it; or return None once the tree's
        CPU (`cpu`) rose by at most IDLE_CPU_FRACTION of the idle stretch and no file of `paths` moved for the whole
        window (module doc). A CPU reading of None turns the judgement off for this host, said once."""
        since, base_cpu, seen = self.clock(), cpu(), self.progress(paths)
        blind = base_cpu is None
        if blind:
            say("build-local: ⚠ the test host's CPU cannot be read, so its hang watchdog is off (kb/Work PB6487)")
        while (rc := poll()) is None:
            self.sleep(self.poll_s)
            if blind:
                continue
            now, used, moved = self.clock(), cpu(), self.progress(paths)
            if used is None or moved != seen or used - base_cpu > IDLE_CPU_FRACTION * max(now - since, self.poll_s):
                since, base_cpu, seen = now, (used if used is not None else base_cpu), moved
                continue
            if now - since >= self.window.seconds:
                self.idle_s, self.cpu_s = round(now - since, 1), round(used - base_cpu, 3)
                return None
        return rc


def named_tests(stacks: str) -> list[str]:
    """The tests a `dotnet-stack report` shows running: on each thread, its outermost frame of a test assembly that is
    no gate framework frame, as `<namespace>.<type>.<method>` (an async test's state machine `<type>+<<method>>d__N.MoveNext`
    read as its method). In thread order, each once."""
    found: list[str] = []
    for thread in re.split(r"(?m)^Thread \(", stacks)[1:]:
        outer = None
        for line in thread.splitlines():
            m = FRAME.match(line)
            if m and TEST_MODULE.match(m["module"]) and not m["frame"].startswith(NOT_A_TEST):
                outer = m["frame"]
        if outer is not None and (name := _method(outer)) not in found:
            found.append(name)
    return found


def stack_modules(stacks: str) -> list[str]:
    """Every repository assembly on a thread that runs a test (`named_tests`'s threads), sorted: the code the hang is in."""
    modules: set[str] = set()
    for thread in re.split(r"(?m)^Thread \(", stacks)[1:]:
        frames = [m for line in thread.splitlines() if (m := FRAME.match(line))]
        if any(TEST_MODULE.match(m["module"]) and not m["frame"].startswith(NOT_A_TEST) for m in frames):
            modules |= {m["module"] for m in frames if OWN.match(m["module"])}
    return sorted(modules)


def _method(frame: str) -> str:
    """`N.T+<M>d__3.MoveNext` -> `N.T.M`; `N.T.M` as it is; a nested type's `+` read as `.`."""
    frame = frame.strip()
    if (m := re.match(r"^(?P<type>.+)\+<(?P<method>[^>]+)>d__\d+\.MoveNext$", frame)) is not None:
        return f"{m['type'].replace('+', '.')}.{m['method']}"
    return frame.replace("+", ".")


def module_paths(modules: list[str], repo: Path) -> list[str]:
    """The repository directories the `modules` are built from (`src/<module>/` or `tests/<module>/`), each with a slash,
    and `tests/_shared/` when a test assembly is among them (every test project links it): the paths a train member's
    diff must touch to reach the hang, the evidence the train lane journals with a HUNG gate (train_lane.py `read_gate`).
    A module with no project directory names nothing."""
    paths: list[str] = []
    for m in modules:
        for root in ("src", "tests"):
            if (repo / root / m).is_dir():
                paths.append(f"{root}/{m}/")
    if any(TEST_MODULE.match(m) for m in modules):
        paths.append("tests/_shared/")
    return sorted(set(paths))
