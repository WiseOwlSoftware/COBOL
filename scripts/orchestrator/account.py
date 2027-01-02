#!/usr/bin/env python3
"""The Claude account a script runs as: the ONE resolver of Claude Code's config dir, and the accounts table.

    python scripts/orchestrator/account.py [--json] [--account NAME | --config-dir DIR] [--repo DIR]
    python scripts/orchestrator/account.py --field config_dir|child_config_dir|name|project_dir|account_uuid|email
    python scripts/orchestrator/account.py --config-dir DIR --seed-plan | --seed-check   #
    python scripts/orchestrator/account.py [--config-dir DIR] --skill-review              #
    python scripts/orchestrator/account.py [--config-dir DIR] --memory-index              #
    python scripts/orchestrator/account.py --self-test

Design: docs/rearchitecture/DESIGN-orchestrator-loop.md section 2.1. The fix
lane runs from TWO Claude accounts at once (the operator on account 2, the Mythos work on account 1), so the account is
a PARAMETER of every coordination tool, never an assumption.

- The CONFIG DIR is `CLAUDE_CONFIG_DIR` when it is set, else `~/.claude`. Claude Code keeps its own files there:
  `settings.json`, `projects/<repo key>/<session>` transcripts, `skills/`, `plugins/`.
- The GLOBAL CONFIG, which names the signed-in account (`oauthAccount.accountUuid`), is `<config dir>/.claude.json`
  when `CLAUDE_CONFIG_DIR` is set and `~/.claude.json` when it is not (as measured on both accounts).
- The ACCOUNTS TABLE is `model_rules.json` `accounts`: per account its name, config dir (null = the default) and weekly
  reset, plus any `quota` keys that differ from the shared `quota`. A config dir the table does not name is an error,
  never a silent default: a new account is one row in the table.
- LAUNCHING a process as an account (`child_config_dir`): a row that names a config dir runs with `CLAUDE_CONFIG_DIR`
  set to it; the default row runs with the variable UNSET. Setting it to `~/.claude` is NOT the same: Claude Code would
  then look for its global config in `~/.claude/.claude.json` and find no sign-in.
- SEEDING a named account's config dir (`model_rules.json` `accounts.seed`): `--seed-plan` prints what
  `scripts/account-profile.ps1` copies, junctions and flags; `--seed-check` lists what is missing (tooling_check.py runs
  it at every session start). The default account is the source and needs no seed.
- The weekly /skill-doctor REVIEW covers a SKILL SET, not an account: the command reports what each
  skill costs and how often it is used "so you can decide which ones to turn off" (code.claude.com/docs/en/skills), and
  the pruning it drives edits the skills and plugins the seed copies. So `skill_review` answers "was THIS account's
  skill set reviewed within the week?" from every account's stamp: a review under an account whose skill set contains
  this one's covers it, which is how a freshly seeded account inherits its source's review instead of re-asking.
- The auto-MEMORY INDEX is `<config dir>/projects/<main checkout's repo key>/memory/MEMORY.md`, which every
  agent turn and every main-thread turn carries (about 4.9K tokens at 19.5K chars). It holds the anchors, the START HERE
  pointers and the standing rules, and stays under `MEMORY_INDEX_CAP_CHARS`: every dated decision, resume note and lane
  handoff is one line in `project_history_index.md` instead. `--memory-index` prints its size and exits 1 over the cap,
  and `session_probe.py` prints that line at every session start, so the drift is seen when it starts.
- TELEMETRY is per MACHINE, not per account: every account's settings export to the one sink on 127.0.0.1:4318, which
  writes `~/.claude/telemetry/<UTC day>.jsonl` (`otlp_sink.OUT_DIR`). Each `api_request` event carries the account id
  (`usage_report.ACCOUNT_ATTR`, `user.account_uuid`), and a consumer that needs one account's spend filters on it.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime
import json
import os
import pathlib
import re
import sys
from typing import Any, Mapping

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import coord  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

ENV = "CLAUDE_CONFIG_DIR"
# The owner's /skill-doctor review: a stamp file in the reviewing account's config dir, touched after the review; its
# mtime is the review's time. It is due again SKILL_REVIEW_DAYS later.
SKILL_REVIEW_STAMP = "wiseowl-cobol-skill-doctor.stamp"
SKILL_REVIEW_DAYS = 7
# The auto-memory index rides every turn of every session, so it is capped (19.5K chars was about 4.9K
# tokens a turn, $75 a week at the measured turn rate).
MEMORY_INDEX_CAP_CHARS = 6000


class UnknownAccount(LookupError):
    """The config dir (or the --account name) is not in model_rules.json `accounts`."""


@dataclasses.dataclass(frozen=True)
class Account:
    name: str
    config_dir: pathlib.Path
    explicit: bool               # the row names a config dir: CLAUDE_CONFIG_DIR is set to it (else the default, unset)
    weekly_reset: dict[str, Any]
    quota: dict[str, Any]        # the shared quota with this account's overrides applied
    # The owner's dated special cases (`quota_overrides`, kb/Work PB3305), validated by `_make`: (start or None, until,
    # the quota keys they set). Read them only through `quota_at`.
    quota_overrides: tuple[tuple[datetime.datetime | None, datetime.datetime, dict[str, Any]], ...] = ()

    def quota_at(self, now: datetime.datetime) -> dict[str, Any]:
        """The quota in force at `now`: `quota` with every dated override whose window holds `now` (`from` <= now <
        `until`) applied, in table order. An override past its `until` is inert, so it lapses by itself at the reset
        it names and no second change is needed to take it back."""
        q = dict(self.quota)
        for start, until, keys in self.quota_overrides:
            if (start is None or start <= now) and now < until:
                q.update(keys)
        return q

    @property
    def global_config(self) -> pathlib.Path:
        return self.config_dir / ".claude.json" if self.explicit else pathlib.Path.home() / ".claude.json"

    def _oauth(self) -> dict[str, Any]:
        try:
            data = json.loads(self.global_config.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            return {}
        return data.get("oauthAccount") or {} if isinstance(data, dict) else {}

    @property
    def uuid(self) -> str | None:
        """The signed-in account's id from the global config, which telemetry carries as `user.account_uuid`."""
        return self._oauth().get("accountUuid") or None

    @property
    def email(self) -> str | None:
        """The signed-in account's email (`--field email`), the account's identity for the scripts that report it."""
        return self._oauth().get("emailAddress") or None

    def project_dir(self, repo: pathlib.Path | str) -> pathlib.Path:
        """Where Claude Code keeps this repository's session transcripts: projects/<path with ':' '\\' '/' as '-'>."""
        return self.config_dir / "projects" / re.sub(r"[:\\/]", "-", str(repo))

    @property
    def child_config_dir(self) -> str:
        """The CLAUDE_CONFIG_DIR a child process must carry to run as this account; "" = the variable must be UNSET."""
        return str(self.config_dir) if self.explicit else ""

    def as_json(self, repo: pathlib.Path | str | None = None) -> dict[str, Any]:
        out = {"name": self.name, "config_dir": str(self.config_dir), "explicit": self.explicit,
               "child_config_dir": self.child_config_dir,
               "global_config": str(self.global_config), "account_uuid": self.uuid, "email": self.email, "weekly_reset": self.weekly_reset}
        if repo is not None:
            out["project_dir"] = str(self.project_dir(repo))
        return out


