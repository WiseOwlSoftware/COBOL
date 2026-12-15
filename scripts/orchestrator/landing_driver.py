#!/usr/bin/env python3
"""landing_driver.py — THE LANDING DRIVER (decided in PB6579): one detached process per coordination directory that
takes the landing work of EVERY ACCOUNT LANE from READY to merged, each step started when the previous one ends, never
when a supervisor's 300 s timer next fires, and that needs no supervisor and no session to do it.

    python scripts/orchestrator/landing_driver.py ensure [--repo R] [--supervisor-pid P SETTINGS]  # start it when none runs
    python scripts/orchestrator/landing_driver.py drive [--repo R] [--successor-of PID]   # the driver itself, detached
    python scripts/orchestrator/landing_driver.py wake --why TEXT           # a new path: the driver's next cycle starts now (the wave)
    python scripts/orchestrator/landing_driver.py status                    # the run record, each lane's mode, grant and paths, the last steps
    python scripts/orchestrator/landing_driver.py grant --account NAME --days N --expires ISO --by WHO --owner-words TEXT
    python scripts/orchestrator/landing_driver.py grant --account NAME --end --by WHO [--why TEXT]   # the owner's grant
    python scripts/orchestrator/landing_measure.py gaps [--since ISO]       # waits between steps above a minute (its measure)
SETTINGS, a supervisor's for its own lane: --claude=PIECE ... --permission-mode M --max-agents N [--telemetry-dir T]
(`--max-agents 0`: that lane has no review step).

WHY. The rule: "Each path to main should run sequentially, not wait indefinitely for some random
other process to detect its waiting and pick it up". The lanes (land_lane.py, review_lane.py, train_lane.py) are
state machines that each advance one step per tick; a tick every `-LandLaneSeconds` (300 s) would make a gate that
ended one second after a tick wait 299 s for the release, the review that follows another tick, the finisher a
third: a path of eight steps would pay its waits eight times (measured DONE -> clean p90 215 min).

THE DRIVER keeps those state machines and is the ONLY thing that runs them for the loop: the supervisor ticks no lane
(orchestrate.ps1 Step-Lane only runs `ensure`). Its CYCLE runs, for each ACCOUNT LANE in turn (mailbox.PARTIES:
`operator`, `mythos`), that lane's steps, each a process of its own launched AS the lane's account (`lane_account`:
CLAUDE_CONFIG_DIR set to the account's `child_config_dir`, or unset for the default account), so each lane's tick surveys
and acts on its own branches (owner.mine) and every agent it starts spends that account's quota. Each step runs the code
on disk now, and a step that fails is said and the cycle goes on:
  1. `land`    `land_lane.py tick`: reap, survey, the queue watch (the merge watch, bounces to the finisher), the train
               lane's step (build, gate, release on GREEN, bisection on RED), the landings (`enqueue.py land` at once on a
               clean review);
  2. `review`  `review_lane.py tick`: the ONE reviewer of a branch the train released, and the ONE finisher of a FINDINGS,
               CONFLICT, REFUSAL or BOUNCE stop (a finisher's new head is a new READY report, so the next cycle gates it:
               round k+1). A lane whose supervisor passed `--max-agents 0` (-ReviewAgents 0) has no review step
               (`cycle_steps`).
A step record (steps.jsonl) and the run record name the lane. After a cycle the driver waits only while it must: FAST_S
when a lane that acts has a path in flight (`paths`: a step of it runs outside the driver, or the driver's next cycle
can advance it), IDLE_S when none has. A step that ends GREEN or a gate that finishes is therefore picked up within
FAST_S, not within a supervisor tick. A branch only the operator can move (a STOPPED landing, a queue watch that has
ALERTED, a bounce HELD for its cause's fix, a review lane hold at its tip) is no path in flight: polling it every FAST_S
moves nothing.

EACH LANE ACTS OR OBSERVES (docs/rearchitecture/DESIGN-landing-pipeline.md section 9.4), decided for each lane at the
start of each cycle (`plan_lane`). A lane ACTS unless
  a stop addressed to it stands (`land_lane.loop_stop`: the owner's global stop addresses every lane; the loop's own
    STOP and its fleet stop address the lane of the supervisor that runs or last ran the loop, coord.loop_lane);
  its account's quota is above its line (budget.py read AS that account, at the owner's grant in force for it: THE
    OWNER'S GRANT, below); or
  the driver cannot act as its account (`can_act`: its config directory names a signed-in account, `gh auth status`
    succeeds and `git ls-remote origin` answers, each run in that account's environment: checked, never assumed).
Then it OBSERVES and says why: its cycle is the landing tick with `--observe <why>` alone, which reaps, surveys, watches
the merge queue and writes the journals (a bounce among them) and starts no agent, no gate, no train and no landing;
the review step, which only starts agents, is left out. A lane no account of the table runs as runs no step. No mode
depends on a supervisor, a session or a logon: a lane's agents start exactly as its own tick starts them.

THE SUPERVISOR CONFIGURES, IT DOES NOT OWN. A supervisor's `ensure` names it (`--supervisor-pid`) and passes its
settings; `ensure` records them with that supervisor and its lane (`configure`, coord.LOOP_SUPERVISOR), and they are that
lane's settings for as long as that supervisor holds the loop's lock (`settings_in_force`). Without one, a lane runs on
the lanes' own tick defaults. No driver is bound to a supervisor: one that exits, restarts or never ran changes no lane's
mode. `-LandLaneSeconds 0` starts no driver and records nothing.

THE OWNER'S GRANT (DESIGN-landing-pipeline.md section 9.5). The quota plan's line is borrow 0; the one statement of
borrowed days is the owner's grant, recorded with an expiry in `<coord>/quota-grants.json` (budget.GRANTS) and read by
budget.py for the account it estimates (budget.grant_in_force), so no setting, flag or process carries borrowed days.
`grant` RECORDS the owner's words and decides nothing (budget.record_grant): each refusal is exit 2 with one line and
nothing written. A recorded entry prints budget.py's line for that account and wakes the driver (`wake`), so its next
cycle plans at the new line. A lane's plan carries the grant's words (`QuotaRead`): ACT names the grant it acts by, and
an OBSERVE for the quota names the grant in force, the expired newest one, a grant file problem, or no grant (NO_GRANT).
`status` prints each lane's grant in force or its expired newest one, read from the record.

A NEW PATH WAKES THE DRIVER (the rolling wave's hand-off). A path starts when an implementer returns READY or
DONE. The rolling wave reviews nothing itself (wf_rolling_wave.js): for that return it runs `wake`, which writes
`landing-driver/wake.json`. The driver's wait re-reads that record every POLL_S and starts its next cycle once the record
changed after the cycle before began (`wake_mark`), so a branch returned to an idle driver is built or reviewed within
POLL_S, not after the rest of an IDLE_S. `wake` starts no driver: that is `ensure`'s.

THE DRIVER FOLLOWS MAIN (`follow_main`, between cycles). While no live supervisor holds the loop's lock, the driver
adopts main itself (adopt_main.adopt: the AVAILABLE and STABLE rule, under its one-adopter lock); while one does, the
supervisor adopts between its units and the driver does not. Each step runs the lane code of the checkout as it is, so
an adoption reaches the steps at the next cycle. The driver's own code is every module it has loaded from the checkout
(`_own_files`, read from the process): when the checkout's HEAD has changed one of them since the driver started (an
adoption, the supervisor's or a hand fast-forward alike), it HANDS OVER: it starts a successor on the adopted code
(`drive --successor-of <pid>`, `hand_over`), which records the hand-over (`handover.json`), waits for its predecessor's
exit and takes the driver's lock (`take_over`); the predecessor ends once the record names its successor, its lock
released as it exits, never left behind. A successor that does not start or record within HANDOVER_S leaves the old
driver driving, said, and is not started again at the same commit; the lock makes two drivers impossible either way.

ONE DRIVER, RESUMED WHEN DEAD. `<coord>/landing-driver/driver.lock` is an OS lock (capacity.ExclusiveLock) the driver holds
for its life: a second `drive` finds it taken and ends, and a killed driver's lock is released by the OS, so `ensure` (what
the supervisor runs every lane period) starts a new one that continues from the lanes' own on-disk state (a train's journal, the
attempt records, the review runs): a killed driver costs one step. `run.json` names the driver, its pid, each lane's mode
and the step it is in, written BEFORE the step starts; `steps.jsonl` records the start and end of every step
(landing_measure.record_step, the measure's one writer), which `landing_measure.py gaps` and `summary` read.

THE PATH RECORDS. The driver is one process per coordination directory, not one per path: the paths share one gate slot
pool, and each lane already keeps a record PER PATH that names its step and head (a train's journal, a landing's attempt,
a reviewer's or finisher's run, a survey row). `paths` reads them, for one account lane, into one list, a `PathStep` per
path (its branch or train, the step that moves it next, its head, why), which `run.json` carries for each lane after
every cycle and `status` prints: what each path waits on, and that a dead driver's successor resumes each at the step its
own record names. An operator's or the enqueue unit's own `land_lane.py tick` still works beside the driver: each lane's
tick lock makes a tick that meets the driver's step wait for it, up to the lock's bound (`land_lane.take_tick_lock`), and
say so.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import io
import json
import os
import pathlib
import shutil
import subprocess
import sys
import time
from typing import Any, Callable, Mapping

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import account  # noqa: E402  (THE account table: the account a lane's steps run as)
import coord  # noqa: E402
import detached  # noqa: E402  (THE one bounded wait on a child, the driver's launch, the opener of a shared log)
import land_lane  # noqa: E402
import landing_measure  # noqa: E402  (the step records' one writer and reader)
import mailbox  # noqa: E402  (PARTIES: the account lanes)
import owner  # noqa: E402  (mine: THE lane of an environment)
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import git  # noqa: E402  (the one door to git)

DRIVER_DIR = landing_measure.DRIVER_DIR   # the step records sit beside the run record
LOCK = "driver.lock"
RUN = "run.json"
#: The wake record (module doc, A NEW PATH WAKES THE DRIVER): written by `wake`, read by the driver's wait.
WAKE = "wake.json"
#: The wait between cycles while a path is in flight, and while nothing is.
FAST_S = 30
IDLE_S = 300
#: A step that outlasts this is killed (its lane's own tick is a minute or two; a hung one must not stop the driver).
STEP_TIMEOUT_S = 1800
#: A check of an account (`can_act`) that outlasts this is a failed check.
CHECK_TIMEOUT_S = 120
#: How often the driver's wait re-reads the wake record.
POLL_S = 5
#: The host's scheduled task whose action runs `ensure` (module doc, ONE DRIVER): install-driver-task.ps1 registers it
#: under this name, which it reads from here.
TASK = "\\WiseOwl\\COBOL landing driver"
#: The one line that registers it: the owner runs it once, elevated, from the repository root (section 9.4).
INSTALL_COMMAND = "pwsh -NoProfile -File scripts\\orchestrator\\install-driver-task.ps1 -LogonType Password"
#: The hand-over record a successor writes (module doc, THE DRIVER FOLLOWS MAIN): {pid, of, at}.
HANDOVER = "handover.json"
#: How long a driver waits for its successor's record, and a successor for its predecessor's exit.
HANDOVER_S = 120
ACT, OBSERVE = "ACT", "OBSERVE"
#: Why a lane observes (module doc, EACH LANE ACTS OR OBSERVES): a stop addressed to it, its quota, or its account.
STOP, QUOTA, ACCOUNT = "stop", "quota", "account"
#: The account lanes the driver serves, in the order its cycle runs them.
LANES = mailbox.PARTIES

#: The survey states whose next step the driver's own cycle starts (the train lane builds a READY branch, the landing lane
#: lands a WAITING TO LAND one, the review lane reviews or finishes the other three: a TURNED BACK one through its
#: finisher job). STOPPED waits for the operator (but a CONFLICT or REFUSAL stop the review lane finishes, which `paths`
#: reads from the lane's own rules), and an ENQUEUED or NOT QUEUED branch is the queue watch's, which `paths` reads from
#: its attempt. A BOUNCED branch whose queue watch ended at a red (land_lane.bounce_stop) is in flight only while the
#: review lane's bounce finisher is due: a held one, or one whose finisher already ran at its head, is the operator's.
PATH_STATES = ("READY", "WAITING FOR REVIEW", "WAITING TO LAND", "BOUNCED", "TURNED BACK")

#: A lane's steps in the cycle, in order (`cycle_steps`): the measure's own names (landing_measure.DRIVER_STEP_NAMES),
#: whose gap rule reads only the wait from one to the next of one lane within a cycle.
STEP_NAMES = landing_measure.DRIVER_STEP_NAMES

Say = Callable[[str], None]
#: One step of the cycle: (name, argv). The argv is run as its own process.
Step = tuple[str, list[str]]
#: Runs one step: (argv, timeout in seconds, environment) -> (exit code, output).
Runner = Callable[[list[str], int, Mapping[str, str]], tuple[int, str]]
#: Reads a quota: (coordination directory, account name, telemetry directory or None) -> budget.py's decision at the
#: owner's grant in force for that account, with the grant's words (`QuotaRead`).
Quota = Callable[[pathlib.Path, str, str | None], "QuotaRead"]
#: Checks an account: (repository, account, its environment) -> why the driver cannot act as it, "" when it can.
Check = Callable[[pathlib.Path, account.Account, Mapping[str, str]], str]


def driver_dir(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / DRIVER_DIR


def log_path(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / "logs" / "landing-driver.log"


def now_iso(t: float | None = None) -> str:
    return dt.datetime.fromtimestamp(time.time() if t is None else t, dt.timezone.utc).isoformat(timespec="seconds")


def cycle_steps(cdir: pathlib.Path, repo: pathlib.Path, lane_args: list[str], review: bool = True,
                observe: str | None = None) -> list[Step]:
    """ONE LANE'S STEPS of the cycle (module doc), in order, from the lane code of the checkout `repo` (the checkout the
    driver adopts). `lane_args` is what the review lane's tick is given beside its repository (a live supervisor's
    settings for the lane: `Settings.review_args`; none: the tick's own defaults); `review` False (`--max-agents 0`)
    leaves the review step out. `observe` (why the lane observes) makes the steps the landing tick in OBSERVE alone."""
    py, lanes = sys.executable, repo / "scripts" / "orchestrator"
    steps: list[Step] = [("land", [py, str(lanes / "land_lane.py"), "--coord", str(cdir), "tick", "--repo", str(repo),
                                   *(["--observe", observe] if observe else [])])]
    if review and not observe:
        steps.append(("review", [py, str(lanes / "review_lane.py"), "--coord", str(cdir), "tick", "--repo", str(repo),
                                 *lane_args]))
    return steps


@dataclasses.dataclass(frozen=True)
class PathStep:
    """One path to main as its lane's own record shows it: `path` (a branch, or `train <id>`), `step` (what moves it next,
    one of STEP_OF's values), `head` (the commit the step is at, '' when the record names none) and `why` (the record)."""
    path: str
    step: str
    head: str
    why: str

    def line(self) -> str:
        return f"{self.path} @ {self.head[:10] or '?'}: {self.step} ({self.why})"


