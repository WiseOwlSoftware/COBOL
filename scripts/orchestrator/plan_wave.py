#!/usr/bin/env python3
"""Plan the next fix-lane wave deterministically, from a budget in weekly points.

    python scripts/orchestrator/plan_wave.py --budget-points 3 --dry-run          # --wave defaults to next
    python scripts/orchestrator/plan_wave.py --wave 1016 --from-budget --scratch <dir> [--reports <dir>]
    python scripts/orchestrator/plan_wave.py --cluster PB<lead> --budget-points 3 --dry-run     # a campaign wave
    python scripts/orchestrator/plan_wave.py --finished <report>   # exit 0 finished, 1 not, 2 unreadable

Design: docs/rearchitecture/DESIGN-orchestrator-loop.md section 9. Each rule below holds for every plan.

1. EXCLUDED NOTES. An open note is not planned while someone else holds it.
   AWAITING LANDING: its newest report is DONE and the report's branch is not on main yet; the landing lane
   (land_lane.py) lands it first. A report's notes are its lead, the notes of the dispatch-ledger group it answers
   (`answered_notes`) and, for a branch not on main, the notes the branch closes in its register (`add_closed_notes`),
   never the ids its header mentions.
   HELD BY A DISPATCH: a dispatch-ledger group names it (planned or rendered, launched or not) and the group's OWN report
   has not answered it. The group's report is the one whose slug is the group's (`w<wave><letter>`), written at or after
   the dispatch; a report that merely names the note answers nothing. The note waits with the group named
   (held_by_dispatch). `--release` drops an aborted dispatch.
2. FINISHERS FIRST. A finisher continues unfinished work; it is planned before any cluster, for: a note whose newest
   report says SPLIT or NOT STARTED (its branch landed, gone, or unlanded: the finisher cherry-picks the branch's
   commits, because the landing lane lands only DONE branches); a DONE report whose branch review stamped FINDINGS (the
   finisher answers each finding); a `status: half` note; and an UNLANDED branch (prune_worktrees.classify) whose commit
   subjects name an open note with no report. A FINDINGS branch gets no finisher while it is IN FLIGHT by its own
   lifecycle (prune_worktrees.owned: a live agent's worktree, a dispatch still out, or a touch inside --min-age), and none
   unless the stamp COVERS the branch tip (prune_worktrees.stamp_covers): a stamp at an older head followed by real
   commits is WAITING FOR REVIEW and waits. One finisher group per predecessor; its `pred` names the predecessor report
   and branch. Two reports about one branch are one group, the newest report's.
   A BRANCH'S WORK IS ONE UNIT, keyed by the BRANCH, never split between two agents: one finisher takes the notes its
   report names and the notes no report names that the branch carries (a half note's WIP, its commit subjects). When an
   unanswered dispatch (item 1) holds ANY note of the unit, every other note of it waits with the holder named; so does a
   unit whose branch's worktree is LOCKED by a live agent no dispatch names (prune_worktrees.locked; a touch inside
   --min-age alone is no owner).
   A FINDINGS lead the fix lane cannot see (a `process_only` note, or an owner task's note that exists only on its own
   branch) is decided like an open note: by its newest report naming it, on any branch; a FINDINGS branch that another
   DONE branch merely contains still gets its finisher, whose pred names that carrier. Every other arm decides such a note
   by the dispatch hold (item 1), the frontier-model hold (item 8) and an unlanded branch whose commit subjects name it.
3. CLUSTERS come from fix_clusters.py --json (the public submodule's view of kb/Work), minus the notes above, ranked by
   inventory rows claimed (the sum of each note's `inventory_rows`), then harm. A group holds at most the GROUP SIZE:
   the notes whose predicted turns one implementer holds (clusters.notes_cap: model_rules.json `wave.turns_per_group` +
   `wave.turns_per_note` per note, under `wave.turn_budget_fraction` of the implementer's turn cap; kb/Work PB4396).
4. ONE MEETING RULE, ONE PREFERENCE (kb/Work PB6985). A later group whose claim shares a MEMBER with an earlier one's
   (`hold`) is that group's WORK, absorbed into it (a finisher's notes, branches and instruction included), so one
   implementer builds, gates and gets reviewed and landed once over the member; a group meeting several groups of the
   wave unites them. Sharing only a FILE is a PACKING PREFERENCE (clusters.pack_by_cost, then the partition): a group
   that shares only a file with placed groups, or claims a file whole, joins the first of them with room within the fix
   lane's pack cap (`wave.pack_notes_cap`; the campaign lane's cap is its group size), or runs BESIDE them as a group of
   its own and never waits. Past the group size, work on a member a group already edits is that group's OVERFLOW: its
   notes wait, the group's dispatch records them (groups.json `overflow`), the branch survey holds the group's branch
   until the next wave plans them ONTO it (prune_worktrees.chain_links), and the chain lands ONCE, with its last link.
   Different members of one file merge by git's three-way merge; a finisher repairs a real conflict.
   Only a DEPENDENCY makes a successor (a campaign's blocked_by, on the same files or not). Groups are placed in TIER
   order (a campaign's effective tiers; a finisher takes its notes'), finishers first inside one tier. A wave dispatches
   only the first `wave.links_per_chain` links of each dependency chain; the later links wait for the next wave, which
   plans them from the branch the earlier link leaves.
5. MODEL per group from model_rules.json: Opus for design-heavy files and areas or an open design question; Sonnet
   otherwise; raised to the `retry_model` a note's examination names; never Fable.
6. COST per group from model_rules.json. Groups are taken in rank order while they fit; a group that does not fit is
   skipped and a smaller later one may still fit; a successor is taken only with its predecessor; each group's landing
   is costed with it.
7. CODES (three per group) come from alloc.py, reserved only after the specs rendered on the PEEKED codes check GREEN.
   --dry-run peeks, reserves nothing and writes nothing (the cluster views, the campaign's view and a regenerated member
   index go to a temporary directory it removes). The planner allocates no lead ids: the enqueue unit's clerk takes them
   from `alloc.py pb <n>` when it files the landed reports' leads (units/enqueue.md step 5).
8. FRONTIER AND FAILED NOTES. A note whose `frontier_model:` field names a frontier model (model_rules.json
   `routing.frontier`) is never planned; it is listed as waiting (MANDATORY-PRACTICES P1). The field decides, never the
   body's prose. A note whose failed attempts (a report naming it, lead or rider, that ended without landing its
   remaining work) reach `wave.examine_after_failed_attempts` is planned in no arm until a written diagnosis answers
   them: a line `examined_attempts: N` (N at least its failed attempts) in the note or an addendum, optionally with
   `retry_model:`. It is listed as waiting with the `examine:` reason, and the plan prints an EXAMINE line naming every
   such note for the attended session.
9. --drain plans only the finishers of STARTED work: every review-FINDINGS finisher, a SPLIT or NOT STARTED report's
   finisher only while its branch holds unlanded work that no other DONE branch carries (the local branches' graph,
   `git_batch.Ancestry.is_ancestor`), and an unlanded branch's finisher on the same terms. It never plans a cluster, a
   half note's open half, or a note a report left NOT started; each waits with the reason. Every finisher's pred says so.
10. A BRANCH ANOTHER BRANCH REPLAYS IS NEVER PLANNED FROM. A SPLIT successor cherry-picks its predecessor, so it holds
   the predecessor's work as other commits and is no descendant of it. `branch_replays` reads the commits of every
   unlanded branch beyond origin/main by PATCH ID (git_batch.patch_ids, one batched read), the rule `git cherry` uses for
   LANDED (prune_worktrees.carried). A branch every commit of which an OUTRANKING branch holds (more distinct patches,
   then the later report) is planned no finisher: its notes go to the group of the UNCARRIED branch that replays the most
   of it (never a carried middle link of a successor chain), or wait while that branch has none. A branch only partly
   replayed is still planned, its pred naming only the commits no other branch holds. A branch a kb/Work note records
   ABANDONED (prune_worktrees.abandon_records) is never planned from: its reports and its notes are not read. The branch
   survey applies the same rule through prune_worktrees.replay_view: a branch carried here is IN FLIGHT there, never a
   DECISION row.

--cluster LEAD plans a CAMPAIGN wave: the notes are work.py's cluster_order() of LEAD (every open note whose `cluster`
names it, whatever its harm flags), clustered on the sites they DECLARE (their site blocks, under model_rules.json
`campaign` roots), one blocked_by depth at a time. A note waiting on another planned note is planned WITH it when their
claims share a member (`hold`: the combination answers the blocked_by), and so is one whose blocker rides on a finished
branch it continues; otherwise it runs after its blocker as a dependency successor (`after:`). Everything else above is
the same mechanism.
A campaign's STANDING REQUIREMENTS are the bullets of the `## Standing requirements` section of the campaign lead's own
note (campaign_requirements). A group is bound by every campaign its notes' `cluster:` lists name (group_requirements),
in a fix-lane wave and a `--cluster` wave alike, a campaign finisher included. Each is written into the group's spec
body and its groups.json entry, and check_practices.py refuses a spec that lacks one; the branch reviewer reads them in
that spec.

THE PARTITION gates EVERY plan, the fix lane's and a campaign's alike. A group's DECLARED SET (a Claim: collision_set,
its notes' declared sets plus its primary file) is the files it changes and, per file, the MEMBERS it changes there (a
C# member, a Python function, a Markdown section: scripts/arch/source_units.py); a file with no members named is claimed
whole. It is checked against the in-flight work by two rules of one shape. RUNNING work HOLDS a group only by `hold` (a
member of one matches a member of the other, source_units.meet; the owner's rule: "the merge process should handle
multiple independent changes to the same file. Only if the changes overlap will work be needed"), and
make_dispatch_specs.py refuses the same overlap against the dispatch ledger, so a group the planner plans is a group
that renders. A shared FILE never holds, and neither does a file either side claims whole. The same rule governs two
groups of ONE wave (check_practices.py), where an oversize union is split BY MEMBER, and the landing check; git's merge
at landing is the authority on a conflict. The same `hold` decides GROUPING: within a wave, and against a FINISHED
branch, which a group continues only when it shares a member with it. Two groups on DIFFERENT MEMBERS of one file run
side by side and git's three-way merge combines their branches.
A note's declared set (declared_sets, the one computation, on one explicit IndexPolicy) is its STRUCTURED sites only,
read by ONE reader (work.note_sites): the paths of its Code site / Site / Sites blocks with the members they name
(`path#Member`, `path (`member`, ...)`), plus every file scripts/arch/member_index.py computes as a caller of what it
MOVES, RENAMES or RE-SIGNS (its `**Moves or changes:**` and `r2_members:` names and site-block documentation ids: a
body-only edit is a site member and reserves no caller), and, for a restructuring note, the code files under a site
folder, on THE index of this tree, regenerated into <coord>/member-index when stale. It never takes a path its prose, a
`Gate:` line or a tool command mentions, nor a bare type name, nor a fix-lane note's folder site (a whole subsystem).
fix_clusters' scored prose sites rank and group the fix lane's notes and never enter a declared set except as the
primary file, which is claimed whole unless every note of the group declares a site block and one names it.
The in-flight work (inflight_file_sets: every worktree's and every unlanded branch's changed files, committed or not,
with the units their ACTUAL diff touches in every file another claim shares (inflight_units, from batched git reads),
and every dispatched group whose notes are still open, with its recorded members, from the coordination directory's
dispatch ledger, which only the planner's and the spec renderer's record_dispatch write) is classified by ONE rule
(classify_inflight):
  * a group HOLDING against RUNNING work (a dispatch with no report yet, a worktree or branch no finished report covers)
    waits, with the hold named (`file#member`);
  * a group meeting only FINISHED branches (a DONE report, no review findings: waiting for review or landing) is planned
    ONTO them as their CONTINUATION, never a second branch behind them; its pred tells it to merge each first, and its
    dispatch records them (`continues`), so the branch survey holds each until the continuation lands it
    (prune_worktrees.chain_links);
  * AN EMPTY SET HOLDS NOTHING: a group none of whose notes declares a site block and with no primary file located, or a
    dispatch the ledger recorded with no files, meets nothing, in flight and within the wave. The plan table and its spec
    name it UNPARTITIONED, and its implementer adds the notes' `**Sites:**` paragraphs in its first checkpoint.
A finisher's set includes the files and units of the branch it continues. A branch ANOTHER group of the same wave
continues is planned work, never a hold: the group that meets it is that group's work, so two SPLIT branches sharing a
file are finished by one finisher. Both rules read an in-flight branch as the branch its work LANDS THROUGH: a branch a
finished one contains (`carrier`) is that carrier's work, part of its finisher's set and no hold on it. The in-flight set
never reads a branch CLASSIFICATION, because a dispatched branch with no commit classifies MERGED and one that edits only
existing files classifies LANDED. --no-branches skips the git half (a planning preview), never the dispatch ledger or the
slice half. Every dispatched wave appends its measurement to <coord>/partition-measure.jsonl (partition_record:
same-file pairs run side by side, notes held and why; `--partition-summary` prints it per day).
This set is the ADMISSION estimate; git's merge is the authority on a conflict (first ready lands). The landing check
(scripts/orchestrator/landing_check.py, run by `enqueue.py land`) never compares a landing with its declared set, and R3
work whose ACTUAL diff meets another in-flight branch's by member only names that branch in a warning; a real conflict
costs at most a conflict finisher at the merge (MANDATORY-PRACTICES L12).

Without --dry-run, A PLAN THAT DOES NOT END GREEN CHANGES NO SHARED STATE. First, before anything is planned, it refuses
(exit 2) a --scratch, --stop-file or --reports that is not a fleet path (coord.scratch_problem, fleet_stop_problem,
absolute_problem: absolute, the scratch outside the checkout, the stop file STOP-<scope>; Git Bash makes the
drive-relative `E:COBOL-coordscratch` of an unquoted Windows path). Then it writes <scratch>/groups.json
(make_dispatch_specs.py's format, each group's `file_set` a list) with the PEEKED codes and runs `make_dispatch_specs.py
--no-record` (render, check_practices.py, record nothing); only on GREEN does it reserve the codes through alloc.py,
write groups.json again with them, run make_dispatch_specs.py (render, check, and on GREEN record the groups in the
dispatch ledger) and write <scratch>/wf-args-w<wave>.json, the args of
.claude/skills/workstream/templates/wf_rolling_wave.js. Exit 1 when check_practices.py is red: no code reserved, no
ledger entry, no args file.
"""
from __future__ import annotations