def default_config_dir() -> pathlib.Path:
    return pathlib.Path.home() / ".claude"


def config_dir(env: Mapping[str, str] | None = None) -> pathlib.Path:
    """`CLAUDE_CONFIG_DIR` or `~/.claude`: the one rule every script that reads Claude's own files uses."""
    v = (os.environ if env is None else env).get(ENV)
    return pathlib.Path(os.path.expanduser(v)) if v else default_config_dir()


def same_dir(a: pathlib.Path, b: pathlib.Path) -> bool:
    """Whether two paths name the same directory (case- and separator-insensitive where the OS is)."""
    return os.path.normcase(os.path.abspath(a)) == os.path.normcase(os.path.abspath(b))


def _table(rules: dict[str, Any]) -> list[dict[str, Any]]:
    rows = rules.get("accounts", {}).get("list") or []
    if not rows:
        raise UnknownAccount("model_rules.json has no `accounts.list`")
    return rows


def _make(row: dict[str, Any], cdir: pathlib.Path, explicit: bool, rules: dict[str, Any]) -> Account:
    quota = {**rules["quota"], **row.get("quota", {})}
    return Account(name=row["name"], config_dir=cdir, explicit=explicit, weekly_reset=_weekly_reset(row),
                   quota=quota, quota_overrides=_overrides(row, quota))


