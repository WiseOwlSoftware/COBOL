#!/usr/bin/env python3
"""owner.py — THE OWNING ACCOUNT OF A SUBJECT, ITS ENVIRONMENT AND ITS ALERTS (DESIGN-pipeline.md 5.9, the duties L32,
S13 and L34; DESIGN-orchestrator-loop.md section 2.1).

    python scripts/pipeline/owner.py                       # this process's account lane
    python scripts/pipeline/owner.py --lane                # ... alone, bare (orchestrate.ps1 records it in its lock)
    python scripts/pipeline/owner.py <report file> ...     # the owner of each report's branch, and how it was read
    python scripts/pipeline/owner.py --claim PB#### [...] --reason "<why>"   # claim open notes for this account
    python scripts/pipeline/owner.py --claims              # every live claim (`claim`)
    python scripts/pipeline/owner.py --alert "<subject>" --body "<text>" --ref <path> [--kind info|question|publish]
                                     [--to <lane>] [--session "<who>"]   # one alert (`alert_lane`), by default to this
                                                                         # account's own lane; exit 1 when unwritten

THE RULE (both sessions do their orthogonal work start to finish rather than handing it back
and forth). Each account plans, implements, finishes, reviews and lands ITS OWN branches. Two accounts share one machine,
one coordination directory and one repository, so every lane of the loop (the review lane, the train lane, the landing
lane) and the planner must know whose a branch is. Without that, two accounts could each build a train of one
branch, and the later train's pending report would replace the earlier one's.

AN ACCOUNT is named by its mailbox lane (`mailbox.account_lane`, the one rule of which lane a process belongs to):
`operator` (account 2, the config dir `operator-session.json` names) or `mythos` (account 1).

THE 1985 RULE (owner decision: account 2 owns all 1985 work). A subject whose branch is `suite85-*`, or a note of which
(one it answers or closes) declares `editions: [1985]` alone, is account 2's, lane `operator` (`LANE_1985`, `work_1985`),
whatever else is read: a report or claim naming account 1 for it is OWNER UNKNOWN with why, and no claim moves it to
account 1 (`claim`, `claim_subject`).

THE OWNER of a branch is read from its newest fix-lane report, in this order (`Accounts.owner`), after the 1985 rule:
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

THE OWNER OF A SUBJECT (DESIGN-pipeline.md 5.9). A subject of the pipeline's journal (`subject.Subject`) is owned by
its `account`: its submission's, replaced by a person's claim (`pipeline claim <subject> --account <lane> --why`,
`claim_subject`, which journals CLAIMED). A subject whose account is no account lane is OWNER UNKNOWN and HELD
(`ensure_owner_hold`: a hold of cause OWNER UNKNOWN, journaled once; the claim releases it), so no job of either account
starts for it (job_step.admit).

THE ACCOUNT'S ENVIRONMENT. Every process the pipeline starts as an account runs in `account_env` of that account: the
starter's environment less what a Claude Code session exports (`step_env`: SESSION_VARS and every CLAUDE_CODE_* name,
with the host's own CLAUDE_CODE_* settings put back, `host_env`), with `CLAUDE_CONFIG_DIR` set to the account's config
directory, or unset for the default account. `lane_account` names the one account of the table that runs as a lane.

ALERTS. `alert_lane` is the one writer of every alert the pipeline, its lanes and the loop send: one open mailbox message
per subject line, to the account lane that owns what it is about (`python scripts/pipeline/owner.py --alert` for a
script in another language). A session's own message to the other (`mailbox.py send`) is no alert.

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
import os
import pathlib
import sys
from typing import Any, Callable, Iterable, Mapping

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(REPO / "scripts" / "orchestrator"))
sys.path.insert(0, str(REPO / "scripts"))
sys.path.insert(0, str(REPO / "scripts" / "spec"))   # work: the register `claim` reads
import account  # noqa: E402  (THE account table: the account a lane's environment names)
import coord  # noqa: E402
import reports  # noqa: E402  (ledger_slug: the slug a ledger group's report carries)
import mailbox  # noqa: E402  (account_lane: THE lane of the account a process runs under; PARTIES: the lanes)
from pipeline import subject  # noqa: E402  (the journal and the fold: a subject's account and its holds)
from standard_streams import ensure_utf8  # noqa: E402

#: The survey's state of a branch another account owns, and of one whose owner cannot be read (module doc); the second is
#: also the cause of a subject's hold (subject.OWNER_UNKNOWN).
OTHER_ACCOUNT = "OTHER ACCOUNT"
OWNER_UNKNOWN = subject.OWNER_UNKNOWN
#: THE 1985 RULE (module doc): the lane of account 2, which owns all 1985 work, and how a 1985 branch is named.
LANE_1985 = "operator"
BRANCH_1985 = "suite85-"
EDITION_1985 = frozenset({1985})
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


def alert_lane(cdir: pathlib.Path, lane: str | None, subject: str, body: str, ref: str, say: Callable[[str], None], *,
               kind: str = "info", session: str = "") -> bool:
    """THE ONE WRITER OF EVERY ALERT (module doc, ALERTS): one open mailbox message per `subject` in the inbox of `lane`,
    the account lane that owns what the alert is about (a subject's owner, a job's `account`, a train's account, or
    `mine` for an alert about the running account's own lane), so a process that acts for both accounts never mails one
    account about the other's subject. When `lane` is no account lane (None: the owner cannot be read) the alert goes to
    the running account's lane and `say` names the subject and that no owner could be read. `kind`: `info` for what that
    account should know, `question` for what it must decide. Never fatal: True when the message is in that inbox
    (written now, or the same one still open there), False when it could not be written (said)."""
    if lane in mailbox.PARTIES:
        to = str(lane)
    else:
        to = mine(cdir)
        say(f"owner: {subject}: no owning account could be read ({lane!r}), so its alert goes to the running account's "
            f"lane `{to}`; {REMEDY}")
    try:
        mailbox.send(cdir, to=to, kind=kind, subject=subject, body=body[:mailbox.BODY_MAX], refs=[ref], sender="loop",
                     session=session or f"{pathlib.Path(sys.argv[0]).name} pid {os.getpid()}", unless_pending=True)
        return True
    except Exception as exc:  # noqa: BLE001  (a mailbox that cannot be written must not stop the step; it is said)
        say(f"owner: the `{to}` account's mailbox was not written ({type(exc).__name__}: {exc}); {subject}")
        return False


def work_1985(branch: str | None, editions: Iterable[frozenset[int] | None]) -> str | None:
    """THE 1985 RULE (module doc): why a subject on `branch` whose notes declare `editions` (one per note; None for a
    note with none) is 1985 work, account 2's, or None when it is not."""
    if branch and branch.startswith(BRANCH_1985):
        return f"its branch is {BRANCH_1985}*: 1985 work is account 2's"
    if any(e == EDITION_1985 for e in editions):
        return "a note it answers or closes declares editions: [1985]: 1985 work is account 2's"
    return None


def register_editions() -> Callable[[str], frozenset[int] | None]:
    """note id -> the editions it declares (work.declared_editions), read from the work register once, on first use."""
    cache: dict[str, frozenset[int] | None] = {}

    def of(note: str) -> frozenset[int] | None:
        if not cache:
            import work  # noqa: PLC0415  (scripts/spec/: the register)
            cache.update({str(it.get("id")): work.declared_editions(it) for it in work.load()})
            cache.setdefault("", None)
        return cache.get(note)
    return of


def field(lane: str) -> str:
    """The report header field naming `lane` as the owner (reports.ACCOUNT_FIELD reads it back)."""
    return f"**account:** `{lane}`"


# ── the environment of an account ──────────────────────────────────────────────────────────────────────────────────
#: What a Claude Code session exports to the processes it starts, beside every CLAUDE_CODE_* name (SESSION_PREFIX): its
#: identity, its messaging bridge and its settings for that one session. A job or a lane's step never runs with them (`step_env`).
SESSION_VARS = ("CLAUDECODE", "CLAUDE_PID", "CLAUDE_EFFORT", "AI_AGENT")
SESSION_PREFIX = "CLAUDE_CODE_"
#: Where Windows keeps the persistent environment a process the host starts gets: the machine's, then the user's.
HOST_ENV_KEYS = (("HKEY_LOCAL_MACHINE", r"SYSTEM\CurrentControlSet\Control\Session Manager\Environment"),
                 ("HKEY_CURRENT_USER", "Environment"))


def host_env() -> dict[str, str]:
    """The host's persistent environment for this user, as a process the host starts (the scheduled task) gets it: on
    Windows the machine's variables, then the user's, from the registry (HOST_ENV_KEYS), their %NAME% expanded; {}
    where there is none to read (POSIX, an unreadable key)."""
    if os.name != "nt":
        return {}
    import winreg  # noqa: PLC0415  (Windows only)
    out: dict[str, str] = {}
    for root, key in HOST_ENV_KEYS:
        try:
            with winreg.OpenKey(getattr(winreg, root), key) as k:
                for i in range(winreg.QueryInfoKey(k)[1]):
                    name, value, kind = winreg.EnumValue(k, i)
                    out[name.upper()] = (winreg.ExpandEnvironmentStrings(str(value)) if kind == winreg.REG_EXPAND_SZ
                                         else str(value))
        except OSError:
            continue
    return out


def step_env(base: Mapping[str, str], host: Mapping[str, str]) -> dict[str, str]:
    """THE ENVIRONMENT OF A PROCESS THE PIPELINE STARTS (module doc, THE ACCOUNT'S ENVIRONMENT): `base` (the starter's own) without what a Claude Code session exports
    (SESSION_VARS and every SESSION_PREFIX name), with the host's own SESSION_PREFIX settings (`host`, host_env) put
    back. A starter that a session started inherits that session's identity and bridge; what it starts, and every
    agent that starts, runs in the environment the host's task would give it instead."""
    env = {k: v for k, v in base.items() if k.upper() not in SESSION_VARS and not k.upper().startswith(SESSION_PREFIX)}
    env.update({k: v for k, v in host.items() if k.upper().startswith(SESSION_PREFIX)})
    return env


def account_env(acct: account.Account, base: Mapping[str, str] | None = None,
                host: Mapping[str, str] | None = None) -> dict[str, str]:
    """THE ENVIRONMENT OF AN ACCOUNT: the environment a job or a lane's step runs as `acct` in: `base` (this process's) as `step_env` leaves it beside `host` (None:
    host_env), with CLAUDE_CONFIG_DIR set to the account's `child_config_dir`, or removed for the default account
    (account.Account.child_config_dir)."""
    env = step_env(os.environ if base is None else base, host_env() if host is None else host)
    if acct.child_config_dir:
        env[account.ENV] = acct.child_config_dir
    else:
        env.pop(account.ENV, None)
    return env


def lane_account(cdir: pathlib.Path) -> Callable[[str], tuple[account.Account | None, str]]:
    """lane -> (the account of model_rules.json whose environment the lane rule (owner.mine) reads as that lane, "") or
    (None, why) when no account or more than one does, or the table cannot be read."""
    try:
        rules = coord.rules()
        accts = [account.by_name(row["name"], rules) for row in rules["accounts"]["list"]]
    except (account.UnknownAccount, KeyError, TypeError, ValueError, OSError) as exc:
        why = f"the account table cannot be read ({type(exc).__name__}: {exc})"
        return lambda lane: (None, why)
    by_lane: dict[str, list[account.Account]] = {}
    for a in accts:
        by_lane.setdefault(mine(cdir, account_env(a, {}, {})), []).append(a)

    def of(lane: str) -> tuple[account.Account | None, str]:
        found = by_lane.get(lane, [])
        if len(found) == 1:
            return found[0], ""
        return None, (f"{'no account' if not found else 'more than one account (' + ', '.join(a.name for a in found) + ')'}"
                      f" of model_rules.json runs as lane {lane} (operator-session.json names the operator's)")
    return of


class Accounts:
    """The owners of one pass's reports, read for the account `mine` (module doc). `groups`: the dispatch ledger's groups
    (coord.ledger_groups); `newest_of(branch)`: the newest report about a branch (a train member's), or None."""

    def __init__(self, mine: str, groups: Iterable[Mapping[str, Any]], newest_of: Callable[[str], Any | None],
                 editions_of: Callable[[str], frozenset[int] | None] = lambda note: None):
        if mine not in mailbox.PARTIES:
            raise ValueError(f"{mine!r} is no account lane ({', '.join(mailbox.PARTIES)}): a lane's owner cannot be read")
        self.mine = mine
        self.newest_of = newest_of
        self.editions_of = editions_of
        self.groups = [g for g in groups if g.get("lane")]

    @classmethod
    def of(cls, mine: str, reports: Iterable[Any], groups: Iterable[Mapping[str, Any]] = (),
           editions_of: Callable[[str], frozenset[int] | None] = lambda note: None) -> "Accounts":
        """For reports that carry their branch (reports.Report): a member's newest report is the last of the given
        reports, in their order (reports.load_reports: oldest first), that names it."""
        newest: dict[str, Any] = {}
        for r in reports:
            if getattr(r, "branch", None):
                newest[r.branch] = r
        return cls(mine, groups, newest.get, editions_of)

    @classmethod
    def read(cls, cdir: pathlib.Path, reports: Iterable[Any], account: str | None = None) -> "Accounts":
        """`of` over the coordination directory's ledger and the work register's editions, for `account` (default: this
        process's lane, `mine`)."""
        return cls.of(account or mine(cdir), reports, coord.ledger_groups(cdir), register_editions())

    def owner(self, rep: Any, *, members: bool = True) -> Owner:
        """The owner of the branch `rep` (a reports.Report or IndexedReport) describes (module doc: the 1985 rule, then
        steps 1 to 4)."""
        notes = [*getattr(rep, "notes", ()), *getattr(rep, "closed", ())]
        if why := work_1985(getattr(rep, "branch", None), (self.editions_of(n) for n in notes)):
            if rep.account and rep.account != LANE_1985:
                return Owner(None, f"its report's account field names `{rep.account}`, and {why}")
            return Owner(LANE_1985, f"the 1985 rule ({why})")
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
          allocate: Callable[[], str], reports: list[Any] | None = None,
          editions_of: Callable[[str], frozenset[int] | None] = lambda note: None) -> dict[str, Any]:
    """Record `lane`'s CLAIM on the open notes `ids`: one dispatch-ledger entry, letter `C` of a wave
    number of its own (`allocate`), `lane` and `claim: <reason>`, written by THE ledger writer. From then on another
    account's planner holds those notes (dispatch_ledger.held_by_dispatch) and its renderer refuses a group on them
    (in_flight_overlaps), while the claimant's own plan and render pass it by (is_own_claim). The claim ends as a
    dispatch does: when its notes are terminal, when it is released (`plan_wave.py --release <wave>c`), or stale after
    dispatch_ledger.STALE_DAYS. A mailed claim reaches no planner: a loop dispatches a claimed note, even
    after acknowledging one. `status` is each note's status, None for a note that does not exist; `editions_of` each
    note's declared editions: a 1985 note is never claimed for account 1 (the 1985 rule)."""
    import dispatch_ledger  # noqa: PLC0415
    import work  # noqa: PLC0415
    bad = [i for i in ids if status.get(i) is None or status[i] in work.TERMINAL_STATUSES]
    if bad:
        raise ValueError(f"only an open kb/Work note can be claimed: {', '.join(bad)} is missing or terminal")
    if lane != LANE_1985 and (of_1985 := [i for i in ids if work_1985(None, [editions_of(i)])]):
        raise ValueError(f"{', '.join(of_1985)} declare editions: [1985]: 1985 work is account 2's (`{LANE_1985}`), "
                         f"and no claim moves it to `{lane}`")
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


