#!/usr/bin/env python3
"""subject.py — ONE STATE OF A SUBJECT: its journal, the one fold, and the one rule of a subject with nothing to land
(DESIGN-pipeline.md 5.4).

A SUBJECT is a submission (one branch's commits up to one head) or a train. Each has ONE journal, a list of `Event`s, and
ONE fold (`fold`) that answers every question about it with a typed `Subject`: its `State`, the head that state is about,
the subject that carries it, the hold over it. Every reader asks the fold; no other function derives these states from git,
reports or files (the drift test, `scripts/selftests/pipeline/subject/test_drift.py`, refuses one and names each
derivation still owed to a later build step).

THE STATES (`State`): SUBMITTED, VALIDATING, VALIDATED at H, RED at H, IN REVIEW, REVIEWED at H, TURNED BACK, IN TRAIN,
QUEUED, LANDED at H, NOTHING TO LAND, HELD, ABANDONED, CARRIED by another subject, BOUNCED, BYPASS. LANDED, NOTHING TO LAND,
ABANDONED and BYPASS are terminal: no fact changes them, and a fact after one is refused (`Refused`).

THE FACTS (`Fact`), each an `Event` with the head it is about:
    SUBMIT       a submission at H (branch, account, lane); a train's build at T with its members ({branch: head})
    VALIDATING   validation started at H              VALIDATED / RED   its verdict at H
    REVIEWING    review started at H                  REVIEWED / TURNED_BACK   its outcome at H
    CARRIED      another subject (`by`, a train or a submission) carries this one at H
    UNCARRIED    the carrier let it go (a red train dropped it, an abandoned carrier)
    QUEUED       its pull request is in the merge queue at H
    BOUNCED      the merge group refused H (`class`)
    LANDED       H is on main through the pipeline's landing
    NOTHING      the one rule (`nothing_to_land`) read H as having nothing to land (`evidence`)
    HELD / RELEASED   a hold (`why`) of one cause (`cause`, HOLD_CAUSES: HAND by default) over whatever state the
                      subject is in, and the release of that cause's hold
    CLAIMED      a person claimed the subject for one account (`account`, `why`): its account from now on, and the
                 release of its OWNER UNKNOWN hold
    ABANDONED    an abandon record names H
    BYPASS       H reached main by a merge that was no journaled train (`pr`)

THE RULES OF THE FOLD:
  * A subject carried by another (CARRIED) is IN TRAIN when its carrier is a train, else CARRIED; its state follows its
    carrier's (`fold`'s `carriers`): QUEUED while the carrier is queued, and LANDED AT THE HEAD THE CARRIER CARRIED once
    the carrier lands (H1): a commit past that head is no part of it, and is a new submission.
  * A subject is carried by at most ONE live carrier: a second CARRIED while one carrier is live is refused, so one member
    cannot ride two trains, and two landings of one member cannot both be journaled.
  * A carrier that ends without landing (RED, ABANDONED, BOUNCED) returns the subject to the state it had before it was
    carried; UNCARRIED does the same for one member.
  * A subject has one owning account: its SUBMIT's `account`, replaced by each CLAIMED (`Subject.account`).
  * Holds are by cause (`Subject.holds`: {cause: why}): HAND, the operator's (`pipeline hold`); OWNER_UNKNOWN, a subject
    no account owns (owner.py); QUOTA, an account above its quota line (quota.py). A hold of a cause replaces that
    cause's hold, a release of a cause ends it, and the subject is HELD while any hold stands. A QUOTA hold holds what
    spends the account's quota and no validation (`holds_validation`).
  * "Nothing to land" is one rule (`nothing_to_land`): the merge of H into main leaves main's tree as it is, or changes
    it only by DEVLOG entries main already carries or by deleting a stamped entry no landing may delete. An ancestor of
    main is one such head (its merge is main itself). A subject the rule reads so is NOTHING TO LAND, never validated,
    trained or queued.

THE JOURNAL (`Journal`): one JSON object per line, one file per subject under `<coord>/pipeline/subjects/`, appended
through the one opener of a shared file (`detached.open_shared_text`). `Journal.record` folds the journal with the new
fact and refuses (`Refused`) a fact the fold does not admit, so the journal never holds a transition the fold rejects.

THE OLD LANES' STATE. Until the switch-over the lanes of `DESIGN-landing-pipeline.md` write their state in their own files
(fix-lane reports, train reports, abandon records). `scripts/pipeline/lane_import.py` is THE ONE ADAPTER that reads them
into events for this fold; section 9's `pipeline import` replaces it, and no other module reads those files to decide a
subject's state.
"""
from __future__ import annotations