#: The step that moves a branch in a PATH_STATES survey state next: the train lane builds and gates a READY branch, the
#: review lane reviews a WAITING FOR REVIEW one and finishes a BOUNCED or TURNED BACK one, the landing lane lands a
#: WAITING TO LAND one.
STEP_OF = {"READY": "build", "WAITING FOR REVIEW": "review", "WAITING TO LAND": "land", "BOUNCED": "finish",
           "TURNED BACK": "finish"}


def paths(cdir: pathlib.Path, lane: str) -> list[PathStep]:
    """Every path of the account lane `lane` in flight now, one PathStep each (module doc, THE PATH RECORDS), read from
    the lanes' own records: the lane's open train, a landing attempt running, a reviewer or finisher job of the review
    lane with no result (its agent runs, or the jobs step resumes it), a queue watch not yet ended (merged, left or
    ALERTED), a CONFLICT, REFUSAL or BOUNCE stop or FINDINGS verdict whose finisher the review lane starts next, and a
    branch in a PATH_STATES state of the lane's own survey, less a BOUNCE stop whose finisher is not due (held for its
    cause's fix, or its finisher ran at its head); a branch an uncollected review lane hold at its tip gives to the
    operator is none. An attempt or a review lane job is the path of the lane whose survey reads its branch as its own (a
    branch that survey does not name is no path of the lane). A path the first of those already names is not listed again
    from a later one. Empty: nothing of the lane is in flight."""
    import review_lane  # noqa: PLC0415  (imports train: only the cadence needs them)
    import train_lane  # noqa: PLC0415
    out: list[PathStep] = []
    seen: set[str] = set()

    def add(p: PathStep, *names: str) -> None:
        if not seen.intersection(names or (p.path,)):
            out.append(p)
        seen.update(names or (p.path,))
    st = train_lane.open_train(cdir, lane)
    if st is not None:
        members = [m[0] for m in st.members]
        sub = f", bisecting ({st.subject})" if st.bisect is not None else ""
        add(PathStep(f"train {st.train}", "gate", str((st.gate or st.built or {}).get("head") or ""),
                     f"the train lane's open train: {st.phase}, {len(members)} member(s){sub}"), f"train {st.train}", *members)
    view = land_lane.view(cdir, lane)
    own = {str(r["name"]) for r in view.rows if not r.get("foreign")}
    latest = [(a, cls) for a, cls in view.latest if str(a.get("branch")) in own]
    rs = [j for j in review_lane.view(cdir).jobs if j.subject in own]
    for a, cls in latest:
        if cls == "running":
            add(PathStep(str(a["branch"]), "land", str(a.get("head") or ""), "a landing attempt runs"))
    for j in rs:
        if j.outcome is None:
            kind = review_lane.kind_of(j)
            add(PathStep(j.subject, "review" if kind == review_lane.REVIEW else "finish", str(j.head or ""),
                         f"a review lane {kind} agent runs"))
    for a, cls in latest:
        if cls == land_lane.DONE and (a.get("watch") or {}).get("state") not in land_lane.WATCH_DONE:
            add(PathStep(str(a["branch"]), "merge watch", str(a.get("end_head") or a.get("head") or ""),
                         f"enqueued, the queue watch reads {(a.get('watch') or {}).get('state') or 'nothing yet'}"))
    held = [(h["branch"], str(h.get("head") or "")) for h in coord.review_lane_holds(cdir) if not h.get("collected")]
    atts = land_lane.by_branch(land_lane.attempts(cdir))
    for r in view.rows:
        if r.get("foreign"):
            continue
        state, tip = r.get("state"), str(r.get("tip") or "")
        if any(b == r["name"] and review_lane.same_commit(head, tip) for b, head in held):
            continue
        # The review lane's own finisher rules (one rule, never a copy): a CONFLICT, REFUSAL or BOUNCE stop or a FINDINGS
        # verdict whose finisher its next tick starts is in flight, whatever survey state carries it (a FINDINGS row reads
        # DECISION).
        theirs = atts.get(r["name"], [])
        cause = review_lane.conflict_cause(r, theirs)
        if cause and r.get("worktree") and review_lane.plan_conflict(r, rs).launch:
            add(PathStep(str(r["name"]), "finish", tip, cause))
        elif (stop := review_lane.stop_cause(r, theirs)) and r.get("worktree") \
                and review_lane.plan_stop(stop[0], r, rs).launch:
            add(PathStep(str(r["name"]), "finish", tip, stop[1]))
        elif r.get("findings_file") and r.get("worktree") and r.get("report") \
                and (plan := review_lane.plan_findings(r, rs)).launch:
            add(PathStep(str(r["name"]), "finish", tip, f"review FINDINGS: {plan.why}"))
        elif state in PATH_STATES and land_lane.bounce_stop(r, theirs) is None:
            add(PathStep(str(r["name"]), STEP_OF[state], tip, f"the survey reads {state}"))
    return out


