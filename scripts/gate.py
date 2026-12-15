#!/usr/bin/env python3
"""gate.py — THE GATE: the one local gate (kb/Work PB3022;
docs/rearchitecture/DESIGN-test-build-ci.md §3.14.1, §3.14.3, §3.14.6, §3.17.3).

    python scripts/gate.py [--base <sha>]          # the gate, DETACHED, its output followed to the verdict
    python scripts/gate.py --await <run> [--worktree W] [--wait-s N]  # a gate's verdict, from its run dir
    python scripts/gate.py --audit-shape        # the ONE SHAPE audit: no live line names a gate mode (kb/Work PB3022)
    python scripts/gate.py --audits-only [--base <sha>]  # the gate's audits alone (step 3's audit phase): READY's proof
    (python scripts/gate.py --run <run> [--base <sha>] is the detached gate itself; never run it by hand)

Called by `scripts/build-local.ps1` and `scripts/build-local.sh`, which only set the process priority.

THE MODULES (DESIGN-orchestrator-loop.md section 16.5). This file is the driver: `Gate` (its stages in order, the
audits and lanes, the work beside them, THE one place a verdict and record are written) and the CLI. `gate_verdict.py` is the verdict
vocabulary and `Outcome`, `gate_audits.py` the audits, `gate_host.py` the real machine, `gate_runs.py` the run store and the await;
`Gate` holds `gate_reuse.PassCarry` (what a recorded run lets this gate reuse), `gate_generated.Generations` and `gate_legs.Legs` (the
test populations), each returning what it found and never calling back.

⛔ THE POPULATION IS THE SELECTION (the owner's decision). A change that a test can read
runs the WHOLE population of every test target (scripts/build_targets.json, test_population.GATED_ASSEMBLIES) on this host: no plan, no tiers, no impact map, no leg
2. The order inside each assembly is the test framework's (tests/_shared/Gate/GateOrderer.cs `GateOrderer`): the test classes
the previous run of this worktree, or the merge-group run that bounced its pull request, saw red go first, then the
rest longest first by the committed weights file (tests/_shared/test-weights.json). Ordering changes WHEN a case runs,
never WHETHER (owner rule: "order, don't skip"), and the population check proves it; the one exception is the
PREFLIGHT's red, which ends the gate before the population starts (step 4a below). CI's merge group is the
first run of the merged tree, of Linux, of Release and of GitHub's runners.

ONE GATE, ONE SHAPE (kb/Work PB3022; DESIGN-test-build-ci.md §3.17.3), in this order:
  1. the worktree's GATE LOCK (`<worktree git dir>/cobol-gate.lock`): a second gate in the same worktree is REFUSED at
     once, naming the holder — its build would overwrite the binaries under this gate's test hosts — with the verdict
     BUSY (exit 3), never RED: it measured nothing;
  2. a fresh RUN DIRECTORY `TestResults/build-local/<n>-<UTC stamp>Z/` (n = the run's number in its run root, taken under
     `runs.lock`, so start order never depends on the clock) holding the listings, every trx and log, the first-classes
     file and the verdict file; five are kept;
  3. the toolchain (the versions of the toolchain.env the merged tree carries), then the change's LANE (scripts/lane_classification.py: inert;
     tooling, a change no compiler test or build reads; or a code lane with or without TOOLING touched),
     then the audits (the one list below, run CONCURRENTLY; when the change touches tooling one of them is every script
     self-test, found by scripts/self_tests.py), started BESIDE everything after them: the inert
     and the tooling lanes join them at once (they are the whole gate: `_inert`, `_tooling`); a code lane runs
     them beside the corpus fetch, the slot wait, the build and the test hosts, and a red one STOPS the hosts
     (`Host.stop_hosts`) and ends the gate RED; a red self-test does so the moment the runner says it, its line printed
     at once, while the runner runs on to its end (`_red_at_once`). The GnuCOBOL corpus, by the ONE rule
     scripts/external_corpus.py, is fetched BEFORE the slot;
  4. the gate slot, always after the lock, so no two gates can wait on each other in a cycle; then the solution build;
  4a. THE PREFLIGHT: the classes scripts/build_targets.json declares
     whose red means a derived or pinned file is stale (a snapshot, the runtime ABI pin, a measured file), one host per
     declaring assembly, concurrently, beside the listings (`Legs.preflight`). Its failed cases are classed by THE TABLE
     the population's are (DESIGN-landing-pipeline.md section 3.1). A test red ENDS THE GATE RED at once,
     `RED — PREFLIGHT RED: <assembly> <case> — fail-fast: <what it observed>; …` (`gate_legs.observed`: a failed
     case's own named cause first), and the whole population does not run; a preflight that judged no red
     but could not judge a case (its host exhausted, the harness unable to observe it, a host that hung or died) ENDS
     THE GATE there too, as that loss (`_lost`: `NOT RUN [host-exhausted]`, `NOT RUN [unobserved]`, HUNG,
     `NOT RUN [host-died]`), its cases recorded for the next gate of the tree; a green one leaves step 5 to run
     the population less its cases, which the population check reads from the preflight's own trx, so no case runs
     twice. It needs the build, so it runs inside the slot, after the build (the slot rations the build);
  5. the gated assemblies' WHOLE populations CONCURRENTLY, each one `dotnet test` host started on the built dll in a scrubbed
     environment, printed through scripts/test_leg_report.py; beside them each assembly's `--list-tests` (scrubbed), and,
     only when the change touches tooling, the self-test that reads the built assemblies (`self_tests.py --built`; a red
     one makes the gate RED);
  6. the POPULATION CHECK (scripts/test_population.py) per assembly, its trx against its listing, by name; then the
     verdict line: `=== BUILD-LOCAL GATE: GREEN — Conformance 30,112/30,112 · Unit … cases ran (skipped 0) · … ===`.
It is GREEN only when every host is green and every population is exact.

⛔ A GATE OUTLIVES ITS CALLER, AND A MEASURED TREE IS GATED ONCE (DESIGN-test-build-ci.md §3.14.12).
  * DETACHED: `build-local` makes the run directory, starts the gate itself (`--run <run>`) through scripts/detached.py
    (the one launch that outlives its caller's tree kill) with its output in `<run>/gate.log` and its pid in
    `<run>/gate.pid`, and FOLLOWS it: the log is echoed as it grows and the caller exits with the gate's own exit code
    once `<run>/verdict.json` is written. Killing the caller (a workflow agent's return kills the process tree of every
    background command it started, so a gate tied to it would die mid-audit with no verdict) leaves the gate
    running to its verdict, and `--await <run>` reads it: the verdict line and exit code once the verdict file is there,
    `NOT RUN [verdict]` (exit 2) when the gate's process DIED without one, `PENDING` (exit 4) when `--wait-s` passes
    first. The rolling wave awaits a gate an agent hands it this way (status GATE-PENDING), never the log's tail. To stop a gate,
    end the process `gate.pid` names.
  * REUSED: every verdict file records the HEAD and the TREE the gate measured (the working tree's content, uncommitted
    and untracked files included, ignored ones not, and coord.NEVER_WORK's paths at HEAD's content, never the harness's
    edit of them: `Host.measured_tree`) at its start and again at its end, the base its lane was decided against and its
    exit code. A gate whose tree and base equal those of an earlier GREEN run in this worktree whose tree did not change
    while it ran answers from that record WITHOUT running anything, and says so in its verdict line (`… GREEN — REUSED:
    …`, naming the run that measured it) — the self-test reuse rule (kb/Work PB3022) extended to the gate. A RED
    is never reused.
  * TARGETS (kb/Work PB5207 stage 1, PB5218; scripts/buildgraph.py; DESIGN-test-build-ci.md section 3.14.12 item 5): each
    test assembly is a TARGET with declared inputs (scripts/build_targets.json) and its own KEY, a digest of those inputs'
    blob ids and the facets (platform, configuration, toolchain). A target is UP TO DATE exactly when the one store in the
    git common directory, shared by every worktree, holds a pass at its key: it starts no host, and the verdict line names
    the run and worktree whose pass stands. The others run; a host that ends green with its population EXACT records its
    pass. At a target's key an earlier RED run of this worktree leaves only its unpassed cases to run (kb/Work PB5099:
    WISEOWL_COBOL_GATE_ONLY, the population check composing the rest). The audits are never carried. When every target is
    up to date and the change touches no script, nothing is built (`GREEN — EVERY TARGET UP TO DATE …`).
  * GENERATED TARGETS (kb/Work PB5207 stage 2, PB5231): before any key, every generated target (the conformance suite's
    manifests, `conformance-suite`) is brought up to date at the measured tree (`Generations.generate`): up to date when the
    store records its output digest at its key and its outputs on disk have it; else its generator runs, TRACED, into
    `TestResults/generated/<target>/`. A test target that depends on it is keyed on that OUTPUT DIGEST, not on the
    generator's inputs, so a records-only change whose suite is byte-identical leaves Conformance up to date. The output
    directory is handed to the dependent's host and listing (`WISEOWL_COBOL_GATE_SUITE`, `host_env`), so the host runs
    the suite its key names, and is checked unchanged after the hosts (`_check_generated`). A generation that fails, reads
    outside its inputs, is not deterministic or runs while the tree changes ends the gate RED before any host.

Exit codes: 0 GREEN (reused or run) · 1 RED (or the build failed), or HUNG (the hang watchdog killed a test host and named
its test: scripts/gate_watchdog.py) · 2 NOT RUN [<cause>] (the population could not be
listed, the driver failed, the gate's process DIED with no verdict (`--await`, or the follower): BRANCH, the tree's own
code; the toolchain is not the merged tree's toolchain.env's, or a tool's version could not be read: ENVIRONMENT; NOT_RUN_CAUSES
classifies every cause once) · 3 BUSY (another
gate holds this worktree's gate lock: nothing ran and nothing is red; wait for it and re-run, or `--await` its run) · 4
PENDING (`--await`: no verdict within `--wait-s`). `read_verdict` is the ONE reader of a verdict line's text (GREEN,
BUSY, HUNG, NOT RUN with its cause, or RED); enqueue.py's landing reads through it, and so does `--await` for a record's
exit code. """

