#!/usr/bin/env python3
"""Estimate the weekly and 5-hour-session quota from local telemetry, anchored on the latest owner-meter reading.

    python scripts/orchestrator/budget.py [--json] [--now ISO] [--account NAME] [--coord DIR] [--telemetry-dir DIR]
    python scripts/orchestrator/budget.py --record --weekly 52 --session 31 --session-reset 2026-10-04T17:00:00-07:00
    python scripts/orchestrator/budget.py --grant --account NAME --days N --expires ISO --by WHO --owner-words TEXT
    python scripts/orchestrator/budget.py --grant --account NAME --end --by WHO [--why TEXT]

Design: docs/rearchitecture/DESIGN-orchestrator-loop.md section 8. Output (JSON with --json):
    {weekly_est_pct, allowance_pct, plan_allowance_pct, headroom_pct, session_est_pct, decision, resume_at,
     borrow_days, grant, grant_expired, grant_problem, grant_note, ...}
decision: `go` · `hold-session` (until the session reset) · `hold-day` (until the next day's reset + 5 min) ·
`stop-week` (the weekly cap is reached).

THE OWNER'S GRANT (docs/rearchitecture/DESIGN-orchestrator-loop.md section 8). The plan's line is borrow 0. The one
statement of borrowed days is the owner's grant, recorded with an expiry in `<coord>/quota-grants.json` (GRANTS), a list
appended to and never edited (`record_grant`, which `--grant` runs: it records the owner's words and decides nothing): a GRANT {account, days 1 to 6,
expires_at, set_at, set_by, owner_words} or an END {account, days 0, set_at, set_by, why}. `grant_in_force` reads it
for one account: of that account's entries set at or before now, the newest (by set_at; the later in the file on a tie)
decides alone, in force while it is a grant and now is before its expiry, so an older grant never revives. A missing
file is the quiet "no grant"; a file that cannot be read, is not a list, or holds a malformed entry of the account (or
one whose account cannot be read) leaves no grant in force and the estimate says what is wrong (`grant_problem`). A
grant moves the DAY line only: allowance = min(weekly cap, (day + its days) x daily_pct), and the weekly cap and the
session stops stand. The estimate carries its days (`borrow_days`, 0 with none), the entry in force (`grant`), the
newest entry when it is a grant past its expiry (`grant_expired`), the problem, the words every line says them in
(`grant_note`) and the plan's line beside the line in force (`plan_allowance_pct`, the allowance at borrow 0).

Every estimate is ONE ACCOUNT's: the account `account.py` resolves from CLAUDE_CONFIG_DIR, or
--account NAME. Its week starts at ITS weekly reset (model_rules.json `accounts`), and its quota is the shared one with
the row's overrides.
The ANCHOR is that account's newest reading in `<coord>/readings.json` (a list of {noted_at, account, weekly_pct,
session_pct, session_reset}), which --record appends, stamped with the account. A reading with
no `account` (an older record) is ambiguous and anchors nothing;
the output counts them (`unstamped_readings`) so a fresh --record replaces them. Spend since the anchor comes from the
telemetry sink through `usage_report.events()` (reused, never re-parsed), only the events whose `user.account_uuid`
is the account's (an event without the attribute is counted: it cannot be attributed, and over-counting only holds
early), converted to weekly points per model with model_rules.json's calibration. A reading taken before the
account's current week's reset anchors nothing.
The status line's reading (`<config dir>/rate-limits.json`, scripts/statusline_tap.py) is one more reading, stamped with the
time its figure last changed; it anchors at ANY age while that time is in the current week, the telemetry
spent after it is added on, and the output names the anchor's source and age. A present but unreadable or malformed file
is reported in the output (`live_problem`); a missing one is the quiet "no reading" case.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import pathlib
import sys
from typing import Any, Iterable, NamedTuple
from zoneinfo import ZoneInfo

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent / "telemetry"))
import account as accounts  # noqa: E402
import coord  # noqa: E402
import usage_report  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams and sharedfile
import sharedfile  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

DAY = dt.timedelta(days=1)


def parse_ts(s: str) -> dt.datetime:
    t = dt.datetime.fromisoformat(s.replace("Z", "+00:00"))
    if t.tzinfo is None:
        raise ValueError(f"timestamp without a zone: {s!r}")
    return t


def week_start(now: dt.datetime, r: dict[str, Any]) -> dt.datetime:
    """The most recent weekly reset `r` (an account's `weekly_reset`: weekday, hour, minute in `tz`, which account.py
    holds to UTC) at or before `now`. The reset is a fixed instant, so every week is exactly seven days long and a
    daylight saving change moves only its local reading."""
    base = now.astimezone(ZoneInfo(r["tz"]))
    back = (base.weekday() - r["weekday"]) % 7
    start = (base - dt.timedelta(days=back)).replace(hour=r["hour"], minute=r["minute"], second=0, microsecond=0)
    if start > base:
        start -= dt.timedelta(days=7)
    return start


def points(events: Iterable[dict[str, Any]], since: dt.datetime, until: dt.datetime,
           cal: dict[str, Any]) -> tuple[float, dict[str, int]]:
    """Weekly points spent by api_request events in (since, until], and the counted tokens per model family."""
    per_family: dict[str, int] = {}
    for a in events:
        ts = a.get("event.timestamp")
        if not ts:
            continue
        t = parse_ts(str(ts))
        if not (since < t <= until):
            continue
        fam = coord.family(str(a.get("model") or "")) or "-"
        per_family[fam] = per_family.get(fam, 0) + sum(int(float(a.get(k) or 0)) for k in cal["counted_token_kinds"])
    rates = cal["tokens_per_point"]
    fallback = rates[cal["unknown_model_rate"]]
    return sum(n / rates.get(f, fallback) for f, n in per_family.items()), per_family


def telemetry_events(tdir: pathlib.Path, since: dt.datetime, until: dt.datetime):
    """api_request events from the sink's per-UTC-day files covering [since, until]."""
    day = since.astimezone(dt.timezone.utc).date()
    last = until.astimezone(dt.timezone.utc).date()
    files = []
    while day <= last:
        f = tdir / f"{day:%Y-%m-%d}.jsonl"
        if f.exists():
            files.append(f)
        day += DAY
    return usage_report.events(files)