# ── the supervisor's settings ────────────────────────────────────────────────────────────────────────────────────────
@dataclasses.dataclass(frozen=True)
class Settings:
    """What a supervisor's `ensure` passed for its own lane (module doc, THE SUPERVISOR CONFIGURES): the review tick's
    `--claude` pieces, `--permission-mode` and `--max-agents` (0: no review step), and the telemetry directory both the
    review tick and the lane's quota reading use."""
    claude: tuple[str, ...] = ()
    permission_mode: str = "bypassPermissions"
    max_agents: int = 3
    telemetry_dir: str | None = None

    def review_args(self) -> list[str]:
        return ([f"--claude={c}" for c in self.claude] + ["--permission-mode", self.permission_mode, "--max-agents",
                str(self.max_agents)] + (["--telemetry-dir", self.telemetry_dir] if self.telemetry_dir else []))


def _loop_lock(cdir: pathlib.Path) -> dict[str, Any] | None:
    """The loop's lock as written ({pid, started_at, host}), or None when there is none or it cannot be read."""
    try:
        held = json.loads((cdir / coord.LOOP_LOCK).read_text(encoding="utf-8-sig"))
    except (OSError, ValueError):
        return None
    return held if isinstance(held, dict) else None


def supervisor_of(cdir: pathlib.Path) -> dict[str, Any] | None:
    """The supervisor holding the loop's lock now ({pid, started_at}), or None when none does (no lock, a stale one)."""
    held = _loop_lock(cdir)
    if held is None or not coord.lock_held(held):
        return None
    return {"pid": held.get("pid"), "started_at": held.get("started_at")}


