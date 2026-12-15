#!/usr/bin/env python3
"""The gate's runs on disk and its locks: a second gate, the verdict reader, the lock per worktree, the bounce
fetch and the measured tree, the runs' numbers and a re-gate's REUSE, and the record a gate writes
(DESIGN-orchestrator-loop.md section 16.2)."""
import concurrent.futures
import datetime as dt
import json
import os
import re
import shutil
import subprocess
import sys
import threading
import time
from pipeline.capacity import ExclusiveLock  # noqa: E402
from pathlib import Path
from test_population import red_classes  # noqa: E402
import fixtures
import selftest_cases
from gate_fake_host import FakeHost
from standard_streams import ensure_utf8
from scratch_repo import ScratchRepo
gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py
import gate_runs
from gate_verdict import (BRANCH, BUSY, BUSY_READING, ENVIRONMENT, EXIT_BUSY, GREEN_READING, NOT_RUN,
                          NOT_RUN_CAUSES, RED_READING, Reading, UNCLASSIFIED, VERDICT, not_run, read_verdict,
                          _NOT_RUN_TAG)
from gate_host import CI_BOUNCE_RESULTS, Host
Gate = gate_mod.Gate
from gate_runs import (LANDABLE_SCHEMA, LANDING_FIELDS, RECORD_SCHEMA, RUN_DIR, RUN_LABEL, SCHEMA_NOTES,
                       live_gate, predates_landing, read_pid, read_record, record_schema, run_dirs, run_order,
                       write_pid)
REPO = gate_mod.REPO


def case_00_gate_in_a_leased_worktree_is_busy(expect):
    """DESIGN-landing-pipeline.md section 9.1: a gate is a lease holder. In a worktree another holder's live lease holds, a gate that was not
    handed that lease is BUSY (nothing ran, nothing is red) and leaves the lease as it found it."""
    from pipeline import worktree_lease
    root, sink, gate, said = fixtures.world()
    repo = ScratchRepo.init(root / "leased-repo")
    repo.commit("base", {"a.txt": "a"})
    wt = root / "leased-wt"
    repo.worktree(wt, branch="topic")
    job = worktree_lease.take(wt, "job", "review-lane F1", "conflict finisher", worktree_lease.heartbeat_file(wt, "F1"),
                              coord_dir=root / "coord")
    d = root / "leased"
    d.mkdir()
    host = FakeHost(d, d / "gate.lock", repo=wt)
    o = Gate(host, d / "runs", say=sink.append).run()
    expect("a gate in a worktree leased to another holder is BUSY, names the holder, takes no slot, and leaves the lease",
           o.verdict == BUSY and o.exit_code == EXIT_BUSY and "review-lane F1" in o.line and host.slots_taken == 0
           and worktree_lease.Lease.parse(worktree_lease.read_reason(wt)) == job, o.line)
    worktree_lease.release(wt, job.id)


def case_00_second_gate_same_worktree_refused_at_once(expect):
    root, sink, gate, said = fixtures.world()
    same = {"tree-2": "tree-1"}   # tree-2 differs from tree-1 only in paths no target reads
    d = root / "second"
    d.mkdir()
    lock, go = d / "gate.lock", d / "go"
    holder = subprocess.Popen([sys.executable, "-c", "\n".join([
        "import os, sys, time, pathlib",
        f"sys.path.insert(0, {str(REPO / 'scripts')!r})",
        "from pipeline.capacity import ExclusiveLock",
        f"l = ExclusiveLock.try_take(pathlib.Path({str(lock)!r}), 'first gate (pid %d)' % os.getpid())",
        "print('held' if l else 'NOT HELD', flush=True)",
        f"g = pathlib.Path({str(go)!r})",
        "t = time.monotonic()",
        "while not g.exists() and time.monotonic() - t < 60: time.sleep(0.02)"])],
        stdout=subprocess.PIPE, text=True, cwd=root.parent)
    try:
        first = holder.stdout.readline().strip()
        host2 = FakeHost(d, lock)
        sink.clear()
        o = Gate(host2, d / "runs", say=sink.append).run()
    finally:
        go.touch()
        holder.wait(timeout=30)
    expect("a second gate in the same worktree is REFUSED at once, naming the holder's pid, and takes no slot: its "
        "verdict is BUSY with its own exit code, which the one verdict reader reads as BUSY, never RED (kb/Work "
        "PB3527)",
        first == "held" and o.verdict == BUSY and o.exit_code == EXIT_BUSY and f"pid {holder.pid}" in o.line
        and host2.slots_taken == 0 and not (d / "runs").exists()
        and read_verdict(o.line[len(VERDICT):]) == BUSY_READING, o.line)


