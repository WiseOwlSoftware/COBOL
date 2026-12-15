#!/usr/bin/env python3
"""THE AUDIT FAMILY (DESIGN-pipeline.md 5.2; gate_host.AuditCarry), the drift test of its declaration (keys.DECLARATIONS
`audit`): over a planted repository, the real `Host.audits` runs each audit that is a tracked Python script traced and
records its result at its key in the one store; the next call carries an audit whose reads are unchanged and runs one
whose read changed, a red one again, one keyed by other arguments, and one that is no tracked script; a run that read
what no key can hold records nothing; an audit whose code can read the wall clock carries only the day it ran.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/gate/test_audit_carry.py"""
import datetime as dt
import sys
from pathlib import Path

import selftest_cases
from gate_host import AUDIT_FAMILY, Host
from pipeline import keys
from scratch_repo import ScratchRepo, isolate, scratch_dir
from self_tests import Passes, this_platform
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py

AUDIT_SOURCES = {
    "audit_reads.py": "import pathlib\nprint(pathlib.Path('data/a.txt').read_text(encoding='utf-8').strip())\n",
    "audit_red.py": "raise SystemExit(1)\n",
    "audit_clock.py": "import datetime\nprint(datetime.date.today() > datetime.date(2000, 1, 1))\n",
    "audit_git.py": ("import subprocess\nsubprocess.run(['git', 'ls-files', ':(icase)DATA'], check=True)\n"),
}


class Planted(Host):
    """The real Host.audits over a planted repository: its own audits, no prerequisites, its own store."""

    def __init__(self, repo: Path, store: Path, audits: tuple[tuple[str, list[str]], ...]):
        super().__init__(repo)
        self.store_dir, self.planted = store, audits

    def audit_prerequisites(self):
        return ()

    def audit_commands(self, tooling):
        return self.planted

    def audit_passes(self) -> Passes:
        return Passes(keys.Store(self.store_dir), environment="the planted host", family=AUDIT_FAMILY)


def _world() -> tuple[Path, Path]:
    isolate()   # hermetic: the case makes a git repository (scratch_repo.isolate)
    root = scratch_dir("audit-carry-")
    repo, store = root / "repo", root / "store"
    (repo / "scripts").mkdir(parents=True)
    (repo / "data").mkdir()
    (repo / "data" / "a.txt").write_text("a\n", encoding="utf-8", newline="\n")
    for name, source in AUDIT_SOURCES.items():
        (repo / "scripts" / name).write_text(source, encoding="utf-8", newline="\n")
    ScratchRepo.init(repo).git("add", "-A")
    return repo, store


def _call(host: Planted, only: tuple[str, ...] | None = None) -> tuple[list[str], list[str]]:
    heard: list[str] = []
    return host.audits(lambda **kw: kw, heard.append, False, None, only=only), heard


def _reused(heard: list[str]) -> set[str]:
    return {line.split(":", 1)[0][len("--- audit "):] for line in heard
            if line.startswith("--- audit ") and ": REUSED — " in line}


def _ran(heard: list[str]) -> set[str]:
    return {line[len("--- audit "):line.rindex(" (")] for line in heard
            if line.startswith("--- audit ") and line.endswith("s) ---")}


