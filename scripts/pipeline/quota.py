#!/usr/bin/env python3
"""quota.py — THE QUOTA DECISION: an account above the borrow-0 line starts no worker, fleet or landing (DESIGN-pipeline.md
5.9; the duty S04).

    python scripts/pipeline/quota.py [--account NAME] [--coord DIR] [--telemetry-dir DIR] [--json]
        # the decision for the account (default: the one this process runs as); exit 0 at `go`, 1 above the line, 2 when
        # it cannot be read

THE LINE. The quota plan's line is borrow 0: `budget.py`'s estimate of the account (its own table row, its live meter
reading, its telemetry) at the days the owner's grant in force for it borrows, and the grant record is the one statement
of borrowed days (`budget.GRANTS`, read by `budget.grant_in_force`, written only by `budget.record_grant`). `read` is the
one reading of it a decision takes: budget.py's `decision` (`go`, `hold-session`, `hold-day`, `stop-week`), the words of
the grant it acts by, and the words of an expired newest grant or of a grant file problem (`QuotaRead`).

THE CHECK (`check`). The landing driver asks it for each account once per cycle, before the cycle's dispatches and land
steps (`landing_driver.plan_lane`): an account above the line observes, so its lanes resume, start and land nothing that
cycle (no jobs step, no landing); the review lane asks again before it starts its agents. One reading per cycle, never one
per start: budget.py reads the whole telemetry sink. A reading that cannot be made (an unknown account, a telemetry sink
that cannot be read) is above the line (UNREADABLE): nothing that spends starts on a guess.

THE HOLD (`ensure_holds`). Above the line the account's subjects are held as QUOTA: each live subject of the account's
journal (`subject.Journal`, its `account`) gets a hold of cause `subject.QUOTA`, and the account's transition is one line
of `<coord>/pipeline/quota.jsonl` (`QUOTA_JOURNAL`), which the health line shows. Back at `go`, every QUOTA hold is
released and the release journaled the same way. Each is an ensure: a subject already held for the quota is not held
again. A QUOTA hold holds what spends quota (dispatch and land) and nothing else: validation spends none, so the validate
stage reads `Subject.holds_validation`, which leaves it out.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import pathlib
import sys
from collections.abc import Callable, Iterable

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
for _p in (REPO / "scripts", REPO / "scripts" / "orchestrator"):
    if str(_p) not in sys.path:
        sys.path.append(str(_p))

import coord  # noqa: E402  (scripts/orchestrator/: the coordination directory)
from pipeline import subject  # noqa: E402  (the journal and the fold: a subject's account and its holds)
from standard_streams import ensure_utf8  # noqa: E402

GO = "go"
#: The decision of a reading that could not be made: above the line.
UNREADABLE = "unreadable"
#: What a QUOTA hold says when no grant of the account is in force, expired or unreadable.
NO_GRANT = "no owner's grant in force"
#: The account transitions, one JSON line each: {account, decision, why, at}.
QUOTA_JOURNAL = pathlib.Path("pipeline") / "quota.jsonl"


@dataclasses.dataclass(frozen=True)
class QuotaRead:
    """One account's quota as a decision reads it (`read`): budget.py's `decision` at the owner's grant in force, `grant`
    the words of that grant ("" with none in force), and `note` the words of the account's expired newest grant or of a
    grant file problem ("" with neither)."""
    decision: str
    grant: str = ""
    note: str = ""

    @property
    def go(self) -> bool:
        return self.decision == GO

    def why(self, account: str) -> str:
        """Why `account` is above the line, as a hold and an OBSERVE say it."""
        if self.decision == UNREADABLE:
            return f"{account}'s quota could not be read ({self.note})"
        return f"{account}'s quota is above the line ({self.decision}; {self.grant or self.note or NO_GRANT})"


#: Reads a quota: (coordination directory, account name or None for this process's, telemetry directory or None).
Reader = Callable[[pathlib.Path, "str | None", "str | None"], QuotaRead]


def read(cdir: pathlib.Path, account_name: str | None, telemetry_dir: str | None,
         now: dt.datetime | None = None) -> QuotaRead:
    """THE ONE READING OF THE LINE: budget.py's estimate of `account_name` (None: the account this process runs as) at
    `now` (None: now), at the owner's grant in force for it in `cdir` (budget.grant_in_force), with the grant's words."""
    import budget  # noqa: PLC0415  (scripts/orchestrator/: it reads the telemetry sink: only a step that would spend asks)
    out = budget.current(account=account_name, now=now, coord_dir=str(cdir),
                         **({"telemetry_dir": telemetry_dir} if telemetry_dir else {}))
    in_force = out["grant"] is not None
    return QuotaRead(str(out["decision"]), out["grant_note"] if in_force else "", "" if in_force else out["grant_note"])


def check(cdir: pathlib.Path, account_name: str | None, telemetry_dir: str | None = None,
          reader: Reader = read) -> QuotaRead:
    """THE CHECK BEFORE A STEP THAT SPENDS (module doc): `reader`'s answer, or, when it cannot be read, a reading above the
    line that names why (`unreadable`), so nothing starts on a guess."""
    try:
        return reader(cdir, account_name, telemetry_dir)
    except Exception as exc:  # noqa: BLE001  (an estimate that cannot be read starts nothing that spends)
        return QuotaRead(UNREADABLE, note=f"{type(exc).__name__}: {exc}")


def _journal_path(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / QUOTA_JOURNAL


def last_transition(cdir: pathlib.Path, account: str) -> dict | None:
    """The account's newest line of the quota journal, or None."""
    try:
        lines = _journal_path(cdir).read_text(encoding="utf-8").splitlines()
    except FileNotFoundError:
        return None
    rows = [json.loads(x) for x in lines if x.strip()]
    mine = [r for r in rows if r.get("account") == account]
    return mine[-1] if mine else None


