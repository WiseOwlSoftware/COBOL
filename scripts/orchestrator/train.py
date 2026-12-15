#!/usr/bin/env python3
"""train.py — THE TRAIN: N READY branches merged into ONE train branch, gated ONCE, reviewed once, landed
once, with ONE DEVLOG entry (bundle a dozen or so fixes into one
build/test/verify pass; docs/rearchitecture/DESIGN-orchestrator-loop.md section 17).

    python scripts/orchestrator/train.py plan [--n N]                    # the READY branches, the train they make, who waits
    python scripts/orchestrator/train.py build [--n N] [--worktree DIR]  # the train branch + its report, from origin/main
    python scripts/orchestrator/train.py release <train id>              # the gate was GREEN at the train's tip: publish its DONE report
    python scripts/orchestrator/train.py bisect <train id> [--green|--red]   # the next subset to gate, or the red branch
    python scripts/orchestrator/train.py record <train id> --outcome green|red [--bisect-gates K] [--tokens T]
    python scripts/orchestrator/train.py waiting [--except BRANCH]       # the READY branches waiting for a train

THE LOOP RUNS ALL OF IT: `train_lane.py`, stepped by every landing-lane tick, plans, builds, gates,
releases, records and bisects with these functions, no operator step and no agent turn. The verbs above are the same
functions by hand (a train the operator builds is carried like the lane's: `live_trains`).

WHY. An implementer's whole-population gate (~12 minutes, ~29.5 k Conformance and ~43 k Unit cases), its review, its
merge-queue run, its DEVLOG entry and its ledger publish are PER-LANDING costs that do not scale with the size of the fix
(sixteen single-mechanism groups would each pay all of them). So an implementer runs only its targeted
tests and the cheap audits and reports `READY` (reports.Report.ready: its branch is complete, its goldens pass, its
READY stamp, `ready.py stamp`, proves the gate's audits and the preflight GREEN at its HEAD, and the whole population
has NOT run). This script collects the READY branches into a train; a READY report with no stamp at its HEAD waits for
the train lane to stamp it (`unstamped_branches`, train_lane.ensure_stamps).

THE TRAIN. `plan` reads every fix-lane report; the newest of each branch that is READY, whose HEAD is the branch tip
(an agent resumed after its report describes no commit), whose tip is not yet on main and which no live train carries
(`live_trains`: a train whose report, pending or released, names it and whose branch exists unlanded), is a READY branch
when THIS account owns it (owner.py: each account trains, reviews and lands its own branches; another
account's READY branch, or one whose owner cannot be read, is refused with the reason). A train is ONE account's
branches: `build` refuses members of two owners, and its report carries their `**account:**` field. The train is
the first N of them (oldest report first), whatever files they share: git merges independent edits to one file, and
`build`'s merge is the one test of a real overlap (a merge handles
multiple independent changes to the same file; only an overlap needs work). One past N waits for
the next train. N is `measured_params.train_n`: 20 to start, then moved by the measured trains
(landing_measure.py `train`).

THE MEMBERS, BY THE MERGE (DESIGN-landing-pipeline.md section 7.2). `select` merges each READY branch in memory (`git
merge-tree`, no worktree) onto the base and the members already chosen: clean, a member; conflicting with the base, stale
(its report turns SPLIT under `## Train merge CONFLICT`, reports.MERGE_CONFLICT: it is TURNED BACK, and the lane's
finisher job merges main); conflicting only with a chosen member, it stays READY and waits for that member.

THE BUILD. `build` makes the train branch `train-<id>` and its worktree from the base `select` merged onto, merges each
member at its selected tip with a merge commit (never a rebase: the members' history stays); a merge that conflicts there
is TrainError CONFLICT (the base moved) and nothing is dropped. A train already built is adopted, and a half-built one
removed and built again (`adopt`): the build is an ensure. Every train function raises TrainError, never SystemExit.
It writes the train's report as `w<wave>t<k>-<lead>-report.md.pending` in coord.reports_dir() (no reader of
reports sees a `.pending` file: the DONE report the review and landing lanes act on must not exist before the gate
measured the train), naming every member. The train lane gates the train's worktree ONCE; on
GREEN, `release <train id>` checks the gate record covers the train's tip (`enqueue.tested_locally`, the record the landing
reads) and renames the file to `...-report.md` with the evidence line, DONE: the existing review lane then reviews the ONE
train branch and the landing lane lands it through `enqueue.py land`. A RED train is never released (it is bisected);
a bisection's subset (`build --members`) is released only when its own gate is GREEN, so nothing reviews or lands a
subset beside the bisection. The members' `DEVLOG/pending-*.md` entries fold into the train's one entry at
the stamp (devlog.py stamp).

THE AUDITS FIRST (DESIGN-orchestrator-loop.md section 17.7). Before the report is written, `build` runs the
gate's audits alone on the merged train (`gate_audits`: the train tree's own `scripts/gate.py --audits-only`). An audit red
names its path, so it is attributed for free (`audit_offenders`): each member whose changed path a red audit's finding spells
drops to the next train with the audit and the line (`mark_red`: its report turns SPLIT, so no plan retakes it), the train is rebuilt from its base without it, and the audits run
again; a red no member's path explains, and a red self-test (gate_audits.TEST_RUNS: its lines name the test and its
changed inputs, never the change that broke it), is left to the gate and its bisection. `release` writes the gated tip as the report's
HEAD and lists the commits made on the train after its build (`**built:**` is the build's head).

THE GATE RED. A red train is located by `locate` (DESIGN-landing-pipeline.md section 4; the train lane runs what it asks):
probes of the gate's failed checks at the base (a check failing there is MAIN RED; one the base does not have, ABSENT,
is the members'), with each member alone, then on prefixes of the merge; only a red no probe reproduces is searched with
whole-population gates, the base's own (none when the base has no check of the red) and then
halves (`bisect_next`: the first half gated as its own train, `build --members`; GREEN means the red is in the second
half, RED means the first). Each named branch drops to the next train (`mark_red`: its report turns SPLIT with the
evidence, TURNED BACK, so the lane's finisher job takes it, and it is no READY branch until the lane writes READY at a
new tip) while
the rest are gated as the remainder train. A red train's or subset's report is shelved (`shelve`: `.pending` becomes
`.red`, which no reader reads and no live train counts). `record` writes the train and its gates into landing_measure's
train file, the figures N is moved by.

THE LANDING REFUSED. A released train that `enqueue.py land` refuses exit 6 (a landing check its gate did not run, or NO
ENTRY) is STOPPED like any other branch (DESIGN-landing-pipeline.md section 7.4): its report, its members' reports, its
gate record and its review stay as they are, and the review lane's refusal finisher fixes the TRAIN's branch from the
refusing check's own lines (review_lane.py). Its commits are gated and reviewed, and the landing lane lands the train.
Only a PARK dissolves it (`park_released`): when that finisher's recovery is exhausted, the members first: a train
with commits of its OWN (`own_commits`: made on it after its build, a finisher's fix or a DEVLOG stamp, on no member and
not on main) turns back each member that takes some (`parked_takers`: its report SPLIT under `## Train PARKED`, which
names the train's branch, its head and the commits, so the lane's finisher job brings them into the member); then the
released report is shelved (`.red`, a `## Parked` section), so the train carries nothing, and the planner offers each
member not turned back, at the tip the train merged, to the next train. The train's branch is deleted only once no
member's report takes its commits (DESIGN-landing-pipeline.md section 7.4, SHELVED). A member whose tip differs from the
tip a live train merged is never carried by it (`live_trains`): its newer READY report rides the next train.

THE SOLO REFUSAL. `enqueue.py land <branch>` refuses a branch that is no train while READY branches (not inside it) wait
(`solo_refusal`; the owner exempts one with `--solo "<reason>"`): a fix that lands alone pays a whole gate, review and
queue run beside branches that could share them.
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import pathlib
import re
import subprocess
import sys
from typing import Any, Callable, Iterable, Mapping, Sequence

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.append(str(HERE.parent))  # scripts/, for standard_streams
import coord  # noqa: E402
import devlog  # noqa: E402  (scripts/: a numbered entry's name, the mark of a DEVLOG stamp)
import landing_states  # noqa: E402  (the one reader of carriage: `possible_partners`)
import measured_params  # noqa: E402
import owner as owner_mod  # noqa: E402  (THE owning account of a branch)
import reports as reports_mod  # noqa: E402
from reports import TRAIN_FIELD, Report, report_order, same_commit, train_members  # noqa: E402  (a train report's fields)
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import git  # noqa: E402  (the one door to git)
from gate_audits import AUDITS_VERDICT, TEST_RUNS  # noqa: E402  (scripts/: the audits-only run's verdict line and the audits whose red names no cause)
from probe import ABSENT, FAIL, PASS, UNOBSERVED  # noqa: E402,F401  (scripts/: a probe's answers, the lane's too)

REPO = coord.REPO
TRAIN_PREFIX = "train-"
SOLO_EXEMPT = "--solo"
#: A built train's report waits under this suffix until its gate is GREEN (`release`): reports' readers glob `*-report.md`.
PENDING = ".pending"
#: A RED train's (or a bisection subset's) report is shelved under this suffix (`shelve`): no reader reads it, and the
#: train it names carries nothing (`live_trains`).
SHELVED = ".red"
TRAIN_BRANCH = re.compile(r"\*\*branch:\*\* `([^`]+)`")
#: The section a parked released train carries in its shelved report (`park_released`).
PARKED_SECTION = "## Parked"
GATE_PLACEHOLDER = ("NOT GATED YET: gate the train's worktree ONCE (`pwsh scripts/build-local.ps1 -Priority BelowNormal`), then "
                    "`python scripts/orchestrator/train.py release <train id>` publishes this report as DONE when the gate is GREEN.")


class TrainError(Exception):
    """THE ERROR OF A TRAIN FUNCTION (DESIGN-landing-pipeline.md section 7.3): a typed refusal the train lane journals as a
    `fault` and a verb's `main` turns into an exit code. Nothing below `main` raises SystemExit, which would escape the
    lane's tick (the self-test `no_exit_in_library`)."""
    MISSING = "MISSING"            # the report, worktree or branch the call names does not exist
    MALFORMED = "MALFORMED"        # it exists but is not what the call reads (no train report, no placeholder)
    NOT_GREEN = "NOT_GREEN"        # no GREEN gate record covers the train's tip
    MIXED_OWNERS = "MIXED_OWNERS"  # a train of two accounts' branches
    CONFLICT = "CONFLICT"          # a merge `select` proved clean conflicts at the build (the base moved)
    NOT_READY = "NOT_READY"        # a member report that does not say READY, or a member that is no READY branch
    GIT = "GIT"                    # git refused a worktree or branch operation the build needs
    KINDS = (MISSING, MALFORMED, NOT_GREEN, MIXED_OWNERS, CONFLICT, NOT_READY, GIT)

    def __init__(self, kind: str, text: str):
        if kind not in self.KINDS:
            raise ValueError(f"{kind!r} is not a TrainError kind")
        super().__init__(f"{kind}: {text}")
        self.kind = kind


@dataclasses.dataclass(frozen=True)
class Ready:
    """A READY branch: its report, the branch tip its report describes, and its owning account lane (owner.py: a train
    is built of one account's branches, and takes their owner)."""
    branch: str
    report: Report
    tip: str
    owner: str

    @property
    def lead(self) -> str:
        return self.report.lead