def configure(cdir: pathlib.Path, supervisor_pid: int, settings: Settings) -> str:
    """Record `settings` as the lane settings of the supervisor `supervisor_pid` (module doc, THE SUPERVISOR CONFIGURES):
    its lane is the one its lock names (orchestrate.ps1 Take-Lock records it as it takes the loop; coord.loop_lane), never
    the environment of the `ensure` that passes them. Only the supervisor holding the loop's lock configures; -> the
    line that says what was recorded or why nothing was, and "" when the record already says it (a supervisor calls
    every lane period)."""
    sup = supervisor_of(cdir)
    if sup is None or sup.get("pid") != supervisor_pid:
        return (f"driver: supervisor pid {supervisor_pid} does not hold the loop's lock ({coord.LOOP_LOCK} names "
                f"{sup.get('pid') if sup else 'no live supervisor'}): its settings are not recorded")
    lane = coord.loop_lane(cdir)
    if lane is None:
        return (f"driver: the loop's lock ({coord.LOOP_LOCK}) of supervisor pid {supervisor_pid} names no lane (a "
                "supervisor older than this code): its settings are not recorded until it restarts")
    rec = {"lane": lane, "pid": supervisor_pid, "started_at": sup["started_at"],
           "settings": dataclasses.asdict(settings)}
    try:
        old = coord.read_json(cdir / coord.LOOP_SUPERVISOR, None)
    except ValueError:
        old = None
    if isinstance(old, dict) and {k: old.get(k) for k in rec} == json.loads(json.dumps(rec)):
        return ""
    (cdir / coord.LOOP_SUPERVISOR).parent.mkdir(parents=True, exist_ok=True)
    coord.write_json(cdir / coord.LOOP_SUPERVISOR, {**rec, "at": now_iso()})
    return f"driver: lane {rec['lane']} runs on the settings of supervisor pid {supervisor_pid} while it holds the loop"


def settings_in_force(cdir: pathlib.Path) -> tuple[str, int, Settings] | None:
    """(lane, supervisor pid, settings) of the recorded supervisor while it holds the loop's lock; None when no record
    is in force (none, unreadable, or its supervisor does not hold the loop's lock): every lane then runs on the tick
    defaults."""
    try:
        rec = coord.read_json(cdir / coord.LOOP_SUPERVISOR, None)
    except ValueError:
        return None
    sup = supervisor_of(cdir)
    if not isinstance(rec, dict) or sup is None or (rec.get("pid"), rec.get("started_at")) != (sup["pid"], sup["started_at"]):
        return None
    try:
        s = rec["settings"]
        return str(rec["lane"]), int(rec["pid"]), Settings(tuple(s.get("claude") or ()), str(s["permission_mode"]),
                                                           int(s["max_agents"]), s.get("telemetry_dir"))
    except (KeyError, TypeError, ValueError, AttributeError):
        return None


# ── one lane's mode ──────────────────────────────────────────────────────────────────────────────────────────────────
#: What a Claude Code session exports to the processes it starts, beside every CLAUDE_CODE_* name (SESSION_PREFIX): its
#: identity, its messaging bridge and its settings for that one session. A step never runs with them (`step_env`).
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
    """A STEP'S ENVIRONMENT (module doc): `base` (the driver's own) without what a Claude Code session exports
    (SESSION_VARS and every SESSION_PREFIX name), with the host's own SESSION_PREFIX settings (`host`, host_env) put
    back. A driver that a session's `ensure` started inherits that session's identity and bridge; its steps, and every
    agent they start, run in the environment the host's task would give them instead."""
    env = {k: v for k, v in base.items() if k.upper() not in SESSION_VARS and not k.upper().startswith(SESSION_PREFIX)}
    env.update({k: v for k, v in host.items() if k.upper().startswith(SESSION_PREFIX)})
    return env


def account_env(acct: account.Account, base: Mapping[str, str] | None = None,
                host: Mapping[str, str] | None = None) -> dict[str, str]:
    """The environment a step runs as `acct` in: `base` (this process's) as `step_env` leaves it beside `host` (None:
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
        return lambda lane: (None, f"the account table cannot be read ({type(exc).__name__}: {exc})")
    by_lane: dict[str, list[account.Account]] = {}
    for a in accts:
        by_lane.setdefault(owner.mine(cdir, account_env(a, {}, {})), []).append(a)

    def of(lane: str) -> tuple[account.Account | None, str]:
        found = by_lane.get(lane, [])
        if len(found) == 1:
            return found[0], ""
        return None, (f"{'no account' if not found else 'more than one account (' + ', '.join(a.name for a in found) + ')'}"
                      f" of model_rules.json runs as lane {lane} (operator-session.json names the operator's)")
    return of


@dataclasses.dataclass(frozen=True)
class LanePlan:
    """One lane's part of a cycle (module doc, EACH LANE ACTS OR OBSERVES): its mode, why and the cause of an OBSERVE
    (STOP, QUOTA, ACCOUNT), the account its steps run as and their environment (None: no account to run them as, so no
    step runs), the review tick's arguments and whether it has a review step, the supervisor whose settings are in
    force for it, and the words of the owner's grant an ACT lane acts by (module doc, THE OWNER'S GRANT)."""
    lane: str
    mode: str
    why: str = ""
    cause: str = ""
    account: str = ""
    env: Mapping[str, str] | None = None
    args: tuple[str, ...] = ()
    review: bool = True
    supervisor: int | None = None
    grant: str = ""

    def record(self) -> dict[str, Any]:
        """The lane's entry in the run record, which lane_health.py reads."""
        return {"mode": self.mode, **({"why": self.why, "cause": self.cause} if self.mode == OBSERVE else {}),
                "account": self.account, **({"supervisor": self.supervisor} if self.supervisor else {}),
                **({"grant": self.grant} if self.grant else {})}


@dataclasses.dataclass(frozen=True)
class QuotaRead:
    """One account's quota as a cycle reads it (`quota_decision`; module doc, THE OWNER'S GRANT): budget.py's `decision`
    at the owner's grant in force, `grant` the words of that grant ("" with none in force), and `note` the words of
    the account's expired newest grant or of a grant file problem ("" with neither): budget.py's `grant_note`."""
    decision: str
    grant: str = ""
    note: str = ""


#: What an OBSERVE for the quota says when no grant of the account is in force, expired or unreadable.
NO_GRANT = "no owner's grant in force"


def plan_lane(cdir: pathlib.Path, repo: pathlib.Path, lane: str, accounts: Callable[[str], tuple[account.Account | None, str]],
              in_force: tuple[str, int, Settings] | None, quota: Quota, check: Check) -> LanePlan:
    """`lane`'s mode for this cycle (module doc): a stop addressed to it, then its account, its quota at the owner's grant
    in force (a budget that cannot be read is above the line: nothing that spends starts; an OBSERVE for the quota says
    which grant, or none, its line is), then whether the driver can act as its account. An ACT lane carries the words of
    the grant it acts by."""
    acct, missing = accounts(lane)
    s = in_force[2] if in_force and in_force[0] == lane else None
    base = {"lane": lane, "account": acct.name if acct else "", "env": account_env(acct) if acct else None,
            "args": tuple(s.review_args()) if s else (), "review": s.max_agents > 0 if s else True,
            "supervisor": in_force[1] if s else None}
    if why := land_lane.loop_stop(cdir, lane):
        return LanePlan(mode=OBSERVE, why=why, cause=STOP, **base)
    if acct is None:
        return LanePlan(mode=OBSERVE, why=f"cannot act as lane {lane}: {missing}", cause=ACCOUNT, **base)
    try:
        q = quota(cdir, acct.name, s.telemetry_dir if s else None)
    except Exception as exc:  # noqa: BLE001  (an estimate that cannot be read starts nothing that spends)
        return LanePlan(mode=OBSERVE, why=f"{acct.name}'s quota could not be read ({type(exc).__name__}: {exc})",
                        cause=QUOTA, **base)
    if q.decision != "go":
        return LanePlan(mode=OBSERVE, why=f"{acct.name}'s quota is above the line ({q.decision}; "
                                          f"{q.grant or q.note or NO_GRANT})", cause=QUOTA, **base)
    if why := check(repo, acct, base["env"]):
        return LanePlan(mode=OBSERVE, why=f"cannot act as {acct.name}: {why}", cause=ACCOUNT, **base)
    return LanePlan(mode=ACT, grant=q.grant, **base)