def account_events(events: Iterable[dict[str, Any]], uuid: str | None) -> list[dict[str, Any]]:
    """The events of the account `uuid` (None: every event, the account being unknown). An event that carries no
    account attribute is kept: it cannot be attributed, and counting it only makes the estimate hold earlier."""
    return [e for e in events if uuid is None or not e.get(usage_report.ACCOUNT_ATTR)
            or e.get(usage_report.ACCOUNT_ATTR) == uuid]


def estimate(now: dt.datetime, readings: list[dict[str, Any]], all_events_for, rules: dict[str, Any],
             acct: accounts.Account, borrow_days: int = 0) -> dict[str, Any]:
    """The decision for the account `acct` at `borrow_days` borrowed days (`current` passes the days of the owner's
    grant in force: module doc, THE OWNER'S GRANT). `all_events_for(since, until)` yields the telemetry events of EVERY
    account on the machine; injected so the tests need no sink."""
    q, cal = acct.quota_at(now), rules["calibration"]
    uuid = acct.uuid

    def events_for(since: dt.datetime, until: dt.datetime) -> list[dict[str, Any]]:
        return account_events(all_events_for(since, until), uuid)

    start = week_start(now, acct.weekly_reset)
    in_week = [r for r in readings if start <= parse_ts(r["noted_at"]) <= now]
    unstamped = sum(1 for r in in_week if not r.get("account"))
    valid = sorted((r for r in in_week if r.get("account") == acct.name), key=lambda r: r["noted_at"])
    anchor = valid[-1] if valid else None
    a_time = parse_ts(anchor["noted_at"]) if anchor else start
    spent, per_family = points(events_for(a_time, now), a_time, now, cal)
    weekly = (float(anchor["weekly_pct"]) if anchor else 0.0) + spent
    # the meter shows whole percents, so a figure a status line still showed at `seen_at` proves the
    # week had not reached the next percent by then. The telemetry term may not carry the estimate past that bound;
    # only the spend after `seen_at` is added to it.
    seen = parse_ts(anchor["seen_at"]) if anchor and anchor.get("seen_at") else None
    if seen and a_time < seen <= now:
        after_seen = points(events_for(seen, now), seen, now, cal)[0]
        weekly = min(weekly, float(anchor["weekly_pct"]) + METER_STEP_PCT + after_seen)

    # Session window: the anchor's session % while its reset is ahead; after the reset, a new window that started
    # at the first call after it (unknown reset -> treat the whole spend since the anchor as this window's).
    window = dt.timedelta(hours=q["session_window_hours"])
    reset = parse_ts(anchor["session_reset"]) if anchor and anchor.get("session_reset") else None
    if reset and reset > now:
        session = float(anchor["session_pct"]) + spent * cal["session_pct_per_weekly_pct"]
        session_reset = reset
    else:
        since = reset or a_time
        evs = [e for e in events_for(since, now) if e.get("event.timestamp")]
        first = min((parse_ts(str(e["event.timestamp"])) for e in evs if parse_ts(str(e["event.timestamp"])) > since),
                    default=None)
        w_spent = points(evs, since, now, cal)[0]
        session = w_spent * cal["session_pct_per_weekly_pct"]
        session_reset = (first + window) if first else None
        if session_reset and session_reset <= now:
            # More than one window has passed since: only the spend inside the current window counts.
            while session_reset <= now:
                session_reset += window
            w_spent = points(events_for(session_reset - window, now), session_reset - window, now, cal)[0]
            session = w_spent * cal["session_pct_per_weekly_pct"]

    day_n = int((now - start) / DAY) + 1
    cap = float(q["weekly_cap_pct"])
    plan_allowance = min(cap, day_n * float(q["daily_pct"]))
    allowance = min(cap, (day_n + max(0, borrow_days)) * float(q["daily_pct"]))
    next_day = start + day_n * DAY + dt.timedelta(minutes=q["day_resume_minutes_after_reset"])
    next_week = start + 7 * DAY + dt.timedelta(minutes=q["day_resume_minutes_after_reset"])
    if weekly >= cap:
        decision, resume = "stop-week", next_week
    elif weekly >= allowance:
        decision, resume = "hold-day", next_day
    elif session >= q["session_soft_stop_pct"]:
        decision, resume = "hold-session", session_reset or (now + window)
    else:
        decision, resume = "go", None
    return {
        "weekly_est_pct": round(weekly, 2), "allowance_pct": round(allowance, 2),
        "plan_allowance_pct": round(plan_allowance, 2),
        "headroom_pct": round(allowance - weekly, 2), "session_est_pct": round(session, 2),
        "decision": decision, "resume_at": resume.isoformat() if resume else None,
        "session_hard_stop_pct": q["session_hard_stop_pct"], "session_soft_stop_pct": q["session_soft_stop_pct"],
        "week_start": start.isoformat(), "day": day_n, "borrow_days": borrow_days,
        "account": acct.name, "telemetry_account": uuid, "unstamped_readings": unstamped,
        "anchor": anchor, "spend": {"points": round(spent, 3), "counted_tokens": per_family},
    }


