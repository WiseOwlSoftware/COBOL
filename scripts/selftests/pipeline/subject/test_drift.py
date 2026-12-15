#!/usr/bin/env python3
"""The drift test of ONE STATE OF A SUBJECT (DESIGN-pipeline.md 5.4): no function outside scripts/pipeline/subject.py (and
its one adapter, scripts/pipeline/lane_import.py) derives a subject's state from git, reports or files, unless `DERIVED`
names it with the reason it may.

THE DETECTION (`_derivations`), over the syntax tree of every tracked Python file under scripts/ that is no self-test (a
file under a `selftests/` tree, a `test_*.py`, and every function whose name says it is a self-test plant fixtures):
a function DERIVES a state when
  (1) its own body (nested functions are their own) holds the git argument `--is-ancestor` or `cherry` (an ancestry or
      patch-equivalence test: is a tip on main, did main receive its work), or `rev-list` beside a name of main; or
  (2) its name says it decides one: a word of its name is one of STATE_WORDS (landed, carried, carrier, contained, ready,
      stamped, unstamped, finished, unfinished, lifecycle), or it is `nothing_to_land` or `on_main`;
and it does not ask the fold: a function that calls `subject.<x>` or `lane_import.<x>` reads the one state, so it is a
reader, never a derivation.

THE DECLARATIONS (`DERIVED`): (file, function) -> the reason, which begins with one of
  "other question: "     the function answers a question that is no subject's state (a tip against its own remote, an
                         adoption's fast-forward, a gate's carried result, a note's status in the work register); it stays;
  "moves at step N: "    a subject state still derived beside the fold, owed to the build step N of DESIGN-pipeline.md
                         section 8, which moves its readers to the fold and deletes it (step 4: the rest of this step,
                         whose fold reads the old lanes' reports through the one adapter, lane_import.py).
A derivation `DERIVED` does not name is a finding; so is an entry that names no derivation, and a reason of neither form.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/subject/test_drift.py"""
from __future__ import annotations

import ast
import re
import sys
from collections.abc import Iterator

import live_tools
import scratch_repo
import selftest_cases
from standard_streams import ensure_utf8

REPO = selftest_cases.REPO

#: The files that own a subject's state: the fold and its one adapter.
OWNERS = frozenset({"scripts/pipeline/subject.py", "scripts/pipeline/lane_import.py"})
STATE_WORDS = frozenset({"landed", "carried", "carrier", "contained", "ready", "stamped", "unstamped", "finished",
                         "unfinished", "lifecycle"})
STATE_NAMES = frozenset({"nothing_to_land", "on_main"})
GIT_TESTS = frozenset({"--is-ancestor", "cherry"})
FOLD_MODULES = frozenset({"subject", "lane_import"})
REASON = re.compile(r"^(other question: |moves at step (?:[4-9]|10): )\S")