def quota_decision(cdir: pathlib.Path, account_name: str, telemetry_dir: str | None,
                   now: dt.datetime | None = None) -> QuotaRead:
    """budget.py's reading of the account `account_name` (its own table row, its live reading and the owner's grant in
    force for it in `cdir`, budget.grant_in_force) at `now` (None: now), with the grant's words (QuotaRead)."""
    import budget  # noqa: PLC0415  (it reads the telemetry sink: only a cycle that plans a lane asks)
    out = budget.current(account=account_name, now=now, coord_dir=str(cdir),
                         **({"telemetry_dir": telemetry_dir} if telemetry_dir else {}))
    in_force = out["grant"] is not None
    return QuotaRead(str(out["decision"]), out["grant_note"] if in_force else "", "" if in_force else out["grant_note"])


def can_act(repo: pathlib.Path, acct: account.Account, env: Mapping[str, str]) -> str:
    """Why the driver cannot act as `acct` now, "" when it can: the account's config directory exists and its global
    config names a signed-in account, `gh auth status` succeeds and `git ls-remote origin` answers, both run in the
    account's environment `env` UNATTENDED and bounded (detached.run_bounded for gh, the door for git, each with
    detached.UNATTENDED over the environment: every prompt off, a stalled transfer ended by git itself, the whole tree
    killed at CHECK_TIMEOUT_S): an unattended check fails, never waits."""
    if not acct.config_dir.is_dir():
        return f"its config directory {acct.config_dir} does not exist"
    if not acct.uuid:
        return f"{acct.global_config} names no signed-in account"
    gh = shutil.which("gh", path=env.get("PATH"))
    if gh is None:
        return "the GitHub CLI (gh) is not on its PATH"
    for ask, what in ((lambda: detached.run_bounded([gh, "auth", "status", "--hostname", "github.com"], CHECK_TIMEOUT_S,
                                                    env=env), "`gh auth status`"),
                      (lambda: git.run("ls-remote", "--exit-code", "origin", "HEAD", cwd=repo, check=False,
                                       env={**env, **detached.UNATTENDED}, timeout=CHECK_TIMEOUT_S),
                       "`git ls-remote origin HEAD`")):
        try:
            p = ask()
        except (OSError, subprocess.SubprocessError, git.GitError) as exc:
            return f"{what} could not run ({type(exc).__name__}: {exc})"
        if p.returncode != 0:
            said = " ".join(((p.stderr or "") + (p.stdout or "")).split())[:200]
            return f"{what} failed (exit {p.returncode}{': ' + said if said else ''})"
    return ""


# ── the cycle ────────────────────────────────────────────────────────────────────────────────────────────────────────
def write_run(cdir: pathlib.Path, started: str, lanes: dict[str, dict[str, Any]], step: str | None = None,
              lane: str | None = None) -> None:
    """The run record: the driver (pid, started), each lane's mode and why (LanePlan.record) and, after a cycle, its
    paths in flight, and the lane and step it is in (None between cycles)."""
    driver_dir(cdir).mkdir(parents=True, exist_ok=True)
    coord.write_json(driver_dir(cdir) / RUN, {"pid": os.getpid(), "started": started, "at": now_iso(), "lane": lane,
                                             "step": step, "lanes": lanes})


def run_step(cdir: pathlib.Path, lane: str, name: str, argv: list[str], env: Mapping[str, str], say: Say,
             runner: Runner) -> int:
    """One step of one lane as a process of its own, in that lane's environment: its start is recorded (run.json,
    steps.jsonl) BEFORE it runs, its end after."""
    landing_measure.record_step(cdir, name, "start", lane=lane)
    try:
        rc, out = runner(argv, STEP_TIMEOUT_S, env)
    except (OSError, subprocess.SubprocessError) as exc:
        rc, out = 1, f"{type(exc).__name__}: {exc}"
    landing_measure.record_step(cdir, name, "end", lane=lane, rc=rc)
    for line in out.splitlines():
        say(f"driver: {lane}: {name}: {line}")
    if rc:
        say(f"driver: {lane}: step {name} failed (exit {rc}); the cycle goes on")
    return rc


def _run(argv: list[str], timeout: int, env: Mapping[str, str]) -> tuple[int, str]:
    """A step as a process of its own (`Runner`), unattended and bounded (detached.run_bounded: its whole tree is
    killed at `timeout`); -> its exit code and its stdout, then its stderr."""
    p = detached.run_bounded(argv, timeout, env=env)
    return p.returncode, (p.stdout or "") + (p.stderr or "")


def _adopt(repo: pathlib.Path, cdir: pathlib.Path) -> Any:
    import adopt_main  # noqa: PLC0415  (THE one adoption: AVAILABLE and STABLE, under its one-adopter lock)
    return adopt_main.adopt(repo, cdir)


def _head(repo: pathlib.Path) -> str:
    """The checkout's HEAD commit, "" when it cannot be read."""
    try:
        p = git.run("rev-parse", "HEAD", cwd=repo, check=False, env={**os.environ, **detached.UNATTENDED},
                    timeout=CHECK_TIMEOUT_S)
    except git.GitError:
        return ""
    return p.stdout.strip() if p.returncode == 0 else ""


def _own_files(repo: pathlib.Path) -> tuple[str, ...]:
    """The driver's own code (module doc, THE DRIVER FOLLOWS MAIN): the source of every module this process has loaded
    from the checkout `repo`, as repository paths. Read from the process, never listed by hand, so a module the driver
    comes to import is followed with no edit here."""
    root, out = repo.resolve(), set()
    for m in list(sys.modules.values()):
        f = getattr(m, "__file__", None)
        if not f:
            continue
        try:
            out.add(pathlib.Path(f).resolve().relative_to(root).as_posix())
        except ValueError:
            continue
    return tuple(sorted(out))


@dataclasses.dataclass(frozen=True)
class World:
    """What the driver does to the world, each one a seam the self-test replaces: run a step, read a quota, check an
    account, sleep, adopt main (`adopt_main.adopt`), read the checkout's HEAD, name the driver's own files
    (`own_files`) and start a successor (`start`: (argv, log, cwd) -> pid; None: detached.spawn_detached)."""
    runner: Runner = _run
    quota: Quota = quota_decision
    check: Check = can_act
    sleep: Callable[[float], None] = time.sleep
    adopt: Callable[[pathlib.Path, pathlib.Path], Any] = _adopt
    head: Callable[[pathlib.Path], str] = _head
    own: Callable[[pathlib.Path], tuple[str, ...]] = _own_files
    start: Callable[..., int] | None = None


