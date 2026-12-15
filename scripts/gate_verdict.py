#!/usr/bin/env python3
"""gate_verdict.py - THE GATE'S VERDICT VOCABULARY AND ITS ONE READER (docs/rearchitecture/DESIGN-orchestrator-loop.md
section 16.5): GREEN, RED, BUSY, HUNG and NOT RUN with its causes, a `Reading`, and what a host's and an audit's verdict line says. The
driver (`gate.py`) writes a verdict through these; `enqueue.py`, `land_lane.py` and the await read one through `read_verdict`."""
from __future__ import annotations

import concurrent.futures
import re
import sys
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path
from typing import NamedTuple

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
from test_population import TRX_NS, Population, trx_root  # noqa: E402
from gate_audits import AUDITS, AUDIT_PREREQUISITES  # noqa: E402
import host_resources  # noqa: E402  — THE host-resource signatures and their one judgement


def result_outcomes(path) -> Counter:
    """EVERY RESULT A TRX RECORDS, by outcome: what a host's own verdict line counts (`Failed: F, Passed:
    P, Skipped: S, Total: T` are results, never definitions: a theory whose rows share a display name is one definition
    with several results). It lives here, beside its one caller (`--rederive`), and reads the file with
    `test_population.trx_root`, so a change to it is no change to what plans the population the compiler tests run. A file
    that cannot be read raises `test_population.UnreadableTrx` naming it."""
    return Counter(r.get("outcome", "") for r in trx_root(path).iter(TRX_NS + "UnitTestResult"))


VERDICT = "=== BUILD-LOCAL GATE: "


#: THE PREFLIGHT'S WORD: a code-lane gate whose preflight (the declared classes whose red means a derived
#: or pinned file is stale, scripts/build_targets.json) has a red case ends `RED — PREFLIGHT RED: <case> — fail-fast:
#: <what it observed> …` (`gate_legs.observed`), and the
#: whole population does not run; a preflight whose failed cases are all unjudged by the table of
#: DESIGN-landing-pipeline.md section 3.1 (`classed`) ends there too, as a NOT RUN that names them. Its record's
#: `preflight` says what ran, how long and what was red, so a later measurement can count what the stage saved.
PREFLIGHT = "PREFLIGHT"
#: The preflight's files in a run directory: `preflight-<assembly>.txt` (its retry file: one line per declared class),
#: `.trx` and `.log`, beside the assembly's own population files.
PREFLIGHT_PREFIX = "preflight-"


#: A gate started while ANOTHER gate holds this worktree's gate lock: nothing about the change was measured and nothing
#: is wrong with it, so it is neither RED nor a NOT RUN that needs a fix — it is BUSY, with its own exit code, and a
#: caller waits for the lock or yields (a landing that read it as RED would stop for a finisher with nothing to fix).
BUSY = "BUSY"


EXIT_BUSY = 3


#: A gate whose test host the hang watchdog found HUNG (scripts/gate_watchdog.py) and whose every other red
#: is that host's own (its population unmeasured): `HUNG — <host> HUNG: <the tests its stacks name> …`, exit 1. It is no
#: GREEN, so nothing lands on it, and no RED either: a red is the change's, and a hang may sit in code the change never
#: touched. The record's `hung` names, per hung host, its tests, the repository assemblies on its stacks
#: and their directories (`paths`): the train lane gates the same tree again (DESIGN-landing-pipeline.md section 3.1),
#: and a host HUNG again there in a test this hang named is RED — UNJUDGED TWICE. A gate with a test red beside the hang
#: is RED, and names the hang too.
HUNG = "HUNG"


def host_case(asm: str, event: str) -> str:
    """THE NAME A HOST-LEVEL NON-OBSERVATION HAS where a case's name stands (`Outcome.observed_again`, a defect's
    `flaky_cases`, DESIGN-landing-pipeline.md section 3.1): `<assembly> host died` for a host that DIED, `<assembly>
    host hung` for a host that HUNG with no test frame on its stacks (a hang that names tests is named by them)."""
    return f"{asm} host {event}"


