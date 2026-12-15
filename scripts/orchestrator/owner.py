#!/usr/bin/env python3
"""owner.py — THE OWNING ACCOUNT OF A BRANCH (docs/rearchitecture/DESIGN-orchestrator-loop.md section 2.1).

    python scripts/orchestrator/owner.py                       # this process's account lane
    python scripts/orchestrator/owner.py --lane                # ... alone, bare (orchestrate.ps1 records it in its lock)
    python scripts/orchestrator/owner.py <report file> ...     # the owner of each report's branch, and how it was read
    python scripts/orchestrator/owner.py --claim PB#### [...] --reason "<why>"   # claim open notes for this account
    python scripts/orchestrator/owner.py --claims              # every live claim (`claim`)

THE RULE (both sessions do their orthogonal work start to finish rather than handing it back
and forth). Each account plans, implements, finishes, reviews and lands ITS OWN branches. Two accounts share one machine,
one coordination directory and one repository, so every lane of the loop (the review lane, the train lane, the landing
lane) and the planner must know whose a branch is. Without that, two accounts could each build a train of one
branch, and the later train's pending report would replace the earlier one's.

AN ACCOUNT is named by its mailbox lane (`mailbox.account_lane`, the one rule of which lane a process belongs to):
`operator` (account 2, the config dir `operator-session.json` names) or `mythos` (account 1).

THE OWNER of a branch is read from its newest fix-lane report, in this order (`Accounts.owner`):
  1. the report's ACCOUNT field (`**account:** `<lane>``, reports.ACCOUNT_FIELD). make_dispatch_specs.py renders the
     dispatching process's lane into every implementer spec, and the implementer writes it into its Status line;
     train.py writes its members' owner into a train's report; an attended report writes `Account: <lane>`;
  2. else, for a TRAIN report with no field, its members' owner: one account for every member (train.py refuses to
     build a train of two accounts' branches);
  3. else the DISPATCH LEDGER: the lane of the ledger group that IS this report's dispatch (`dispatch_ledger.record_dispatch`
     writes `lane`): the group whose slug (`w<wave><letter>`) is the report's and whose notes name the report's lead. A wave
     number alone attributes nothing: a report written under a wave id someone invented by hand, or a lead its group of that
     wave never dispatched, matches no group;
  4. else it is UNKNOWN. An unknown owner is never "mine" (PROMPT.md: no plausible default): the branch reads OWNER
     UNKNOWN, no lane of either account acts on it, and every pass says so with the remedy (write the field).
A field that names no account lane, members of two accounts, a dispatch both lanes recorded, or a report whose wave the
ledger holds but whose letter or lead no group of that wave names is UNKNOWN too, with why.

WHAT THE READERS DO WITH IT. The branch survey (prune_worktrees.live_survey) carries each row's owner; a row whose owner is
another account reads OTHER ACCOUNT, and one whose owner cannot be read reads OWNER UNKNOWN, in place of every state
someone of this account would act on (READY, WAITING FOR REVIEW, WAITING TO LAND, STOPPED, BOUNCED, DECISION: the state
it reads for its owner stays on the row). The planner treats both as in flight (no finisher over them);
the review lane, the train lane (lane_import.readiness) and the landing lane (land_lane.candidates) take no such branch and
say each one they pass over once per tick. enqueue.py reads no owner: the owner's own hand landing is
never blocked, and the solo refusal counts only this account's READY branches.
"""
from __future__ import annotations

import argparse
import dataclasses
import pathlib
import sys
from typing import Any, Callable, Iterable, Mapping

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parent / "spec"))   # work: the register `claim` reads
import coord  # noqa: E402
import reports  # noqa: E402  (ledger_slug: the slug a ledger group's report carries)
import mailbox  # noqa: E402  (account_lane: THE lane of the account a process runs under; PARTIES: the lanes)
from standard_streams import ensure_utf8  # noqa: E402