def cycle(cdir: pathlib.Path, repo: pathlib.Path, started: str, say: Say, world: World) -> float:
    """One pass over every account lane (module doc): each lane planned (`plan_lane`; an OBSERVE said with its why, an
    ACT by the owner's grant said with the grant), then each lane's steps in its own environment; -> the seconds to
    wait before the next (FAST_S while a lane that acts has a path in flight, or a lane's records cannot be read, else
    IDLE_S). After the steps the run record names every lane's paths in flight."""
    accounts, in_force = lane_account(cdir), settings_in_force(cdir)
    plans = [plan_lane(cdir, repo, lane, accounts, in_force, world.quota, world.check) for lane in LANES]
    lanes = {p.lane: p.record() for p in plans}
    for p in plans:
        if p.mode == OBSERVE:
            say(f"driver: {p.lane}: OBSERVE ({p.why}): "
                + ("reads and journals, starts nothing" if p.env is not None else "no account to run its steps as: no step runs"))
        elif p.grant:
            say(f"driver: {p.lane}: ACT ({p.grant})")
    for p in plans:
        if p.env is None:
            continue
        for name, argv in cycle_steps(cdir, repo, list(p.args), p.review, p.why if p.mode == OBSERVE else None):
            write_run(cdir, started, lanes, name, p.lane)
            run_step(cdir, p.lane, name, argv, p.env, say, world.runner)
    fast = False
    for p in plans:
        try:
            flight = paths(cdir, p.lane)
        except (OSError, ValueError, KeyError, TypeError, AttributeError) as exc:
            # A lane record the reader cannot read (a survey row missing a field, a record caught mid-write) must neither
            # end the driver nor slow it to IDLE_S: it is said, and an unknown is treated as a path in flight.
            say(f"driver: {p.lane}: the paths in flight could not be read ({type(exc).__name__}: {exc}); "
                f"the next cycle in {FAST_S} s")
            lanes[p.lane]["paths_unread"] = f"{type(exc).__name__}: {exc}"
            fast = True
            continue
        lanes[p.lane]["paths"] = [dataclasses.asdict(x) for x in flight]
        fast = fast or (bool(flight) and p.mode == ACT)
    write_run(cdir, started, lanes)
    return FAST_S if fast else IDLE_S


def wake_mark(cdir: pathlib.Path) -> int | None:
    """The wake record's modification time (ns), or None while there is none: what the driver's wait compares."""
    try:
        return (driver_dir(cdir) / WAKE).stat().st_mtime_ns
    except OSError:
        return None


def run_record(cdir: pathlib.Path) -> dict[str, Any] | None:
    """The run record as written (`write_run`), or None when there is none or it cannot be read."""
    try:
        run = coord.read_json(driver_dir(cdir) / RUN, None)
    except ValueError:
        return None
    return run if isinstance(run, dict) else None


def running(cdir: pathlib.Path) -> dict[str, Any] | None:
    """The run record of the driver that runs now, or None when none does: its process is judged by coord.lock_held (its
    pid and its start), never by the pid alone, and nothing here takes the driver's lock (`drive` waits on it)."""
    run = run_record(cdir)
    return run if run is not None and coord.lock_held({"pid": run.get("pid"), "started_at": run.get("started")}) else None


def wake(cdir: pathlib.Path, why: str, say: Say = print) -> int:
    """A new path (module doc, A NEW PATH WAKES THE DRIVER): the running driver's wait ends within POLL_S and its next
    cycle starts. Starts no driver and takes no lock; says whether one runs (`running`), so the caller's log shows who
    takes the path."""
    d = driver_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    coord.write_json(d / WAKE, {"at": now_iso(), "why": why, "pid": os.getpid()})
    if (run := running(cdir)) is not None:
        say(f"driver: woken ({why}); its next cycle starts within {POLL_S} s (pid {run.get('pid')})")
    else:
        say(f"driver: none runs; the next `ensure` starts one, whose first cycle reads this path ({why})")
    return 0


def wait(cdir: pathlib.Path, seconds: float, say: Say, sleep: Callable[[float], None], mark: int | None = None) -> None:
    """The wait between cycles, in POLL_S slices: a wake record that changed after `mark` (`wake_mark`, read before the
    cycle began) ends it, so the next cycle starts at once."""
    left = seconds
    while left > 0:
        if wake_mark(cdir) != mark:
            rec = coord.read_json(driver_dir(cdir) / WAKE, None) or {}
            say(f"driver: woken ({rec.get('why') or 'no reason given'}): the next cycle starts now")
            return
        sleep(min(POLL_S, left))
        left -= POLL_S


def follow_main(cdir: pathlib.Path, repo: pathlib.Path, loaded: str, say: Say, world: World,
                seen: dict[str, str]) -> bool:
    """Between two cycles (module doc, THE DRIVER FOLLOWS MAIN): adopt main while no live supervisor holds the loop's
    lock (its adoption line said when it changes), then hand over when the checkout's HEAD has changed the driver's own
    code since it loaded `loaded`, however the checkout moved; -> True once a successor took over (the driver ends).
    A `loaded` that is unknown ("": HEAD could not be read when the driver started) is never current: it is read again
    here, and once HEAD reads, the driver's code counts as changed and it hands over to a successor that knows its
    commit; until then that is said once. `seen` keeps the last adoption line said, the commit a successor already failed
    at (tried again once main moves) and whether an unreadable HEAD was said."""
    import adopt_main  # noqa: PLC0415  (supervisor_files_changed: the one reading of what a move changed)
    if supervisor_of(cdir) is None:
        try:
            line = str(world.adopt(repo, cdir).line)
        except (OSError, subprocess.SubprocessError) as exc:   # as a step's (run_step): said, and the driver goes on
            line = f"adopt main failed ({type(exc).__name__}: {exc}); the checkout stays as it is"
        if line != seen.get("adopt"):
            say(f"driver: {line}")
            seen["adopt"] = line
    now = world.head(repo)
    if not loaded and not now:
        if not seen.get("unread"):
            say(f"driver: the HEAD of {repo} cannot be read, so the commit this driver started on is unknown and it "
                "cannot tell whether its own code changed: it drives on and reads HEAD again after every cycle")
            seen["unread"] = "said"
        return False
    changed = (("?",) if not loaded else adopt_main.supervisor_files_changed(repo, loaded, now, files=world.own(repo)))
    if not changed or seen.get("failed") == now:
        return False
    say("driver: " + (f"the commit it started on is unknown (?..{now[:9]}), so its own code counts as changed" if not loaded
                      else f"its own code changed since it started ({', '.join(changed)}; {loaded[:9]}..{now[:9]})")
        + ": it hands over to a successor on that code")
    if hand_over(cdir, repo, say, world):
        return True
    seen["failed"] = now
    return False


def hand_over(cdir: pathlib.Path, repo: pathlib.Path, say: Say, world: World) -> bool:
    """The predecessor's half of the hand-over (module doc): start `drive --successor-of <this pid>` on the checkout,
    then wait up to HANDOVER_S for the successor's record naming this driver; -> True once it does (this driver then
    ends, and its lock is the successor's next). A successor that does not start or record leaves this one driving."""
    d = driver_dir(cdir)
    (d / HANDOVER).unlink(missing_ok=True)
    argv = [sys.executable, str(repo / "scripts" / "orchestrator" / "landing_driver.py"), "--coord", str(cdir), "drive",
            "--repo", str(repo), "--successor-of", str(os.getpid())]
    try:
        pid = (world.start or detached.spawn_detached)(argv, log_path(cdir), cwd=repo)
    except OSError as exc:
        say(f"driver: its successor did not start ({exc}); it drives on, on the code it started with")
        return False
    for _ in range(HANDOVER_S):
        try:
            rec = coord.read_json(d / HANDOVER, None)
        except ValueError:
            rec = None
        if isinstance(rec, dict) and rec.get("of") == os.getpid():
            say(f"driver: handed over to pid {rec.get('pid')}; it ends")
            return True
        world.sleep(1)
    say(f"driver: its successor (pid {pid}) recorded no hand-over in {HANDOVER_S} s; it drives on, on the code it "
        "started with")
    return False


