#!/usr/bin/env python3
"""gate_legs.py - THE TEST POPULATIONS A GATE RUNS (kb/Work PB5099; docs/rearchitecture/DESIGN-orchestrator-loop.md section 16.5,
step 2): the plan of the retry, the listings, the classes that run first, the hosts and their heartbeat, the population check and the walls
and concurrency the record reports. `Legs` is built over the `Generations` it hands the hosts, and never calls back into `Gate`."""
from __future__ import annotations

import concurrent.futures
import re
import shutil
import subprocess
import sys
import threading
import time
from collections import Counter
from pathlib import Path
from typing import Callable, NamedTuple

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
import buildgraph  # noqa: E402  — THE targets, their keys and the one store of their passes (kb/Work PB5207)
from pipeline.capacity import Heartbeat  # noqa: E402
from test_population import GATED_ASSEMBLIES, LINUX_GATE_RESULTS, PopulationError, UnreadableTrx, check as check_population, failed_texts, failure_causes, not_passed, read_trx, red_classes  # noqa: E402
from gate_verdict import NOT_RUN_CAUSES, PREFLIGHT_PREFIX, HostRun, Outcome, classed  # noqa: E402
from gate_host import CI_BOUNCE_RESULTS, Host, Spawn, host_env  # noqa: E402
from gate_reuse import Carry, PassCarry  # noqa: E402
import host_resources  # noqa: E402  — THE host-resource signatures and their one judgement
from gate_generated import Generations  # noqa: E402

#: The mark a listed name cut short ends with (tests/_shared/Gate/GateOnly.cs `GateOnly.Truncation`, the same text): a line of a
#: retry file ending in it names every case whose display name it begins, so `<class>.` and the mark name every case of
#: that class (a display name is `<namespace>.<class>.<method>(…)`).
TRUNCATION = "···"


def listed_class(name: str) -> str:
    """The class of a listed display name (`<namespace>.<class>.<method>(...)`, a long one cut short with the mark)."""
    return name.split("(", 1)[0].removesuffix(TRUNCATION).rsplit(".", 1)[0]


def in_classes(name: str, classes: tuple[str, ...] | list[str]) -> bool:
    """Whether the case `name` (a listed or trx display name, `<namespace>.<class>.<method>(…)`) is a case of one of the
    fully qualified `classes`."""
    return any(name.startswith(c + ".") for c in classes)


#: ⛔ A TEST HOST THAT DIED (DESIGN-landing-pipeline.md section 3.1, the evidence table's UNJUDGED (not run) row): vstest's
#: own words when the test host process ended under its run, `The active test run was aborted. Reason: Test host process
#: crashed : …`, followed by `Test Run Aborted.`; its trx lacks every listed case it had not reported. Matched without
#: regard to case: vstest spells it `Test Run` too.
HOST_DIED = re.compile(r"The active test run was aborted\b.*", re.IGNORECASE)


def host_died(log: str) -> str | None:
    """THE DEATH OF A HOST, read from its log: the line saying vstest's run was aborted under it (HOST_DIED), or None."""
    m = HOST_DIED.search(log)
    return m.group(0).strip() if m else None


def red_stems(out: Outcome) -> list[str]:
    """The file stems of a gate's red hosts so far: its population's and its exclusive stage's (`out.runs`, a stem is the
    assembly) and its preflight's (`out.preflight["runs"]`, `preflight-<assembly>`)."""
    return [r.asm for r in out.runs if r.red] + [str(p["name"]) for p in out.preflight.get("runs") or []
                                                 if isinstance(p, dict) and p.get("red") and p.get("name")]


def host_judgement(run: Path, stems: list[str]) -> tuple[host_resources.Judgement, dict[str, dict[str, str]]]:
    """⛔ THE RUN'S ONE JUDGEMENT OF ITS RED HOSTS against the host (`host_resources.judge`), which every reader of a
    failed case classes it by (`gate_verdict.classed`: the gate's verdict and stage ends, `Legs.preflight`,
    scripts/preflight.py): for each red host's file stem in `run` (`red_stems`), its failed cases' texts, whether its trx
    accounts for its red (`PassCarry.red_explained`) and its log; with each one's failed cases' texts. A trx that cannot
    be read gives no texts: its red stays a test red, and the reader that reads it names the file."""
    hosts = []
    for stem in stems:
        trx, log = run / f"{stem}.trx", run / f"{stem}.log"
        try:
            failures = failed_texts([trx]) if trx.is_file() else {}
        except UnreadableTrx:
            failures = {}
        hosts.append(host_resources.HostEvidence(
            stem, True, PassCarry.red_explained(run, stem), failures,
            log.read_text(encoding="utf-8", errors="replace") if log.is_file() else ""))
    return host_resources.judge(hosts), {h.asm: h.failures for h in hosts}