#: The survey's state of a branch another account owns, and of one whose owner cannot be read (module doc).
OTHER_ACCOUNT = "OTHER ACCOUNT"
OWNER_UNKNOWN = "OWNER UNKNOWN"
FOREIGN_STATES = (OTHER_ACCOUNT, OWNER_UNKNOWN)
#: How a report's author fixes an unknown owner: the one sentence every refusal ends with.
REMEDY = ("write `**account:** `<lane>`` into its report's Status line (`operator` is account 2, `mythos` account 1: the "
          "account that runs the branch start to finish, kb/Work PB6759)")


@dataclasses.dataclass(frozen=True)
class Owner:
    """A branch's owning account lane (None: it cannot be read) and how it was read, or why it could not be."""
    lane: str | None
    how: str


def mine(cdir: pathlib.Path, env: Mapping[str, str] | None = None) -> str:
    """The account lane this process runs under (mailbox.account_lane): the account whose lanes act on its own branches."""
    return mailbox.account_lane(cdir, dict(env) if env is not None else None)


def alert_lane(cdir: pathlib.Path, lane: str | None, say: Callable[[str], None], what: str) -> str:
    """THE ADDRESSEE OF A LANE'S ALERT: `lane`, the account lane that owns what the alert is about (a survey row's `owner`, a
    job's `account`, a train's account, or `mine` for an alert about the running account's own lane), so a driver that
    ticks both accounts' lanes in one process never mails one account about the other's branch. When `lane` is no account
    lane (None: the owner cannot be read) the alert goes to the running account's lane and `say` names `what` and that no
    owner could be read (land_lane.notify_account)."""
    if lane in mailbox.PARTIES:
        return str(lane)
    fallback = mine(cdir)
    say(f"owner: {what}: no owning account could be read ({lane!r}), so its alert goes to the running account's lane "
        f"`{fallback}`; {REMEDY}")
    return fallback


def field(lane: str) -> str:
    """The report header field naming `lane` as the owner (reports.ACCOUNT_FIELD reads it back)."""
    return f"**account:** `{lane}`"