import argparse
import contextlib
import dataclasses
import json
import pathlib
import re
import subprocess
import sys
import tempfile
import time
from typing import TYPE_CHECKING, Any, Callable, Iterable, Mapping, Sequence

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parent / "spec"))
import adopt_main  # noqa: E402  (the adopted commit: the floor this planner refuses to plan below)
import alloc  # noqa: E402
import coord  # noqa: E402
from pipeline import capacity  # noqa: E402  (the gate pool a wave's implementers feed: its cap and live holders)
from pipeline import git  # noqa: E402  (the one door to git)
import group_sizes  # noqa: E402  (a campaign's measured group size)
import landing_states  # noqa: E402  (the question every starter asks of the survey: a held branch, a carried one)
import measured_params  # noqa: E402  (the measured pack cap of the fix lane's groups, kb/Work PB6357)
from pipeline import owner as owner_mod  # noqa: E402  (the dispatching account, written into the groups file)
import work  # noqa: E402  (cluster_order: the ONE reader of cluster: and blocked_by:)
from standard_streams import ensure_utf8  # noqa: E402
# The planner's modules, one job each (DESIGN-orchestrator-loop.md section 16.3; their import DAG is section 16.10's,
# held by scripts/script_layering.py):
from reports import FINISH_STATUSES, Report, ledger_slug, load_reports, parse_report  # noqa: E402  (THE fleet-report reader)
from pipeline import lane_import  # noqa: E402  (scripts/pipeline/: the fold's reading of a report: finished, unfinished, findings)
from inflight import (LANDED_CLASSES, Claim, InFlight, IndexPolicy, branch_carrier,  # noqa: E402
                      branch_replays, classify_inflight, declared_sets, git_branch_classifier,
                      hold, inflight_file_sets, inflight_units, landing_view, lands_through, local_branches,
                      survey_states, unlanded_branch_notes, waits)
from clusters import (Note, add_closed_notes, branch_lead_notes, campaign_clusters, cluster_claim,  # noqa: E402
                      declare_fix_lane, declared_by_note, fold_unsited, harm_weights, lift_tiers, load_fix_clusters, load_notes, notes_cap, pack_by_cost,
                      predicted_turns, run_fix_clusters, turn_budget, without_held)
from groups import (FINISH_FIRST, Group, as_group_json, branch_resume, choose_model, failed_attempts, finisher_pred,  # noqa: E402
                    group_cost, group_of_cluster, group_requirements, half_clause, join_preds, landing_cost, letters,
                    replay_clause, unpartitioned)
from dispatch_ledger import (COLLISION_WAIT, held_by_dispatch, partition_record, partition_summary,  # noqa: E402
                             record_partition, release_dispatch)
if TYPE_CHECKING:
    from prune_worktrees import Replay  # noqa: E402  (imported lazily at run time: it imports this module back)

REPO = coord.REPO
#: The spec renderer this planner runs on its groups file (main's render: it renders, checks and records).
MAKE_SPECS = REPO / ".claude" / "skills" / "workstream" / "make_dispatch_specs.py"


# ── the plan: five stages over one PlanState (DESIGN-orchestrator-loop.md section 16.3) ─────────────
# plan() runs them in order: plan_held (what the reports and the dispatch ledger already decide: awaiting landing,
# finishers to plan, holds), plan_finishers (the finisher groups: reports, half notes, unlanded branches), plan_fill
# (the cluster groups by rows claimed, in tier order), plan_partition (each group placed against the in-flight work and
# the groups already placed: a hold, a continuation, absorbed into a group on its files with room, that group's
# overflow when they edit one member, a group beside it, a dependency successor or a new chain; lettered once all are placed) and plan_budget (the placed groups taken in order while the budget, the group cap
# and the chain-link cap allow). A new planning rule is a change inside one stage, or a new stage.
@dataclasses.dataclass
class PlanState:
    """What plan() was given (its parameters, their defaults applied) and what its stages derive, each field written by
    the stage named beside it and read by the stages after it."""
    notes: dict[str, Note]
    clusters: list[dict[str, Any]]
    half_clusters: list[dict[str, Any]]
    reports: list[Report]
    classify: Callable[[str], str]
    unlanded: dict[str, list[str]]          # plan_held narrows it to the leads of branches no other branch replays and
                                            # no hand integration carries
    rules: dict[str, Any]
    budget_points: float
    max_groups: int | None
    deps: dict[str, list[str]] | None
    busy: dict[str, InFlight] | None
    held: dict[str, str]
    drain: bool
    carrier: Callable[[str], str | None]
    owned: set[str]
    locked: Mapping[str, str]   # {branch: its live lock's reason} (prune_worktrees.locked)
    review_covers: Callable[[Report], bool]
    report_covers: Callable[[Report], bool]
    replay: "Callable[[str], Replay | None]"
    abandoned: set[str]
    tiers: dict[str, int | None] | None
    answered: Callable[[Report], str | None] | None
    # the group size and why, when a campaign's measured pace lowered it below the turn cap (group_sizes.campaign_cap); None plans at clusters.notes_cap
    group_size: tuple[int, str] | None = None
    # the branches whose review FINDINGS the review lane answers (prune_worktrees.lane_findings_file):
    # the planner plans no finisher for them
    lane_findings: frozenset[str] = frozenset()
    # {branch: why}: the branches another account owns, or whose owner cannot be read (prune_worktrees.foreign_rows): each account finishes its own, so no finisher is planned over one
    foreign: Mapping[str, str] = dataclasses.field(default_factory=dict)
    # the fix lane's pack cap (measured_params.pack_cap, kb/Work PB6985): the most notes a group formed by SHARING A FILE
    # holds; None (the campaign lane) joins by file within the group size
    pack_cap: int | None = None
    # {branch: why}: the branches the rule of evidence holds (landing_states.held over the survey, DESIGN-landing-pipeline.md
    # section 7.5): another live branch carries the note with better evidence, so no finisher is planned over one
    evidence_held: Mapping[str, str] = dataclasses.field(default_factory=dict)
    # {branch: the hand integration that carries it} (landing_states.integration_carried over the survey,
    # DESIGN-landing-pipeline.md section 6.2): the integration answers what the branch owes, so plan_held keeps the
    # branch off every arm and each note it holds waits naming the integration
    integration_carried: Mapping[str, str] = dataclasses.field(default_factory=dict)
    # derived from the inputs (__post_init__)
    live: list[Report] = dataclasses.field(default_factory=list)
    cap: int = 0
    join_cap: int = 0
    open_ids: set[str] = dataclasses.field(default_factory=set)
    note_file: dict[str, str] = dataclasses.field(default_factory=dict)
    note_claim: dict[str, Claim] = dataclasses.field(default_factory=dict)
    covered: dict[pathlib.Path, bool] = dataclasses.field(default_factory=dict)   # review_covers, once per report
    # plan_held
    leads: set[str] = dataclasses.field(default_factory=set)
    newest: dict[str, Report] = dataclasses.field(default_factory=dict)
    awaiting: dict[str, list[str]] = dataclasses.field(default_factory=dict)
    finisher_by_rep: dict[pathlib.Path, list[str]] = dataclasses.field(default_factory=dict)
    waiting: dict[str, str] = dataclasses.field(default_factory=dict)
    collided: dict[str, list[str]] = dataclasses.field(default_factory=dict)   # note -> one hit per owner
    rep_by_path: dict[pathlib.Path, Report] = dataclasses.field(default_factory=dict)
    riders: dict[pathlib.Path, dict[str, list[str]]] = dataclasses.field(default_factory=dict)
    taken: set[str] = dataclasses.field(default_factory=set)
    # plan_finishers, plan_fill, plan_partition (the groups, in placement order once placed)
    groups: list[Group] = dataclasses.field(default_factory=list)
    half_ids: set[str] = dataclasses.field(default_factory=set)
    not_started: list[str] = dataclasses.field(default_factory=list)

    def __post_init__(self) -> None:
        # AN ABANDONED BRANCH IS NEVER PLANNED FROM: the decision is recorded in kb/Work before the
        # branch is deleted, and until then its report would still be a note's newest, planning a finisher on work nobody
        # carries. Its reports stay in `reports` (examine_wait counts them as failed attempts); every planning arm reads
        # `live`.
        self.live = [r for r in self.reports if not (r.branch and r.branch in self.abandoned)]
        # the notes one implementer holds (kb/Work PB4396), or fewer where a campaign's groups always ran over
        self.cap = self.group_size[0] if self.group_size else notes_cap(self.rules)
        # sharing a file is a packing preference, so it joins only within the pack cap; sharing a member (absorb, overflow)
        # is one step and holds up to the group size
        self.join_cap = min(self.pack_cap, self.cap) if self.pack_cap else self.cap
        every = self.clusters + self.half_clusters
        self.open_ids = {n["id"] for c in every for n in c["notes"] if n["id"] in self.notes}
        self.note_file = {n["id"]: c["file"] for c in every for n in c["notes"]}
        self.note_claim = {n["id"]: cluster_claim(c) for c in every for n in c["notes"]}

    def notes_group(self, kind: str, ids: list[str], **kw: Any) -> Group:
        """A group of these notes on the first one's primary file, its claim the union of their clusters' claims."""
        g = Group(kind, ids, self.note_file.get(ids[0], ""), [], **kw)
        for i in ids:
            g.take(self.note_claim.get(i, Claim()))
        return g

    def stamped(self, r: Report, cls: str) -> bool:
        """A finished report on an unlanded branch whose branch review stamped FINDINGS, at whatever head (its
        submission TURNED BACK by its review, lane_import.findings)."""
        return cls not in LANDED_CLASSES and lane_import.findings(r)

    def findings(self, r: Report, cls: str) -> bool:
        """... and the stamp covers the branch tip: only then does a review finisher answer it."""
        if not self.stamped(r, cls):
            return False
        if r.path not in self.covered:
            self.covered[r.path] = self.review_covers(r)
        return self.covered[r.path]

    def drained(self, branch: str | None, cls: str) -> str | None:
        """Why the drain plans no finisher for unfinished work on this branch, or None when the work is started and
        only a finisher of its own takes it to main."""
        if cls in LANDED_CLASSES:
            return "DRAIN: what its report left is work never started (its branch is on main or gone): a later wave"
        if c := self.carrier(branch or ""):
            return f"DRAIN: its branch {branch} is contained in {c}, which carries that work to main"
        return None

    def branch_work_pred(self, branch: str, ids: list[str], rp: "Replay | None") -> str:
        """The resume instruction for notes no report names that a branch carries: a half note's record first, then
        the commits other branches replay (replay_clause)."""
        halves = [i for i in ids if i in self.half_ids]
        return (half_clause(halves) + " " if halves else "") + branch_resume(branch, ids, rp)

    def rows(self, ids: list[str]) -> int:
        return sum(len(self.notes[i].rows) for i in ids if i in self.notes)


