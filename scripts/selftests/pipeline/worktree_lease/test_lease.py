#!/usr/bin/env python3
# SELF-TEST-CLOCK: real — a heartbeat is a file's modification time, which the case compares with the Python clock
"""Cases of scripts/pipeline/worktree_lease.py (DESIGN-pipeline.md 5.5; DESIGN-landing-pipeline.md section 9.1): the two-takers incident is refused at the take; a gate nests over the lease
it is handed and over a lock that is no lease, and writes it back; a stale lease and a dead agent's lock are taken over
and journaled; an operator's hold and a live agent's lock refuse a starter; the command's hand take is journaled; a
holder that outlives its processes resumes its own lease by kind and holder (section 7.3), a host restart frees it;
a dead gate's layer over a live lock reverts to that lock; `surrender` gives a lease back wherever it stands; a worktree
is born leased from a minted lease, and a probe nests over the train's lease; a job's beat reaches its lease under its
own gate; a lease is alive from its take beside older heartbeat files; a worktree's holder is the first live layer
of its lock, read through the stale layers over it; an implementer nests over its own harness lock, known by its
session's pid and never by process ancestry, and never over another's (PB7186); a harness lock whose pid a later process
reuses is a dead agent's, by the start time its own record bounds, and is taken over (and a lock written back keeps that
bound); a self-test writes no lock outside its scratch (PB7190); the operator's hold is read by the model's own reader.
Run: python scripts/self_tests.py --only scripts/selftests/pipeline/worktree_lease/test_lease.py"""
from __future__ import annotations

import contextlib
import dataclasses
import datetime as dt
import io
import json
import os
import pathlib
import sys
import time

import selftest_cases
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8

wl = selftest_cases.subject(__file__)   # scripts/pipeline/worktree_lease.py


def _world(name: str):
    """(repo, worktree, coordination directory): a scratch repository with one linked worktree. The cases' own process
    presents no lease: a gate that runs this file holds its worktree's lease and presents it to its children."""
    isolate()
    os.environ.pop(wl.PRESENT_ENV, None)
    root = scratch_dir(f"lease-{name}-")
    repo = ScratchRepo.init(root / "repo")
    repo.commit("base", {"a.txt": "a"})
    wt = root / "wt"
    repo.worktree(wt, branch="topic")
    return repo, wt, root / "coord"


def _events(cdir, name: str = "leases.jsonl") -> list[dict]:
    return [json.loads(x) for x in (cdir / "landing" / name).read_text(encoding="utf-8").splitlines()]


def case_a_two_takers_second_refused(expect):
    repo, wt, cdir = _world("two")
    try:
        wl.git_dir(repo.path)
        expect("the main checkout is no linked worktree", False)
    except wl.NotLinked:
        expect("the main checkout is no linked worktree", True)
    first = wl.take(wt, "job", "review-lane F1", "conflict finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir)
    listing = repo.git("worktree", "list", "--porcelain")
    expect("the lease is git's own worktree lock, unquoted in the porcelain listing",
           f"\nlocked {wl.PREFIX}" in listing and wl.Lease.parse(wl.read_reason(wt)) == first, listing)
    try:
        wl.take(wt, "implementer", "hand dispatch", "resume", wl.implementer_heartbeat(wt), coord_dir=cdir)
        expect("a second taker is refused at the take, naming the holder", False)
    except wl.LeaseHeld as e:
        expect("a second taker is refused at the take, naming the holder", "review-lane F1" in str(e), str(e))
    expect("the refusal left the first lease in place", wl.Lease.parse(wl.read_reason(wt)) == first)
    p = wl.lock_path(wt)
    wl.release(wt, first.id)
    expect("of two exclusive creates of an absent lock exactly one wins", [wl._create(p, "a"), wl._create(p, "b")] == [True, False])
    p.unlink()


def case_b_gate_nests_and_writes_back(expect):
    repo, wt, cdir = _world("nest")
    job = wl.take(wt, "job", "review-lane F1", "conflict finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir)
    try:
        wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), coord_dir=cdir)
        expect("a gate that does not present the live lease is refused", False)
    except wl.LeaseHeld:
        expect("a gate that does not present the live lease is refused", True)
    g = wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), present=job.id, coord_dir=cdir)
    expect("a gate presenting the job's lease nests over it", g.under == job.reason() and wl.Lease.parse(wl.read_reason(wt)) == g)
    expect("a release by another id changes nothing", not wl.release(wt, "L-nobody") and wl.Lease.parse(wl.read_reason(wt)) == g)
    expect("the gate's release writes the job's lease back", wl.release(wt, g.id) and wl.Lease.parse(wl.read_reason(wt)) == job)
    wl.release(wt, job.id)
    expect("the last release unlocks the worktree", wl.read_reason(wt) is None)
    held = wl.hold(wt, "land", "enqueue", "a landing")
    expect("a held run presents its lease to its own children while it holds it",
           os.environ.get(wl.PRESENT_ENV) == held.lease.id)
    held.release()
    expect("its release gives the lease back and the environment with it",
           wl.read_reason(wt) is None and os.environ.get(wl.PRESENT_ENV) is None)
    outer = "L-the-lease-of-the-run-this-one-is-a-child-of"
    os.environ[wl.PRESENT_ENV] = outer
    try:
        inner = wl.hold(wt, "land", "enqueue", "a landing")
        expect("a run that is the child of a run presenting a lease presents its own while it holds it",
               os.environ.get(wl.PRESENT_ENV) == inner.lease.id != outer)
        inner.release()
        expect("its release gives the lease back and presents the outer run's lease again",
               wl.read_reason(wt) is None and os.environ.get(wl.PRESENT_ENV) == outer)
    finally:
        os.environ.pop(wl.PRESENT_ENV, None)
    expect("the main checkout takes no lease", wl.hold(repo.path, "gate", "gate", "x") is None)