#: ⛔ THE MARK OF A NON-OBSERVATION in a failed case's text (DESIGN-landing-pipeline.md section 3.1): the harness's own exception type
#: (tests/_shared/ProcessObserver.cs), which it throws only after its own attempts, and which says the child never finished.
UNOBSERVED_MARK = "HarnessNonObservationException"


class Classed(NamedTuple):
    """One red host's failed cases by THE TABLE of DESIGN-landing-pipeline.md section 3.1 (`classed`), each in one class."""
    unjudged: tuple[str, ...]     #: UNJUDGED (host): a host-resource signature explains it (`host_resources.judge`)
    unobserved: tuple[str, ...]   #: UNOBSERVED: no signature explains it and its text carries UNOBSERVED_MARK
    failed: tuple[str, ...]       #: FAILED: every other failed case, a test red


def classed(stem: str, texts: dict[str, str], judged: host_resources.Judgement) -> Classed:
    """⛔ THE TABLE OVER ONE RED HOST'S FAILED CASES (DESIGN-landing-pipeline.md section 3.1), the one rule every stage
    reads them by (the population's verdict, `gate.Gate._unobserved`; the preflight's reading, `gate_legs.read_preflight`):
    `stem` is the host's file stem in its run, `texts` its failed cases' texts (`test_population.failed_texts`) and
    `judged` the run's one judgement of its red hosts. A host-resource signature takes a case first; of the rest, a case
    whose text carries UNOBSERVED_MARK is UNOBSERVED; every other one is FAILED."""
    rest = judged.genuine.get(stem, ()) if judged.exhausted else tuple(sorted(texts))
    unobserved = tuple(c for c in rest if UNOBSERVED_MARK in texts.get(c, ""))
    return Classed(tuple(judged.unjudged.get(stem, ())) if judged.exhausted else (), unobserved,
                   tuple(c for c in rest if c not in unobserved))


def unobserved_named(unobserved: dict[str, list[str]]) -> str:
    """THE WORDS OF A NOT RUN [unobserved] (`gate.Gate._unobserved_words`, scripts/preflight.py): how many cases the
    harness could not observe, the first few as `<assembly>: <case>`, and that none is a pass or a test red."""
    names = [f"{a}: {c}" for a, cs in unobserved.items() for c in cs]
    return (f"UNOBSERVED: {len(names):,} case(s) the harness could not observe ({', '.join(names[:3])}"
            f"{' …' if len(names) > 3 else ''}), never passed and no test red")


def unjudged_named(judged: host_resources.Judgement, unjudged: dict[str, list[str]], listed: str = "") -> str:
    """THE WORDS OF A NOT RUN [host-exhausted] (`gate.Gate._unjudged`, scripts/preflight.py): the resources named, how
    many cases the host left unjudged and the first few (`unjudged`, by host; `*`: the whole of a host that could not
    run), where every one is listed (`listed`), that none is a pass or a test red, and what to wait for."""
    names = [f"{a}: {c}" for a, cs in unjudged.items() for c in cs]
    whole = sorted(a for a, cs in unjudged.items() if "*" in cs)
    hosts = f"; the whole of {', '.join(whole)} (its host could not run)" if whole else ""
    return (f"HOST EXHAUSTED ({judged.named()}): {judged.unjudged_count():,} case(s) UNJUDGED{hosts} ("
            f"{', '.join(n.split(': ', 1)[1] for n in names[:3])}{' …' if len(names) > 3 else ''}{listed}), never passed "
            f"and no test red: wait for the host ({host_resources.wait_hint(judged.resources)})")