def case_10_the_one_verdict_reader_and_every_not_run_cause(expect):
    old = "LEG 1 ONLY (batched gating, PB2515)"   # the line of a record an older gate wrote
    expect("the one verdict reader: GREEN and an older gate's LEG 1 ONLY: GREEN pass; RED, RED/INCOMPLETE, LEG 1 ONLY: "
        "RED and BUILD FAILED are RED; NOT RUN (this driver's and a hand-run Linux gate's) is NOT RUN with its cause's class, never RED "
        "(kb/Work PB3526), and one naming no known cause is UNCLASSIFIED, BRANCH; a Linux gate's GREEN (legs ...) "
        "passes",
        [read_verdict(v) for v in ("GREEN — x ===", f"{old}: GREEN — x", "RED — x", "RED/INCOMPLETE — x",
                                   f"{old}: RED — x", "BUILD FAILED — x", "NOT RUN [settings] — x",
                                   "NOT RUN [sdk] (no .NET SDK in this Linux environment) ===",
                                   "NOT RUN [disk] (777216 free inodes on the filesystem holding /x) ===",
                                   "NOT RUN [driver] — x", "NOT RUN — x", "NOT RUN [nosuch] — x", "NOT RUNNING",
                                   "GREEN (legs unit) ===", "GREENISH")]
        == [GREEN_READING, GREEN_READING, RED_READING, RED_READING, RED_READING, RED_READING, not_run("settings"),
            not_run("sdk"), not_run("disk"), not_run("driver"), Reading(NOT_RUN, UNCLASSIFIED), Reading(NOT_RUN, UNCLASSIFIED),
            RED_READING, GREEN_READING, RED_READING]
        and NOT_RUN_CAUSES["disk"].carried == ENVIRONMENT
        and NOT_RUN_CAUSES["merge-blocked"].carried == ENVIRONMENT
        and [c.tag for c in NOT_RUN_CAUSES.values() if c.carried == BRANCH]
        == ["driver", "merge-failed", "population", "arguments", "verdict", "unclassified"])
    printers = {f: (REPO / "scripts" / f).read_text(encoding="utf-8")
                for f in ("build-local.ps1", "build-local.sh", "linux-gate.sh")}
    untagged, unknown = [], []
    for f, text in printers.items():
        for ln in text.splitlines():
            at = ln.find("GATE: NOT RUN")
            if at < 0 or ln.lstrip().startswith("#"):
                continue
            tag = _NOT_RUN_TAG.match(ln[at + len("GATE: "):])
            (unknown if tag and tag.group(1) not in NOT_RUN_CAUSES else untagged if not tag else []).append(
                f"{f}: {ln.strip()[:90]}")
    own = re.findall(r'_finish\(out, \w+, (NOT_RUN[^,]*),', (REPO / "scripts" / "gate.py").read_text(
        encoding="utf-8"))
    expect("every NOT RUN verdict a gate prints names a cause NOT_RUN_CAUSES classifies: build-local.ps1, "
        "build-local.sh and linux-gate.sh, and this driver's own (_finish with NOT_RUN_CAUSES[...].verdict)",
        all(printers.values()) and not untagged and not unknown and own
        and all(v.startswith("NOT_RUN_CAUSES[") for v in own), f"untagged={untagged} unknown={unknown} own={own}")