import dataclasses
import datetime as dt
import enum
import json
import pathlib
import re
import subprocess
import sys
from collections.abc import Callable, Mapping, Sequence
from typing import Any, Protocol

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
for _p in (REPO / "scripts", REPO / "scripts" / "orchestrator"):
    if str(_p) not in sys.path:
        sys.path.append(str(_p))

from pipeline import git as door  # noqa: E402  (scripts/pipeline/: the one door to git)
from reports import same_commit  # noqa: E402  (scripts/orchestrator/: THE rule of two names of one commit)

MAIN = "origin/main"


class State(str, enum.Enum):
    """Every state a submission or a train can be in (DESIGN-pipeline.md 5.4)."""
    SUBMITTED = "SUBMITTED"
    VALIDATING = "VALIDATING"
    VALIDATED = "VALIDATED"
    RED = "RED"
    IN_REVIEW = "IN REVIEW"
    REVIEWED = "REVIEWED"
    TURNED_BACK = "TURNED BACK"
    IN_TRAIN = "IN TRAIN"
    CARRIED = "CARRIED"
    QUEUED = "QUEUED"
    BOUNCED = "BOUNCED"
    LANDED = "LANDED"
    NOTHING_TO_LAND = "NOTHING TO LAND"
    HELD = "HELD"
    ABANDONED = "ABANDONED"
    BYPASS = "BYPASS"


#: The states no fact leaves: the subject's work is on main, or no one will land it.
TERMINAL = frozenset({State.LANDED, State.NOTHING_TO_LAND, State.ABANDONED, State.BYPASS})
#: The states in which a subject's head is on main.
ON_MAIN = frozenset({State.LANDED, State.NOTHING_TO_LAND, State.BYPASS})


#: THE CAUSES OF A HOLD (module doc, THE RULES OF THE FOLD).
HAND, OWNER_UNKNOWN, QUOTA = "hand", "OWNER UNKNOWN", "QUOTA"
HOLD_CAUSES = (HAND, OWNER_UNKNOWN, QUOTA)


class Kind(str, enum.Enum):
    SUBMISSION = "submission"
    TRAIN = "train"
    INTEGRATION = "integration"   # a hand integration's branch (DESIGN-landing-pipeline.md 6.2): a carrier by its name


class Fact(str, enum.Enum):
    SUBMIT = "submit"
    VALIDATING = "validating"
    VALIDATED = "validated"
    RED = "red"
    REVIEWING = "reviewing"
    REVIEWED = "reviewed"
    TURNED_BACK = "turned-back"
    CARRIED = "carried"
    UNCARRIED = "uncarried"
    QUEUED = "queued"
    BOUNCED = "bounced"
    LANDED = "landed"
    NOTHING = "nothing"
    HELD = "held"
    RELEASED = "released"
    CLAIMED = "claimed"
    ABANDONED = "abandoned"
    BYPASS = "bypass"


#: The state each progress fact leaves (the facts that change the progress state directly).
_PROGRESS: Mapping[Fact, State] = {
    Fact.SUBMIT: State.SUBMITTED,
    Fact.VALIDATING: State.VALIDATING,
    Fact.VALIDATED: State.VALIDATED,
    Fact.RED: State.RED,
    Fact.REVIEWING: State.IN_REVIEW,
    Fact.REVIEWED: State.REVIEWED,
    Fact.TURNED_BACK: State.TURNED_BACK,
    Fact.QUEUED: State.QUEUED,
    Fact.BOUNCED: State.BOUNCED,
    Fact.LANDED: State.LANDED,
    Fact.NOTHING: State.NOTHING_TO_LAND,
    Fact.ABANDONED: State.ABANDONED,
    Fact.BYPASS: State.BYPASS,
}