#: A gate that MEASURED NOTHING about the change prints `NOT RUN [<cause>]`, the cause's TAG naming one row of
#: NOT_RUN_CAUSES, which classifies it ONCE. One cause, `host-exhausted`,
#: is a gate whose hosts ran but whose every red is the host running out (scripts/host_resources.py):
#: what it could not judge it did not measure, so it is a NOT RUN of those cases, never GREEN (nothing unjudged counts as
#: passed) and never RED (no defect is claimed); a gate with a test red beside them is RED and names them apart. The landing's merge of main into
#: the branch (git_merge.merge: a clean merge, then the merge commit) is
#: a step that can measure nothing too, and its failure names its cause by the same two classes through the `merge-*` rows
#:: a merge that could not be completed for a cause outside the tree is never reported as a CONFLICT.
#: ENVIRONMENT: a cause outside the code the gated tree carries (the coordination directory's shared gate settings, the host's WSL, Python, .NET SDK or
#: git): no finisher can fix it, so it never blocks the branch; the landing retries a merge it stopped once and a second
#: at the same head is the operator's. BRANCH: a failure of code the gated tree CARRIES (the tree's own build-local,
#: gate.py and linux-gate.sh, or its merged tree's ABI pin): the driver itself, the listing of the population its test
#: projects build, the verdict writer, the arguments its script accepts. That blocks like a RED and goes to a finisher.
#: The landing runs no gate, so the only NOT RUN it reads is its own merge's. Every printer of a NOT RUN
#: verdict names its cause by tag (the self-test reads build-local.ps1, build-local.sh and linux-gate.sh to hold them to
#: it); a line with no known tag is UNCLASSIFIED and reads as BRANCH, since the gate that printed it is the tree's own code.
NOT_RUN = "NOT RUN"


ENVIRONMENT, BRANCH = "environment", "branch"


@dataclass(frozen=True)
class NotRunCause:
    """One cause of a NOT RUN verdict: its TAG (printed `NOT RUN [<tag>]`), the class it is CARRIED by (ENVIRONMENT or
    BRANCH), and what it is."""
    tag: str
    carried: str
    what: str

    @property
    def verdict(self) -> str:
        """The verdict word a gate prints for this cause."""
        return f"{NOT_RUN} [{self.tag}]"