def case_20_the_lock_per_worktree_the_bounce_fetch_and_the_measured_tree(expect):
    root, sink, gate, said = fixtures.world()
    same = {"tree-2": "tree-1"}   # tree-2 differs from tree-1 only in paths no target reads
    scratch = ScratchRepo.init(root / "repo")
    scratch.commit("self-test", allow_empty=True)
    repo, linked = scratch.path, scratch.worktree(root / "linked", detach=True).path
    a, b = Host(repo).lock_path(), Host(linked).lock_path()
    expect("the gate lock is per worktree: the main checkout and a linked worktree lock different files",
        a != b and a.parent == (repo / ".git").resolve() and b.parent.parent == (repo / ".git" / "worktrees").resolve(),
        f"{a} vs {b}")
    trx_head = ('<?xml version="1.0" encoding="utf-8"?><TestRun xmlns="http://microsoft.com/schemas/VisualStudio/'
                'TeamTest/2010"><Results>')
    asked: list[list[str]] = []
    def bounce_gh(args: list[str]) -> tuple[int, str, str]:
        asked.append(list(args))
        if args[:2] == ["repo", "view"]:
            return 0, "o/r\n", ""
        if args[:2] == ["pr", "list"]:
            return 0, "547\n", ""
        if args[0] == "api":
            return 0, json.dumps({"workflow_runs": [{"id": 77, "head_branch": "gh-readonly-queue/main/pr-547-abc123",
                                                     "conclusion": "failure", "created_at": "2026-10-24T10:00:00Z"}]}), ""
        if args[:2] == ["run", "download"]:
            art = Path(args[args.index("--dir") + 1]) / "test-results-Linux-unit"
            art.mkdir(parents=True)
            (art / "unit.trx").write_text(
                trx_head + '<UnitTestResult testId="t1" testName="N.Bounced.Case" duration="00:00:01" outcome="Failed" />'
                '</Results><TestDefinitions><UnitTest name="N.Bounced.Case" id="t1"><TestMethod className="N.Bounced" '
                'name="Case" /></UnitTest></TestDefinitions></TestRun>', encoding="utf-8", newline="\n")
            return 0, "", ""
        return 1, "", "unrouted"
    with_pr = Host(repo, gh=bounce_gh)
    note = with_pr.fetch_bounce_results()
    bounce_reds = red_classes(sorted((repo / CI_BOUNCE_RESULTS).rglob("*.trx")))
    expect("the real Host fetches the failed merge-group run of the checked-out branch's pull request into the worktree, "
        "where its red classes are read to run first (kb/Work PB3644, PB4328)",
        "failed merge-group run 77 of pull request #547" in note and bounce_reds == {"N.Bounced"}
        and ["pr", "list", "--head", "main"] == asked[1][:4], f"{note} {bounce_reds} {asked}")
    Host(repo, gh=lambda args: (1, "", "HTTP 502")).fetch_bounce_results()
    kept = red_classes(sorted((repo / CI_BOUNCE_RESULTS).rglob("*.trx")))
    expect("a GitHub that cannot be asked leaves the fetched results as they were (a non-observation changes nothing)",
        kept == {"N.Bounced"}, str(kept))
    scratch.git("checkout", "--quiet", "--detach")
    asked.clear()
    detached = Host(repo, gh=bounce_gh).fetch_bounce_results()
    scratch.git("checkout", "--quiet", "main")
    expect("a detached HEAD has no pull request: nothing is asked of GitHub",
        not asked and "none (no branch is checked out)" in detached, f"{detached} {asked}")
    shutil.rmtree(repo / "TestResults")   # (a real worktree ignores it; this scratch repo does not, and measures it)
    (repo / ".gitignore").write_text("ignored.txt\n", encoding="utf-8", newline="\n")
    (repo / "tracked.txt").write_text("one\n", encoding="utf-8", newline="\n")
    scratch.commit("tracked")
    real = Host(repo)
    index_before = (repo / ".git" / "index").read_bytes()
    t0 = real.measured_tree()
    (repo / "tracked.txt").write_text("two\n", encoding="utf-8", newline="\n")
    t_edit = real.measured_tree()
    (repo / "tracked.txt").write_text("one\n", encoding="utf-8", newline="\n")
    (repo / "untracked.txt").write_text("new\n", encoding="utf-8", newline="\n")
    t_new = real.measured_tree()
    (repo / "untracked.txt").unlink()
    (repo / "ignored.txt").write_text("noise\n", encoding="utf-8", newline="\n")
    t_ignored = real.measured_tree()
    committed = scratch.git("rev-parse", "HEAD^{tree}")
    expect("the measured tree is the working tree's content: an edit or an untracked file changes it, an ignored file "
        "does not, a clean tree measures as its commit's tree, and the worktree's index is untouched",
        t0 == committed and t_edit not in (None, t0) and t_new not in (None, t0, t_edit) and t_ignored == t0
        and (repo / ".git" / "index").read_bytes() == index_before, f"{t0} {t_edit} {t_new} {t_ignored} {committed}")
    past = (int(time.time()) - 60) * 1_000_000_000
    tracked, real_index = repo / "tracked.txt", repo / ".git" / "index"
    os.utime(tracked, ns=(past, past))
    scratch.git("add", "--", "tracked.txt")
    os.utime(real_index, ns=(past, past))
    t_racy0 = real.measured_tree()
    tracked.write_text("six\n", encoding="utf-8", newline="\n")      # the same size as "one\n"
    os.utime(tracked, ns=(past, past))
    seen = scratch.git("--no-optional-locks", "status", "--porcelain", "--", "tracked.txt")
    t_racy = real.measured_tree()
    tracked.write_text("one\n", encoding="utf-8", newline="\n")
    expect("an edit in the index's own second (racy git) changes the measured tree: the private index keeps the "
        "real index's mtime, so git re-reads a racily clean entry by content",
        t_racy0 == committed and seen.strip() == "M tracked.txt" and t_racy not in (None, committed),
        f"{t_racy0} {t_racy} {committed} {seen!r}")
    (repo / "ignored.txt").unlink()
    settings = repo / ".claude" / "settings.local.json"
    settings.parent.mkdir()
    settings.write_text("{}\n", encoding="utf-8", newline="\n")
    scratch.git("add", "-f", "--", ".claude/settings.local.json")
    scratch.git("commit", "-q", "-m", "harness settings")
    committed = scratch.git("rev-parse", "HEAD^{tree}")
    settings.write_text('{"permissions": {}}\n', encoding="utf-8", newline="\n")
    (repo / ".git" / "info").mkdir(exist_ok=True)
    (repo / ".git" / "info" / "exclude").write_text("STATUS.md\n", encoding="utf-8", newline="\n")
    (repo / "STATUS.md").write_text("STATUS-AT: x\n", encoding="utf-8", newline="\n")
    (repo / "TestResults" / "build-local").mkdir(parents=True)
    (repo / "TestResults" / "build-local" / "gate.log").write_text("x\n", encoding="utf-8", newline="\n")
    t_harness = real.measured_tree()
    scratch.git("add", "--", str(settings))
    t_staged = real.measured_tree()
    (repo / "tracked.txt").write_text("three\n", encoding="utf-8", newline="\n")
    t_work = real.measured_tree()
    scratch.git("reset", "-q", "--hard")
    for p in (repo / "STATUS.md", repo / "TestResults"):
        shutil.rmtree(p) if p.is_dir() else p.unlink()
    expect("the measured tree leaves out coord.NEVER_WORK: a harness-edited tracked settings file (on disk, or staged), "
        "STATUS.md and TestResults/ measure as the commit's own tree, and an edit of real work still changes it",
        t_harness == committed and t_staged == committed and t_work not in (None, committed),
        f"{t_harness} {t_staged} {t_work} {committed}")