#: The meter's resolution: the status line shows whole percents.
METER_STEP_PCT = 1.0

#: The file scripts/statusline_tap.py writes in the account's config dir.
LIVE_FILE = "rate-limits.json"


def live_reading(acct: accounts.Account) -> tuple[dict[str, Any] | None, str | None]:
    """`(reading, problem)`: the account's live meter reading, from the `rate_limits` its own Claude Code sessions hand the
    status line (scripts/statusline_tap.py writes `<config dir>/rate-limits.json`), as a reading in readings.json's shape.
    A MISSING file is `(None, None)`, the quiet "no reading" case. A file that is present but unreadable, not the tap's
    shape or without a `seven_day` figure is `(None, <what is wrong>)`: an input the tool cannot read is reported in the
    output, never hidden behind an estimate from telemetry alone.
    The reading's time is `measured_at`, when the figures last changed, never when the status line last ran: an idle
    session repeats old figures every refresh. Its AGE is not tested here: the meter shows whole percents, so a
    figure often stands for hours, and a reading is as good an anchor at any age as long as it was taken in the current
    quota week, which `estimate` decides for every reading by the one week rule; the telemetry spent after `measured_at`
    is added on. The weekly row is `seven_day`; an Ultra plan has no five-hour window, so a missing
    `five_hour` reads as 0."""
    path = acct.config_dir / LIVE_FILE
    try:
        text = path.read_text(encoding="utf-8")
    except FileNotFoundError:
        return None, None
    except OSError as e:
        return None, f"{path} is unreadable ({e})"
    try:
        rec = json.loads(text)
        seen = parse_ts(rec["measured_at"])
        limits = rec["rate_limits"]
        weekly = limits["seven_day"]["used_percentage"]
        five = limits.get("five_hour") or {}
        reset = five.get("resets_at")
        week_end = limits["seven_day"].get("resets_at")
        # The last time ANY session's status line still showed this figure for this week: the meter
        # had not reached the next whole percent by then, which bounds the spend between `measured_at` and that time.
        confirmed = [parse_ts(s["seen_at"]) for s in (rec.get("sessions") or {}).values()
                     if isinstance(s, dict) and s.get("seen_at")
                     and ((s.get("rate_limits") or {}).get("seven_day") or {}).get("used_percentage") == weekly
                     and ((s.get("rate_limits") or {}).get("seven_day") or {}).get("resets_at") == week_end]
        last_seen = max([seen, *confirmed])
        reading = {"noted_at": seen.isoformat(), "account": acct.name, "weekly_pct": float(weekly),
                   "session_pct": float(five.get("used_percentage") or 0.0),
                   "session_reset": dt.datetime.fromtimestamp(reset, dt.timezone.utc).isoformat() if reset else None,
                   "seen_at": last_seen.isoformat(),
                   "source": "statusline rate_limits (kb/Work PB4505)"}
    except (ValueError, KeyError, TypeError, AttributeError, OverflowError, OSError) as e:
        return None, f"{path} is malformed ({type(e).__name__}: {e})"
    return reading, None


