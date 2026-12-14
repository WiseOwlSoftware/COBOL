"""THE FLEET-REPORT READER (docs/rearchitecture/DESIGN-orchestrator-loop.md section 16.3): a report
file's name (coord.REPORT_NAME), its header (the lines above the first `## ` heading), its STATUS LINE, its header
fields (branch, worktree, HEAD, base, gate run, the owning account), a train report's
members, its branch-review STAMP, the one "finished report"
predicate (Report.finished), the one order of reports (report_order), and the notes a
report answers (answered_notes, through the dispatch-ledger groups coord.ledger_groups reads).

Every reader of a report reads it here: the wave planner (plan_wave.py), the branch survey (prune_worktrees.py, through
report_index and newest_report), the landing lane, the landing check and the landing measure, review_findings.py's
stamp, progress.py and turns_by_group_size.py. A second parse of a report header anywhere is a defect: it is how one
report read as two different branches'.

This module imports only coord among the orchestrator's modules (the import DAG of section 16.10,
scripts/script_layering.py), and gate lazily, for a GATE-PENDING report's gate (Report.gate_state).
"""
from __future__ import annotations

import dataclasses
import functools
import pathlib
import re
import subprocess
import sys
import time
from typing import Any, Callable, Sequence, TypeVar

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402  (the coordination directory: REPORT_NAME, the dispatch ledger's reader)

REPO = coord.REPO

STATUS_WORD = re.compile(r"^\**(?:Status:\**)?\s*\**\s*(?P<s>DONE|READY|SPLIT|DISCHARGED|BLOCKED|NOT STARTED|GATE-PENDING)\b",
                         re.I)


#: A GATE-PENDING report's gate run: `Gate run: <run directory>`, read at a field position like
#: BRANCH_FIELD (the start of a header line, or after the template's ` · ` separator).
GATE_RUN = re.compile(r"(?im)(?:^|·)[ \t]*\**gate run:\**\s*`?([^\s`*]+)")
BRANCH = re.compile(r"\b(worktree-[A-Za-z0-9_][A-Za-z0-9_.\-]*[A-Za-z0-9_])")


#: The header's own branch FIELD — `Branch: x` (the O11 header) or `**branch:** `x`` (the report template) — which
#: names exactly the report's branch, read at a FIELD POSITION only: the start of a header line or right after the
#: template's ` · ` separator. Mid-prose `branch:` is not a field — real reports say "this branch: every file …",
#: and an unanchored rule would take `every`. BRANCH, the first `worktree-…`
#: word, is only the fallback for a header with no field (prune_worktrees.newest_report applies
#: the same field-first rule).
BRANCH_FIELD = re.compile(r"(?im)(?:^|·)[ \t]*\**branch:\**\s*`?([A-Za-z0-9_][A-Za-z0-9_.\-]*[A-Za-z0-9_])")


#: A review stamp line (review_findings.py stamp, kb/Work PB3027), placeholder or not: its reviewer label
#: `land-review-<branch>-r1` names the branch with a suffix, so the branch, worktree and head are read around it.
REVIEW_LINE = re.compile(r"^\**Review:", re.I)


#: The header's worktree: an absolute path ending `worktrees<sep><name>`, a drive path with either separator or a POSIX
#: one (never the tail of a drive path: a `/` after a word or a colon starts none). A GATE-PENDING report's relative
#: `Gate run:` is resolved against it (gate_runs.resolve_run of wave 1152), on every host.
WORKTREE = re.compile(r"([A-Za-z]:[\\/][^\s`*]*?[\\/]worktrees[\\/][A-Za-z0-9_.\-]+|(?<![\w:])/[^\s`*]*?/worktrees/"
                      r"[A-Za-z0-9_.\-]+)")


#: The combined `Base/Head: <base> / <head>` field (reports write it as `Base/Head:` or
#: `**Base / head:**`), read before either single field: its first sha is the base, its second the head.
BASE_HEAD = re.compile(r"(?im)(?:^|[·|])[ \t]*\**base[ \t]*/[ \t]*head\b:?\**[ \t]*`?([0-9a-f]{7,40})\b`?[ \t]*/[ \t]*"
                       r"`?([0-9a-f]{7,40})\b")


def sha_field(word: str) -> tuple[int, re.Pattern[str], re.Pattern[str]]:
    """(its group in BASE_HEAD, the FIELD, the fallback) for a header's `word <sha>` field, read like BRANCH_FIELD.
    The combined `Base/Head: <base> / <head>` field is read FIRST: the fallback below reads
    `Head: <base>` out of it, and three DONE branches sat 130 to 171 minutes outside the review lane as DECISION rows
    ("the report's HEAD is not a commit of this branch"). Then the field at a field position (a line's start, or after
    the template's ` · ` or a ` | ` separator: `HEAD: x`, `**head:** `x``, `· head x`), and only when no field holds it,
    the first `word <sha>` anywhere in the header (`Base x  Head y`), any case. Prose before the field must not win:
    A header can say "(reviewed head 1e7b95d95 merged in) · head 182b8124d", and an unanchored first match would read the
    predecessor's head as the report's (this rule
    changes that one and reads the heads an unanchored match missed)."""
    return ({"base": 1, "head": 2}[word],
            re.compile(r"(?im)(?:^|[·|])[ \t]*\**" + word + r"\b:?\**[ \t]*`?([0-9a-f]{7,40})\b"),
            re.compile(r"(?i)\b" + word + r"\b[:*`\s]*([0-9a-f]{7,40})\b"))


#: The header's HEAD (the branch tip the report describes: the branch survey admits a report only when this head, or a
#: head followed only by mechanical commits, is the branch's tip) and its BASE (the commit the branch was cut from: a
#: DISCHARGED report whose HEAD is its base produced no branch work, Report.finished).
HEAD, BASE = sha_field("head"), sha_field("base")


#: The header's READY STAMP (DESIGN-landing-pipeline.md section 5.2): the line `ready.py stamp` writes
#: when the gate's audits and the preflight (with its drift stage) are GREEN at a clean committed head,
#: `**ready-check:** `<head>` · audits GREEN · preflight GREEN (<n> classes)`, or when every red of them fails at the
#: branch's merge base too (the base's stamp, ready.BASE_STAMP, which names the base and the checks). Its sha is the head
#: it proved.
READY_CHECK = re.compile(r"(?im)^[ \t]*\*\*ready-check:\*\*[ \t]*`?([0-9a-f]{7,40})\b")


#: The header's ACCOUNT field: the mailbox lane of the account that dispatched the branch and runs it
#: start to finish (`**account:** `operator`` in the report template, `Account: mythos` in an attended header), read at
#: a field position like BRANCH_FIELD. The word is read as written; owner.py decides whether it names an account lane.
ACCOUNT_FIELD = re.compile(r"(?im)(?:^|·)[ \t]*\**account:\**[ \t]*`?([A-Za-z0-9_\-]+)")


#: THE LANE'S OWN LINE (docs/rearchitecture/DESIGN-landing-pipeline.md section 8.3, rule 7): the head, gate line and time
#: the landing lane wrote when it closed a tip past the report's head (`write_lane_head`). Its head is read before any
#: other head of the header: the lane writes what the lane reads, and an agent never writes this line.
LANE_LINE = re.compile(r"(?m)^\*\*Lane:\*\* head `(?P<head>[0-9a-f]{7,40})`")


#: THE LANES' TURN-BACKS (docs/rearchitecture/DESIGN-landing-pipeline.md section 7.4, TURNED BACK): the headings
#: `train.turn_split`, and nothing else, appends when a lane turns a READY report SPLIT. MERGE_CONFLICT: `train.select`
#: merged the branch onto main and it conflicts (train_lane.plan); GATE_RED: a red train's search named it
#: (train_lane.ensure_marked); AUDIT_RED: the build's audit pre-check named a path it changes (train.build);
#: TRAIN_PARKED: the lane parked a released train with commits of its own, which this member takes (`train.park_released`:
#: the section names the train's branch, PARKED_TRAIN_FIELD, its head and the commits); and the fifth, STAMP_RED: the
#: train lane's READY stamp found the report's head red with a red the branch brought (ready.attribute;
#: train_lane.ensure_stamp), written with that head
#: (`stamp_red_heading`), so the mark is an ensure. A refusal at enqueue turns no member back: the refused train stays a
#: train, STOPPED, and the review lane's refusal finisher fixes the train's branch (section 7.4). A SPLIT report whose
#: newest turn-back (`is_turn_back`) is one of these is the lanes' subject, never an implementer's own SPLIT:
#: `Report.turned_back`.
MERGE_CONFLICT = "## Train merge CONFLICT"
GATE_RED = "## Train gate RED"
AUDIT_RED = "## Train audits RED"
TRAIN_PARKED = "## Train PARKED"
TURN_BACKS = (MERGE_CONFLICT, GATE_RED, AUDIT_RED, TRAIN_PARKED)
STAMP_RED = "## Ready stamp RED"
#: The stamp's heading as `stamp_red_heading` writes it: STAMP_RED, ` at ` and the first 12 characters of the head.
STAMP_RED_LINE = re.compile(re.escape(STAMP_RED) + r" at [0-9a-f]{12}")
#: The train a `## Train PARKED` section names, on the section's first line (`train.park_released` writes it).
PARKED_TRAIN_FIELD = re.compile(r"^\*\*train:\*\* `([^`]+)`", re.M)


def stamp_red_heading(head: str) -> str:
    """The heading of the stamp's turn-back at `head` (train_lane.ensure_stamp writes it): one section per head."""
    return f"{STAMP_RED} at {head[:12]}"


def is_turn_back(line: str) -> bool:
    """THE ONE READING of a turn-back heading: a whole line that is one of TURN_BACKS, or the stamp's heading with its
    head (STAMP_RED_LINE). `turn_backs`, `parked_train` and `train.turn_split` read a heading through it."""
    return line in TURN_BACKS or STAMP_RED_LINE.fullmatch(line) is not None


def turn_backs(text: str) -> list[str]:
    """The turn-back headings (`is_turn_back`) a report's text carries, oldest first: each is a whole line."""
    return [line for line in text.splitlines() if is_turn_back(line)]


def parked_train(text: str) -> str | None:
    """The train branch whose commits a report takes: the PARKED_TRAIN_FIELD of its NEWEST turn-back section when that
    section is TRAIN_PARKED, else None."""
    lines = text.splitlines()
    at = [i for i, line in enumerate(lines) if is_turn_back(line)]
    if not at or lines[at[-1]] != TRAIN_PARKED:
        return None
    end = next((i for i in range(at[-1] + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
    m = PARKED_TRAIN_FIELD.search("\n".join(lines[at[-1] + 1:end]))
    return m.group(1) if m else None


#: The header's LEAD NOTE field (`**Lead:** <note id>`), which names the note the report's branch carries when the file
#: name's note is another (a branch cut to finish a landed note's follow-up is named for the landed note). It wins over
#: the file name: the survey reads "superseded" from the lead, and the lead must be the branch's own.
LEAD_FIELD = re.compile(r"(?im)(?:^|·)[ \t]*\**lead(?: note)?:\**[ \t]*`?(PB\d+)\b")


#: A TRAIN's report (train.py build, kb/Work PB6357): its `**Train:** `<id>`` header field, and its `## Members` section,
#: one line per member branch with the tip the train merged (`- `<branch>` (<lead>, report <file>, tip `<12 hex>`)`).
#: Read here, the one reader of a report (a train's owner is its members' owner).
TRAIN_FIELD = re.compile(r"\*\*Train:\*\* `([^`]+)`")
MEMBER_LINE = re.compile(r"^- `([^`]+)` \(", re.M)
MEMBER_TIP = re.compile(r"^- `([^`]+)` \(.*\btip `([0-9a-f]+)`\)", re.M)


def train_members(text: str) -> list[tuple[str, str | None]]:
    """[(member branch, the tip the train merged, None when its line names none)] of a train report's `## Members`."""
    members = text.split("## Members", 1)[1].split("\n## ", 1)[0] if "## Members" in text else ""
    tips = dict(MEMBER_TIP.findall(members))
    return [(m, tips.get(m)) for m in MEMBER_LINE.findall(members)]


def header_sha(fields: tuple[int, re.Pattern[str], re.Pattern[str]], header: str) -> str | None:
    if pair := BASE_HEAD.search(header):
        return pair.group(fields[0])
    m = fields[1].search(header) or fields[2].search(header)
    return m.group(1) if m else None


# THE BRANCH REVIEW'S STAMP (kb/Work PB3027; DESIGN-test-build-ci.md section 3.17.2 step 2). The read-only reviewer of a
# DONE branch writes ONE line into its report's header, through `review_findings.py stamp` and never by hand:
#   **Review:** CLEAN <reviewer> <head sha>                              the branch at that head may land
#   **Review:** FINDINGS <n> <reviewer> <head sha> <findings file>        a finisher answers them first
# A header with no parsable stamp, or one naming another head than the branch's tip, is not reviewed.
REVIEW = re.compile(r"^\**Review:\**\s*(?P<verdict>CLEAN|FINDINGS)\s+(?:(?P<n>\d+)\s+)?(?P<reviewer>[^\s`*]+)\s+"
                    r"(?P<sha>[0-9a-f]{7,40})\b(?:\s+(?P<file>\S+))?", re.M)
#: The status of a report answering a dispatch nothing ever ran for (progress.answer_orphans): no
#: worktree, branch or work, so it is no attempt at its notes (groups.failed_attempts, kb/Work PB6983).
NEVER_STARTED = "NOT STARTED"
FINISH_STATUSES = {"SPLIT", NEVER_STARTED}


@dataclasses.dataclass(frozen=True)
class Review:
    verdict: str             # CLEAN | FINDINGS
    findings: int
    reviewer: str
    sha: str                 # the head the reviewer reviewed
    file: str | None         # the findings file (FINDINGS only)

    def covers(self, tip: str | None) -> bool:
        """The stamp is about exactly this head: a commit made after the review is unreviewed work."""
        return bool(tip) and (tip.startswith(self.sha) or self.sha.startswith(tip))


def parse_review(header: str) -> Review | None:
    """The review stamp in a report's header (REVIEW), or None. The one reader: this planner (a FINDINGS stamp makes
    a finisher) and prune_worktrees.py (a DONE branch is WAITING TO LAND only under a CLEAN stamp at its tip)."""
    m = REVIEW.search(header)
    if not m or (m.group("verdict") == "FINDINGS" and not (m.group("n") and m.group("file"))):
        return None
    findings = m.group("verdict") == "FINDINGS"
    return Review(m.group("verdict"), int(m.group("n")) if findings else 0, m.group("reviewer"), m.group("sha"),
                  m.group("file") if findings else None)


@dataclasses.dataclass
class Report:
    path: pathlib.Path
    wave: int
    slug: str
    lead: str
    status: str
    notes: list[str]   # the notes the report ANSWERS: its lead, then its dispatch group's (answered_notes), never its prose's
    branch: str | None
    worktree: str | None
    head: str | None   # the commit the report describes: the header's HEAD, else the head its review stamp names (parse_report)
    review: Review | None = None
    base: str | None = None
    gate_run: str | None = None   # GATE-PENDING: the run directory of the gate its agent handed over
    account: str | None = None    # the header's ACCOUNT field as written, None when it has none
    members: tuple[str, ...] = ()  # a train report's member branches (train_members), () for any other report
    ready_check: str | None = None  # the head the READY STAMP proved (READY_CHECK), None when the header has none
    closed: tuple[str, ...] = ()   # the notes its unlanded branch flips to a terminal status (add_closed_notes), () until read
    turned_back: str | None = None  # a SPLIT report's newest turn-back heading (TURN_BACKS): a lane turned it back
    turn_backs: int = 0            # the turn-back headings the report carries: the lane's finisher job is one per turn-back
    parked_by: str | None = None   # a SPLIT report turned back under TRAIN_PARKED: the train branch whose commits it takes

    @property
    def stamped(self) -> bool:
        """The READY STAMP is about exactly this report's HEAD (ready.py stamp): a commit after the stamp is unproved."""
        return same_commit(self.ready_check, self.head)

    @property
    def ready(self) -> bool:
        """THE ONE "READY FOR A TRAIN" PREDICATE: the report says READY and its READY STAMP is at its HEAD (`stamped`):
        the implementer's branch is complete, its goldens and targeted tests pass, the gate's audits and the preflight
        are GREEN at the committed head, and the WHOLE-population gate has NOT run: the branch waits for a train
        (train.py), which gates it once with its siblings. Never `finished`: no review, landing or finisher reads it as
        DONE, and the branch survey names it READY."""
        return self.status == "READY" and self.stamped

    @property
    def unstamped(self) -> bool:
        """The report says READY and no READY STAMP is at its HEAD (written before the stamp existed, by an implementer
        that did not stamp it, or stamped at an older head): no train carries it until the train lane has stamped it
        (train_lane.ensure_stamps)."""
        return self.status == "READY" and not self.stamped

    @property
    def finished(self) -> bool:
        """THE ONE "FINISHED REPORT" PREDICATE: DONE, or DISCHARGED with branch work (a HEAD past its
        base: the note's retirement and its DEVLOG entry), or GATE-PENDING whose handed gate is GREEN at its HEAD
        (`gate_state`). The rolling wave asks it through `--finished` before it reviews a return, and
        the branch survey (prune_worktrees.lifecycle) admits only such a report to the landing states. A SPLIT, BLOCKED
        or NOT STARTED report, a GATE-PENDING one whose gate is not GREEN, or a header with no status line, is
        unfinished."""
        return (self.status == "DONE"
                or (self.status == "DISCHARGED" and bool(self.head) and not same_commit(self.head, self.base))
                or (self.status == "GATE-PENDING" and self.gate_state == "GREEN"))

    @functools.cached_property
    def gate_state(self) -> str:
        """The gate a GATE-PENDING report's agent handed over at its turn cap, read from its run
        directory (`gate_runs.resolve_run`: a relative name is the report's WORKTREE's run, never the reader's
        checkout's) through the gate's ONE reader (`gate_runs.watch`, no wait): GREEN — its verdict record is GREEN
        (exit 0) for this report's HEAD (`answers_for`: its head, or a settle commit made over it) and measured the
        commit it names as its head, its own tree, unchanged while it ran (the measured tree
        leaves out coord.NEVER_WORK, so the harness's edit of its tracked settings file is no difference); RUNNING — no
        verdict yet and the gate holds its worktree's gate lock (or has taken none yet); ENDED — any other end (RED, NOT
        RUN, BUSY, a gate that DIED, a GREEN of another head or tree), or no run named: a finisher's work. NONE for any other
        status."""
        if self.status != "GATE-PENDING":
            return "NONE"
        if not self.gate_run or not self.head:
            return "ENDED"
        import gate_runs  # noqa: PLC0415  (scripts/: the gate's own reader; heavy, so only for this status)
        run = gate_runs.resolve_run(self.gate_run, self.worktree)   # a relative name is the WORKTREE's run
        code, _ = gate_runs.watch(run, 0, gate_runs.gate_running(run))
        if code == gate_runs.AWAIT_PENDING_EXIT:
            return "RUNNING"
        rec = gate_runs.read_record(run) if code == 0 else None
        # the commit is the report's worktree's; one since pruned leaves it in the object store this checkout shares
        wheres = ([self.worktree] if self.worktree and pathlib.Path(self.worktree).is_dir() else []) + [str(REPO)]
        if not rec or not answers_for(rec, self.head, wheres[0]):
            return "ENDED"
        committed = None
        for where in wheres:
            p = subprocess.run(["git", "-C", where, "rev-parse", "--verify", "--quiet", f"{rec['head']}^{{tree}}"],
                               capture_output=True, text=True, encoding="utf-8", errors="replace")
            if p.returncode == 0 and p.stdout.strip():
                committed = p.stdout.strip()
                break
        return "GREEN" if committed and rec.get("tree") == rec.get("tree_end") == committed else "ENDED"


def same_commit(a: str | None, b: str | None) -> bool:
    """Two shas name one commit: equal, or one an abbreviation of the other (a report writes 9 or 12 characters)."""
    return bool(a) and bool(b) and (a.startswith(b) or b.startswith(a))


def answers_for(rec: dict, head: str, repo: pathlib.Path | str) -> bool:
    """THE HEADS A GATE RECORD ANSWERS FOR (DESIGN-landing-pipeline.md section 5.3): a gate launched at `head` answers
    with a record that measured it, that began there and whose built settlers committed over it (`settled_from`), or
    that measured a commit `head` reaches through settle commits alone (`settle.settled_over`, read in `repo`): a try
    that settled and ended without a verdict leaves its worktree at the settle commit, and the next try measures that
    commit with nothing left to settle."""
    measured = str(rec.get("head") or "")
    if same_commit(measured, head) or same_commit(str(rec.get("settled_from") or ""), head):
        return True
    import settle  # noqa: PLC0415  (scripts/: the settle commit's one definition)
    return bool(measured) and settle.settled_over(repo, head, measured)


def header_lines(lines: list[str]) -> list[str]:
    """A report's HEADER: its lines above the first `## ` heading (a heading on the first line does not end it). The
    one definition this planner, the branch survey and review_findings.py stamp read."""
    return lines[:next((i for i, line in enumerate(lines) if i > 0 and line.startswith("## ")), len(lines))]


def status_line(header: list[str]) -> tuple[int, str] | None:
    """(index, status) of the header's STATUS LINE: the first of its first six lines that STATUS_WORD reads
    (`Status: DONE`, `**Status:** DONE · …`, or the bare word), or None when it has none. review_findings.py stamps the
    review right under it, and refuses a header without one."""
    return next(((i, s.group("s").upper()) for i, l in enumerate(header[:6]) if (s := STATUS_WORD.match(l.strip()))),
                None)


def read_text(path: pathlib.Path) -> str:
    """THE ONE READER OF A REPORT'S TEXT: UTF-8, a byte that does not decode read as U+FFFD (an agent's report is never
    refused for one), so only an OSError (a report gone or locked) escapes it."""
    return path.read_text(encoding="utf-8", errors="replace")


def parse_report(p: pathlib.Path) -> Report | None:
    m = coord.REPORT_NAME.match(p.name)
    if not m:
        return None
    full = read_text(p)
    header = header_lines(full.splitlines())
    text = "\n".join(header)
    status = s[1] if (s := status_line(header)) else ""
    if not status and re.search(r"\bSPLIT\b", text):
        status = "SPLIT"
    # The branch is the header's own field, never a word of the review stamp: review_findings.py
    # stamps the review one line under Status, ABOVE the Branch field of an O11 header, and its reviewer label
    # `land-review-worktree-…-r1` was the header's first `worktree-…` word — a branch that does not exist, ABSENT,
    # so every reviewed branch read as landed and wave 1064's finishers were told to merge `worktree-…-r1`.
    unstamped = "\n".join(l for l in header if not REVIEW_LINE.match(l.strip()))
    b, w = BRANCH_FIELD.search(unstamped) or BRANCH.search(unstamped), WORKTREE.search(unstamped)
    review = parse_review(text)
    # THE COMMIT THE REPORT DESCRIBES: its header's HEAD field, else the head its review stamp names.
    # The reviewer stamps the report AT a head of its branch (review_findings.py stamp writes the head it reviewed), so
    # the stamp is the stronger statement of what the report covers. A header whose HEAD field gives no sha ("HEAD: see
    # the trailing commit") described no commit, and a branch reviewed CLEAN at its tip sat IN FLIGHT, then a DECISION,
    # outside the landing lane (w1136c, twice). One owner: the branch survey, the landing lane and the landing measure
    # all read this field.
    lane = LANE_LINE.search(unstamped)
    head = (lane.group("head") if lane else None) or header_sha(HEAD, unstamped) or (review.sha if review else None)
    lead = (ld.group(1) if (ld := LEAD_FIELD.search(unstamped)) else None) or m.group("lead")
    backs = turn_backs(full)
    return Report(p, int(m.group("wave")), f"w{m.group('wave')}{m.group('letter')}", lead, status,
                  [lead],
                  b.group(1) if b else None, w.group(1) if w else None,
                  head, review, header_sha(BASE, unstamped),
                  (g.group(1) if (g := GATE_RUN.search(unstamped)) else None),
                  (a.group(1) if (a := ACCOUNT_FIELD.search(unstamped)) else None),
                  tuple(m for m, _ in train_members(full)) if TRAIN_FIELD.search(text) else (),
                  (c.group(1) if (c := READY_CHECK.search(unstamped)) else None),
                  turned_back=backs[-1] if backs and status == "SPLIT" else None, turn_backs=len(backs),
                  parked_by=parked_train(full) if status == "SPLIT" else None)


LANE_STATUSES = ("DONE", "READY", "SPLIT", "DISCHARGED", "BLOCKED", "NOT STARTED", "GATE-PENDING")


def write_lane_head(path: pathlib.Path, tip: str, old_head: str, gate_line: str, commits: list[str], prose: str = "", *,
                    branch: str | None = None, worktree: str | None = None, now: float | None = None,
                    status: str = "DONE") -> None:
    """THE LANE WRITES THE REPORT'S HEAD (docs/rearchitecture/DESIGN-landing-pipeline.md section 8.3, rule 7). The
    report's status line becomes `status` (a bare status word on the first line is replaced, else the word is put above
    the header): DONE, or READY for a subject a lane turned back, which the next train gates. The LANE_LINE under it
    names `tip` and the gate's line, and `## Commits since <old head>` (from git, newest first) and `## Finisher` (the
    job's prose) are appended. `branch` and `worktree` rewrite the header's fields when the finishing job worked on
    another branch or in another worktree than the report named. An ENSURE: a report whose lane line already names `tip`
    and whose status is `status` is left as it is."""
    if status not in ("DONE", "READY"):
        raise ValueError(f"the lane writes DONE or READY, never {status!r}")
    text = read_text(path)
    header = header_lines(text.splitlines())
    lane = LANE_LINE.search("\n".join(header))
    if lane and same_commit(lane.group("head"), tip) and (s := status_line(header)) and s[1] == status:
        return
    lines = [line for line in text.splitlines() if not LANE_LINE.match(line)]
    if lines and lines[0].strip().upper() in LANE_STATUSES:
        lines[0] = status
    else:
        lines.insert(0, status)
    at = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(time.time() if now is None else now))
    lines.insert(1, f"**Lane:** head `{tip}` · gate: {' '.join(gate_line.split())[:200]} · closed {at}")
    for i in range(len(header_lines(lines))):
        if status == "READY" and STATUS_WORD.match(lines[i].strip()):
            # the inverse of a lane's turn-back (train.turn_split): each header status line it turned SPLIT reads READY
            lines[i] = re.sub(r"\bSPLIT\b", "READY", lines[i], count=1)
        if branch:
            lines[i] = BRANCH_FIELD.sub(lambda m: m.group(0).replace(m.group(1), branch), lines[i])
        if worktree:
            lines[i] = WORKTREE.sub(lambda m: worktree, lines[i])
    body = "\n".join(lines).rstrip("\n")
    body += f"\n\n## Commits since {old_head[:12]}\n\n" + ("\n".join(f"- {c}" for c in commits) or "- none") + "\n"
    if prose.strip():
        body += "\n## Finisher\n\n" + prose.strip() + "\n"
    path.write_text(body, encoding="utf-8", newline="\n")


def report_order(r: Report) -> tuple[float, int, str]:
    """THE ONE ORDER OF FIX-LANE REPORTS, oldest first: the report's write time, then its wave number,
    then its file name. Every reader that takes "the newest report" (the planner's `newest`, the branch survey's
    `newest_report`, the landing check's `report_of`, the landing measure's chain) reads this order through
    `load_reports`. The wave number is a name, not a clock: two lanes number their waves differently (date-numbered
    20261024 against serial 1157), so ordering by it first made a superseded report outrank a later one. `next_wave`
    takes the highest wave number for a different job (a number nobody has used) and is right to ignore time."""
    return (r.path.stat().st_mtime, r.wave, r.path.name)


def load_reports(reports_dir: pathlib.Path | None, coord_dir: pathlib.Path | None = None) -> list[Report]:
    """The reports in `reports_dir`, oldest first: by WRITE TIME, then wave, then file name (`report_order`). The wave
    number is no order across lanes (the loop's waves are date-numbered, the Mythos lane's
    serial, so every date-numbered report would outrank every serial one and a superseded SPLIT report would stay a
    note's newest beside a later DONE one), so it only breaks a tie. The name makes the order TOTAL: two reports of
    ONE wave written within one file-system tick tie on the first two keys (reports of different waves written in one
    tick are ordered by the second), and a tie left to `glob` takes the directory's enumeration order, which is the name on NTFS and a hash order on ext4, so a note's
    newest report, the order finishers are planned in and which of two chained finishers is the successor would differ
    between Windows and Linux. With `coord_dir`, each
    report's `notes` are completed from the dispatch ledger there (`answered_notes`): the planner passes it; the readers
    of a report's status and branch (the branch survey, the landing checks) have no use for the notes and read the lead
    alone."""
    if not reports_dir or not reports_dir.is_dir():
        return []
    groups = coord.ledger_groups(coord_dir) if coord_dir else []
    reps = [r for p in reports_dir.glob("w*-PB*-report.md") if (r := parse_report(p))]
    for r in reps:
        r.notes = answered_notes(r, groups)
    return sorted(reps, key=report_order)


def ledger_slug(g: dict[str, Any]) -> str:
    """A ledger group's report slug, `w<wave><letter>` (its report is `<slug>-<lead>-report.md`, coord.REPORT_NAME): the
    group's recorded `slug`, else the planner's own spelling."""
    return str(g.get("slug") or f"w{g['wave']}{g['letter'].lower()}").lower()


def answers(r: Report, g: dict[str, Any]) -> bool:
    """THE ONE "A DISPATCH RETURNED" PREDICATE: the report is the group's OWN (its slug, the
    ledger group's `w<wave><letter>`) and was written at or after the group's `at`. Never a report that merely NAMES
    one of the group's notes: a branch reviewer stamps its `Review:` line into the reviewed report, which moves that
    report's mtime past every later dispatch of the same notes (a review finisher's dispatch would look answered
    by the stamp on the very report it was dispatched to answer), and a report header mentions notes it does not own.
   The time bound keeps an EARLIER dispatch's report of a reused slug (two sessions planning one wave
    number) from answering this one. Both readers of "answered" call it: held_by_dispatch (the notes' hold) and
    inflight_file_sets (the group's file set). A report whose file cannot be read answers nothing: the hold is the
    safe side of a double dispatch."""
    try:
        return r.slug.lower() == ledger_slug(g) and r.path.stat().st_mtime >= g.get("at", 0.0)
    except OSError:
        return False


def answered_notes(r: Report, groups: list[dict[str, Any]]) -> list[str]:
    """THE NOTES A REPORT ANSWERS: its LEAD (the id in its file name) plus the notes of the
    dispatch-ledger group it `answers`, the notes its group was DISPATCHED with. Never the ids its header mentions: a
    header carries prose (a "not started" aside, a cross-reference, a merge note), and every note it names would be taken as
    this report's, so a DONE report that only mentions a note would put it in `awaiting landing` and a
    FINDINGS report that mentions one would have its finisher planned under it. A report no ledger group
    knows (an attended branch's) answers its lead alone."""
    return list(dict.fromkeys([r.lead, *(n for g in groups if answers(r, g) for n in g.get("notes", []))]))


def age_minutes(*paths: pathlib.Path) -> float:
    """Minutes since the newest of `paths` changed (a missing path is ignored; none present = 0, i.e. fresh): a report's
    age here (report_index), a worktree's in the branch survey (prune_worktrees.survey)."""
    stamps = []
    for p in paths:
        try:
            stamps.append(p.stat().st_mtime)
        except OSError:
            pass
    return (time.time() - max(stamps)) / 60 if stamps else 0.0


@dataclasses.dataclass
class IndexedReport:
    """A report as the BRANCH SURVEY indexes it (report_index; prune_worktrees.lifecycle reads it): the fields Report
    parsed, plus the two facts the survey adds, whether its lead note is terminal and its age. It keeps the report's
    PATH, not only its name: the landing lane hands a row's report to the review lane, which reads the file itself.
   """
    path: pathlib.Path              # the report file, <reports>/w<wave><letter>-PB<lead>-report.md
    status: str                    # DONE | SPLIT | DISCHARGED | BLOCKED | NOT STARTED | '' (parse_report)
    lead: str                       # its lead note
    lead_terminal: bool             # the lead note is landed or retired: the work reached main some other way
    age_min: float                  # minutes since the report was written
    header: str = dataclasses.field(default='', repr=False)
    review: Review | None = None    # the header's branch-review stamp (parse_review, kb/Work PB3027)
    head: str | None = None         # the header's HEAD: the branch tip the report describes (HEAD)
    finished: bool = False          # Report.finished: DONE, or DISCHARGED with a HEAD past its base
    unfinished: bool = False        # unfinished(Report): its work stopped short, so the planner continues the branch
    wave: int = 0                   # Report.wave: the wave its name carries
    account: str | None = None      # Report.account: the header's ACCOUNT field
    members: tuple[str, ...] = ()   # Report.members: a train report's member branches
    turned_back: str | None = None  # Report.turned_back: the newest turn-back heading of a SPLIT report a lane turned back
    turn_backs: int = 0             # Report.turn_backs: how many turn-back headings it carries
    parked_by: str | None = None    # Report.parked_by: the parked train whose commits it takes
    ready: bool = False             # Report.ready: READY with its stamp at its HEAD, a branch waiting for a train
    unstamped: bool = False         # Report.unstamped: READY with no stamp at its HEAD, a branch the train lane stamps

    @property
    def name(self) -> str:
        """The file name, w<wave><letter>-PB<lead>-report.md: what the survey's evidence prints."""
        return self.path.name


def unfinished(r: Report) -> bool:
    """A report whose work stopped short: SPLIT or NOT STARTED, or a GATE-PENDING one whose gate is running or ended
    other than GREEN. The planner continues its branch (plan_wave's finisher arm); the branch survey reads the same
    answer through IndexedReport.unfinished (planner_continues). A report a lane turned back (`turned_back`) did not stop
    short: the lane's own finisher job continues it (DESIGN-landing-pipeline.md section 7.4), never the planner."""
    return (r.status in FINISH_STATUSES and not r.turned_back) or r.gate_state in ("RUNNING", "ENDED")


def planner_continues(report: IndexedReport | None, open_named: tuple[str, ...]) -> bool:
    """THE PLANNER CONTINUES THIS BRANCH, so nobody else decides it: the newest report naming it is unfinished and its
    lead note is still open (plan_wave plans a finisher only for an open lead), or no report names it and its commit
    subjects name an open note (`open_named`: the WIP of a killed agent, plan_wave's unlanded-branch arm over
    inflight.unlanded_branch_notes)."""
    if report is not None:
        return report.unfinished and not report.lead_terminal
    return bool(open_named)


@dataclasses.dataclass(frozen=True)
class RefusedReport:
    """A file that looks like a fix-lane report and that coord.REPORT_NAME refuses (coord.refused_report_names): the
    lanes cannot read it, so a reader that finds one for a branch says so instead of reading the branch as unreported."""
    path: pathlib.Path
    header: str                     # its header, which names its branch as a report's does (newest_report's matching)
    message: str                    # coord.refused_report_message: its name and the name the lanes need


def refused_reports(reports_dir: pathlib.Path | None) -> list[RefusedReport]:
    """Every refused report name of `reports_dir` with its header: THE reader beside `report_index`, which reads the
    names REPORT_NAME accepts."""
    return [RefusedReport(p, "\n".join(header_lines(read_text(p).splitlines())), coord.refused_report_message(p.name))
            for p in coord.refused_report_names(reports_dir)]


def refused_branch(rep: RefusedReport) -> str | None:
    """The branch a refused report's header names as its field (BRANCH_FIELD), None when it names none."""
    b = BRANCH_FIELD.search("\n".join(l for l in rep.header.splitlines() if not REVIEW_LINE.match(l.strip())))
    return b.group(1) if b else None


def report_index(reports_dir: pathlib.Path | None, terminal: Callable[[str], bool]) -> list[IndexedReport]:
    """Every fix-lane report, oldest first, through load_reports (coord.REPORT_NAME, the status line), never a fork of
    it: a suffixed name is invisible to the survey exactly as it is to the planner. The header (up to
    the first `## ` heading, header_lines, as parse_report reads it) is where a report names its branch and
    worktree."""
    if not reports_dir or not reports_dir.is_dir():
        return []
    out = []
    for r in load_reports(reports_dir):
        header = header_lines(read_text(r.path).splitlines())
        out.append(IndexedReport(r.path, r.status, r.lead, terminal(r.lead), age_minutes(r.path), '\n'.join(header),
                                 r.review, r.head, r.finished, unfinished(r), r.wave, r.account, r.members,
                                 r.turned_back, r.turn_backs, r.parked_by, r.ready, r.unstamped))
    return out


_Headed = TypeVar('_Headed', IndexedReport, RefusedReport)   # what newest_report matches: a report that has a header

#: The branch survey's MATCHING rule (newest_report): every name after a `branch` word, a field (`Branch: x`,
#: `**branch:** `x``) or not (`(branch x)`, prose). It is NOT the header's branch field (BRANCH_FIELD, read at a field
#: position only): a header can name another branch set under it,
#: chiefly a successor's report naming its predecessor's branch, which this rule credits the report to as well.
BRANCH_MENTION = re.compile(r'(?i)\bbranch\b[\s:*`(]*([A-Za-z0-9_][\w.\-/]*[\w])')


def newest_report(reports: Sequence[_Headed], branch: str | None, path: str | None) -> _Headed | None:
    """The newest report about this branch. A header with a `branch` mention (BRANCH_MENTION: `Branch: x`,
    `**branch:** `x``, `(branch x)`) is about exactly the branch(es) it names: a header that ALSO names another
    branch, e.g. as its base or its predecessor, is not about that one (a report naming landing-lease
    as its base is not about it). A header with no branch mention is about any branch it names as a whole word, or whose worktree
    directory it names (either slash)."""
    word = re.compile(r'(?<![\w.\-/\\])' + re.escape(branch) + r'(?![\w.\-])') if branch else None
    tree = re.compile(r'worktrees[\\/]+' + re.escape(pathlib.PurePath(path).name) + r'(?![\w.\-])') if path else None
    hit = None
    for rep in reports:
        named = set(BRANCH_MENTION.findall(rep.header))
        if (branch in named) if named else any(p and p.search(rep.header) for p in (word, tree)):
            hit = rep
    return hit