import argparse
import concurrent.futures
import datetime as dt
import json
import os
import shutil
import subprocess
import sys
import time
import traceback
from collections import Counter
from pathlib import Path
from typing import Callable, NamedTuple, Sequence

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
import lane_classification  # noqa: E402  — THE classification of a change no test reads
import buildgraph  # noqa: E402  — THE targets, their keys and the one store of their passes (kb/Work PB5207)
from pipeline import capacity  # noqa: E402  (the governor: every form of the gate that runs work is governed)
from pipeline.capacity import ExclusiveLock, Heartbeat, QueueAbandoned, Slot, gate_class_from_env, hold_check  # noqa: E402
from test_population import GATED_ASSEMBLIES, PopulationError  # noqa: E402
import test_population  # noqa: E402  — the failed cases of a run's trx (`Gate._after_red`)
from pipeline import impact  # noqa: E402  — THE impact of a change on the keys (DESIGN-pipeline.md 5.2)
from pipeline import git as git_door  # noqa: E402  — THE one door to git
from standard_streams import ensure_utf8  # noqa: E402
from gate_audits import ABSENT_AUDIT, AUDITS_VERDICT, audit_shape_main  # noqa: E402
from gate_verdict import BUSY, EXIT_BUSY, HUNG, NOT_RUN_CAUSES, PREFLIGHT, PREFLIGHT_PREFIX, UNOBSERVED_MARK, VERDICT, Outcome, classed, host_case, unjudged_named, unobserved_named  # noqa: E402
from gate_host import BESIDE, CAPTURE_CPU, SUITE_ASSEMBLY, Host, RedAtOnce, Spawn, _no_slot  # noqa: E402
from gate_runs import AWAIT_PENDING_EXIT, AWAIT_WAIT_S, KEEP_RUNS, RECORD_SCHEMA, RUNS_LOCK, RUNS_LOCK_WAIT_S, RUN_LABEL, RUN_ROOT, VERDICT_FILE, gate_running, launch_and_follow, read_record, resolve_run, run_dirs, run_order, watch, write_pid  # noqa: E402
from gate_reuse import Carry, PassCarry, hang_names  # noqa: E402
import host_resources  # noqa: E402  — THE host-resource signatures and their one judgement
from gate_generated import Generations  # noqa: E402
from gate_legs import Legs, host_judgement, red_stems  # noqa: E402
import gate_watchdog  # noqa: E402  — THE hang watchdog's record
import gate_differential  # noqa: E402  — THE program differential: Conformance cases byte-identical to a passed case
from pipeline import worktree_lease  # noqa: E402  — THE worktree lease (DESIGN-landing-pipeline.md section 9.1)
import settle  # noqa: E402  — THE settlers: the built ones run after the build (DESIGN-landing-pipeline.md section 5.3)
import process_job  # noqa: E402  — THE opt-out of power throttling for the gate's whole tree
import toolchain  # noqa: E402  — THE reader of toolchain.env; its bump_advice is what a toolchain refusal says


#: The cases a gate could not judge because the host ran out, one `<assembly>: <case>` per line.
UNJUDGED_FILE = "unjudged.txt"


class Reds(NamedTuple):
    """A gate's red hosts read by THE TABLE of DESIGN-landing-pipeline.md section 3.1 (`Gate._judged_reds`)."""
    judged: host_resources.Judgement   #: the run's one judgement of its red hosts (`gate_legs.host_judgement`)
    reds: list[str]                    #: the test reds and what was lost twice, each a reason of the verdict line
    whole: set[str]                    #: the red hosts wholly the host's that could not run, by file stem
    hung: set[str]                     #: the hosts of `out.runs` the watchdog killed
    died: set[str]                     #: the hosts of `out.runs` that DIED with no FAILED case