def of_subject(s: subject.Subject) -> Owner:
    """THE OWNER OF A SUBJECT (module doc): its journal's account, or None when it names no account lane."""
    if s.account in mailbox.PARTIES:
        return Owner(s.account, "its journal's account (its submission's, or a claim)")
    return Owner(None, f"its journal names no account lane ({s.account!r}); {REMEDY}")


def ensure_owner_hold(journal: subject.Journal) -> str | None:
    """OWNER UNKNOWN HELD (module doc): a live subject no account owns gets a hold of cause OWNER UNKNOWN, once. Returns
    the line said when it was held now, else None."""
    s = subject.fold(journal.subject_id, journal.events())
    o = of_subject(s)
    if s.terminal or o.lane is not None or subject.OWNER_UNKNOWN in s.holds:
        return None
    journal.record(subject.Event(subject.Fact.HELD, s.head, data={"cause": subject.OWNER_UNKNOWN, "why": o.how}))
    return f"owner: {journal.subject_id}: HELD {OWNER_UNKNOWN} ({o.how})"


def claim_subject(journal: subject.Journal, lane: str, why: str, editions_of: Callable[[str], frozenset[int] | None],
                  by: str) -> subject.Subject:
    """`pipeline claim` (the duty L33): journal CLAIMED, the subject's account from now on, which releases its OWNER
    UNKNOWN hold. ValueError, with nothing written, for a lane that is no account lane, a claim with no why, or a 1985
    subject claimed for account 1 (the 1985 rule)."""
    if lane not in mailbox.PARTIES:
        raise ValueError(f"{lane!r} is no account lane ({', '.join(mailbox.PARTIES)})")
    if not why.strip():
        raise ValueError("a claim names its reason (--why)")
    s = subject.fold(journal.subject_id, journal.events())
    if lane != LANE_1985 and (rule := work_1985(s.branch, (editions_of(n) for n in s.notes))):
        raise ValueError(f"{journal.subject_id}: {rule}, and no claim moves it to `{lane}`")
    return journal.record(subject.Event(subject.Fact.CLAIMED, s.head,
                                        data={"account": lane, "why": why.strip(), "by": by}))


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
    ap.add_argument("--alert", metavar="SUBJECT", help="write one alert (alert_lane) with --body, --ref and --kind")
    ap.add_argument("--body", default="", help="the alert's text (with --alert)")
    ap.add_argument("--ref", default="", help="the path the alert points at (with --alert)")
    ap.add_argument("--kind", default="info", help="the alert's kind: info, question or publish (with --alert)")
    ap.add_argument("--to", help="the account lane the alert is about (with --alert; default: this process's lane)")
    ap.add_argument("--session", default="", help="who writes the alert (with --alert)")
    ap.add_argument("reports", nargs="*", type=pathlib.Path, help="report files whose branch's owner to print")
    a = ap.parse_args(argv)
    import reports as reports_mod  # noqa: PLC0415
    cdir = coord.coord_dir(a.coord)
    me = mine(cdir)
    if a.lane:
        print(me)
        return 0
    if a.alert:
        if not a.ref:
            print("⛔ an alert names the path it points at (--ref)")
            return 2
        return 0 if alert_lane(cdir, a.to or me, a.alert, a.body, a.ref, print, kind=a.kind, session=a.session) else 1
    print(f"this process runs as account lane `{me}`")
    if a.claim:
        import alloc  # noqa: PLC0415
        import work  # noqa: PLC0415
        status = {i.get("id"): i.get("status") for i in work.load()}
        try:
            e = claim(cdir, a.claim, a.reason, status, me,
                      lambda: str(alloc.allocate("wave", 1, REPO, cdir)[0]),
                      reports_mod.load_reports(coord.reports_dir(str(cdir))), register_editions())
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
