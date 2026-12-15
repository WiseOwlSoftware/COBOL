#!/usr/bin/env python3
"""Cases of owner.py: a branch's owning account is read from its report's account field, else a train's
members, else the lane of the ledger group that is its dispatch, else it is UNKNOWN and refused loudly; and the drift test of the
owner's rule (each account runs its own branches start to finish): reports and survey rows of TWO accounts are
planted, and each account's train lane (its member selection), branch survey, landing lane and review lane take only that
account's own, pass over the other's with a line, and never read an unknown owner as their own. The incident it pins:
account 2's train lane built `train-20261205T001210Z` from account 1's branch `worktree-wf_37bfdf80-1fa-1`.
Run: python scripts/self_tests.py --only scripts/selftests/pipeline/owner/test_owner.py"""
from __future__ import annotations

import copy
import datetime as dt
import inspect
import json
import os
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

selftest_cases.subject(__file__)   # scripts/pipeline/owner.py: its directory on the path
from pipeline import owner as ow  # noqa: E402  (the one module object the lanes import)
import coord  # noqa: E402
import land_lane  # noqa: E402
import prune_worktrees as pw  # noqa: E402
import reports  # noqa: E402
from pipeline import subject  # noqa: E402
import review_lane  # noqa: E402
import train  # noqa: E402
import train_lane  # noqa: E402
from pipeline import lane_import  # noqa: E402  (scripts/pipeline/: the fold's readiness of the reports)

OP, MY = "operator", "mythos"
#: The branch of account 1 (lane `mythos`) that account 2's train lane must never take.
INCIDENT = "worktree-wf_37bfdf80-1fa-1"


def _write(d: Path, name: str, status: str, branch: str, head: str, account: str | None, extra: str = "",
           body: str = "## Rule\nx\n") -> Path:
    field = f" · **account:** `{account}`" if account else ""
    stamp = f"**ready-check:** `{head}` · audits GREEN · preflight GREEN (9 classes)\n" if status == "READY" else ""
    p = d / name
    p.write_text(f"{status}\n# x\n**Status:** {status} · **branch:** `{branch}` · **HEAD:** `{head}`{field}{extra}\n{stamp}\n{body}",
                 encoding="utf-8", newline="\n")
    return p


def _ledger(groups: list[tuple]) -> list[dict]:
    """Ledger groups from (wave, letter, lane, notes)."""
    return [{"wave": str(w), "letter": letter, "lane": lane, "notes": list(notes), "files": []}
            for w, letter, lane, notes in groups]


def _two_accounts(d: Path) -> dict[str, str]:
    """Each account's READY reports, one with no readable owner, and the incident's branch: {branch: its tip}."""
    _write(d, "w20262320a-PB6712-report.md", "READY", "b-op-1", "1" * 12, OP)
    _write(d, "w20262320b-PB6762-report.md", "READY", "b-op-2", "2" * 12, OP)
    _write(d, "w20262321c-PB6761-report.md", "READY", INCIDENT, "3" * 12, MY)
    _write(d, "w20262322a-PB5577-report.md", "READY", "b-my-ledger", "4" * 12, None)   # its wave's ledger lane: mythos
    _write(d, "w20262390a-PB9-report.md", "READY", "b-nobody", "5" * 12, None)        # no field, no ledger lane
    return {"b-op-1": "1" * 12, "b-op-2": "2" * 12, INCIDENT: "3" * 12, "b-my-ledger": "4" * 12, "b-nobody": "5" * 12}


LEDGER = _ledger([(20262320, "a", OP, ["PB6712"]), (20262320, "b", OP, ["PB6762"]), (20262321, "c", MY, ["PB6761"]),
                  (20262322, "a", MY, ["PB5577"])])