class Gate:
    def __init__(self, host: Host, run_root: Path, base: str | None = None,
                 say: Callable[[str], None] = lambda s: print(s, flush=True), run_dir: Path | None = None,
                 now: Callable[[], dt.datetime] = lambda: dt.datetime.now(dt.timezone.utc),
                 heartbeat: Callable[[], Heartbeat] = Heartbeat, heartbeat_poll_s: float = 1.0, lease: str | None = None):
        """`lease`: the id of the worktree lease this gate runs under (`--lease`; else WISEOWL_COBOL_LEASE): a job's or an
        implementer's, which the gate nests its own lease over (worktree_lease.hold). `run_dir`: the run directory a
        detached gate's launcher made (`--run`); None makes a fresh one. `now`: the
        UTC clock a new run's name shows, never its order (`new_run`); the self-test stops it and turns it back.
        `heartbeat`: makes the clock of the line the test phase writes while the hosts run (`Legs.run_hosts`), polled every
        `heartbeat_poll_s`; the self-test steps it."""
        self.host, self.run_root, self.base, self.say, self.run_dir = host, run_root, base, say, run_dir
        self.now = now
        self.lease = lease
        self._pool: concurrent.futures.ThreadPoolExecutor | None = None  # `run` owns it for the work `_beside` starts
        self._base_sha: str | None = None
        # The three collaborators: each returns what it found and never calls back into this class.
        self.passes = PassCarry(host, run_root, say, now)
        self.generations = Generations(host, say)
        self.legs = Legs(host, say, self.generations, heartbeat, heartbeat_poll_s)
        self.differential = gate_differential.Differ(host, say)

    def _base(self) -> str:
        """The change's cut point, resolved once: `--base`, else the merge base with origin/main (raises when none)."""
        if self._base_sha is None:
            self._base_sha = self.base or self.host.default_base()
        return self._base_sha

    # The verdict line and exit code are decided here, once, for every path through the gate.
    def _finish(self, out: Outcome, run: Path | None, verdict: str, detail: str, code: int) -> Outcome:
        self._join_beside(out)  # an early end (a failed build, an unlistable population) still reports work beside it
        if out.slot is not None and out.peak_commit_bytes is None:
            # The slot-held tree's peak commit: every gate's record is a measurement of the threshold the
            # commit admission reads (host_resources.GATE_PEAK_COMMIT_BYTES). A reading Windows refuses is said, never guessed.
            try:
                out.peak_commit_bytes = self.host.peak_commit()
            except OSError as e:
                self.say(f"build-local: the peak commit was not read ({e}); the verdict stands")
        out.verdict, out.exit_code = verdict, code
        if out.printer_lanes and out.printer_lanes not in detail:
            detail += f" · {out.printer_lanes}"   # what each printer lane selected is on every code-lane verdict (kb/Work PB6855)
        if out.unsettled and out.unsettled not in detail:
            detail += f" · settle: {out.unsettled}"   # a built settler that did not settle (`_settle`), with its cause
        out.line = f"{VERDICT}{verdict} — {detail} ==="
        if run is not None:
            (run / VERDICT_FILE).write_text(json.dumps(self._record(out, run), indent=1, sort_keys=True) + "\n",
                                            encoding="utf-8", newline="\n")
            self._record_growth(out, run)
        self.say(out.line)
        return out

    def _record_growth(self, out: Outcome, run: Path) -> None:
        """The growth trigger's sample (scripts/gate_growth.py): a GREEN gate that ran its test hosts
        (`tests_s` is set only then, so the inert lane has none) and measured them itself (a REUSED verdict ran
        nothing, and a COMPOSED one ran only the part of the population its earlier runs had not passed, kb/Work PB5099; nor one
        that found a population target up to date, kb/Work PB5218). A sample that cannot be written is said and never changes the verdict: the trigger reads fewer gates.
        And every gate whose program differential made a selection, of any verdict, keeps what it carried and what it
        could carry: the carried fraction the growth report prints."""
        if out.differential:
            try:
                self.host.record_differential(run, str(out.differential.get("harness", "")),
                                              bool(out.differential.get("stands")), int(out.differential.get("carried", 0)),
                                              int(out.differential.get("digested", 0)))
            except (OSError, ValueError, subprocess.CalledProcessError) as e:
                self.say(f"build-local: the differential sample was not recorded ({type(e).__name__}: {e}); the verdict "
                         "stands")
        conformance = out.populations.get("Conformance")
        # an exclusive target up to date takes nothing from the population's test phase: it runs before it, alone, and only
        # when a build file changed (DESIGN-landing-pipeline.md section 3.2)
        population_up_to_date = [a for a in out.up_to_date if a not in self.host.exclusive()]
        if (out.verdict != "GREEN" or out.reused_from or out.composed_from or out.carried or population_up_to_date
                or "tests_s" not in out.timings or conformance is None):
            return
        try:
            # the test phase is the preflight's hosts and then the population's, one after the other
            self.host.record_growth(run, round(out.timings["tests_s"] + out.timings.get("preflight_s", 0.0), 1),
                                    conformance.discovered)
        except (OSError, ValueError, subprocess.CalledProcessError) as e:
            self.say(f"build-local: the growth sample was not recorded ({type(e).__name__}: {e}); the verdict stands")

    def run(self) -> Outcome:
        out = Outcome()
        started = time.monotonic()
        run = self.run_dir
        label = (f"gate {self.host.repo} (pid {os.getpid()}, since {time.strftime('%Y-%m-%d %H:%M:%S')}"
                 + (f"{RUN_LABEL}{run}" if run is not None else "") + ")")
        lock_path = self.host.lock_path()
        lock = ExclusiveLock.try_take(lock_path, label)
        if lock is None:
            return self._finish(out, run, BUSY, f"another gate holds this worktree's gate lock ({lock_path}): "
                                f"{ExclusiveLock.holder(lock_path) or '(no label)'}; nothing ran, nothing is red: "
                                "re-run once it ends, or `python scripts/gate.py --await <its run>` reads "
                                "its verdict", EXIT_BUSY)
        with lock:
            # THE WORKTREE LEASE (DESIGN-landing-pipeline.md section 9.1): the gate holds it for its run, so no other agent's commit moves the tree
            # it measures (the commit guard refuses one) and no starter takes the worktree under it. Another holder's live
            # lease the gate was not handed is BUSY, like the gate lock: nothing ran and nothing is red.
            try:
                held = worktree_lease.hold(self.host.repo, "gate", label, "a gate run", present=self.lease)
            except worktree_lease.LeaseHeld as e:
                return self._finish(out, run, BUSY, f"the worktree is leased to another holder ({e}): nothing ran, "
                                    "nothing is red: re-run once it ends", EXIT_BUSY)
            try:
                return self._run_leased(out, run, label, started)
            finally:
                if held is not None:
                    held.release()

    def _run_leased(self, out: Outcome, run: Path | None, label: str, started: float) -> Outcome:
        """The gate's run under its gate lock and its lease (`run`)."""
        if run is not None:  # a detached gate's pid goes UNDER its lock: a pid file then proves the lock was taken,
            write_pid(run, os.getpid())   # and the lock (`gate_running`), never the reusable pid, proves it still runs
        # The pool the work BESIDE the critical path runs in (`_beside`); leaving it waits for that work, so no
        # gate returns while a thread it started still runs.
        with concurrent.futures.ThreadPoolExecutor(max_workers=len(BESIDE), thread_name_prefix="beside") as pool:
            self._pool = pool
            try:
                if run is None:
                    run = self.new_run()
                    write_pid(run, os.getpid())
                self.say(f"build-local: gate, run directory {run}")
                out.head, out.tree = self.host.head(), self.host.measured_tree()
                out.head_tree = self.host.head_tree()
                try:
                    out.base = self._base()
                except Exception:  # noqa: BLE001 — no base: the code lane (`Host.lane`), and nothing is reused
                    out.base = None
                if (prior := self.passes.reusable(run, out)) is not None:
                    return self._reused(out, run, started, *prior)
                return self._gate(out, label, started, run)
            except Exception as e:  # noqa: BLE001 — a defect in the driver still ends in a verdict line, never
                # silence: every caller BLOCKS on that line (MANDATORY-PRACTICES P2), so a traceback alone would
                # hang it.
                self.say(traceback.format_exc().rstrip())
                return self._finish(out, run, NOT_RUN_CAUSES["driver"].verdict,
                                    f"the gate driver failed: {type(e).__name__}: {e}", 2)

    def _reused(self, out: Outcome, run: Path, started: float, prior: Path, rec: dict) -> Outcome:
        """Answer from a recorded GREEN (`PassCarry.reusable`): no audit, slot, build or leg runs, and the line says so. Along a
        chain of reuses the line names the run that MEASURED the tree and that run's own verdict detail."""
        out.tree_end, out.reused_from = out.tree, rec.get("reused_from") or prior.name
        out.reused_detail = rec.get("reused_detail") or str(rec.get("line", "")).removeprefix(VERDICT).removesuffix(" ===")
        out.lane = rec.get("lane")  # a chain of reuses keeps what the first run measured
        out.tooling = rec.get("tooling")
        out.toolchain = rec.get("toolchain")
        out.timings["wall_s"] = round(time.monotonic() - started, 1)  # this gate's own seconds (landing_measure.py)
        return self._finish(out, run, str(rec["verdict"]),
                            f"REUSED (kb/Work PB3536): tree {out.tree[:12]} at head {(out.head or '?')[:12]} was gated "
                            f"in run {out.reused_from} and has not changed since, so nothing ran (run {run.name}); "
                            f"that gate: {out.reused_detail}", 0)

    def _beside(self, out: Outcome, name: str, work: Callable[[], tuple[list[str], list[str]]]) -> None:
        """Start `work` BESIDE the gate's critical path: a step that needs nothing the critical path
        is still making runs concurrently with it instead of in a serial valley ahead of it. `work` returns (its RED
        reasons, its output lines); the lines are printed whole when it is joined (`_join_beside`, once, before the
        verdict), so they never interleave with a leg's report. `name` is one of BESIDE."""
        if name not in BESIDE:
            raise ValueError(f"beside work {name!r} is not one of BESIDE {BESIDE}")
        if self._pool is None:
            raise RuntimeError("beside work can only start inside Gate.run, which owns its pool")
        out.beside.append((name, self._pool.submit(work)))

    def _join_beside(self, out: Outcome) -> None:
        """Join every piece of work started beside the critical path, in the order it was started: print its lines,
        merge its RED reasons, time the wait as `<name>_wait_s`. A piece that RAISED is a named RED with its
        traceback — never a silent pass, never an escape that leaves the gate without its verdict line."""
        while out.beside:
            name, future = out.beside.pop(0)
            t = time.monotonic()
            try:
                reds, lines = future.result()
            except Exception as e:  # noqa: BLE001 — see the docstring
                reds = [f"{name.upper().replace('_', ' ')} FAILED ({type(e).__name__}: {e})"]
                lines = traceback.format_exception(e)
            out.timings[f"{name}_wait_s"] = round(time.monotonic() - t, 1)
            for line in "".join(f"{l}\n" for l in lines).rstrip().splitlines():
                self.say(line)
            out.reasons += reds

    def new_run(self) -> Path:
        """A fresh run directory, numbered one past every run in the run root (RUN_DIR). The number is taken under the
        run root's lock, so two gates starting at once (two `build-local` launches in one worktree: the second ends
        BUSY at the gate lock, but its run directory is made before that) never share one, and the order of runs is
        the order they were made in, whatever the clock reads. TimeoutError (an OSError) when the lock stays held for
        RUNS_LOCK_WAIT_S: its holder hung."""
        self.run_root.mkdir(parents=True, exist_ok=True)
        lock_path = self.run_root / RUNS_LOCK
        lock = ExclusiveLock.take(lock_path, f"new run (pid {os.getpid()})", RUNS_LOCK_WAIT_S, poll_s=0.01)
        if lock is None:
            raise TimeoutError(f"the run root's lock {lock_path} stayed held for {RUNS_LOCK_WAIT_S:.0f} s, by "
                               f"{ExclusiveLock.holder(lock_path) or '(no label)'}")
        with lock:
            runs = run_dirs(self.run_root)
            run = self.run_root / f"{(run_order(runs[-1].name)[0] if runs else 0) + 1:06d}-{self.now():%Y%m%dT%H%M%SZ}"
            run.mkdir()
        return run

    def previous_run(self, current: Path) -> Path | None:
        """The newest EARLIER run that reached a verdict and kept a trx: its red classes run first (`_first`)."""
        for p in reversed(run_dirs(self.run_root)):
            if p != current and (p / VERDICT_FILE).exists() and any(p.glob("*.trx")):
                return p
        return None

    def _after_red(self, out: Outcome, previous: Path | None) -> None:
        """THE PLAN AFTER A RED (DESIGN-pipeline.md 5.2, `impact.plan`): when this worktree's previous gate was RED, this
        gate validates its fix, and it says what that runs: the cases and audits that failed there, plus every target
        whose key the change since the tree it measured moves (`impact.impact` over `Host.changed_paths`). The carry rule
        makes it so (a failed case's RED at its key keeps it running; a key the change moves holds no observation), so
        the plan selects nothing itself: it is the line and the record (`after_red`) the operator reads the fix's reach
        by. A previous record or tree it cannot read leaves no plan, and the line says why."""
        rec = read_record(previous) if previous is not None else None
        if not rec or not str(rec.get("verdict", "")).startswith("RED"):
            return
        try:
            failed = sorted(test_population.red_cases(sorted(previous.rglob("*.trx")))) + list(rec.get("audit_reds") or [])
            paths = self.host.changed_paths(str(rec.get("tree")), str(out.tree)) if rec.get("tree") and out.tree else None
            if paths is None:
                raise ValueError("a measured tree is unknown")
            plan = impact.plan(impact.impact(self.host.graph(), paths), failed)
        except (OSError, ValueError, git_door.GitError, buildgraph.GraphError, test_population.UnreadableTrx) as e:
            self.say(f"build-local: after the red of run {previous.name}: no plan ({type(e).__name__}: {e})")
            return
        out.after_red = {"run": previous.name, "failed": list(plan.failed), "paths": len(paths),
                         "targets": dict(plan.targets), "uncarried": plan.uncarried}
        self.say(f"build-local: after the red of run {previous.name}, the fix ({len(paths)} changed path(s)) runs "
                 f"{plan.describe()} (impact.plan, DESIGN-pipeline.md 5.2)")

    def _prune(self, current: Path, keep: tuple[str, ...] | list[str] = ()) -> None:
        """Delete the oldest runs past KEEP_RUNS, never `current` and never a run the verdict composes with (`keep`, the
        record's `composed_from`: DESIGN-test-build-ci §3.14.12 item 5, the record names runs a reader must find)."""
        for p in run_dirs(self.run_root)[:-KEEP_RUNS]:
            if p != current and p.name not in keep:
                shutil.rmtree(p, ignore_errors=True)

    def _gate(self, out: Outcome, label: str, started: float, run: Path) -> Outcome:
        # ⛔ THE AUDITS AND THE CORPUS FETCH NEVER RUN INSIDE THE GATE SLOT. They read only the
        # tree — no build output, no test result — so they need nothing the slot rations (concurrent builds and test
        # hosts, DESIGN-test-build-ci §3.14.6). Inside the slot they were 35-45 % of its hold (~230 s of serial Python
        # per gate, one core busy) while every other gate queued behind it. The fetch runs before the slot is taken; the
        # audits start with the lane and run beside the slot wait, the build and the test hosts.
        # ⛔ FIRST, THE TOOLCHAIN: CI runs exactly toolchain.env's versions, so a gate under any other
        # measures what CI will not run (#734 was GREEN here on Python 3.14 and RED in CI's 3.12). Nothing runs on it.
        # A tool whose version the host could not read just now (it did not answer, could not start, or answered no
        # version) is its own cause, never "absent": the gate must not tell the operator to install a tool that is
        # installed, and the line keeps what happened so a recurrence is root-caused from its record.
        host_tools = self.host.toolchain()
        cause, tools = host_tools.cause, host_tools.tools
        if cause == "toolchain":
            return self._finish(out, run, NOT_RUN_CAUSES["toolchain"].verdict,
                                f"this host's tools are not the merged tree's toolchain.env: {tools}; "
                                f"{toolchain.bump_advice(host_tools.expected)} (`python scripts/toolchain.py check "
                                f"--scope gate` lists them); nothing ran (run {run.name})", 2)
        if cause == "toolchain-unread":
            return self._finish(out, run, NOT_RUN_CAUSES["toolchain-unread"].verdict,
                                f"this host could not read a tool's version just now: {tools}. The tool is NOT shown "
                                "to be missing or of another version, so install nothing: this line is the record of "
                                "what happened, and a recurrence is root-caused from it (kb/Work PB5616); nothing ran "
                                f"(run {run.name})", 2)
        if cause is not None:
            raise ValueError(f"Host.toolchain answered the cause {cause!r}, which the gate does not stop on")
        out.toolchain = tools
        self.say(f"build-local: toolchain ({host_tools.expected.source if host_tools.expected else 'toolchain.env'}) {tools}")
        lane = self.host.lane(out.base, out.tree)
        out.lane, out.tooling = lane.name, lane.tooling
        self.say(f"build-local: {lane.name} lane (scripts/lane_classification.py) — {lane.reason}")
        # ⛔ THE AUDITS START NOW AND RUN BESIDE EVERYTHING AFTER. They read only the
        # tree and take about 40 s once the script self-tests are not among them (those run only when the change touches
        # tooling, `TOOLING_ONLY`), so they do not stand ahead of the slot and the build as a serial valley: a red one
        # STOPS the test hosts (`_audits`), and `_audit_red` ends the gate RED at each point it can be seen before they start
        # (fail fast: an audit-only red is found before the hosts start).
        self.host.self_test_verdicts = run   # the self-tests' verdict files are this run's record (self_tests.py)
        self._beside(out, "audits", lambda: self._audits(out, lane.tooling))
        if lane.inert:
            # ⭐ THE INERT LANE (DESIGN-test-build-ci.md §3.18): every changed path is one NO TEST reads
            # (the classification the CI `changes` job uses: no compiler test, proved by the inotify watch of every Linux
            # test run, and no script self-test, proved by self_tests.py's proof of the tooling flag on every run, which
            # the watch does not cover), so no slot, build, leg or self-test can measure anything about
            # it; the audits, which read it, are the gate: joined here. A path a self-test reads is the tooling lane.
            # CI's merge group runs
            # the script self-tests on Linux for every landing, the inert ones included.
            self._join_beside(out)
            if out.audit_reds:
                return self._audit_red(out, run, "the inert lane runs nothing but the audits, and one is RED: NO TEST RAN")
            return self._inert(out, run, lane)
        if lane.name == "tooling":
            # ⭐ THE TOOLING LANE (PIPELINE-REVIEW.md §13, "Build the approved lane"):
            # every changed path is tooling no compiler test and no build reads (CODE_READS, proved by the watch of every
            # Linux test run and the INERT LANE audit), or inert. The audits, the script self-tests among them, are the
            # gate: joined here, with no corpus fetch, slot, build or test host.
            self._join_beside(out)
            if out.audit_reds:
                return self._audit_red(out, run, "the tooling lane runs the audits and the script self-tests, and one is "
                                       "RED: NO TEST RAN")
            return self._tooling(out, run, lane)
        if lane.name == "suite":
            # ⭐ THE SUITE LANE (lane_classification.suite_lane): the change only adds conformance cases and their records.
            # The audits (the generator's refusals, the points records and the coverage among them), the generated
            # suite, and the added cases on the built compiler are the gate, with no slot and no whole population: the
            # merge group's whole population is the net, as for every lane.
            self._join_beside(out)
            if out.audit_reds:
                return self._audit_red(out, run, "the suite lane runs the audits, the generator and the added cases, and "
                                       "an audit is RED: NO TEST RAN")
            if (failed := self.generations.generate(out, self.passes.facets(tools))) is not None:
                return self._finish(out, run, "RED", f"GENERATED TARGET RED — {failed.kind}: {failed.text} — the added "
                                    f"cases did not run (run {run.name})", 1)
            return self._suite(out, run, lane)
        # ⭐ THE PRINTER LANES (kb/Work PB6855; plan r2 F6; scripts/printer_lanes.py): a diff under a printer's own code runs that
        # printer over the programs it may take. What each triggered lane selected goes on the verdict line (`_finish`), so a
        # lane that selects nothing says so; a lane the gate cannot run (a family reached its floor before the per-program run
        # exists, or a malformed declaration) is RED before any host, never a silently empty lane.
        printer = self.host.printer_lanes(out.base, out.tree)
        out.printer_lanes = printer.line
        self.say(f"build-local: {printer.line}")
        if printer.red:
            self._join_beside(out)
            return self._finish(out, run, "RED", f"PRINTER LANE RED — {printer.red} — no test host ran (run {run.name})", 1)
        # ⭐ THE TARGETS (kb/Work PB5207 stages 1 and 2, PB5218, PB5231; scripts/buildgraph.py): first every GENERATED target
        # is brought up to date (the conformance suite's manifests), because a test target that depends on one is keyed on
        # its OUTPUT; then each assembly's key at this tree; the store, shared by every worktree, answers which are UP TO
        # DATE (a pass at their key), and those start no host. The rest run, less what an earlier RED run of this worktree
        # passed at their key (`carry`, kb/Work PB5099).
        if (failed := self.generations.generate(out, self.passes.facets(tools))) is not None:
            self._join_beside(out)   # a generated target RED still reports the work beside it
            return self._finish(out, run, "RED", f"GENERATED TARGET RED — {failed.kind}: {failed.text} — no test host ran: a "
                                f"dependent's key would not be the suite it runs (kb/Work PB5231; run {run.name})", 1)
        store = self.host.store()
        for asm in GATED_ASSEMBLIES:
            k = out.keys.get(asm)
            rec = store.target_record(self.host.targets()[asm].name, k) if k else None
            if rec is not None:
                out.up_to_date[asm] = {"key": k, "worktree": rec.get("worktree"), "run": rec.get("run"),
                                       "evidence": rec.get("evidence"), "counts": rec.get("counts") or {}}
        todo = [asm for asm in GATED_ASSEMBLIES if asm not in out.up_to_date]
        for asm, u in out.up_to_date.items():
            self.say(f"build-local: {asm} is UP TO DATE: the store holds a pass at its key {u['key'][:12]} "
                     f"(run {u['run']} of {u['worktree']})")
        if not todo and not out.tooling:
            self._join_beside(out)
            if out.audit_reds:
                return self._audit_red(out, run, "the audits are the only work this gate has, and one is RED: NO TEST RAN")
            return self._finish(out, run, *self.generations.all_up_to_date(out, run, started))
        carry = self.passes.carry(run, out, todo)
        self._losses_carried(out, carry)
        if todo:   # the GnuCOBOL corpus is a test host's: a gate that runs none fetches nothing
            out.reasons += self.host.fetch_corpus(_no_slot, self.say)
        if self._audits_known_red(out):
            return self._audit_red(out, run, "an audit was RED before the slot, the build and any test host: NO TEST RAN")
        t = time.monotonic()
        try:
            slot = self.host.take_slot(label, self.say, lambda: self._audits_known_red(out))
        except QueueAbandoned:
            # ⛔ THE VERDICT IS KNOWN, SO THE TICKET LEAVES: an audit went RED while the gate queued, so the
            # slot is never taken, the tickets behind this one are served, and the worker reads the verdict now.
            out.timings["slot_wait_s"] = round(time.monotonic() - t, 1)
            return self._audit_red(out, run, "an audit was RED while the gate queued for the slot; its ticket was "
                                   "withdrawn and the slot never taken: NO TEST RAN")
        except ValueError as e:  # the shared gate settings turned malformed while this gate queued: stop, with the reason
            return self._finish(out, run, NOT_RUN_CAUSES["settings"].verdict, str(e), 2)
        out.timings["slot_wait_s"] = round(time.monotonic() - t, 1)
        out.timings["slot_taken_s"] = round(time.monotonic() - started, 1)  # WHEN the slot was taken, from the gate's start
        out.gate_class = gate_class_from_env()
        out.slot = slot.describe()  # acquire() has printed `gate-slot: took slot k of N …`; the verdict line names it
        try:
            return self._tested(out, run, slot, started, carry, todo)
        finally:
            slot.release()

    def _audits(self, out: Outcome, tooling: bool) -> tuple[list[str], list[str]]:
        """The audits as work BESIDE the critical path (`_beside`): returns (their RED reasons, their output
        lines), printed whole when joined. The reasons are recorded in `out.audit_reds` BEFORE the hosts are stopped, so
        the gate that finds the stop reads why. A RED audit stops the test hosts (`Host.stop_hosts`): the verdict is RED
        whatever they would have found, and every second they ran on was waste. A red self-test the runner says while
        the audits run does the same at once (`_red_at_once`). An audit phase that itself RAISES stops them too and is a
        named RED (`_join_beside`)."""
        lines: list[str] = []
        t = time.monotonic()
        try:
            # an unchanged self-test is REUSED; a CHANGE_SCOPED audit reads only the change (kb/Work PB5225)
            reds = self.host.audits(_no_slot, lines.append, tooling, audit_change(out.base, out.tree),
                                    at_once=lambda red: self._red_at_once(out, red))
        except Exception:
            out.audit_reds = ["AUDITS FAILED"]
            self._stop_hosts(lines.append)
            raise
        out.timings["audits_s"] = round(time.monotonic() - t, 1)
        out.audit_reds = reds
        if reds:
            self._stop_hosts(lines.append)
        return reds, lines

    def _red_at_once(self, out: Outcome, red: RedAtOnce) -> None:
        """A RED SELF-TEST SAID AT ONCE (`Host.audits`' `at_once`, on its listener's thread): its line is printed now,
        and the first one records its reason in `out.audit_reds` and stops the test hosts, as an audit phase that ends
        RED does (`_audits`), while the runner runs on to its end and its block; the gate's verdict line is the one that
        phase's end gives."""
        self.say(red.line)
        if not out.audit_reds:
            out.audit_reds = [red.reason]
            self._stop_hosts(self.say)

    def _stop_hosts(self, say: Callable[[str], None]) -> None:
        """`Host.stop_hosts`, for a gate that already has its verdict (a RED audit) or its exception: a host tree that
        SURVIVES the kill is a line `say` prints, never an exception that replaces the verdict or the audit's own
        failure."""
        try:
            self.host.stop_hosts()
        except OSError as survived:
            say(f"=== stopping the test hosts FAILED: {survived} (kb/Work PB6856); the gate goes on to its verdict ===")

    @staticmethod
    def _audits_known_red(out: Outcome) -> bool:
        """An audit is RED already (`_audits` sets `audit_reds` the moment the audit phase ends RED, and `_red_at_once`
        the moment the runner says a red self-test, each before it stops the hosts): the gate looks at each point it can
        still avoid the work after it, and never waits for the audits there."""
        return bool(out.audit_reds)

    def _audit_red(self, out: Outcome, run: Path, how: str) -> Outcome:
        """End the gate RED on a RED audit: join everything running beside (it prints the audits'
        blocks), then the verdict, naming the audit(s) and `how` it was found."""
        self._join_beside(out)
        return self._finish(out, run, "RED", f"{'; '.join(out.audit_reds)} — fail-fast: {how}; fix the audit "
                            f"and re-gate (run {run.name})", 1)

    def _inert(self, out: Outcome, run: Path, lane: lane_classification.Lane) -> Outcome:
        """THE INERT LANE's end: no build and no test host, because no test reads the change; the
        audits were joined, GREEN, before this."""
        out.tree_end = self.host.measured_tree()
        return self._finish(out, run, "GREEN", f"INERT LANE (kb/Work PB2878): {lane.reason}; the audits are GREEN, "
                            f"and no build or test host ran · toolchain {out.toolchain} (run {run.name})", 0)

    def _tooling(self, out: Outcome, run: Path, lane: lane_classification.Lane) -> Outcome:
        """THE TOOLING LANE's end: no build and no test host, because no compiler test reads the change;
        the audits, the script self-tests among them, were joined, GREEN, before this."""
        out.tree_end = self.host.measured_tree()
        return self._finish(out, run, "GREEN", f"TOOLING LANE (kb/Work PB4395): {lane.reason}; the audits and the script "
                            f"self-tests are GREEN, and no build or test host ran · toolchain {out.toolchain} "
                            f"(run {run.name})", 0)

    def _suite(self, out: Outcome, run: Path, lane: lane_classification.Lane) -> Outcome:
        """THE SUITE LANE's end: the changed cases run by the Conformance target's suite rows (`Host.suite_cases`) over the
        suite this gate generated; the audits were joined, GREEN, before this."""
        ok, line = self.host.suite_cases(out.base, out.tree, run, self.generations.handed(SUITE_ASSEMBLY), _no_slot,
                                         self.say)
        out.tree_end = self.host.measured_tree()
        if not ok:
            return self._finish(out, run, "RED", f"SUITE LANE RED — {line} (run {run.name})", 1)
        return self._finish(out, run, "GREEN", f"SUITE LANE: {lane.reason}; the audits are GREEN, and {line}; no "
                            f"slot or whole population ran · toolchain {out.toolchain} (run {run.name})", 0)

    @staticmethod
    def _losses_carried(out: Outcome, carry: Carry | None) -> None:
        """THE LOSS HISTORY THE VERDICT JUDGES BY (DESIGN-landing-pipeline.md section 3.1), read from `carry`, the
        earlier runs of this worktree at each target's key: the cases they left UNOBSERVED (`unobserved_before`), the
        names their hangs named (`hung_before`) and the runs whose host DIED (`died_before`); empty when no run
        qualifies. A loss counts only at the key it was observed at, so the gate reads the history wherever it fixes its
        keys: at the head it began with (`_gate`) and again at a settle commit (`_settle`)."""
        unobserved, hung, died = (carry.unobserved, carry.hung, carry.died) if carry is not None else ({}, {}, {})
        out.unobserved_before = {a: sorted(c) for a, c in unobserved.items() if c}
        out.hung_before = {a: sorted(c) for a, c in hung.items() if c}
        out.died_before = {a: sorted(c) for a, c in died.items() if c}

    def _settle(self, out: Outcome, run: Path, spawn: Spawn, todo: list[str],
                carry: Carry | None) -> tuple[Outcome | None, list[str], Carry | None]:
        """⭐ THE BUILT SETTLERS (DESIGN-landing-pipeline.md section 5.3), after the build and before everything that
        measures the head (the tracked-file list, the exclusive stage, the preflight, the population): each settler whose
        command reads the build of a target this gate tests (`settle.built_for`: the edges ratchet, when RepoDrift is in
        `todo`) runs over the built tree, and what it lowered is committed as the one `settle:` commit.
        THE GATE SETTLES BEFORE IT FIXES THE HEAD IT MEASURES: the commit waits for the audits started at the head the gate
        began with, and a RED one puts the settle back (the gate then ends RED on it, at the tree as merged); after the
        commit the head, its trees, every target's key, the targets to test, the passes carried and the loss history the
        verdict judges by (`_losses_carried`) are fixed again at the settle commit, the audits run again there, and the
        record names the head the gate began with (`settled_from`).
        A settler that fails, or a worktree no settler may commit in (`settle.SettleError`), leaves the tree as merged,
        which the drift stage judges, and the record and the verdict line say why (`unsettled`). Returns (an end of the
        gate or None, the targets to test, the passes carried)."""
        settlers = settle.built_for(todo)
        if not settlers or self._audits_known_red(out):
            return None, todo, carry
        began = out.head

        def audits_at_start() -> str | None:
            """Before the commit: the audits of the head the gate began with, waited for; None (commit) when GREEN."""
            for _, future in [b for b in out.beside if b[0] == "audits"]:
                future.exception()   # waits; an audit phase that raised has set its own red (`_audits`)
            return (f"the audits at {str(began)[:12]} are RED ({'; '.join(out.audit_reds)}), so the tree stays as merged"
                    if out.audit_reds else None)

        t = time.monotonic()
        try:
            settled = self.host.settle(spawn, settlers, lambda s: self.say(f"build-local: {s}"), audits_at_start)
        except settle.SettleError as e:   # refused before any settler ran, or ended by a path outside its files
            out.unsettled = f"not settled ({e})"
            self.say(f"build-local: settle: {out.unsettled}; the gate measures the tree as merged")
            return None, todo, carry
        finally:
            out.timings["settle_s"] = round(time.monotonic() - t, 1)
        if settled.failed:
            out.unsettled = "; ".join(f"{name} NOT SETTLED: {why}" for name, why in settled.failed.items())
        if settled.commit is None:
            return None, todo, carry
        self._join_beside(out)   # the audits of the head the gate began with, GREEN: their output is printed here
        out.settled_from, out.head = began, self.host.head()
        out.head_tree, out.tree = self.host.head_tree(), self.host.measured_tree()
        self.say(f"build-local: the gate measures the settle commit {str(out.head)[:12]} over {str(began)[:12]}, whose "
                 "audits were GREEN: its keys are fixed again there, and the audits run again there")
        self._beside(out, "audits", lambda: self._audits(out, bool(out.tooling)))
        if (failed := self.generations.generate(out, self.passes.facets(str(out.toolchain)))) is not None:
            self._join_beside(out)
            return self._finish(out, run, "RED", f"GENERATED TARGET RED — {failed.kind}: {failed.text} — at the settle "
                                f"commit; no test host ran (run {run.name})", 1), todo, carry
        for asm in [a for a, u in out.up_to_date.items() if out.keys.get(a) != u["key"]]:
            self.say(f"build-local: {asm} is no longer UP TO DATE: the settle commit moved its key")
            del out.up_to_date[asm]
        todo = [asm for asm in GATED_ASSEMBLIES if asm not in out.up_to_date]
        carry = self.passes.carry(run, out, todo)
        self._losses_carried(out, carry)
        return None, todo, carry

    def _tested(self, out: Outcome, run: Path, slot: Slot, started: float, carry: Carry | None,
                todo: list[str]) -> Outcome:
        """The build, the populations of the targets in `todo` (less what `carry` already passed), the post-build
        self-tests when the change touches a script, the checks, and the store records of what was proven: the part of
        the gate the slot rations."""
        spawn: Spawn = slot.spawn_kwargs
        if self._audits_known_red(out):   # one found in the instant between the queue's last look and the slot: build nothing
            return self._audit_red(out, run, "an audit was RED as the gate took the slot: NO TEST RAN")
        t = time.monotonic()
        if not self.host.build(spawn):
            return self._finish(out, run, "BUILD FAILED", "the solution did not build (see above)", 1)
        out.timings["build_s"] = round(time.monotonic() - t, 1)
        end, todo, carry = self._settle(out, run, spawn, todo, carry)
        if end is not None:
            return end
        if self._audits_known_red(out):
            return self._audit_red(out, run, "an audit was RED before any test host started: NO TEST RAN")
        # ⭐ THE EXCLUSIVE STAGE (DESIGN-landing-pipeline.md section 3.2): a target whose tests start a
        # build (scripts/build_targets.json `"stage": "exclusive"`) runs here, after the build and before the preflight,
        # alone, with every gate slot held; it is in `todo` only when its key moved (a build file changed). The audits go
        # on beside it: they are no test host.
        # ⭐ THE TRACKED-FILE LIST (DESIGN-landing-pipeline.md section 3.3): listed once here, after the settle step, so it
        # is the head the gate measures, and before any host that measures it; every one of them is handed it.
        try:
            self.legs.list_tracked(run)
        except OSError as e:
            return self._finish(out, run, NOT_RUN_CAUSES["driver"].verdict, f"the tracked files could not be listed: {e}", 2)
        exclusive = [asm for asm in self.host.exclusive() if asm in todo]
        listed = self.legs.exclusive(out, run, spawn, exclusive, carry, slot)
        if self.host.hosts_live.stopped_any():
            return self._audit_red(out, run, "an audit that ran beside the exclusive stage was RED and STOPPED its host: "
                                   "NO POPULATION RAN")
        if out.hung:
            return self._lost(out, run, "in the EXCLUSIVE stage (DESIGN-landing-pipeline.md section 3.2)")
        population = [asm for asm in todo if asm not in exclusive]
        # The listings (the population each host's trx is checked against) and, when the change touches tooling, the
        # self-tests that read the BUILT assemblies run BESIDE the hosts: each only lists tests,
        # and the hosts are the gate's longest step.
        listed |= self.legs.pool_listings(spawn, population)
        # ⭐ THE PREFLIGHT (DESIGN-test-build-ci.md §3.14.15): the declared classes whose red
        # means a derived or pinned file is stale (scripts/build_targets.json), one host per assembly, beside the listings
        # and before the whole population. A red one ENDS THE GATE RED here: the population does not run (the owner's
        # decision changes "order, don't skip" for this one case). A green one leaves the population to run less its cases,
        # which the population check reads from the preflight's own trx, so no case runs twice. An assembly of the
        # exclusive stage has none: that stage ran it whole, alone, its drift classes with it.
        try:
            pre_reds = self.legs.preflight(out, run, spawn, population, carry, listed)
        except PopulationError as e:
            for future in listed.values():   # no listing process outlives the slot
                future.exception()
            self._join_beside(out)
            return self._finish(out, run, NOT_RUN_CAUSES["population"].verdict,
                                f"the population could not be listed: {e}", 2)
        if pre_reds:
            for future in listed.values():   # no listing process outlives the slot
                future.exception()
            self._join_beside(out)
            # the tree and keys at the end, so a re-gate at unchanged keys carries the preflight's passes (`PassCarry.carry`)
            out.tree_end = self.host.measured_tree()
            out.keys_end = self.passes.end_keys(out)
            # the reds beside its own (an exclusive stage's, a case lost twice), then what it could not judge, named apart
            red = self._judged_reds(out, run)
            apart = "".join(f"; {w}" for w in [*(r for r in red.reds if not r.startswith(f"{PREFLIGHT} RED: ")),
                                               *self._losses(out, run, red.judged, red.whole)])
            # what it observed (`gate_legs.observed`): a failed case's own named cause first, never a fixed guess at one
            seen = out.preflight.get("observed")
            return self._finish(out, run, "RED", f"{PREFLIGHT} RED: {'; '.join(pre_reds)} — fail-fast: "
                                f"{seen + '; ' if seen else ''}the whole population did NOT run (preflight "
                                f"{out.timings.get('preflight_s', 0):.1f} s; kb/Work PB5872){'; ' + '; '.join(out.reasons) if out.reasons else ''}"
                                f"{apart} · {out.slot} · toolchain {out.toolchain} (run {run.name})", 1)
        if self.host.hosts_live.stopped_any():
            return self._audit_red(out, run, "an audit that ran beside the preflight was RED and STOPPED its hosts: NO "
                                   "POPULATION RAN")
        if out.preflight.get("verdict") not in (None, "GREEN"):
            # the preflight LOST ITS OBSERVATION (`Legs.preflight`'s verdict): a host of it HUNG or DIED, or its failed cases
            # are all UNJUDGED (host) or UNOBSERVED; the population would run behind the same code
            for future in listed.values():
                future.exception()
            return self._lost(out, run, f"in the {PREFLIGHT}")
        preflown = {a: tuple(c) for a, c in (out.preflight.get("classes") or {}).items()}
        listings: dict[str, Counter] | None = None
        plan: dict[str, Path | None] = {asm: None for asm in population}
        # ⭐ THE PROGRAM DIFFERENTIAL (scripts/gate_differential.py; DESIGN-test-build-ci.md §3.14.13). The Conformance
        # host's plan is DEFERRED: the other hosts start now, and in its own thread the capture (the compiles the capture
        # store does not hold, made through the compiled-program store its host then hits: one compile of each program)
        # decides which of its cases are carried, each by the carry rule at its key in the one store; every case the host
        # runs is recorded there from its trx, PASS or RED (`Differ.record`). Anything it cannot read leaves the whole
        # population to run.
        asm_d = gate_differential.ASSEMBLY
        selection: list[gate_differential.Selection] = []   # set by whichever thread made it
        prepared: gate_differential.Prepared | None = None
        handed = self.generations.handed(asm_d)
        if asm_d in todo:
            prepared = self.differential.prepare(out, self.passes.facets(str(out.toolchain)), handed)

        def differential(say: Callable[[str], None]) -> gate_differential.Selection | None:
            """The capture and the selection over Conformance's own listing (joined here: ~2 s, no file written)."""
            try:
                listing = listed[asm_d].result()[0]
            except PopulationError as e:
                say(f"build-local: program differential: Conformance could not be listed ({e}); nothing is carried")
                return None
            inputs = gate_differential.case_inputs(listing, prepared.manifest, prepared.blobs)
            sel = self.differential.select(prepared, self.differential.capture(prepared, inputs, run, spawn, handed, say),
                                           inputs, say, str(out.head or ""))
            if sel is not None:
                selection.append(sel)
            return sel

        if carry is not None or preflown:
            # A RETRY, and a population less the preflight's cases, needs the population first (what the carried passes
            # and the preflight leave is the listing less them), where a whole run joins the listings after the hosts: ~2 s
            # each, already running beside the preflight.
            try:
                listings = self.legs.listings(listed, run)
            except PopulationError as e:
                return self._finish(out, run, NOT_RUN_CAUSES["population"].verdict,
                                    f"the population could not be listed: {e}", 2)
            plan = self.legs.plan(out, run, listings, carry, population, preflown)
        if prepared is not None and asm_d in plan:
            retry = plan[asm_d]

            def conformance_plan() -> Path | None | object:
                """Conformance's plan, in its host thread: its retry (or whole run) when nothing is carried, else the cases
                neither an earlier run nor the differential passed (`Legs.plan` over the one Carry)."""
                sel = differential(self.say)
                if sel is None or not sel.carried:
                    return retry
                merged = self._with_differential(carry, sel)
                kept, runs = dict(out.carried), list(out.composed_from)
                one = self.legs.plan(out, run, {asm_d: listed[asm_d].result()[0]}, merged, [asm_d], preflown)
                out.carried, out.composed_from = {**kept, **out.carried}, runs or out.composed_from
                if not merged.passed.get(asm_d):
                    sel.carried.clear()   # `Legs.plan` dropped every carried pass of a host red in an earlier run
                return one.get(asm_d, Legs.NO_HOST)
            plan[asm_d] = conformance_plan
        if out.tooling:
            self._beside(out, "post_build_self_tests", lambda: self.host.built_self_tests(spawn))
        previous = self.previous_run(run)
        self._after_red(out, previous)
        first = self.legs.first(out, run, previous)
        hosts_started = time.monotonic()
        out.runs += self.legs.run_hosts(out, run, first, spawn, hosts_started, plan)
        out.timings["tests_s"] = round(time.monotonic() - hosts_started, 1)
        reds = [r for r in out.runs if r.red]
        if reds:
            out.timings["first_red_s"] = round(min(r.finished_s for r in reds), 1)
        self._join_beside(out)
        if self.host.hosts_live.stopped_any():
            # A RED audit stopped the hosts (`_audits`): what they wrote is a partial run, no population to measure. ⛔ A RED
            # audit that came after every host had exited (a script self-test that hung past the last host)
            # stopped none: their results are whole, so the populations are measured, each EXACT green one's pass
            # is recorded in the store, and the verdict is RED for the audit alone. The cases a stopped run's trx
            # observed are still recorded at their keys (`Differ.record`), so they carry into the next gate.
            out.tree_end = self.host.measured_tree()
            out.keys_end = self.passes.end_keys(out)
            self.differential.record(out, run, selection[0] if selection else None)
            return self._audit_red(out, run, "an audit that ran beside the test hosts was RED and STOPPED them: their "
                                   "results are partial and NOT measured")
        try:
            listings = listings or self.legs.listings(listed, run)
        except PopulationError as e:
            return self._finish(out, run, NOT_RUN_CAUSES["population"].verdict,
                                f"the population could not be listed: {e}", 2)
        if selection:
            out.differential = selection[0].record()
            if (capture_cpu := self.host.cpu.get(CAPTURE_CPU)) is not None:
                out.differential["capture_cpu_s"] = capture_cpu
            # the one Carry the population check composes: an earlier run's passes and the cases the differential carried
            carry = self._with_differential(carry, selection[0])
        self.legs.check_populations(out, listings, run, carry, todo)
        hosted = {r.asm for r in out.runs} | set(preflown)   # a preflight host is handed its assembly's outputs too
        stale = self.generations.check_generated(out, run, [a for a in GATED_ASSEMBLIES if a in hosted])
        out.timings["wall_s"] = round(time.monotonic() - started, 1)
        out.tree_end = self.host.measured_tree()  # a tree edited WHILE it was gated is never reused (`PassCarry.reusable`).
        # ..but a TARGET whose declared inputs did not move keeps its pass: its key at the end tree
        out.keys_end = self.passes.end_keys(out)  # equals its key at the start
        self.passes.record_passes(out, run, [a for a in todo if a not in stale], self.generations.outputs())
        self.differential.record(out, run, selection[0] if selection else None)
        self._prune(run, out.composed_from)
        return self._verdict(out, run)

    @staticmethod
    def _with_differential(carry: Carry | None, selection: gate_differential.Selection) -> Carry:
        """The passes this gate carries: an earlier run's at each key (`carry`, kb/Work PB5099) and, for Conformance, the
        cases the program differential found passed at their digest. One Carry, so one plan and one
        population check compose both; a host red in an earlier run still drops every carried pass of it (`Legs.plan`)."""
        asm = gate_differential.ASSEMBLY
        passed = {a: Counter(c) for a, c in carry.passed.items()} if carry is not None else {a: Counter() for a in GATED_ASSEMBLIES}
        passed[asm] = passed.get(asm, Counter()) | selection.carried
        return Carry(list(carry.runs) if carry is not None else [], passed,
                     red_hosts=set(carry.red_hosts) if carry is not None else set())

    def _verdict(self, out: Outcome, run: Path) -> Outcome:
        pops = out.populations

        def one(a: str) -> str:
            if a in out.up_to_date:
                u = out.up_to_date[a]
                return (f"{a} up to date (run {u['run']} of {Path(str(u['worktree'])).name}, "
                        f"{int((u.get('counts') or {}).get('ran', 0)):,} cases)")
            return f"{a} {pops[a].ran:,}/{pops[a].discovered:,} ran" if a in pops else f"{a} UNMEASURED"

        tally = " · ".join(one(a) for a in GATED_ASSEMBLIES)
        skipped = sum(p.skipped for p in pops.values())
        first = f"{len(out.first)} class(es) first" if out.first else "no class first"
        differential = int(out.differential.get("carried", 0)) if out.differential else 0
        carried = sum(p.carried for p in pops.values()) - differential
        pre = out.preflight
        detail = (f"{tally} (skipped {skipped:,})" + self.generations.detail()
                  + (f" · {PREFLIGHT} GREEN: {sum((pre.get('cases') or {}).values()):,} case(s) of "
                     f"{sum(len(c) for c in (pre.get('classes') or {}).values())} class(es) in "
                     f"{out.timings.get('preflight_s', 0):.1f} s, before the population (kb/Work PB5872)"
                     if pre.get("verdict") == "GREEN" else "")
                  + (f" · passes recorded: {', '.join(out.recorded)}" if out.recorded else "")
                  + (f" · {carried:,} carried from run(s) {', '.join(out.composed_from)} (kb/Work PB5099)" if carried > 0 else "")
                  + (f" · Conformance {differential:,} carried as byte-identical to passed cases at harness key "
                     f"{str(out.differential.get('harness'))[:12]} (program differential, kb/Work PB4333)" if differential else "")
                  + (f" · {out.slot}" if out.slot else "")
                  + (f" · toolchain {out.toolchain}" if out.toolchain else "") + f" ({first}; run {run.name})")
        # The red hosts by THE TABLE (`_judged_reds`). Nothing is re-run here (a flake is never retried inside the run,
        # CLAUDE.md).
        judged, reds, whole, hung, died = self._judged_reds(out, run)
        lost = whole | hung | died   # hosts whose unmeasured population is their loss, named once by its own words
        problems = (reds + [r for r in out.reasons if not any(r.startswith(f"{a} POPULATION ") for a in lost)]
                    + [f"{a} POPULATION NOT EXACT" for a in pops if pops[a].defective and a not in lost])
        host = self._unjudged(out, run, judged, whole)
        hangs = f"; {self._hangs(out)}" if out.hung else ""
        deaths = f"; {self._deaths(out)}" if out.died else ""
        if problems:
            return self._finish(out, run, "RED", f"{'; '.join(problems)}{hangs}{deaths}{'; ' + host if host else ''} — {detail}", 1)
        if out.hung:
            return self._finish(out, run, HUNG, f"{self._hangs(out)}{deaths}{'; ' + host if host else ''} — {detail}", 1)
        if host:
            return self._finish(out, run, NOT_RUN_CAUSES["host-exhausted"].verdict, f"{host}{deaths} — {detail}", 2)
        if died:
            return self._finish(out, run, NOT_RUN_CAUSES["host-died"].verdict, f"{self._deaths(out)}"
                                f"{'; ' + self._unobserved_words(out) if out.unobserved else ''} — {detail}", 2)
        if out.unobserved:
            return self._finish(out, run, NOT_RUN_CAUSES["unobserved"].verdict, f"{self._unobserved_words(out)} — {detail}", 2)
        # GREEN: every case and host the carried runs could not judge was observed and passed here (a host by `host_case`)
        seen = {a: set(c) for a, c in out.unobserved_before.items()}
        for a, names in out.hung_before.items():
            seen.setdefault(a, set()).update(names)
        for a in out.died_before:
            seen.setdefault(a, set()).add(host_case(a, "died"))
        out.observed_again = {a: sorted(cs) for a, cs in seen.items() if cs}
        again_n = sum(len(c) for c in out.observed_again.values())
        return self._finish(out, run, "GREEN", detail + (
            f" · {again_n:,} case(s) or host(s) a carried run could not judge OBSERVED AND PASSED here "
            f"({', '.join(c for cs in out.observed_again.values() for c in cs[:3])}): the train is released only when an "
            "open kb/Work defect names each in `flaky_cases` (DESIGN-landing-pipeline.md section 3.1)" if again_n else ""), 0)

    def _lost(self, out: Outcome, run: Path, where: str) -> Outcome:
        """THE GATE'S END AT A STAGE THAT LOST ITS OBSERVATION before the whole population ran (`where`: the exclusive
        stage, the preflight): a host of it HUNG or DIED, or the preflight's failed cases are all unjudged by THE TABLE of
        DESIGN-landing-pipeline.md section 3.1 (`gate_verdict.classed`: UNJUDGED (host) or UNOBSERVED). RED when a red
        stands beside the loss (`_judged_reds`: a case or host lost twice, a red host of an earlier stage; an audit's or
        the corpus's reason), else what was lost, in `_verdict`'s order: HUNG (exit 1), NOT RUN [host-exhausted],
        [host-died] or [unobserved] (exit 2). Every loss is named (`_losses`). The tree and keys at the end are measured,
        so the next gate of the same tree carries this one's loss (`PassCarry.carry`)."""
        self._join_beside(out)
        out.tree_end = self.host.measured_tree()
        out.keys_end = self.passes.end_keys(out)
        red = self._judged_reds(out, run)
        words = "; ".join(self._losses(out, run, red.judged, red.whole))
        tail = f" — {where}: the whole population did NOT run · {out.slot} · toolchain {out.toolchain} (run {run.name})"
        if problems := red.reds + out.reasons:
            return self._finish(out, run, "RED", f"{'; '.join(problems)}; {words}{tail}", 1)
        if out.hung:
            return self._finish(out, run, HUNG, words + tail, 1)
        if red.judged.exhausted:
            return self._finish(out, run, NOT_RUN_CAUSES["host-exhausted"].verdict, words + tail, 2)
        if out.died:
            return self._finish(out, run, NOT_RUN_CAUSES["host-died"].verdict, words + tail, 2)
        return self._finish(out, run, NOT_RUN_CAUSES["unobserved"].verdict, words + tail, 2)

    def _judged_reds(self, out: Outcome, run: Path) -> Reds:
        """THE GATE'S RED HOSTS BY THE TABLE (DESIGN-landing-pipeline.md section 3.1), for each end that reads them: the
        verdict (`_verdict`), a stage that lost its observation (`_lost`) and the preflight's red. Over the run's one
        judgement of every red host so far (`gate_legs.host_judgement` over `red_stems`), a red host of `out.runs` (the
        population's, the exclusive stage's) is `<assembly> RED` unless a class of the table takes its red; so is what was
        lost twice (`_twice`), and each preflight red reason is `PREFLIGHT RED: <reason>`. Records the UNOBSERVED cases of
        `out.runs` (`_unobserved`)."""
        stems = red_stems(out)
        judged, texts = host_judgement(run, stems)
        # ⛔ THE HOST'S RED IS NOT A TEST RED (scripts/host_resources.py): a red host whose every red case
        # shows a host-resource signature (or whose log does, when it could not run) is the host running out, so its
        # cases are UNJUDGED: a verdict of NOT RUN [host-exhausted] when nothing else is red, and named apart from the
        # test reds when something is.
        host_reds = {s for s in stems if judged.host_is_the_hosts(s)}
        # ⛔ A HUNG HOST IS NO RED OF ITS OWN: the watchdog killed it, so its red and its unmeasured
        # population are the hang's, named once by `_hangs`; every other red is still the change's.
        hung = {r.asm for r in out.runs if r.hung}
        # ⛔ A NON-OBSERVATION IS NO RED OF ITS OWN (DESIGN-landing-pipeline.md section 3.1): a host whose every failed case the harness could not
        # observe learned nothing about the tree; a case unobserved again after a carried run's non-observation is RED.
        unobserved_hosts = self._unobserved(out, run, judged, texts, host_reds | hung)
        # ⛔ A HOST THAT DIED IS NO RED OF ITS OWN (DESIGN-landing-pipeline.md section 3.1): vstest's run was aborted under
        # it, so the cases it did not report were never judged; a death beside a failed case that is a test red stays RED.
        died = {r.asm for r in out.runs if r.died and r.asm not in host_reds | hung
                and all(UNOBSERVED_MARK in t for t in texts.get(r.asm, {}).values())}
        again = self._twice(out, judged)
        reds = [f"{r.asm} RED" for r in out.runs if r.red and r.asm not in host_reds | hung | unobserved_hosts | died]
        reds = [again] + reds if again else reds
        # A preflight red ends the gate before the population (`_tested`); its cases are read by the population check as
        # ran, so this keeps any path that reaches here past one from counting a failed case GREEN.
        reds += [f"{PREFLIGHT} RED: {r}" for r in out.preflight.get("reasons") or []]
        return Reds(judged, reds, judged.whole_host & host_reds, hung, died)

    @staticmethod
    def _losses(out: Outcome, run: Path, judged: host_resources.Judgement, whole: set[str]) -> list[str]:
        """The words for what a gate could not judge, each named apart from any red (DESIGN-landing-pipeline.md section
        3.1): its hangs (`_hangs`), the cases the host left unjudged (`_unjudged`, which records them), its deaths
        (`_deaths`) and its UNOBSERVED cases (`_unobserved_words`)."""
        host = Gate._unjudged(out, run, judged, whole)
        return [*([Gate._hangs(out)] if out.hung else []), *([host] if host else []),
                *([Gate._deaths(out)] if out.died else []), *([Gate._unobserved_words(out)] if out.unobserved else [])]

    @staticmethod
    def _hangs(out: Outcome) -> str:
        """The verdict's words for the hosts the hang watchdog killed: each one's tests, idle reading and
        stacks file, and what follows from it."""
        named = "; ".join(gate_watchdog.Hang(**h).said() for h in out.hung)
        return (f"{named} — a hang is no test red: the same tree is gated again, and a host HUNG again there in a test "
                "this hang names is RED — UNJUDGED TWICE (DESIGN-landing-pipeline.md section 3.1)")

    @staticmethod
    def _deaths(out: Outcome) -> str:
        """The verdict's words for the hosts that DIED (`out.died`): each one's log line saying so and the listed cases
        it never reported, and what follows from it."""
        def one(stem: str, line: str) -> str:
            pop = out.populations.get(stem)
            never = sum(pop.never_ran.values()) if pop is not None else 0
            return f"{stem}'s test host DIED ({line[:160]})" + (f", {never:,} listed case(s) never ran" if never else "")
        return ("; ".join(one(s, line) for s, line in out.died.items()) + " — a death is no test red: the same tree is "
                "gated again, which runs that assembly whole, and a host that dies again there is RED — UNJUDGED TWICE "
                "(DESIGN-landing-pipeline.md section 3.1)")

    @staticmethod
    def _unobserved(out: Outcome, run: Path, judged: host_resources.Judgement, texts: dict[str, dict[str, str]],
                    excluded: set[str]) -> set[str]:
        """THE UNOBSERVED CLASS (DESIGN-landing-pipeline.md section 3.1): per red host of `out.runs` outside `excluded`
        (the host's own reds and the hung hosts), its UNOBSERVED cases by the table (`gate_verdict.classed`), into
        `out.unobserved`. Returns the hosts whose red is wholly unobserved: no failed case of it is FAILED, and the trx
        accounts for the red (no case went unreported)."""
        whole: set[str] = set()
        for r in out.runs:
            if not r.red or r.asm in excluded:
                continue
            cases = classed(r.asm, texts.get(r.asm, {}), judged)
            if not cases.unobserved:
                continue
            out.unobserved[r.asm] = list(cases.unobserved)
            if not cases.failed and PassCarry.red_explained(run, r.asm):
                whole.add(r.asm)
        return whole

    @staticmethod
    def _twice(out: Outcome, judged: host_resources.Judgement) -> str:
        """THE ARM RED — UNJUDGED TWICE (DESIGN-landing-pipeline.md section 3.1), "" when nothing is lost twice: a case
        UNOBSERVED in a carried run of this tree and again here (`out.unobserved`: the preflight's reading,
        `Legs.preflight`, and `_unobserved`'s), a host HUNG again in a name a carried run's hang named (`hang_names`), and
        a host that DIED again; each only in a run whose host shows no resource signature (`judged`)."""
        if judged.exhausted:
            return ""
        hung = [(str(h.get("name")), sorted(names & set(out.hung_before.get(asm, ()))))
                for h in out.hung for asm, names in [hang_names(h)]]
        names = [f"{a}: {c}" for a, cs in out.unobserved.items() for c in cs if c in set(out.unobserved_before.get(a, ()))]
        parts = ([f"{len(names):,} case(s) the harness could not observe in a carried run of this tree and could not "
                  f"observe again here ({', '.join(names[:3])}{' …' if len(names) > 3 else ''})"] if names else [])
        parts += [f"{stem} HUNG again in {', '.join(again[:3])}, which a carried run's hang named"
                  for stem, again in hung if again]
        parts += [f"{stem}'s test host DIED again (it died in run {', '.join(out.died_before[asm])})"
                  for stem in out.died if (asm := stem.removeprefix(PREFLIGHT_PREFIX)) in out.died_before]
        return (f"UNJUDGED TWICE: {'; '.join(parts)}, on a host that showed no resource signature: the tree cannot finish "
                "them, a red located like any other (DESIGN-landing-pipeline.md section 3.1)") if parts else ""

    @staticmethod
    def _unobserved_words(out: Outcome) -> str:
        """The NOT RUN [unobserved] verdict's words (`gate_verdict.unobserved_named`) and what follows."""
        return (f"{unobserved_named(out.unobserved)}: gate the same tree again, which runs only what this gate did not "
                "pass; a case unobserved again is RED — UNJUDGED TWICE (DESIGN-landing-pipeline.md section 3.1)")

    @staticmethod
    def _unjudged(out: Outcome, run: Path, judged: host_resources.Judgement, whole: set[str]) -> str:
        """The verdict's words for the cases the host left unjudged ("" when the host did not run out), each written to
        `<run>/unjudged.txt` and the record: the resource named, how many, the first few, and what to do."""
        if not judged.exhausted:
            return ""
        out.exhausted = list(judged.resources)
        out.unjudged = {a: list(c) for a, c in judged.unjudged.items()} | {a: ["*"] for a in whole}
        names = [f"{a}: {c}" for a, cs in out.unjudged.items() for c in cs]
        (run / UNJUDGED_FILE).write_text("".join(f"{n}\n" for n in names), encoding="utf-8", newline="\n")
        return (f"{unjudged_named(judged, out.unjudged, f'; every one in {run.name}/{UNJUDGED_FILE}')} and gate again, "
                "which runs only what this gate did not pass (kb/Work PB5697, PB5099, PB6643)")

    def _record(self, out: Outcome, run: Path) -> dict:
        return {"schema": RECORD_SCHEMA, "verdict": out.verdict, "line": out.line, "exit_code": out.exit_code,
                "head": out.head, "tree": out.tree, "tree_end": out.tree_end, "base": out.base,
                "head_tree": out.head_tree, "settled_from": out.settled_from, "unsettled": out.unsettled,
                "toolchain": out.toolchain,
                "reused_from": out.reused_from, "reused_detail": out.reused_detail, "reasons": out.reasons,
                "composed_from": out.composed_from, "carried": out.carried,
                "keys": out.keys, "keys_end": out.keys_end, "differential": out.differential, "after_red": out.after_red, "up_to_date": out.up_to_date, "recorded": out.recorded, "audit_reds": out.audit_reds,
                "generated": out.generated, "preflight": out.preflight, "hung": out.hung, "died": out.died,
                "hung_before": out.hung_before, "died_before": out.died_before,
                "exhausted": out.exhausted, "unjudged": out.unjudged, "peak_commit_bytes": out.peak_commit_bytes,
                "unobserved": out.unobserved, "unobserved_before": out.unobserved_before, "observed_again": out.observed_again,
                "slot": out.slot, "gate_class": out.gate_class, "lane": out.lane, "tooling": out.tooling, "first": out.first, "printer_lanes": out.printer_lanes,
                "runs": [vars(r) for r in out.runs], "timings": out.timings,
                "assembly_wall_s": Legs.assembly_walls(out), "effective_concurrency": Legs.concurrency(out),
                "populations": {a: {"discovered": p.discovered, "ran": p.ran, "skipped": p.skipped, "exact": p.exact}
                                for a, p in out.populations.items()}}