def ensure_holds(cdir: pathlib.Path, lane: str, account: str, q: QuotaRead,
                 journals: Iterable[subject.Journal] | None = None, now: dt.datetime | None = None) -> list[str]:
    """THE HOLD (module doc): hold every live subject of the account lane `lane` (its journals in `cdir`, or `journals`)
    as QUOTA while `q` is above the line, release every QUOTA hold once it is `go`, and journal the account's transition
    when it changed. Returns one line per subject held or released."""
    at = (now or dt.datetime.now(dt.timezone.utc)).isoformat(timespec="seconds")
    above = not q.go
    why = q.why(account) if above else ""
    said: list[str] = []
    last = last_transition(cdir, account)
    if (last is None and above) or (last is not None and (last.get("decision") != GO) != above):
        from detached import open_shared_text  # noqa: PLC0415  (scripts/: THE one opener of a shared file)
        p = _journal_path(cdir)
        p.parent.mkdir(parents=True, exist_ok=True)
        with open_shared_text(p) as fh:
            fh.write(json.dumps({"account": account, "lane": lane, "decision": q.decision, "why": why, "at": at},
                                sort_keys=True, ensure_ascii=False) + "\n")
    for j in (journals if journals is not None else subject.journals(cdir)):
        s = subject.fold(j.subject_id, j.events())
        if s.terminal or s.account != lane:
            continue
        if above and subject.QUOTA not in s.holds:
            j.record(subject.Event(subject.Fact.HELD, s.head, at, {"cause": subject.QUOTA, "why": why}))
            said.append(f"quota: {j.subject_id}: HELD QUOTA ({why})")
        elif not above and subject.QUOTA in s.holds:
            j.record(subject.Event(subject.Fact.RELEASED, s.head, at, {"cause": subject.QUOTA}))
            said.append(f"quota: {j.subject_id}: released (the quota is back at {GO})")
    return said


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--account", help="a named account of model_rules.json (default: the one this process runs as)")
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--telemetry-dir", help="the telemetry sink budget.py reads (default: its own)")
    ap.add_argument("--json", action="store_true", help="print the reading as JSON")
    a = ap.parse_args(argv)
    q = check(coord.coord_dir(a.coord), a.account, a.telemetry_dir)
    name = a.account or "this account"
    print(json.dumps(dataclasses.asdict(q) | {"go": q.go}) if a.json
          else (f"{name}: go{' (' + q.grant + ')' if q.grant else ''}" if q.go else q.why(name)))
    return 0 if q.go else (2 if q.decision == UNREADABLE else 1)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