def case_c_stale_taken_over_and_journaled(expect):
    repo, wt, cdir = _world("stale")
    first = wl.take(wt, "job", "review-lane F1", "conflict finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir)
    expect("a fresh heartbeat keeps the lease alive", wl.beat(wt, first.id) and wl.alive(first))
    later = time.time() + wl.JOB_QUIET_S + 60
    expect("a heartbeat quiet past its window is stale", not wl.alive(first, now=later))
    nxt = wl.take(wt, "job", "review-lane F2", "second finisher", wl.heartbeat_file(wt, "F2"), coord_dir=cdir,
                  lease_alive=lambda le: wl.alive(le, now=later))
    ev = _events(cdir)
    expect("a stale lease is taken over and journaled lease-stolen",
           wl.Lease.parse(wl.read_reason(wt)) == nxt and ev[-1]["event"] == "lease-stolen" and ev[-1]["lease"] == nxt.id
           and first.id in ev[-1]["stale"], str(ev))
    expect("a lease taken under another boot is stale",
           nxt.boot is None or not wl.alive(dataclasses.replace(nxt, boot=nxt.boot - 3600)))
    expect("a pid heartbeat whose process is gone is stale",
           not wl.alive(wl.Lease("L-x", "gate", "g", None, nxt.taken, "", {"pid": 1, "started_at": nxt.taken}),
                        held=lambda h: False))
    expect("a hand lease with no heartbeat lives until released", wl.alive(wl.Lease("L-h", "hand", "op", None, nxt.taken, "", {})))
    wl.release(wt, nxt.id)


def case_d_locks_that_are_not_leases(expect):
    repo, wt, cdir = _world("harness")
    repo.git("worktree", "lock", "--reason", "claude agent agent-abc (pid 4242)", str(wt))
    harness = wl.read_reason(wt)
    live = lambda pid: "claude.exe" if pid == 4242 else None  # noqa: E731
    try:
        wl.take(wt, "job", "review-lane F3", "finisher", wl.heartbeat_file(wt, "F3"), coord_dir=cdir, alive_pid=live)
        expect("a starter never takes a live agent's harness lock", False)
    except wl.LeaseHeld as e:
        expect("a starter never takes a live agent's harness lock", "agent" in str(e), str(e))
    g = wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), coord_dir=cdir, alive_pid=live)
    expect("a gate nests over the agent's lock", g.under == harness)
    expect("the gate's release restores the agent's lock", wl.release(wt, g.id) and wl.read_reason(wt) == harness)
    j = wl.take(wt, "job", "review-lane F4", "finisher", wl.heartbeat_file(wt, "F4"), coord_dir=cdir, alive_pid=lambda pid: None)
    expect("a dead agent's harness lock is taken over", wl.Lease.parse(wl.read_reason(wt)) == j and j.under is None)
    wl.release(wt, j.id)
    repo.git("worktree", "lock", "--reason", "HELD by owner 2026-12-01: frozen", str(wt))
    try:
        wl.take(wt, "hand", "op", "look", {}, coord_dir=cdir)
        expect("an operator's hold refuses a starter", False)
    except wl.LeaseHeld:
        expect("an operator's hold refuses a starter", True)
    repo.git("worktree", "unlock", str(wt))
    lease = wl.Lease("L-1", "job", "j", None, "2026-12-12T00:00:00+00:00", "why", {})
    kinds = [wl.lock_kind(r, live, lease_alive=lambda le: True) for r in (
        None, "HELD by owner 2026-12-01: x", "claude agent a (pid 4242)", "claude agent b (pid 7)", "by hand",
        lease.reason(), wl.PREFIX + "id=L-1")]
    expect("lock_kind reads every kind; a malformed lease is a hand lock, honoured",
           kinds == [None, "hold", "agent", "dead agent", "hand", "lease", "hand"]
           and wl.lock_kind(lease.reason(), lease_alive=lambda le: False) == "stale lease", str(kinds))
    expect("live_holder holds a live lease and nothing for a stale one",
           wl.live_holder(lease.reason()).kind == "lease"
           and wl.live_holder(dataclasses.replace(lease, heartbeat={"pid": 2 ** 31 - 3, "started_at": lease.taken})
                              .reason()).kind is None)