def _weekly_reset(row: dict[str, Any]) -> dict[str, Any]:
    """A row's `weekly_reset`, refused unless its `tz` is UTC. A weekly reset is a fixed instant, so a local wall-clock
    time moves an hour against it at every daylight saving change (the reset then reads an hour
    late)."""
    r = row["weekly_reset"]
    if r.get("tz") != "UTC":
        raise ValueError(f"model_rules.json accounts.list {row['name']!r} weekly_reset: tz must be \"UTC\" (a reset is a "
                         f"fixed instant; a local zone shifts it at each daylight saving change, kb/Work PB4746), got {r.get('tz')!r}")
    return r


#: The keys of a `quota_overrides` entry that are not quota keys.
OVERRIDE_META = ("from", "until", "_source")


def _overrides(row: dict[str, Any], quota: dict[str, Any]) -> tuple:
    """A row's `quota_overrides`, validated: each entry names its window (`until`, optionally `from`, ISO times with a
    zone), the owner's words (`_source`) and at least one key of the quota it changes. A malformed entry is an error,
    never a silently ignored row: an override the budget skips would leave the budget on the cap the owner lifted, and
    one without its source would be an overage nobody approved (overages are named special cases)."""
    out = []
    for i, o in enumerate(row.get("quota_overrides") or []):
        where = f"model_rules.json accounts.list {row['name']!r} quota_overrides[{i}]"
        keys = {k: v for k, v in o.items() if k not in OVERRIDE_META}
        unknown = sorted(k for k in keys if k not in quota)
        if not str(o.get("_source", "")).strip():
            raise ValueError(f"{where}: no `_source` (the owner's words that approved it)")
        if not keys or unknown:
            raise ValueError(f"{where}: " + (f"keys the quota does not have: {unknown}" if unknown else "sets no quota key"))
        try:
            until = datetime.datetime.fromisoformat(o["until"])
            start = datetime.datetime.fromisoformat(o["from"]) if o.get("from") else None
        except (KeyError, TypeError, ValueError) as e:
            raise ValueError(f"{where}: `until` (and `from`) must be ISO times with a zone: {e}") from None
        if until.tzinfo is None or (start is not None and start.tzinfo is None):
            raise ValueError(f"{where}: `until` and `from` need a zone (a bare time is ambiguous across hosts)")
        out.append((start, until, keys))
    return tuple(out)


def _row_dir(row: dict[str, Any]) -> pathlib.Path:
    return pathlib.Path(os.path.expanduser(row["config_dir"])) if row.get("config_dir") else default_config_dir()


def current(rules: dict[str, Any] | None = None, env: Mapping[str, str] | None = None) -> Account:
    """The account this process runs as: the table row whose config dir is `config_dir(env)`."""
    rules = rules or coord.rules()
    env = os.environ if env is None else env
    cdir = config_dir(env)
    for row in _table(rules):
        if same_dir(_row_dir(row), cdir):
            return _make(row, _row_dir(row), bool(row.get("config_dir")), rules)
    raise UnknownAccount(f"the Claude config dir {cdir} is not in model_rules.json accounts.list "
                         f"(known: {', '.join(r['name'] for r in _table(rules))}); add a row for it")


def by_name(name: str, rules: dict[str, Any] | None = None) -> Account:
    """A named account from the table (the operator estimating the other account's week)."""
    rules = rules or coord.rules()
    for row in _table(rules):
        if row["name"] == name:
            return _make(row, _row_dir(row), bool(row.get("config_dir")), rules)
    raise UnknownAccount(f"no account named {name!r} in model_rules.json accounts.list "
                         f"(known: {', '.join(r['name'] for r in _table(rules))})")