#: The owner's grants of borrowed days (module doc, THE OWNER'S GRANT), in the coordination directory.
GRANTS = "quota-grants.json"
#: The most days one grant borrows: a week has seven, and day 1 is already the plan's.
MAX_GRANT_DAYS = 6
#: The fields of a GRANT and of an END (days 0) in the grants file.
GRANT_FIELDS = ("account", "days", "expires_at", "set_at", "set_by", "owner_words")
END_FIELDS = ("account", "days", "set_at", "set_by", "why")


def _days(n: int) -> str:
    return f"{n} day{'' if n == 1 else 's'}"


class GrantReading(NamedTuple):
    """`grant_in_force`'s answer for one account: `grant`, the entry in force (None: none is); `expired`, the account's
    newest entry when it is a grant past its expiry (None otherwise); `problem`, what is wrong with the grants file
    (None: nothing). A problem leaves no grant in force and no expired one named."""
    grant: dict[str, Any] | None
    expired: dict[str, Any] | None
    problem: str | None

    @property
    def days(self) -> int:
        """The days borrowed: the grant's in force, else 0."""
        return int(self.grant["days"]) if self.grant else 0

    def words(self) -> str:
        """The grant as every line says it: `borrowing 3 days by the owner's grant until <expiry>, set by <who>:
        "<the owner's words>"`, `the owner's grant of 3 days expired <expiry>`, `GRANT FILE PROBLEM: <what>`, or "" with
        no entry of the account."""
        if self.problem:
            return f"GRANT FILE PROBLEM: {self.problem}"
        if g := self.grant:
            return (f"borrowing {_days(g['days'])} by the owner's grant until {g['expires_at']}, set by {g['set_by']}: "
                    f"\"{g['owner_words']}\"")
        if e := self.expired:
            return f"the owner's grant of {_days(e['days'])} expired {e['expires_at']}"
        return ""


def grant_entry_problem(e: Any) -> str | None:
    """What is wrong with one entry of the grants file, None when it is a well-formed GRANT (days 1 to MAX_GRANT_DAYS,
    every GRANT_FIELDS field, an account, who set it and the owner's words not empty, `set_at` and `expires_at` ISO times
    with a zone) or END (days 0, every END_FIELDS field, `why` text that may be empty). The reader's rule
    (`grant_in_force`) and the writer's (`record_grant`): nothing the reader refuses is ever written."""
    if not isinstance(e, dict):
        return f"it is a {type(e).__name__}, not an object"
    days = e.get("days")
    if type(days) is not int:
        return f"its days ({days!r}) is not a whole number"
    if days != 0 and not 1 <= days <= MAX_GRANT_DAYS:
        return f"its days ({days}) is outside 1 to {MAX_GRANT_DAYS} (0 is an end)"
    grant = days != 0
    if missing := [k for k in (GRANT_FIELDS if grant else END_FIELDS) if k not in e]:
        return f"it has no {', '.join(missing)}"
    for k in ("account", "set_by", *(("owner_words",) if grant else ())):
        if not isinstance(e[k], str):
            return f"its {k} ({e[k]!r}) is not text"
        if not e[k].strip():
            return f"its {k} is empty"
    if not grant and not isinstance(e["why"], str):
        return f"its why ({e['why']!r}) is not text"
    for k in ("set_at", *(("expires_at",) if grant else ())):
        try:
            parse_ts(e[k] if isinstance(e[k], str) else "")
        except ValueError:
            return f"its {k} ({e[k]!r}) is not an ISO time with a zone"
    return None