#: THE ONE CLASSIFICATION of every NOT RUN cause (above). enqueue.py reads it through read_verdict and
#: never re-derives it.
NOT_RUN_CAUSES: dict[str, NotRunCause] = {c.tag: c for c in (
    NotRunCause("settings", ENVIRONMENT, "the shared gate settings in the coordination directory are malformed (at the "
                                         "start, or while the gate queued)"),
    NotRunCause("interpreter", ENVIRONMENT, "no runnable Python (or one without PyYAML) on the host"),
    NotRunCause("toolchain", ENVIRONMENT, "a tool the gate runs reports a version other than the toolchain.env the "
                                          "merged tree carries (origin/main's unless the change moves it), or is "
                                          "absent: not on PATH (scripts/toolchain.py check --scope gate, kb/Work "
                                          "PB4007, PB5459); a toolchain bump clears it, the operator's unit "
                                          "(toolchain.env's header), never a worker's install"),
    NotRunCause("toolchain-unread", ENVIRONMENT, "a tool the gate runs is on PATH but its version could not be read "
                                                 "just now: its version command did not answer within the probe's "
                                                 "limit, could not start, or answered no version (scripts/toolchain.py "
                                                 "Probe, kb/Work PB5616); the tool is not shown to be missing, and no "
                                                 "install clears it"),
    NotRunCause("host", ENVIRONMENT, "the host is not Linux and has no WSL to run the Linux gate on"),
    NotRunCause("sdk", ENVIRONMENT, "no .NET SDK in the Linux environment"),
    NotRunCause("disk", ENVIRONMENT, "the Linux filesystem the gate clones onto has too few free inodes or too little "
                                     "free space, after the gate removed every ended gate's leftovers (linux-gate.sh "
                                     "check_disk, kb/Work PB3194)"),
    NotRunCause("tree", ENVIRONMENT, "the tree's git state could not be read or cloned (not at a repository root, no "
                                     "HEAD, no reachable Windows git, a failed clone)"),
    NotRunCause("launch", ENVIRONMENT, "the host refused to make the gate's run directory (an unwritable run root, or "
                                       "its lock's holder hung) or to start its process detached (scripts/detached.py)"),
    NotRunCause("run", ENVIRONMENT, "`--await` was handed no gate run directory (none at that path: a wrong path, or a "
                                    "run pruned since)"),
    NotRunCause("merge-blocked", ENVIRONMENT, "the landing's merge of main (git_merge.merge) could not be "
                                              "completed for a cause outside the merged tree: the ABI-pin settle's "
                                              "measuring build met a build output locked by another process (MSB3027, "
                                              "MSB3021: a language server or an antivirus scan), a full disk or no .NET "
                                              "SDK to start, or git refused a write of the merge (kb/Work PB3673)"),
    NotRunCause("host-exhausted", ENVIRONMENT, "the host ran out of a resource while the test hosts ran (its commit "
                                               "limit, its memory, or its processor time: kb/Work PB6643): every red "
                                               "case or host shows a host-resource signature (scripts/host_resources.py "
                                               "SIGNATURES, kb/Work PB5697), so those cases are UNJUDGED, never passed "
                                               "and never a test red; wait for the host (the verdict line says what "
                                               "for: host_resources.wait_hint) and gate again: the next gate runs only "
                                               "what this one did not pass"),
    NotRunCause("unobserved", ENVIRONMENT, "every red case of the run is a harness NON-OBSERVATION (its failure is "
                                           "tests/_shared/ProcessObserver.cs `HarnessNonObservationException`: the child "
                                           "it started never finished, so the test learned nothing) and no host-resource "
                                           "signature explains it (DESIGN-landing-pipeline.md section 3.1): "
                                           "those cases are UNJUDGED, never passed and never a test red; gate the same "
                                           "tree again, which runs only what this gate did not pass, and a case "
                                           "unobserved again there is RED — UNJUDGED TWICE"),
    NotRunCause("host-died", ENVIRONMENT, "a test host DIED under the run (vstest's own words in its log, "
                                          "`gate_legs.HOST_DIED`), the watchdog did not kill it, no failed case of it "
                                          "is a test red and no host-resource signature explains it "
                                          "(DESIGN-landing-pipeline.md section 3.1): the cases it did not report are "
                                          "UNJUDGED, never passed and never a test red; gate the same tree again, which "
                                          "runs that assembly whole, and a host that dies again there is RED — "
                                          "UNJUDGED TWICE"),
    NotRunCause("driver", BRANCH, "the gate driver (gate.py, the tree's own) failed"),
    NotRunCause("merge-failed", BRANCH, "the landing's clean merge of main could not be completed because of the "
                                        "merged tree itself: the ABI pin or an owned file the settle writes is "
                                        "malformed, the merged tree does not build, or the measuring test is red or "
                                        "wrote no pin (kb/Work PB3673)"),
    NotRunCause("population", BRANCH, "the population could not be listed after a GREEN build (the tree's test "
                                      "projects: `--list-tests` failed, or not exactly one built test assembly)"),
    NotRunCause("arguments", BRANCH, "the tree's gate script refused the arguments it was given"),
    NotRunCause("verdict", BRANCH, "the gate printed no verdict line, or its process ended with no verdict file "
                                  "(`--await`, the follower: the tree's gate script died first)"),
    NotRunCause("unclassified", BRANCH, "a NOT RUN verdict naming no known cause (the tree's gate printed it)"),
)}


UNCLASSIFIED = NOT_RUN_CAUSES["unclassified"]


_NOT_RUN_TAG = re.compile(r"^NOT RUN \[([a-z-]+)\]")


#: A passing verdict: GREEN, or the `LEG 1 ONLY (...): GREEN` that a record on disk may still carry.
GREEN_VERDICT = re.compile(r"^(?:LEG 1 ONLY \([^)]*\): )?GREEN\b")


@dataclass(frozen=True)
class Reading:
    """What a gate's verdict line says: its WORD (GREEN, BUSY, NOT RUN or RED) and, for NOT RUN only, its CAUSE."""
    word: str
    cause: NotRunCause | None = None

    @property
    def branch_carried(self) -> bool:
        """A NOT RUN of code the gated tree carries (NOT_RUN_CAUSES' BRANCH class)."""
        return self.cause is not None and self.cause.carried == BRANCH