def resolve(name: str | None = None, rules: dict[str, Any] | None = None,
            env: Mapping[str, str] | None = None) -> Account:
    return by_name(name, rules) if name else current(rules, env)


def default_account(rules: dict[str, Any] | None = None) -> Account:
    """The first account of the table: the source every other account is seeded from."""
    rules = rules or coord.rules()
    return by_name(_table(rules)[0]["name"], rules)


def main_checkout(repo: pathlib.Path = coord.REPO) -> pathlib.Path:
    """The main working tree of `repo` (a linked worktree's sessions still keep their memory under the main one's key):
    the directory holding the git common dir (child_slots.git_common_dir, the one reader of it), or `repo`
    itself when it is no checkout."""
    import child_slots  # noqa: PLC0415  (scripts/, on the path through coord)
    try:
        return child_slots.git_common_dir(pathlib.Path(repo)).parent
    except (OSError, ValueError):
        return repo


def seed_plan(acct: Account, rules: dict[str, Any], repo: pathlib.Path) -> dict[str, Any]:
    """What `acct`'s config dir must carry, as concrete paths: {copy: [{from, to}], junction: [{link, target}],
    flags: {path, set}, never}. Empty for the first account, which is the source."""
    seed = rules["accounts"]["seed"]
    src = default_account(rules)
    if same_dir(acct.config_dir, src.config_dir):
        return {"account": acct.name, "source": True, "copy": [], "junction": [], "flags": None, "never": seed["never"]}
    key = re.sub(r"[:\\/]", "-", str(main_checkout(repo)))
    return {"account": acct.name, "source": False,
            "copy": [{"from": str(src.config_dir / c), "to": str(acct.config_dir / c)} for c in seed["copy"]],
            "junction": [{"link": str(acct.config_dir / j.format(repo_key=key)),
                          "target": str(src.config_dir / j.format(repo_key=key))} for j in seed["junction"]],
            "flags": {"path": str(acct.global_config), "set": seed["flags"]}, "never": seed["never"]}


@dataclasses.dataclass(frozen=True)
class MemoryIndex:
    path: pathlib.Path
    chars: int | None            # None: the file does not exist or cannot be read
    lines: int

    @property
    def over(self) -> bool:
        return self.chars is not None and self.chars > MEMORY_INDEX_CAP_CHARS

    def render(self) -> str:
        if self.chars is None:
            return f"memory index: none readable at {self.path} (absent, or no read access)"
        text = f"memory index: {self.chars} chars, {self.lines} lines (cap {MEMORY_INDEX_CAP_CHARS}) at {self.path}"
        if self.over:
            return (f"{text} - OVER THE CAP: move the dated decisions, resume notes and lane handoffs to "
                    f"project_history_index.md, one line each; every agent turn re-reads this file")
        return text


def memory_index(acct: Account, repo: pathlib.Path = coord.REPO) -> MemoryIndex:
    """The account's auto-memory index for `repo`'s main checkout (a linked worktree's sessions share its memory)."""
    path = acct.project_dir(main_checkout(repo)) / "memory" / "MEMORY.md"
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return MemoryIndex(path, None, 0)
    return MemoryIndex(path, len(text), len(text.splitlines()))


def _is_junction_to(link: pathlib.Path, target: pathlib.Path) -> bool:
    is_link = getattr(os.path, "isjunction", lambda p: False)(link) or os.path.islink(link)
    return is_link and same_dir(pathlib.Path(os.path.realpath(link)), pathlib.Path(os.path.realpath(target)))