def grant_in_force(cdir: pathlib.Path, account_name: str, now: dt.datetime) -> GrantReading:
    """The owner's grant in force for the account `account_name` at `now` (module doc, THE OWNER'S GRANT), read from
    `<cdir>/quota-grants.json` as `live_reading` reads the meter file: a MISSING file is the quiet "no grant"; a file
    that cannot be read, is not a list, or holds a malformed entry (`grant_entry_problem`) of this account or of no
    readable account leaves NO grant in force, and the answer says what is wrong, never a guess. Another account's entry
    moves nothing, well-formed or not. Of the account's entries set at or before `now`, the newest (by `set_at`; the
    later in the file on a tie) decides alone: it is in force when it is a grant and `now` is before its expiry. Once a
    newer entry exists (a grant, expired or not, or an end), an older grant is history and never revives."""
    path = cdir / GRANTS
    try:
        text = sharedfile.read_text(path)
    except (OSError, ValueError) as e:
        return GrantReading(None, None, f"{path} is unreadable ({type(e).__name__}: {e})")
    if text is None:
        return GrantReading(None, None, None)
    try:
        entries = json.loads(text)
    except ValueError as e:
        return GrantReading(None, None, f"{path} is not JSON ({e})")
    if not isinstance(entries, list):
        return GrantReading(None, None, f"{path} holds a {type(entries).__name__}, not a list")
    mine: list[tuple[dt.datetime, int, dict[str, Any]]] = []
    for i, e in enumerate(entries):
        whose = e.get("account") if isinstance(e, dict) else None
        if isinstance(whose, str) and whose.strip() and whose != account_name:
            continue
        if why := grant_entry_problem(e):
            who = whose if isinstance(whose, str) and whose.strip() else "whose account cannot be read"
            return GrantReading(None, None, f"{path} entry {i} ({who}) is malformed: {why}")
        if (set_at := parse_ts(e["set_at"])) <= now:
            mine.append((set_at, i, e))
    if not mine:
        return GrantReading(None, None, None)
    newest = max(mine, key=lambda m: (m[0], m[1]))[2]
    if newest["days"] == 0:
        return GrantReading(None, None, None)
    if now < parse_ts(newest["expires_at"]):
        return GrantReading(newest, None, None)
    return GrantReading(None, newest, None)


def record_grant(cdir: pathlib.Path, account: str, set_by: str, now: dt.datetime, *, days: int | None = None,
                 expires_at: str | None = None, owner_words: str | None = None, end: bool = False,
                 why: str | None = None, rules: dict[str, Any] | None = None) -> dict[str, Any]:
    """Append to `<cdir>/quota-grants.json` (module doc, THE OWNER'S GRANT) the owner's GRANT of `days` borrowed days to
    the account `account` until `expires_at`, in the owner's own words `owner_words`, or with `end` the END of the
    account's grant (`why`, optional, says why), each set at `now` by `set_by`. It records the owner's words and decides
    nothing. Raises ValueError, one line, with nothing written, for an account no row of model_rules.json `accounts`
    names; an empty `set_by`; an end given days, an expiry or owner's words; a grant missing its days, its expiry or the
    owner's words, or given `why`; days outside 1 to MAX_GRANT_DAYS; an expiry without a zone or not after `now`; empty
    owner's words; and a grants file that cannot be read as a list (nothing is appended to a record that cannot be
    read). The write is `record`'s: the list read, the entry appended, the file replaced. -> the entry recorded."""
    try:
        accounts.by_name(account, rules or coord.rules())
    except accounts.UnknownAccount as e:
        raise ValueError(str(e)) from None
    if not set_by.strip():
        raise ValueError("who records the owner's words (--by) is empty")
    if end:
        if days is not None or expires_at is not None or owner_words is not None:
            raise ValueError("an end (--end) takes no days, expiry or owner's words: it ends the account's grant")
        entry: dict[str, Any] = {"account": account, "days": 0, "set_at": now.isoformat(), "set_by": set_by,
                                 "why": why or ""}
    else:
        if why is not None:
            raise ValueError("a grant carries the owner's words (--owner-words); --why is an end's")
        if days is None or expires_at is None or owner_words is None:
            raise ValueError("a grant needs its days, its expiry and the owner's words (--days, --expires, "
                             "--owner-words), or --end")
        if not 1 <= days <= MAX_GRANT_DAYS:
            raise ValueError(f"days {days} is outside 1 to {MAX_GRANT_DAYS}: a week has seven days, and day 1 is the "
                             "plan's")
        try:
            expiry = parse_ts(expires_at)
        except ValueError:
            raise ValueError(f"the expiry {expires_at!r} is not an ISO time with a zone") from None
        if expiry <= now:
            raise ValueError(f"the expiry {expiry.isoformat()} is not after now ({now.isoformat()})")
        if not owner_words.strip():
            raise ValueError("the owner's words (--owner-words) are empty: the owner's quote is required")
        entry = {"account": account, "days": days, "expires_at": expiry.isoformat(), "set_at": now.isoformat(),
                 "set_by": set_by, "owner_words": owner_words}
    if problem := grant_entry_problem(entry):
        raise ValueError(f"the entry would be malformed: {problem}")
    path = cdir / GRANTS
    try:
        entries = coord.read_json(path, [])
    except (OSError, ValueError) as e:
        raise ValueError(f"{path} cannot be read ({type(e).__name__}: {e}): nothing is appended to a record that "
                         "cannot be read") from None
    if not isinstance(entries, list):
        raise ValueError(f"{path} holds a {type(entries).__name__}, not a list: nothing is appended to it")
    entries.append(entry)
    coord.write_json(path, entries)
    return entry