class Refused(ValueError):
    """A fact the fold does not admit for the subject's journal as it stands."""


@dataclasses.dataclass(frozen=True)
class Event:
    """One fact of a subject's journal: the fact, the head it is about, when it was recorded, and its fields (`by`: the
    carrier; `why`: a hold's or an abandon's reason; `evidence`: the nothing-to-land rule's words; `members`: a train's
    {branch: head}; `branch`, `account`, `kind`, `notes`: a submission's; `cause`: a hold's; `pr`, `class`)."""
    fact: Fact
    head: str | None = None
    at: str = ""
    data: Mapping[str, Any] = dataclasses.field(default_factory=dict)

    def to_json(self) -> str:
        return json.dumps({"fact": self.fact.value, "head": self.head, "at": self.at, **dict(self.data)},
                          sort_keys=True, ensure_ascii=False)

    @staticmethod
    def from_json(line: str) -> "Event":
        raw = json.loads(line)
        return Event(Fact(raw.pop("fact")), raw.pop("head", None), raw.pop("at", ""), raw)


@dataclasses.dataclass(frozen=True)
class Subject:
    """The fold's answer about one subject. `state`: what it is now (HELD while a hold stands; `progress` is the state
    under the hold). `head`: the head `state` is about. `carrier`: the subject that carries it (a train when IN TRAIN).
    `landed_head`: the head that reached main (LANDED, NOTHING TO LAND, BYPASS), else None. `holds`: each standing hold
    by its cause, `held` their reasons in one line (None with none). `account`: the account lane that owns it (None:
    none could be read). `notes`: the kb/Work notes it answers or closes, as its submission names them.
    `evidence`: the words of the fact that set the state (the nothing-to-land rule's, an abandon's, a bounce's class).
    `lane`: the kind of submission an old lane's report made (its SUBMIT's `lane`: lane_import's READY_LANE, OWN_LANE,
    STOPPED_LANE), '' for any other subject."""
    id: str
    kind: Kind
    state: State
    progress: State
    head: str | None
    branch: str | None = None
    carrier: str | None = None
    landed_head: str | None = None
    held: str | None = None
    evidence: str = ""
    members: Mapping[str, str] = dataclasses.field(default_factory=dict)
    lane: str = ""
    account: str | None = None
    holds: Mapping[str, str] = dataclasses.field(default_factory=dict)
    notes: tuple[str, ...] = ()

    @property
    def holds_validation(self) -> Mapping[str, str]:
        """The holds that stop validation: every hold but QUOTA (validation spends no quota)."""
        return {c: w for c, w in self.holds.items() if c != QUOTA}

    @property
    def terminal(self) -> bool:
        return self.progress in TERMINAL

    @property
    def on_main(self) -> bool:
        return self.progress in ON_MAIN

    def covers(self, tip: str | None) -> bool:
        """Whether `tip` is the head this subject is about: a tip past it is a new submission (H1)."""
        return bool(tip and self.head and same_commit(tip, self.head))


def _carrier_end(carrier: Subject | None) -> State | None:
    """What a carrier's state means for what it carries: QUEUED or LANDED follow it; a carrier that ended without landing
    (RED, BOUNCED, ABANDONED, TURNED BACK) lets it go (None, with `_released` True); any other is still carrying."""
    if carrier is None:
        return None
    if carrier.progress in (State.LANDED, State.BYPASS):
        return State.LANDED
    if carrier.progress == State.NOTHING_TO_LAND:
        return State.NOTHING_TO_LAND
    if carrier.progress == State.QUEUED:
        return State.QUEUED
    return None


def _released(carrier: Subject | None) -> bool:
    return carrier is not None and carrier.progress in (State.RED, State.BOUNCED, State.ABANDONED, State.TURNED_BACK)