class Accounts:
    """The owners of one pass's reports, read for the account `mine` (module doc). `groups`: the dispatch ledger's groups
    (coord.ledger_groups); `newest_of(branch)`: the newest report about a branch (a train member's), or None."""

    def __init__(self, mine: str, groups: Iterable[Mapping[str, Any]], newest_of: Callable[[str], Any | None]):
        if mine not in mailbox.PARTIES:
            raise ValueError(f"{mine!r} is no account lane ({', '.join(mailbox.PARTIES)}): a lane's owner cannot be read")
        self.mine = mine
        self.newest_of = newest_of
        self.groups = [g for g in groups if g.get("lane")]

    @classmethod
    def of(cls, mine: str, reports: Iterable[Any], groups: Iterable[Mapping[str, Any]] = ()) -> "Accounts":
        """For reports that carry their branch (reports.Report): a member's newest report is the last of the given
        reports, in their order (reports.load_reports: oldest first), that names it."""
        newest: dict[str, Any] = {}
        for r in reports:
            if getattr(r, "branch", None):
                newest[r.branch] = r
        return cls(mine, groups, newest.get)

    @classmethod
    def read(cls, cdir: pathlib.Path, reports: Iterable[Any], account: str | None = None) -> "Accounts":
        """`of` over the coordination directory's ledger, for `account` (default: this process's lane, `mine`)."""
        return cls.of(account or mine(cdir), reports, coord.ledger_groups(cdir))

    def owner(self, rep: Any, *, members: bool = True) -> Owner:
        """The owner of the branch `rep` (a reports.Report or IndexedReport) describes (module doc, steps 1 to 4)."""
        if rep.account:
            if rep.account in mailbox.PARTIES:
                return Owner(rep.account, f"its report's account field ({rep.path.name})")
            return Owner(None, f"its report's account field names `{rep.account}`, which is no account lane "
                               f"({', '.join(mailbox.PARTIES)})")
        if members and rep.members:
            got = {m: self.owner(r, members=False) if (r := self.newest_of(m)) else Owner(None, "no report names it")
                   for m in rep.members}
            lanes = {o.lane for o in got.values()}
            if None in lanes:
                bad = ", ".join(f"{m} ({o.how})" for m, o in got.items() if o.lane is None)
                return Owner(None, f"its train report has no account field and a member's owner cannot be read: {bad}")
            if len(lanes) > 1:
                return Owner(None, "its train report has no account field and its members are two accounts' ("
                             + ", ".join(f"{m}: {o.lane}" for m, o in got.items()) + ")")
            return Owner(lanes.pop(), f"its train's members ({', '.join(rep.members)})")
        slug = rep.path.name.split("-", 1)[0].lower()
        mine_ = [g for g in self.groups if reports.ledger_slug(g) == slug and rep.lead in g.get("notes", ())]
        lanes = {str(g["lane"]) for g in mine_}
        if len(lanes) == 1:
            return Owner(next(iter(lanes)), f"the dispatch ledger's lane of group {slug} ({rep.lead})")
        if lanes:
            return Owner(None, f"its report has no account field and both lanes recorded group {slug} "
                               f"({', '.join(sorted(lanes))})")
        if any(str(g.get("wave")) == str(rep.wave) for g in self.groups):
            return Owner(None, f"its report has no account field and wave {rep.wave} is in the dispatch ledger, but no group "
                               f"of it is `{slug}` with {rep.lead} among its notes: this report is no dispatch of that wave; "
                               f"stamp `**account:**` or take a wave from `alloc.py wave`")
        return Owner(None, f"its report has no account field and no dispatch-ledger group of wave {rep.wave} names a lane")

    def foreign(self, rep: Any) -> tuple[str, str] | None:
        """(OTHER_ACCOUNT or OWNER_UNKNOWN, why) when this account's lanes must not act on the branch `rep` describes, or
        None when it is this account's own. The why names the owner and how it was read, or the remedy."""
        o = self.owner(rep)
        if o.lane is None:
            return OWNER_UNKNOWN, (f"⛔ its owner cannot be read ({o.how}), so no lane of either account acts on it; "
                                   f"{REMEDY}")
        if o.lane != self.mine:
            return OTHER_ACCOUNT, (f"the `{o.lane}` account runs it, not this `{self.mine}` account ({o.how}; kb/Work PB6759)")
        return None


def passed_over(rows: Iterable[Mapping[str, Any]], acted: Iterable[str], lane: str) -> list[str]:
    """One line for each surveyed row (land_lane.row_dicts) that `lane` would act on for its owner (its `own_state` in
    `acted`) and passes over because another account owns it or its owner cannot be read: what a tick says, once
    per tick (no row is passed over without a line)."""
    acted = set(acted)
    return [f"{lane}: {r['name']}: passed over, {r['state']} ({r.get('own_state')} for its owner): {r.get('why')}"
            for r in rows if r.get("state") in FOREIGN_STATES and r.get("own_state") in acted]


