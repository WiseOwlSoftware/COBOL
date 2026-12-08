#!/usr/bin/env python3
"""owner.py — THE OWNING ACCOUNT OF A BRANCH (kb/Work PB6759; docs/rearchitecture/DESIGN-orchestrator-loop.md section 2.1).

    python scripts/orchestrator/owner.py                       # this process's account lane
    python scripts/orchestrator/owner.py <report file> ...     # the owner of each report's branch, and how it was read
    python scripts/orchestrator/owner.py --claim PB#### [...] --reason "<why>"   # claim open notes for this account
    python scripts/orchestrator/owner.py --claims              # every live claim (`claim`, kb/Work PB6792)

THE RULE (owner 2026-12-04: "Why can't both sessions do their orthogonal work start to finish rather than handing it back
and forth"). Each account plans, implements, finishes, reviews and lands ITS OWN branches. Two accounts share one machine,
one coordination directory and one repository, so every lane of the loop (the review lane, the train lane, the landing
lane) and the planner must know whose a branch is. Until this module they did not: account 2's train lane built
`train-20261205T001210Z` from account 1's branch `worktree-wf_37bfdf80-1fa-1` one second after account 1 built its own
train of it, and its pending report replaced account 1's (kb/Work PB6759 addendum 2026-12-05).

AN ACCOUNT is named by its mailbox lane (`mailbox.account_lane`, the one rule of which lane a process belongs to, kb/Work
PB4190, PB6094): `operator` (account 2, the config dir `operator-session.json` names) or `mythos` (account 1).

THE OWNER of a branch is read from its newest fix-lane report, in this order (`Accounts.owner`):
  1. the report's ACCOUNT field (`**account:** `<lane>``, reports.ACCOUNT_FIELD). make_dispatch_specs.py renders the
     dispatching process's lane into every implementer spec, and the implementer writes it into its Status line;
     train.py writes its members' owner into a train's report; an attended report writes `Account: <lane>`;
  2. else, for a TRAIN report with no field, its members' owner: one account for every member (train.py refuses to
     build a train of two accounts' branches);
  3. else the DISPATCH LEDGER: the lane its wave's groups were recorded under (`dispatch_ledger.record_dispatch` writes
     `lane`), when every group of that wave names the same lane;
  4. else it is UNKNOWN. An unknown owner is never "mine" (PROMPT.md: no plausible default): the branch reads OWNER
     UNKNOWN, no lane of either account acts on it, and every pass says so with the remedy (write the field).
A field that names no account lane, members of two accounts, or a wave both lanes recorded is UNKNOWN too, with why.

WHAT THE READERS DO WITH IT. The branch survey (prune_worktrees.live_survey) carries each row's owner; a row whose owner is
another account reads OTHER ACCOUNT, and one whose owner cannot be read reads OWNER UNKNOWN, in place of every state
someone of this account would act on (READY, WAITING FOR REVIEW, WAITING TO LAND, STOPPED, BOUNCED, DECISION: the state
it reads for its owner stays on the row). The planner treats both as in flight (no finisher over them, kb/Work PB6059);
the review lane, the train lane (train.ready_branches) and the landing lane (land_lane.candidates) take no such branch and
say each one they pass over once per tick (kb/Work PB6757). enqueue.py reads no owner: the owner's own hand landing is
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
sys.path.insert(0, str(HERE.parent / "spec"))   # work: the register `claim` reads (kb/Work PB6792 review R3-1)
import coord  # noqa: E402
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
        self.wave_lanes: dict[str, set[str]] = {}
        for g in groups:
            if g.get("lane"):
                self.wave_lanes.setdefault(str(g.get("wave")), set()).add(str(g["lane"]))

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
        lanes = self.wave_lanes.get(str(rep.wave), set())
        if len(lanes) == 1:
            return Owner(next(iter(lanes)), f"the dispatch ledger's lane of wave {rep.wave}")
        if lanes:
            return Owner(None, f"its report has no account field and both lanes recorded wave {rep.wave} "
                               f"({', '.join(sorted(lanes))})")
        return Owner(None, f"its report has no account field and no dispatch-ledger group of wave {rep.wave} names a lane")

    def foreign(self, rep: Any) -> tuple[str, str] | None:
        """(OTHER_ACCOUNT or OWNER_UNKNOWN, why) when this account's lanes must not act on the branch `rep` describes, or
        None when it is this account's own. The why names the owner and how it was read, or the remedy."""
        o = self.owner(rep)
        if o.lane is None:
            return OWNER_UNKNOWN, (f"⛔ its owner cannot be read ({o.how}): no lane of either account acts on it, never "
                                   f"a default to this one; {REMEDY}")
        if o.lane != self.mine:
            return OTHER_ACCOUNT, (f"account lane `{o.lane}` owns it ({o.how}), and this is `{self.mine}`'s: that account "
                                   "runs it start to finish (kb/Work PB6759)")
        return None