def current(account: str | None = None, now: dt.datetime | None = None, coord_dir: str | None = None,
            telemetry_dir: str | pathlib.Path = usage_report.DIR) -> dict[str, Any]:
    """The estimate for the account `account` names (None: the one CLAUDE_CONFIG_DIR selects) at `now` (None: now), at
    the days the owner's grant in force for that account borrows (`grant_in_force`, module doc THE OWNER'S GRANT),
    exactly as `budget.py --json` prints it; what another tool that sizes work against the quota calls
    (`r2_cost.py`). Raises accounts.UnknownAccount for an account model_rules.json does not name."""
    now = now or dt.datetime.now(dt.timezone.utc)
    rules = coord.rules()
    acct = accounts.resolve(account, rules)
    tdir = pathlib.Path(telemetry_dir)
    cdir = coord.coord_dir(coord_dir)
    readings = coord.read_json(cdir / "readings.json", [])
    live, problem = live_reading(acct)
    if live is not None and parse_ts(live["noted_at"]) > now:
        # A figure measured in the future (a wrong clock) is outside every week `estimate` can anchor in: say so.
        problem = (f"{acct.config_dir / LIVE_FILE} holds a reading measured at {live['noted_at']}, after the current time "
                   f"{now.isoformat()} (clock skew?): it anchors nothing")
    elif live is not None:
        readings = [*readings, live]     # `estimate` anchors on the newest reading of the current week, this one included
    grant = grant_in_force(cdir, acct.name, now)
    out = estimate(now, readings, lambda s, u: telemetry_events(tdir, s, u), rules, acct, grant.days)
    out.update(grant=grant.grant, grant_expired=grant.expired, grant_problem=grant.problem, grant_note=grant.words())
    out["live_problem"] = problem
    out["anchor_note"] = anchor_note(out, now) if out["anchor"] else None
    return out


def line(out: dict[str, Any]) -> str:
    """The estimate `out` (`current`) as budget.py prints it, and `landing_driver.py grant` after it records: the weekly
    figure against the allowance in force, with its day and the owner's grant in force and the plan's line beside it (an
    expired newest grant or a grant file problem in brackets of its own); the session; the decision and when a hold
    ends; the anchor; and every input that could not be read."""
    name = out["account"]
    day = f"day {out['day']}" + (f", {out['grant_note']}; the plan's line is {out['plan_allowance_pct']} %"
                                 if out["grant"] else "")
    lapsed = f" ({out['grant_note']})" if out["grant_note"] and not out["grant"] else ""
    return (f"{name}: weekly ≈ {out['weekly_est_pct']} % of an allowance of {out['allowance_pct']} % ({day}){lapsed}; "
            f"session ≈ {out['session_est_pct']} % → {out['decision']}{' until ' + out['resume_at'] if out['resume_at'] else ''}"
            f"{out['anchor_note'] or f' (no {name} meter reading this week: estimate from telemetry alone)'}"
            f"{' (METER FILE PROBLEM: ' + out['live_problem'] + ')' if out['live_problem'] else ''}"
            f"{'' if out['telemetry_account'] else ' (account id unknown: every account telemetry counted)'}"
            + (f" ({n} unstamped reading(s) this week anchor nothing: --record a fresh one)"
               if (n := out["unstamped_readings"]) else ""))