class PreflightReading(NamedTuple):
    """What one assembly's preflight host's trx says (`read_preflight`), its failed cases each in one class of THE TABLE
    of DESIGN-landing-pipeline.md section 3.1 (`gate_verdict.classed`)."""
    ran: int                  #: the cases it ran
    failed: list[str]         #: its FAILED cases, the test reds, by name
    reds: list[str]           #: the RED reasons, each naming the assembly; empty when it has none
    red_classes: list[str]    #: the declared classes with a FAILED case or no case
    unobserved: list[str]     #: its UNOBSERVED cases: the harness could not observe them, so neither a red nor a pass
    unjudged: list[str]       #: its UNJUDGED (host) cases: a host-resource signature explains them, neither a red nor a
                              #: pass; `*` when the host could not run at all (`Judgement.whole_host`)
    caseless: tuple[str, ...] = ()   #: the RED reasons no FAILED case accounts for: a host red, a trx that cannot be
                                     #: read, a declared class that ran no case
    cause: str | None = None  #: the first FAILED case whose own error message names a cause, `<case>: <cause>`
                              #: (`test_population.failure_cause`); None when none does


#: WHAT A RED OF A DECLARED PREFLIGHT CLASS MEANS (scripts/build_targets.json `preflight`): a derived or pinned file is
#: stale. A verdict says it only of a red it describes (`observed`): never of a red whose own message names its cause.
STALE_PIN = "a derived or pinned file is stale"


def observed(reads: dict[str, PreflightReading], pinned: dict[str, tuple[str, ...]]) -> str:
    """WHAT A RED PREFLIGHT OBSERVED, in its verdict line's words (the gate's fail-fast verdict, `gate.Gate.run`, and
    `scripts/preflight.py`'s RED line), over each assembly's reading: the first named cause of a FAILED case
    (`PreflightReading.cause`); else, when every FAILED case is of a class the targets file declares (`pinned`, each
    assembly's `preflight` classes, never the drift stage's), what such a red means (STALE_PIN), said as the
    declaration's meaning; else that no failed case's message names its cause. Empty when no case FAILED: its reds then
    say what was observed (a host red with no red case, a declared class that ran no case, a trx that cannot be
    read)."""
    if cause := next((r.cause for r in reads.values() if r.cause), None):
        return cause
    failed = [(asm, case) for asm, r in reads.items() for case in r.failed]
    if not failed:
        return ""
    if all(in_classes(case, pinned.get(asm, ())) for asm, case in failed):
        return (f"{STALE_PIN}, what a red of a class scripts/build_targets.json declares means; no failed case's "
                "message names its cause")
    return "no failed case's message names its cause"