def case_010_the_owner_is_the_field_then_a_trains_members_then_the_ledgers_wave(expect):
    d = scratch_dir("owner-rules-")
    _write(d, "w100a-PB1-report.md", "READY", "b-op", "a" * 12, OP)
    _write(d, "w100b-PB2-report.md", "READY", "b-my", "b" * 12, MY)
    _write(d, "w101a-PB3-report.md", "DONE", "b-ledger", "c" * 12, None)
    _write(d, "w102a-PB4-report.md", "DONE", "b-none", "d" * 12, None)
    _write(d, "w103a-PB5-report.md", "DONE", "b-bad", "e" * 12, "account1")
    _write(d, "w104a-PB6-report.md", "DONE", "b-both", "f" * 12, None)
    members = "## Members\n- `b-op` (PB1, report w100a-PB1-report.md, tip `aaaaaaaaaaaa`)\n"
    _write(d, "w100t1-PB1-report.md", "DONE", "train-T1", "9" * 12, None, " · **Train:** `T1`", members + "\n## Gate\nx\n")
    mixed = members + "- `b-my` (PB2, report w100b-PB2-report.md, tip `bbbbbbbbbbbb`)\n"
    _write(d, "w100t2-PB2-report.md", "DONE", "train-T2", "8" * 12, None, " · **Train:** `T2`", mixed + "\n## Gate\nx\n")
    reps = reports.load_reports(d)
    by = {r.branch: r for r in reps}
    acc = ow.Accounts.of(OP, reps, _ledger([(101, "a", MY, ["PB3"]), (104, "a", OP, ["PB6"]), (104, "a", MY, ["PB6"])]))
    got = {b: acc.owner(by[b]) for b in ("b-op", "b-my", "b-ledger", "b-none", "b-bad", "b-both", "train-T1", "train-T2")}
    expect.equal("the report's account field first; a train with none takes its members' owner; else its dispatch group's lane of its "
                 "wave; else no owner",
                 {b: o.lane for b, o in got.items()},
                 {"b-op": OP, "b-my": MY, "b-ledger": MY, "b-none": None, "b-bad": None, "b-both": None, "train-T1": OP,
                  "train-T2": None})
    expect.equal("each unknown says why: no ledger lane, a field naming no lane, a wave both lanes recorded, two accounts' "
                 "members", ("no dispatch-ledger group of wave 102" in got["b-none"].how,
                             "`account1`, which is no account lane" in got["b-bad"].how,
                             "both lanes recorded group w104a" in got["b-both"].how,
                             "two accounts'" in got["train-T2"].how), (True, True, True, True))
    expect.equal("the reports' reader reads the field and a train's members (one reader of a report)",
                 (by["b-op"].account, by["b-none"].account, by["train-T2"].members, by["b-op"].members),
                 (OP, None, ("b-op", "b-my"), ()))
    expect.equal("for this account (operator) its own branch is no foreign one; another's is OTHER ACCOUNT; an unknown one is "
                 "OWNER UNKNOWN, loud, with the remedy, never read as this account's",
                 (acc.foreign(by["b-op"]), acc.foreign(by["b-my"])[0], acc.foreign(by["b-none"])[0],
                  acc.foreign(by["b-none"])[1].startswith("⛔") and ow.REMEDY in acc.foreign(by["b-none"])[1]),
                 (None, ow.OTHER_ACCOUNT, ow.OWNER_UNKNOWN, True))
    mine_my = ow.Accounts.of(MY, reps, [])
    expect.equal("the same reports read for the other account (mythos) swap: its own is no foreign one",
                 (mine_my.foreign(by["b-my"]), mine_my.foreign(by["b-op"])[0]), (None, ow.OTHER_ACCOUNT))
    try:
        ow.Accounts("account2", (), {}.get)
        refused = ""
    except ValueError as e:
        refused = str(e)
    expect.equal("an account that is no lane is refused: a lane's owner is never read for an unknown account",
                 "no account lane" in refused, True)


def case_015_the_ledger_attributes_a_report_only_to_the_group_that_is_its_dispatch(expect):
    d = scratch_dir("owner-ledger-match-")
    _write(d, "w20262450a-PB6874-report.md", "READY", "b-own", "a" * 12, None)
    _write(d, "w20262450b-PB6967-report.md", "READY", "b-foreign-lead", "b" * 12, None)   # group b exists; PB6967 is not its note
    _write(d, "w20262450c-PB6874-report.md", "READY", "b-no-letter", "c" * 12, None)      # wave in the ledger; no group c
    _write(d, "w20262451a-PB1-report.md", "READY", "b-no-wave", "d" * 12, None)           # wave in no group
    ledger = _ledger([(20262450, "a", MY, ["PB6874"]), (20262450, "b", MY, ["PB6874", "PB6886"])])
    by = {r.branch: r for r in reports.load_reports(d)}
    acc = ow.Accounts.of(OP, by.values(), ledger)
    got = {b: acc.owner(r) for b, r in by.items()}
    expect.equal("the report of the group's own letter whose lead the group names is that group's lane; the same wave and "
                 "letter with a lead the group does not name, a wave with no group of the report's letter, and a wave no "
                 "group holds are all unknown",
                 {b: o.lane for b, o in got.items()},
                 {"b-own": MY, "b-foreign-lead": None, "b-no-letter": None, "b-no-wave": None})
    expect.equal("the mismatch names the group, the lead and the remedy",
                 ("`w20262450b` with PB6967 among its notes" in got["b-foreign-lead"].how,
                  "alloc.py wave" in got["b-foreign-lead"].how, "`w20262450c`" in got["b-no-letter"].how,
                  "no dispatch-ledger group of wave 20262451" in got["b-no-wave"].how), (True, True, True, True))
    expect.equal("an unknown owner is never this account's, so the foreign lane passes it over loudly",
                 acc.foreign(by["b-foreign-lead"])[0], ow.OWNER_UNKNOWN)