def passed_over(rows: Iterable[Mapping[str, Any]], acted: Iterable[str], lane: str) -> list[str]:
    """One line for each surveyed row (land_lane.row_dicts) that `lane` would act on for its owner (its `own_state` in
    `acted`) and passes over because another account owns it or its owner cannot be read: what a tick says, once
    per tick (kb/Work PB6757: no row is passed over without a line)."""
    acted = set(acted)
    return [f"{lane}: {r['name']}: passed over, {r['state']} ({r.get('own_state')} for its owner): {r.get('why')}"
            for r in rows if r.get("state") in FOREIGN_STATES and r.get("own_state") in acted]


def claim(cdir: pathlib.Path, ids: list[str], reason: str, status: Mapping[str, str | None], lane: str,
          allocate: Callable[[], str], reports: list[Any] | None = None) -> dict[str, Any]:
    """Record `lane`'s CLAIM on the open notes `ids` (kb/Work PB6792): one dispatch-ledger entry, letter `C` of a wave
    number of its own (`allocate`), `lane` and `claim: <reason>`, written by THE ledger writer. From then on another
    account's planner holds those notes (dispatch_ledger.held_by_dispatch) and its renderer refuses a group on them
    (in_flight_overlaps), while the claimant's own plan and render pass it by (is_own_claim). The claim ends as a
    dispatch does: when its notes are terminal, when it is released (`plan_wave.py --release <wave>c`), or stale after
    dispatch_ledger.STALE_DAYS. A mailed claim reaches no planner: account 2's loop dispatched PB6789 eighteen minutes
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
    if taken:   # two accounts claiming one note would each hold it from the other until STALE_DAYS (its review R1-3)
        raise ValueError(f"already held, so not claimed: {'; '.join(taken)}")
    if not reason.strip():
        raise ValueError("a claim names its reason (--reason): the other account's planner prints it")
    entry, = dispatch_ledger.record_dispatch(cdir, allocate(), [{"letter": "C", "notes": list(ids), "files": [],
                                                                 "claim": reason.strip()}],
                                             terminal, lane=lane)
    return entry


def release_selector(entry: Mapping[str, Any]) -> str:
    """What `plan_wave.py --release` takes for a ledger entry: `<wave><letter>` (dispatch_ledger.release_dispatch; the
    `w`-prefixed slug matches nothing, the claim's review R1-2)."""
    return f"{entry['wave']}{str(entry['letter']).lower()}"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--claim", nargs="+", metavar="PB####", help="claim these open notes for this account (kb/Work "
                    "PB6792): the other account's planner and renderer leave them to this one")
    ap.add_argument("--reason", default="", help="why the claim (required with --claim)")
    ap.add_argument("--claims", action="store_true", help="list every live claim")
    ap.add_argument("reports", nargs="*", type=pathlib.Path, help="report files whose branch's owner to print")
    a = ap.parse_args(argv)
    import reports as reports_mod  # noqa: PLC0415
    cdir = coord.coord_dir(a.coord)
    me = mine(cdir)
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