def read_preflight(asm: str, classes: tuple[str, ...], trx: Path, host_red: bool, lost: bool, log: str,
                   judged: host_resources.Judgement) -> PreflightReading:
    """THE PREFLIGHT'S RED RULES, in one place: the gate (`Legs.preflight`) and `scripts/preflight.py`
    both read a host's trx through it. Its failed cases are classed by THE TABLE of DESIGN-landing-pipeline.md section
    3.1 as the population's are (`gate_verdict.classed`, over `judged`, the run's one judgement, `host_judgement`): only a
    FAILED case is a red; an UNJUDGED (host) or an UNOBSERVED one is named apart. RED is a FAILED case, a host red that no
    case accounts for, a trx that cannot be read, or a declared class that ran no case (a stale declaration fails
    loudly). A host's red is accounted for when it is the host's (`Judgement.host_is_the_hosts`), or when its failed cases
    are all UNOBSERVED and its trx accounts for its red (`PassCarry.red_explained`), as `gate.Gate._unobserved` reads a
    population host. A host LOST under the run (`lost`: it HUNG, or it DIED, `host_died`), or one the host could not run
    (`Judgement.whole_host`), with no FAILED case is no red of the preflight: what it did not run it did not refuse.
    `log`: the host's log name, for the reason."""
    try:
        ran = read_trx(trx).definitions if trx.is_file() else Counter()
        cases = classed(trx.stem, failed_texts([trx]) if trx.is_file() else {}, judged)
    except UnreadableTrx as e:
        unread = f"{asm}: its preflight trx cannot be read ({e})"
        return PreflightReading(0, [], [unread], [], [], [], (unread,))
    # the host's whole: the host ran out and its red no case explains, so every case it did not pass is unjudged
    whole = trx.stem in judged.whole_host and judged.host_is_the_hosts(trx.stem)
    failed, apart = list(cases.failed), (list(cases.unobserved), ["*"] if whole else list(cases.unjudged))
    reds: list[str] = []
    caseless: list[str] = []
    red_classes = [c for c in classes if any(in_classes(n, (c,)) for n in failed)]
    cause = None
    if failed:
        reds.append(f"{asm} {', '.join(failed[:3])}" + (f" and {len(failed) - 3} more" if len(failed) > 3 else ""))
        causes = failure_causes([trx])
        cause = next((f"{n}: {causes[n]}" for n in failed if n in causes), None)
    elif lost or whole:
        return PreflightReading(sum(ran.values()), failed, [], [], *apart)
    elif host_red and not (judged.host_is_the_hosts(trx.stem)
                           or (cases.unobserved and PassCarry.red_explained(trx.parent, trx.stem))):
        caseless.append(f"{asm}: its preflight host ended red with no red case ({log})")
    if missing := [c for c in classes if not any(in_classes(n, (c,)) for n in ran)]:
        caseless.append(f"{asm}: declared class(es) {', '.join(missing)} ran no case (scripts/build_targets.json "
                        "declares a class this assembly does not run)")
        red_classes += missing
    return PreflightReading(sum(ran.values()), failed, reds + caseless, red_classes, *apart, tuple(caseless), cause)