def print_flush(line: str) -> None:
    print(line, flush=True)


def audit_change(base: str | None, tree: str | None) -> tuple[str, str] | None:
    """What a CHANGE_SCOPED audit reads (kb/Work PB5225): the (base, measured tree) pair, or None (everything) when either
    is unknown. The one derivation the gate's audit phase (`Gate._audits`) and the audits-only run (`audits_only`) share."""
    return (base, tree) if base and tree else None


def audits_only(host: Host, base: str | None, say: Callable[[str], None] = print_flush) -> int:
    """⛔ THE GATE'S AUDITS AND NOTHING ELSE (DESIGN-orchestrator-loop.md section 17.7): the audit phase of
    the gate exactly as `Gate._gate` runs it — the same base (`--base`, else the merge base with origin/main), the same
    measured tree and lane (`Host.lane`: SELF-TESTS only when the change touches tooling), the same change scope
    (`audit_change`) and the same `Host.audits` (gate_audits.AUDITS through `Host.audit_commands`, its prerequisites, the
    first red stopping the rest) — with no lock, run directory, gate slot, build or test host, and no record a landing reads
    (its CLI holds a check slot and runs BelowNormal, `capacity.hold_check`):
    it proves nothing a gate proves but the audits. An implementer runs it GREEN before READY (cobol-implementer.md step
    8), and `train.py build` runs it on the merged train before the gate, so an audit red, which names its path, drops the
    member that introduced the path instead of costing a gate and its probes. Prints each red self-test's line the moment
    the runner says it (`Host.audits`' `at_once`), then each audit's block and the gate's `=== <AUDIT>: RED` lines, then
    one verdict line (AUDITS_VERDICT); exit 0 GREEN, 1 RED."""
    tree = host.measured_tree()
    try:
        base = base or host.default_base()
    except Exception:  # noqa: BLE001 — no base: the full lane, exactly as the gate decides it (`Gate.run`)
        base = None
    lane = host.lane(base, tree)
    say(f"gate audits: {lane.name} lane (scripts/lane_classification.py) — {lane.reason}")
    lines: list[str] = []
    t = time.monotonic()
    reds = host.audits(_no_slot, lines.append, lane.tooling, audit_change(base, tree), at_once=lambda red: say(red.line))
    for line in lines:
        say(line)
    scope = f"the gate's {len(host.audit_commands(lane.tooling))} audit(s) ({lane.name} lane, base {(base or 'none')[:12]})"
    secs = time.monotonic() - t
    if reds:
        say(f"{AUDITS_VERDICT}RED — {'; '.join(reds)} — {scope} in {secs:.1f}s; fix it before READY: the train's gate "
            f"would be RED on it ===")
        return 1
    say(f"{AUDITS_VERDICT}GREEN — {scope} in {secs:.1f}s; the whole population did NOT run ===")
    return 0