def anchor_note(out: dict[str, Any], now: dt.datetime) -> str:
    """Where the estimate's anchor came from and how old it is: ` (anchored on the status line's 55 % of 44 min ago +
    telemetry since)`."""
    anchor = out["anchor"]
    minutes = int((now - parse_ts(anchor["noted_at"])).total_seconds() // 60)
    age = f"{minutes} min" if minutes < 120 else f"{minutes / 60:.1f} h"
    who = "the status line's" if str(anchor.get("source", "")).startswith("statusline") else "the recorded"
    seen = parse_ts(anchor["seen_at"]) if anchor.get("seen_at") else None
    still = ""
    if seen and seen > parse_ts(anchor["noted_at"]):
        s_min = int((now - seen).total_seconds() // 60)
        still = f", still shown {s_min} min ago" if s_min < 120 else f", still shown {s_min / 60:.1f} h ago"
    return f" (anchored on {who} {anchor['weekly_pct']:g} % of {age} ago{still} + telemetry since)"


def record(cdir: pathlib.Path, acct_name: str, weekly: float, session: float, session_reset: str | None,
           now: dt.datetime) -> dict:
    if session_reset:
        parse_ts(session_reset)  # refuse a zoneless or malformed reset before it is stored
    path = cdir / "readings.json"
    readings = coord.read_json(path, [])
    entry = {"noted_at": now.isoformat(), "account": acct_name, "weekly_pct": weekly, "session_pct": session, "session_reset": session_reset}
    readings.append(entry)
    coord.write_json(path, readings)
    return entry


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--now", help="ISO time with a zone (tests); default now")
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--account", help="a named account from model_rules.json accounts (default: the one "
                    f"${accounts.ENV} selects)")
    ap.add_argument("--telemetry-dir", default=str(usage_report.DIR))
    ap.add_argument("--record", action="store_true", help="append a meter reading instead of estimating")
    ap.add_argument("--weekly", type=float)
    ap.add_argument("--session", type=float)
    ap.add_argument("--session-reset", help="ISO time with a zone of the session window's reset")
    ap.add_argument("--grant", action="store_true", help="record the owner's grant of borrowed days to --account, or "
                    "its end (--end), instead of estimating")
    ap.add_argument("--days", type=int, help=f"with --grant: the days the grant borrows, 1 to {MAX_GRANT_DAYS}")
    ap.add_argument("--expires", help="with --grant: when the grant ends, an ISO time with a zone, after now")
    ap.add_argument("--owner-words", help="with --grant: the owner's own words that grant it")
    ap.add_argument("--end", action="store_true", help="with --grant: end the account's grant")
    ap.add_argument("--why", help="with --grant --end: why it ends")
    ap.add_argument("--by", help="with --grant: who records the owner's words")
    a = ap.parse_args(argv)
    now = parse_ts(a.now) if a.now else dt.datetime.now(dt.timezone.utc)
    try:
        acct = accounts.resolve(a.account, coord.rules())
    except accounts.UnknownAccount as e:
        print(f"budget: {e}", file=sys.stderr)
        return 2
    if a.grant:
        if not a.account:
            ap.error("--grant needs --account: a grant names its account")
        try:
            entry = record_grant(coord.coord_dir(a.coord), acct.name, a.by or "", now, days=a.days,
                                 expires_at=a.expires, owner_words=a.owner_words, end=a.end, why=a.why)
        except ValueError as e:
            print(f"budget: grant refused: {e}", file=sys.stderr)
            return 2
        print(json.dumps(entry))
        return 0
    if a.record:
        if a.weekly is None or a.session is None:
            ap.error("--record needs --weekly and --session")
        print(json.dumps(record(coord.coord_dir(a.coord), acct.name, a.weekly, a.session, a.session_reset, now)))
        return 0
    out = current(acct.name, now, a.coord, a.telemetry_dir)
    print(json.dumps(out, indent=1) if a.json else line(out))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