def plan_held(s: PlanState) -> None:
    """THE STAGE THE REPORTS AND THE LEDGER DECIDE: which notes are the planner's (the leads), each lead's newest
    report, and what that report says: awaiting landing, a finisher to plan, or waiting (the branch is being finished, a
    stale stamp, a carrier's review answers it, a gate still runs, the branch is replayed elsewhere, the drain, a
    hand integration carries it); then
    one finisher per branch, the notes riding on a replaying branch, the dispatch holds, the branch-as-unit holds and
    the frontier-model hold."""
    # THE LEADS THE REPORTS DECIDE: every open note the fix lane sees, and the lead of a live FINDINGS report that the
    # fix lane cannot see (a `process_only` note, or an owner task's note main does not have yet: branch_lead_notes),
    # which no cluster holds, so a branch carrying only such a lead would sit as a DECISION row
    # with no finisher planned. ONE rule for both: each takes its NEWEST report naming it, on any
    # branch, through the same arms below. A later report about the lead (its review finisher's SPLIT, DONE or
    # FINDINGS, on that finisher's own branch) supersedes the FINDINGS report; a branch that merely contains it
    # (branch_carrier) does not, and is named in its finisher's pred instead. Every arm below that
    # asks "is this note the planner's to decide" reads `leads`, never `open_ids`: the dispatch hold, the frontier-model
    # hold and an unlanded branch's notes. Only the clusters' own arms read the clusters.
    # STARTED WORK IS THE PLANNER'S WHICHEVER LANE PLANNED IT: a SPLIT, NOT STARTED or gate-ended report
    # on an unlanded branch is checkpointed work, and its notes are as much a lead as a FINDINGS report's. The fix lane's
    # clusters skip `process_only` and `blocked` notes, so campaign notes cut short by a fleet stop (SPLIT reports,
    # committed branches) would read as "UNLANDED branches naming no open note (judgment)" in the fix lane's `--drain`
    # plan, and the owner's drain would leave them. Every note such a report answers that is still
    # open on main (not terminal) and that no cluster holds joins the leads; a report whose branch is on main or gone
    # started no work a finisher could continue (its notes are the cluster arms' to restart).
    unseen: set[str] = set()
    for r in s.live:
        cls = s.classify(r.branch) if r.branch else "ABSENT"
        if s.stamped(r, cls):
            if r.lead not in s.open_ids and r.lead in s.notes:
                unseen.add(r.lead)
        elif cls not in LANDED_CLASSES and lane_import.unfinished(r):
            unseen |= {i for i in r.notes
                       if i in s.notes and i not in s.open_ids and s.notes[i].status not in work.TERMINAL_STATUSES}
    s.leads = s.open_ids | unseen
    # WHAT EACH BRANCH CARRIES, read before the narrowing below: a branch a carrier replays in full loses its entry
    # there, yet the notes its commit subjects name are started on it (and on its carrier), so a finished report on it
    # still holds them (the carried test in the loop below). An abandoned branch's reports are not in `live`.
    carries = {b: frozenset(ids) for b, ids in s.unlanded.items()}
    # A branch another branch replays in full is planned from through THAT branch: its commit subjects
    # name the same notes, so the carrier's own entry plans them; two finishers on one note's commits land them twice.
    s.unlanded = {b: [i for i in ids if i in s.leads] for b, ids in s.unlanded.items()
                  if b not in s.abandoned and not ((rp := s.replay(b)) and rp.carrier)}
    for r in s.live:  # sorted oldest first, so the last write wins
        for i in r.notes:
            if i in s.leads:
                s.newest[i] = r

    def unstarted(nid: str, r: Report, cls: str) -> bool:
        """A FINISHED REPORT HOLDS ONLY THE NOTES ITS BRANCH CARRIES: its lead, each note its commit subjects name
        (inflight.unlanded_branch_notes) and each it flips to a terminal status (add_closed_notes). A note the dispatch
        group listed that neither names was never started on the branch, so no hold, wait or finisher of the report's
        belongs to it: it is the cluster arms' to plan, as for a landed branch (the loop below)."""
        return (cls not in LANDED_CLASSES and not lane_import.unfinished(r) and nid != r.lead and nid not in r.closed
                and nid not in carries.get(r.branch or "", ()))

    def cls_of(r: Report) -> str:
        return s.classify(r.branch) if r.branch else "ABSENT"

    undecided: list[str] = []   # leads whose newest report's branch is landed or gone and took no arm below
    replayed_to: dict[str, tuple[Report, str]] = {}   # note -> (its newest report, the branch that replays its branch)
    waiting = s.waiting
    # A BRANCH A HAND INTEGRATION CARRIES IS THE INTEGRATION'S (DESIGN-landing-pipeline.md section 6.2): it lands the
    # branch and answers what the branch owes, whatever would make a finisher due (an unfinished report, a gate that
    # ended short, review findings at its tip, commits past its report's head naming a note), so ONE TEST, HERE, keeps
    # the branch off every arm below and off plan_finishers: never a check per arm. Each note the branch holds waits
    # with one line naming the integration: a note whose newest report is the branch's (not one its finished report
    # never started: `unstarted`), and a note its commit subjects name that no live branch's report decides (no report,
    # or its newest report's branch landed or gone, or that report never started it). The branch leaves the unlanded
    # branches, so no finisher, rider, awaiting entry or judgment row comes from it. Once the integration lands or is
    # abandoned, the survey reads the branch carried no more and every arm reads it again.
    kept: dict[str, str] = {}   # note -> the carried branch that holds it
    for nid, r in s.newest.items():
        if r.branch in s.integration_carried and not unstarted(nid, r, cls_of(r)):
            kept[nid] = r.branch
    for b in [b for b in s.unlanded if b in s.integration_carried]:
        for i in s.unlanded.pop(b):
            if (r := s.newest.get(i)) is None or (cls := cls_of(r)) in LANDED_CLASSES or unstarted(i, r, cls):
                kept.setdefault(i, b)
    for nid, b in kept.items():
        waiting[nid] = f"{b}: {landing_states.carried_why(s.integration_carried[b])} and answers what it owes"
        s.newest.pop(nid, None)
    for nid, r in s.newest.items():
        cls = cls_of(r)
        # A SPLIT or NOT STARTED report is unfinished whatever its branch's state: the landing lane lands only DONE
        # branches (land_lane.py), so holding an unlanded SPLIT branch for one stranded it. Its
        # finisher cherry-picks the branch's commits (finisher_pred's UNLANDED arm). A DONE report that names a
        # note NOT started still lands first: the landing lane lands its finished work.
        # A DONE branch whose review stamp says FINDINGS is unfinished too (kb/Work PB3027): the enqueue unit never fixes
        # a review finding, so its finisher answers them (finisher_pred's review arm).
        if unstarted(nid, r, cls):
            undecided.append(nid)
        elif s.stamped(r, cls) and r.branch in s.owned:
            # THE BRANCH IS BEING FINISHED: the survey reads it IN FLIGHT by its own lifecycle (a live
            # agent's worktree, its dispatch out, or a touch inside --min-age, which is how a resumed branch whose tip
            # moved past the reviewed head reads). A finisher's own branch is exempt from the partition (it
            # CONTINUES the branch), so only this arm can see that the continued branch has a live owner; a second
            # finisher would redo the first one's fix and leave two branches for one note. A branch IN FLIGHT only as
            # a carrier's content is NOT owned (prune_worktrees.owned): its findings go unanswered unless planned.
            waiting[nid] = (f"its review findings are being answered: branch {r.branch} is IN FLIGHT (a live agent, a "
                            f"dispatch still out, or touched within --min-age): a finisher now would redo that work; "
                            f"it is planned again once the branch settles")
        elif s.stamped(r, cls) and not s.findings(r, cls):
            # THE STAMP IS OLDER THAN THE TIP: commits after the reviewed head are unreviewed work (the
            # branch survey reads it WAITING FOR REVIEW by the same coverage rule), very likely the answers to these
            # findings; one cobol-reviewer reads them (the enqueue unit's diff-only re-review). A
            # finisher would redo answered work on a branch whose author may still be committing.
            if s.report_covers(r):
                waiting[nid] = (f"WAITING FOR REVIEW: {r.slug}'s branch review stamped FINDINGS at {r.review.sha[:12]}, "
                                f"and branch {r.branch} has commits since that no review covers: one cobol-reviewer "
                                f"reviews them (the enqueue unit's diff-only re-review), never a finisher")
            else:
                # ... but only where the REPORT covers the tip: lifecycle() reads a finished report
                # followed by commits no report describes IN FLIGHT (a resumed agent rewrites its report) or a
                # DECISION the landing lane closes (it gates the tip and writes the report, DESIGN-landing-pipeline.md
                # section 8.3), and no reviewer is dispatched for either, so naming one here promised an action that
                # never happens. Neither is a finisher: the resumed agent may still be answering the findings.
                waiting[nid] = (f"RESUMED: {r.slug}'s branch review stamped FINDINGS at {r.review.sha[:12]}, and branch "
                                f"{r.branch} has commits since {r.slug}'s HEAD that no report describes (lifecycle() "
                                f"reads it IN FLIGHT or a DECISION, never WAITING FOR REVIEW): no reviewer and no "
                                f"finisher is dispatched until a report covers the tip (its resumed agent rewrites it, "
                                f"or the landing lane writes it at the tip)")
        elif s.findings(r, cls) and r.branch in s.lane_findings:
            # THE REVIEW LANE ANSWERS THESE FINDINGS: it starts one cobol-finisher for the branch
            # the moment its verdict is judged (review_lane.plan_findings); the one rule is prune_worktrees.lane_findings_file,
            # so a finisher planned here would be a second one on the same branch. A branch the lane HANDED BACK (its
            # finishers ended twice with the head unchanged, prune_worktrees.findings_handed_back) is not in it: planned here
            waiting[nid] = (f"its review findings are answered by the review lane's own finisher (branch {r.branch}, "
                            f"review {r.review.sha[:12]}): a finisher planned here would be a second one")
        elif s.findings(r, cls) and s.answered and (by := s.answered(r)):
            # ONE FINDINGS CASE, ONE OWNER: this branch is carried by `by`, whose own review is CLEAN
            # over a head that contains the reviewed one, and whose review the wave told to cover these commits as its
            # own (the findings file's last verdict is not the capped round): a finisher here would fix again what
            # the carrier's review finisher fixed, and the carrier lands the branch's commits
            waiting[nid] = (f"its review findings are answered by {by}'s own review (CLEAN over a head that contains "
                            f"the reviewed one): {by} lands the branch's commits, so a finisher would fix them twice "
                            f"(kb/Work PB3404); it is planned again if {by} does not land")
        elif r.gate_state == "RUNNING":
            # A GATE HANDED TO THE WAVE: its agent returned GATE-PENDING at its turn cap and the gate
            # still runs, detached; the wave awaits its verdict, and a GREEN one makes the report finished. A finisher
            # now would re-run the same gate at the same head (wave 1150 group A).
            waiting[nid] = (f"its gate is still running (run {r.gate_run}): the wave that dispatched {r.slug} awaits "
                            f"the verdict; a GREEN one finishes the report, any other end plans a finisher")
        elif r.turned_back and cls not in LANDED_CLASSES:
            # A BRANCH A LANE TURNED BACK IS THE LANE'S (DESIGN-landing-pipeline.md section 7.4): its implementer
            # finished, a train turned its READY report SPLIT, and the review lane's own finisher job (jobs.turn_back)
            # takes it back to READY or parks it as a DECISION; a finisher planned here would be a second owner
            waiting[nid] = (f"TURNED BACK: a lane turned {r.slug} SPLIT under `{r.turned_back}`: the lane's own finisher "
                            f"job takes branch {r.branch} (the survey reads TURNED BACK, or DECISION once the lane parks "
                            f"it), never a planned finisher")
        # A FINISHED report whose branch LANDED (a READY or DONE one naming notes it did not start) is no finisher's:
        # nothing of those notes is on a branch to continue, so they are the cluster arms' to plan, by
        # their blocked_by depth. One finisher group, never split, would hold notes of several depths of a chain, and the
        # chain would plan nothing: a note in it would wait on a note outside it, which waits on another inside it.
        elif r.status in FINISH_STATUSES or r.gate_state == "ENDED" or s.findings(r, cls):
            if (not s.findings(r, cls) and cls not in LANDED_CLASSES and not s.carrier(r.branch or "")
                    and (rp := s.replay(r.branch or "")) and rp.carrier):
                # THE BRANCH'S WORK IS REPLAYED ELSEWHERE: a SPLIT successor cherry-picks its
                # predecessor, so `carrier` (a DONE branch that CONTAINS this one) cannot see it. The note rides on
                # the branch that replays it, below.
                replayed_to[nid] = (r, rp.carrier)
            elif s.drain and not s.findings(r, cls) and (why := s.drained(r.branch, cls)):
                waiting[nid] = why
            else:
                s.finisher_by_rep.setdefault(r.path, []).append(nid)
        elif cls not in LANDED_CLASSES:
            s.awaiting.setdefault(r.branch or str(r.path), []).append(nid)
        else:
            undecided.append(nid)
    # A NEWEST REPORT ON A LANDED OR GONE BRANCH DECIDES NOTHING ABOUT A LIVE BRANCH THAT CARRIES THE NOTE. The report names
    # the note (its lead, or one of its dispatch group's), but the work it answered is on main or nowhere, so no arm above
    # took the note. Left in `newest`, it would exempt the note from the unlanded-branch arms below, which key on "no
    # report decides this note", and a live branch whose commit subjects name it would be planned over as a fresh cluster.
    for nid in undecided:
        del s.newest[nid]

    s.rep_by_path = rep_by_path = {r.path: r for r in s.reports}
    finisher_by_rep = s.finisher_by_rep
    # THE NOTES THAT RIDE ON A REPLAYING BRANCH go to that branch's report: its finisher, when its
    # newest report is one, takes them into its group (the commits are already on its branch); otherwise they wait for
    # it, because a finisher of their own would cherry-pick the same commits onto main beside it. A rider joins the
    # replaying branch's UNIT below: a dispatch holding any note of that branch holds the riders too.
    rep_of_branch = {r.branch: r for r in s.live if r.branch}   # oldest first: the newest report of each branch
    # ONE FINISHER PER BRANCH (a note is decided by ITS newest report, so
    # two notes whose newest reports are two DIFFERENT unfinished reports about the same branch would each get a
    # finisher over it (one hold, two groups). The branch's work is one unit, so its unfinished reports' notes join the
    # group of the newest UNFINISHED report of the branch (one that already holds a finisher group). A newer DONE or
    # FINDINGS-free report about another lead is no target: its pred would name the wrong report.
    live_order = {r.path: i for i, r in enumerate(s.live)}
    newest_unfinished: dict[str, pathlib.Path] = {}
    for path in sorted(finisher_by_rep, key=lambda x: live_order.get(x, -1)):
        if b := rep_by_path[path].branch:
            newest_unfinished[b] = path
    for path in [x for x in finisher_by_rep if (b := rep_by_path[x].branch) and newest_unfinished[b] != x]:
        finisher_by_rep[newest_unfinished[rep_by_path[path].branch]].extend(finisher_by_rep.pop(path))
    for nid, (r, to) in replayed_to.items():
        if (rc := rep_of_branch.get(to)) and rc.path in finisher_by_rep:
            finisher_by_rep[rc.path].append(nid)
            s.riders.setdefault(rc.path, {}).setdefault(r.branch or "?", []).append(nid)
        else:
            waiting[nid] = (f"its branch {r.branch} is replayed by {to} (every commit is on it, patch-equivalent or "
                            f"identical), whose report is not a finisher candidate yet: planning {r.slug}'s finisher "
                            f"would land the same commits twice; it is planned again once {to} lands (kb/Work PB3170)")
    taken = s.taken
    taken |= {i for ids in s.awaiting.values() for i in ids} | set(waiting)
    # A note an unreported dispatch holds is another agent's, or a planned wave's not launched yet.
    for nid in sorted(s.leads & set(s.held) - taken, key=work.id_order):
        waiting[nid] = (f"held by {s.held[nid]}, which has no report yet: re-planning it would dispatch the same work "
                        f"twice (plan_wave.py --release that dispatch if it was aborted)")
        taken.add(nid)
    # A BRANCH'S WORK IS ONE UNIT. A finisher CONTINUES one branch (plan_finishers), so the notes that
    # branch carries are never split between two agents, whichever arm names them: a report's finisher set, or a note of
    # the branch no report names (a half note's WIP, an unlanded branch's commit subjects). When an unanswered dispatch
    # holds ANY note of a branch's unit, that dispatch is already finishing the branch (its group is recorded with only
    # the notes it was planned for), and a finisher for the unit's other notes would cherry-pick the same branch again
    # (re-dispatching branches that another wave's finishers are finishing). The whole
    # unit waits, naming the holder. ONE rule keyed by the BRANCH, never by arm: a rule per arm would let the half-cluster
    # arm, and a report beside unreported notes of its own branch, split the branch.
    def unit_of(branch: str) -> str:
        return f"branch {branch}"

    units: dict[str, list[str]] = {}         # "branch X" (a report with no branch: "report <file>") -> its notes
    locked_units = {unit_of(b): reason for b, reason in s.locked.items()}
    foreign_units = {unit_of(b): why for b, why in s.foreign.items()}   # another account's
    held_units = {unit_of(b): why for b, why in s.evidence_held.items()}   # held by the rule of evidence (section 7.5)
    for path, ids in finisher_by_rep.items():
        rep_branch = rep_by_path[path].branch
        units.setdefault(unit_of(rep_branch) if rep_branch else f"report {path.name}", []).extend(ids)
    for b, ids in s.unlanded.items():
        units.setdefault(unit_of(b), []).extend(i for i in ids if i not in s.newest)
    # A NOTE THAT FAILED IS EXAMINED BEFORE IT IS RETRIED (kb/Work PB6983, the owner: "one failure should be diagnosed
    # before retrying"): decided here, over the leads every arm plans from, so no arm (a fresh cluster, a half note, a
    # finisher, a rider, an absorbed group) can carry it. A branch unit holding one waits whole, as for a holder above.
    examine = {nid: why for nid in sorted(s.leads - taken, key=work.id_order) if (why := examine_wait(s, nid))}
    for unit, ids in sorted(units.items()):
        # THE TWO SIGNALS OF A LIVE OWNER, ONE LOOP: an unanswered dispatch that holds a note of the unit
        # (the record a planned wave leaves), else a live LOCK on the branch's worktree (prune_worktrees.locked: an agent
        # started by hand, which leaves no ledger entry, or an operator's HOLD, which is no agent and is named as one with
        # its setter, age and reason). A touch inside --min-age alone is no owner: it is how
        # a branch reads for three hours after its agent has just returned, and holding on it would stall every finisher.
        holder = next(((i, s.held[i]) for i in sorted(set(ids), key=work.id_order) if i in s.held), None)
        stopped = next((i for i in sorted(set(ids) - taken, key=work.id_order) if i in examine), None)
        if holder or unit in locked_units or unit in foreign_units or unit in held_units or stopped:
            for nid in sorted(set(ids) - taken, key=work.id_order):
                waiting[nid] = (f"{holder[0]} of {unit} is held by {holder[1]}, which has no report yet: that dispatch "
                                f"is finishing the branch, and a finisher for {nid} would cherry-pick the same commits "
                                f"again (plan_wave.py --release that dispatch if it was aborted)" if holder else
                                lock_wait(unit, nid, locked_units[unit]) if unit in locked_units else
                                f"{unit} is not this account's to finish ({foreign_units[unit]}): each account "
                                f"finishes its own branches (kb/Work PB6759, PB6059), so no finisher for {nid} is planned"
                                if unit in foreign_units else
                                f"{unit} is {held_units[unit]}: no finisher for {nid} is planned"
                                if unit in held_units else examine.get(nid) or
                                f"{EXAMINE_WAIT}{unit} also carries {stopped}, which waits for its examination: a "
                                f"finisher for {nid} would continue that branch without it (kb/Work PB6983)")
                taken.add(nid)
    # A note whose work runs on a frontier model (its `frontier_model:` field) is never planned (MANDATORY-PRACTICES P1):
    # that approval is per dispatch, an unattended wave cannot ask, and routing it to Opus would pre-empt the owner's
    # choice. The FIELD decides, never the body's prose: a body names Mythos and approval together whenever the owner
    # approved anything in the Mythos session, and that prose would hold an owner-approved note.
    for nid in sorted(s.leads - taken, key=work.id_order):
        if model := s.notes[nid].frontier_model:
            waiting[nid] = (f"its work runs on {model} (frontier_model), which needs the owner's approval for this "
                            f"dispatch (P1): ask in the attended session")
            taken.add(nid)
    for nid in sorted(set(examine) - taken, key=work.id_order):
        waiting[nid] = examine[nid]
        taken.add(nid)