def case_020_each_accounts_train_lane_takes_only_its_own_members(expect):
    d = scratch_dir("owner-train-")
    tips = _two_accounts(d)
    reps = reports.load_reports(d)
    for me, want in ((OP, ["b-op-1", "b-op-2"]), (MY, [INCIDENT, "b-my-ledger"])):
        acc = ow.Accounts.of(me, reps, LEDGER)
        got = lane_import.readiness(reps, tips.get, lambda b: False, accounts=acc)
        ready, refused = got.ready, got.refused
        expect.equal(f"{me}: the READY branches are its own only, each carrying its owner",
                     ([r.branch for r in ready], {r.owner for r in ready}), (want, {me}))
        others = sorted(b for b in tips if b not in want and b != "b-nobody")
        expect.equal(f"{me}: the other account's READY branches are refused OTHER ACCOUNT, the unknown one OWNER UNKNOWN, "
                     f"never silently dropped",
                     ({b: refused.get(b, "")[:len(ow.OTHER_ACCOUNT)] for b in others}, refused.get("b-nobody", "")[:13]),
                     ({b: ow.OTHER_ACCOUNT for b in others}, ow.OWNER_UNKNOWN))
        expect.equal(f"{me}: the solo refusal counts only its own READY branches (the other's ride the other's train)",
                     sorted(train.waiting_ready(reps, tips.get, lambda b: False, accounts=acc)), sorted(want))
    mixed = [train.Ready("b-op-1", reps[0], tips["b-op-1"], OP), train.Ready(INCIDENT, reps[2], tips[INCIDENT], MY)]
    try:
        train.train_owner(mixed)
        why = ""
    except train.TrainError as e:
        why = str(e)
    expect.equal("a train of two accounts' branches is never built", "one account's branches" in why and INCIDENT in why, True)
    try:
        train.build(mixed, "TX", d / "never", 1, 1, d)
        built = True
    except train.TrainError:
        built = False
    expect.equal("... `build` refuses it before any worktree is made", (built, (d / "never").exists()), (False, False))
    own = [train.Ready("b-op-1", reps[0], tips["b-op-1"], OP), train.Ready("b-op-2", reps[1], tips["b-op-2"], OP)]
    name, text = train.train_report("T1", "train-T1", str(d / "wt"), "f" * 40, "e" * 40, 20262320, "PB6712", 1, own, {})
    released = d / name.removesuffix(train.PENDING)
    released.write_text(text, encoding="utf-8", newline="\n")
    rep = reports.parse_report(released)
    expect.equal("a train's report carries its members' owner in its account field, which the reader reads back",
                 (rep.account, ow.Accounts.of(MY, reports.load_reports(d), LEDGER).foreign(rep)[0]), (OP, ow.OTHER_ACCOUNT))


def case_030_the_loops_train_lane_never_takes_the_other_accounts_ready_branch(expect):
    # The incident, at the train lane's own member selection (train_lane.real_effects: the reports of the coordination
    # directory, the account this process runs as): account 2 (operator) never takes account 1's READY branch.
    cdir = scratch_dir("owner-train-lane-")
    rdir = coord.reports_dir(str(cdir))
    rdir.mkdir(parents=True)
    tips = _two_accounts(rdir)
    coord.write_json(cdir / coord.DISPATCH_LEDGER, {"groups": LEDGER})
    (cdir / "operator-session.json").write_text(json.dumps({"config_dir": str(cdir / "acct2")}), encoding="utf-8",
                                                newline="\n")
    own = {OP: ("b-op-1", "b-op-2"), MY: (INCIDENT, "b-my-ledger")}
    for me in (OP, MY):   # each account's survey reads its own branches READY (train_lane.offered asks it)
        survey = land_lane.survey_path(cdir, me)
        survey.parent.mkdir(parents=True, exist_ok=True)
        coord.write_json(survey, {"at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"),
                                  "rows": [{"name": b, "state": "READY" if b in own[me] else
                                            ow.OWNER_UNKNOWN if b == "b-nobody" else ow.OTHER_ACCOUNT} for b in tips]})
    saved = (train.tip_of, subject.landed, os.environ.get("CLAUDE_CONFIG_DIR"), ow.register_editions)
    train.tip_of, subject.landed = tips.get, (lambda b, repo=None: False)
    # the incident's notes declare editions in the live register; this replay is of the accounts alone (case_120 is the
    # 1985 rule's)
    ow.register_editions = lambda: (lambda note: None)
    picked = {}
    try:
        for me, config in ((OP, cdir / "acct2"), (MY, cdir / "acct1")):
            os.environ["CLAUDE_CONFIG_DIR"] = str(config)
            said: list[str] = []
            members = [r.branch for r in train_lane.real_effects(cdir, cdir, said.append).ready()]
            picked[me] = (members, said)
    finally:
        train.tip_of, subject.landed, ow.register_editions = saved[0], saved[1], saved[3]
        if saved[2] is None:
            os.environ.pop("CLAUDE_CONFIG_DIR", None)
        else:
            os.environ["CLAUDE_CONFIG_DIR"] = saved[2]
    expect.equal("account 2's train lane (operator) takes only its own READY branches, never account 1's 1fa-1",
                 picked[OP][0], ["b-op-1", "b-op-2"])
    expect.equal("account 1's train lane (mythos) takes only its own, 1fa-1 among them",
                 picked[MY][0], [INCIDENT, "b-my-ledger"])
    expect.equal("each passes over the other's and the unknown one with a line, once per step, the unknown one loudly",
                 ([any(INCIDENT in s and ow.OTHER_ACCOUNT in s for s in picked[OP][1]),
                   any("b-nobody" in s and ow.OWNER_UNKNOWN in s and "⛔" in s for s in picked[OP][1]),
                   any("b-op-1" in s and ow.OTHER_ACCOUNT in s for s in picked[MY][1])],
                  sum(INCIDENT in s for s in picked[OP][1])), ([True, True, True], 1))