def case_30_run_numbers_live_gates_and_the_reuse_of_a_recorded_green(expect):
    root, sink, gate, said = fixtures.world()
    d = root / "reuse"
    d.mkdir()
    first, _ = fixtures.regate(sink, d)
    again, h2 = fixtures.regate(sink, d)
    third, h3 = fixtures.regate(sink, d)
    # the run this gate wrote: the line's "nothing ran (run <name>)", never a later "(run" of the measuring gate's detail
    rec2 = read_record(d / "runs" / again.line.split("nothing ran (run ", 1)[1].split(")", 1)[0])
    (root / "names").mkdir()
    (root / "names" / "20261022T225440Z-2797b8").mkdir()   # a run named before the numbers
    ticks = iter([dt.datetime(2026, 10, 23, 2, 21, 9, 187360, dt.timezone.utc)] * 20
                 + [dt.datetime(2026, 10, 23, 1, 0, 0, tzinfo=dt.timezone.utc)] * 3)
    ordered = Gate(FakeHost(d, d / "gate.lock"), root / "names", say=sink.append, now=lambda: next(ticks))
    made = [ordered.new_run().name for _ in range(23)]
    expect("runs are ordered by the number each takes at its start, never by the clock: twenty started in one "
        "stopped instant and three more after the clock turned back are the newest, in the order they started, "
        "and a run named before the numbers is the oldest (the first classes' newest earlier run, the reuse rule's, the "
        "pruning's)",
        [p.name for p in run_dirs(ordered.run_root)] == ["20261022T225440Z-2797b8", *made]
        and [run_order(n)[0] for n in made] == list(range(1, 24)) and all(RUN_DIR.fullmatch(n) for n in made)
        and made[-1].endswith("-20261023T010000Z"), str(made))
    racing = Gate(FakeHost(d, d / "gate.lock"), root / "racing", say=sink.append,
                  now=lambda: dt.datetime(2026, 10, 23, 2, 21, 9, tzinfo=dt.timezone.utc))
    start = threading.Barrier(8)
    took: dict[int, list[int]] = {}
    def race(i: int) -> None:
        start.wait()
        took[i] = [run_order(racing.new_run().name)[0] for _ in range(5)]
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
        list(pool.map(race, range(8)))
    numbers = sorted(n for ns in took.values() for n in ns)
    expect("gates starting at once each take their own number, under the run root's lock, and each one's runs are "
        "ordered as it made them",
        numbers == list(range(1, 41)) and all(ns == sorted(ns) for ns in took.values())
        and len(run_dirs(racing.run_root)) == 40, str(took))
    livelock = d / "live-gate.lock"
    none_yet = live_gate(livelock)
    dead_run = Gate(FakeHost(d, livelock), root / "live", say=sink.append).new_run()
    write_pid(dead_run, os.getpid())   # a gate that DIED with no verdict, its pid since reused by a live process
    reused = live_gate(livelock)
    with ExclusiveLock.try_take(livelock, f"gate {d} (pid 7, since T{RUN_LABEL}{dead_run})"):
        seen = live_gate(livelock)
    with ExclusiveLock.try_take(livelock, f"gate {d} (pid 8, since T)"):
        starting = live_gate(livelock)
    expect("live_gate: a gate runs exactly while its gate lock is held (the holder's label names the run it writes, "
        "else the label is all there is); a free lock is none, even beside a run with no verdict whose gate.pid "
        "names a live process (a gate that died, its pid reused), and a lock the OS dropped reads free again",
        none_yet is None and reused is None and seen is not None and seen.run == dead_run
        and starting is not None and starting.run is None and "pid 8" in starting.what
        and live_gate(livelock) is None, f"{none_yet} {reused} {seen} {starting}")
    busy_run = root / "busy-run"
    busy_run.mkdir()
    with ExclusiveLock.try_take(livelock, f"gate {d} (pid 9, since T)"):
        busy = Gate(FakeHost(d, livelock), root / "busy", say=sink.append, run_dir=busy_run).run()
    expect("a detached gate that finds the gate lock held ends BUSY without a pid file: a gate.pid proves its writer "
        "took the lock",
        busy.verdict == BUSY and busy.exit_code == EXIT_BUSY and read_pid(busy_run) is None
        and read_record(busy_run) is not None, f"{busy.line} {read_pid(busy_run)}")
    expect("a re-gate of an unchanged tree answers from the recorded GREEN: no audit, slot, build or host runs, the "
        "verdict line says REUSED and names the run that measured it, exit 0",
        first.verdict == "GREEN" and again.verdict == first.verdict and again.exit_code == 0
        and h2.events == [] and h2.slots_taken == 0 and h2.growth == [] and not again.runs and "REUSED (kb/Work PB3536)" in again.line
        and again.reused_from is not None and again.reused_from in again.line
        and rec2 is not None and rec2["reused_from"] == again.reused_from and rec2["exit_code"] == 0,
        f"{again.line} {h2.events}")
    expect("a chain of reuses names the run that MEASURED the tree and its own verdict, never a reuse of a reuse",
        third.reused_from == again.reused_from and third.line.count("REUSED") == 1 and h3.events == [], third.line)
    retooled, hrt = fixtures.regate(sink, d, tools="dotnet-sdk 9.0.100, python 3.12.0")
    expect("a recorded GREEN measured under another toolchain is never REUSED (kb/Work PB5218): the gate runs",
        "REUSED" not in retooled.line and "build" in hrt.events and retooled.verdict == "GREEN", retooled.line)
    changed, hc = fixtures.regate(sink, d, trees=["tree-2"])
    expect("a re-gate of a CHANGED tree runs the gate (fetch, slot, build, hosts)",
        "REUSED" not in changed.line and hc.events[:3] == ["fetch", "slot", "build"]
        and changed.verdict == "GREEN", f"{changed.line} {hc.events}")