#: The lead-in of the reason a note waits for its examination (kb/Work PB6983): the plan's EXAMINE line collects them.
EXAMINE_WAIT = "examine: "


def examine_line(waiting: Mapping[str, str]) -> str:
    """The plan's EXAMINE line: every note waiting for its examination (kb/Work PB6983), for the attended session, which
    reads the reports, writes the diagnosis and re-admits each; "" when none waits."""
    ids = [i for i, why in waiting.items() if why.startswith(EXAMINE_WAIT)]
    return (f"  EXAMINE (the attended session diagnoses each before any retry, kb/Work PB6983): {', '.join(ids)}"
            if ids else "")


def going_on(s: PlanState, r: Report) -> bool:
    """The report's work is still on its way to main, so it is no failed attempt yet (kb/Work PB6983): its branch is IN
    FLIGHT by its own lifecycle (`owned`), its gate still runs, or it is a FINISHED or READY report on a branch neither
    landed nor abandoned (awaiting its train, its review or its landing; a review finisher answering its FINDINGS
    continues that attempt). A SPLIT or gate-ended report stopped short: a finisher of it is a retry. (A NOT STARTED
    report attempted nothing, so groups.failed_attempts never counts it.)"""
    if (r.branch and r.branch in s.owned) or r.gate_state == "RUNNING":
        return True
    unlanded = bool(r.branch) and r.branch not in s.abandoned and s.classify(r.branch) not in LANDED_CLASSES
    return unlanded and not lane_import.unfinished(r)


def examine_wait(s: PlanState, nid: str) -> str | None:
    """Why the lead `nid` waits for a written diagnosis (kb/Work PB6983), or None when it may be planned: its failed
    attempts (groups.failed_attempts, over every report, an abandoned branch's included) reached
    `wave.examine_after_failed_attempts` and exceed the attempts its newest examination answered
    (clusters.examination), or that examination names a retry_model outside `routing.allowed`. A report whose work
    is still going on is no attempt yet (going_on)."""
    n = s.notes[nid]
    allowed = s.rules["routing"]["allowed"]
    if n.retry_model and n.retry_model not in allowed:
        return (f"{EXAMINE_WAIT}kb/Work/{nid}'s examination names retry_model {n.retry_model!r}, not one of "
                f"routing.allowed {allowed}: correct it (a frontier model is the note's frontier_model field)")
    k = failed_attempts(nid, s.reports, lambda r: going_on(s, r))
    if k < s.rules["wave"]["examine_after_failed_attempts"] or k <= n.examined_attempts:
        return None
    seen = f" ({n.examined_attempts} examined)" if n.examined_attempts else ""
    return (f"{EXAMINE_WAIT}attempted {k} time(s) without landing{seen}: the attended session diagnoses why and writes "
            f"kb/Work/{nid}/<yyyy-mm-dd>-examined.md with the line `examined_attempts: {k}` (and `retry_model: "
            f"<model>` when the retry needs another model), which re-admits it")


def announce_release(cdir: pathlib.Path, gone: list[dict], selector: str) -> list[str]:
    """Tell EVERY lane that the released dispatch-ledger groups will never report and return the
    lanes told. A lane waiting on a group's report (one that waits on a released group) keeps no record the ledger could read, so every mailbox party is told, once per release."""
    import mailbox  # noqa: PLC0415  (PARTIES: the account lanes)
    if not gone:
        return []
    names = ", ".join(f"{ledger_slug(g)} ({', '.join(g.get('notes', []))})" for g in gone)
    subject = f"RELEASED {', '.join(ledger_slug(g) for g in gone)}"
    subject = subject if len(subject) <= 120 else subject[:117] + "..."
    body = (f"plan_wave.py --release {selector} dropped the dispatch-ledger entries of {names}: no report will come for "
            f"them, and their notes return to the planner. Stop waiting on them (kb/Work PB6495).")
    ref = str(cdir / coord.DISPATCH_LEDGER)
    told = []
    for lane in mailbox.PARTIES:
        if owner_mod.alert_lane(cdir, lane, subject, body, ref, lambda line: print(f"plan_wave: {line}", file=sys.stderr),
                                session="plan_wave.py --release"):
            told.append(lane)
    return told


def lock_wait(unit: str, nid: str, reason: str) -> str:
    """Why a note of a branch unit whose worktree is LOCKED waits, naming who holds the lock: an operator's hold is a freeze, never "a live agent", and it is released by its setter or the owner."""
    import prune_worktrees  # noqa: PLC0415  (the survey's words for a lock's holder; heavy, so only when a lock holds a unit)
    from pipeline import worktree_lease  # noqa: PLC0415  (THE lease model: the reader of an operator's hold)
    if worktree_lease.hold_of(reason):
        return (f"the worktree of {unit} is frozen by {prune_worktrees.lock_owner(reason)}: no finisher for {nid} is planned "
                f"while it holds; `git worktree unlock <its path>` releases it once its setter or the owner says so "
                f"(session_probe.py asks the owner at its re-ask date)")
    return (f"the worktree of {unit} is locked by {prune_worktrees.lock_owner(reason)}, which no dispatch record names (one "
            f"started by hand): it is finishing the branch, and a finisher for {nid} would cherry-pick the same commits "
            f"again; it is planned again once the lock is gone")


def plan_finishers(s: PlanState) -> None:
    """THE FINISHER GROUPS: one per report plan_held gave a finisher (its notes never split at the cap), then the half
    notes on no unlanded branch, then each unlanded branch's notes no report names."""
    groups, taken = s.groups, s.taken
    s.half_ids = {n["id"] for c in s.half_clusters for n in c["notes"]}
    for path, ids in s.finisher_by_rep.items():
        rep = s.rep_by_path[path]
        ids = sorted(set(ids) - taken, key=lambda x: int(x[2:]))
        cls = s.classify(rep.branch) if rep.branch else "ABSENT"
        by = s.carrier(rep.branch) if rep.branch and cls in ("UNLANDED", "CHECK") else None
        # ONE finisher per report: it CONTINUES the report's one branch, so its notes are never split at the cap (a
        # second chunk would be a second agent re-answering on the same branch what the first answered; the notes a
        # branch closes beyond its dispatch, add_closed_notes, can exceed the cap).
        # THE BRANCH IS ONE UNIT: the notes no report names that the same branch
        # carries (a half note's WIP, its commit subjects) join this finisher, never a second one over the branch.
        extra = ([i for i in sorted(s.unlanded.get(rep.branch, []), key=work.id_order)
                  if i not in s.newest and i not in taken] if ids and rep.branch else [])
        if ids:
            rp = s.replay(rep.branch or "")
            pred = (finisher_pred(rep, rep.branch, cls, ids, carried_by=by, replay=rp) +
                    "".join(f" Notes {', '.join(n)} ride on this branch: it replays every commit of {b} "
                            f"(kb/Work PB3170), so {b} gets no finisher of its own."
                            for b, n in s.riders.get(path, {}).items()))
            if extra:
                # The same branch's commits: the replayed ones are named once (the report's pred may already name them).
                clause = replay_clause(rp)
                pred = join_preds(pred, s.branch_work_pred(rep.branch, extra, None if clause and clause in pred else rp))
            ids += extra
            groups.append(s.notes_group("finisher", ids, pred=pred, continues=[b for b in (rep.branch, by) if b]))
            taken |= set(ids)
    # A half note may also sit on an unlanded branch (a killed wave's WIP): the branch's finisher (below) takes it with
    # the branch's other notes and carries its resume instruction, or the finisher starts over from main and the
    # branch's work is lost. The half arm here plans only a half note that sits on no such branch:
    # a branch has ONE finisher.
    on_branch = {i for b, ids in s.unlanded.items() for i in ids if i not in s.newest}
    for c in (s.half_clusters if not s.drain else []):  # `status: half` notes, clustered by fix_clusters.py --open-status half
        chunk = [n["id"] for n in c["notes"] if n["id"] not in taken and n["id"] not in on_branch][:s.cap]
        if chunk:
            groups.append(group_of_cluster("finisher", chunk, c,
                                pred=FINISH_FIRST + half_clause(chunk)))
            taken |= set(chunk)
    # a branch carrying a half note first (the half arm's place before this change), then by name
    for branch, ids in sorted(s.unlanded.items(), key=lambda kv: (not any(i in s.half_ids for i in kv[1]), kv[0])):
        ids = [i for i in ids if i not in s.newest and i not in taken]   # the held unit is already `taken` (plan_held)
        if ids and s.drain and (why := s.drained(branch, "UNLANDED")):
            s.waiting.update({i: why for i in ids})
            taken |= set(ids)
            continue
        if ids:
            # ONE finisher per branch, its notes never split at the cap (as for a report's, above): the notes past the
            # cap would be planned again as clusters, redoing the work this finisher cherry-picks.
            groups.append(s.notes_group("finisher", ids,
                                        pred=FINISH_FIRST + s.branch_work_pred(branch, ids, s.replay(branch)),
                                        continues=[branch]))
            taken |= set(ids)