def _rows(d: Path) -> list:
    """Survey rows of both accounts in every state, one with no readable owner, built on real indexed reports."""
    idx = {}
    for acct in (OP, MY):
        _write(d, f"w5{'1' if acct == OP else '2'}a-PB{'1' if acct == OP else '2'}-report.md", "DONE", f"r-{acct}",
               "a" * 12, acct)
    _write(d, "w59a-PB3-report.md", "DONE", "r-nobody", "a" * 12, None)
    for r in reports.report_index(d, lambda n: False):
        idx[r.name] = r
    by_acct = {OP: idx["w51a-PB1-report.md"], MY: idx["w52a-PB2-report.md"], None: idx["w59a-PB3-report.md"]}
    rows = []
    states = ("READY", "WAITING FOR REVIEW", "WAITING TO LAND", "STOPPED", "BOUNCED", "DECISION", "IN FLIGHT", "LANDED")
    for acct in (OP, MY):
        for i, st in enumerate(states):
            rows.append(pw.Row(f"{acct}-{st.replace(' ', '-').lower()}", "CHECK", [], [], 1, str(d / f"wt-{acct}-{i}"),
                               None, 0, 999.0, "", by_acct[acct], st, f"its own evidence {i}", tip=f"{i}{'a' if acct == OP else 'b'}" * 6))
    rows.append(pw.Row("nobody-waiting-to-land", "CHECK", [], [], 1, str(d / "wt-nobody"), None, 0, 999.0, "", by_acct[None],
                       "WAITING TO LAND", "its own evidence", tip="c" * 12))
    return rows


def case_040_the_survey_reads_the_other_accounts_rows_other_account_and_an_unknown_one_loudly(expect):
    d = scratch_dir("owner-survey-")
    base = _rows(d)
    for me, other in ((OP, MY), (MY, OP)):
        rows = copy.deepcopy(base)
        pw.assign_owners(rows, ow.Accounts(me, [], {}.get))
        st = {r.name: (r.state, r.own_state, r.foreign) for r in rows}
        expect.equal(f"{me}: its own rows keep every state", {n: s[0] for n, s in st.items() if n.startswith(me)},
                     {r.name: r.state for r in base if r.name.startswith(me)})
        expect.equal(f"{me}: the other's rows read OTHER ACCOUNT in every state this account would act on, keeping their own "
                     "state; IN FLIGHT and LANDED keep theirs",
                     {n.split("-", 1)[1]: s for n, s in st.items() if n.startswith(other)},
                     {"ready": (ow.OTHER_ACCOUNT, "READY", ow.OTHER_ACCOUNT),
                      "waiting-for-review": (ow.OTHER_ACCOUNT, "WAITING FOR REVIEW", ow.OTHER_ACCOUNT),
                      "waiting-to-land": (ow.OTHER_ACCOUNT, "WAITING TO LAND", ow.OTHER_ACCOUNT),
                      "stopped": (ow.OTHER_ACCOUNT, "STOPPED", ow.OTHER_ACCOUNT),
                      "bounced": (ow.OTHER_ACCOUNT, "BOUNCED", ow.OTHER_ACCOUNT),
                      "decision": (ow.OTHER_ACCOUNT, "DECISION", ow.OTHER_ACCOUNT),
                      "in-flight": ("IN FLIGHT", "", ow.OTHER_ACCOUNT), "landed": ("LANDED", "", "")})
        nobody = next(r for r in rows if r.name == "nobody-waiting-to-land")
        expect.equal(f"{me}: a row whose owner cannot be read is OWNER UNKNOWN, loudly, with the remedy, never this account's",
                     (nobody.state, nobody.own_state, nobody.why.startswith("⛔"), ow.REMEDY in nobody.why,
                      "its own evidence" in nobody.why), (ow.OWNER_UNKNOWN, "WAITING TO LAND", True, True, True))
        held = pw.foreign_rows(rows)
        expect.equal(f"{me}: the planner holds every foreign branch but a landed one, an IN FLIGHT one included (kb/Work PB6059)",
                     sorted(held), sorted([r.name for r in rows if r.name.startswith(other) and not r.name.endswith("landed")]
                                          + ["nobody-waiting-to-land"]))
        expect.equal(f"{me}: the verdict line counts the other's rows and names the unknown one",
                     ("1 OWNER UNKNOWN" in pw.verdict(rows), "6 another account's" in pw.verdict(rows)), (True, True))
    params = inspect.signature(pw.survey).parameters
    expect.equal("the survey takes the account it is read for with no default (like `prs`), and the production survey "
                 "defaults to this process's own lane",
                 (params["account"].default is inspect.Parameter.empty,
                  inspect.signature(pw.live_survey).parameters["account"].default is pw.MINE,
                  "owner_mod.mine(cdir) if account is MINE" in inspect.getsource(pw.live_survey)), (True, True, True))