class Legs:
    """One gate's test populations over a host (kb/Work PB5099)."""

    def __init__(self, host: Host, say: Callable[[str], None], generations: Generations,
                 heartbeat: Callable[[], Heartbeat] = Heartbeat, heartbeat_poll_s: float = 1.0):
        """`heartbeat`: makes the clock of the line the test phase writes while the hosts run (`run_hosts`), polled every
        `heartbeat_poll_s`; the self-test steps it."""
        self.host, self.say, self.generations = host, say, generations
        self.heartbeat, self.heartbeat_poll_s = heartbeat, heartbeat_poll_s
        #: The run's tracked-file list every host is handed (`list_tracked`, DESIGN-landing-pipeline.md section 3.3); None until it is written.
        self.tracked: Path | None = None

    def list_tracked(self, run: Path) -> None:
        """Write the run's tracked-file list once, of the head the gate measures and before any host that measures it
        starts (`Host.tracked_files`), and hand it to every host this gate starts from then on (`run_hosts`,
        `gate_host.host_env`)."""
        self.tracked = self.host.tracked_files(run)

    def plan(self, out: Outcome, run: Path, listings: dict[str, Counter], carry: Carry | None,
             todo: list[str], preflight: dict[str, tuple[str, ...]] | None = None) -> dict[str, Path | None]:
        """THE RETRY AT EACH TARGET'S KEY (kb/Work PB5099), LESS THE PREFLIGHT: per assembly of
        `todo`, the listed cases the carried passes (`carry`) do not cover and that are no case of a class the green
        preflight ran (`preflight`, by assembly), written one name per line to `<run>/only-<assembly>.txt` for the host's
        retry hook (ONLY_CASES). Returns, per assembly that has a case left, its retry file (None: its whole population,
        when neither covers any of it); an assembly with none left has no host. Records the runs this gate composes with
        and how many cases it carries; the preflight's cases are not carried, they ran in this gate (its own trx, which
        the population check reads beside the host's)."""
        preflight = preflight or {}
        lefts = {asm: not_passed(listings[asm], carry.passed[asm] if carry is not None else Counter()) for asm in todo}
        for asm in (carry.red_hosts if carry is not None else set()) & set(todo):
            # ⛔ A HOST WHOSE RED THE CASES DO NOT EXPLAIN (`red_explained`: a class or collection cleanup failure, a crash
            # after the last result, no verdict line, a failure count beside a failed case that the trx does not name)
            # has a cause no retry of cases reaches, and composing around it would turn a deterministic host failure
            # GREEN: the host runs the whole assembly again.
            carry.passed[asm] = Counter()
            lefts[asm] = dict(listings[asm])
        ran = {asm: sum(c for n, c in listings[asm].items() if in_classes(n, preflight.get(asm, ()))) for asm in todo}
        lefts = {asm: {n: c for n, c in left.items() if not in_classes(n, preflight.get(asm, ()))}
                 for asm, left in lefts.items()}
        to_run = {asm: sum(left.values()) for asm, left in lefts.items()}
        carried = {asm: sum(listings[asm].values()) - to_run[asm] - ran[asm] for asm in todo}
        plan: dict[str, Path | None] = {}
        for asm, left in lefts.items():
            if not left:
                continue
            if not carried[asm] and not ran[asm]:
                plan[asm] = None
                continue
            plan[asm] = run / f"only-{asm}.txt"
            plan[asm].write_text("".join(f"{n}\n" for n in left), encoding="utf-8", newline="\n")
        if any(ran.values()):
            self.say("build-local: the preflight ran " + ", ".join(f"{a} {ran[a]:,}" for a in todo if ran[a])
                     + " case(s), so the population runs the rest: "
                     + ", ".join(f"{a} {to_run[a]:,} to run" for a in todo) + " (kb/Work PB5872)")
        if any(carried.values()):
            # merged: the exclusive stage plans its assemblies before the population plans the rest (`exclusive`)
            out.carried, out.composed_from = {**out.carried, **{a: c for a, c in carried.items() if c}}, carry.runs
            whence = (f"earlier runs of this worktree passed cases at these targets' keys (runs {', '.join(carry.runs)})"
                      if carry.runs else "no earlier run of this worktree is carried")
            self.say(f"build-local: {whence}, and the program differential carries the Conformance cases byte-identical "
                     f"to a passed one where it applies, so only the rest runs: "
                     + ", ".join(f"{a} {carried[a]:,} carried / {to_run[a]:,} to run" for a in todo)
                     + " (kb/Work PB5099, PB5218, PB4333)")
        return plan

    def pool_listings(self, spawn: Spawn, todo: list[str]) -> dict[str, concurrent.futures.Future]:
        """Start the `--list-tests` hosts (scrubbed, ~2 s each) of the assemblies in `todo` beside the test hosts;
        `listings` joins them."""
        pool = concurrent.futures.ThreadPoolExecutor(max_workers=max(len(todo), 1), thread_name_prefix="listing")
        try:
            return {asm: pool.submit(self.host.listing, asm, spawn, self.generations.handed(asm)) for asm in todo}
        finally:
            pool.shutdown(wait=False)

    @staticmethod
    def listings(listed: dict[str, concurrent.futures.Future], run: Path) -> dict[str, Counter]:
        """Join the listings (`pool_listings`) and keep each in the run directory; raises PopulationError when one could
        not be made."""
        listings = {}
        for asm, future in listed.items():
            names, raw = future.result()
            listings[asm] = names
            (run / f"listing-{asm}.txt").write_text(raw, encoding="utf-8", newline="\n")
        return listings

    def first(self, out: Outcome, run: Path, previous: Path | None) -> Path | None:
        """THE CLASSES THAT RUN FIRST: every test class with a red case in this worktree's previous run
        (`previous`: the run `Gate.previous_run` found), its newest hand-run Linux gate (`LINUX_GATE_RESULTS`) or the merge-group run that bounced its
        pull request (`CI_BOUNCE_RESULTS`, fetched first) — every source test_population.TRX_WRITERS
        names — written to
        `<run>/first-classes.txt` for the hosts' orderer (FIRST_CLASSES); None when there is none. A source it cannot read is named on the console and kept in the run directory, and the
        gate goes on: this orders the run, it never selects it."""
        self.say(self.host.fetch_bounce_results())
        sources = [p for p in (previous, self.host.repo / LINUX_GATE_RESULTS,
                               self.host.repo / CI_BOUNCE_RESULTS) if p is not None]
        classes: set[str] = set()
        for source in sources:
            try:
                classes |= red_classes(sorted(source.rglob("*.trx")))
            except UnreadableTrx as e:
                self.say(f"build-local: ⚠ a trx the first classes are read from is unreadable ({e}; "
                         f"{self._keep_unreadable(run, e.path)}); the order goes on without it")
        out.first = sorted(classes)
        if not classes:
            return None
        path = run / "first-classes.txt"
        path.write_text("".join(f"{c}\n" for c in out.first), encoding="utf-8", newline="\n")
        self.say(f"build-local: {len(classes)} class(es) red at the previous run or the merge queue run first: "
                 + ", ".join(out.first[:5]) + (" …" if len(classes) > 5 else ""))
        return path

    @staticmethod
    def _keep_unreadable(run: Path, path: Path) -> str:
        """Copy a trx that could not be read into the run directory as `unreadable-<its directory>-<its name>.bad`
        (never a `.trx`: later readers glob a run directory's trx files and must not meet it), and say where it is, or
        why it could not be kept."""
        kept = run / f"unreadable-{path.parent.name}-{path.name}.bad"
        try:
            shutil.copy2(path, kept)
        except OSError as e:
            return f"not kept: {e}"
        return f"kept as {kept.name}"

    #: What a DEFERRED plan returns when every case of its assembly is carried: that host does not start.
    NO_HOST = object()

    def run_hosts(self, out: Outcome, run: Path, first: Path | None, spawn: Spawn, hosts_started: float,
                  plan: dict[str, "Path | None | Callable[[], Path | None | object]"], prefix: str = "") -> list[HostRun]:
        """The planned assemblies CONCURRENTLY, one host each, each printed through the one leg report
        (scripts/test_leg_report.py) in a fixed order whatever order they finished in. `plan` (`plan`, kb/Work PB5099,
        PB5218) names each assembly that runs: None for its whole population, a retry file for its cases not yet passed,
        or a DEFERRED plan (the program differential's capture), called in that host's own thread once
        the others have started, which returns one of those or NO_HOST; an assembly it does not name (up to date, or every
        case carried) starts no host. `prefix`: the hosts' file names in the run directory are `<prefix><assembly>`
        (PREFLIGHT_PREFIX for the preflight's). Returns each host's run, in that fixed order; none when a
        RED audit stopped them (`_audits`)."""
        asms = [a for a in GATED_ASSEMBLIES if a in plan]

        def how(p) -> str:
            return ("its preflight classes" if prefix else "whole population" if p is None
                    else "after its capture" if callable(p) else "cases not yet passed")
        self.say("build-local: " + ("preflight: " if prefix else "")
                 + (", ".join(f"{a} ({how(plan[a])})" for a in asms) or "no test host: nothing to run")
                 + (" concurrently" if len(asms) > 1 else ""))

        stop_beat, finished = threading.Event(), []   # `finished`: appended by each host thread (list.append is atomic)

        def one(asm: str) -> tuple[str, int | None, float, float]:
            only = plan[asm]() if callable(plan[asm]) else plan[asm]
            if only is self.NO_HOST:
                finished.append(asm)
                return asm, None, 0.0, time.monotonic() - hosts_started
            # one observation log per ASSEMBLY (buildgraph.observation_log): its preflight host and its population host
            # run one after the other and append to it, so the hand-off check after the hosts reads both
            env = host_env(first, buildgraph.observation_log(run, asm), only, self.generations.handed(asm), self.tracked)
            t = time.monotonic()
            rc = self.host.run_host(asm, run, env, spawn, f"{prefix}{asm}", self.say)
            finished.append(asm)   # at the host's own return, not at pool.map's submission-order yield
            return asm, rc, time.monotonic() - t, time.monotonic() - hosts_started

        # THE HEARTBEAT: the hosts write only their own logs, so the gate's console log (the one the
        # loop's progress report reads as the group's act) is silent from the line above to the verdict, 20 minutes and
        # more of a whole-population run. A line at every HEARTBEAT_S says the gate is alive and in its test phase.
        def beat() -> None:
            hb = self.heartbeat()
            while not stop_beat.wait(self.heartbeat_poll_s):
                if hb.due():
                    self.say(f"build-local: tests running, {len(finished)} of {len(asms)} test host(s) finished, "
                             f"{time.monotonic() - hosts_started:.0f} s since the hosts started")

        beater = threading.Thread(target=beat, name="heartbeat", daemon=True)
        beater.start()
        try:
            with concurrent.futures.ThreadPoolExecutor(max_workers=max(len(asms), 1)) as pool:
                results = {}
                for asm, rc, wall, fin in pool.map(one, asms):
                    results[asm] = (rc, wall, fin)
        finally:
            stop_beat.set()
            beater.join()
        if self.host.hosts_live.stopped_any():
            return []   # stopped by a RED audit (`_audits`): a killed host's log is no report, `_audit_red` ends the gate
        runs: list[HostRun] = []
        for asm in asms:
            rc, wall, fin = results[asm]
            if rc is None:   # a deferred plan carried every case: no host ran, and the population check composes it
                continue
            # THE ONE RULE for what a host prints: a green host its verdict line, a red one its
            # COMPLETE output. Its exit code is the host's verdict: 0 green, anything else red.
            rep = subprocess.run([sys.executable, str(REPO / "scripts" / "test_leg_report.py"), "--name", f"{prefix}{asm}",
                                  "--log", str(run / f"{prefix}{asm}.log"), "--rc", str(rc)],
                                 capture_output=True, text=True, encoding="utf-8", errors="backslashreplace")
            for line in (rep.stdout + rep.stderr).splitlines():
                self.say(line)
            hang = self.host.hangs.get(f"{prefix}{asm}")   # killed by the hang watchdog
            if hang is not None:
                out.hung.append(hang.record())
            red = rep.returncode != 0 or hang is not None
            # a red host the watchdog did not kill, whose log says vstest's run was aborted under it, DIED (`host_died`)
            died = host_died(self._log_text(run / f"{prefix}{asm}.log")) if red and hang is None else None
            if died is not None:
                out.died[f"{prefix}{asm}"] = died
            runs.append(HostRun(asm, rc, red, round(wall, 1), round(fin, 1), hang.record() if hang is not None else None,
                                self.host.cpu.get(f"{prefix}{asm}"), died))
        return runs

    @staticmethod
    def _log_text(log: Path) -> str:
        """A host's log, "" when it wrote none."""
        try:
            return log.read_text(encoding="utf-8", errors="replace")
        except OSError:
            return ""

    def exclusive(self, out: Outcome, run: Path, spawn: Spawn, asms: list[str], carry: Carry | None,
                  slot) -> dict[str, concurrent.futures.Future]:
        """⛔ THE EXCLUSIVE STAGE (DESIGN-landing-pipeline.md section 3.2): the assemblies `asms` whose
        tests start a build (`"stage": "exclusive"` in scripts/build_targets.json), after the solution build and before the
        preflight, ONE AT A TIME, with every gate slot held (`slot` widened through `Host.widen_slot` and narrowed again
        whatever happens) and no other host of this gate started: a nested build never waits on a host loaded by a
        population. Each is listed, then runs what `carry` did not pass (`plan`); its run joins `out.runs` and is read by
        the population check and the verdict as any host's. Returns each one's listing as a finished future, the shape
        `pool_listings` hands `listings`. Records `exclusive_s`."""
        if not asms:
            return {}
        started = time.monotonic()
        listed: dict[str, concurrent.futures.Future] = {}
        self.host.widen_slot(slot, self.say)
        try:
            for asm in asms:
                future: concurrent.futures.Future = concurrent.futures.Future()
                try:
                    future.set_result(self.host.listing(asm, spawn, self.generations.handed(asm)))
                except PopulationError as e:
                    future.set_exception(e)
                    listed[asm] = future
                    continue   # the population check names it UNMEASURED: no listing, no host
                listed[asm] = future
                plan = self.plan(out, run, {asm: future.result()[0]}, carry, [asm])
                if asm in plan:
                    self.say(f"build-local: exclusive stage: {asm}, alone, every gate slot held (DESIGN-landing-pipeline.md section 3.2)")
                    out.runs += self.run_hosts(out, run, None, spawn, time.monotonic(), {asm: plan[asm]})
                if out.hung:
                    break   # a hung build-starter: the gate ends HUNG (`Gate._tested`), the rest does not run
        finally:
            self.host.narrow_slot(slot)
        out.timings["exclusive_s"] = round(time.monotonic() - started, 1)
        return listed

    def preflight(self, out: Outcome, run: Path, spawn: Spawn, todo: list[str], carry: Carry | None,
                  listed: dict[str, concurrent.futures.Future] | None = None) -> list[str]:
        """THE PREFLIGHT (owner: "why ... are we waiting for a known red to appear, then handle
        the error?"): for each assembly of `todo` that declares preflight classes (scripts/build_targets.json,
        `Host.preflight`), one host, all CONCURRENTLY, each running exactly its declared classes (its retry file names each
        as `<class>.` and the truncation mark, so the host's one retry hook selects them without a listing). Returns the
        RED reasons (`read_preflight`), each naming its assembly and red cases: a FAILED case, a host red no case accounts
        for, or a declared class that ran no case (the declaration names a class the assembly does not run: a stale
        declaration fails loudly); empty when it has none or nothing is declared. Records `out.preflight` (its `verdict`:
        RED, else what it lost by the order of `gate.Gate._verdict`, HUNG, NOT RUN [host-exhausted], [host-died] or
        [unobserved], else GREEN), each UNOBSERVED case in `out.unobserved` and `preflight_s`; a RED audit that stops
        its hosts leaves the caller to see it (`hosts_live.stopped_any`). An assembly an earlier run of this worktree
        passed cases of at its key (`carry`, a RETRY, kb/Work PB5099) has no preflight host: that run ran its preflight,
        and the retry runs only what it did not pass; unless a host of it was red with no red case to explain it
        (`carry.red_hosts`): that assembly runs whole again, its preflight first.
        THE DRIFT STAGE (DESIGN-landing-pipeline.md section 5.1) joins it: `listed` (`pool_listings`) is
        joined first and every drift class of each such assembly's listing (`buildgraph.Graph.drift_stage`, by rule) runs in its
        preflight host beside the declared classes, so a stale pin or census ratchet is RED before the population, never
        after it; a listing that fails raises PopulationError (the caller's NOT RUN). Its wall time is `drift_stage_s`:
        the stage's hosts start together, so it is the finish of the last of them, recorded only when the stage ran and
        its hosts were not stopped (lane_health.drift_stage takes the median)."""
        fresh = [asm for asm in todo if not (carry is not None and carry.passed.get(asm) and asm not in carry.red_hosts)]
        declared = {asm: classes for asm, classes in self.host.preflight().items() if asm in fresh}
        pinned = dict(declared)   # the targets file's own classes, before the drift stage joins them (`observed`)
        stage: dict[str, tuple[str, ...]] = {}
        if listed is not None and fresh:
            stage, left = self.host.graph().drift_stage(
                {asm: {listed_class(n) for n in listed[asm].result()[0]} for asm in fresh})
            if stage:
                self.say("build-local: the drift stage: " + "; ".join(f"{a} {len(c)} class(es)" for a, c in stage.items())
                         + "; left to the population: " + ("; ".join(left) or "none"))
            for asm, classes in stage.items():
                declared[asm] = tuple(sorted(set(declared.get(asm, ())) | set(classes)))
        if not declared:
            return []
        plan: dict[str, Path | None] = {}
        for asm, classes in declared.items():
            plan[asm] = run / f"{PREFLIGHT_PREFIX}{asm}.txt"
            plan[asm].write_text("".join(f"{c}.{TRUNCATION}\n" for c in classes), encoding="utf-8", newline="\n")
        started = time.monotonic()
        runs = self.run_hosts(out, run, None, spawn, started, plan, prefix=PREFLIGHT_PREFIX)
        out.timings["preflight_s"] = round(time.monotonic() - started, 1)
        if self.host.hosts_live.stopped_any():
            return []
        if staged := [r.finished_s for r in runs if r.asm in stage]:
            out.timings["drift_stage_s"] = round(max(staged), 1)
        reds: list[str] = []
        # its hosts' runs, each with its file stem, so a later carry reads a red one exactly as a population host's
        # (`PassCarry.carry`'s red hosts, `red_explained`)
        record: dict = {"classes": {a: list(c) for a, c in declared.items()}, "cases": {},
                        "hosts_s": {r.asm: r.wall_s for r in runs}, "red": [],
                        "runs": [{**vars(r), "name": f"{PREFLIGHT_PREFIX}{r.asm}"} for r in runs]}
        out.preflight = record
        # ⛔ ITS FAILED CASES BY THE TABLE (DESIGN-landing-pipeline.md section 3.1), over the run's one judgement of its
        # red hosts: only a FAILED case is a red; an UNJUDGED (host) or UNOBSERVED one ends the gate here as no verdict
        judged, _ = host_judgement(run, red_stems(out))
        exhausted = False
        reads: dict[str, PreflightReading] = {}
        for asm, classes in declared.items():
            trx = run / f"{PREFLIGHT_PREFIX}{asm}.trx"
            host = next((r for r in runs if r.asm == asm), None)
            read = reads[asm] = read_preflight(asm, classes, trx, host is None or host.red,
                                               host is not None and bool(host.hung or host.died),
                                               f"{PREFLIGHT_PREFIX}{asm}.log", judged)
            record["cases"][asm] = read.ran
            record["red"] += [f"{asm}: {c}" for c in read.failed]
            if read.unobserved:
                out.unobserved[asm] = read.unobserved
            exhausted = exhausted or bool(read.unjudged)
            reds += read.reds
        record["verdict"], record["reasons"] = (
            "RED" if reds else "HUNG" if out.hung else NOT_RUN_CAUSES["host-exhausted"].verdict if exhausted
            else NOT_RUN_CAUSES["host-died"].verdict if any(r.died for r in runs)
            else NOT_RUN_CAUSES["unobserved"].verdict if any(out.unobserved.get(a) for a in declared) else "GREEN"), reds
        if reds:
            record["observed"] = observed(reads, pinned)
            out.timings["first_red_s"] = round(min((r.finished_s for r in runs if r.red), default=out.timings["preflight_s"]), 1)
        return reds

    def check_populations(self, out: Outcome, listings: dict[str, Counter], run: Path, carry: Carry | None,
                          todo: list[str]) -> None:
        """Ran equals discovered, by name, per assembly of `todo` (scripts/test_population.py `check`): its trx and its
        preflight's (the union, so a case both ran is RAN TWICE) against its listing, with the passes
        `carry` brings (a RETRY, kb/Work PB5099: an assembly it ran nothing in has no trx and is all carried). A host that
        ran and wrote no trx is UNMEASURED, a RED. A target up to date is not checked here: its pass was proven exact when
        it was recorded."""
        for asm in todo:
            trx = run / f"{asm}.trx"
            trxs = [str(p) for p in (trx, run / f"{PREFLIGHT_PREFIX}{asm}.trx") if p.exists()]
            try:
                if not trx.exists() and (any(r.asm == asm for r in out.runs) or (carry is None and not trxs)):
                    raise PopulationError(f"{asm}: its host wrote no trx")
                pop = check_population(asm, listings[asm], trxs,
                                       carried=carry.passed[asm] if carry is not None else None)
            except PopulationError as e:
                out.reasons.append(f"{asm} POPULATION UNMEASURED ({e})")
                self.say(f"=== POPULATION {asm}: UNMEASURED — {e} ===")
                continue
            out.populations[asm] = pop
            for line in pop.report():
                self.say(line)

    @staticmethod
    def assembly_walls(out: Outcome) -> dict[str, float]:
        """Per assembly, the seconds its host ran: what explains a slow test phase, the one the growth
        trigger judges (`Gate._record_growth`, scripts/gate_growth.py), with `_concurrency`."""
        return {r.asm: r.wall_s for r in out.runs}

    @staticmethod
    def concurrency(out: Outcome) -> float | None:
        """EFFECTIVE CONCURRENCY of the hosts: their wall seconds summed over the span they took. 3.0
        means the assemblies ran flat out side by side; near 1.0, one assembly's tail ran alone. None when no host
        ran."""
        span = out.timings.get("tests_s", 0.0)
        return round(sum(r.wall_s for r in out.runs) / span, 2) if out.runs and span > 0 else None