def case_e_the_command(expect):
    repo, wt, cdir = _world("cmd")
    old = os.environ.get(wl.coord.ENV)
    os.environ[wl.coord.ENV] = str(cdir)
    buf = io.StringIO()
    try:
        with contextlib.redirect_stdout(buf):
            rc = wl.main(["take", str(wt), "--why", "look at the tree"])
    finally:
        os.environ.pop(wl.coord.ENV) if old is None else os.environ.__setitem__(wl.coord.ENV, old)
    hid = buf.getvalue().strip()
    expect("a hand take prints its id and is journaled as a hand event",
           rc == 0 and _events(cdir, "hand.jsonl")[-1]["lease"] == hid, buf.getvalue())
    with contextlib.redirect_stderr(io.StringIO()) as err:
        again = wl.main(["take", str(wt), "--why", "a second look"])
    expect("a second hand take is refused with exit 3, naming the holder", again == 3 and "LEASE HELD" in err.getvalue())
    with contextlib.redirect_stdout(io.StringIO()):
        expect("the hand lease is released by its id", wl.main(["release", str(wt), "--id", hid]) == 0
               and wl.read_reason(wt) is None)


def case_f_own_resumes_and_a_reboot_frees_it(expect):
    """THE RESUME RULE (section 7.3): a holder that outlives its processes re-reads its lease by kind and holder."""
    repo, wt, cdir = _world("own")
    first = wl.own(wt, "train", "T1", "the train lane's build of T1", coord_dir=cdir)
    again = wl.own(wt, "train", "T1", "a second take after a crash", coord_dir=cdir)
    expect("the holder's own live lease is resumed, the same id, nothing journaled",
           again == first and not (cdir / "landing" / "leases.jsonl").exists())
    try:
        wl.own(wt, "train", "T2", "another train", coord_dir=cdir)
        expect("another holder's live lease refuses the take, naming it", False)
    except wl.LeaseHeld as e:
        expect("another holder's live lease refuses the take, naming it", "T1" in str(e), str(e))
    rebooted = wl.own(wt, "train", "T1", "after the restart", coord_dir=cdir, lease_alive=lambda le: le.id != first.id)
    ev = _events(cdir)
    expect("its own lease of another boot is stale: taken over anew and journaled lease-stolen, naming the old holder",
           rebooted.id != first.id and wl.Lease.parse(wl.read_reason(wt)) == rebooted
           and ev[-1]["event"] == "lease-stolen" and first.id in ev[-1]["stale"] and ev[-1]["holder"] == "T1", str(ev))
    try:
        wl.own(wt.parent / "never-made", "train", "T1", "x", coord_dir=cdir)
        expect("a worktree not there is NotLinked", False)
    except wl.NotLinked:
        expect("a worktree not there is NotLinked", True)
    wl.release(wt, rebooted.id)