def take_over(cdir: pathlib.Path, predecessor: int) -> None:
    """The successor's half of the hand-over (module doc): record it ({pid, of, at}). The predecessor ends once it reads
    the record, and its lock, released as it exits, is the successor's to take (`take_lock`): the lock is the
    predecessor's liveness, never its pid, which the system may have handed to another process."""
    coord.write_json(driver_dir(cdir) / HANDOVER, {"pid": os.getpid(), "of": predecessor, "at": now_iso()})


def take_lock(cdir: pathlib.Path, world: World) -> Any:
    """The driver's lock (capacity.ExclusiveLock), tried every second for up to HANDOVER_S (module doc, ONE DRIVER):
    a successor waits there for its predecessor's exit, and a fresh driver outwaits an `ensure` that holds it for the
    instant of its probe; None when another driver still holds it after that."""
    from pipeline.capacity import ExclusiveLock  # noqa: PLC0415  (scripts/)
    for waited in range(HANDOVER_S + 1):
        lock = ExclusiveLock.try_take(driver_dir(cdir) / LOCK, f"landing_driver.py drive (pid {os.getpid()}, {now_iso()})")
        if lock is not None or waited == HANDOVER_S:
            return lock
        world.sleep(1)
    return None


def drive(cdir: pathlib.Path, repo: pathlib.Path, say: Say = print, *, world: World | None = None,
          once: bool = False, successor_of: int | None = None) -> int:
    """THE DRIVER (module doc): one cycle after another for as long as it lives, following main between cycles
    (`follow_main`). `successor_of` is the driver it takes over from (`take_over`). `once` runs a single cycle (a
    self-test seam); `world` is what it does to the world (World; None: the real one)."""
    from pipeline.capacity import ExclusiveLock  # noqa: PLC0415  (scripts/)
    import lane_health  # noqa: PLC0415  (the actor mark: a lane verb the driver's steps run is no hand event)
    world = world or World()
    os.environ[lane_health.ACTOR_ENV] = "landing-driver"
    d = driver_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    if successor_of is not None:
        take_over(cdir, successor_of)
    lock = take_lock(cdir, world)
    if lock is None:
        say(f"driver: another driver runs ({ExclusiveLock.holder(d / LOCK)}) {HANDOVER_S} s after it first tried the "
            "lock; nothing done")
        return 0
    started, loaded, seen = now_iso(), world.head(repo), {}
    say(f"driver: pid {os.getpid()} drives {cdir} from {repo}"
        + (f", the successor of pid {successor_of}" if successor_of is not None else ""))
    with lock:
        write_run(cdir, started, {})   # `wake`, `ensure` and `status` see this driver before its first cycle's record
        try:
            while True:
                mark = wake_mark(cdir)   # a wake during the cycle names a path its steps may have missed: no wait
                pause = cycle(cdir, repo, started, say, world)
                if once or follow_main(cdir, repo, loaded, say, world, seen):
                    return 0
                wait(cdir, pause, say, world.sleep, mark)
        finally:
            (d / RUN).unlink(missing_ok=True)


def ensure(cdir: pathlib.Path, repo: pathlib.Path, say: Say = print, *, supervisor_pid: int | None = None,
           settings: Settings | None = None, start: Callable[..., int] | None = None) -> int:
    """Start the driver when none runs: THE one way it starts (module doc, ONE DRIVER), whoever calls (the supervisor,
    the session-start hook, autostart.ps1, the scheduled task of install-driver-task.ps1). A supervisor's call
    (`supervisor_pid`) first records its `settings` for its lane (`configure`), whether or not a driver runs: the running
    driver reads them at its next cycle. The driver started is the MAIN checkout's (account.main_checkout of `repo`: a
    call from a worktree starts main's code, never the worktree's), in that checkout, detached from the caller
    (detached.spawn_detached: it outlives a caller that ends, its session's end and its console's). Its start is a line
    of its log, written BEFORE the launch through the one opener of a shared log (detached.open_shared_log; the
    driver's own first line, after it, names its pid). Idempotent under the
    driver's OS lock: a dead driver is resumed here, from the lanes' own state; a driver that runs but is older than this
    code is named, with what ends it (`older_driver`). `start` (argv, log, cwd) -> pid is the launch (a self-test seam;
    None: spawn_detached)."""
    from pipeline.capacity import ExclusiveLock  # noqa: PLC0415
    d = driver_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    if supervisor_pid is not None and (line := configure(cdir, supervisor_pid, settings or Settings())):
        say(line)
    probe = ExclusiveLock.try_take(d / LOCK, "landing_driver.py ensure")
    if probe is None:
        say(f"driver: running ({ExclusiveLock.holder(d / LOCK)})")
        if old := older_driver(running(cdir)):
            say(f"driver: ⛔ {old}")
        return 0
    probe.release()
    main = account.main_checkout(repo)
    log = log_path(cdir)
    log.parent.mkdir(parents=True, exist_ok=True)
    argv = [sys.executable, str(main / "scripts" / "orchestrator" / "landing_driver.py"), "--coord", str(cdir), "drive",
            "--repo", str(main)]
    with detached.open_shared_log(log) as fh:
        fh.write(f"{now_iso()} landing_driver.py ensure (pid {os.getpid()}): starting the driver from {main}\n"
                 .encode("utf-8"))
    pid = (start or detached.spawn_detached)(argv, log, cwd=main)
    say(f"driver: started (pid {pid}, {log})")
    return 0


def older_driver(run: Mapping[str, Any] | None) -> str:
    """What to say of the run record of a running driver (`running`) that is OLDER THAN THIS CODE (its record names no
    lanes: it was started for a supervisor's lane, not for every lane), and what ends it; "" for this code's driver or
    none. While it holds the driver's lock, `ensure` starts none of this code's."""
    if not isinstance(run, Mapping) or "lanes" in run:
        return ""
    pid = run.get("pid")
    return (f"pid {pid} is a driver older than this code (its run record names no lanes): it serves no lane but the one "
            "of the supervisor it was started for, and ends with that supervisor or once a supervisor takes the loop; "
            f"ending pid {pid} ends it now, and the next `ensure` starts the main checkout's driver")


def task_registered(run: Callable[[list[str], float], Any] = detached.run_bounded) -> bool | None:
    """Whether the host's scheduled task (TASK) is registered, asked of `schtasks /Query`, which reads and changes
    nothing; None where it cannot be asked (no schtasks: not Windows). Nothing in the lanes registers, changes or
    removes the task: only a person running install-driver-task.ps1 does."""
    exe = shutil.which("schtasks")
    if exe is None:
        return None
    try:
        p = run([exe, "/Query", "/TN", TASK], CHECK_TIMEOUT_S)
    except (OSError, subprocess.SubprocessError):
        return None
    return p.returncode == 0


def task_line(registered: bool | None) -> str:
    """The line an operator sees while the host's task is not registered (the health line and `status` print it), with
    the one command that registers it; "" while it is registered or cannot be asked."""
    if registered is not False:
        return ""
    return (f"⛔ driver task {TASK} is not registered, so the host starts no driver: run, elevated, from the repository "
            f"root: {INSTALL_COMMAND}")