def fold(subject_id: str, events: Sequence[Event], carriers: Mapping[str, Subject] | None = None, *,
         strict: bool = False) -> Subject:
    """THE ONE FOLD: the state of the subject `subject_id` from its journal `events` (oldest first) and the folded state
    of every subject that carries it (`carriers`: {id: Subject}; a carrier not given is read as still carrying). With
    `strict`, a fact the fold does not admit raises `Refused`; otherwise it is skipped, so a reader never fails on a
    journal another writer appended to (the writer, `Journal.record`, folds strictly)."""
    carriers = carriers or {}
    kind = Kind.SUBMISSION
    progress: State | None = None
    head: str | None = None
    branch: str | None = None
    carrier: str | None = None
    landed: str | None = None
    holds: dict[str, str] = {}
    evidence = ""
    members: dict[str, str] = {}
    lane = ""
    account: str | None = None
    notes: tuple[str, ...] = ()
    before_carried: tuple[State, str | None] | None = None

    def refuse(why: str) -> None:
        if strict:
            raise Refused(f"{subject_id}: {why}")

    def settle() -> None:
        """Apply the carrier's own end (`carriers`): it landed, so this subject landed at the head it carried; it ended
        without landing, so this subject is back in the state it had before it was carried."""
        nonlocal progress, head, carrier, landed, evidence, before_carried
        if carrier is None:
            return
        c = carriers.get(carrier)
        if (follows := _carrier_end(c)) is not None:
            progress = follows
            if follows in ON_MAIN:
                landed = head
                evidence = f"carried by {carrier} at {(head or '')[:12]}, which reached main"
                carrier, before_carried = None, None
        elif _released(c):
            progress, head = before_carried or (State.SUBMITTED, head)
            evidence = f"{carrier} ended {c.progress.value} without landing it"
            carrier, before_carried = None, None

    for e in events:
        settle()
        f = e.fact
        if progress is None and f != Fact.SUBMIT:
            refuse(f"{f.value} before the subject was submitted")
            if strict or f not in (Fact.LANDED, Fact.NOTHING, Fact.BYPASS, Fact.ABANDONED):
                continue
        if progress in TERMINAL and f not in (Fact.HELD, Fact.RELEASED, Fact.CLAIMED):
            refuse(f"{f.value} after {progress.value}")
            continue
        if f == Fact.SUBMIT:
            if progress is not None:
                refuse("submitted twice: a commit past the head is a new submission")
                continue
            kind = Kind(e.data.get("subject_kind", Kind.SUBMISSION.value))
            branch = e.data.get("branch")
            members = dict(e.data.get("members") or {})
            lane = str(e.data.get("lane") or "")
            account = str(e.data["account"]) if e.data.get("account") else None
            notes = tuple(str(n) for n in e.data.get("notes") or ())
            progress, head = State.SUBMITTED, e.head
        elif f == Fact.HELD:
            holds[str(e.data.get("cause") or HAND)] = str(e.data.get("why") or "held")
        elif f == Fact.RELEASED:
            holds.pop(str(e.data.get("cause") or HAND), None)
        elif f == Fact.CLAIMED:
            account = str(e.data.get("account") or "") or None
            holds.pop(OWNER_UNKNOWN, None)
        elif f == Fact.CARRIED:
            if carrier is not None:
                refuse(f"carried by {e.data.get('by')} while {carrier} carries it")
                continue
            before_carried = (progress or State.SUBMITTED, head)
            carrier = str(e.data.get("by") or "")
            kind_of = e.data.get("carrier_kind", Kind.TRAIN.value)
            progress = State.IN_TRAIN if kind_of == Kind.TRAIN.value else State.CARRIED
            head = e.head or head
        elif f == Fact.UNCARRIED:
            if carrier is None:
                refuse("uncarried while no subject carries it")
                continue
            progress, head = before_carried or (State.SUBMITTED, head)
            carrier, before_carried = None, None
        else:
            if carrier is not None and f not in (Fact.ABANDONED, Fact.BYPASS, Fact.NOTHING, Fact.LANDED):
                refuse(f"{f.value} while {carrier} carries it: its carrier's facts decide it")
                continue
            progress = _PROGRESS[f]
            head = e.head or head
            if f in (Fact.LANDED, Fact.NOTHING, Fact.BYPASS):
                landed = head
            evidence = str(e.data.get("evidence") or e.data.get("why") or e.data.get("class") or "")
            if f in (Fact.LANDED, Fact.NOTHING, Fact.BYPASS, Fact.ABANDONED):
                carrier, before_carried = None, None
    settle()
    if progress is None:
        progress = State.SUBMITTED
    held = "; ".join(holds.values()) if holds else None
    state = State.HELD if held is not None and progress not in TERMINAL else progress
    return Subject(subject_id, kind, state, progress, head, branch, carrier, landed, held, evidence, members, lane,
                   account, dict(holds), notes)