def named_audits(host: Host, base: str | None, names: Sequence[str], say: Callable[[str], None] = print_flush) -> int:
    """THE NAMED AUDITS, EACH ALONE (`--audits-only --audit NAME ...`; DESIGN-landing-pipeline.md section 5.2): the
    audits-only run (`audits_only`: the same base, measured tree and change scope, the prerequisites first, each audit in
    its gate form) of exactly the named audits of this tree's gate, a TOOLING_ONLY one included, and no audit stops
    another (`Host.audits`' `only`): each judges the tree alone, so an audit a red stopped in a whole run is judged, and
    the READY stamp's base control (probe.observe) asks one audit's answer at another commit. A name that is no audit of
    this tree is said ABSENT (ABSENT_AUDIT). Prints each red self-test's line the moment the runner says it, then each
    audit's block and the gate's `=== <AUDIT>: RED` lines, then one verdict line (AUDITS_VERDICT): RED when a named audit
    is red (exit 1), NOT RUN when none is red and a name is absent (exit 2), else GREEN (exit 0)."""
    known = {name for name, _ in host.audit_commands(True)}
    present = tuple(dict.fromkeys(n for n in names if n in known))
    absent = [n for n in dict.fromkeys(names) if n not in known]
    tree = host.measured_tree()
    try:
        base = base or host.default_base()
    except Exception:  # noqa: BLE001 — no base: the full lane's change scope, as `audits_only` decides it
        base = None
    lines: list[str] = []
    t = time.monotonic()
    reds = (host.audits(_no_slot, lines.append, True, audit_change(base, tree), only=present,
                        at_once=lambda red: say(red.line)) if present else [])
    for line in lines:
        say(line)
    for name in absent:
        say(ABSENT_AUDIT.format(name=name))
    scope = f"{len(present)} named audit(s), each alone (base {(base or 'none')[:12]}) in {time.monotonic() - t:.1f}s"
    if reds:
        say(f"{AUDITS_VERDICT}RED — {'; '.join(reds)} — {scope} ===")
        return 1
    if absent:
        say(f"{AUDITS_VERDICT}NOT RUN — no audit of this tree is named {', '.join(absent)} — {scope} ===")
        return 2
    say(f"{AUDITS_VERDICT}GREEN — {scope}; the other audits and the whole population did NOT run ===")
    return 0