def plan_fill(s: PlanState) -> None:
    """THE CLUSTER GROUPS, by rows claimed: the clusters ranked (tier, depth, rows, harm), a group each; then every
    group in tier order (plan_partition absorbs a group into one on its files with room, or places it beside them)."""
    taken = s.taken
    # The drain plans no cluster, a finisher absorbs none, and a half note's open half waits too: counted, not listed.
    s.not_started = sorted({n["id"] for c in s.clusters + s.half_clusters for n in c["notes"]} & s.open_ids - taken
                           - {i for g in s.groups for i in g.notes}, key=work.id_order) if s.drain else []
    ranked = []
    for c in (s.clusters if not s.drain else []):
        ids = [n["id"] for n in c["notes"] if n["id"] in s.open_ids and n["id"] not in taken]
        if ids:
            ranked.append((c, ids))
    # A campaign's clusters carry the owner's tier, which ranks first, and their topological depth,
    # which ranks next (campaign_clusters lifts a blocker's cluster to its dependents' tier, so the two together stay a
    # blocked_by order); the fix lane's carry neither (no tier, depth 0), so its rank is rows, then harm, unchanged.
    ranked.sort(key=lambda ci: (work.tier_rank(ci[0].get("tier")), ci[0].get("depth", 0), -s.rows(ci[1]),
                                -ci[0].get("harm", 0)))
    # A cluster whose claim meets a finisher's is that finisher's work while it has room: plan_partition decides (one
    # step per file while one implementer holds it, PB4396; beside it past that); here every cluster is a group.
    s.groups += [group_of_cluster("cluster", ids, c) for c, ids in ranked]
    # THE PLACEMENT ORDER FOLLOWS THE TIER (kb/Work PB3638). Groups are placed, lettered and chained in this
    # order, so a same-file chain's head is the group placed first, and finishers came first whatever their tier: wave
    # 20261029 chained two untiered finishers ahead of the owner's tier-1 PB3612, which started two
    # hours into the wave. A group's tier is the lowest of its notes' effective tiers (`tiers`, work.cluster_order's,
    # which already ranks a blocker no later than what it blocks) and of the clusters it holds, lowered by lift_tiers to
    # that of every group waiting on it (a group takes its LOWEST note's tier, as a cluster does). The sort is stable:
    # inside one tier the finishers still go first and the clusters keep their rank. The fix lane passes no tiers and
    # its clusters carry none, so its order is unchanged.
    tiers = s.tiers or {}
    views = [{"notes": [{"id": i} for i in g.notes],
              "tier": min((g.tier, *(tiers.get(i) for i in g.notes)), key=work.tier_rank)} for g in s.groups]
    lift_tiers(views, s.deps or {})
    for g, v in zip(s.groups, views):
        g.tier = v["tier"]
    s.groups.sort(key=lambda g: work.tier_rank(g.tier))


def collision_wait(hits: Sequence[tuple[str, str]]) -> str:
    """The reason a note waits on running work (inflight.waits' hits): what it shares with whom."""
    return (COLLISION_WAIT + "; ".join(f"{o} ({hit})" for o, hit in hits)
            + ": it waits until that work finishes (then continues it) or is decided")


def plan_partition(s: PlanState) -> None:
    """THE PARTITION AND THE LETTERS: each group, in placement order, waits on ACTIVE running work whose member its claim
    shares (inflight.waits: a finisher's unit; a fresh note was decided before it was grouped, without_held), is
    planned ONTO the FINISHED work it shares a member with (a continuation of that branch), waits for an unplanned
    blocker, or is placed. Two groups MEET only by `hold` (a shared member; kb/Work PB6985): a group
    meeting a placed group is that group's work, absorbed into it while the two fit one implementer's turns
    (clusters.notes_cap), and its OVERFLOW past that, which a later wave plans onto its branch. ONE STEP PER FILE
    (kb/Work PB4396) is a PACKING PREFERENCE: a group that meets none but shares a FILE with a placed group joins the
    first such group with room within the pack cap (s.join_cap), and otherwise runs beside it as a group of its own; a
    shared file never makes it wait.
    Only a DEPENDENCY makes a successor (`after:`), on the same files or not. Then the letters, models and costs, in
    placement order. Only the placed groups remain in `groups`."""
    waiting, collided, busy, deps = s.waiting, s.collided, s.busy, s.deps
    # A successor chain is linear (A, A2, A3: each merges the one before it), so a group that must follow another joins
    # the TAIL of that one's chain. A meeting is a claim sharing a MEMBER with another placed group's (hold; the in-flight
    # check below asks the same question): two groups on DIFFERENT MEMBERS of one file, or on a file either claims
    # whole, run side by side, and git's merge combines their branches. The claim, never the primary file alone.
    pred_of: dict[int, Group] = {}           # id(dependency successor) -> the group it follows
    chain_of: dict[int, int] = {}            # id(group) -> id(its chain's head)
    tail: dict[int, Group] = {}              # id(chain head) -> the chain's last group
    into: dict[int, Group] = {}              # id(an absorbed group) -> the group that absorbed it
    group_of: dict[str, Group] = {}          # note -> the group planned for it
    placed: list[Group] = []

    def resolve(x: Group) -> Group:
        while id(x) in into:
            x = into[id(x)]
        return x

    def decided(x: Group) -> bool:
        return id(x) in chain_of or id(x) in into
    # A group whose set is EMPTY (no note declares a site block, and no primary file was located) holds nothing and is
    # held by nothing (hold): it is planned like any other, named UNPARTITIONED, and its
    # implementer gives its notes their `**Sites:**` paragraphs in its first checkpoint.
    # ⛔ A BRANCH THIS WAVE FINISHES IS PLANNED WORK, NOT UNDECIDED WORK. Two SPLIT branches whose file
    # sets meet were each a DECISION owner (read RUNNING) in the other's finisher's partition check, so neither finisher
    # was ever planned. A group meeting a branch that ANOTHER group of this wave continues is not held by it: it is that
    # group's work, absorbed into it once the group is placed.
    # ⛔ ...AND A BRANCH IS READ AS THE BRANCH ITS WORK LANDS THROUGH. A branch a finished one contains
    # (s.carrier: a SPLIT predecessor its review finisher merged) reads IN FLIGHT in the survey and lands only with its
    # carrier, so it is that carrier's work, whatever its own name. Keyed on the exact branch, the exemption missed it:
    # two FINDINGS branches (54d-26 carrying 54d-2, 54d-29 carrying 54d-25 and 54d-4) each held the other's finisher on
    # a carried branch that lands only through that finisher, and no wave ever planned either.
    finisher_of: dict[str, Group] = {}       # branch -> the group of this wave that continues it
    for g in s.groups:
        for b in g.continues:
            finisher_of.setdefault(b, g)

    # ⛔ A BRANCH ANOTHER IN-FLIGHT BRANCH REPLAYS IN FULL IS THAT BRANCH'S WORK. A train that merged
    # a chain link holds the link's commits under merge commits of its own, so it is no ancestor of the link and
    # `carrier` cannot see it; read as RUNNING work, it would hold the link's own overflow every wave, while the link
    # waits for that overflow to land: a deadlock no wave could break.
    # Such an owner is read as the owner its work lands through, so a group meeting it continues the link.
    if busy:
        busy = landing_view(busy, s.carrier, s.replay)
    # A meeting may be ONE-SIDED: the earlier group meets the later finisher's branch, but the later
    # finisher never meets the earlier group's. The earlier group then goes ahead past a finisher not yet placed, and
    # that finisher must still join it, so the exemption records the debt here and the finisher pays it when placed.
    must_join: dict[int, list[Group]] = {}   # id(a finisher not yet placed) -> the groups whose work it is
    for g in s.groups:
        # a finisher's set includes what the branches it continues already change (their actual diff, read once by
        # inflight_file_sets, and the units it touches, inflight_units): that much of its work is known whatever its
        # notes declare
        for x in (busy or {}).values():
            if lands_through(x, s.carrier, s.replay) in g.continues:
                g.take(x.claim)
        mine = g.claim
        family = [x for x in placed if hold(mine, x.claim)]
        family += [x for x in must_join.pop(id(g), []) if decided(x)]   # the one-sided meetings above
        if busy:   # THE PARTITION, one rule for both lanes (classify_inflight)
            met = {o: x for o, x in busy.items()                            # never the group's own work: the branch
                   if lands_through(x, s.carrier, s.replay) not in g.continues   # its pred continues (or one it carries),
                   and not x.notes & set(g.notes)                             # or a dispatch of its own notes
                   and hold(mine, x.claim)}                                   # (the hold decided those)
            # a branch another group of this wave finishes, or one that lands through it: that group's work
            # (PB4396, above)
            planned = {o: finisher_of[b] for o, x in met.items() if (b := lands_through(x, s.carrier, s.replay)) in finisher_of}
            family += [f for f in planned.values() if decided(f)]
            for f in planned.values():
                if not decided(f):      # not placed yet: it joins this group's work when placed (one-sided)
                    must_join.setdefault(id(f), []).append(g)
            met = {o: x for o, x in met.items() if o not in planned}
            # A FINISHER'S UNIT waits only on a member its own claim (the notes' and the branches it continues) shares with
            # ACTIVE running work (inflight.waits, the one producer of a wait). A fresh note was decided before it was
            # grouped (without_held), so no group of fresh notes meets a holder here.
            if hits := waits(mine, met):
                for i in g.notes:
                    waiting[i] = collision_wait(hits)
                    collided[i] = [hit for _, hit in hits]
                continue
            # JOIN IN-FLIGHT WORK (kb/Work PB4396): a FINISHED branch it meets is continued, never followed by a second
            # branch: the group is planned ONTO it (continuation_pred), and the survey holds it until the group lands it
            done = {x.finished.branch: x.finished for x in met.values() if x.finished and x.finished.branch}
            if done:
                shared = {b: sorted(mine.files & x.files) for x in met.values() if (b := x.branch) in done}
                for b, rep_done in done.items():
                    g.join(rep_done, shared.get(b, []))   # stated once, when the group is final (Group.close_pred)
                # the branch's work is now the group's: its claim joins the group's, so a later group meeting the
                # branch's files meets this group, and the branch is this group's to continue (registered once the
                # group is placed or absorbed, below: a group that waits continues nothing)
                for x in met.values():
                    if x.finished and x.branch in done:
                        g.take(x.claim)
                family += [x for x in placed if hold(g.claim, x.claim)]
        family = distinct(resolve(x) for x in family)
        dep_links: list[Group] = []
        if deps:
            # A blocker whose work rides on a branch this group continues is answered by the combination (kb/Work PB4396):
            # it is planned with the group, never waited for.
            carried = {i for x in (busy or {}).values() if lands_through(x, s.carrier, s.replay) in g.continues for i in x.notes}
            g.blocked_by = sorted({b for i in g.notes for b in deps.get(i, [])} - set(g.notes), key=work.id_order)
            unplanned = [b for b in g.blocked_by if b not in group_of and b not in carried]
            if unplanned:
                for i in g.notes:
                    waiting[i] = f"blocker {', '.join(unplanned)} is not planned in this wave"
                continue
            dep_links = distinct(group_of[b] for b in g.blocked_by if b in group_of)
        # MULTIPLE EDITORS PER FILE (kb/Work PB6985): the family is the placed work it shares a MEMBER with (hold:
        # one step, its overflow when full; sharing members with several, it may fuse them, below). Meeting none, ONE STEP
        # PER FILE is a PREFERENCE (kb/Work PB4396): it joins the first placed group it shares a FILE with that has room
        # within the pack cap (s.join_cap: a file-only join never grows a group past what pack_by_cost would pack),
        # and otherwise runs BESIDE them as a group of its own, never as overflow that waits a wave: different members of
        # one file merge (git's three-way merge; a finisher repairs a real conflict).
        if not family:
            # A GROUP THAT WAITS ON A BLOCKER PLANNED IN THIS WAVE JOINS NO GROUP BY A SHARED FILE: it runs AFTER the
            # blocker (the successor below) unless their claims share a member (the family above, the one case where the
            # combination is one change), so a chain of steps over one file is one wave per step. A group with
            # no blocker joins by file only where that costs nothing.
            needs = {id(resolve(group_of[b])) for i in g.notes for b in (deps or {}).get(i, []) if b in group_of}
            family = [t for t in placed if g.claim.files & t.claim.files and not t.overflow
                      and len(t.notes) + len(g.notes) <= s.join_cap
                      and not needs and id(t) not in pred_of][:1]
        if family:
            # the work it shares with the family is one group, sized by turns (kb/Work PB4396)
            head = family[0]
            if spill := next((t for t in family if t.overflow), None):
                # the family already overflowed: what ranks after its overflow follows it (the rank order holds)
                spill.overflow += [i for i in g.notes if i not in spill.overflow]
                continue
            ancestors = [head]
            while id(ancestors[-1]) in pred_of:
                ancestors.append(pred_of[id(ancestors[-1])])
            followed = {id(p) for p in pred_of.values()}
            chained = [t for t in family[1:] if id(t) in pred_of or id(t) in followed]
            known = {id(t) for t in [*ancestors, *family]}
            if chained or any(id(d) not in known for d in dep_links):
                for i in g.notes:
                    waiting[i] = ("its claim meets groups in different successor chains, or its blockers are in a chain "
                                  "the groups it meets do not follow (" + ", ".join(
                                      f"{t.notes[0]}…" for t in family) + "): a later wave")
                continue
            if sum(len(t.notes) for t in family) + len(g.notes) > s.cap:
                if len(family) == 1:
                    head.overflow += [i for i in g.notes if i not in head.overflow]
                else:
                    for i in g.notes:
                        waiting[i] = ("its claim meets several groups of this wave, which one implementer cannot hold "
                                      f"together (more than {s.cap} notes, clusters.notes_cap; kb/Work PB4396): a later "
                                      "wave")
                continue
            for t in [*family[1:], g]:
                head.absorb(t)
                into[id(t)] = head
                for i in t.notes:
                    group_of[i] = head
                placed = [x for x in placed if x is not t]
                tail.pop(id(t), None)
            for b in head.continues:   # a branch it now continues is its work for every later group
                finisher_of.setdefault(b, head)
            continue
        chains = {chain_of[id(x)] for x in dep_links}
        if len(chains) > 1:
            for i in g.notes:
                waiting[i] = ("its blockers are in different successor chains (" + ", ".join(
                    sorted(tail[c].notes[0] + "…" for c in chains)) + "): a later wave")
            continue
        prev = tail[chains.pop()] if chains else None
        if prev:
            pred_of[id(g)] = prev
            chain_of[id(g)] = chain_of[id(prev)]
        else:
            chain_of[id(g)] = id(g)
        tail[chain_of[id(g)]] = g
        for i in g.notes:
            group_of[i] = g
        for b in g.continues:   # a branch it now continues is its work for every later group
            finisher_of.setdefault(b, g)
        placed.append(g)
    # Letters, successors, models and costs, once every group is decided (an absorbed group takes no letter).
    gen = letters()
    for g in placed:
        if prev := pred_of.get(id(g)):
            base = re.sub(r"\d+$", "", prev.letter)
            g.letter = f"{base}{int(prev.letter[len(base):] or 1) + 1}"
            g.after = prev.letter
            g.link = prev.link + 1
        else:
            g.letter = next(gen)
        if deps:
            g.blocked_by = sorted({b for i in g.notes for b in deps.get(i, [])} - set(g.notes), key=work.id_order)
        g.close_pred(s.drain)   # the group's own clauses, once: what it joined and, under --drain, the DRAIN clause
        g.model, g.why_model = choose_model(g, s.notes, s.rules)
        g.cost = group_cost(g.model, len(g.notes), s.rules)
        for i in g.overflow:
            waiting[i] = overflow_wait(g, s, "")
    s.groups = placed