def fold_all(journals: Mapping[str, Sequence[Event]]) -> dict[str, Subject]:
    """Every subject of `journals` ({id: events}) folded, each carrier before what it carries (a carrier's carrier first;
    a cycle is read as still carrying)."""
    out: dict[str, Subject] = {}
    visiting: set[str] = set()

    def one(sid: str) -> Subject:
        if sid in out:
            return out[sid]
        visiting.add(sid)
        events = journals[sid]
        by = {str(e.data.get("by")) for e in events if e.fact == Fact.CARRIED}
        carriers = {c: one(c) for c in by if c in journals and c not in visiting}
        visiting.discard(sid)
        out[sid] = fold(sid, events, carriers)
        return out[sid]

    for sid in journals:
        one(sid)
    return out


# ── the journal ─────────────────────────────────────────────────────────────────────────────────────────────────────
SUBJECTS_DIR = pathlib.Path("pipeline") / "subjects"
_UNSAFE = re.compile(r"[^A-Za-z0-9._-]")


def journal_path(coord_dir: pathlib.Path, subject_id: str) -> pathlib.Path:
    """`<coord>/pipeline/subjects/<id>.jsonl`, the id made a file name (every character but letters, digits, `.`, `_` and
    `-` as `~<hex>`), so `a/b` and `a~2fb` never share a file."""
    safe = _UNSAFE.sub(lambda m: "".join(f"~{b:02x}" for b in m.group(0).encode("utf-8")), subject_id.replace("~", "~7e"))
    return coord_dir / SUBJECTS_DIR / f"{safe}.jsonl"