GREEN_READING, BUSY_READING, RED_READING, HUNG_READING = Reading("GREEN"), Reading(BUSY), Reading("RED"), Reading(HUNG)


def not_run(cause: str) -> Reading:
    """The reading of a NOT RUN for the cause tagged `cause`: a caller that MAKES one (enqueue.py's missing verdict line,
    its refused gate rows) names its cause here. KeyError for a tag NOT_RUN_CAUSES lacks."""
    return Reading(NOT_RUN, NOT_RUN_CAUSES[cause])


def read_verdict(text: str) -> Reading:
    """THE ONE READER of a gate's verdict, `text` being its verdict line after the prefix (`=== BUILD-LOCAL GATE: ` or
    a hand-run linux-gate.sh's `=== LINUX GATE: `, the same vocabulary): GREEN (a pass), BUSY (another gate holds the
    worktree's lock: wait, never red), HUNG (a test host hung, HUNG above), NOT RUN with its cause from NOT_RUN_CAUSES
    (UNCLASSIFIED when it names none), else RED: every other verdict (RED, RED/INCOMPLETE, LEG 1 ONLY: RED, BUILD FAILED)
    is the change's."""
    if GREEN_VERDICT.match(text):
        return GREEN_READING
    if text == BUSY or text.startswith(BUSY + " "):
        return BUSY_READING
    if text == HUNG or text.startswith(HUNG + " "):
        return HUNG_READING
    if text == NOT_RUN or text.startswith(NOT_RUN + " "):
        tag = _NOT_RUN_TAG.match(text)
        return Reading(NOT_RUN, NOT_RUN_CAUSES.get(tag.group(1), UNCLASSIFIED) if tag else UNCLASSIFIED)
    return RED_READING


#: A stopped gate's remainder is named in full in the run directory; the console shows this many per assembly.
NOT_RUN_SHOWN = 10


#: A test host's own verdict line when every case it ran passed (`dotnet test`'s summary, `test_leg_report.verdict_of`).
HOST_PASSED = re.compile(r"Passed!\s+-\s+Failed:\s+0,\s+Passed:\s+(\d+),\s+Skipped:\s+(\d+),\s+Total:\s+(\d+)")


#: A reason an AUDIT gives a verdict (`Host.audits`: `<AUDIT> RED`, `SELF-TESTS HANG`): what an old record that kept no
#: `audit_reds` is read by (`audit_reasons`).
AUDIT_REASON = re.compile(r"(?P<name>.+) (?:RED|HANG)")


def audit_reasons(reasons: list[str]) -> tuple[list[str], list[str]]:
    """(the reasons an AUDIT gave, the others): an audit's reason names one of AUDITS or AUDIT_PREREQUISITES and says RED
    or HANG (`Host.audits`, `Host._prepared`)."""
    names = {n for n, _ in AUDITS} | {n for n, _ in AUDIT_PREREQUISITES}
    audit = [r for r in reasons if (m := AUDIT_REASON.fullmatch(r)) is not None and m["name"] in names]
    return audit, [r for r in reasons if r not in audit]


@dataclass
class HostRun:
    """One assembly's host: its exit code, whether its report was red, its seconds and when it finished, and, when the
    hang watchdog killed it, its `gate_watchdog.Hang` record; when it DIED, the line of its log that says so."""
    asm: str
    rc: int
    red: bool
    wall_s: float
    finished_s: float  # since the hosts started
    hung: dict | None = None
    cpu_s: float | None = None   # the CPU seconds its whole tree used: wall time says nothing of a box the hosts share
    died: str | None = None   # `gate_legs.host_died`: the log's line saying vstest's run was aborted under it