def case_40_the_record_the_gate_writes(expect):
    root, sink, gate, said = fixtures.world()
    d = root / "record"
    d.mkdir()
    lin, hl = fixtures.regate(sink, d)
    lrec = read_record(run_dirs(d / "runs")[-1])
    expect("the gate runs nothing on Linux: one slot, no Linux call, no Linux key in the record and no Linux half in "
        "the verdict line (kb/Work PB4327)",
        lin.verdict == "GREEN" and lin.exit_code == 0 and hl.slots_taken == 1
        and not any("linux" in e for e in hl.events) and "linux" not in lrec and "Linux half" not in lin.line
        and lrec["head_tree"] == "tree-1", f"{lin.line} {hl.events} {sorted(lrec)}")
    old_rec = {k: v for k, v in lrec.items() if k not in LANDING_FIELDS}
    expect("the record the gate writes is current for the landing (schema, every landing field, not 'older than the "
        "lander'); one lacking a landing field or of a schema below the landable one is, and names which",
        record_schema(lrec) == RECORD_SCHEMA >= LANDABLE_SCHEMA and all(f in lrec for f in LANDING_FIELDS)
        and predates_landing(lrec) is None
        and "no head_tree field" in (predates_landing(old_rec) or "")
        and "below 3" in (predates_landing({**lrec, "schema": 2}) or "")
        and predates_landing({**lrec, "schema": 3}) is None and record_schema({"schema": True}) == 0
        and record_schema({}) == 0, f"{lrec.get('schema')} {predates_landing(old_rec)}")
    globals_before = (gate_runs.RECORD_SCHEMA, dict(SCHEMA_NOTES))
    try:
        gate_runs.RECORD_SCHEMA = globals_before[0] + 1
        SCHEMA_NOTES[gate_runs.RECORD_SCHEMA] = "PB9999"
        bumped = predates_landing(old_rec) or ""
    finally:
        gate_runs.RECORD_SCHEMA = globals_before[0]
        SCHEMA_NOTES.clear()
        SCHEMA_NOTES.update(globals_before[1])
    expect("the 'predates kb/Work <note>' sentence is derived from SCHEMA_NOTES: every schema from the oldest landable "
        "one to the current has a row, the sentence names the current schema's note, and a bump names its own",
        all(n in SCHEMA_NOTES for n in range(LANDABLE_SCHEMA, RECORD_SCHEMA + 1))
        and f"predates kb/Work {SCHEMA_NOTES[RECORD_SCHEMA]})" in (predates_landing(old_rec) or "")
        and "predates kb/Work PB9999)" in bumped,
        f"{RECORD_SCHEMA} {SCHEMA_NOTES} {predates_landing(old_rec)} | {bumped}")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