def status(cdir: pathlib.Path, say: Say = print, registered: Callable[[], bool | None] = task_registered) -> int:
    """The host's task (`task_line`), the run record (the driver, its step, each lane's mode; a driver older than this
    code named, with what ends it: `older_driver`), each lane's owner's grant in force or its expired newest one (or a
    grant file problem), read from the record (budget.grant_in_force), and every lane's paths in flight now, read from
    the lanes' own records (`paths`), so the answer is current whether or not a driver runs."""
    import budget  # noqa: PLC0415  (the owner's grant: budget.py reads the record)
    task = registered()
    say(task_line(task) or f"driver task {TASK}: {'registered' if task else 'cannot be asked here (no schtasks)'}")
    run = coord.read_json(driver_dir(cdir) / RUN, None)
    say(f"driver: {'no run record (not running)' if not run else json.dumps({k: v for k, v in run.items() if k != 'lanes'})}")
    if old := older_driver(running(cdir)):
        say(f"driver: ⛔ {old}")
    accounts, now = lane_account(cdir), dt.datetime.now(dt.timezone.utc)
    for lane in LANES:
        rec = ((run or {}).get("lanes") or {}).get(lane) or {}
        flight = paths(cdir, lane)
        say(f"{lane}: {rec.get('mode') or 'no mode recorded'}{' (' + rec['why'] + ')' if rec.get('why') else ''}; "
            f"paths in flight: {len(flight) or 'none'}")
        acct, _missing = accounts(lane)
        if acct is not None and (words := budget.grant_in_force(cdir, acct.name, now).words()):
            say(f"  quota ({acct.name}): {words}")
        for p in flight:
            say(f"  {p.line()}")
    for rec in landing_measure.read_steps(cdir)[-6:]:
        say(f"  {json.dumps(rec)}")
    return 0


def grant(cdir: pathlib.Path, account_name: str, by: str, say: Say = print, *, days: int | None = None,
          expires: str | None = None, owner_words: str | None = None, end: bool = False, why: str | None = None,
          now: dt.datetime | None = None, telemetry_dir: str | None = None) -> int:
    """The `grant` verb (module doc, THE OWNER'S GRANT): record the owner's grant of `days` borrowed days to the account
    `account_name` until `expires`, in the owner's words `owner_words`, or with `end` the end of its grant (`why`
    optional), set by `by` at `now` (None: now), through budget.record_grant, which refuses what the record must never
    hold: a refusal is exit 2, one line, nothing written and no wake. A recorded entry prints budget.py's line for the
    account (budget.line; its telemetry from `telemetry_dir`, None: budget.py's own) and wakes the driver (`wake`), so
    its next cycle plans at the new line; -> 0. It decides nothing."""
    import budget  # noqa: PLC0415  (the record's one writer and reader)
    now = now or dt.datetime.now(dt.timezone.utc)
    try:
        entry = budget.record_grant(cdir, account_name, by, now, days=days, expires_at=expires, owner_words=owner_words,
                                    end=end, why=why)
    except ValueError as exc:
        say(f"grant: refused, nothing recorded: {exc}")
        return 2
    say(budget.line(budget.current(account=account_name, now=now, coord_dir=str(cdir),
                                   **({"telemetry_dir": telemetry_dir} if telemetry_dir else {}))))
    wake(cdir, f"{account_name}: " + ("the owner's grant ended" if end else budget.GrantReading(entry, None, None).words()),
         say)
    return 0


def streams_to_log(argv: list[str]) -> None:
    """With no stderr (pythonw.exe, the scheduled task's action, has no console streams), point stdout and stderr at
    the driver's log (`log_path` of the `--coord` in `argv`), opened by the one opener of a log a process shares
    (`detached.open_shared_log`), line by line: what the command says, an argument error and the traceback of an
    exception that ends it are read there, never lost. Nothing with a stderr of its own is moved."""
    if sys.stderr is not None:
        return
    pre = argparse.ArgumentParser(add_help=False)
    pre.add_argument("--coord")
    log = log_path(coord.coord_dir(pre.parse_known_args(argv)[0].coord))
    log.parent.mkdir(parents=True, exist_ok=True)
    sys.stdout = sys.stderr = io.TextIOWrapper(detached.open_shared_log(log), encoding="utf-8", newline="\n",
                                               line_buffering=True)


def main(argv: list[str] | None = None) -> int:
    streams_to_log(sys.argv[1:] if argv is None else argv)
    import budget  # noqa: PLC0415  (the `grant` verb's bound: the record's rules are budget.py's)
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="verb", required=True)
    e = sub.add_parser("ensure", help="start the driver when none runs; a supervisor's call records its lane's settings")
    e.add_argument("--repo", type=pathlib.Path, default=coord.REPO)
    e.add_argument("--supervisor-pid", type=int, help="the supervisor that passes the settings below for its own lane")
    e.add_argument("--claude", action="append", help="one piece of the command that starts a headless session")
    e.add_argument("--permission-mode", default=Settings.permission_mode)
    e.add_argument("--max-agents", type=int, default=Settings.max_agents)
    e.add_argument("--telemetry-dir")
    dv = sub.add_parser("drive", help="the driver itself (detached; `ensure` starts it)")
    dv.add_argument("--repo", type=pathlib.Path, default=coord.REPO)
    dv.add_argument("--successor-of", type=int, help="the driver this one takes over from (its hand-over)")
    sub.add_parser("status")
    sub.add_parser("wake").add_argument("--why", required=True, help="the path that started (the wave: group, status, branch)")
    g = sub.add_parser("grant", help="record the owner's grant of borrowed days to an account, or its end: the one "
                                     "statement of borrowed days (it records the owner's words and decides nothing)")
    g.add_argument("--account", required=True, help="a row of model_rules.json `accounts`")
    g.add_argument("--days", type=int, help=f"the days the grant borrows, 1 to {budget.MAX_GRANT_DAYS}")
    g.add_argument("--expires", help="when the grant ends: an ISO time with a zone, after now")
    g.add_argument("--owner-words", help="the owner's own words that grant it (required for a grant)")
    g.add_argument("--end", action="store_true", help="end the account's grant")
    g.add_argument("--why", help="with --end: why it ends")
    g.add_argument("--by", required=True, help="who records the owner's words")
    g.add_argument("--telemetry-dir", help="the telemetry sink budget.py's line reads (default: budget.py's own)")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "status":
        return status(cdir)
    if a.verb == "wake":
        return wake(cdir, a.why)
    if a.verb == "grant":
        return grant(cdir, a.account, a.by, days=a.days, expires=a.expires, owner_words=a.owner_words, end=a.end,
                     why=a.why, telemetry_dir=a.telemetry_dir)
    if a.verb == "ensure":
        given = bool(a.claude) or a.telemetry_dir is not None or (a.permission_mode, a.max_agents) != (
            Settings.permission_mode, Settings.max_agents)
        if given and a.supervisor_pid is None:
            ap.error("lane settings are a supervisor's: pass --supervisor-pid with them")
        settings = Settings(tuple(a.claude or ()), a.permission_mode, a.max_agents, a.telemetry_dir)
        return ensure(cdir, a.repo.resolve(), supervisor_pid=a.supervisor_pid,
                      settings=settings if a.supervisor_pid is not None else None)
    return drive(cdir, a.repo.resolve(), successor_of=a.successor_of)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