def seed_problems(acct: Account, rules: dict[str, Any], repo: pathlib.Path) -> list[str]:
    """What `acct`'s config dir lacks of its seed, or []. Never reads credentials."""
    plan = seed_plan(acct, rules, repo)
    bad = [f"missing {c['to']} (from {c['from']})" for c in plan["copy"] if not pathlib.Path(c["to"]).exists()]
    bad += [f"{j['link']} is not a junction to {j['target']}" for j in plan["junction"]
            if not _is_junction_to(pathlib.Path(j["link"]), pathlib.Path(j["target"]))]
    if plan["flags"]:
        try:
            cfg = json.loads(pathlib.Path(plan["flags"]["path"]).read_text(encoding="utf-8"))
        except (OSError, ValueError):
            cfg = None
        if not isinstance(cfg, dict):
            bad.append(f"{plan['flags']['path']} is missing or unreadable (sign the account in: /login)")
        else:
            bad += [f"{plan['flags']['path']}: {k} is {cfg.get(k)!r}, want {v!r}"
                    for k, v in plan["flags"]["set"].items() if cfg.get(k) != v]
    return bad


def skill_set(acct: Account) -> frozenset[str]:
    """What /skill-doctor reviews for `acct`: the user skills in `<config dir>/skills` and the plugins its user
    `settings.json` enables. The project's own `.claude/skills` are the same for every account and are not part of it."""
    try:
        skills = {f"skill:{p.name}" for p in (acct.config_dir / "skills").iterdir() if p.is_dir()}
    except OSError:
        skills = set()
    try:
        settings = json.loads((acct.config_dir / "settings.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        settings = {}
    enabled = settings.get("enabledPlugins") if isinstance(settings, dict) else None
    plugins = {f"plugin:{k}" for k, v in enabled.items() if v} if isinstance(enabled, dict) else set()
    return frozenset(skills | plugins)


@dataclasses.dataclass(frozen=True)
class SkillReview:
    by: str              # the account whose stamp records the review
    stamp: pathlib.Path
    age_days: int


def skill_review(acct: Account, rules: dict[str, Any], now: datetime.datetime | None = None) -> SkillReview | None:
    """The newest /skill-doctor review younger than SKILL_REVIEW_DAYS that covers `acct`'s whole skill set, or None
    when the review is due. A review covers `acct` when the reviewing account's skill set CONTAINS `acct`'s: the owner
    pruned that set, and `acct` runs no skill outside it. The reviewer's set is read as it is now, the same reading an
    account's own stamp has always had. Every account in the table is a candidate: a freshly seeded
    account whose copied skills were reviewed under its source is not asked again."""
    now = now or datetime.datetime.now()
    mine = skill_set(acct)
    found: list[SkillReview] = []
    for row in _table(rules):
        other = _make(row, _row_dir(row), bool(row.get("config_dir")), rules)
        stamp = other.config_dir / SKILL_REVIEW_STAMP
        try:
            age = (now - datetime.datetime.fromtimestamp(stamp.stat().st_mtime)).days
        except OSError:
            continue
        if age < SKILL_REVIEW_DAYS and mine <= skill_set(other):
            found.append(SkillReview(other.name, stamp, age))
    return min(found, key=lambda r: r.age_days, default=None)


def _self_test() -> int:
    import tempfile
    fails, checked = [], []

    def check(what, got, want):
        checked.append(what)
        if got != want:
            fails.append(f"{what}: got {got!r}, want {want!r}")

    home = pathlib.Path.home()
    rules = coord.rules()
    check("unset -> ~/.claude", config_dir({}), home / ".claude")
    check("set -> that dir", config_dir({ENV: r"C:\x\.claude-config-claude"}), pathlib.Path(r"C:\x\.claude-config-claude"))
    a1 = current(rules, {ENV: str(home / ".claude-config-brent")})
    check("account 1's dir -> account1", (a1.name, a1.explicit), ("account1", True))
    check("account 1 is the source of the seed", seed_plan(default_account(rules), rules, coord.REPO)["source"], True)
    bare = current(dict(rules, accounts={"list": [dict(_table(rules)[0], config_dir=None)]}), {})
    check("a row without a dir is the default dir, launched with the variable unset", (bare.explicit, bare.child_config_dir), (False, ""))
    check("default global config is ~/.claude.json", bare.global_config, home / ".claude.json")
    check("account 1 resets Sunday 10:00 UTC", (a1.weekly_reset["weekday"], a1.weekly_reset["hour"], a1.weekly_reset["tz"]),
          (6, 10, "UTC"))
    a2 = current(rules, {ENV: str(home / ".claude-config-claude")})
    check("account 2's dir -> account2", (a2.name, a2.explicit), ("account2", True))
    check("account 2 resets Saturday 17:00 UTC", (a2.weekly_reset["weekday"], a2.weekly_reset["hour"], a2.weekly_reset["tz"]),
          (5, 17, "UTC"))
    check("explicit global config is inside the dir", a2.global_config, home / ".claude-config-claude" / ".claude.json")
    check("by name", by_name("account2", rules).config_dir, home / ".claude-config-claude")
    check("project dir key", a2.project_dir(r"E:\COBOL"), home / ".claude-config-claude" / "projects" / "E--COBOL")
    check("account 2 is seeded from account 1's dir", seed_plan(a2, rules, coord.REPO)["junction"][0]["target"].startswith(
        str(home / ".claude-config-brent")), True)
    check("account2 is launched with its dir", a2.child_config_dir, str(home / ".claude-config-claude"))
    try:
        current(rules, {ENV: r"Z:\nowhere\.claude-x"})
        check("unknown dir refused", "no error", "UnknownAccount")
    except UnknownAccount:
        check("unknown dir refused", True, True)
    with tempfile.TemporaryDirectory() as t:
        d = pathlib.Path(t)
        (d / ".claude.json").write_text(json.dumps({"oauthAccount": {"accountUuid": "u-1", "emailAddress": "a@b"}}), encoding="utf-8", newline="\n")
        row = {"name": "probe", "config_dir": str(d), "weekly_reset": {"weekday": 0, "hour": 0, "minute": 0, "tz": "UTC"},
               "quota": {"weekly_cap_pct": 50}}
        r2 = dict(rules, accounts={"list": [row]})
        p = current(r2, {ENV: str(d)})
        check("uuid and email read from the global config", (p.uuid, p.email), ("u-1", "a@b"))
        check("per-account quota override", (p.quota["weekly_cap_pct"], p.quota["daily_pct"]),
              (50, rules["quota"]["daily_pct"]))
        _quota_override_cases(check, rules, row, d)
        (d / ".claude.json").write_text("{not json", encoding="utf-8", newline="\n")
        check("unreadable global config -> no uuid", p.uuid, None)
    _skill_review_cases(check)
    _memory_index_cases(check)
    for f in fails:
        print("FAIL:", f)
    print(f"account self-test: {len(checked) - len(fails)}/{len(checked)} checks OK")
    return 1 if fails else 0


def _quota_override_cases(check, rules: dict[str, Any], row: dict[str, Any], d: pathlib.Path) -> None:
    """kb/Work PB3305: a dated override applies inside its window only, and a malformed one is refused."""
    tz = datetime.timezone(datetime.timedelta(hours=-7))
    at = lambda h: datetime.datetime(2026, 10, 16, h, 0, tzinfo=tz)  # noqa: E731
    o = {"from": at(9).isoformat(), "until": at(12).isoformat(), "weekly_cap_pct": 99, "_source": "owner: test"}
    p = current(dict(rules, accounts={"list": [dict(row, quota_overrides=[o])]}), {ENV: str(d)})
    check("override: before `from` the row's own cap", p.quota_at(at(8))["weekly_cap_pct"], 50)
    check("override: inside its window", p.quota_at(at(10))["weekly_cap_pct"], 99)
    check("override: inert at `until` (it lapses by itself)", p.quota_at(at(12))["weekly_cap_pct"], 50)
    check("override: the static quota is untouched", p.quota["weekly_cap_pct"], 50)
    bad = {"no _source": {k: v for k, v in o.items() if k != "_source"},
           "an unknown key": dict(o, weekly_cap=99),
           "no quota key": {"until": o["until"], "_source": "owner: test"},
           "a bare time": dict(o, until="2026-10-16T12:00:00")}
    for what, entry in bad.items():
        try:
            current(dict(rules, accounts={"list": [dict(row, quota_overrides=[entry])]}), {ENV: str(d)})
            check(f"override with {what} refused", False, True)
        except ValueError:
            check(f"override with {what} refused", True, True)
    # a weekly reset in a local zone is refused (it would shift an hour at each daylight saving change)
    local = dict(row, weekly_reset=dict(row["weekly_reset"], tz="America/Los_Angeles"))
    try:
        current(dict(rules, accounts={"list": [local]}), {ENV: str(d)})
        check("a weekly_reset in a local zone refused", False, True)
    except ValueError:
        check("a weekly_reset in a local zone refused", True, True)


def _skill_review_cases(check) -> None:
    """over temporary config dirs: a seeded account inherits its source's review, and only that."""
    import tempfile
    now = datetime.datetime(2026, 10, 7, 23, 47)
    with tempfile.TemporaryDirectory() as t:
        root = pathlib.Path(t)
        src, seeded = root / "src", root / "seeded"

        def give(d: pathlib.Path, skills: list[str], plugins: dict[str, bool]) -> None:
            d.mkdir(parents=True, exist_ok=True)
            for name in skills:
                (d / "skills" / name).mkdir(parents=True, exist_ok=True)
            (d / "settings.json").write_text(json.dumps({"enabledPlugins": plugins}), encoding="utf-8", newline="\n")

        def stamp(d: pathlib.Path, days_ago: float) -> None:
            (d / SKILL_REVIEW_STAMP).touch()
            t0 = (now - datetime.timedelta(days=days_ago)).timestamp()
            os.utime(d / SKILL_REVIEW_STAMP, (t0, t0))

        reset = {"weekday": 0, "hour": 0, "minute": 0, "tz": "UTC"}
        rules = {"quota": {}, "accounts": {"list": [{"name": "src", "config_dir": str(src), "weekly_reset": reset},
                                                    {"name": "seeded", "config_dir": str(seeded), "weekly_reset": reset}]}}
        give(src, ["humanizer", "synced"], {"csharp-lsp@x": True, "github@x": True, "off@x": False})
        give(seeded, ["humanizer", "synced"], {"csharp-lsp@x": True, "github@x": True})
        acct = current(rules, {ENV: str(seeded)})

        def got(who: Account = acct):
            r = skill_review(who, rules, now)
            return r and (r.by, r.age_days)

        check("PB2598: no stamp anywhere -> due", got(), None)
        stamp(src, 5.2)
        check("PB2598: a seeded copy of the set reviewed 5 days ago under its source -> covered", got(), ("src", 5))
        check("PB2598: the source is covered by its own review", got(current(rules, {ENV: str(src)})), ("src", 5))
        stamp(seeded, 1.5)
        check("PB2598: the newest covering review wins", got(), ("seeded", 1))
        (seeded / SKILL_REVIEW_STAMP).unlink()
        give(seeded, ["humanizer", "synced", "extra"], {"csharp-lsp@x": True, "github@x": True})
        check("PB2598: a skill outside the reviewed set -> due", got(), None)
        (seeded / "skills" / "extra").rmdir()
        give(seeded, ["humanizer", "synced"], {"csharp-lsp@x": True, "github@x": True, "off@x": True})
        check("PB2598: a plugin the reviewed set has disabled -> due", got(), None)
        give(seeded, ["humanizer"], {"github@x": True})
        check("PB2598: a subset of the reviewed set is covered", got(), ("src", 5))
        stamp(src, 7.0)
        check("PB2598: a review 7 days old is due again", got(), None)


def _memory_index_cases(check) -> None:
    """over a scratch config dir and repository: the key is the MAIN checkout's, the cap is exact."""
    from scratch_repo import ScratchRepo, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    root = scratch_dir("account-selftest-")
    cfg = root / "cfg"
    repo = ScratchRepo.init(root / "repo")
    repo.commit("base", allow_empty=True)
    wt = repo.worktree(root / "wt", branch="topic")
    reset = {"weekday": 0, "hour": 0, "minute": 0, "tz": "UTC"}
    rules = {"quota": {}, "accounts": {"list": [{"name": "m", "config_dir": str(cfg), "weekly_reset": reset}]}}
    acct = current(rules, {ENV: str(cfg)})
    key = re.sub(r"[:\\/]", "-", str(main_checkout(repo.path)))
    index = cfg / "projects" / key / "memory" / "MEMORY.md"
    check("PB3779: no index file -> reported unreadable",
          memory_index(acct, repo.path).render().startswith("memory index: none readable"), True)
    index.parent.mkdir(parents=True)
    index.write_text("a" * MEMORY_INDEX_CAP_CHARS, encoding="utf-8", newline="\n")
    m = memory_index(acct, repo.path)
    check("PB3779: an index exactly at the cap is not over", (m.chars, m.over), (MEMORY_INDEX_CAP_CHARS, False))
    index.write_text("a" * MEMORY_INDEX_CAP_CHARS + "\nb\n", encoding="utf-8", newline="\n")
    m = memory_index(acct, repo.path)
    check("PB3779: one char past the cap is over", (m.chars, m.lines, m.over), (MEMORY_INDEX_CAP_CHARS + 3, 2, True))
    check("PB3779: the over line says what to move and where", "project_history_index.md" in m.render(), True)
    check("PB3779: a linked worktree reads the main checkout's index", memory_index(acct, wt.path).path, index)
    index.write_bytes(b"\xff\xfe" + b"a" * 10)
    check("PB3779: a non-UTF-8 index is still sized, never reported absent", memory_index(acct, repo.path).chars is not None, True)


def main(argv: list[str] | None = None) -> int:
    ap =argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--json", action="store_true")
    who = ap.add_mutually_exclusive_group()
    who.add_argument("--account", help="a named account from the table instead of the one CLAUDE_CONFIG_DIR selects")
    who.add_argument("--config-dir", help="the account whose config dir this is")
    ap.add_argument("--repo", help="also print the repository's transcript dir (project_dir)")
    ap.add_argument("--field", help="print one field of the JSON form, bare (for PowerShell callers)")
    ap.add_argument("--seed-plan", action="store_true", help="print what account-profile.ps1 makes the dir carry")
    ap.add_argument("--seed-check", action="store_true", help="list what the dir lacks of its seed; exit 1 if anything")
    ap.add_argument("--skill-review", action="store_true",
                    help="say which account's /skill-doctor review covers this account's skill set; exit 1 if it is due")
    ap.add_argument("--memory-index", action="store_true",
                    help="print the auto-memory index's size against its cap (kb/Work PB3779); exit 1 if it is over")
    ap.add_argument("--rules", help="a model_rules.json to read instead of the repository's (a test seam)")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args(argv)
    if a.self_test:
        return _self_test()
    rules = coord.rules(pathlib.Path(a.rules) if a.rules else None)
    try:
        acct = resolve(a.account, rules, env={ENV: a.config_dir} if a.config_dir else None)
    except UnknownAccount as e:
        print(f"account: {e}", file=sys.stderr)
        return 2
    repo = pathlib.Path(a.repo) if a.repo else coord.REPO
    if a.seed_plan:
        print(json.dumps(seed_plan(acct, rules, repo), indent=1))
        return 0
    if a.seed_check:
        bad = seed_problems(acct, rules, repo)
        print("\n".join(bad) if bad else f"{acct.name}: seeded ({acct.config_dir})")
        return 1 if bad else 0
    if a.memory_index:
        m = memory_index(acct, repo)
        print(m.render())
        return 1 if m.over else 0
    if a.skill_review:
        r = skill_review(acct, rules)
        print(f"{acct.name}: reviewed {r.age_days} day(s) ago under {r.by} ({r.stamp})" if r
              else f"{acct.name}: the /skill-doctor review is due (no review in {SKILL_REVIEW_DAYS} days covers its skill set)")
        return 0 if r else 1
    out = acct.as_json(a.repo)
    if a.field:
        if a.field not in out:
            print(f"account: no field {a.field!r} (have {', '.join(out)})", file=sys.stderr)
            return 2
        v = out[a.field]
        print("" if v is None else (json.dumps(v) if isinstance(v, (dict, list)) else v))
    elif a.json:
        print(json.dumps(out, indent=1))
    else:
        print(f"{acct.name}: config dir {acct.config_dir}, account {acct.uuid or 'unknown (not signed in?)'}, "
              f"week resets {acct.weekly_reset}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