def rederive_main(run: Path, dry_run: bool) -> int:
    """`--rederive RUN [--dry-run]` (PB5218; `PassCarry.rederive`): what the run's own evidence proves, each
    target's key at its recorded tree and at its worktree's HEAD tree now, and which targets a gate at HEAD would run. 0
    when it is proved (and, without --dry-run, the record rewritten and the passes it proved exact stored), 1 when
    refused, 2 when RUN is no run of a worktree."""
    wt = run.parent.parent.parent
    if run.parent != wt / RUN_ROOT or not run.is_dir():
        print(f"{VERDICT}NOT RUN — {run} is not a run directory of a worktree ({RUN_ROOT}/<run>) ===")
        return 2
    host = Host(wt)
    passes = PassCarry(host, wt / RUN_ROOT, say=print)
    rd = passes.rederive(run)
    for line in rd.found:
        print(f"  found    {line}")
    for line in rd.refusals:
        print(f"  REFUSED  {line}")
    rec = read_record(run) or {}
    facets = passes.facets(str(rec.get("toolchain") or ""))

    def keys_at(tree: str | None) -> dict[str, str] | None:
        try:
            return host.target_keys(tree, facets) if tree else None
        except buildgraph.Unresolved as e:   # a generated dependency with no record at its key (kb/Work PB5231)
            print(f"  UNRESOLVED  the keys at {tree[:12]}: {e}")
            return None

    then = keys_at(str(rec.get("tree")) if rec.get("tree") else None)
    head_tree = host.head_tree()
    now = keys_at(head_tree)
    for asm in GATED_ASSEMBLIES:
        print(f"  {asm}: key at the run's tree {str(rec.get('tree'))[:12]} {(then or {}).get(asm)}; at HEAD's tree "
              f"{str(head_tree)[:12]} (head {str(host.head())[:12]}) {(now or {}).get(asm)}")
    same = [a for a in GATED_ASSEMBLIES if then and now and then.get(a) == now.get(a)]
    how = (f"at HEAD the run's evidence stands for {', '.join(same) or 'no target'}; a gate there runs "
           f"{', '.join(a for a in GATED_ASSEMBLIES if a not in same) or 'no test host'}") if rd.record is not None \
        else "nothing is carried"
    if rd.record is None:
        print(f"=== REDERIVE {run.name}: REFUSED — {len(rd.refusals)} reason(s); {how} ===")
        return 1
    if not dry_run:
        passes.write_rederived(run, rd)
    print(f"=== REDERIVE {run.name}: PROVED ({rd.level}){' — dry run, nothing written' if dry_run else ''}; {how} ===")
    return 0