@dataclasses.dataclass(frozen=True)
class Journal:
    """One subject's journal file."""
    coord_dir: pathlib.Path
    subject_id: str

    @property
    def path(self) -> pathlib.Path:
        return journal_path(self.coord_dir, self.subject_id)

    def events(self) -> list[Event]:
        try:
            text = self.path.read_text(encoding="utf-8")
        except FileNotFoundError:
            return []
        return [Event.from_json(line) for line in text.splitlines() if line.strip()]

    def record(self, event: Event, carriers: Mapping[str, Subject] | None = None) -> Subject:
        """Append `event` when the fold admits it (`fold`, strict), and return the subject's new state; `Refused`
        otherwise, with nothing written."""
        from detached import open_shared_text  # noqa: PLC0415  (scripts/: THE one opener of a shared file)
        if not event.at:
            event = dataclasses.replace(event, at=dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"))
        new = fold(self.subject_id, [*self.events(), event], carriers, strict=True)
        self.path.parent.mkdir(parents=True, exist_ok=True)
        with open_shared_text(self.path) as fh:
            fh.write(event.to_json() + "\n")
        return new


_ENCODED = re.compile(r"(?:~[0-9a-f]{2})+")


def subject_id_of(path: pathlib.Path) -> str:
    """The subject id a journal's file name encodes (`journal_path`, read back)."""
    return _ENCODED.sub(lambda m: bytes.fromhex(m.group(0).replace("~", "")).decode("utf-8"), path.stem)


def journals(coord_dir: pathlib.Path) -> list[Journal]:
    """Every subject's journal under `coord_dir`, in id order."""
    d = coord_dir / SUBJECTS_DIR
    return sorted((Journal(coord_dir, subject_id_of(p)) for p in d.glob("*.jsonl")), key=lambda j: j.subject_id)


def submission_id(branch: str, head: str) -> str:
    """A submission's id: its branch and the head it was submitted at; a commit past that head is a new submission."""
    return f"{branch}@{head[:12]}"


# ── THE ONE RULE OF NOTHING TO LAND ─────────────────────────────────────────────────────────────────────────────────────
#: The DEVLOG/ files of main's tree, keyed by that tree's id: read once per tree.
_MAIN_LOG: dict[str, dict[str, str]] = {}


def nothing_to_land(rev: str, repo: pathlib.Path | str | None = None, main_tree: str | None = None,
                    main: str = MAIN) -> str | None:
    """THE ONE RULE OF A SUBJECT WITH NOTHING TO LAND: None when merging `rev` (a branch, a ref or a commit) into `main`
    would land work, else the evidence that it would not ('' when the merge leaves main's tree exactly as it is: a
    head on main, or one whose work main received by other commits). THE MERGE IS THE LANDING'S OWN, git's own
    (git_merge.merged_tree). A merge that changes main's tree lands nothing when every change is a DEVLOG entry: an
    entry it adds that main's log already carries (devlog.carrier_of: the same work stamped by the landing that carried
    it, a pending entry whose landing main stamped), or a stamped entry it deletes, which no landing may do (devlog.py
    check). Any git failure (unrelated histories, a conflict, a missing ref) is None: an unproven landing never reads
    landed. `main_tree`: main's tree id when the caller has read it."""
    import devlog  # noqa: PLC0415  (scripts/: THE rule of an entry already carried)
    import git_merge  # noqa: PLC0415  (scripts/: THE merge the landing makes)
    repo = repo or REPO
    tree = git_merge.merged_tree(repo, [main, rev])
    base = main_tree or door.run("rev-parse", "--verify", "--quiet", f"{main}^{{tree}}", cwd=repo,
                                 check=False).stdout.strip()
    if not tree or not base:
        return None
    if tree == base:
        return ""
    diff = door.run("diff", "--name-status", "--no-renames", base, tree, cwd=repo, check=False)
    changes = [line.split("\t", 1) for line in diff.stdout.splitlines() if line.strip()]
    if diff.returncode or not changes or any(len(c) != 2 or not c[1].startswith(f"{devlog.DIR}/") for c in changes):
        return None
    if base not in _MAIN_LOG:
        _MAIN_LOG.clear()
        _MAIN_LOG[base] = {n: t for n, t in devlog.commit_files(pathlib.Path(repo), main)[0].items() if devlog.key_of(n)}
    log = _MAIN_LOG[base]
    said = []
    for status, path in changes:
        name = path[len(devlog.DIR) + 1:]
        if status == "D" and devlog.key_of(name):
            said.append(f"it deletes {path}, a stamped entry no landing may delete")
            continue
        if status != "A" or not (devlog.key_of(name) or devlog.PENDING_NAME.match(name)):
            return None
        shown = door.run("show", f"{tree}:{path}", cwd=repo, check=False)
        if shown.returncode or (old := devlog.carrier_of(shown.stdout, log)) is None:
            return None
        said.append(f"it adds {path}, whose work main carries as {devlog.DIR}/{old}")
    return "merging it into main changes only DEVLOG entries: " + "; ".join(said)


def landed(branch: str, repo: pathlib.Path | str | None = None) -> bool:
    """Whether the local branch `branch` has nothing to land (`nothing_to_land` of `refs/heads/<branch>`): its tip is
    on main, or merging it into main lands nothing. Such a branch is no READY branch, is never stamped and rides no
    train, whatever its report says."""
    return nothing_to_land(f"refs/heads/{branch}", repo) is not None


# ── THE ANCESTRY OF THE OLD LANES' CARRIAGE ─────────────────────────────────────────────────────────────────────────────
#: A git runner in the door's shape: the arguments after `git` -> the finished process, unchecked. Each reader passes the
#: door bound to its repository (`functools.partial(git.run, cwd=<repo>, check=False)`, DESIGN-pipeline.md 5.7) or its
#: test's planted one, so these rules read the world the reader reads.
Git = Callable[..., subprocess.CompletedProcess]


def contains(carrier: str, rev: str, git: Git) -> bool:
    """Whether `carrier` (main, a train's branch, a successor that merged `rev`, a later head of one line) holds the commit
    `rev` itself: the same commit, or an ancestor of it. THE one ancestry test of the old lanes' carriage, which a CARRIED
    fact records once the lanes journal it. It says nothing of work main received as other commits (that is
    `nothing_to_land`'s); a question git cannot answer is False."""
    return carrier == rev or git("merge-base", "--is-ancestor", rev, carrier).returncode == 0


def landed_at(head: str, git: Git, main: str = MAIN) -> str | None:
    """When `head` reached `main`: the commit time (ISO 8601) of the first first-parent commit of main that holds it
    (`contains`), the merge that landed it; None when main does not hold it (its LANDED event carries the time once the
    landing journals it)."""
    if not contains(main, head, git):
        return None
    p = git("log", "--first-parent", "--ancestry-path", "--reverse", "--format=%cI", f"{head}..{main}")
    first = p.stdout.strip().splitlines()[0] if p.returncode == 0 and p.stdout.strip() else ""
    return first or None


def shares_unlanded(base: str, a: str, b: str, git: Git) -> bool:
    """Whether the commits `a` and `b` share a commit `base` lacks: a merge base of the two that `base` does not hold
    (`contains`), so the two are one line of work no train has landed. Two commits with no common ancestor share nothing;
    a question git cannot answer is False."""
    p = git("merge-base", "--all", a, b)
    if p.returncode != 0:
        return False
    return any(git("merge-base", "--is-ancestor", m, base).returncode == 1 for m in p.stdout.split())


#: A commit id, full or abbreviated, as `held` tells one from a name.
_HEX = re.compile(r"[0-9a-f]{4,40}")


class Graph(Protocol):
    """The batched ancestry graph `held` reads (git_batch.Ancestry): every commit beyond main that a set of tips reach,
    read once for all of them."""
    def beyond(self, commit: str) -> frozenset[str]: ...
    def sha(self, name: str) -> str | None: ...


def held(carrier: str, rev: str, graph: Graph) -> bool:
    """THE BATCHED FORM OF `contains`, for many pairs over ONE ancestry graph (`git_batch.Ancestry.read`: one resolve and
    one `git log` of every tip beyond main; each pair is then read from memory, never one git process per pair): `rev`
    (a commit id, full or abbreviated, or a name the graph resolved) is one of the commits `carrier` reaches beyond main,
    the same commit included. A commit main holds is held by nothing here: whether main has a head's work is
    `nothing_to_land`'s question, never a carriage."""
    if not rev:
        return False
    beyond = graph.beyond(carrier)
    if rev in beyond:
        return True
    if _HEX.fullmatch(rev):
        return len(rev) < 40 and any(c.startswith(rev) for c in beyond)
    full = graph.sha(rev)
    return bool(full) and full in beyond



def carries(carrier: tuple[str, Kind], subject_: tuple[str, Kind], graph: Graph) -> bool:
    """THE CARRIAGE RULE of the old lanes' ancestry, as the survey and the planner read it: the carrier at the tip
    `carrier[0]` carries the subject at `subject_[0]` when it holds that commit (`held`) and is not the same commit, so
    two names for one commit carry nothing (two finished branches at one commit would each carry the other, and neither
    would land). A carrier by construction (a train, a hand integration: it exists to carry) carries a subject of another
    kind at its very commit (an integration cut at that commit); two of one kind there carry nothing."""
    (ctip, ckind), (tip, kind) = carrier, subject_
    if not ctip or not tip or not held(ctip, tip, graph):
        return False
    if not same_commit(ctip, tip):
        return True
    return ckind in (Kind.TRAIN, Kind.INTEGRATION) and kind != ckind


def self_check() -> list[str]:
    """Findings of the module's own invariants: every state is reached by a fact or by a carrier's end."""
    reached = set(_PROGRESS.values()) | {State.IN_TRAIN, State.CARRIED, State.HELD}
    return [f"State.{s.name} is reached by no fact" for s in State if s not in reached]