def newest_by_branch(reports: Sequence[Report]) -> dict[str, Report]:
    """{branch: its newest report} (report_order, the one order of reports), a report with no branch left out."""
    out: dict[str, Report] = {}
    for r in sorted(reports, key=report_order):
        if r.branch:
            out[r.branch] = r
    return out


#: Why a READY report with no stamp at its HEAD is no READY branch yet (`ready_branches`' second value).
UNSTAMPED = "READY with no ready-check at its HEAD: the train lane stamps it (ready.py stamp), then a train carries it"


def ready_branches(reports: Sequence[Report], tip_of: Callable[[str], str | None], landed: Callable[[str], bool],
                   carried: Mapping[str, str] | None = None, *,
                   accounts: owner_mod.Accounts) -> tuple[list[Ready], dict[str, str]]:
    """-> (the READY branches, oldest report first; {branch: why a READY report is no READY branch}). A branch is READY
    when its newest report is (`Report.ready`: it says READY and its READY stamp is at its HEAD), this account owns it
    (`accounts`, owner.Accounts: never another account's branch, and never one whose owner cannot be read), the branch
    exists, its tip is the report's HEAD and is not on main, and no live train carries it (`carried`: {member: train id},
    `live_trains`). A READY report of another account, with no readable owner, whose branch moved on (a resumed agent),
    that a train carries or that has no stamp at its HEAD (UNSTAMPED, `unstamped_branches`) is listed in the second value
    with its reason, never silently dropped; one whose work landed is not waiting."""
    ready, unstamped, refused = _readiness(reports, tip_of, landed, carried, accounts)
    return ready, {**refused, **{u.branch: UNSTAMPED for u in unstamped}}


def unstamped_branches(reports: Sequence[Report], tip_of: Callable[[str], str | None], landed: Callable[[str], bool],
                       carried: Mapping[str, str] | None = None, *, accounts: owner_mod.Accounts) -> list[Ready]:
    """The branches READY in all but the stamp, oldest report first: every rule of `ready_branches` holds, and the newest
    report says READY with no READY stamp at its HEAD (`Report.unstamped`). The train lane stamps each one
    (train_lane.ensure_stamps); a GREEN stamp makes it a READY branch, a red one turns its report SPLIT."""
    return _readiness(reports, tip_of, landed, carried, accounts)[1]


def _readiness(reports: Sequence[Report], tip_of: Callable[[str], str | None], landed: Callable[[str], bool],
               carried: Mapping[str, str] | None,
               accounts: owner_mod.Accounts) -> tuple[list[Ready], list[Ready], dict[str, str]]:
    """The one reading of `ready_branches` and `unstamped_branches`: (stamped, unstamped, refused)."""
    ready: list[Ready] = []
    unstamped: list[Ready] = []
    refused: dict[str, str] = {}
    for branch, rep in newest_by_branch(reports).items():
        if not (rep.ready or rep.unstamped):
            continue
        if foreign := accounts.foreign(rep):
            refused[branch] = f"{foreign[0]}: {foreign[1]}"
            continue
        if carried and branch in carried:
            refused[branch] = f"carried by train {carried[branch]}: it lands with that train"
            continue
        tip = tip_of(branch)
        if tip is None:
            refused[branch] = "the branch does not exist"
        elif landed(branch):
            continue    # on main already: the train that carried it landed
        elif not rep.head or not same_commit(rep.head, tip):
            refused[branch] = f"the report's HEAD {(rep.head or 'none')[:12]} is not the branch tip {tip[:12]}: it describes no commit of it"
        else:
            (ready if rep.ready else unstamped).append(Ready(branch, rep, tip, accounts.mine))
    return (sorted(ready, key=lambda r: report_order(r.report)), sorted(unstamped, key=lambda r: report_order(r.report)),
            refused)


@dataclasses.dataclass(frozen=True)
class Selection:
    """What `select` decided for each READY branch (DESIGN-landing-pipeline.md section 7.2, membership by the merge): the
    members (`chosen`, in merge order), the branches stale against the base (`stale`: {branch: the conflict}; their
    reports turn SPLIT under reports.MERGE_CONFLICT), the branches that conflict only with a chosen member (`waits`:
    {branch: that member}; they stay READY and are offered again when it lands or leaves), and the branches past the
    train size (`over`)."""
    base: str
    chosen: tuple[Ready, ...]
    stale: Mapping[str, str]
    waits: Mapping[str, str]
    over: Mapping[str, str]


#: (ours, theirs) -> (clean, the merge commit's id when clean, else the conflict's first lines): `merge_in_memory`.
Merge = Callable[[str, str], tuple[bool, str]]


def select(ready: Sequence[Ready], n: int, base: str, merge: Merge) -> Selection:
    """THE MEMBERSHIP OF A TRAIN, decided by the merge before the train exists (section 7.2): each READY branch, oldest
    first, is merged in memory (`merge`, `git merge-tree`: no worktree, no train id) onto the base and the members already
    chosen. Clean: a member. Conflicting with the base alone: stale against main (TURNED BACK: the lane's finisher job
    merges main). Clean on the base but conflicting with the chosen: it waits for the first chosen member whose own merge
    it conflicts with. A shared file holds nobody: only a merge that really conflicts does. When nobody is chosen, no
    train is planned."""
    chosen: list[Ready] = []
    alone: dict[str, str] = {}     # member -> base merged with that member alone
    stale: dict[str, str] = {}
    waits: dict[str, str] = {}
    over: dict[str, str] = {}
    cur = base
    for r in ready:
        if len(chosen) >= n:
            over[r.branch] = f"past the train size {n}: the next train"
            continue
        ok, own = merge(base, r.tip)
        if not ok:
            stale[r.branch] = own
            continue
        ok, merged = merge(cur, r.tip)
        if ok:
            chosen.append(r)
            alone[r.branch] = own
            cur = merged
            continue
        waits[r.branch] = next((m.branch for m in chosen if not merge(alone[m.branch], r.tip)[0]),
                               chosen[-1].branch if chosen else "")
    return Selection(base, tuple(chosen), stale, waits, over)


def merge_in_memory(ours: str, theirs: str, repo: pathlib.Path | None = None) -> tuple[bool, str]:
    """`Merge` by git alone: `git merge-tree --write-tree` of the two commits, and on a clean merge a commit of its tree
    with both parents (`git commit-tree`, an object no ref names) so the next member merges onto it. -> (clean, that
    commit) or (False, the conflicted paths)."""
    rc, out = said(git.run("merge-tree", "--write-tree", "--name-only", "--no-messages", ours, theirs,
                           cwd=repo or REPO, check=False))
    if rc == 1:
        paths = [ln for ln in out.splitlines()[1:] if ln.strip()]
        return False, "its merge conflicts in " + (", ".join(paths[:5]) + (" ..." if len(paths) > 5 else "") or "no named path")
    if rc != 0:
        raise TrainError(TrainError.GIT, f"git merge-tree {ours[:12]} {theirs[:12]}: {out[:300]}")
    tree = out.splitlines()[0].strip()
    rc, commit = said(git.run("commit-tree", tree, "-p", ours, "-p", theirs, "-m", "train.select: in-memory merge",
                              cwd=repo or REPO, check=False))
    if rc:
        raise TrainError(TrainError.GIT, f"git commit-tree {tree[:12]}: {commit[:300]}")
    return True, commit.strip()


def resolve_members(branches: Sequence[tuple[str, str]], reports: Sequence[Report], account: str,
                    tip_of_: Callable[[str], str | None]) -> list[Ready]:
    """The READY branches a planned train names ((branch, the tip `select` merged)), resolved again at its build: each
    whose newest report still says READY at that tip. TrainError NOT_READY naming every one that does not (it moved on,
    or its report changed): a planned train is built of exactly what `select` proved, or not at all."""
    newest = newest_by_branch(reports)
    out: list[Ready] = []
    bad: list[str] = []
    for branch, tip in branches:
        rep, now = newest.get(branch), tip_of_(branch)
        if rep is None or not rep.ready or now is None or not same_commit(now, tip) or not same_commit(rep.head or "", tip):
            bad.append(f"{branch} (planned at {tip[:12]}, now {(now or 'gone')[:12]}, its report "
                       f"{rep.status if rep else 'missing'})")
        else:
            out.append(Ready(branch, rep, tip, account))
    if bad:
        raise TrainError(TrainError.NOT_READY, "no longer READY at the tip the train was planned with: " + "; ".join(bad))
    return out


#: The trees whose change is documents and the register alone: a branch whose diff stays inside them carries no code risk
#: and rides a batch (`train_due`).
DOCS_ONLY_TREES = ("kb/", "DEVLOG/", "docs/")


def docs_only(paths: Sequence[str]) -> bool:
    """True when `paths` (a branch's changed files) is not empty and every one lies in a `DOCS_ONLY_TREES` tree."""
    return bool(paths) and all(p.startswith(DOCS_ONLY_TREES) for p in paths)


def branch_docs_only(ready: Ready) -> bool:
    """Whether the READY branch's diff against origin/main is docs and kb only (`docs_only`)."""
    return docs_only(_changed_since("origin/main", ready.tip))


def possible_partners(rows: Sequence[Mapping[str, Any]], ready: Iterable[str], stamping: Iterable[str], tip: str,
                      account: str, shares: Callable[[str, str], bool]) -> list[str]:
    """THE BRANCHES THAT COULD STILL JOIN A LONE READY BRANCH'S TRAIN, the ones `train_due` waits for, from the rows of
    the landing tick's survey (land_lane.survey_path): the name of each row, in the survey's order, that
      1. the lane's `account` owns (its `owner`: never another account's, never one whose owner cannot be read);
      2. reads IN FLIGHT by its own work, carried by nothing (landing_states.carried: a branch contained in another one
         or replayed by it lands through that branch and cannot turn READY by itself), or is one of `stamping`: a READY
         branch whose stamp the lane still owes or is running (train_lane.stamps_owed), which its GREEN stamp makes a
         READY branch;
      3. holds no READY report stamped at its HEAD (`ready`: the lone branch itself, a READY branch `select` left out as
         stale or waiting on a chosen member, and a member a live train carries are no partners);
      4. shares no unlanded commit with the lone branch at `tip` (`shares(tip, its tip)` is False: the merge base of the
         two is on main). A branch that shares unlanded work with it is built on it, or it on that branch, and lands
         after it or through it, never beside it.
    `shares` is asked only of the rows the first three admit."""
    held, owed, carried = set(ready), set(stamping), landing_states.carried(rows)
    return [str(r["name"]) for r in rows
            if r.get("owner") == account
            and ((r.get("state") == "IN FLIGHT" and r.get("name") not in carried) or r.get("name") in owed)
            and r.get("name") not in held and not shares(tip, str(r.get("tip") or ""))]


