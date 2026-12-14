#!/usr/bin/env python3
"""The gate's planted worlds (DESIGN-orchestrator-loop.md section 16.2): `world()` is a scratch directory and
the helpers a case runs a `gate.Gate` over a `gate_fake_host.FakeHost` with (`gate(name, **fake)` runs one gate in its own
directory of the world and clears the console sink; `said(text)` asks the sink), `regate(sink, d, **fake)`, one more gate
in a directory an earlier gate ran in, `audit_shape_arms`, the ONE SHAPE audit on a planted tree, and the real self-test
runner over a planted tree as the SELF-TESTS audit of the real `Host.audits` (`planted_self_tests`, `red_once`,
`RealAudits`). No case lives here."""
from __future__ import annotations

import tempfile
from pathlib import Path

import selftest_cases
from gate_fake_host import FakeHost
from gate_host import Host
from gate_verdict import Outcome
from scratch_repo import ScratchRepo, isolate, scratch_dir
from self_tests import SUBMODULE

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py

#: THE ASSEMBLIES A PLANTED GATE RUNS: every gated one but the exclusive stage's (DESIGN-landing-pipeline.md section 3.2), which the fake host plants
#: UP TO DATE (its key is the build files) unless an arm plants `build-graph`.
from test_population import GATED_ASSEMBLIES as _GATED  # noqa: E402
import buildgraph  # noqa: E402
RAN = tuple(a for a in _GATED if a not in buildgraph.load_targets().exclusive())


def ran(up_to_date: dict) -> dict:
    """A gate's `up_to_date` less the exclusive stage's targets, which the fake host plants up to date (`RAN`)."""
    return {a: u for a, u in up_to_date.items() if a in RAN}
Gate = gate_mod.Gate
from gate_audits import audit_shape


def regate(sink: list[str], d: Path, **fake) -> tuple[Outcome, FakeHost]:
    """One gate over a fake host planted with `fake` in directory `d`, which an earlier gate of the case may have run in
    (its runs and its store are the re-gate's), the console sink cleared first."""
    host = FakeHost(d, d / "gate.lock", **fake)
    sink.clear()
    return Gate(host, d / "runs", say=sink.append).run(), host


def world():
    """(root, sink, gate, said): a scratch directory of this case's own, the console lines of the last gate run in it, and the helpers."""
    isolate()  # ⛔ hermetic: the cases make git repositories (scratch_repo.isolate)
    root = scratch_dir("gate-legs-selftest-")
    sink: list[str] = []

    def gate(name: str, **fake) -> tuple[Outcome, FakeHost]:
        d = root / name
        d.mkdir()
        return regate(sink, d, **fake)

    def said(text: str) -> bool:
        return any(text in line for line in sink)

    return root, sink, gate, said


def hosted_once(host: FakeHost) -> bool:
    """Every gated assembly ran in exactly ONE host of the gate: its population's, or, for an assembly the planted
    preflight runs whole, its preflight's; and no planted case ran twice."""
    whole = host.planted_preflight_whole()
    population = sorted(n for n in host.hosts_run if not n.startswith("preflight-"))
    return (population == sorted(a for a in RAN if a not in whole)
            and all(f"preflight-{a}" in host.hosts_run for a in whole)
            and len(host.cases_run) == len(set(host.cases_run)))


def audit_shape_arms() -> str:
    """The audit on a planted tree: '' when every arm holds, else what failed."""
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        planted = {"scripts/a.ps1": "pwsh build-local.ps1 -Mode " + "lander\n", "docs/b.md": "ok\nrun --mode " + "implementer now\n",
                   "README.md": "-Mode " + "implementer\n", "DEVLOG/1.md": "-Mode " + "lander\n",
                   "docs/rearchitecture/evidence/x.md": "-Mode " + "lander\n", "tests/T.cs": "-Modest lander\n",
                   "src/a.cs": "-Mode " + "lander\n"}
        for rel, text in planted.items():
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_text(text, encoding="utf-8", newline="\n")
        got = [b.split(":", 2)[0] + ":" + b.split(":", 2)[1] for b in audit_shape(root, sorted(planted))]
        want = ["README.md:1", "docs/b.md:2", "scripts/a.ps1:1"]
        return "" if got == want else f"got {got}, want {want}"


#: THE REAL SELF-TEST RUNNER OVER A PLANTED TREE, as a SELF-TESTS audit's command (`planted_self_tests`): the runner's
#: own `main`, over the planted repository its first argument names, parses the options the gate's form adds
#: (`Host.gate_form`). The case layout rule reads the real tree's ratchet, which no planted tree holds, so the driver
#: plants that rule's answer.
RUNNER_OVER_PLANTED = """\
import sys
from pathlib import Path
sys.path.insert(0, {scripts!r})
import self_tests, selftest_layout
self_tests.REPO = Path(sys.argv[1])
selftest_layout.check_repo = lambda *a, **k: []
sys.exit(self_tests.main(sys.argv[2:]))
"""


def planted_self_tests(root: Path, tests: dict[str, str]) -> list[str]:
    """A repository at `root` whose `scripts/` holds the planted self-tests `tests` ({file name: source}), and the
    SELF-TESTS command that runs the real runner over it (RUNNER_OVER_PLANTED) at a budget of two places, so two planted
    self-tests run at once on any host."""
    (root / "scripts").mkdir(parents=True)
    for name, source in tests.items():
        (root / "scripts" / name).write_text(source, encoding="utf-8", newline="\n")
    (root / SUBMODULE / "skills").mkdir(parents=True)   # there, so the runner fetches no submodule
    ScratchRepo.init(root).git("add", "scripts")
    return ["-c", RUNNER_OVER_PLANTED.format(scripts=str(gate_mod.REPO / "scripts")), str(root), "--budget", "2"]


def red_once(mark: Path, seen: str, unseen: str) -> str:
    """The source of a planted self-test that ends RED once `mark` exists, its FAIL line `seen`; past a hang guard of
    60 s (never a verdict: the case reads which line it printed) it ends RED saying `unseen`."""
    return (f"import pathlib, sys, time\nmark = pathlib.Path({str(mark)!r})\nend = time.monotonic() + 60\n"
            "while not mark.exists() and time.monotonic() < end:\n    time.sleep(0.05)\n"
            f"print('FAIL     ' + ({seen!r} if mark.exists() else {unseen!r}))\nsys.exit(1)\n")


class RealAudits(FakeHost):
    """A planted gate world whose audit phase is the REAL `Host.audits`: SELF-TESTS run as `command`
    (`planted_self_tests`), then the planted audits `others` ((name, command) pairs). Each test host it starts touches
    `started` first; each stop of the hosts is the event `hosts stopped` in `timeline` and then touches `stopped`."""

    def __init__(self, d: Path, command: list[str], timeline: list[str], started: Path, stopped: Path, plant: set[str],
                 others: tuple[tuple[str, list[str]], ...] = ()):
        super().__init__(d, d / "gate.lock", plant=plant)
        self.command, self.timeline, self.started, self.stopped = command, timeline, started, stopped
        self.others = others

    def audit_prerequisites(self):
        return ()

    def audit_commands(self, tooling):
        return (("SELF-TESTS", self.command), *self.others)

    def audits(self, *args, **kwargs):
        return Host.audits(self, *args, **kwargs)   # what the gate hands it, as the real gate's host is handed it

    def run_host(self, asm, run, env, spawn, name, say):
        self.started.touch()
        return super().run_host(asm, run, env, spawn, name, say)

    def stop_hosts(self) -> int:
        self.timeline.append("hosts stopped")
        try:
            return super().stop_hosts()
        finally:
            self.stopped.touch()