def case_050_each_accounts_landing_lane_lands_only_its_own(expect):
    d = scratch_dir("owner-land-")
    rows = _rows(d)
    pw.assign_owners(rows, ow.Accounts(OP, [], {}.get))
    cdir = d / "coord"
    (cdir / "scratch").mkdir(parents=True)
    dicts = land_lane.row_dicts(rows, {}, cdir)
    order = [r["name"] for r in dicts if r.get("own_state") == "WAITING TO LAND" or r["state"] == "WAITING TO LAND"]
    retry = {r["name"]: [{"rc": land_lane.EXIT_GATE_BUSY, "end_head": r["tip"], "ended": "2026-12-05T00:00:00+00:00"}]
             for r in dicts}
    rearmed = {r["name"]: {"head": r["tip"]} for r in dicts}
    expect.equal("candidates: only its own WAITING TO LAND row, even when the order, a retry or a re-arm names the other's",
                 sorted({r["name"] for r in land_lane.candidates(dicts, order, retry, rearmed)}
                        - {r["name"] for r in dicts if r["state"] in ("STOPPED", "BOUNCED", "READY", "WAITING FOR REVIEW",
                                                                      "DECISION", "IN FLIGHT", "LANDED")}),
                 ["operator-waiting-to-land"])
    expect.equal("a re-arm of the other's branch says why the tick does not land it",
                 ow.OTHER_ACCOUNT in land_lane.rearm_hold(rearmed["mythos-waiting-to-land"],
                                                          next(r for r in dicts if r["name"] == "mythos-waiting-to-land")),
                 True)
    started: list[str] = []
    said: list[str] = []
    pids = iter(range(41000, 42000))

    def start(argv, log):
        started.append(json.loads(Path(argv[-1]).read_text(encoding="utf-8"))["branch"])
        return next(pids)
    effects = land_lane.WatchEffects(rerun=lambda *a: (True, ""), requeue=lambda *a: (True, ""), alert=lambda *a: None,
                                     close=lambda *a: (True, ""),
                                     measure=lambda *a: None, red_facts=lambda *a: land_lane.RedFacts(unobserved="planted"),
                                     measure_red=lambda *a: None, open_causes=lambda: {}, cause_note=lambda cases: "PB0")
    land_lane.tick(cdir, d, survey=lambda repo, c: (dicts, order, {}), start=start, alive=lambda a: False,
                   wait_free=lambda rc, wt: (True, ""), effects=effects, trains=lambda c, r, s: None, say=said.append)
    expect.equal("the tick lands only this account's WAITING TO LAND branch", started, ["operator-waiting-to-land"])
    passed = [s for s in said if "passed over" in s]
    expect.equal("... and says each row it passes over, once, with its owner: the other's WAITING TO LAND, STOPPED and "
                 "BOUNCED rows and the unknown one",
                 sorted(s.split(": ")[1] for s in passed),
                 ["mythos-bounced", "mythos-stopped", "mythos-waiting-to-land", "nobody-waiting-to-land"])


def case_060_each_accounts_review_lane_reviews_only_its_own(expect):
    d = scratch_dir("owner-review-")
    rows = _rows(d)
    pw.assign_owners(rows, ow.Accounts(MY, [], {}.get))   # read for account 1 this time
    cdir = d / "coord"
    (cdir / "scratch").mkdir(parents=True)
    (cdir / "logs").mkdir()
    dicts = land_lane.row_dicts(rows, {}, cdir)
    for r in dicts:   # both BOUNCED rows are DIRTY: a conflict finisher's, for their own account only
        if r["name"].endswith("bounced"):
            r["conflicts"] = True
    t0 = dt.datetime.now(dt.timezone.utc).replace(microsecond=0)
    land_lane.lane_dir(cdir).mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(cdir), {"at": t0.isoformat(timespec="seconds"), "rows": dicts,
                                                                  "landing_order": []})
    said: list[str] = []
    pids = iter(range(51000, 52000))
    review_lane.tick(cdir, d, budget=lambda: "go", start=lambda argv, log: next(pids),
                     tip={r["worktree"]: r["tip"] for r in dicts}.get, brief_for=lambda b: f"BRIEF of {b}", now=t0,
                     say=said.append)
    started = sorted((review_lane.kind_of(j), j.subject) for j in review_lane.view(cdir).jobs)
    expect.equal("account 1's review lane starts a reviewer and a conflict finisher for its own branches only",
                 started, [(review_lane.CONFLICT, "mythos-bounced"), (review_lane.REVIEW, "mythos-waiting-for-review")])
    expect.equal("... and says each of the other's rows it passes over, and the unknown one is not among its candidates",
                 sorted(s.split(": ")[1] for s in said if "passed over" in s),
                 ["operator-bounced", "operator-stopped", "operator-waiting-for-review"])