def case_g_a_stale_layer_reverts_to_the_live_lock_beneath(expect):
    """A gate killed under a live lease leaves a stale layer over it: no taker steals the live lease beneath, and its
    holder resumes it; its holder resumes it under its own gate still running too, which refuses every other starter."""
    repo, wt, cdir = _world("layer")
    train = wl.own(wt, "train", "T1", "the train lane's gate of T1", coord_dir=cdir)
    gate = wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), present=train.id, coord_dir=cdir)
    expect("the holder resumes its own lease under the gate it started, which still runs",
           wl.own(wt, "train", "T1", "the lane after a crash", coord_dir=cdir) == train
           and wl.Lease.parse(wl.read_reason(wt)) == gate)
    try:
        wl.take(wt, "gate", "gate", "a second gate", wl.process_heartbeat(), present=train.id, coord_dir=cdir)
        expect("a second gate presenting the train's lease is refused by the gate running over it", False)
    except wl.LeaseHeld as e:
        expect("a second gate presenting the train's lease is refused by the gate running over it", gate.id in str(e),
               str(e))
    dead = lambda le: le.id != gate.id  # noqa: E731  (the gate's process is gone; the train's lease lives)
    try:
        wl.take(wt, "job", "review-lane F1", "finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir, lease_alive=dead)
        expect("a starter meeting a dead gate over a live train lease is refused by the train lease", False)
    except wl.LeaseHeld as e:
        expect("a starter meeting a dead gate over a live train lease is refused by the train lease",
               "T1" in str(e) and wl.Lease.parse(wl.read_reason(wt)) == train, str(e))
    gate = wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), present=train.id, coord_dir=cdir)
    dead = lambda le: le.id != gate.id  # noqa: E731
    resumed = wl.own(wt, "train", "T1", "the regate", coord_dir=cdir, lease_alive=dead)
    regate = wl.take(wt, "gate", "gate", "the regate", wl.process_heartbeat(), present=train.id, coord_dir=cdir,
                     lease_alive=dead)
    expect("the train resumes its own lease from under the dead gate's layer, and its regate nests over it with the "
           "layer set aside, nothing journaled stolen",
           resumed == train and regate.under == train.reason() and not (cdir / "landing" / "leases.jsonl").exists())
    wl.release(wt, regate.id)
    wl.release(wt, train.id)
    repo.git("worktree", "lock", "--reason", "HELD by owner 2026-12-01: frozen", str(wt))
    gate = wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), coord_dir=cdir)
    try:
        wl.take(wt, "hand", "op", "look", {}, coord_dir=cdir, lease_alive=lambda le: le.id != gate.id)
        expect("an operator's hold under a dead gate still refuses a starter", False)
    except wl.LeaseHeld:
        expect("an operator's hold under a dead gate still refuses a starter",
               wl.read_reason(wt) == "HELD by owner 2026-12-01: frozen")
    repo.git("worktree", "unlock", str(wt))
    train = wl.own(wt, "train", "T1", "the train lane's gate of T1", coord_dir=cdir)
    gate = wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), present=train.id, coord_dir=cdir)
    rebooted = wl.own(wt, "train", "T1", "after the restart", coord_dir=cdir, lease_alive=lambda le: False)
    ev = _events(cdir)
    expect("after a host restart the whole stale stack is taken over at once, journaled naming each layer",
           wl.Lease.parse(wl.read_reason(wt)) == rebooted and rebooted.under is None and len(ev) == 1
           and gate.id in ev[0]["stale"] and train.id in ev[0]["stale"], str(ev))
    wl.release(wt, rebooted.id)