def distinct(groups: Any) -> list[Group]:
    """The groups in order, each once by identity (a Group is a mutable dataclass: no hash, and two may compare equal)."""
    seen: set[int] = set()
    return [g for g in groups if not (id(g) in seen or seen.add(id(g)))]


def overflow_wait(g: Group, s: PlanState, fate: str) -> str:
    """Why a note of group `g`'s OVERFLOW waits (kb/Work PB4396): it shares a member with the group (hold), and the two
    do not fit one implementer's turns, or the campaign's measured group size; `fate` says what this wave does with `g`
    ('' while it is planned)."""
    n = len(g.notes) + len(g.overflow)
    over = (f"over the {s.group_size[0]} notes a group holds, because {s.group_size[1]}" if s.group_size else
            f"predicted at {predicted_turns(n, s.rules):.0f} turns, over the {turn_budget(s.rules):.0f} one implementer "
            f"holds (clusters.notes_cap: {notes_cap(s.rules)} notes)")
    return (f"one step per member (kb/Work PB4396, PB6985): it shares a member with group {g.letter}, and "
            f"together they are {n} notes, {over}; "
            + (fate or f"the next wave plans it ONTO group {g.letter}'s branch, which lands once, with the chain's "
                       f"last link"))


def plan_budget(s: PlanState) -> dict[str, Any]:
    """THE BUDGET: the placed groups taken in rank order (tier, then finishers first) while the budget, the group cap
    and the chain-link cap allow, each paying for its own landing (kb/Work PB3023); the plan's result."""
    # ONE CHAIN LINK PER WAVE (the owner: "no wave may take hours; one chain link per wave"; kb/Work PB3638):
    # a wave runs until its last link returns, so a chain of three would hold the loop for hours while the enqueue
    # unit and every other campaign waited behind it.
    # A link past `wave.links_per_chain` is not dispatched: its notes wait, and the next wave plans them as the
    # continuation of the branch the earlier link leaves (the partition: continuation_pred), or holds them while it runs.
    # Only a DEPENDENCY chain has links (a blocked_by, on the same files or not): the work of one file family is one
    # group while one implementer holds it, and groups side by side past that (plan_partition, kb/Work PB4396).
    links = s.rules["wave"]["links_per_chain"]
    chosen: list[Group] = []
    skipped: list[Group] = []
    skipped_why: dict[str, str] = {}
    spent = 0.0
    for g in s.groups:
        if g.link >= links:
            # The predecessor's FATE is known here (groups are in placement order, so it was decided first): the reason
            # says what this wave does with it, never that it "runs" a group the budget, the group cap or its own link
            # cap already cut.
            ahead = ("which this wave runs; the next wave plans it from that group's branch"
                     if g.after in {c.letter for c in chosen} else
                     "which this wave does not run either (the group cap, the budget or its own link cap); the next "
                     "wave plans the chain again")
            for i in g.notes:
                s.waiting[i] = (f"one chain link per wave (wave.links_per_chain {links}, kb/Work PB3638): it follows "
                                f"group {g.after} on {g.file or 'the notes it waits on'}, {ahead}")
            continue
        if s.max_groups is not None and len(chosen) >= s.max_groups:
            skipped.append(g)
            skipped_why[g.letter] = "the group cap"
            continue
        if g.after and g.after not in {c.letter for c in chosen}:
            skipped.append(g)
            skipped_why[g.letter] = "its predecessor group is not run"
            continue
        need = g.cost + landing_cost(s.rules)
        if spent + need > s.budget_points + 1e-9:
            skipped.append(g)
            skipped_why[g.letter] = "the budget"
            continue
        chosen.append(g)
        spent += need
    # An overflow's reason says what this wave does with the group it overflows (the rule above): a group
    # this wave does not run leaves its whole file family to the next wave's plan.
    for g in s.groups:
        if g.overflow and all(g is not c for c in chosen):
            for i in g.overflow:
                s.waiting[i] = overflow_wait(g, s, "this wave does not run that group either (the group cap, "
                                                         "the budget or its link cap): the next wave plans the family "
                                                         "again")
    return {"groups": chosen, "skipped": skipped, "skipped_why": skipped_why, "awaiting_landing": s.awaiting, "points": spent,
            "unlanded_without_note": sorted(b for b, ids in s.unlanded.items()
                                            if not ids and b not in {s.rep_by_path[p].branch for p in s.finisher_by_rep}),
            "waiting": s.waiting, "collided": s.collided,
            "drain_not_started": s.not_started}


def plan(notes: dict[str, Note], clusters: list[dict[str, Any]], half_clusters: list[dict[str, Any]],
         reports: list[Report], classify: Callable[[str], str], unlanded: dict[str, list[str]],
         rules: dict[str, Any], budget_points: float, max_groups: int | None = None,
         deps: dict[str, list[str]] | None = None, busy: dict[str, InFlight] | None = None,
         held: dict[str, str] | None = None, drain: bool = False,
         carrier: Callable[[str], str | None] | None = None,
         owned: set[str] | None = None, locked: Mapping[str, str] | None = None,
         review_covers: Callable[[Report], bool] | None = None,
         report_covers: Callable[[Report], bool] | None = None,
         replay: "Callable[[str], Replay | None] | None" = None,
         abandoned: set[str] | None = None, tiers: dict[str, int | None] | None = None,
         answered: Callable[[Report], str | None] | None = None,
         group_size: tuple[int, str] | None = None,
         lane_findings: Iterable[str] = (), foreign: Mapping[str, str] | None = None,
         pack_cap: int | None = None, evidence_held: Mapping[str, str] | None = None,
         integration_carried: Mapping[str, str] | None = None) -> dict[str, Any]:
    """`clusters` and `half_clusters` are fix_clusters.py --json views of the open and the half notes; they also
    define which notes are plannable at all (ready_notes_view admits only work.fixable notes).
    `held`, {note: the dispatch holding it} from held_by_dispatch, applies in BOTH lanes: a held note waits.

    A CAMPAIGN (`--cluster`) passes `deps`, {note: its open blockers}, and clusters that carry the
    owner's `tier` (ranked first; lift_tiers keeps a blocker's cluster from ranking after its
    dependent's) and a `depth` (their place in the blocked_by topology, ranked next). A group whose notes have blockers
    is planned WITH the group that holds them when their claims share a member (hold, kb/Work PB4396: the combination
    answers it), and so is one whose blockers ride on a finished branch it continues; otherwise it runs AFTER that
    group: it joins the tail of that group's DEPENDENCY chain (`after:`), because a successor merges its predecessor's
    branch once that predecessor's result is in (wf_rolling_wave.js `nextEligible`), and each link the landing driver
    reviews CLEAN lands as it comes (a dependency chain spans files, so its links are separate steps). A group
    whose blockers are planned in no group, or in two chains, waits for a later wave (`waiting`).
    A campaign also passes `tiers`, {note: its effective tier} (work.cluster_order's): EVERY group, finisher or
    cluster, is placed in tier order, so the highest tier heads its successor chain, and a wave runs only the first
    `wave.links_per_chain` links of each chain (the owner's ONE); the later links wait for the next wave, planned from
    the branch the earlier link leaves (kb/Work PB3638).
    Both lanes pass `busy`, {in-flight owner: InFlight} from classify_inflight (so a fix-lane group is never planned on
    a member another session's running group holds): a group whose claim
    HOLDS against RUNNING work (hold: a member of its claim matches a member of the work's) waits,
    the hold named, and so does every group that would follow it; a group whose claim shares a member only with FINISHED
    branches is planned ONTO them, their
    continuation (continuation_pred: merge each first, no `after:`; `Group.continues` records them). An
    EMPTY set meets nothing: such a group runs beside everything, named UNPARTITIONED. Within the wave a
    group whose claim shares a MEMBER with a placed group's (hold) is absorbed into it with room (clusters.notes_cap,
    kb/Work PB4396) and is its `overflow` past that; a group sharing only a FILE joins the first such group with room
    within `pack_cap`, the fix lane's pack cap (a preference; the campaign lane passes none and joins within its group size) and otherwise runs beside them (multiple editors per file, kb/Work PB6985). The group's own work never
    collides: a branch its pred already continues (`Group.continues`), or a dispatch of its own notes. Without `deps` and `busy` nothing here changes the fix lane's plan (check 8 of the plan_wave cases holds it
    to a golden).

    `carrier` (branch_carrier) names the DONE branch that contains a branch; `drain` plans the finishers of started
    work only (the module docstring's item 9). `owned` (prune_worktrees.owned over the branch
    survey: the branches IN FLIGHT by their OWN lifecycle, never one IN FLIGHT only because a carrier contains it)
    lets a FINDINGS report's branch with a live owner wait: someone is already answering the findings. A FINDINGS branch that a carrier merely contains is not owned, and gets its finisher with the carrier
    named in its pred (`carrier`). `locked` (prune_worktrees.locked:
    the lock-only half of `owned`) is the branches whose worktree a live agent holds; a finisher unit over one waits
    like a unit a dispatch holds.

    `replay` (branch_replays) says how far OTHER unlanded branches replay a branch's commits, and `abandoned` is the set
    of branches an abandon record names (prune_worktrees.abandon_records: the landing lane's or a kb/Work note's). An
    abandoned branch is never planned from: its reports and its notes are not read. A SPLIT, NOT STARTED or GATE-ENDED
    report whose unlanded branch is fully replayed by branches that outrank it is planned NO finisher: its notes go to
    the finisher of the branch that replays the most of it (the group's notes), or wait while that branch's report is
    not a finisher candidate. A branch only partly replayed keeps its finisher, whose pred names the commits no other
    branch holds (replay_clause). Without `replay` and `abandoned` nothing here changes the plan.

    `review_covers(report)`: its review stamp COVERS its branch's tip (prune_worktrees.stamp_covers over the survey's
    tips, the one coverage rule the branch survey's lifecycle reads). Only a FINDINGS stamp that covers
    the tip makes a review finisher; a stamp at an older head followed by real commits is WAITING FOR REVIEW (those
    commits are unreviewed, and the enqueue unit's diff-only re-review reads them): it is named in
    `waiting`, never a group. Without a survey (`--no-branches`, a fixture) the report's own HEAD stands for the tip.

    `report_covers(report)`: the REPORT covers its branch's tip (prune_worktrees.report_since over the survey's tips,
    the one coverage rule lifecycle() reads). The stale-stamp arm names the action lifecycle() takes:
    WAITING FOR REVIEW (a reviewer reads the commits) only where the report covers the tip; where commits follow the
    report that no report describes, lifecycle() reads the branch IN FLIGHT or a DECISION and no reviewer is
    dispatched for it, so the arm says that instead. Without a survey the report's own HEAD stands for the tip.

    `evidence_held` ({branch: why}, landing_states.held over the survey): the branches the rule of evidence holds
    (DESIGN-landing-pipeline.md section 7.5). Every note of such a branch's unit waits, naming the branch that holds it,
    as a foreign branch's does: no finisher is planned over a held branch.

    `integration_carried` ({branch: the hand integration that carries it}, landing_states.integration_carried over the
    survey, DESIGN-landing-pipeline.md section 6.2): no arm plans from a carried branch (plan_held's one test, before
    them all); each note it holds waits, naming the integration, which answers what the branch owes before it lands."""

    s = PlanState(notes, clusters, half_clusters, reports, classify, unlanded, rules, budget_points, max_groups,
                  deps, busy, held or {}, drain, carrier or (lambda _b: None), owned or set(), locked or {},
                  review_covers or (lambda r: bool(r.review) and r.review.covers(r.head)),
                  report_covers or (lambda _r: True), replay or (lambda _b: None), abandoned or set(), tiers,
                  answered, group_size, frozenset(lane_findings), dict(foreign or {}), pack_cap, dict(evidence_held or {}),
                  dict(integration_carried or {}))
    plan_held(s)
    plan_finishers(s)
    plan_fill(s)
    plan_partition(s)
    return plan_budget(s)


def plan_record(p: dict[str, Any], waiting: Mapping[str, str]) -> dict[str, Any]:
    """The plan as data (`--json-out`): flow_numbers.py reads it, so no reader parses the printed text."""
    return {"planned": [{"letter": g.letter, "notes": list(g.notes)} for g in p["groups"]],
            "skipped": [{"letter": g.letter, "notes": list(g.notes), "reason": p["skipped_why"][g.letter]}
                        for g in p["skipped"]],
            "awaiting_landing": {b: list(ids) for b, ids in p["awaiting_landing"].items()},
            "waiting": dict(waiting)}