def case_070_the_claim_command_runs_as_a_script(expect):
    # `owner.py --claim` died on `import work` (scripts/spec was never on its path) while every
    # in-process case passed, because the self-test harness puts scripts/spec on sys.path. Run it as the shell does.
    import subprocess  # noqa: PLC0415
    d = scratch_dir("owner-claim-cli-")
    env = {k: v for k, v in os.environ.items() if k != "PYTHONPATH"}
    r = subprocess.run([sys.executable, str(Path(ow.__file__)), "--coord", str(d), "--claim", "PB0", "--reason", "x"],
                       capture_output=True, text=True, encoding="utf-8", env=env, timeout=300)
    expect.equal("with no PYTHONPATH, --claim on a note that does not exist reaches the claim's own refusal (exit 2), "
                 "never an import error", (r.returncode, "only an open kb/Work note can be claimed" in r.stdout,
                                          "Traceback" in r.stderr), (2, True, False))
    expect.equal("and the ledger is untouched", (d / coord.DISPATCH_LEDGER).exists(), False)


def case_080_lane_prints_this_process_s_lane_alone_for_the_supervisor_s_lock(expect):
    """orchestrate.ps1 Take-Lock records its lane in the loop's lock from `owner.py --lane`: the bare lane, the same
    rule as `mine`, under the account the supervisor exports (here account 2, which operator-session.json names)."""
    import contextlib  # noqa: PLC0415
    import io  # noqa: PLC0415
    import account  # noqa: PLC0415
    d = scratch_dir("owner-lane-cli-")
    coord.write_json(d / "operator-session.json", {"account": "account2",
                                                   "config_dir": str(account.by_name("account2").config_dir)})
    saved = os.environ.get(account.ENV)
    got = {}
    try:
        for name, cfg in (("account2", str(account.by_name("account2").config_dir)), ("default", None)):
            if cfg is None:
                os.environ.pop(account.ENV, None)
            else:
                os.environ[account.ENV] = cfg
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                rc = ow.main(["--coord", str(d), "--lane"])
            got[name] = (rc, buf.getvalue(), ow.mine(d))
    finally:
        if saved is None:
            os.environ.pop(account.ENV, None)
        else:
            os.environ[account.ENV] = saved
    expect.equal("the lane alone, one line, and the same as `mine`, for each account (the default account is not the one "
                 "operator-session.json names: mythos)", got, {"account2": (0, f"{OP}\n", OP), "default": (0, f"{MY}\n", MY)})


def _as_operator(cdir: Path):
    """The environment of a process that runs as account 2 (`operator-session.json` names its config dir), restored after."""
    import contextlib  # noqa: PLC0415
    import account  # noqa: PLC0415

    @contextlib.contextmanager
    def run():
        coord.write_json(cdir / "operator-session.json", {"account": "account2",
                                                       "config_dir": str(account.by_name("account2").config_dir)})
        saved = os.environ.get(account.ENV)
        os.environ[account.ENV] = str(account.by_name("account2").config_dir)
        try:
            yield
        finally:
            if saved is None:
                os.environ.pop(account.ENV, None)
            else:
                os.environ[account.ENV] = saved
    return run()


def case_090_replay_a_stalled_branch_of_account_1_is_mailed_to_account_1_whichever_account_the_driver_runs_under(expect):
    """The incident it pins: integration-pipeline-6 (account 1's, lane `mythos`) read BOUNCED for 61 minutes and the
    review lane mailed `Branch stalled` to `operator`, account 2's inbox, which forwarded it by hand: the lane's writer
    addressed every alert to "the account the loop runs under". One driver ticks both accounts' lanes, so the alert goes
    to the account that owns the branch (owner.alert_lane); the control is account 2's own branch."""
    import mailbox  # noqa: PLC0415
    d = scratch_dir("owner-stall-")
    cdir = d / "coord"
    (cdir / "scratch").mkdir(parents=True)
    (cdir / "logs").mkdir()
    at = dt.datetime(2026, 12, 14, 9, 0, tzinfo=dt.timezone.utc)
    rows = [{"name": "integration-pipeline-6", "state": "BOUNCED", "tip": "a" * 40, "worktree": str(d / "wt-1"), "owner": MY},
            {"name": "operator-branch", "state": "BOUNCED", "tip": "b" * 40, "worktree": str(d / "wt-2"), "owner": OP}]
    said: list[str] = []
    with _as_operator(cdir):
        review_lane.stalled(cdir, rows, [], at, said.append)
        review_lane.stalled(cdir, rows, [], at + dt.timedelta(minutes=review_lane.IDLE_ALERT_MIN + 1), said.append)
        inbox = {lane: sorted(m["subject"] for m in mailbox.listing(cdir, lane)) for lane in (MY, OP)}
    expect.equal("each account's inbox holds the stall of its own branch alone, the process running as account 2",
                 inbox, {MY: ["Branch stalled: integration-pipeline-6"], OP: ["Branch stalled: operator-branch"]})
    expect.equal("and nothing is said of a missing owner", [s for s in said if "no owning account" in s], [])