def case_h_surrender_gives_it_back_wherever_it_stands(expect):
    repo, wt, cdir = _world("surrender")
    train = wl.own(wt, "train", "T1", "x", coord_dir=cdir)
    expect("a lease on top is given back", wl.surrender(wt, train.id) and wl.read_reason(wt) is None)
    train = wl.own(wt, "train", "T1", "x", coord_dir=cdir)
    gate = wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), present=train.id, coord_dir=cdir)
    expect("under a live gate it is left for the gate to write back",
           not wl.surrender(wt, train.id) and wl.Lease.parse(wl.read_reason(wt)) == gate)
    wl.release(wt, gate.id)
    expect("once the gate wrote it back it is given back", wl.surrender(wt, train.id) and wl.read_reason(wt) is None)
    train = wl.own(wt, "train", "T1", "x", coord_dir=cdir)
    gate = wl.take(wt, "gate", "gate", "gate run", wl.process_heartbeat(), present=train.id, coord_dir=cdir)
    expect("under a dead gate's layer it is given back, the layer set aside",
           wl.surrender(wt, train.id, lease_alive=lambda le: le.id != gate.id) and wl.read_reason(wt) is None)
    other = wl.take(wt, "job", "review-lane F1", "finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir)
    expect("a lease no longer in the lock is given back already, the lock's holder untouched",
           wl.surrender(wt, train.id) and wl.Lease.parse(wl.read_reason(wt)) == other)
    wl.release(wt, other.id)
    expect("a removed worktree holds nothing", wl.surrender(wt.parent / "never-made", train.id))


def case_i_born_leased_and_a_probe_nests(expect):
    repo, wt, cdir = _world("born")
    born = wl.mint("train", "T1-c", "the train lane's control of T1")
    wt2 = wt.parent / "wt2"
    repo.git("worktree", "add", "-q", "--detach", "--lock", "--reason", born.reason(), str(wt2), "main")
    expect("a worktree created with a minted lease's reason is born leased to its holder, resumed by it",
           wl.Lease.parse(wl.read_reason(wt2)) == born and wl.own(wt2, "train", "T1-c", "x", coord_dir=cdir) == born)
    probe = wl.take(wt2, "probe", "probe.py run", "a probe run", wl.process_heartbeat(), present=born.id, coord_dir=cdir)
    expect("a probe presenting the train's lease nests over it, and no other commit goes in beside it",
           probe.under == born.reason() and "probe" in wl.NO_COMMIT and wl.release(wt2, probe.id)
           and wl.Lease.parse(wl.read_reason(wt2)) == born)
    p = wl.lock_path(wt2)
    expect("a set-aside of a lock that changed since it was read puts it back and takes nothing",
           not wl._set_aside(p, "lease id=L-gone") and wl.Lease.parse(wl.read_reason(wt2)) == born)
    try:
        wl.mint("robot", "x", "y")
        expect("a kind that is no holder's is refused", False)
    except ValueError:
        expect("a kind that is no holder's is refused", True)
    wl.release(wt2, born.id)


def case_j_a_job_s_beat_reaches_its_lease_under_its_own_gate(expect):
    """A job's runner beats its lease each poll wherever the lease stands in the lock: under its agent's own gate too,
    so the lease that gate writes back when it ends is alive, never stale (`beat`)."""
    repo, wt, cdir = _world("beat")
    job = wl.take(wt, "job", "PB1-job", "a finisher", wl.heartbeat_file(wt, "PB1-job"), coord_dir=cdir)
    gate = wl.take(wt, "gate", "gate", "its agent's gate", wl.process_heartbeat(), present=job.id, coord_dir=cdir)
    old = time.time() - wl.JOB_QUIET_S - 120
    hb = pathlib.Path(job.heartbeat["files"][0])
    hb.write_text("", encoding="utf-8", newline="\n")
    os.utime(hb, (old, old))
    stale = dataclasses.replace(job, taken=dt.datetime.fromtimestamp(old, dt.timezone.utc).isoformat(timespec="seconds"))
    wl._replace(wl.lock_path(wt), dataclasses.replace(gate, under=stale.reason()).reason())
    expect("the lease under its gate is beaten: its heartbeat file is touched",
           wl.beat(wt, job.id) and hb.stat().st_mtime > old + 60)
    wl.release(wt, gate.id)
    expect("the lease the gate writes back is alive, not stale", wl.lock_kind(wl.read_reason(wt)) == "lease",
           str(wl.lock_kind(wl.read_reason(wt))))
    expect("a lease the lock does not hold is not beaten", not wl.beat(wt, "L-not-held"))
    wl.release(wt, job.id)


def case_k_the_take_is_a_sign_of_life_beside_older_heartbeat_files(expect):
    """A lease is alive from its take whatever the age of its heartbeat files (a job's file left by its earlier start,
    an implementer's worktree index untouched for hours), and stale once quiet past its window after the take."""
    repo, wt, cdir = _world("taken")
    old = time.time() - wl.IMPLEMENTER_QUIET_S - 120
    for f in (*wl.heartbeat_file(wt, "PB1-job")["files"], *wl.implementer_heartbeat(wt)["files"]):
        pathlib.Path(f).parent.mkdir(parents=True, exist_ok=True)
        if not pathlib.Path(f).exists():
            pathlib.Path(f).write_text("", encoding="utf-8", newline="\n")
        os.utime(f, (old, old))
    job = wl.take(wt, "job", "PB1-job", "a resumed finisher", wl.heartbeat_file(wt, "PB1-job"), coord_dir=cdir)
    expect("a job's lease taken beside its older heartbeat file is alive from its take, and stale once quiet past its "
           "window", wl.alive(job) and wl.lock_kind(wl.read_reason(wt)) == "lease"
           and not wl.alive(job, now=time.time() + wl.JOB_QUIET_S + 60))
    wl.release(wt, job.id)
    imp = wl.take(wt, "implementer", "pb1-branch", "a resumed implementer", wl.implementer_heartbeat(wt), coord_dir=cdir)
    expect("an implementer's lease taken in a worktree whose index is hours old is alive from its take",
           wl.alive(imp) and not wl.alive(imp, now=time.time() + wl.IMPLEMENTER_QUIET_S + 60))
    wl.release(wt, imp.id)


def case_l_the_live_holder_is_read_through_stale_layers(expect):
    """THE LIVE HOLDER (module doc): a gate killed over an implementer's lease leaves a stale top layer, and the
    implementer still holds the worktree (`live_holder` names it, `show` prints it, a starter is refused by it); the same
    dead gate over a stale lease holds nothing; the stack (`layers`, `leases`) is every layer top first, a hold at its
    bottom."""
    repo, wt, cdir = _world("holder")
    imp = wl.take(wt, "implementer", "pb1-branch", "an implementer", wl.implementer_heartbeat(wt), coord_dir=cdir)
    gone = {"pid": 2 ** 31 - 3, "started_at": imp.taken}
    gate = wl.take(wt, "gate", "gate.py", "a gate killed mid-run", gone, present=imp.id, coord_dir=cdir)
    held = wl.live_holder(wl.read_reason(wt))
    expect.equal("a dead gate's layer over a live implementer lease: the implementer holds the worktree, the gate's layer "
                 "read as stale over it", (held.kind, held.lease == imp, [wl.Lease.parse(r).id for r in held.stale]),
                 ("lease", True, [gate.id]))
    with contextlib.redirect_stdout(io.StringIO()) as out:
        wl.main(["show", str(wt)])
    expect("`show` names the live holder and the stale layer over it",
           f"lease: {imp.describe()}" in out.getvalue() and f"over it, stale: {gate.describe()}" in out.getvalue(),
           out.getvalue())
    try:
        wl.take(wt, "job", "review-lane F1", "finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir)
        expect("a starter is refused by the implementer beneath", False)
    except wl.LeaseHeld as e:
        expect("a starter is refused by the implementer beneath", "pb1-branch" in str(e), str(e))
    quiet = pathlib.Path(cdir) / "quiet-heartbeat"
    quiet.parent.mkdir(parents=True, exist_ok=True)
    quiet.write_text("", encoding="utf-8", newline="\n")
    long_ago = time.time() - wl.IMPLEMENTER_QUIET_S - 120
    os.utime(quiet, (long_ago, long_ago))
    stale = wl.Lease("L-quiet", "implementer", "pb1-branch", wl.boot_time(),
                     dt.datetime.fromtimestamp(long_ago, dt.timezone.utc).isoformat(timespec="seconds"),
                     "an implementer gone quiet", {"files": [str(quiet)], "quiet_s": wl.IMPLEMENTER_QUIET_S})
    over_stale = dataclasses.replace(gate, under=stale.reason()).reason()
    held = wl.live_holder(over_stale)
    expect.equal("the same dead gate over a stale lease: nothing holds the worktree, both layers stale",
                 (held.kind, held.reason, held.stale), (None, None, (over_stale, stale.reason())))
    hold = "HELD by owner 2026-12-01: frozen"
    over_hold = dataclasses.replace(gate, under=hold).reason()
    expect.equal("a dead gate over an operator's hold: the hold holds it; the stack is both layers, its one lease the "
                 "gate's", (wl.live_holder(over_hold).kind, wl.layers(over_hold), [le.id for le in wl.leases(over_hold)]),
                 ("hold", [over_hold, hold], [gate.id]))
    wl.release(wt, imp.id)


def case_m_an_implementer_nests_over_its_own_harness_lock(expect):
    """An implementer in a worktree its own harness made (`isolation: worktree`) takes its lease over the harness's live
    lock `claude agent <its id> (pid <its session>)`, and its release writes the lock back; the harness lock of a sibling
    subagent of the same session, or one naming another agent, or another session's, still refuses it. The session is
    the taker's SESSION_PID_ENV, never its process ancestry (kb/Work PB7186's replay)."""
    isolate()
    os.environ.pop(wl.PRESENT_ENV, None)
    root = scratch_dir("lease-own-harness-")
    repo = ScratchRepo.init(root / "repo")
    repo.commit("base", {"a.txt": "a"})
    mine, sib = root / "agent-mine", root / "agent-sib"
    repo.worktree(mine, branch="mine")
    repo.worktree(sib, branch="sib")
    cdir = root / "coord"
    session, other = 4242, 5151
    live = lambda pid: "claude.exe" if pid in (session, other) else None  # noqa: E731
    own_lock = f"claude agent agent-mine (pid {session})"
    repo.git("worktree", "lock", "--reason", own_lock, str(mine))
    imp = wl.take(mine, "implementer", "mine", "w1 A", wl.implementer_heartbeat(mine), coord_dir=cdir,
                  alive_pid=live, session_pid=session, cwd=mine / "src")
    expect("an implementer inside its own harness worktree takes its lease over the harness lock, nested",
           imp.under == own_lock and wl.Lease.parse(wl.read_reason(mine)) == imp)
    expect("its release writes the harness lock back", wl.release(mine, imp.id) and wl.read_reason(mine) == own_lock)

    def refused(label: str, worktree, lock: str, *, at, session_pid=session) -> None:
        repo.git("worktree", "unlock", str(worktree))
        repo.git("worktree", "lock", "--reason", lock, str(worktree))
        try:
            wl.take(worktree, "implementer", "x", "w1 B", {}, coord_dir=cdir, alive_pid=live, session_pid=session_pid,
                    cwd=at)
            expect(label, False)
        except wl.LeaseHeld as e:
            expect(label, "agent" in str(e) and wl.read_reason(worktree) == lock, str(e))

    repo.git("worktree", "lock", "--reason", f"claude agent agent-sib (pid {session})", str(sib))
    refused("a sibling subagent of the same session, working in its own worktree, is refused over another's",
            sib, f"claude agent agent-sib (pid {session})", at=mine)
    refused("a harness lock naming another agent than the worktree's refuses", mine,
            f"claude agent agent-sib (pid {session})", at=mine)
    refused("another session's harness lock refuses, though it names the worktree", mine,
            f"claude agent agent-mine (pid {other})", at=mine)
    refused("a taker of its own session's lock from outside the worktree (the parent session) is refused", mine,
            own_lock, at=root / "repo")
    expect("own_harness_lock reads the lock text exactly: a hand lock that merely names a pid is not a harness lock",
           not wl.own_harness_lock(mine, f"by hand for agent-mine (pid {session})", session_pid=session, cwd=mine))
    saved = os.environ.get(wl.SESSION_PID_ENV)
    try:
        os.environ[wl.SESSION_PID_ENV] = str(session)
        by_env = wl.own_harness_lock(mine, own_lock, cwd=mine)
        os.environ.pop(wl.SESSION_PID_ENV)
        no_env = wl.own_harness_lock(mine, own_lock, cwd=mine)
    finally:
        os.environ.pop(wl.SESSION_PID_ENV, None) if saved is None else os.environ.__setitem__(wl.SESSION_PID_ENV, saved)
    expect("the taker's session is the harness's own variable in its environment; with none it owns no harness lock",
           by_env and not no_env, f"{by_env} {no_env}")



def case_n_a_reused_pid_is_a_dead_agent_by_its_start_time(expect):
    """A DEAD HOLDER IS READ BY ITS OWN RECORD (module doc): the harness records only the agent's id and its session's
    pid. A live claude process on that pid that started after the lock was written holds a REUSED pid: the lock is a
    dead agent's, read so through every reader and taken over (journaled lease-stolen); one that started before is the
    agent, and refuses a starter. Under a lease the bound is that lease's `taken`, and a release writes the harness
    lock back with that bound, never the release's time."""
    repo, wt, cdir = _world("reused")
    agent = f"claude agent {wl.git_dir(wt).name} (pid 4242)"
    repo.git("worktree", "lock", "--reason", agent, str(wt))
    reason, written = wl.read_lock(wt)
    live = lambda pid: "claude.exe" if pid == 4242 else None  # noqa: E731
    before = lambda pid: written - dt.timedelta(hours=1)  # noqa: E731  (the session started before it locked)
    after = lambda pid: written + dt.timedelta(hours=1)  # noqa: E731  (a later claude process reuses the pid)
    expect.equal("the lock's record: the agent's id and its session's pid, and when its file was written",
                 (reason, wl.HarnessLock.parse(reason), written is not None),
                 (agent, wl.HarnessLock(wl.git_dir(wt).name, 4242), True))
    expect.equal("a live claude pid that started before the lock was written is the agent; one that started after is a "
                 "reused pid, a dead agent",
                 (wl.lock_kind(reason, live, written=written, started=before),
                  wl.lock_kind(reason, live, written=written, started=after),
                  wl.worktree_holder(wt, live, started=after).kind),
                 ("agent", "dead agent", None))
    try:
        wl.take(wt, "job", "review-lane F1", "finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir, alive_pid=live,
                started=before)
        expect("the agent itself refuses a starter", False)
    except wl.LeaseHeld as e:
        expect("the agent itself refuses a starter", "agent" in str(e), str(e))
    job = wl.take(wt, "job", "review-lane F1", "finisher", wl.heartbeat_file(wt, "F1"), coord_dir=cdir, alive_pid=live,
                  started=after)
    ev = _events(cdir)
    expect("the dead agent's lock is taken over, never nested over, and journaled lease-stolen naming it",
           wl.Lease.parse(wl.read_reason(wt)) == job and job.under is None and ev[-1]["event"] == "lease-stolen"
           and agent in ev[-1]["stale"], str(ev))
    wl.release(wt, job.id)
    repo.git("worktree", "lock", "--reason", agent, str(wt))
    gate = wl.take(wt, "gate", "gate", "a gate over the agent", wl.process_heartbeat(), coord_dir=cdir, alive_pid=live,
                   started=before)
    taken = gate.taken_at()
    reused_after_take = lambda pid: taken + dt.timedelta(minutes=5)  # noqa: E731
    expect.equal("under a lease the harness lock's bound is the lease's take: a pid started after it is reused",
                 (wl.live_holder(wl.read_reason(wt), live, lease_alive=lambda le: False, started=reused_after_take).kind,
                  wl.live_holder(wl.read_reason(wt), live, lease_alive=lambda le: False, started=before).kind),
                 (None, "agent"))
    time.sleep(1.1)
    wl.release(wt, gate.id)
    back, back_written = wl.read_lock(wt)
    expect("the release writes the harness lock back with the bound it had (the gate's take), not the release's time",
           back == agent and back_written is not None and abs((back_written - taken).total_seconds()) < 1,
           f"{back} {back_written} {taken}")
    repo.git("worktree", "unlock", str(wt))


def case_o_a_self_test_writes_no_lock_outside_its_scratch(expect):
    """A SELF-TEST WRITES ONLY SCRATCH LOCKS (kb/Work PB7190's replay): a fixture that names a worktree outside the
    temporary directory (the real worktree of a recorded incident) is refused at every write of its lock (a take, a
    release, a worktree born leased) with ScratchOnly, and the real lock is untouched; the same writes in scratch pass.
    The self-tests' runner sets the guard in every self-test it runs."""
    repo, wt, cdir = _world("scratch-only")
    expect("this case runs as a self-test: the guard is set in its process", bool(os.environ.get(wl.SCRATCH_ONLY_ENV)))
    fake = scratch_dir("lease-real-")   # a "real" worktree is one outside the temporary directory: plant its lock there
    gd = fake / "repo" / ".git" / "worktrees" / "wf_real"
    gd.mkdir(parents=True)
    real = fake / "wf_real"
    real.mkdir()
    (real / ".git").write_text(f"gitdir: {gd}\n", encoding="utf-8", newline="\n")
    planted = wl.mint("job", "tb-real", "the turn-back job of a real worktree")
    (gd / "locked").write_text(planted.reason() + "\n", encoding="utf-8", newline="\n")
    saved = wl.tempfile.tempdir
    wl.tempfile.tempdir = str(_root_of(wt))   # the scratch of this case; `fake` lies outside it
    refused = []
    try:
        for label, act in (("take", lambda: wl.take(real, "job", "tb-real", "x", {}, coord_dir=cdir,
                                                    lease_alive=lambda le: False)),
                           ("release", lambda: wl.release(real, planted.id)),
                           ("born", lambda: wl.born(planted, real))):
            try:
                act()
                refused.append((label, False))
            except wl.ScratchOnly:
                refused.append((label, True))
        in_scratch = wl.take(wt, "hand", "op", "a scratch lock", {}, coord_dir=cdir)
        scratch_ok = wl.release(wt, in_scratch.id)
    finally:
        wl.tempfile.tempdir = saved
    expect.equal("every lock write of a worktree outside the scratch is ScratchOnly, the real lock untouched; the "
                 "scratch worktree's take and release pass",
                 (refused, (gd / "locked").read_text(encoding="utf-8").strip() == planted.reason(), scratch_ok),
                 ([("take", True), ("release", True), ("born", True)], True, True))
    runner = (wl.REPO / "scripts" / "self_tests.py").read_text(encoding="utf-8")
    expect("the self-tests' runner sets the guard in the environment of every self-test it runs",
           "worktree_lease.SCRATCH_ONLY_ENV" in runner[runner.index("def run_one("):])


def _root_of(wt) -> pathlib.Path:
    """The scratch directory a case's world lives in (`_world`: `<root>/wt`)."""
    return pathlib.Path(wt).parent


def case_p_the_operator_s_hold_is_read_by_the_model(expect):
    """THE HOLDERS: every layer is a stage's lease, an agent's harness lock, the operator's hold or a hand lock, and
    the operator's hold is read by the model's one reader (`hold_of`: its setter, the day it was set, its re-ask)."""
    h = wl.hold_of("HELD by the operator 2026-12-05: pinned tree; re-ask 2026-12-20")
    old = wl.hold_of("HELD: pinned tree of wave 4, Mythos session 2026-11-12")
    expect.equal("a hold names its setter, its day and its re-ask date (its own, else HOLD_REASK_DAYS after it was set)",
                 (h.setter, h.set_on, h.reask_on, old.setter, old.reask_on),
                 ("the operator", dt.date(2026, 12, 5), dt.date(2026, 12, 20), "Mythos session",
                  dt.date(2026, 11, 12) + dt.timedelta(days=wl.HOLD_REASK_DAYS)))
    lease = wl.mint("hand", "op", "x")
    expect.equal("each layer's holder kind: a lease, an agent's lock, a hold, a hand lock",
                 [wl.hold_of(r) is not None or (wl.HarnessLock.parse(r) is not None and "agent")
                  or (wl.Lease.parse(r) is not None and "lease") or "hand"
                  for r in (lease.reason(), "claude agent agent-x (pid 7)", "HELD by op 2026-12-01: x", "by hand")],
                 ["lease", "agent", True, "hand"])
    expect.equal("the model names exactly four holder kinds", sorted(wl.HOLDER_KINDS), ["agent", "hand", "hold", "stage"])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