def case_00_an_unchanged_audit_carries_and_a_changed_one_runs(expect):
    repo, store = _world()
    audits = (("READS", ["scripts/audit_reads.py", "--check"]), ("INLINE", ["-c", "print('no script')"]))
    host = Planted(repo, store, audits)
    reds, first = _call(host)
    expect.equal("the first call runs every audit and records the script audit's PASS at its key",
                 (reds, _ran(first), _reused(first), len(list(store.glob("[0-9a-f][0-9a-f]/*.jsonl")))),
                 ([], {"READS", "INLINE"}, set(), 1))
    reds, second = _call(Planted(repo, store, audits))
    expect.equal("the next call on an unchanged tree carries the script audit (its REUSED line names the PASS) and runs "
                 "the audit that is no tracked script",
                 (reds, _ran(second), _reused(second)), ([], {"INLINE"}, {"READS"}))
    expect("its summary line counts what carried and what ran",
           any(line.startswith("build-local: audits: 1 carried at their keys, 1 run") for line in second), str(second))
    reds, named = _call(Planted(repo, store, audits), only=("READS",))
    expect.equal("a named audit carries as the gate's does", (reds, _reused(named), _ran(named)), ([], {"READS"}, set()))
    (repo / "data" / "a.txt").write_text("a changed\n", encoding="utf-8", newline="\n")
    reds, changed = _call(Planted(repo, store, audits))
    expect.equal("a change to a file the audit read runs it again (the trace saw the read), and says why",
                 (reds, _ran(changed), any("READS: re-run: 1 input(s) changed since the newest PASS — data/a.txt" in line
                                           for line in changed)), ([], {"READS", "INLINE"}, True))
    other = (("READS", ["scripts/audit_reads.py", "--base", "b" * 40]),)
    reds, scoped = _call(Planted(repo, store, other))
    expect.equal("the same audit handed other arguments (a scoped audit's base) is another case: it runs",
                 (_ran(scoped), _reused(scoped)), ({"READS"}, set()))


def case_10_a_red_an_unkeyed_read_and_the_clock(expect):
    repo, store = _world()
    audits = (("RED", ["scripts/audit_red.py"]), ("GIT", ["scripts/audit_git.py"]), ("CLOCK", ["scripts/audit_clock.py"]))
    reds, first = _call(Planted(repo, store, audits), only=("RED", "GIT", "CLOCK"))
    expect.equal("the red audit is RED, the others run", (reds, _ran(first)), (["RED RED"], {"RED", "GIT", "CLOCK"}))
    expect("a run that read what no key can hold (a pathspec magic the git grammar does not model) records nothing and "
           "says so", any("(audit carry: it read what no key can hold" in line for line in first), str(first))
    passes = Passes(keys.Store(store), environment="the planted host", family=AUDIT_FAMILY)
    tree_records = {name: [o.outcome for d in passes.store.history(AUDIT_FAMILY, f"{name}: {' '.join(cmd)}")
                           for o in passes.store.at(d, f"{name}: {' '.join(cmd)}")] for name, cmd in audits}
    expect.equal("the red is recorded at its key, the unkeyed run nowhere, the clock audit's PASS at its key",
                 tree_records, {"RED": [keys.Outcome.RED], "GIT": [], "CLOCK": [keys.Outcome.PASS]})
    clock = passes.store.at(passes.store.history(AUDIT_FAMILY, "CLOCK: scripts/audit_clock.py")[0],
                            "CLOCK: scripts/audit_clock.py")[0].detail["clock"]
    expect.equal("an audit whose code can read the clock carries only the day it ran",
                 clock["until"], dt.datetime.now(dt.timezone.utc).date().isoformat())
    reds, second = _call(Planted(repo, store, audits), only=("RED", "GIT", "CLOCK"))
    expect.equal("the next call runs the red audit and the unkeyed one again, and carries the clock audit on its day",
                 (reds, _ran(second), _reused(second)), (["RED RED"], {"RED", "GIT"}, {"CLOCK"}))


def case_20_the_real_host_keys_the_real_audits(expect):
    host = Host(gate_mod.REPO)
    expect.equal("the real Host's audit store is the one store of this repository, the audit family's",
                 (host.audit_passes().family, host.audit_passes().store.dir), (AUDIT_FAMILY, keys.Store.for_repo(gate_mod.REPO).dir))
    expect.equal("the audit family is declared in keys.DECLARATIONS with its drift test (this file)",
                 "test_audit_carry.py" in keys.DECLARATIONS[AUDIT_FAMILY].drift_test, True)
    expect.equal("this platform's name is the facet a PASS is recorded under", this_platform() in ("windows", "linux"),
                 True)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