#: The weekly points a plannability reading plans with: above any wave's cost, so no group is skipped for its price.
PLANNABLE_POINTS = 100_000


@dataclasses.dataclass(frozen=True)
class Plannable:
    """What a plan says of a campaign's work: the notes of every group it places (`notes`, empty when nothing is
    plannable) and, when it places none, what holds the rest (`why`)."""
    notes: tuple[str, ...]
    why: str

    @property
    def ok(self) -> bool:
        return bool(self.notes)


class PlanUnavailable(RuntimeError):
    """The planner could not read the work (a stale checkout, an unnamed cluster, a failed run): nothing is said of it."""


def plannability(record: Mapping[str, Any]) -> Plannable:
    """THE ONE PREDICATE of plannable work, read from the plan as data (`plan_record`): a plan that places a group
    (planned, or skipped for a cap or a predecessor) has plannable notes; one that places none says what holds them
    (notes awaiting landing on unlanded branches; notes waiting on a collision, a dispatch, a blocker or an examination)."""
    notes = tuple(n for g in (*record["planned"], *record["skipped"]) for n in g["notes"])
    if notes:
        return Plannable(notes, "")
    awaiting = record["awaiting_landing"]
    waiting = record["waiting"]
    parts = []
    if awaiting:
        names = sorted(awaiting)
        parts.append(f"{sum(len(v) for v in awaiting.values())} note(s) await landing on {len(names)} unlanded branch(es) "
                     f"({', '.join(names[:3])}{', ...' if len(names) > 3 else ''})")
    if waiting:
        ids = sorted(waiting, key=work.id_order)
        parts.append(f"{len(ids)} note(s) wait ({'; '.join(f'{i}: {waiting[i][:60]}' for i in ids[:3])}"
                     f"{'; ...' if len(ids) > 3 else ''})")
    return Plannable((), "the plan places no group: " + ("; ".join(parts) or "no note is ready"))


def plannable_cluster(lead: str, coord_dir: pathlib.Path) -> Plannable:
    """`plannability` of a dry-run campaign plan of `lead`, from a plan_wave.py run on this checkout over the caller's
    coordination directory `coord_dir`: the one reading of the in-flight work, the reports and the register. It forks
    git per branch (minutes on a busy tree), so the caller asks only when the answer decides a unit. Raises
    PlanUnavailable when the run yields no plan."""
    with tempfile.TemporaryDirectory(prefix="plannable-") as tmp:
        out = pathlib.Path(tmp) / "plan.json"
        run = subprocess.run([sys.executable, str(pathlib.Path(__file__).resolve()), "--cluster", lead,
                              "--budget-points", str(PLANNABLE_POINTS), "--dry-run", "--json-out", str(out),
                              "--coord", str(coord_dir)],
                             capture_output=True, text=True, encoding="utf-8", errors="replace", cwd=REPO)
        if run.returncode or not out.is_file():
            tail = (run.stdout + run.stderr).strip().splitlines()[-1:] or ["no output"]
            raise PlanUnavailable(f"plan_wave.py --cluster {lead} --dry-run exited {run.returncode}: {tail[0][:200]}")
        return plannability(json.loads(out.read_text(encoding="utf-8")))


def finished_main(path: pathlib.Path) -> int:
    """`--finished REPORT`: the fold's finished report (lane_import.finished) as an exit code, for the rolling wave,
    which has no Python of its own: 0 finished, 1 not (a SPLIT, BLOCKED or NOT STARTED report, a header with no status
    line, a DISCHARGED report whose HEAD is its base or names none), 2 unreadable (missing, or not a fix-lane report
    name: coord.REPORT_NAME)."""
    try:
        rep = parse_report(path)
    except OSError as e:
        print(f"=== REPORT: UNREADABLE {path}: {e} ===")
        return 2
    if rep is None:
        print(f"=== REPORT: UNREADABLE {path}: not a fix-lane report name (w<wave><letter>-PB<lead>-report.md) ===")
        return 2
    done = lane_import.finished(rep)
    print(f"=== REPORT: {'FINISHED' if done else 'NOT FINISHED'} status={rep.status or '(none)'} "
          f"head={rep.head or '(none)'} base={rep.base or '(none)'} ({path.name}) ===")
    return 0 if done else 1


def main(argv: list[str] | None = None) -> int:
    """Plan (and, without --dry-run, render) a wave; the exit code. It owns the lifetime of the temporary directory a dry
    run plans in."""
    with contextlib.ExitStack() as stack:
        return plan_main(argv, stack)


def wave_concurrency(state: "capacity.SlotState") -> tuple[int, str]:
    """The implementers one wave may run at once: the gate pool's cap in force, never fewer than
    one. NOT the cap less the slots held and tickets waiting when the wave is planned: an implementer codes far longer than
    it gates, so the slots held at planning time say nothing about the slots free when its gates arrive (a wave planned at 1 from a busy
    moment would run many groups serially). The cap already bounds the gate
    queue: the slot queue serializes the gates themselves. Returns (workers, why)."""
    return max(1, state.cap), f"the gate pool's cap in force ({state.cap}), at least 1; not reduced by the slots held at planning time"