def unthrottled() -> None:
    """⛔ NO PROCESS OF A GATE RUNS POWER-THROTTLED (`process_job.unthrottle_tree`): Windows applies
    EcoQoS to a background session's processes, and an audit measured 0.18 CPU-s a second throttled against 0.99 opted out.
    The opt-out is per process, so the gate opts itself and everything it starts out before any audit or host starts. A
    refusal is said, and the gate runs on: it changes how fast the gate is, never what it finds."""
    try:
        process_job.unthrottle_tree()
    except OSError as e:
        print(f"=== gate: the opt-out of power throttling FAILED ({e}); this gate's processes may run throttled "
              "(kb/Work PB6992) ===", flush=True)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--base", help="the change's cut point (default: git merge-base HEAD origin/main)")
    ap.add_argument("--await", dest="await_run", metavar="RUN", help="read a gate's verdict from its run directory: "
                    f"the line and exit code; NOT RUN [verdict] (2) when its process DIED without one, PENDING "
                    f"({AWAIT_PENDING_EXIT}) when --wait-s passes first (kb/Work PB3536)")
    ap.add_argument("--worktree", metavar="DIR", help="--await: the worktree that gated RUN; a relative RUN is its run "
                    "(the form an agent returns), never this checkout's")
    ap.add_argument("--wait-s", type=float, default=AWAIT_WAIT_S, help=f"--await: how long to wait for the verdict "
                    f"(default {AWAIT_WAIT_S}, under a tool call's 10-minute limit)")
    ap.add_argument("--run", metavar="RUN", help="(the detached gate itself, started by build-local; not by hand)")
    ap.add_argument("--lease", metavar="ID", help="the worktree lease this gate runs under (a job's or an implementer's; "
                    f"default ${worktree_lease.PRESENT_ENV}): without it a live lease of another holder makes the gate BUSY")
    ap.add_argument("--rederive", metavar="RUN", help="re-derive a run's population evidence from its own trx, host logs "
                    "and HEAD's reflog, and rewrite its record (the original kept beside it) when it is proved (kb/Work "
                    "PB5205); a relative RUN is --worktree's")
    ap.add_argument("--dry-run", action="store_true", help="--rederive: say what it proves and write nothing")
    ap.add_argument("--audit-shape", action="store_true", help="the ONE SHAPE audit: no live line names a gate mode "
                    "(kb/Work PB3022)")
    ap.add_argument("--audits-only", action="store_true", help="the gate's audits and nothing else, on this worktree "
                    "(its audit phase, lane and change scope; BelowNormal in a check slot, with no gate slot, build, test host or "
                    "record): GREEN before an "
                    "implementer's READY, and the train's pre-check (kb/Work PB6401)")
    ap.add_argument("--audit", action="append", metavar="NAME", help="--audits-only: run only this audit (repeatable), "
                    "each named one to its own verdict, none stopped by another's red: the READY stamp's base control")
    args = ap.parse_args()
    if args.audit and not args.audits_only:
        ap.error("--audit names an audit of the audits-only run: give --audits-only")
    if args.audits_only:
        slot = hold_check(f"audits-only {REPO}", say=print_flush)
        try:
            unthrottled()
            if args.audit:
                return named_audits(Host(), args.base, args.audit)
            return audits_only(Host(), args.base)
        finally:
            if slot is not None:
                slot.release()
    if args.audit_shape:
        return audit_shape_main()
    if args.rederive:
        return rederive_main(resolve_run(args.rederive, args.worktree), args.dry_run)
    if args.await_run:
        run = resolve_run(args.await_run, args.worktree)
        code, line = watch(run, args.wait_s, gate_running(run))
        print(line, flush=True)
        return code
    if args.run:
        capacity.govern()
        unthrottled()
        return Gate(Host(), REPO / RUN_ROOT, base=args.base, run_dir=Path(args.run), lease=args.lease).run().exit_code
    capacity.govern()
    gate = Gate(Host(), REPO / RUN_ROOT, base=args.base)
    lease = worktree_lease.presented(args.lease)
    return launch_and_follow(gate.new_run, lambda run: [sys.executable, str(Path(__file__).resolve()), "--run",
                                                        str(run), *(["--base", args.base] if args.base else []),
                                                        *(["--lease", lease] if lease else [])],
                             print_flush)


if __name__ == "__main__":
    ensure_utf8(line_buffering=True)  # the gate log is tailed while the gate runs
    sys.exit(main())