def case_100_an_alert_with_no_readable_owner_goes_to_the_running_account_and_says_so(expect):
    import mailbox  # noqa: PLC0415
    d = scratch_dir("owner-stall-unknown-")
    cdir = d / "coord"
    (cdir / "scratch").mkdir(parents=True)
    (cdir / "logs").mkdir()
    said: list[str] = []
    with _as_operator(cdir):
        ow.alert_lane(cdir, None, "Branch stalled: ownerless", "why", "ref", said.append)
        got = {lane: [m["subject"] for m in mailbox.listing(cdir, lane)] for lane in (MY, OP)}
    expect.equal("the running account (operator) is mailed", got, {MY: [], OP: ["Branch stalled: ownerless"]})
    expect.equal("and the line names the alert and the remedy", [s for s in said if "no owning account could be read" in s
                                                                  and "Branch stalled: ownerless" in s and ow.REMEDY in s],
                 said)
    expect.equal("one line", len(said), 1)


def case_110_a_hand_integration_belongs_to_the_account_whose_branches_it_carries(expect):
    """integration-pipeline-6 had no report, so no owner: every account's lane read it as its own and the stall alert had
    no addressee but the running account. It is owned by the one account that owns every part it carries."""
    d = scratch_dir("owner-integration-")
    base = _rows(d)
    by = {r.name: r for r in base}

    def survey(carried_by: list[str], me: str) -> pw.Row:
        rows = copy.deepcopy(base)
        integ = pw.Row("integration-pipeline-6", "CHECK", [], [], 1, str(d / "wt-int"), None, 0, 999.0, "", None, "BOUNCED",
                       "its own evidence", tip="e" * 12)
        for r in rows:
            if r.name in carried_by:
                r.carrier = integ.name
        rows.append(integ)
        pw.assign_owners(rows, ow.Accounts(me, [], {}.get))
        return integ
    mine = survey(["mythos-ready", "mythos-stopped"], MY)
    expect.equal("account 1's own integration: owner mythos, its state and no foreign mark",
                 (mine.owner, mine.state, mine.foreign), (MY, "BOUNCED", ""))
    theirs = survey(["mythos-ready", "mythos-stopped"], OP)
    expect.equal("seen from account 2: owner mythos, and it reads OTHER ACCOUNT, BOUNCED kept for its owner",
                 (theirs.owner, theirs.state, theirs.own_state, theirs.foreign), (MY, ow.OTHER_ACCOUNT, "BOUNCED", ow.OTHER_ACCOUNT))
    control = survey(["operator-ready"], OP)
    expect.equal("control: account 2's integration is account 2's own", (control.owner, control.state, control.foreign),
                 (OP, "BOUNCED", ""))
    mixed = survey(["mythos-ready", "operator-ready"], OP)
    expect.equal("parts of two accounts: no owner, and no foreign mark (alert_lane then says so)",
                 (mixed.owner, mixed.state, mixed.foreign), ("", "BOUNCED", ""))
    none = survey([], OP)
    expect.equal("a carrier of nothing has no owner", none.owner, "")
    expect.equal("a report-less branch of another name has no owner either", by["nobody-waiting-to-land"].owner, "")


E1985, E2002 = frozenset({1985}), frozenset({2002})
EDITIONS = {"PB85": E1985, "PB02": E2002, "PB8502": frozenset({1985, 2002})}