def claim(cdir: pathlib.Path, ids: list[str], reason: str, status: Mapping[str, str | None], lane: str,
          allocate: Callable[[], str], reports: list[Any] | None = None) -> dict[str, Any]:
    """Record `lane`'s CLAIM on the open notes `ids`: one dispatch-ledger entry, letter `C` of a wave
    number of its own (`allocate`), `lane` and `claim: <reason>`, written by THE ledger writer. From then on another
    account's planner holds those notes (dispatch_ledger.held_by_dispatch) and its renderer refuses a group on them
    (in_flight_overlaps), while the claimant's own plan and render pass it by (is_own_claim). The claim ends as a
    dispatch does: when its notes are terminal, when it is released (`plan_wave.py --release <wave>c`), or stale after
    dispatch_ledger.STALE_DAYS. A mailed claim reaches no planner: a loop dispatches a claimed note, even
    after acknowledging one. `status` is each note's status, None for a note that does not exist."""
    import dispatch_ledger  # noqa: PLC0415
    import work  # noqa: PLC0415
    bad = [i for i in ids if status.get(i) is None or status[i] in work.TERMINAL_STATUSES]
    if bad:
        raise ValueError(f"only an open kb/Work note can be claimed: {', '.join(bad)} is missing or terminal")
    terminal = lambda n: status.get(n) in work.TERMINAL_STATUSES  # noqa: E731
    # `reports` as the planner reads them: a dispatch its report answered holds nothing there, so it refuses no claim
    held = dispatch_ledger.held_by_dispatch(cdir, list(reports or []), terminal, lane)
    taken = [f"{i} (held by {held[i]})" for i in ids if i in held]
    if taken:   # two accounts claiming one note would each hold it from the other until STALE_DAYS
        raise ValueError(f"already held, so not claimed: {'; '.join(taken)}")
    if not reason.strip():
        raise ValueError("a claim names its reason (--reason): the other account's planner prints it")
    entry, = dispatch_ledger.record_dispatch(cdir, allocate(), [{"letter": "C", "notes": list(ids), "files": [],
                                                                 "claim": reason.strip()}],
                                             terminal, lane=lane)
    return entry


def release_selector(entry: Mapping[str, Any]) -> str:
    """What `plan_wave.py --release` takes for a ledger entry: `<wave><letter>` (dispatch_ledger.release_dispatch; the
    `w`-prefixed slug matches nothing)."""
    return f"{entry['wave']}{str(entry['letter']).lower()}"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--claim", nargs="+", metavar="PB####", help="claim these open notes for this account (kb/Work "
                    "PB6792): the other account's planner and renderer leave them to this one")
    ap.add_argument("--reason", default="", help="why the claim (required with --claim)")
    ap.add_argument("--claims", action="store_true", help="list every live claim")
    ap.add_argument("--lane", action="store_true", help="print this process's account lane alone, bare (the supervisor "
                    "records it in the loop's lock as it takes the loop: coord.LOOP_LOCK)")
    ap.add_argument("reports", nargs="*", type=pathlib.Path, help="report files whose branch's owner to print")
    a = ap.parse_args(argv)
    import reports as reports_mod  # noqa: PLC0415
    cdir = coord.coord_dir(a.coord)
    me = mine(cdir)
    if a.lane:
        print(me)
        return 0
    print(f"this process runs as account lane `{me}`")
    if a.claim:
        import alloc  # noqa: PLC0415
        import work  # noqa: PLC0415
        status = {i.get("id"): i.get("status") for i in work.load()}
        try:
            e = claim(cdir, a.claim, a.reason, status, me,
                      lambda: str(alloc.allocate("wave", 1, HERE.parents[1], cdir)[0]),
                      reports_mod.load_reports(coord.reports_dir(str(cdir))))
        except ValueError as err:
            print(f"⛔ {err}")
            return 2
        print(f"CLAIMED {', '.join(e['notes'])} for `{me}` as {e['slug']}: release it with plan_wave.py --release "
              f"{release_selector(e)}")
    if a.claims:
        for g in coord.ledger_groups(cdir):
            if g.get("claim"):
                print(f"{g.get('slug')}: `{g.get('lane')}` claims {', '.join(g.get('notes', []))}: {g['claim']} "
                      f"(release: plan_wave.py --release {release_selector(g)})")
    if not a.reports:
        return 0
    accounts = Accounts.read(cdir, reports_mod.load_reports(coord.reports_dir(str(cdir))), me)
    unknown = 0
    for p in a.reports:
        rep = reports_mod.parse_report(p)
        if rep is None:
            print(f"{p}: not a fix-lane report (coord.REPORT_NAME)")
            unknown += 1
            continue
        o = accounts.owner(rep)
        unknown += o.lane is None
        print(f"{p.name}: {o.lane or OWNER_UNKNOWN} ({o.how})")
    return 1 if unknown else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