def train_due(ready: Sequence[Ready], n: int, oldest_min: float, rules: Mapping[str, Any],
              is_docs_only: Callable[[Ready], bool], partners: Sequence[str] | None) -> str | None:
    """THE ONE RULE OF WHEN A TRAIN IS BUILT -> why it is due now, or None (it waits). Every train costs one whole-population
    gate however many branches it carries, so a train is built when it pays for that gate:
      * `n` READY branches (the measured train size) fill it;
      * two or more READY branches form a train, docs-only branches among them: they ride one landing with the rest;
      * ONE READY branch waits only while a branch of its account could join its train (`partners`, `possible_partners`).
        With none it goes at once: waiting buys nothing. With some it goes once it has waited `train.lone_wait_min`
        (`train.docs_lone_wait_min` when its diff is docs and kb only: it carries no code risk and has more to gain from a
        batch), so a lone branch never waits forever. `partners` None (the survey was not read) is the bound alone: an
        unknown never shortens the wait and never lengthens it."""
    if len(ready) >= n:
        return f"{len(ready)} READY branch(es) fill N={n}"
    if len(ready) >= 2:
        return f"{len(ready)} READY branches form a train"
    if not ready:
        return None
    if partners is not None and not partners:
        return f"the one READY branch has waited {oldest_min:.0f} min and no branch of its account could join its train"
    docs = is_docs_only(ready[0])
    bound = float(rules["docs_lone_wait_min" if docs else "lone_wait_min"])
    if oldest_min >= bound:
        return f"the one READY branch has waited {oldest_min:.0f} min ({'docs-only, train.docs_lone_wait_min' if docs else 'train.lone_wait_min'} {bound:.0f})"
    return None