_REST = "moves at step 4: "
_LATER = "moves at step 8: "
_REPLAY = "moves at step 9: "
_IMPORT = "moves at step 10: "
DERIVED: dict[tuple[str, str], str] = {
    # ── landed / nothing to land ──
    ("scripts/orchestrator/flow_numbers.py", "landed_at_from"):
        _REST + "when a branch landed, read from the merge record or ancestry; the LANDED event carries its time",
    ("scripts/orchestrator/flow_numbers.py", "landed_at_from.by_head"):
        _REST + "a head's landing time by ancestry; the LANDED event carries it",
    ("scripts/orchestrator/flow_numbers.py", "landed_at_from.landed"):
        _REST + "a branch's landing time; the LANDED event carries it",
    ("scripts/orchestrator/flow_numbers.py", "landed_notes"):
        "other question: the notes whose status turned landed on main, read from the work register's history",
    ("scripts/orchestrator/flow_numbers.py", "landed_figures"):
        "other question: the flow numbers computed from the landed notes",
    ("scripts/orchestrator/landing_measure.py", "done_times.is_ancestor"):
        _REST + "a report's head on main by ancestry (the measurement's own git runner); the LANDED event answers it",
    ("scripts/orchestrator/landing_measure.py", "done_times.finished"):
        "other question: the commit time of a report's head, a measurement",
    ("scripts/orchestrator/land_lane.py", "note_landed"):
        "other question: a kb/Work note's status on main, the work register's state, not a subject's",
    ("scripts/orchestrator/land_lane.py", "finished"):
        "other question: whether a landing attempt's process has ended (its exit code or DIED)",
    ("scripts/orchestrator/train.py", "contained_in"):
        _REST + "a member inside the branch being landed, by ancestry; the CARRIED fact answers it",
    ("scripts/orchestrator/train_lane.py", "fix_landed"):
        "other question: whether MAIN RED's fix went to main, asked of the injected effect, which reads subject",
    ("scripts/orchestrator/train_lane.py", "shares_unlanded"):
        _REST + "two READY tips that share a commit main lacks, for the lone wait; integrate's partner rule",
    ("scripts/orchestrator/enqueue.py", "land"):
        "other question: whether main moved past the branch's base (merge main in again); its nothing-to-land test "
        "reads subject.nothing_to_land",
    ("scripts/orchestrator/enqueue.py", "merge_main"):
        "other question: whether the branch already holds main (the merge of main is a no-op)",
    ("scripts/orchestrator/enqueue.py", "open_predecessors"):
        "other question: whether an open pull request's head is a predecessor this branch merged",
    ("scripts/orchestrator/enqueue.py", "queue"):
        "other question: whether the pushed head still holds main and the moved tip, before it queues",
    ("scripts/orchestrator/adopt_main.py", "_decide"):
        "other question: whether the adopted copy fast-forwards to main (adoption, DESIGN-pipeline.md 5.11)",
    ("scripts/orchestrator/adopt_main.py", "require_current"):
        "other question: whether the running copy is main's head (adoption)",
    ("scripts/orchestrator/review_lane.py", "publication"):
        "other question: a local tip against its own pushed branch (ahead, behind, diverged), never against main",
    ("scripts/orchestrator/jobs.py", "CloseEffects.landed"):
        "other question: the close's effect protocol, a signature; its real effect asks subject.nothing_to_land",
    ("scripts/orchestrator/jobs.py", "RealClose.ancestor"):
        "other question: a worktree's tip against its own pushed branch, before a fast-forward",
    ("scripts/prune_worktrees.py", "drop_remote"):
        "other question: whether origin's copy of a removed branch holds commits the local one did not",
    ("scripts/prune_worktrees.py", "lifecycle"):
        _REST + "the survey's lifecycle rule over its measured row; the survey step folds it",
    ("scripts/orchestrator/checkpoint.py", "worktrees"):
        _REST + "a worktree's commits not on main (rev-list); the survey's",
    ("scripts/spec/gen_ledger.py", "measure_landings"):
        "other question: the ledger's count of landings on main, a measurement of history",
    ("scripts/spec/work.py", "unobserved_since_fix"):
        "other question: whether a note's fix commit is in a pinned build (the work register)",
    ("scripts/git_merge.py", "merge"):
        "other question: whether the merge of main was a fast-forward or already up to date (the one merge)",
    ("scripts/git_batch.py", "Ancestry.is_ancestor"):
        "other question: the batched ancestry graph's primitive, the git door's (DESIGN-pipeline.md 5.7)",
    # ── carried ──
    ("scripts/prune_worktrees.py", "carried"):
        _IMPORT + "work main received as other commits (a retired applier's manifest, a clean merge, git cherry); "
        "section 9's import reads it once into LANDED events",
    ("scripts/prune_worktrees.py", "contained"):
        _REST + "a branch a reported carrier contains; the survey submits it CARRIED by its carrier",
    ("scripts/prune_worktrees.py", "answered_by_carrier"):
        _REST + "a carried branch's findings answered by its carrier's review; the review stage's",
    ("scripts/prune_worktrees.py", "notes_carried"):
        "other question: the notes a branch carries, for the rule of evidence",
    ("scripts/orchestrator/inflight.py", "branch_carrier"):
        _REST + "the finished branch that contains another (the planner's carrier); the CARRIED fact answers it",
    ("scripts/orchestrator/inflight.py", "branch_carrier.carried"):
        _REST + "the planner's carrier of one branch; the CARRIED fact answers it",
    ("scripts/orchestrator/landing_states.py", "carried"):
        _REST + "carriage read from the survey's rows; the fold's CARRIED state answers it",
    ("scripts/orchestrator/landing_states.py", "integration_carried"):
        _LATER + "a hand integration's parts; no hand integration exists after section 5.1",
    ("scripts/orchestrator/landing_states.py", "carried_why"):
        _LATER + "the planner's words for a hand integration's part",
    ("scripts/orchestrator/landing_check.py", "check.contained"):
        "other question: the files whose version on another landing is this landing's own (content, not state)",
    ("scripts/orchestrator/flow_numbers.py", "carried_notes"):
        "other question: the notes a report says its branch carried, for the flow numbers",
    ("scripts/devlog.py", "carrier_of"):
        "other question: the DEVLOG entry that already carries an entry; subject.nothing_to_land reads it",
    ("scripts/orchestrator/land_lane.py", "LinuxQuestion.carried"):
        "other question: a NOT RUN the asked branch carries (a gate answer), no subject's carriage",
    ("scripts/gate.py", "Gate._losses_carried"):
        "other question: a gate's carried test results, the input-key carry of DESIGN-pipeline.md 5.2",
    ("scripts/gate_growth.py", "carried_line"):
        "other question: the gate's carried-results line",
    ("scripts/gate_verdict.py", "Reading.branch_carried"):
        "other question: a NOT RUN cause the branch carries (a gate verdict)",
    ("scripts/orchestrator/lane_replay.py", "World._carried"):
        _REPLAY + "the replay harness's planted carriage, replaced with the train lane it replays",
    # ── READY ──
    ("scripts/orchestrator/reports.py", "Report.ready"):
        _REST + "READY read from a report's status and stamp; VALIDATED at H is the record",
    ("scripts/orchestrator/reports.py", "Report.stamped"):
        _REST + "the READY stamp at the report's head; VALIDATED at H is the record",
    ("scripts/orchestrator/reports.py", "Report.unstamped"):
        _REST + "a READY report with no stamp at its head; SUBMITTED awaiting validation",
    ("scripts/orchestrator/train.py", "ready_branches"):
        _REST + "the READY branches of the reports; integrate reads the VALIDATED and REVIEWED subjects",
    ("scripts/orchestrator/train.py", "unstamped_branches"):
        _REST + "the READY branches awaiting their stamp; validate's SUBMITTED subjects",
    ("scripts/orchestrator/train.py", "waiting_ready"):
        _LATER + "the READY branches the solo refusal counts; no solo landing after section 5.1",
    ("scripts/orchestrator/train_lane.py", "real_effects.ready"):
        _REST + "the train lane's READY members; integrate's",
    ("scripts/orchestrator/lane_replay.py", "World._ready"):
        _REPLAY + "the replay harness's planted READY members",
    ("scripts/orchestrator/lane_replay.py", "World._unstamped"):
        _REPLAY + "the replay harness's planted unstamped members",
    ("scripts/orchestrator/lane_replay.py", "stamped_as_expected"):
        _REPLAY + "the replay harness's check of the stamps it planted",
    ("scripts/orchestrator/plan_wave.py", "PlanState.stamped"):
        _REST + "a finished report whose review stamped FINDINGS; the review stage's outcome",
    ("scripts/linux_gate_record.py", "ready"):
        "other question: whether a Linux run would start now (another meaning of the word)",
    ("scripts/linux_gate_record.py", "is_ready"):
        "other question: a Linux run's READY answer line (another meaning of the word)",
    ("scripts/orchestrator/land_lane.py", "linux_ready"):
        "other question: whether the Linux run would start now",
    ("scripts/orchestrator/clusters.py", "ready_notes_view"):
        "other question: the work register's view of notes by status",
    ("scripts/rendered_views.py", "View.stamped"):
        "other question: a rendered view's stamp of its generator",
    # ── finished ──
    ("scripts/orchestrator/reports.py", "Report.finished"):
        _REST + "a finished report (DONE, DISCHARGED with work, GATE-PENDING GREEN); the job's end and REVIEWED",
    ("scripts/orchestrator/reports.py", "unfinished"):
        _REST + "a report whose work stopped short; the job step's dead job re-enters its stage (5.8)",
    ("scripts/orchestrator/plan_wave.py", "finished_main"):
        _REST + "the rolling wave's finished-report exit code",
    ("scripts/orchestrator/jobs.py", "finish.finished"):
        "other question: a job record's end, written by the job step",
    ("scripts/orchestrator/cancel_superseded.py", "unfinished_runs"):
        "other question: GitHub Actions runs still in progress",
    ("scripts/host_restarts.py", "turn_finished"):
        "other question: whether an agent transcript's turn ended",
    ("scripts/host_restarts.py", "transcript_finished"):
        "other question: whether an agent transcript ended",
    # ── the work register and the spec tools ──
    ("scripts/spec/code_reads.py", "landed_at_pin"):
        "other question: whether a code read is in a pinned build",
    ("scripts/spec/code_reads.py", "landed_at_pin_problem"):
        "other question: the problem with a code read's pin",
    ("scripts/spec/facility.py", "contained"):
        "other question: a spec facility's containment",
    ("scripts/spec/inventory_store.py", "landed_head"):
        "other question: the inventory store's head on main",
    ("scripts/spec/work_inventory.py", "landed_notes_that_say_nothing"):
        "other question: landed notes with no inventory statement (the work register)",
}