def case_120_1985_work_is_account_2_s_and_no_report_or_claim_moves_it(expect):
    d = scratch_dir("owner-1985-")
    _write(d, "w20262330a-PB85-report.md", "READY", "b-85-my", "5" * 12, MY)
    _write(d, "w20262330b-PB85-report.md", "READY", "b-85-none", "6" * 12, None)
    _write(d, "w20262330c-PB02-report.md", "READY", "suite85-x", "7" * 12, None)
    _write(d, "w20262330d-PB8502-report.md", "READY", "b-both", "8" * 12, MY)
    _write(d, "w20262330e-PB02-report.md", "READY", "b-02-my", "9" * 12, MY)
    reps = {r.branch: r for r in reports.load_reports(d)}
    acc = ow.Accounts.of(OP, list(reps.values()), [], EDITIONS.get)
    got = {b: acc.owner(r).lane for b, r in reps.items()}
    expect.equal("a report naming account 1 for a 1985 note is OWNER UNKNOWN; one naming no account, a 1985 note's or "
                 "a suite85-* branch's, is account 2's; a note of 1985 and another edition, and a 2002 note, follow the "
                 "report", got, {"b-85-my": None, "b-85-none": OP, "suite85-x": OP, "b-both": MY, "b-02-my": MY})
    expect("the unknown one says why: the field and the rule",
           "names `mythos`" in acc.owner(reps["b-85-my"]).how and "1985" in acc.owner(reps["b-85-my"]).how,
           acc.owner(reps["b-85-my"]).how)

    cdir = scratch_dir("owner-1985-claim-")
    st = {"PB85": "open", "PB02": "open"}
    try:
        ow.claim(cdir, ["PB85"], "x", st, MY, lambda: "20269990", [], EDITIONS.get)
        refused = ""
    except ValueError as exc:
        refused = str(exc)
    expect("a claim of a 1985 note for account 1 is refused, naming the rule",
           "1985 work is account 2's" in refused and not (cdir / coord.DISPATCH_LEDGER).exists(), refused)

    def journal(sid: str, data: dict) -> subject.Journal:
        j = subject.Journal(cdir, sid)
        j.record(subject.Event(subject.Fact.SUBMIT, "a" * 12, data=data))
        return j
    nobody = journal("b-nobody@aaaa", {"branch": "b-nobody", "notes": ["PB02"]})
    said = ow.ensure_owner_hold(nobody)
    again = ow.ensure_owner_hold(nobody)
    s = subject.fold(nobody.subject_id, nobody.events())
    expect.equal("a subject no account owns is HELD OWNER UNKNOWN, once",
                 (bool(said), again, s.held is not None, list(s.holds), ow.of_subject(s).lane),
                 (True, None, True, [subject.OWNER_UNKNOWN], None))
    s = ow.claim_subject(nobody, MY, "account 1 runs it", EDITIONS.get, OP)
    expect.equal("the claim is its account from now on, and releases the hold",
                 (s.account, s.held, ow.of_subject(s).lane, ow.ensure_owner_hold(nobody)), (MY, None, MY, None))
    of85 = journal("b-85@aaaa", {"branch": "b-85", "notes": ["PB85"]})
    suite = journal("suite85-y@aaaa", {"branch": "suite85-y", "notes": []})
    refusals = []
    for j, lane, why in ((of85, MY, "x"), (suite, MY, "x"), (of85, "nobody", "x"), (of85, OP, " ")):
        try:
            ow.claim_subject(j, lane, why, EDITIONS.get, OP)
            refusals.append("")
        except ValueError as exc:
            refusals.append(str(exc))
    expect.equal("a claim of 1985 work for account 1 (a 1985 note, a suite85-* branch), of no account lane, or with no "
                 "why is refused, with nothing written",
                 ([("1985" in r, "no account lane" in r, "--why" in r) for r in refusals],
                  [len(j.events()) for j in (of85, suite)]),
                 ([(True, False, False), (True, False, False), (False, True, False), (False, False, True)], [1, 1]))
    expect.equal("... and account 2's claim of it is taken", ow.claim_subject(of85, OP, "1985", EDITIONS.get, OP).account,
                 OP)


def case_130_pipeline_claim_is_the_verb_of_the_claim(expect):
    import subprocess  # noqa: PLC0415
    cdir = scratch_dir("owner-claim-verb-")
    for sid, branch in (("b-85@abc", "suite85-q"), ("b-y@abc", "b-y")):
        subject.Journal(cdir, sid).record(subject.Event(subject.Fact.SUBMIT, "abc", data={"branch": branch}))
    cli = Path(ow.__file__).parent / "cli.py"
    env = {k: v for k, v in os.environ.items() if k != "PYTHONPATH"}

    def claim(sid: str, lane: str) -> subprocess.CompletedProcess:
        return subprocess.run([sys.executable, str(cli), "claim", sid, "--account", lane, "--why", "t", "--coord", str(cdir)],
                              capture_output=True, text=True, encoding="utf-8", env=env, timeout=300)
    got = [claim("b-85@abc", MY), claim("b-y@abc", MY), claim("nope@abc", MY)]
    expect.equal("`pipeline claim` takes a claim (exit 0), refuses 1985 work for account 1 and a subject with no journal "
                 "(exit 2), with no traceback",
                 [(r.returncode, "Traceback" in r.stderr) for r in got], [(2, False), (0, False), (2, False)])
    expect.equal("... and the claim is journaled; the refused one is not",
                 (subject.fold("b-y@abc", subject.Journal(cdir, "b-y@abc").events()).account,
                  len(subject.Journal(cdir, "b-85@abc").events())), (MY, 1))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