def bisect_next(state: dict, green: bool | None) -> dict:
    """The bisection of a red train over its members, one gate at a time (`state`: {"members": [...], "lo": i, "hi": j,
    "confirmed": bool}, members[lo:hi] holding the red; a fresh one is lo=0, hi=len). `green` is the result of the gate
    `bisect_next` asked for last (None on the first call). Returns the new state with `ask`: the members to gate next,
    `red`: the ONE branch the search ended on, or `unreproduced`: True, a red no gate of the search reproduced. GREEN
    first half: the red is in the second half; RED: in the first (the second half stays in the train and is re-gated with
    it). About log2(N) gates for one red branch.

    `confirmed` says whether a gate of exactly members[lo:hi] was red (absent: True, the train's own red gate). A RED half
    is confirmed; the half a GREEN one leaves is red only by ELIMINATION, never gated alone. A member is named only from a
    confirmed range: one left by elimination is gated alone first, and GREEN there ends the search `unreproduced`, naming
    nobody (a red every subset passed is no member's)."""
    members, lo, hi = state["members"], state["lo"], state["hi"]
    confirmed = state.get("confirmed", True)
    if not 0 <= lo < hi <= len(members):
        raise ValueError(f"the range [{lo}, {hi}) is not inside the {len(members)} members")
    if green is not None:
        if hi - lo == 1:                       # the gate of the one member elimination left, alone
            if green:
                return {"members": members, "lo": lo, "hi": hi, "confirmed": False, "unreproduced": True}
            confirmed = True
        else:
            mid = lo + (hi - lo + 1) // 2
            lo, hi, confirmed = (mid, hi, False) if green else (lo, mid, True)
    out = {"members": members, "lo": lo, "hi": hi, "confirmed": confirmed}
    if hi - lo == 1:
        return {**out, "red": members[lo]} if confirmed else {**out, "ask": [members[lo]]}
    return {**out, "ask": members[lo:lo + (hi - lo + 1) // 2]}


#: A probe's answer for one check (scripts/probe.py), as the search reads it. PASS, FAIL and ABSENT are observations.
#: ABSENT says the probed tree does not have the check (its gate has no audit of that name, no file stands at that
#: self-test's path or its runner discovers none there, its assembly has no case of that test method), so the check is
#: not red on that tree (NOT_RED, as a PASS is): at the base it is not main's and is left to the members, with no
#: whole-population control asked for it; with a member or a prefix of the merge, that tree does not fail it. UNOBSERVED
#: and NOT RUN answer nothing and are taken again once (PROBE_TRIES), and a check no probe could observe goes to the
#: whole-population control. MAIN RED reads its probes of a newer main the same way (`observed`,
#: train_lane.main_red_stands): a check NOT_RED there leaves the record, and one no probe there could observe stays.
NOT_RED = (PASS, ABSENT)
PROBE_TRIES = 2
#: The probe targets: the base alone, the base with one member merged, the base with a prefix of the members merged.
BASE, MEMBER, PREFIX = "base", "member", "prefix"


def observed(probes: Sequence[Mapping[str, Any]], target: str, members: Sequence[str],
             checks: Sequence[str]) -> tuple[dict[str, str], list[str], list[str]]:
    """What the probes of (`target`, `members`) observed of `checks` -> ({check: PASS|FAIL|ABSENT}, the checks to probe
    (again), the checks PROBE_TRIES probes could not observe)."""
    seen: dict[str, str] = {}
    tries: dict[str, int] = {}
    for p in probes:
        if p.get("target") != target or list(p.get("members") or []) != list(members):
            continue
        for c, a in (p.get("answers") or {}).items():
            if a == FAIL or a in NOT_RED:
                seen[c] = a
            else:
                tries[c] = tries.get(c, 0) + 1
    left = [c for c in checks if c not in seen]
    return seen, [c for c in left if tries.get(c, 0) < PROBE_TRIES], [c for c in left if tries.get(c, 0) >= PROBE_TRIES]


def locate(failed: Sequence[str], members: Sequence[str], probes: Sequence[Mapping[str, Any]],
           control: Mapping[str, Any] | None = None,
           offenders: Mapping[str, tuple[str, str]] | None = None) -> dict[str, Any]:
    """THE SEARCH OF A RED TRAIN (DESIGN-landing-pipeline.md section 4). Pure: the lane runs what it asks and journals each
    answer. `failed`: the checks of the train's red gate (F); `members`: in merge order; `probes`: every probe so far,
    each {target, members, answers: {check: PASS|FAIL|ABSENT|UNOBSERVED|NOT RUN}}; `control`: the base's
    whole-population gate once read ({class: GREEN or RED, failed: the probe-spelled checks it failed}; a HUNG control
    is a sample the lane gates again, never an answer); `offenders`: {member: (path, line)}, each member a finding line
    of the red gate names a changed path of (`path_offenders`, step 0): they are named at once, with no probe and no
    gate. A red that names no check (a host lost twice, RED — UNJUDGED TWICE) has nothing a probe can ask, so its
    search starts at step 4.
    -> the next thing to do:
      {"probe": {"target", "members", "checks"}}  a probe of the base (step 1), one member (2) or a prefix of the merge (3);
      {"control": True}                           the base's whole-population gate (4), never asked when the base has
                                                  no check of F (each ABSENT there);
      {"halves": True}                            the train searched by halves with whole-population gates (4);
      {"located": {"named": {member: [checks]}, "beside": {member: [the members merged before it]}, "main": [checks],
                   "main_red": whether the base itself is red (a RED control may name no probe-spelled check), "why"}}.
    Past step 0, a member is named only when a check is not red at the base (it passes there, or the base does not have
    it: NOT_RED) and fails with the member, both observed by a probe; the `why` says which the base answered. A probe's
    red on a check outside F is no answer to this search: only the checks of F are asked and read."""
    F = list(dict.fromkeys(failed))
    n = len(members)
    if named_by := [m for m in members if m in (offenders or {})]:
        hits = {m: (offenders or {})[m] for m in named_by}
        return {"located": {"named": {m: F or [line] for m, (_, line) in hits.items()}, "beside": {}, "main": [],
                            "why": "the red gate's finding names a path its member changes: "
                                   + "; ".join(f"{line.strip()[:200]} names {path}, which {m} changes"
                                               for m, (path, line) in hits.items())}}
    at_base: dict[str, str] = {}
    if F:
        at_base, todo, lost = observed(probes, BASE, [], F)
        if todo:
            return {"probe": {"target": BASE, "members": [], "checks": todo}}
        main = [c for c in F if at_base.get(c) == FAIL]
        left = [c for c in F if at_base.get(c) in NOT_RED]
        named: dict[str, list[str]] = {}
        beside: dict[str, list[str]] = {}
        for m in members:
            seen, todo, gone = observed(probes, MEMBER, [m], left)
            if todo:
                return {"probe": {"target": MEMBER, "members": [m], "checks": todo}}
            if fails := [c for c in left if seen.get(c) == FAIL]:
                named[m] = fails
            lost += [c for c in gone if c not in lost]
        unexplained = [c for c in left if c not in lost and not any(c in v for v in named.values())]
        if unexplained and n > 1:
            found = _shortest_failing_prefix(probes, members, unexplained)
            if "probe" in found:
                return found
            if (k := found.get("k")) is not None:
                red = members[k - 1]
                seen, _, _ = observed(probes, PREFIX, members[:k], unexplained)
                named[red] = [*named.get(red, []), *(c for c in unexplained if seen.get(c) == FAIL and c not in named.get(red, []))]
                beside[red] = list(members[:k - 1])
        if named or main:
            rest = [c for c in F if c not in main and not any(c in v for v in named.values())]
            says = {PASS: "passes", ABSENT: "is absent"}
            said = [*(f"{c} fails at the base (MAIN RED)" for c in main),
                    *(f"{', '.join(cs)} {says[a]} at the base and fails with {m}"
                      + (f" merged after {', '.join(beside[m])}" if m in beside else "")
                      for m, v in named.items() for a in NOT_RED if (cs := [c for c in v if at_base.get(c) == a]))]
            why = "a probe reproduced the red: " + "; ".join(said)
            if rest:
                why += f"; no probe reproduced {', '.join(rest)}, which the remainder's gate tests again"
            return {"located": {"named": named, "beside": beside, "main": main, "main_red": bool(main), "why": why}}
    # step 4: no probe reproduced the red, so the whole population is its control; but a check the base does not have
    # cannot be main's red, so when the base has no check of F no control is asked, and the red is the members' as it
    # is after a GREEN control: a train of one names its member, a longer one is searched by halves
    absent = bool(F) and all(at_base.get(c) == ABSENT for c in F)
    if control is None and not absent:
        return {"control": True}
    if control is not None:
        if control.get("class") == "RED":
            failed = list(control.get("failed") or [])
            checks = [c for c in failed if c in F] or failed
            return {"located": {"named": {}, "beside": {}, "main": checks, "main_red": True,
                                "why": "the base's own whole-population gate is RED (MAIN RED)"
                                       + ("" if checks else ", naming no check a probe can ask: the record clears when "
                                                            "origin/main moves")}}
        if control.get("class") != "GREEN":
            raise ValueError(f"the base's control reads {control.get('class')}: only a GREEN or RED control is an "
                             "answer (a HUNG one is a sample, gated again)")
    if n == 1:
        base = ("the base's whole-population gate is GREEN" if control is not None
                else f"the base does not have {', '.join(F)} (ABSENT), so the red is not main's")
        return {"located": {"named": {members[0]: F or ["the train's gate"]}, "beside": {}, "main": [],
                            "why": f"no probe reproduced the red; {base}, and this train of one is RED: its member"}}
    return {"halves": True}


def _shortest_failing_prefix(probes: Sequence[Mapping[str, Any]], members: Sequence[str],
                             checks: list[str]) -> dict[str, Any]:
    """Step 3: the shortest prefix of the merge, by halves, on which a probe fails a check of `checks` (a prefix of one
    is its member alone, which did not fail it). -> {"probe": ...} to ask, {"k": its length}, or {} when the whole merge
    does not fail them (each passes or is absent there) or cannot be observed (the red is the population's: step 4)."""
    def answer(k: int) -> bool | None | dict[str, Any]:
        seen, todo, _ = observed(probes, PREFIX, members[:k], checks)
        if any(seen.get(c) == FAIL for c in checks):
            return True
        if todo:
            return {"probe": {"target": PREFIX, "members": list(members[:k]), "checks": todo}}
        return False if all(seen.get(c) in NOT_RED for c in checks) else None
    whole = answer(len(members))
    if isinstance(whole, dict):
        return whole
    if whole is not True:
        return {}
    lo, hi = 1, len(members)
    while hi - lo > 1:
        mid = (lo + hi) // 2
        got = answer(mid)
        if isinstance(got, dict):
            return got
        if got is None:
            return {}
        lo, hi = (lo, mid) if got else (mid, hi)
    return {"k": hi}


def waiting_ready(reports: Sequence[Report], tip_of: Callable[[str], str | None], landed: Callable[[str], bool],
                  inside: Callable[[str], bool] = lambda b: False,
                  excluding: Iterable[str] = (), carried: Mapping[str, str] | None = None, *,
                  accounts: owner_mod.Accounts) -> list[str]:
    """This account's READY branches waiting for a train (`ready_branches`: another account's wait for that account's
    train, which a landing of this one can never ride), the ones the train lane stamps first among them
    (`unstamped_branches`: a train carries each once its stamp is GREEN), not counting `excluding` (the branch being
    landed), any `inside(branch)` (a member the branch being landed already contains: it lands with that branch) or any a
    live train carries (`carried`, `live_trains`): a branch inside a train being gated or landed waits for no train."""
    ready, unstamped, _ = _readiness(reports, tip_of, landed, carried, accounts)
    skip = set(excluding)
    return [r.branch for r in sorted([*ready, *unstamped], key=lambda r: report_order(r.report))
            if r.branch not in skip and not inside(r.branch)]


def is_train(branch: str, reports: Sequence[Report]) -> bool:
    """A TRAIN branch: named `train-<id>` (build) or the newest report of the branch carries a `Train:` header."""
    if branch.startswith(TRAIN_PREFIX):
        return True
    rep = newest_by_branch(reports).get(branch)
    return bool(rep and "train:" in rep.path.read_text(encoding="utf-8", errors="replace")[:2000].lower())


def solo_refusal(branch: str, waiting: Sequence[str], train: bool, exempt: str | None, exempt_lane: bool,
                 inert: bool = False, retried: bool = True) -> str | None:
    """Why `enqueue.py land <branch>` is refused, or None (PB6357 item 3): the branch is no train and no exempt lane
    (`--lane`, `--fix-first`), its change is not INERT, READY branches wait, and the owner exempted nothing (`--solo
    "<reason>"`). An inert change (`inert`: every path it changes is one no test reads, `inert_change`: notes, the DEVLOG)
    lands alone, since its gate is the audits alone and shares nothing a train would (a notes-only branch riding a train would be
    refused with nobody to retry it). The refusal names who retries it (`retried`: the landing
    lane retries a branch a fix-lane report names, `lane_retries`); when nothing will, it says so and gives the command."""
    if train or exempt_lane or exempt or inert or not waiting:
        return None
    retry = ("this landing is retried by the landing lane once none waits" if retried else
             f"NOTHING retries this landing (the landing lane steps only a branch a fix-lane report names, and none names "
             f"{branch}): run `python scripts/orchestrator/enqueue.py land {branch}` again once none waits, or give it a READY "
             f"report so a train carries it")
    return (f"{len(waiting)} READY branch(es) wait for a train ({', '.join(sorted(waiting)[:5])}"
            f"{' ...' if len(waiting) > 5 else ''}) and {branch} is no train: a fix landing alone pays a whole gate, review and "
            f"queue run the train shares (kb/Work PB6357). The train lane (train_lane.py, stepped by every landing-lane tick) "
            f"builds and gates their train, and {retry}; when the owner says this one lands alone, pass {SOLO_EXEMPT} "
            f"\"<the owner's words>\".")


def inert_change(worktree: pathlib.Path, base: str, head: str) -> bool:
    """Whether the change `head` makes against its merge base with `base` is INERT (lane_classification: every path is one
    no test reads), the one change step 0b lets land alone (`solo_refusal`). A diff that cannot be read
    is not inert: the refusal stands on a failed read."""
    import lane_classification  # noqa: PLC0415  (scripts/: THE lane rule the gate picks its lane by)
    rc, mb = said(git.run("merge-base", base, head, cwd=worktree, check=False))
    if rc:
        return False
    try:
        paths = lane_classification.changed(worktree, mb, head)
    except (OSError, subprocess.SubprocessError):
        return False
    return lane_classification.CLASSIFICATION.classify(paths).inert


def lane_retries(branch: str, reports_dir: pathlib.Path | None = None) -> bool:
    """Whether the landing lane retries `branch` after an exit 18: it steps only the branches the survey binds to a
    fix-lane report, so a branch no report names is retried by nobody."""
    return branch in newest_by_branch(reports_mod.load_reports(reports_dir or coord.reports_dir(), None))


# ── git ──────────────────────────────────────────────────────────────────────────────────────────────────────────
def said(p: subprocess.CompletedProcess) -> tuple[int, str]:
    """(git's exit code, its output and its errors) of a command the door ran unchecked. The repository a git command
    reads is REPO unless it names another: a self-test points REPO at a scratch repository."""
    return p.returncode, (p.stdout + p.stderr).strip()


def tip_of(branch: str) -> str | None:
    rc, out = said(git.run("rev-parse", "--verify", "--quiet", f"refs/heads/{branch}^{{commit}}", cwd=REPO,
                           check=False))
    return out if rc == 0 else None


def landed(branch: str) -> bool:
    """Whether `branch` has nothing to land: its tip is on main, or merging it into main lands nothing
    (prune_worktrees.nothing_to_land, the survey's LANDED rule: its work reached main through another branch). Such a
    branch is no READY branch, is never stamped and rides no train, whatever its report says."""
    rc, _ = said(git.run("merge-base", "--is-ancestor", f"refs/heads/{branch}", "origin/main", cwd=REPO, check=False))
    if rc == 0:
        return True
    import prune_worktrees  # noqa: PLC0415  (scripts/: it imports this module back, through enqueue)
    return prune_worktrees.nothing_to_land(f"refs/heads/{branch}", REPO) is not None


def contained_in(branch: str, carrier: str) -> bool:
    rc, _ = said(git.run("merge-base", "--is-ancestor", f"refs/heads/{branch}", carrier, cwd=REPO, check=False))
    return rc == 0


def real_waiting(excluding: Iterable[str] = (), carrier: str | None = None, reports_dir: pathlib.Path | None = None,
                 coord_dir: pathlib.Path | None = None) -> list[str]:
    """waiting_ready over the real reports and repository, for the account this process runs as (owner.mine);
    `carrier` is the branch being landed (a member it contains is not waiting)."""
    rdir = reports_dir or coord.reports_dir()
    reps = reports_mod.load_reports(rdir, coord_dir)
    return waiting_ready(reps, tip_of, landed, (lambda b: contained_in(b, carrier)) if carrier else (lambda b: False),
                         excluding, live_trains(rdir, tip_of, landed),
                         accounts=owner_mod.Accounts.read(coord.coord_dir(str(coord_dir) if coord_dir else None), reps))


def waiting_for(branch: str, worktree: pathlib.Path | None = None) -> tuple[list[str], bool]:
    """-> (the READY branches waiting for a train that landing `branch` does not contain, whether `branch` is a train): the
    real reading `enqueue.land` asks (step 0b). A report directory or a repository that cannot be read is no READY branch
    waiting: the refusal never stops a landing on a read that failed (the loop's other guards stand)."""
    reps = reports_mod.load_reports(coord.reports_dir(), None)
    return real_waiting(excluding=(branch,), carrier=branch), is_train(branch, reps)


def train_report(train_id: str, branch: str, worktree: str, base: str, head: str, wave: int, lead: str, k: int,
                 members: Sequence[Ready], dropped: dict[str, str], audits: str = "") -> tuple[str, str]:
    """-> (the report's file name, its text): DONE for the review lane, naming every member (the reviewer reads one diff of N
    fixes), with the `Train:` header the solo refusal reads, and `audits`, the verdict line of the audits-only run the
    build made on the merged train (`gate_audits`)."""
    name = f"w{wave}t{k}-{lead}-report.md"
    lines = ["DONE", f"# {lead} — train {train_id}: {len(members)} READY branches in one gate",
             f"**Status:** DONE · **Train:** `{train_id}` · **branch:** `{branch}` · **worktree:** `{worktree}` · "
             f"**base:** `{base[:12]}` · **HEAD:** `{head[:12]}` · **built:** `{head[:12]}` · "
             f"{owner_mod.field(train_owner(members))}",
             "", "## Members",
             *(f"- `{m.branch}` ({m.report.lead}, report {m.report.path.name}, tip `{m.tip[:12]}`)" for m in members),
             "", "## Dropped to the next train",
             *([f"- `{b}`: {why}" for b, why in dropped.items()] or ["none"]),
             "", "## Audits before the gate", audits or "not run",
             "", "## Gate", GATE_PLACEHOLDER, ""]
    return name + PENDING, "\n".join(lines)


def train_owner(members: Sequence[Ready]) -> str:
    """The owning account lane of a train of `members`: theirs, which must be ONE account's (each account
    trains, reviews and lands its own branches). Raises TrainError MIXED_OWNERS naming the members of a mixed train, which
    is never built: no reader could say whose lanes land it."""
    owners = {m.owner for m in members}
    if len(owners) != 1:
        raise TrainError(TrainError.MIXED_OWNERS, "a train is one account's branches (kb/Work PB6759), and these are "
                         + (", ".join(f"{m.branch}: {m.owner}" for m in members) or "none") + ": not built")
    return owners.pop()


def release(pending: pathlib.Path, tested: Callable[[pathlib.Path, str, str], tuple[bool, str]]) -> pathlib.Path:
    """Publish a built train's report: `tested(worktree, head, base)` (-> (ok, the evidence line),
    `enqueue.tested_locally` in the real run) must find a GREEN gate record covering the train worktree's tip; then the
    `.pending` file is renamed to its report name with the evidence line in its Gate section. Raises TrainError NOT_GREEN
    when the gate is not GREEN there: the train stays unreviewed and unlandable.
    ⛔ THE RELEASED HEAD IS THE GATED TIP: the report's `**HEAD:**` is rewritten to the tip the GREEN record
    covers, and a `## Commits on the train after its build` section lists every commit since the build's head (`**built:**`):
    a report whose HEAD is the build's while commits sit on top of it describes no commit of the tip, so the branch survey
    would hold the released train IN FLIGHT or DECISION and the review lane would never see it."""
    text = pending.read_text(encoding="utf-8")
    m_wt = re.search(r"\*\*worktree:\*\* `([^`]+)`", text)
    m_base = re.search(r"\*\*base:\*\* `([^`]+)`", text)
    m_head = re.search(r"\*\*HEAD:\*\* `([^`]+)`", text)
    if not (m_wt and m_base and m_head and pending.name.endswith(PENDING) and GATE_PLACEHOLDER in text):
        raise TrainError(TrainError.MALFORMED,
                         f"{pending}: not an unreleased train report (no worktree, base, HEAD or gate placeholder)")
    built = (re.search(r"\*\*built:\*\* `([^`]+)`", text) or m_head).group(1)
    wt = pathlib.Path(m_wt.group(1))
    rc, head = said(git.run("rev-parse", "HEAD", cwd=wt, check=False))
    if rc:
        raise TrainError(TrainError.MISSING, f"{wt}: no train worktree to read ({head})")
    ok, evidence = tested(wt, head, m_base.group(1))
    if not ok:
        raise TrainError(TrainError.NOT_GREEN, f"NOT RELEASED: {evidence}")
    rc, log = said(git.run("log", "--format=- `%h` %s", f"{built}..{head}", cwd=wt, check=False))
    after = (log or "none") if rc == 0 else f"unreadable: the build's head {built} is not in the train's history ({log})"
    body = text.replace(GATE_PLACEHOLDER, f"GREEN: {evidence}")
    body = body.replace(m_head.group(0), f"**HEAD:** `{head[:12]}`", 1)
    body = body.replace("\n## Gate\n", f"\n## Commits on the train after its build\n{after}\n\n## Gate\n", 1)
    out = pending.with_name(pending.name[:-len(PENDING)])
    out.write_text(body, encoding="utf-8", newline="\n")
    pending.unlink()
    return out


def release_train(train_id: str, reports_dir: pathlib.Path,
                  tested: Callable[[pathlib.Path, str, str], tuple[bool, str]] | None = None) -> pathlib.Path:
    """ENSURE train `train_id` is released (DESIGN-landing-pipeline.md section 7.3): its released report when one exists (a
    release already made is the result, never an error), else `release` of its pending report against the gate record a
    landing reads (`tested`, default `enqueue.tested_locally`). The one release the `release` verb and the train lane both
    call. TrainError MISSING when the train has neither."""
    if (done := report_of(train_id, reports_dir, "")) is not None:
        return done
    if tested is None:
        import enqueue  # noqa: PLC0415  (the one reader of the gate record a landing reads; it imports this module)

        def tested(wt: pathlib.Path, head: str, base: str) -> tuple[bool, str]:
            t = enqueue.tested_locally(wt, head, base)
            return t.ok, t.text
    return release(pending_report(train_id, reports_dir), tested)


def report_of(train_id: str, reports_dir: pathlib.Path, suffix: str) -> pathlib.Path | None:
    """Train `train_id`'s report whose name ends `-report.md<suffix>` (`""` released, PENDING, SHELVED), or None;
    TrainError MALFORMED when more than one names it."""
    found = [p for p in (sorted(reports_dir.glob(f"w*-report.md{suffix}")) if reports_dir.is_dir() else [])
             if p.name.endswith(f"-report.md{suffix}")
             and f"**Train:** `{train_id}`" in p.read_text(encoding="utf-8", errors="replace")[:2000]]
    if len(found) > 1:
        raise TrainError(TrainError.MALFORMED,
                         f"train {train_id}: {len(found)} reports `*-report.md{suffix}` in {reports_dir}, expected one")
    return found[0] if found else None


def pending_report(train_id: str, reports_dir: pathlib.Path) -> pathlib.Path:
    """The `.pending` report of train `train_id` (TrainError MISSING when there is none, MALFORMED when more than one)."""
    if (found := report_of(train_id, reports_dir, PENDING)) is None:
        raise TrainError(TrainError.MISSING, f"train {train_id}: no unreleased report in {reports_dir}")
    return found


def shelve_train(train_id: str, why: str, reports_dir: pathlib.Path) -> pathlib.Path | None:
    """ENSURE train `train_id`'s report is shelved (section 7.3): the shelved report when one exists, else `shelve` of the
    pending one; None when the train has neither (a build that wrote no report, or a released train: its stop is the
    review lane's finisher's, and only `park_released` shelves it)."""
    if (done := report_of(train_id, reports_dir, SHELVED)) is not None:
        return done
    pending = report_of(train_id, reports_dir, PENDING)
    return shelve(pending, why) if pending is not None else None


@dataclasses.dataclass(frozen=True)
class AuditRun:
    """One audits-only run (`gate.py --audits-only`) of a train's worktree: its verdict line (AUDITS_VERDICT,
    or "" when the run printed none), the audits it reports RED or HANG, each audit's finding lines (its block less the
    lines that report a passed or reused self-test), the audits a red stopped before they judged (`stopped`), and the
    audits it printed a block of (`ran`: each judged the tree)."""
    verdict: str
    reds: tuple[str, ...]
    findings: dict[str, tuple[str, ...]]
    stopped: tuple[str, ...] = ()
    ran: tuple[str, ...] = ()

    @property
    def green(self) -> bool:
        return self.verdict.startswith(AUDITS_VERDICT + "GREEN")


AUDIT_BLOCK = re.compile(r"^--- audit (.+?) \(\d+(?:\.\d+)?s\) ---$")
AUDIT_RED = re.compile(r"^=== (.+?): (?:RED|HANG) \(see above\) ===$")
#: An audit the gate stopped when another went red (gate_host.Host.audits): it did not judge the tree.
AUDIT_STOPPED = re.compile(r"^--- audit (.+?): STOPPED after ")
#: A line of an audit's block that names a path without blaming it: a self-test that passed or was reused.
NOT_A_FINDING = re.compile(r":\s(?:GREEN|REUSED|PASS)\b")


def parse_audits(text: str) -> AuditRun:
    """The audits-only run's output, read: the gate prints each audit's block whole (`--- audit <NAME> (<s>s) ---`, then its
    output), each red one's `=== <NAME>: RED (see above) ===`, each one a red stopped `--- audit <NAME>: STOPPED after
    ...`, and the run its one verdict line."""
    blocks: dict[str, list[str]] = {}
    name: str | None = None
    reds: list[str] = []
    stopped: list[str] = []
    verdict = ""
    for line in text.splitlines():
        if (m := AUDIT_BLOCK.match(line)) is not None:
            name = m.group(1)
            blocks[name] = []
        elif (m := AUDIT_STOPPED.match(line)) is not None:
            stopped.append(m.group(1))
            name = None
        elif (m := AUDIT_RED.match(line)) is not None:
            reds.append(m.group(1))
            name = None
        elif line.startswith(AUDITS_VERDICT):
            verdict = line
        elif name is not None and not NOT_A_FINDING.search(line):
            blocks[name].append(line)
    return AuditRun(verdict, tuple(reds), {r: tuple(blocks.get(r, ())) for r in reds}, tuple(stopped), tuple(blocks))


def gate_audits(worktree: pathlib.Path, base: str) -> AuditRun:
    """THE TRAIN'S PRE-CHECK: the gate's audits alone on the merged train, from the train's OWN tree
    (`<worktree>/scripts/gate.py --audits-only --base <base>`: the audit set the train's gate will run), its output to a file
    and never a pipe (an orphaned grandchild holding a pipe blocks its reader)."""
    import tempfile  # noqa: PLC0415
    with tempfile.TemporaryFile("w+", encoding="utf-8", errors="replace", newline="\n") as fh:
        subprocess.run([sys.executable, str(worktree / "scripts" / "gate.py"), "--audits-only", "--base", base],
                       cwd=worktree, stdout=fh, stderr=subprocess.STDOUT)
        fh.seek(0)
        return parse_audits(fh.read())


def audit_offenders(run: AuditRun, paths: dict[str, Iterable[str]]) -> dict[str, str]:
    """{member: why} — the members of a train whose audit run is RED that introduced what it names: a member
    is an offender when a finding line of a red audit names a path the member changes (`paths`: {member: every path it
    changes against the train's base, the register's included}). An audit red is a fact about a named path, so it is
    attributed for free, where a bisection would cost about log2(N) gates and drop a member at the end of it. A red no
    member's path explains (main's own, a prerequisite) attributes nobody, and neither does a red of a TEST_RUNS audit (a
    self-test that failed: its lines name the test, its changed inputs and its traceback, never the change that broke
    it): the gate and its bisection decide it. The READY stamp attributes its own red by it too, its one member the
    branch (ready.attribute)."""
    out: dict[str, str] = {}
    for audit in run.reds:
        if audit in TEST_RUNS:
            continue
        for member, (hit, line) in path_offenders(run.findings.get(audit, ()), paths).items():
            out.setdefault(member, f"AUDIT RED before the train's gate (kb/Work PB6401): {audit} names {hit}, which it "
                                   f"changes: `{line.strip()[:200]}`. Fix it on the branch (`python scripts/gate.py "
                                   f"--audits-only` GREEN), then the next train")
    return out


def path_offenders(lines: Iterable[str], paths: dict[str, Iterable[str]]) -> dict[str, tuple[str, str]]:
    """{member: (the path, the first line naming it)} — each member a line of a CHECK's finding names a path of
    (`paths`: {member: every path it changes against the train's base}), matched on a path boundary with either slash
    (`names_path`). The one attribution of a check's red to a member: a train's audit pre-check and the READY stamp
    (`audit_offenders`, ready.attribute) and the train lane's search, whose first step (`train_lane.path_offenders`)
    hands `locate` its `offenders`."""
    out: dict[str, tuple[str, str]] = {}
    for line in lines:
        tokens = path_tokens(line)
        for member, changed_paths in paths.items():
            hit = next((p for p in changed_paths if any(names_path(t, p) for t in tokens)), None)
            if hit is not None and member not in out:
                out[member] = (hit, line)
    return out


def path_tokens(line: str) -> list[str]:
    """The path-shaped words of a finding line, either slash read as `/`, a sentence's closing period dropped (`a:4:`,
    `'…'` and `#Member` end a word: they are not path characters)."""
    return [w.rstrip(".") for w in re.findall(r"[\w./-]+", line.replace("\\", "/")) if "/" in w or "." in w]


def names_path(token: str, path: str) -> bool:
    """A finding's word names the repository path `path` when it IS the path, or spells it ABSOLUTELY (a CI log's
    `/home/runner/work/COBOL/COBOL/.githooks/pre-commit`, a Windows `E:/COBOL/...` whose drive the colon split off), or
    spells it relative to its top-level directory (a tool run there, as generate.py prints `cases/<dir>/<file>` of
    `conformance-suite/`). A relative word that is only some other suffix of the path, or a prefix of it, names nothing,
    and an absolute word names no top-level file (`/…/src/A.cs` ends with `/A.cs`, and nothing in the word says where the
    checkout's root is)."""
    if token == path:
        return True
    if token.startswith("/") and "/" in path and token.endswith("/" + path):
        return True
    _, sep, below = path.partition("/")
    return bool(sep) and "/" in token and token == below


def train_reports(reports_dir: pathlib.Path) -> list[pathlib.Path]:
    """Every train report in `reports_dir`, released (`*-report.md`) or pending (`*-report.md.pending`), never a shelved one."""
    if not reports_dir.is_dir():
        return []
    out = []
    for p in sorted(reports_dir.glob("w*-report.md")) + sorted(reports_dir.glob(f"w*-report.md{PENDING}")):
        try:
            head = p.read_text(encoding="utf-8", errors="replace")[:2000]
        except OSError:
            continue
        if TRAIN_FIELD.search(head):
            out.append(p)
    return out


def red_trains(cdir: pathlib.Path) -> set[str]:
    """The branches of every train whose own gate read RED, by any account lane's journal under the coordination
    directory `cdir` (train_state.State.red_read: a subset's red is its own subject's, never the train's). A red train
    never lands: its members went to its bisection subsets, to the remainder train or back to their own branches
    (`mark_red`), so its branch carries what those land on their own."""
    import train_state as ts  # noqa: PLC0415  (the journal's one fold)
    out = set()
    for lane in sorted((cdir / ts.LANES).glob("*")):
        for path in ts.journals(lane):
            st = ts.fold(ts.read(path))
            if st is not None and st.red_read is not None:
                out.add(TRAIN_PREFIX + st.train)
    return out


def shelved_branches(reports_dir: pathlib.Path, cdir: pathlib.Path) -> dict[str, str]:
    """{train branch: its shelved report's file name} of every train whose report is shelved (`.red`: a RED train or
    bisection subset, or a released train parked: `shelve`) and that no live train report (pending or released,
    `train_reports`) names, or whose own gate read RED (`red_trains`, the journal under the coordination directory
    `cdir`): the train is over and its members ride later trains on their own branches. A live report naming a red
    train's branch (a finisher that took the branch whole and reported it) does not revive it: its members went to its
    bisection subsets, and landing it too would land each released subset's member twice. It has two readers: the
    survey reads its branch SHELVED and `prune_worktrees.py --apply` removes it once no member's report takes its own
    commits (`park_released`; the survey's `takers`), and the landing tick closes its pull request
    (`land_lane.close_shelved_trains`); DESIGN-landing-pipeline.md section 7.4."""
    def branches(paths: Iterable[pathlib.Path]) -> dict[str, str]:
        out = {}
        for p in paths:
            try:
                head = p.read_text(encoding="utf-8", errors="replace")[:2000]
            except OSError:
                continue
            if TRAIN_FIELD.search(head) and (m := TRAIN_BRANCH.search(head)):
                out[m.group(1)] = p.name
        return out
    if not reports_dir.is_dir():
        return {}
    live, red = branches(train_reports(reports_dir)), red_trains(cdir)
    return {b: name for b, name in branches(sorted(reports_dir.glob(f"w*-report.md{SHELVED}"))).items()
            if b not in live or b in red}


def live_trains(reports_dir: pathlib.Path, tip_of: Callable[[str], str | None],
                landed: Callable[[str], bool]) -> dict[str, str]:
    """{member branch: train id} of every LIVE train: its report is pending (being gated) or released (being reviewed and
    landed), and its train branch exists and is not on main. A member such a train carries waits for no train: the
    planner leaves it out and the solo refusal does not count it. A shelved train (RED, or a released one parked:
    `park_released`) carries nothing, and neither does one whose branch is gone or landed. A member whose tip is no
    longer the tip the train merged (its agent went on and re-reported READY at a new head) is not carried
    either: the train does not contain its new commits, and its newer READY report rides the next train."""
    out: dict[str, str] = {}
    for p in train_reports(reports_dir):
        text = p.read_text(encoding="utf-8", errors="replace")
        tid, br = TRAIN_FIELD.search(text), TRAIN_BRANCH.search(text)
        if not tid or not br or tip_of(br.group(1)) is None or landed(br.group(1)):
            continue
        for m, merged in train_members(text):
            now = tip_of(m)
            if merged is None or now is None or same_commit(merged, now):
                out[m] = tid.group(1)
    return out


def released_report(train_branch: str, reports_dir: pathlib.Path) -> pathlib.Path | None:
    """The RELEASED report (`*-report.md`, never a pending one) of the train on `train_branch`, or None."""
    for p in train_reports(reports_dir):
        if p.name.endswith(PENDING):
            continue
        m = TRAIN_BRANCH.search(p.read_text(encoding="utf-8", errors="replace")[:2000])
        if m and m.group(1) == train_branch:
            return p
    return None


@dataclasses.dataclass(frozen=True)
class OwnCommit:
    """One commit of a train's own (`own_commits`): its sha and subject, the paths it changes, and whether it is a
    DEVLOG stamp (it adds or renames a numbered entry, `devlog.ENTRY_NAME`: the train's one entry, which its members'
    pending entries fold into)."""
    sha: str
    subject: str
    paths: tuple[str, ...]
    stamp: bool = False


def train_tips(branch: str) -> list[str]:
    """The tips of a train's branch that hold its commits: the local branch (the train's worktree commits there) and
    origin's copy (a finisher pushes there), each that exists, once."""
    out = []
    for ref in (f"refs/heads/{branch}", f"refs/remotes/origin/{branch}"):
        rc, sha = said(git.run("rev-parse", "--verify", "--quiet", f"{ref}^{{commit}}", cwd=REPO, check=False))
        if rc == 0 and sha and sha not in out:
            out.append(sha)
    return out


def own_commits(tips: Sequence[str], built: str, main: str = "refs/remotes/origin/main") -> list[OwnCommit]:
    """THE TRAIN'S OWN COMMITS (DESIGN-landing-pipeline.md section 7.4), the one reader of them, from git: the non-merge
    commits reachable from the train's `tips` (`train_tips`) and from neither its build's head (`built`, the report's
    `**built:**`) nor `main`, oldest first. They were made on the train after its build (a finisher's fix, a DEVLOG
    stamp) and exist on no member's branch: deleting the train's branch deletes them. TrainError GIT when git cannot
    read them: a train whose commits cannot be read is never parked."""
    if not tips:
        return []
    rc, out = said(git.run("log", "--no-merges", "--reverse", "--format=%x00%H%x09%s", "--name-status", *tips,
                           f"^{built}", f"^{main}", "--", cwd=REPO, check=False))
    if rc:
        raise TrainError(TrainError.GIT, f"the train's own commits (past its build {built[:12]} and {main}) cannot be "
                         f"read: {out}")
    commits = []
    for block in out.split("\x00")[1:]:
        head, _, rest = block.partition("\n")
        sha, _, subject = head.partition("\t")
        changes = [line.split("\t") for line in rest.splitlines() if "\t" in line]
        stamp = any(ch[0][:1] in "AR" and ch[-1].startswith(devlog.DIR + "/")
                    and devlog.ENTRY_NAME.match(ch[-1].split("/", 1)[1]) for ch in changes)
        commits.append(OwnCommit(sha.strip(), subject, tuple(p for ch in changes for p in ch[1:]), stamp))
    return commits


def parked_takers(members: Sequence[tuple[str, str | None]], base: str,
                  own: Sequence[OwnCommit]) -> dict[str, list[OwnCommit]]:
    """WHO TAKES A PARKED TRAIN'S OWN COMMITS (section 7.4): {member branch: the commits it takes, oldest first}, in the
    report's member order. A train of one member: that member takes every commit (it merges the train's branch, which
    contains its tip). A train of several: each member takes every commit that changes a path it changed against the
    train's base (`git diff base...tip` at the tip the train merged; a commit that changes two members' paths is in
    both), and a commit that changes no member's path goes to the first member, so no commit is left behind; a DEVLOG
    stamp goes to nobody (each member keeps its own pending entry, which the train that lands it stamps). A member that
    takes nothing is left out."""
    if not own or not members:
        return {}
    if len(members) == 1:
        return {members[0][0]: list(own)}
    paths = {m: set(_changed_since(base, tip)) if tip else set() for m, tip in members}
    out: dict[str, list[OwnCommit]] = {}
    for c in own:
        if c.stamp:
            continue
        for m in [m for m, _ in members if paths[m] & set(c.paths)] or [members[0][0]]:
            out.setdefault(m, []).append(c)
    return {m: out[m] for m, _ in members if m in out}


#: How a member takes a parked train's commits (its `## Train PARKED` section's `**take:**`): the train's branch merged
#: (a train of one member), or each listed commit cherry-picked (a train of several).
TAKE_MERGE, TAKE_PICK = "merge", "cherry-pick"


def parked_section(branch: str, head: str, why: str, taken: Sequence[OwnCommit], take: str) -> str:
    """The lane's record under a member's `## Train PARKED` turn-back (`park_released`): the train's branch, its head
    and how the member takes its commits on the first line (reports.PARKED_TRAIN_FIELD), why the lane parked the train, and
    each commit the member takes, oldest first, by sha and subject."""
    how = (f"merge the train's branch into this branch (`git merge {head[:12]}`: it contains the tip of this branch the "
           "train merged); the train's stamped DEVLOG entry comes with it and keeps its number (the next stamp folds "
           "into it: devlog.own_entries, fold_into_own)" if take == TAKE_MERGE else
           "cherry-pick each commit below into this branch, oldest first (each changes a path this branch changed, or "
           "no member's path and this branch is the train's first member)")
    return (f"**train:** `{branch}` · **head:** `{head[:12]}` · **take:** `{take}`\n"
            f"The lane parked the train ({why.strip()}) with commits of its own: made on it after its build, they are on no "
            f"member's branch and not on main, and its branch is deleted once no member's report takes them. Take them: "
            f"{how}; then merge origin/main.\n" + "\n".join(f"- `{c.sha[:12]}` {c.subject}" for c in taken))


def park_released(train_branch: str, why: str, reports_dir: pathlib.Path) -> pathlib.Path | None:
    """PARK a released train (DESIGN-landing-pipeline.md section 7.4: the STOPPED row past its deadline, its finisher's
    recovery exhausted). An ENSURE, the members first and the shelving last, so a tick that dies between them leaves a
    live train whose next park completes it:
    1. the train's own commits (`own_commits` over `train_tips`) go to the members that take them (`parked_takers`):
       each such member's newest report turns SPLIT under reports.TRAIN_PARKED (`turn_split`, `parked_section`), so it
       is TURNED BACK and the lane's finisher job brings them into its branch before the train's branch is deleted;
    2. the released report is shelved with a `## Parked` section quoting `why` and naming those members (`shelve`), so
       the train carries no member (`live_trains`) and the planner offers each one not turned back, at the tip the
       train merged, to the next train.
    A train with no commit of its own turns nobody back. -> the shelved report, or None when `train_branch` has no
    released train report (no train, or one already shelved). TrainError GIT when its commits cannot be read, NOT_READY
    when a member that takes some has no newest report or one that is neither READY nor already turned back under
    TRAIN_PARKED: nothing is shelved, and the review lane's next hold parks it again, saying why."""
    report = released_report(train_branch, reports_dir)
    if report is None:
        return None
    text = reports_mod.read_text(report)
    built = re.search(r"\*\*built:\*\* `([^`]+)`", text) or re.search(r"\*\*HEAD:\*\* `([^`]+)`", text)
    base = re.search(r"\*\*base:\*\* `([^`]+)`", text)
    tips = train_tips(train_branch)
    own = own_commits(tips, built.group(1)) if built else []
    members = train_members(text)
    takers = parked_takers(members, base.group(1) if base else "", own)
    newest = newest_by_branch(reports_mod.load_reports(reports_dir))
    take = TAKE_MERGE if len(members) == 1 else TAKE_PICK
    for m, taken in takers.items():
        if (rep := newest.get(m)) is None:
            raise TrainError(TrainError.NOT_READY, f"member {m} takes {len(taken)} commit(s) of the parked train "
                             f"{train_branch} and has no report to turn back")
        turn_split(rep, reports_mod.TRAIN_PARKED, parked_section(train_branch, tips[0], why, taken, take))
    went = (f"\nIts own commits ({len(own)}) went to {', '.join(f'`{m}`' for m in takers)}, each turned back under "
            f"`{reports_mod.TRAIN_PARKED}`: its branch is kept until they take them." if takers else "")
    return shelve(report, why + went)


def shelve(report: pathlib.Path, why: str) -> pathlib.Path:
    """Shelve a train's report as `<report name>.red`: a RED train's (or bisection subset's) PENDING report with the gate's
    evidence in its Gate section, or a RELEASED report of a parked train (`park_released`) with a `## Parked` section.
    The train is never reviewed or landed, and it carries none of its members any more (`live_trains`)."""
    text = report.read_text(encoding="utf-8")
    if report.name.endswith(PENDING):
        out = report.with_name(report.name[:-len(PENDING)] + SHELVED)
        text = text.replace(GATE_PLACEHOLDER, f"RED: {why}")
    elif report.name.endswith("-report.md") and TRAIN_FIELD.search(text):
        out = report.with_name(report.name + SHELVED)
        text = text.rstrip("\n") + f"\n\n{PARKED_SECTION}\n{why}\n"
    else:
        raise TrainError(TrainError.MALFORMED, f"{report}: not a train report")
    out.write_text(text, encoding="utf-8", newline="\n")
    report.unlink()
    return out


def mark_red(report: Report, why: str, heading: str = reports_mod.GATE_RED) -> None:
    """The member a red train's search named drops to the next train: its own newest report turns SPLIT (`turn_split`)
    under `heading` (reports.GATE_RED; reports.AUDIT_RED for build's audit pre-check; the train lane's READY stamp's
    `reports.stamp_red_heading`) naming the evidence."""
    turn_split(report, heading, why)


def turn_split(report: Report, heading: str, why: str) -> None:
    """THE TURN-BACK (DESIGN-landing-pipeline.md section 7.4, TURNED BACK): the status READY of a member's own newest
    report becomes SPLIT and a `heading` section (a turn-back heading: `reports.is_turn_back`, the one reading the
    report reader reads a turn-back by) says why, so the branch is no READY branch any more and the lane's finisher job
    takes it; the lane writes READY at its new head when that job closes. An ENSURE (section 7.3): a SPLIT report whose
    newest turn-back is `heading` is left as it is, and a report the lane wrote READY again is turned back again under a
    new section; TrainError NOT_READY when it is neither; ValueError for a heading that is no turn-back heading."""
    if not reports_mod.is_turn_back(heading):
        raise ValueError(f"{heading!r} is no turn-back heading ({', '.join(reports_mod.TURN_BACKS)}, or "
                         f"`{reports_mod.stamp_red_heading('<head>')}` with a head)")
    text = reports_mod.read_text(report.path)
    lines = text.split("\n")
    header = reports_mod.header_lines(lines)
    found = reports_mod.status_line(header)
    if found and found[1] == "SPLIT" and reports_mod.turn_backs(text)[-1:] == [heading]:
        return
    if not found or found[1] != "READY":
        raise TrainError(TrainError.NOT_READY,
                         f"{report.path}: its status is {found[1] if found else 'unreadable'}, not READY")
    out = [re.sub(r"\bREADY\b", "SPLIT", ln, count=1) if i < len(header) and reports_mod.STATUS_WORD.match(ln.strip()) else ln
           for i, ln in enumerate(lines)]
    report.path.write_text("\n".join(out).rstrip("\n") + f"\n\n{heading}\n" + why + "\n", encoding="utf-8",
                           newline="\n")


def counted_gates(worktree: pathlib.Path) -> int:
    """The whole-population gates a train's worktree RAN: its gate runs whose verdict record reads GREEN,
    RED or HUNG (a hung gate ran its population until the watchdog killed a host; a NOT RUN or BUSY gate
    measured nothing), less the REUSED answers (a re-gate of an unchanged tree runs nothing), at least 1. A train whose first gate went RED and whose branch was fixed and gated again took every one of
    those gates, and its record says so."""
    import gate_runs  # noqa: PLC0415  (scripts/: the run store)
    import gate_verdict  # noqa: PLC0415  (scripts/: the one reader of a verdict)
    measured = (gate_verdict.GREEN_READING, gate_verdict.RED_READING, gate_verdict.HUNG_READING)
    verdicts = [str(rec.get("verdict", "")) for run in gate_runs.run_dirs(worktree / gate_runs.RUN_ROOT)
                if (rec := gate_runs.read_record(run))]
    return max(1, sum(1 for v in verdicts if "REUSED" not in v and gate_verdict.read_verdict(v) in measured))


def train_worktree(train_id: str, reports_dir: pathlib.Path) -> pathlib.Path | None:
    """The worktree train `train_id`'s report names (released, pending or shelved), or None when no report names it."""
    for p in sorted(reports_dir.glob("w*-report.md*")) if reports_dir.is_dir() else []:
        text = p.read_text(encoding="utf-8", errors="replace")[:2000]
        if f"**Train:** `{train_id}`" in text and (m := re.search(r"\*\*worktree:\*\* `([^`]+)`", text)):
            return pathlib.Path(m.group(1))
    return None


def record_outcome(cdir: pathlib.Path, train_id: str, outcome: str, bisect_gates: int, reports_dir: pathlib.Path,
                   tokens: int | None = None) -> dict:
    """THE one record of a train's outcome (the `record` verb and the train lane): the gates its own worktree ran
    (`counted_gates`, read from the gate records, never assumed 1) plus the bisection's subset gates."""
    import landing_measure  # noqa: PLC0415
    wt = train_worktree(train_id, reports_dir)
    own = counted_gates(wt) if wt is not None and wt.is_dir() else None
    return landing_measure.record_train(cdir, train_id, outcome=outcome, bisect_gates=bisect_gates, tokens=tokens,
                                        own_gates=own)


#: The reason a member dropped because its merge conflicted begins with this (_merge_members), which record_built counts
#: as the train's `conflicted` (landing_measure.conflicts_per_100, kb/Work PB6985).
CONFLICT_DROP = "its merge conflicts"


def record_built(cdir: pathlib.Path, train_id: str, n: int, merged: Sequence[Ready], dropped: dict[str, str]) -> None:
    """The train's record as it is built (landing_measure's train file: the N in force, its size, fixes, members and the
    dropped); its gate patches the outcome (`record`)."""
    import landing_measure  # noqa: PLC0415  (writes the record; imported only where a record is written)
    landing_measure.record_train(cdir, train_id, n_cap=n, size=len(merged), fixes=fixes_of(merged, cdir),
                                 members=[m.branch for m in merged], dropped=sorted(dropped),
                                 conflicted=sorted(b for b, why in dropped.items() if why.startswith(CONFLICT_DROP)))


DROPPED_LINE = re.compile(r"^- `([^`]+)`: (.*)$", re.M)


def adopt(train_id: str, worktree: pathlib.Path, reports_dir: pathlib.Path,
          ready: Sequence[Ready]) -> tuple[str, list[Ready], dict[str, str]] | None:
    """The train `build` already made (section 7.3: a build that completed is the result, never an error): its branch, its
    worktree and a report naming it exist -> (the branch, the members of `ready` its report lists, its dropped), or None.
    A branch or a worktree of the train with no report is a build that died midway: both are removed, so the build starts
    again from its base. Only the train's own names are touched (`train-<id>` and its worktree); the worktree's own
    lease (`unlease_own`) is given back before git removes it."""
    branch = f"{TRAIN_PREFIX}{train_id}"
    has_branch = tip_of(branch) is not None
    report = next((r for s in ("", PENDING, SHELVED) if (r := report_of(train_id, reports_dir, s)) is not None), None)
    if has_branch and worktree.is_dir() and report is not None:
        text = report.read_text(encoding="utf-8")
        named = {m for m, _ in train_members(text)}
        drops = text.split("## Dropped to the next train", 1)[1].split("\n## ", 1)[0] if "## Dropped" in text else ""
        return branch, [r for r in ready if r.branch in named], dict(DROPPED_LINE.findall(drops))
    if worktree.is_dir():
        unlease_own(worktree, train_id)
        rc, out = said(git.run("worktree", "remove", "--force", str(worktree), cwd=REPO, check=False))
        if rc:
            raise TrainError(TrainError.GIT, f"the half-built train's worktree {worktree} could not be removed: {out}")
    if has_branch:
        rc, out = said(git.run("branch", "-D", branch, cwd=REPO, check=False))
        if rc:
            raise TrainError(TrainError.GIT, f"the half-built train's branch {branch} could not be deleted: {out}")
    return None


def add_worktree(branch: str, worktree: pathlib.Path, base: str | None, lock: str | None = None) -> None:
    """THE LANES' ONE CREATOR OF A BRANCH IN A WORKTREE OF ITS OWN: `branch` made at `base` and checked out in `worktree`
    (a train's, `build`; the lane's fix of MAIN RED, review_lane.start_main), or with no `base` the branch that stands,
    checked out where it stands (a parked branch's `decide` job, jobs.start_decided). `lock` is the reason of the lease
    its holder mints (worktree_lease.mint): the worktree is born leased to that holder, with no moment unlocked
    (DESIGN-landing-pipeline.md section 9.1; a job's, jobs.born_leased). TrainError GIT when git refuses."""
    made = ("-b", branch, str(worktree), base) if base is not None else (str(worktree), branch)
    rc, out = said(git.run("worktree", "add", *(("--lock", "--reason", lock) if lock else ()), *made, cwd=REPO,
                           check=False))
    if rc:
        raise TrainError(TrainError.GIT, f"git worktree add failed: {out}")


def unlease_own(worktree: pathlib.Path, train_id: str) -> None:
    """Give back the train's own lease on its worktree (worktree_lease: kind `train`, its holder the train id), the lock
    a worktree the lane built is born with (DESIGN-landing-pipeline.md section 9.1): git removes no locked worktree. The
    lease is the train's wherever it stands in the lock's stack (worktree_lease.leases), live or stale: on top, or
    under the layers a killed gate or probe left over it, which `surrender` sets aside."""
    import worktree_lease  # noqa: PLC0415  (scripts/: THE worktree lease)
    try:
        own = [le for le in worktree_lease.leases(worktree_lease.read_reason(worktree))
               if (le.kind, le.holder) == ("train", train_id)]
    except worktree_lease.NotLinked:
        return
    for lease in own:
        worktree_lease.surrender(worktree, lease.id)


def build(ready: Sequence[Ready], train_id: str, worktree: pathlib.Path, wave: int, k: int,
          reports_dir: pathlib.Path, audits: Callable[[pathlib.Path, str], AuditRun] = gate_audits,
          mark: Callable[[Ready, str], None] | None = None,
          base: str | None = None,
          settle: Callable[[pathlib.Path], object] | None = None,
          lock: str | None = None) -> tuple[str, list[Ready], dict[str, str]]:
    """ENSURE the train branch `train-<id>` is built (DESIGN-landing-pipeline.md section 7.3): a train already built is
    adopted (`adopt`); otherwise make it in `worktree` from `base` (the base `select` merged onto; default origin/main),
    merge `ready` into it in order (a merge `select` proved clean that conflicts here is TrainError CONFLICT: the base
    moved, and the lane plans again; nothing is dropped), then `settle(worktree)` (settle.run) recomputes what the
    merged tree alone determines, as one mechanical commit, before the audits read it; run the gate's audits on the
    merged train (`audits`, the pre-check) and drop each member a red audit names (`audit_offenders`): its READY report
    turns SPLIT (`mark`, default `mark_red` under reports.AUDIT_RED, the one drop a red bisection also makes, so no later
    plan retakes the branch until the lane's finisher job closes it READY at a new tip), the train is rebuilt from its
    base without it
    and the audits run again; then write the train's report; -> (the branch, the merged members, {dropped branch: why}).
    A red no member explains is left to the gate. The train lane's build (train_lane.real_effects) and the `build` verb
    both come here; the lane passes `lock`, its lease's reason (worktree_lease.mint), so the worktree is born leased to
    the train (DESIGN-landing-pipeline.md section 9.1)."""
    mark = mark or (lambda m, why: mark_red(m.report, why, reports_mod.AUDIT_RED))
    train_owner(ready)   # one account's branches, or nothing is built
    if (done := adopt(train_id, worktree, reports_dir, ready)) is not None:
        return done
    branch = f"{TRAIN_PREFIX}{train_id}"
    if base is None:
        _, base = said(git.run("rev-parse", "origin/main", cwd=REPO, check=False))
    add_worktree(branch, worktree, base, lock)
    dropped: dict[str, str] = {}
    candidates = list(ready)
    while True:
        merged = _merge_members(candidates, train_id, worktree)
        _settle(worktree, settle)
        run = audits(worktree, base)
        offenders = {} if run.green else audit_offenders(run, {m.branch: _changed_since(base, m.tip) for m in merged})
        if not offenders:
            break
        dropped.update(offenders)
        for m in merged:
            if m.branch in offenders:
                mark(m, offenders[m.branch])
        candidates = [m for m in merged if m.branch not in offenders]
        if not candidates:
            raise TrainError(TrainError.NOT_READY,
                             f"every member was dropped for an audit red before the gate: {'; '.join(offenders.values())}")
        rc, out = said(git.run("reset", "-q", "--hard", base, cwd=worktree,
                               check=False))   # the train's own new worktree, back to its base
        if rc:
            raise TrainError(TrainError.GIT, f"the train could not be rebuilt without {', '.join(offenders)}: {out}")
    _, head = said(git.run("rev-parse", "HEAD", cwd=worktree, check=False))
    audit_line = run.verdict or "the audits-only run printed no verdict line: the gate decides"
    if not run.green and run.verdict:
        audit_line += " — no member's path explains it: the gate (and its bisection) decides"
    name, text = train_report(train_id, branch, str(worktree), base, head, wave, merged[0].lead, k, merged, dropped,
                              audit_line)
    (reports_dir / name).write_text(text, encoding="utf-8", newline="\n")
    return branch, merged, dropped


def _settle(worktree: pathlib.Path, settle: Callable[[pathlib.Path], object] | None) -> None:
    """The settlers over the train's clean merges; one that cannot run leaves the tree as merged, which the gate judges."""
    import settle as settlers  # noqa: PLC0415  (scripts/: imported where it runs, so a reader of this module needs none)
    try:
        (settle or settlers.run)(worktree)
    except settlers.SettleError as e:
        print(f"train: settle: not settled ({e})", flush=True)


def _merge_members(members: Sequence[Ready], train_id: str, worktree: pathlib.Path) -> list[Ready]:
    """Merge `members` into the train's worktree in order (a merge commit each), each at the tip `select` merged.
    -> the members. A merge that conflicts is aborted and is TrainError CONFLICT (`select` proved it clean on this base,
    so the base or a tip moved): the lane plans the train again, and no member is dropped for it."""
    for m in members:
        rc, out = said(git.run("merge", "--no-ff", "-m", f"Train {train_id}: merge {m.branch} ({m.lead})", m.tip,
                               cwd=worktree, check=False))
        if rc:
            said(git.run("merge", "--abort", cwd=worktree, check=False))
            raise TrainError(TrainError.CONFLICT, f"{m.branch} at {m.tip[:12]}: {CONFLICT_DROP} "
                                                  f"({out.splitlines()[0] if out else 'no detail'})")
    return list(members)


def _changed_since(base: str, tip: str) -> list[str]:
    """Every path `tip` changes against `base` (the register's included: an audit reads kb/Work and DEVLOG too)."""
    rc, out = said(git.run("diff", "--name-only", f"{base}...{tip}", cwd=REPO, check=False))
    return out.splitlines() if rc == 0 else []


def fixes_of(members: Sequence[Ready], cdir: pathlib.Path) -> int:
    """The fixes a train carries: the notes its members' reports answer (reports.answered_notes over the dispatch ledger's
    groups), at least one per member."""
    groups = coord.ledger_groups(cdir)
    return sum(max(1, len(reports_mod.answered_notes(m.report, groups))) for m in members)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="action", required=True)
    p = sub.add_parser("plan", help="the READY branches and the train they make")
    p.add_argument("--n", type=int, help="the train size (default: measured_params.train_n)")
    b = sub.add_parser("build", help="build the train branch and its report")
    b.add_argument("--n", type=int)
    b.add_argument("--id", help="the train id (default: the UTC time)")
    b.add_argument("--worktree", help="the train's worktree (default: <repo>/.claude/worktrees/train-<id>)")
    b.add_argument("--members", help="comma-separated READY branches to build (a bisection's subset), instead of the plan")
    rel = sub.add_parser("release", help="publish a gated train's report (the gate must be GREEN at the train's tip)")
    rel.add_argument("train")
    q = sub.add_parser("bisect", help="the next subset to gate for a red train, or its red branch")
    q.add_argument("state", help="the bisection's state file (created from --members on the first call)")
    q.add_argument("--members", help="the red train's members, comma-separated (first call)")
    g = q.add_mutually_exclusive_group()
    g.add_argument("--green", action="store_true", help="the gate asked for last was GREEN")
    g.add_argument("--red", action="store_true", help="the gate asked for last was RED")
    r = sub.add_parser("record", help="record a train in landing_measure's train file")
    r.add_argument("train")
    r.add_argument("--outcome", choices=("green", "red"), required=True)
    r.add_argument("--bisect-gates", type=int, default=0)
    r.add_argument("--tokens", type=int)
    w = sub.add_parser("waiting", help="the READY branches waiting for a train")
    w.add_argument("--except", dest="skip", action="append", default=[])
    a = ap.parse_args(argv)
    try:
        return run_verb(a, ap)
    except TrainError as exc:
        print(f"=== TRAIN: REFUSED ({exc}) ===")
        return 2


def run_verb(a: argparse.Namespace, ap: argparse.ArgumentParser) -> int:
    """The verb `main` parsed, run; a TrainError rises to `main`, the one place it becomes an exit code."""
    cdir = coord.coord_dir(a.coord)
    if a.action in ("build", "release", "record"):
        import lane_health  # noqa: PLC0415  (a lane verb run by hand is journaled: DESIGN-landing-pipeline.md 10)
        lane_health.hand_event(cdir, f"train.py {a.action}" + (f" {a.train}" if a.action != "build" else ""))
    if a.action == "bisect":
        path = pathlib.Path(a.state)
        if path.exists():
            state = json.loads(path.read_text(encoding="utf-8"))
        elif a.members:
            ms = [m for m in a.members.split(",") if m]
            state = {"members": ms, "lo": 0, "hi": len(ms)}
        else:
            ap.error("a first bisect call needs --members")
        out = bisect_next(state, True if a.green else False if a.red else None)
        path.write_text(json.dumps(out), encoding="utf-8", newline="\n")
        print(f"RED BRANCH: {out['red']}" if "red" in out else "NOT REPRODUCED: no member is the red one"
              if out.get("unreproduced") else "GATE THESE: " + ",".join(out["ask"]))
        return 0
    if a.action == "release":
        out = release_train(a.train, coord.reports_dir())
        print(f"=== TRAIN {a.train}: RELEASED as {out.name} (DONE, gate GREEN at its tip) ===")
        return 0
    if a.action == "record":
        rec = record_outcome(cdir, a.train, a.outcome, a.bisect_gates, coord.reports_dir(), a.tokens)
        print(f"train {rec['train']}: {rec['outcome']}, {rec['gates']} gate(s) for {rec['fixes']} fix(es)")
        return 0
    reps = reports_mod.load_reports(coord.reports_dir(), cdir)
    carried = live_trains(coord.reports_dir(), tip_of, landed)
    accounts = owner_mod.Accounts.read(cdir, reps)
    ready, refused = ready_branches(reps, tip_of, landed, carried, accounts=accounts)
    if a.action == "waiting":
        for br in waiting_ready(reps, tip_of, landed, excluding=a.skip, carried=carried, accounts=accounts):
            print(br)
        return 0
    trains = measured_params.read(cdir / measured_params.TRAIN_FILE)
    n, why = (a.n, "given") if a.n else measured_params.train_n(coord.rules()["train"], trains)
    _, base = said(git.run("rev-parse", "origin/main", cwd=REPO, check=False))
    sel = select(ready, n, base, merge_in_memory)
    chosen = list(sel.chosen)
    if a.action == "plan":
        print(f"train size N={n}: {why} (account lane `{accounts.mine}`: its own branches only, kb/Work PB6759)")
        print(f"{len(ready)} READY branch(es); the train takes {len(chosen)}: " + ", ".join(c.branch for c in chosen))
        for br, w_ in {**refused, **sel.over, **{b: f"waits on {m}" for b, m in sel.waits.items()},
                       **{b: f"stale against main: {c}" for b, c in sel.stale.items()}}.items():
            print(f"  waits: {br}: {w_}")
        return 0
    if a.members:
        wanted = [m for m in a.members.split(",") if m]
        by = {r_.branch: r_ for r_ in ready}
        missing = [m for m in wanted if m not in by]
        if missing:
            raise TrainError(TrainError.NOT_READY, f"not READY branches: {', '.join(missing)}")
        chosen = [by[m] for m in wanted]
    if not chosen:
        print("=== TRAIN: NOTHING READY ===")
        return 1
    import time  # noqa: PLC0415
    tid = a.id or time.strftime("%Y%m%dT%H%M%SZ", time.gmtime())
    wt = pathlib.Path(a.worktree) if a.worktree else REPO / ".claude" / "worktrees" / f"{TRAIN_PREFIX}{tid}"
    wave = max(c.report.wave for c in chosen)
    k = 1 + sum(1 for p_ in coord.reports_dir().glob(f"w{wave}t*-report.md*"))
    branch, merged, dropped = build(chosen, tid, wt, wave, k, coord.reports_dir(), base=base)
    record_built(cdir, tid, n, merged, dropped)
    print(f"=== TRAIN {tid}: {branch} in {wt}: {len(merged)} merged, {len(dropped)} dropped; gate it ONCE: "
          f"pwsh scripts/build-local.ps1 -Priority BelowNormal, then `train.py release {tid}` ===")
    for br, w_ in dropped.items():
        print(f"  dropped: {br}: {w_}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