def plan_main(argv: list[str] | None, stack: contextlib.ExitStack) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--wave", default="next", help="the wave number, or next (default): the allocator's next wave "
                    "number (alloc.py wave: one past the highest seen in the reports, the dispatch ledger and the DEVLOG, "
                    "and past every number handed out)")
    b = ap.add_mutually_exclusive_group()
    b.add_argument("--budget-points", type=float, help="weekly points this wave may spend")
    b.add_argument("--from-budget", action="store_true", help="use budget.py's headroom_pct (at the owner's grant in "
                                                               "force for the running account, read from --coord)")
    ap.add_argument("--scratch", help="where groups.json, the specs and the args go (required without --dry-run)")
    ap.add_argument("--reports", help="the reports directory (default coord.reports_dir(), <coord>/scratch/reports, "
                                      "whatever --scratch is: kb/Work PB2980)")
    ap.add_argument("--stop-file", help="this fleet's own graceful-stop file (default <scratch>/STOP-w<wave>; the loop's "
                    "wave unit passes the supervisor's <scratch>/STOP-loop). Never the owner's global STOP (kb/Work PB2483)")
    ap.add_argument("--clusters-json", help="a fix_clusters.py --json output (open notes) to use instead of running it")
    ap.add_argument("--half-clusters-json", help="the same for --open-status half")
    ap.add_argument("--no-branches", action="store_true", help="skip the UNLANDED-branch scan and treat every "
                    "report branch as landed (fast; for a planning preview only)")
    ap.add_argument("--no-orient", action="store_true", help="render each spec's ORIENTATION as the placeholder instead of "
                    "running orient.py over the group's files (kb/Work PB6357 item 4; a test seam: a real dispatch embeds it)")
    ap.add_argument("--max-groups", type=int)
    ap.add_argument("--authorization", default=("the owner's standing opt-in for running fleets through the Workflow "
                                                "tool (MANDATORY-PRACTICES O4) and the owner's direction of 2026-10-04 "
                                                "to run the fix lane through the orchestrator loop (kb/Work PB1981)"))
    ap.add_argument("--cluster", metavar="LEAD", help="plan a CAMPAIGN wave from the open notes whose `cluster` names "
                    "LEAD (work.py next --cluster), whatever their harm flags, instead of the fix lane's clusters")
    ap.add_argument("--drain", action="store_true", help="the owner's drain: plan only the finishers of STARTED work "
                    "(review findings, and unlanded unfinished branches no DONE branch carries); never a cluster or a "
                    "note no report started (kb/Work PB3150)")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--json-out", metavar="PATH", help="also write the plan as data to PATH: the planned groups, the "
                    "skipped groups with their reason, the notes awaiting landing and every waiting note with its reason")
    ap.add_argument("--allow-stale", action="store_true", help="plan from a checkout BEHIND the commit the loop adopted "
                    "(adopt_main.py); without it the planner refuses and names both shas (kb/Work PB2699)")
    ap.add_argument("--release", metavar="SEL", help="drop the dispatch-ledger entries of an ABORTED dispatch and exit: "
                    "a wave (1040), a group (1040a) or a note id (PB2249); exit 1 when nothing matched")
    ap.add_argument("--finished", metavar="REPORT", help="is this fix-lane report FINISHED (lane_import.finished: DONE, "
                    "DISCHARGED with a HEAD past its base, GATE-PENDING GREEN)? Prints its status, head and base and exits 0 finished, 1 "
                    "not, 2 unreadable: the rolling wave's one test before it reviews a return (kb/Work PB3181)")
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--no-index-regenerate", action="store_true", help="with --cluster: refuse (never regenerate) "
                    "when no member index describes this tree (scripts/arch/member_index.py current)")
    ap.add_argument("--partition-summary", action="store_true", help="print the partition's measurement per day (the "
                    "waves' groups, same-file pairs run side by side, notes held by a collision; kb/Work PB3670) and exit")
    a = ap.parse_args(argv)
    if a.finished:
        return finished_main(pathlib.Path(a.finished))
    if a.partition_summary:
        print("\n".join(partition_summary(coord.coord_dir(a.coord))) or "no partition record yet")
        return 0
    if a.release:
        gone = release_dispatch(coord.coord_dir(a.coord), a.release)
        for g in gone:
            print(f"released w{g.get('wave')}{g.get('letter', '')} ({', '.join(g.get('notes', []))}): "
                  f"{len(g.get('files', []))} files")
        for lane in announce_release(coord.coord_dir(a.coord), gone, a.release):
            print(f"told the {lane} lane that no report will come for the released groups")
        print(f"=== DISPATCH LEDGER: released {len(gone)} entr{'y' if len(gone) == 1 else 'ies'} ({a.release}) ===")
        return 0 if gone else 1
    if a.budget_points is None and not a.from_budget:
        ap.error("one of the arguments --budget-points --from-budget is required")
    if not a.dry_run and not a.scratch:
        ap.error("--scratch is required without --dry-run")
    # THE FLEET PATHS FIRST, before anything is planned, reserved, recorded or written: Git Bash makes the
    # drive-relative `E:COBOL-coordscratch` of an unquoted Windows path, and three wave units wrote their specs into a
    # folder inside the main checkout, reserved 24 codes each and held eight notes in the ledger with nothing in flight.
    # The rules are coord's, the ones make_dispatch_specs.py and check_practices.py read too.
    if refused := [w for w in (a.scratch and coord.scratch_problem(a.scratch),
                               a.stop_file and coord.fleet_stop_problem(a.stop_file),
                               a.reports and coord.absolute_problem(a.reports, "the reports directory")) if w]:
        print("\n".join(f"⛔ {w}" for w in refused))
        return 2
    # A STALE CHECKOUT PLANS FROM A STALE REGISTER AND RUNS A STALE PLANNER (a checkout behind main plans from an old register and
    # runs an older planner than the one main carries). The supervisor fast-forwards the checkout before
    # each unit (adopt_main.py); a planner whose checkout lacks the adopted commit refuses, naming both shas.
    if not a.allow_stale and (stale := adopt_main.require_current(REPO, coord.coord_dir(a.coord))):
        print(f"⛔ {stale}")
        return 2
    if a.cluster and (a.clusters_json or a.half_clusters_json):
        ap.error("--cluster plans from the cluster's own notes; it takes no --clusters-json or --half-clusters-json")
    rules = coord.rules()
    cdir = coord.coord_dir(a.coord)
    if a.from_budget:
        out = subprocess.run([sys.executable, str(HERE / "budget.py"), "--json", "--coord", str(cdir)],
                             capture_output=True, text=True, encoding="utf-8", check=True).stdout
        budget_points = max(0.0, json.loads(out)["headroom_pct"])
    else:
        budget_points = a.budget_points
    notes = load_notes(REPO / "kb" / "Work", harm_weights())
    # A DRY RUN WRITES NOTHING: every file the planning itself makes (the cluster views, the campaign's
    # view, a member index it must regenerate) goes to a temporary directory `stack` removes, never into the
    # coordination directory, which a dry run only reads. A real run records them in `cdir`.
    made = pathlib.Path(stack.enter_context(tempfile.TemporaryDirectory(prefix="plan-wave-dry-"))) if a.dry_run else cdir

    def fix_clusters(status: str, given: str | None, cap: int) -> list[dict[str, Any]]:
        if given:
            return fold_unsited(json.loads(pathlib.Path(given).read_text(encoding="utf-8")), notes)["clusters"]
        return run_fix_clusters(status, made / f"clusters-{status}.json", cap)["clusters"]

    deps, waiting, campaign, tiers, group_size = None, {}, "", {}, None
    pack: int | None = None   # the fix lane's pack cap; the campaign lane builds its own groups
    # THE declared set of a note, one index policy for every plan: THE index of this tree
    declared = declared_sets(REPO, IndexPolicy.of(cdir, regenerate=not a.no_index_regenerate,
                                                        record_dir=made / "member-index" if a.dry_run else None))
    if a.cluster:
        view = work.cluster_order(work.load(), a.cluster)
        if not view["named"]:
            print(f"⛔ no kb/Work note names the cluster {a.cluster!r} in its `cluster:` list")
            return 2
        if not view["notes"]:
            print(f"=== CLUSTER {a.cluster} LANDED: every one of its {view['named']} note(s) is landed or retired ===")
            return 0
        texts = {r["id"]: t.replace("\r\n", "\n")
                 for r in view["notes"] if (t := work.note_text(r["id"], REPO / "kb" / "Work")) is not None}
        tiers = {r["id"]: r["tier"] for r in view["notes"]}   # the effective tiers: the placement order (kb/Work PB3638)
        # A CAMPAIGN WHOSE GROUPS ALWAYS RUN OVER IS SPLIT SMALLER: its recorded pace sets the group size
        cap, why = group_sizes.campaign_cap(cdir, a.cluster, notes_cap(rules))
        group_size = (cap, why) if why else None
        clusters, half_clusters, deps, waiting = campaign_clusters(view, notes, texts, rules, load_fix_clusters(), REPO,
                                                                   declared, cap=cap)
        by_note = declared_by_note(clusters, declared, REPO / "kb" / "Work")
        coord.write_json(made / f"clusters-campaign-{a.cluster}.json",
                         {"cluster": a.cluster, "open": clusters, "half": half_clusters, "deps": deps, "waiting": waiting})
        campaign = f" — CAMPAIGN {a.cluster}"
        a.authorization += (f"; this wave runs the campaign lane for the kb/Work cluster {a.cluster} that the "
                            f"orchestrator was started with (orchestrate.ps1 -Cluster, kb/Work PB2120)")
    else:
        # THE GROUP SIZE OF THE FIX LANE (kb/Work PB6357 item 2, PB6985): the pack cap bounds fix_clusters' clusters and
        # the packing alike, so no group starts past what its implementer finishes (model_rules.json `wave.pack_source`)
        pack, pack_why = measured_params.pack_cap(rules["wave"], measured_params.read(cdir / measured_params.GROUP_FILE),
                                                  notes_cap(rules))
        clusters = fix_clusters("open", a.clusters_json, pack)
        half_clusters = fix_clusters("half", a.half_clusters_json, pack)
        by_note = declare_fix_lane(clusters + half_clusters, declared, REPO / "kb" / "Work")
        # the packing runs below, once the in-flight work is read and the notes that wait have left the population
        # (without_held)
    reports_dir = pathlib.Path(a.reports) if a.reports else coord.reports_dir(a.coord)
    reports = load_reports(reports_dir, cdir)
    if a.no_branches:
        classify, unlanded, carrier, replay, abandoned, answered = (lambda _b: "ABSENT"), {}, None, None, set(), None
    else:
        import prune_worktrees  # noqa: PLC0415  (its git runner, reused)
        local, graph = local_branches()
        classify, unlanded = git_branch_classifier(local, graph), unlanded_branch_notes(local, graph)
        carrier = branch_carrier(reports, classify, graph)
        newest_review = {r.branch: r.review for r in reports if r.branch}   # oldest first: the newest report of a branch wins

        def answered(rep: Report) -> str | None:
            """The branch carrying `rep`'s branch whose own CLEAN review answers its findings."""
            by = carrier(rep.branch or "")
            return by if by and prune_worktrees.answered_by_carrier(rep.review, newest_review.get(by), graph) else None
        abandoned = set(prune_worktrees.abandon_records(
            sorted({r.branch for r in reports if r.branch and classify(r.branch) not in LANDED_CLASSES} | set(unlanded)),
            REPO / "kb" / "Work", cdir))
        replay = branch_replays(reports, classify, unlanded, graph, abandoned)
        notes.update(branch_lead_notes(reports, notes, harm_weights(), prune_worktrees.REPO_GIT))
        add_closed_notes(reports, classify, prune_worktrees.REPO_GIT, graph.is_ancestor)
    items = work.load()
    status_of = {i.get("id"): i.get("status") for i in items}

    def terminal(nid: str) -> bool:
        return status_of.get(nid) in work.TERMINAL_STATUSES

    # THE FILE-SET PARTITION, for EVERY plan: the in-flight work (worktrees, branches, dispatched
    # groups) read once and classified once
    meta: dict[str, dict] = {}
    raw = inflight_file_sets(coord_dir=cdir, terminal=terminal, with_git=not a.no_branches, meta=meta, reports=reports)
    states: dict[str, str] = {}
    owned: set[str] = set()
    locked: dict[str, str] = {}
    foreign: dict[str, str] = {}
    review_covers = report_covers = None
    lane_findings: set[str] = set()
    evidence_held: dict[str, str] = {}
    integration_carried: dict[str, str] = {}
    if not a.no_branches:   # the branch survey's lifecycle state of every branch: THE lifecycle rule (O10), pull
        # requests included (ENQUEUED and BOUNCED are read from them), exactly as the landing lane reads it
        import prune_worktrees  # noqa: PLC0415
        rows = prune_worktrees.live_survey(coord_dir=cdir, reports_dir=reports_dir, terminal=terminal)
        states, owned, locked = survey_states(rows), prune_worktrees.owned(rows), prune_worktrees.locked(rows)
        # ANOTHER ACCOUNT'S BRANCHES: owned (its findings are that account's to answer) and
        # held from every finisher unit, whatever state the survey reads for them
        foreign = prune_worktrees.foreign_rows(rows)
        owned |= set(foreign)
        lane_findings = {r.name for r in rows if prune_worktrees.lane_findings_file(r, cdir)}
        evidence_held = landing_states.held(rows)
        # what a hand integration answers (6.2): a branch another carrier carries keeps the arms that name its carrier
        integration_carried = landing_states.integration_carried(rows)
        coverage = prune_worktrees.Coverage(rows)   # the survey's own coverage rules

        def review_covers(rep: Report) -> bool:
            return coverage.review(rep.review, rep.branch)

        def report_covers(rep: Report) -> bool:
            return coverage.report(rep.head, rep.branch)
    busy = classify_inflight(raw, meta, reports, states, unlanded)
    if not a.no_branches:   # the units each worktree's and branch's actual diff touches in a shared file
        inflight_units(busy, meta, [cluster_claim(c) for c in clusters + half_clusters], prune_worktrees.REPO_GIT, REPO)
    # WHAT WAITS IS DECIDED PER NOTE, BEFORE ANY GROUPING (the owner's rule: a shared FILE never holds work, only a shared
    # MEMBER): a note whose own claim shares a member with
    # active running work leaves the population here, so no group below can carry it, or park a note beside it
    clusters, parked = without_held(clusters, by_note, landing_view(busy, carrier, replay))
    if not a.cluster:   # the fix lane (the campaign lane builds its own groups): pack the notes that wait for nothing
        clusters = pack_by_cost(clusters, pack, rules["wave"]["pack_files_cap"])
        print(f"  group pack cap {pack} notes, {rules['wave']['pack_files_cap']} files: {pack_why}")
    p = plan(notes, clusters, half_clusters, reports, classify, unlanded, rules, budget_points,
             a.max_groups or rules["wave"]["max_groups"], deps=deps, busy=busy,
             held=held_by_dispatch(cdir, reports, terminal, owner_mod.mine(cdir)), drain=a.drain, carrier=carrier,
             owned=owned, locked=locked, review_covers=review_covers, report_covers=report_covers, replay=replay,
             abandoned=abandoned, tiers=tiers, answered=answered, group_size=group_size,
             lane_findings=lane_findings, foreign=foreign, pack_cap=pack, evidence_held=evidence_held,
             integration_carried=integration_carried)
    waiting.update(p["waiting"])
    waiting.update({i: collision_wait(hits) for i, hits in parked.items()})
    p["collided"].update({i: [hit for _, hit in hits] for i, hits in parked.items()})
    if a.drain:
        campaign += " — DRAIN (finishers of started work only)"

    # THE WAVE NUMBER comes from the one allocator (alloc.py `wave`): peeked while the plan is made and
    # reserved once its specs check GREEN, like the codes, so a hand dispatch that took a number through
    # `alloc.py wave` and has no report yet can never be given it again.
    wave = str(alloc.peek("wave", REPO, cdir)) if a.wave == "next" else str(a.wave)
    peek_code = alloc.peek("code", REPO, cdir)
    per = rules["wave"]["codes_per_group"]
    # the standing requirements each group must meet, by the campaigns its notes belong to: they reach its spec (which
    # the branch reviewer reads) and check_practices.py
    group_reqs = group_requirements(p["groups"], {i.get("id"): i.get("cluster") for i in items}, REPO / "kb" / "Work",
                                    [a.cluster] if a.cluster else [])

    def group_json(first: int) -> list[dict[str, Any]]:
        """The groups file's groups, each with its `per` codes from `first` on (group k: first + k·per)."""
        return [as_group_json(g, wave, notes, alloc.render("code", first + k * per, per), group_reqs[k])
                for k, g in enumerate(p["groups"])]

    gjson = group_json(peek_code)   # PEEKED: a plan reserves its codes only once its specs check GREEN

    if a.json_out:
        coord.write_json(pathlib.Path(a.json_out), plan_record(p, waiting))
    print(f"=== WAVE {wave} PLAN{campaign}: {len(p['groups'])} groups, {p['points']:.2f} of "
          f"{budget_points:.2f} weekly points{' (DRY RUN: nothing reserved or written)' if a.dry_run else ''} ===")
    if group_size:
        print(f"  group size {group_size[0]} notes: {group_size[1]}")
    for g, j in zip(p["groups"], gjson):
        print(f"  {j['letter']:>3} {g.model:6} {('after ' + g.after) if g.after else '':9} {g.kind:8} "
              f"{sum(len(notes[i].rows) for i in g.notes):3} rows  {g.cost:.2f} pt  {j['codes']}  {g.file or '-'}")
        print(f"      notes {j['notes']} (lead {j['lead']}); model: {g.why_model}"
              + (f"; blocked by {', '.join(g.blocked_by)} (planned before it)" if g.blocked_by else ""))
        if not g.files:
            print(f"      {unpartitioned(g)}")
    if p["awaiting_landing"]:
        print("  awaiting landing (excluded; an `enqueue` unit first): " + "; ".join(
            f"{b}: {', '.join(ids)}" for b, ids in sorted(p["awaiting_landing"].items())))
    if waiting:
        print("  waiting (a later wave): " + "; ".join(f"{i}: {why}" for i, why in waiting.items()))
    if examined := examine_line(waiting):
        print(examined)
    if p["unlanded_without_note"]:
        print("  UNLANDED branches naming no open note or FINDINGS lead (judgment): "
              + ", ".join(p["unlanded_without_note"]))
    if p["drain_not_started"]:
        print(f"  DRAIN: {len(p['drain_not_started'])} open note(s) no report started wait for the drain to lift")
    print(f"  next {len(p['skipped'])} candidates skipped (budget, cap or predecessor): " +
          ", ".join(f"{g.letter}({'+'.join(g.notes[:2])}{'…' if len(g.notes) > 2 else ''})" for g in p["skipped"][:8]))
    if a.dry_run or not p["groups"]:
        return 0

    scratch = pathlib.Path(a.scratch)
    scratch.mkdir(parents=True, exist_ok=True)
    head = git.run("rev-parse", "--short", "origin/main", cwd=REPO, check=False).stdout.strip()
    gfile = scratch / "groups.json"
    stop_file = pathlib.Path(a.stop_file) if a.stop_file else coord.fleet_stop(scratch, f"w{wave}")

    def render(gjson: list[dict[str, Any]], *flags: str) -> int:
        """Write groups.json and run make_dispatch_specs.py on it (it renders the specs, runs check_practices.py and,
        unless `--no-record`, records the groups in the dispatch ledger when GREEN: record_dispatch, the one writer)."""
        gfile.write_text(json.dumps({"wave": wave, "scratch": str(scratch), "base": f"{head} (origin/main when planned)",
                                     "stop_file": str(stop_file),
                                     # the dispatching account: the spec tells the implementer to write
                                     # it into its report, and the ledger records it as the wave's lane
                                     "account": owner_mod.mine(cdir), "groups": gjson},
                                    indent=1, ensure_ascii=False) + "\n",
                         encoding="utf-8", newline="\n")
        sys.stdout.flush()   # the plan table above prints before the renderer's own lines, redirected or not
        return subprocess.call([sys.executable, str(MAKE_SPECS), str(gfile), *flags, *(["--no-orient"] if a.no_orient else []),
                                *(["--coord", a.coord] if a.coord else [])], cwd=REPO)

    # A PLAN THAT DOES NOT END GREEN CHANGES NO SHARED STATE: render and check on the PEEKED codes,
    # recording nothing; only then reserve the codes, render again with them and record. A RED check reserves no code
    # and holds no note in the ledger (a wave entry never expires: its notes waited for a hand `--release`).
    # The gate pool is read HERE, before anything is reserved or recorded: a malformed slot settings file raises, and a
    # raise after the reservations would strand the wave number, the codes and the held notes.
    workers, why_workers = wave_concurrency(capacity.GateSlots.for_repo(REPO).state())
    if rc := render(gjson, "--no-record", "--no-orient"):   # the peek pass only checks; the recording render embeds the orientation
        print("make_dispatch_specs.py + check_practices.py: RED (no code reserved, nothing recorded in the dispatch "
              "ledger, no wf-args file; fix the cause and plan again)")
        return rc
    if a.wave == "next":
        got, _ = alloc.allocate("wave", 1, REPO, cdir)
        if str(got) != wave:
            print(f"  wave number moved while the specs were checked (another allocation): reserved {got}")
            wave = str(got)
            if not a.stop_file:
                stop_file = coord.fleet_stop(scratch, f"w{wave}")
    first, _ = alloc.allocate("code", per * len(p["groups"]), REPO, cdir)
    if first != peek_code:
        print(f"  codes moved while the specs were checked (another allocation): reserved from "
              f"{alloc.render('code', first, per * len(p['groups']))}")
    gjson = group_json(first)
    rc = render(gjson)
    print(f"make_dispatch_specs.py + check_practices.py: {'GREEN' if rc == 0 else 'RED'}")
    if rc:
        return rc
    print(f"  concurrency {workers}: {why_workers}")
    args = {"scratch": str(scratch), "wave": wave, "stop_file": str(stop_file), "global_stop": str(coord.global_stop(a.coord)),
            "concurrency": workers,
            "authorization": a.authorization,
            "groups": [{k: j[k] for k in ("letter", "lead", "notes", "codes", "model", "after") if k in j}
                       for j in gjson]}
    afile = scratch / f"wf-args-w{wave}.json"
    afile.write_text(json.dumps(args, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    record_partition(cdir, partition_record(wave, p["groups"], waiting, p["collided"], time.time()))
    print(f"wrote {gfile} and {afile}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