def _self_test_name(name: str) -> bool:
    return "self_test" in name or "selftest" in name


def _is_fold_call(node: ast.AST) -> bool:
    return (isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute)
            and isinstance(node.func.value, ast.Name) and node.func.value.id in FOLD_MODULES)


def _own_nodes(fn: ast.AST) -> Iterator[ast.AST]:
    """Every node of `fn`'s own body: a nested function or class is its own."""
    stack = list(ast.iter_child_nodes(fn))
    while stack:
        n = stack.pop()
        yield n
        if not isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef, ast.Lambda)):
            stack.extend(ast.iter_child_nodes(n))


def _mechanisms(fn: ast.FunctionDef | ast.AsyncFunctionDef) -> list[str]:
    """How `fn` derives a state (module doc), [] when it does not or when it asks the fold."""
    own = list(_own_nodes(fn))
    strings = {n.value for n in own if isinstance(n, ast.Constant) and isinstance(n.value, str)}
    names = {n.id for n in own if isinstance(n, ast.Name)} | {n.attr for n in own if isinstance(n, ast.Attribute)}
    found = sorted(strings & GIT_TESTS)
    if "rev-list" in strings and ("MAIN" in names or any("main" in s for s in strings)):
        found.append("rev-list against main")
    words = set(fn.name.lower().strip("_").split("_"))
    if (words & STATE_WORDS or fn.name.strip("_") in STATE_NAMES) and not any(_is_fold_call(n) for n in own):
        found.append("a state's name")
    return found