@dataclass
class Outcome:
    """What one gate did — the verdict file's content, and what the self-test asserts on."""
    verdict: str = NOT_RUN
    line: str = ""
    exit_code: int = 2
    reasons: list[str] = field(default_factory=list)
    slot: str | None = None
    gate_class: str | None = None  # the class the slot was queued under (capacity.GATE_CLASSES)
    #: The test classes this gate ran first (`Legs.first`): red at the previous run or in the merge queue.
    first: list[str] = field(default_factory=list)
    runs: list[HostRun] = field(default_factory=list)
    populations: dict[str, Population] = field(default_factory=dict)
    timings: dict[str, float] = field(default_factory=dict)
    #: Work running BESIDE the gate's critical path (`Gate._beside`), joined once before the verdict: (name, future).
    beside: list[tuple[str, concurrent.futures.Future]] = field(default_factory=list)
    #: WHAT THE GATE MEASURED: the commit, the working tree at the start and at the end, the base its
    #: lane was decided against; and, for a reused verdict, the run that measured it.
    head: str | None = None
    tree: str | None = None
    tree_end: str | None = None
    base: str | None = None
    reused_from: str | None = None
    reused_detail: str | None = None  # the measuring gate's own verdict detail, carried along a chain of reuses
    #: The change's lane (scripts/lane_classification.py): `inert` (no test reads it: the audits, then the
    #: verdict) or `full`; None until the lane is decided.
    lane: str | None = None
    #: Whether the change touches tooling (`Lane.tooling`): the script self-tests ran, or were left to
    #: CI's merge group; None until the lane is decided.
    tooling: bool | None = None
    #: The RED reasons of the audits, set by the audit work BESIDE the critical path before it stops the hosts;
    #: empty while they run or when none is red.
    audit_reds: list[str] = field(default_factory=list)
    #: THE PLAN AFTER A RED (`Gate._after_red`): the previous red run, its failed cases and audits, how many paths
    #: changed since, each target's share (`impact.TargetImpact.runs`) and whether the key code moved; {} after no red.
    after_red: dict = field(default_factory=dict)
    head_tree: str | None = None
    #: THE HEAD THE GATE BEGAN WITH, when its built settlers committed over it (`Gate._settle`, DESIGN-landing-pipeline.md
    #: section 5.3): `head` is then the settle commit, and the record's trees, keys and audits are that commit's. None when
    #: nothing was settled.
    settled_from: str | None = None
    #: WHY A BUILT SETTLER DUE IN THIS GATE DID NOT SETTLE (`Gate._settle`): the settle refused or ended
    #: (`settle.SettleError`), or each settler NOT SETTLED and why; None when every due settler ran clean or none was
    #: due. The record and the verdict line carry it, so a drift red on a count the settler would have lowered names its
    #: cause.
    unsettled: str | None = None
    #: The toolchain the gate ran under: toolchain.env's versions of the tools it runs, which this
    #: host's tools reported before anything ran (`Host.toolchain`); None until then.
    toolchain: str | None = None
    #: THE RUNS THIS GATE COMPOSES WITH (kb/Work PB5099; `PassCarry.carry`): earlier runs of this worktree at the same code
    #: state whose passes this verdict counts; and, per assembly, how many cases it carried from them. Empty when the
    #: gate measured the whole population itself.
    composed_from: list[str] = field(default_factory=list)
    carried: dict[str, int] = field(default_factory=dict)
    #: EACH TARGET'S KEY at the measured tree, by assembly (kb/Work PB5218; `Host.target_keys`): what the store and an
    #: earlier run's passes are matched on. Set by a full-lane gate; empty in another lane or when git cannot say.
    keys: dict[str, str] = field(default_factory=dict)
    #: EACH TARGET'S KEY at the tree measured at the END (`tree_end`), by assembly (`PassCarry.end_keys`):
    #: equal to `keys` when the tree did not move. A pass is KEYED TO ITS TARGET'S INPUTS, never to the whole tree: a target
    #: whose key at the end equals its key at the start had no declared input change while it ran, so its pass stands
    #: even when an input of no target (a plan file committed mid-gate) moved the tree. A target missing here (its key
    #: could not be resolved at the end) records nothing.
    keys_end: dict[str, str] = field(default_factory=dict)
    #: THE PROGRAM DIFFERENTIAL (scripts/gate_differential.py): the harness key, whether a pass set stood
    #: there, how many Conformance cases it carried, how many it could carry (`digested`) and how many ran
    #: by which rule, and how many it recorded; empty when it was not prepared (Conformance up to date, or no suite) and
    #: the whole population ran.
    differential: dict = field(default_factory=dict)
    #: The targets the store showed UP TO DATE, by assembly: the pass that stands (its worktree, run, counts, evidence).
    up_to_date: dict[str, dict] = field(default_factory=dict)
    #: The assemblies whose pass THIS gate recorded in the store.
    recorded: list[str] = field(default_factory=list)
    #: EACH GENERATED TARGET this gate brought up to date (kb/Work PB5231; `Host.generate`), by name: its key, its output
    #: digest, its output directory, whether it ran and why (`buildgraph.Generation.record`).
    generated: dict[str, dict] = field(default_factory=dict)
    #: THE HOST'S RESOURCES (scripts/host_resources.py): the resources the run's host-resource signatures
    #: name (empty: the host did not run out), and per assembly the cases the gate could not judge (`*` for a whole
    #: host that could not run); and the peak commit of the slot-held tree, in bytes (None: not measured).
    exhausted: list[str] = field(default_factory=list)
    unjudged: dict[str, list[str]] = field(default_factory=dict)
    peak_commit_bytes: int | None = None
    #: ⛔ THE NON-OBSERVATIONS (`Gate._unobserved`): per assembly the failed cases whose failure is a
    #: `HarnessNonObservationException` that no host-resource signature explains. `unobserved_before`: the same map of
    #: the earlier runs of this worktree at the same key (`Carry.unobserved`), so a case unobserved in both is RED —
    #: UNJUDGED TWICE; `hung_before`, per assembly the names their hangs named (`gate_reuse.hang_names`), and
    #: `died_before`, per assembly the runs its host died in, the same for a host HUNG or DEAD again.
    #: `observed_again`: on a GREEN, each case and host those runs could not judge that this gate observed and passed
    #: (a host by `host_case`); a train whose GREEN holds one is released only when an open kb/Work defect names it in
    #: `flaky_cases` (DESIGN-landing-pipeline.md section 3.1).
    unobserved: dict[str, list[str]] = field(default_factory=dict)
    unobserved_before: dict[str, list[str]] = field(default_factory=dict)
    hung_before: dict[str, list[str]] = field(default_factory=dict)
    died_before: dict[str, list[str]] = field(default_factory=dict)
    observed_again: dict[str, list[str]] = field(default_factory=dict)
    #: THE HUNG HOSTS (`Host.watched`): each host the hang watchdog killed, its `gate_watchdog.Hang` record.
    hung: list[dict] = field(default_factory=list)
    #: THE HOSTS THAT DIED (`Legs.run_hosts`, `gate_legs.host_died`): by file stem (`<assembly>` or
    #: `preflight-<assembly>`), the line of its log that says vstest's run was aborted under it.
    died: dict[str, str] = field(default_factory=dict)
    #: THE PREFLIGHT (`Legs.preflight`): per assembly the declared classes it ran and how many cases, its
    #: hosts' seconds, its verdict (GREEN, RED, HUNG, or NOT RUN [host-died] when a host of it died) and every red case;
    #: empty when no preflight ran (another lane, every
    #: declaring target up to date, or the gate ended before it).
    preflight: dict = field(default_factory=dict)
    #: THE PRINTER LANES (kb/Work PB6855; scripts/printer_lanes.py, `Host.printer_lanes`): the verdict line's fragment naming
    #: each lane the change triggered and what it selected (`cecil lane: 0 admitted …`), or that none is; None outside a
    #: code-lane gate.
    printer_lanes: str | None = None


class Ending(NamedTuple):
    """A verdict as a value: the verdict word, its detail line and its exit code. A collaborator of the gate that reaches its own
    end returns one, and `Gate._finish` is the one place a verdict line and record are written."""
    verdict: str
    detail: str
    code: int