def _derivations(rel: str, source: str) -> dict[tuple[str, str], list[str]]:
    """{(rel, function): its mechanisms} of every function of `source` that derives a subject state (module doc)."""
    out: dict[tuple[str, str], list[str]] = {}

    def walk(node: ast.AST, stack: list[str]) -> None:
        for ch in ast.iter_child_nodes(node):
            if isinstance(ch, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                if _self_test_name(ch.name):
                    continue
                q = [*stack, ch.name]
                if not isinstance(ch, ast.ClassDef) and (how := _mechanisms(ch)):
                    out[(rel, ".".join(q))] = how
                walk(ch, q)
            else:
                walk(ch, stack)

    walk(ast.parse(source), [])
    return out


def _in_scope(rel: str) -> bool:
    name = rel.rsplit("/", 1)[-1]
    return (rel.startswith("scripts/") and rel.endswith(".py") and "/selftests/" not in rel
            and not name.startswith("test_") and rel not in OWNERS)


def _tree_derivations() -> dict[tuple[str, str], list[str]]:
    files = live_tools.tracked(REPO, (".py",), scratch_repo.git_env())
    out: dict[tuple[str, str], list[str]] = {}
    for rel in files:
        if rel and _in_scope(rel):
            out.update(_derivations(rel, (REPO / rel).read_text(encoding="utf-8")))
    return out


def _findings(found: dict[tuple[str, str], list[str]], declared: dict[tuple[str, str], str]) -> list[str]:
    bad = [f"{f}#{fn} derives a subject state ({', '.join(how)}) outside scripts/pipeline/subject.py: read the fold, or "
           f"declare it in DERIVED with its reason" for (f, fn), how in sorted(found.items()) if (f, fn) not in declared]
    bad += [f"DERIVED names {f}#{fn}, which derives no subject state: delete the entry"
            for (f, fn) in sorted(declared) if (f, fn) not in found]
    bad += [f"DERIVED's reason for {f}#{fn} is neither 'other question: ' nor 'moves at step N: '"
            for (f, fn), why in sorted(declared.items()) if not REASON.match(why)]
    return bad


def case_a_the_tree_derives_no_state_outside_the_fold(expect):
    expect.equal("every derivation outside the fold is declared, and every declaration names one",
                 _findings(_tree_derivations(), DERIVED), [])


def case_b_the_detection(expect):
    src = '''
def landed(branch):
    return git("merge-base", "--is-ancestor", branch, "origin/main") == 0

def by_patch(branch):
    return git("cherry", "origin/main", branch)

def ahead(path):
    return git(path, "rev-list", "--count", "origin/main..HEAD")

def count_all(path):
    return git(path, "rev-list", "--count", "HEAD")

def is_ready(report):
    return report.status == "READY"

def reads_the_fold(branch):
    return subject.landed(branch)

def ready_reader(rows):
    return lane_import.carried_by_trains(rows)

def outer():
    def carried():
        return 1
    return carried

def _self_test_landed():
    return git("merge-base", "--is-ancestor", "a", "b")
'''
    got = _derivations("scripts/x.py", src)
    expect.equal("an ancestry test, a cherry, a rev-list against main, a state's name and a nested state's name are "
                 "found; a rev-list of no main, a reader of the fold and a self-test are not",
                 {fn: how for (_, fn), how in got.items()},
                 {"landed": ["--is-ancestor", "a state's name"], "by_patch": ["cherry"],
                  "ahead": ["rev-list against main"], "is_ready": ["a state's name"], "outer.carried": ["a state's name"]})
    declared = {("scripts/x.py", "landed"): "moves at step 8: x", ("scripts/x.py", "gone"): "other question: y",
                ("scripts/x.py", "by_patch"): "because"}
    bad = _findings(got, declared)
    expect("an undeclared derivation, a stale entry and a reason of neither form are each a finding",
           any("x.py#ahead derives" in b for b in bad) and any("names scripts/x.py#gone" in b for b in bad)
           and any("reason for scripts/x.py#by_patch" in b for b in bad), str(bad))
    expect("the fold's owners are out of scope; self-tests are out of scope",
           not _in_scope("scripts/pipeline/subject.py") and not _in_scope("scripts/selftests/a/test_b.py")
           and not _in_scope("scripts/orchestrator/test_x.py") and _in_scope("scripts/orchestrator/train.py"))


def case_c_the_deleted_deciders_stay_deleted(expect):
    """The duplicates this step deleted (CLAUDE.md rule 4) are not defined again in the modules they left, and the train
    lane's effect that read ancestry asks the fold."""
    for rel, name in (("scripts/prune_worktrees.py", "nothing_to_land"), ("scripts/orchestrator/train.py", "landed"),
                      ("scripts/orchestrator/train.py", "live_trains")):
        tree = ast.parse((REPO / rel).read_text(encoding="utf-8"))
        expect(f"{rel} defines no `{name}`", not any(isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))
                                                    and n.name == name for n in ast.walk(tree)))
    expect("train_lane's on_main effect asks the fold",
           ("scripts/orchestrator/train_lane.py", "real_effects.on_main") not in _tree_derivations())


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
