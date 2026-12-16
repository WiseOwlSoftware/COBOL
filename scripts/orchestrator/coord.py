"""The orchestrator's coordination directory: one place that names it, and the atomic JSON write every tool uses.

The directory lives OUTSIDE every git worktree (docs/rearchitecture/DESIGN-orchestrator-loop.md section 2), so no
branch switch, worktree removal or `git clean` can lose a reservation or a meter reading. Default `E:\\COBOL-coord`;
the environment variable `COBOL_COORD_DIR` overrides it (the supervisor exports it, and the tests point it at a temp
directory).
"""
from __future__ import annotations

import contextlib
import dataclasses
import datetime
import json
import os
import pathlib
import re
import sys
import time
from typing import Any, Iterable, Iterator
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

# scripts/, for the one Windows share-retry rule (sharedfile.py), which gate_slot.py uses too. Appended,
# so a module of the importer's own directory is never shadowed.
_SCRIPTS = str(pathlib.Path(__file__).resolve().parents[1])
if _SCRIPTS not in sys.path:
    sys.path.append(_SCRIPTS)
import sharedfile  # noqa: E402
from detached import pid_alive  # noqa: E402  (scripts/: THE one liveness probe)

DEFAULT = r"E:\COBOL-coord"
ENV = "COBOL_COORD_DIR"
REPO = pathlib.Path(__file__).resolve().parents[2]


RULES_PATH = pathlib.Path(__file__).resolve().with_name("model_rules.json")


def rules(path: pathlib.Path | None = None) -> dict[str, Any]:
    """model_rules.json: the routing, cost and quota constants budget.py and the R2 review share."""
    return json.loads((path or RULES_PATH).read_text(encoding="utf-8"))


@dataclasses.dataclass(frozen=True)
class CampaignDomain:
    """model_rules.json `campaign`, parsed ONCE: the code roots a note's sites may name
    (work.note_sites reads a site path only under one of them), the extensions, and the directories that hold corpora
    or generated output. `partitioned` is the file-set partition's domain (landing_check.py): a CODE file under a
    root (an extension but `.md`: a document both sides edit is a text merge) outside every excluded directory."""
    roots: tuple[str, ...]
    exts: tuple[str, ...]
    exclude_dir: frozenset[str]

    def partitioned(self, path: str) -> bool:
        return (path.startswith(tuple(r + "/" for r in self.roots))
                and path.endswith(tuple(e for e in self.exts if e != ".md"))
                and not self.exclude_dir & set(path.split("/")[:-1]))


def campaign(rules_doc: dict[str, Any] | None = None) -> CampaignDomain:
    """THE campaign domain of model_rules.json (or of an already-read `rules_doc`)."""
    cfg = (rules_doc or rules())["campaign"]
    return CampaignDomain(tuple(r.strip("/") for r in cfg["src"]),
                          tuple(e.strip() for e in cfg["ext"].split(",") if e.strip()),
                          frozenset(cfg["exclude_dir"]))


def frontier_models(rules_doc: dict[str, Any] | None = None) -> frozenset[str]:
    """THE frontier families of model_rules.json `routing.frontier`: the values a kb/Work note's `frontier_model:` may
    take (work.py check), each dispatched only under the owner's per-dispatch approval (MANDATORY-PRACTICES P1)."""
    return frozenset((rules_doc or rules())["routing"]["frontier"])


def family(model: str) -> str:
    """A model id or alias ('claude-sonnet-5-5', 'sonnet', 'claude-opus-5-5[1m]', 'claude-mythos-5-1') -> 'sonnet' | 'opus' |
    'haiku' | 'fable' | 'mythos' | ''. Fable and Mythos are priced at their own rate (model_rules.json; kb/Work R69)."""
    m = (model or "").lower()
    return next((f for f in ("opus", "sonnet", "haiku", "fable", "mythos") if f in m), "")


def coord_path(override: str | None = None) -> pathlib.Path:
    """The coordination directory's path, WITHOUT creating it (a reader on a machine without one stays read-only). An
    explicit `override` (a script's --coord) must be absolute (absolute_problem): a drive-relative one,
    which Git Bash makes of an unquoted Windows path, names a directory inside whatever the current one is, and a
    writer that takes this path (mailbox.py send) would create its files there. The default and the environment keep
    coord_dir's rule (it refuses either when it is not absolute on this host)."""
    if override and (why := absolute_problem(override, "the coordination directory")):
        raise SystemExit(f"⛔ {why}")
    return pathlib.Path(override or os.environ.get(ENV) or DEFAULT)


def coord_dir(override: str | None = None) -> pathlib.Path:
    """The coordination directory, created when missing (the tools that write into it). It must be ABSOLUTE: the
    default is a Windows path, which on Linux is a relative name, so a writer there would create a private directory
    inside its own checkout and every lock and lease in it would bind no one else."""
    d = coord_path(override)
    if not d.is_absolute():
        raise SystemExit(f"⛔ the coordination directory {d} is not an absolute path on this host (the default "
                         f"{DEFAULT} is a Windows path): set {ENV} to the shared directory")
    d.mkdir(parents=True, exist_ok=True)
    return d


# THE GRACEFUL-STOP FILES(design section 4.6). A stop is SCOPED: one session's stop must never abort
# another session's agents (a loop wind-down must not split another session's refuter).
#   global  <coord>\scratch\STOP           the OWNER's stop: every agent of every session and the loop obey it
#   fleet   <scratch>\STOP-<scope>          ONE fleet's stop: only the agents whose dispatch names it obey it
# Every dispatch names both (make_dispatch_specs.py, wf_rolling_wave.js args); the loop's fleet uses the scope `loop`.
STOP_SCOPE = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]*")


def global_stop(override: str | None = None) -> pathlib.Path:
    """The owner's global stop file. Never creates the directory (a check on a machine without one stays read-only)."""
    return coord_path(override) / "scratch" / "STOP"


def reports_dir(override: str | None = None) -> pathlib.Path:
    """THE fix-lane reports directory, `<coord>\\scratch\\reports`, whatever scratch a wave uses (MANDATORY-PRACTICES
    O11). The enqueue unit, prune_worktrees.py and plan_wave.py read only this one, so every rendered
    spec names it: wave 1055 was dispatched with its own scratch, its six DONE reports went to `<scratch>\\reports`, and
    the survey never saw them. Never creates the directory."""
    return coord_path(override) / "scratch" / "reports"


# THE TURN CAP OF A ROLE. The harness ENFORCES one number per role, the `maxTurns` of its frontmatter in
# `.claude/agents/<role>.md`, so that field is the one home; every other statement of a cap (a rendered spec's `Turn cap`
# line, MANDATORY-PRACTICES P5 and O4, the cost-law table, the workstream skill, the finisher brief) is read from it or
# checked against it by check_practices.py (`turn_cap_copies`). The implementer cap was written two ways for three weeks
# (400 in P5 and the agent file, 220 in the spec template and in the check that required it), so implementers SPLIT at
# 220 and each split cost a finisher.
AGENTS_DIR = REPO / ".claude" / "agents"
_FRONTMATTER = re.compile(r"\A---\r?\n(.*?)\r?\n---", re.DOTALL)
_MAX_TURNS = re.compile(r"^maxTurns:\s*(\d+)\s*$", re.MULTILINE)
_MODEL = re.compile(r"^model:\s*([A-Za-z0-9._-]+)\s*$", re.MULTILINE)


def agent_turn_cap(role: str, agents_dir: pathlib.Path | None = None) -> int:
    """The `maxTurns` of the role `role` (`cobol-implementer`): the one turn cap, read from its agent definition.
    Raises ValueError when the file has no frontmatter `maxTurns`, so a role without a cap cannot render one."""
    path = (agents_dir or AGENTS_DIR) / f"{role}.md"
    front = _FRONTMATTER.match(path.read_text(encoding="utf-8"))
    cap = _MAX_TURNS.search(front.group(1)) if front else None
    if cap is None:
        raise ValueError(f"{path}: no frontmatter `maxTurns:` (the role's turn cap, kb/Work PB3701)")
    return int(cap.group(1))


def agent_model(role: str, agents_dir: pathlib.Path | None = None) -> str:
    """The `model` of the role `role` (`cobol-implementer`): the role's default model, read from its agent definition, the
    one home the harness also reads when an `agent()` call names no model. The planner routes a group away from it only by
    model_rules.json's `routing.opus_when` (kb/Work PB3868). Raises ValueError when the file has no frontmatter `model`."""
    path = (agents_dir or AGENTS_DIR) / f"{role}.md"
    front = _FRONTMATTER.match(path.read_text(encoding="utf-8"))
    model = _MODEL.search(front.group(1)) if front else None
    if model is None:
        raise ValueError(f"{path}: no frontmatter `model:` (the role's default model, kb/Work PB3868)")
    return model.group(1)


#: A fix-lane report's file name, `w<wave><letter>-PB<lead>-report.md` (in reports_dir): the wave number, the group
#: letter and the lead note. THE one definition: plan_wave parses reports by it, and alloc.py's `wave` kind reads the
#: highest wave number taken from the names in the directory.
REPORT_NAME = re.compile(r"^w(?P<wave>\d+)(?P<letter>[a-z0-9]*)-(?P<lead>PB\d+)-report\.md$")

#: A file that LOOKS LIKE a fix-lane report and that REPORT_NAME refuses: the wave namespace (`w<digits>`, the one every
#: lane's report starts with) and a `-report` word, e.g. `w20261214op25-suite85-pins-report.md` (no `PB<lead>`) or
#: `w9998c-PB3-report-v2.md` (a suffix).
#: The other roles' files in the directory (`clerk-...`, `golden-...`, `records-...`, `answer-...`) never start `w<digit>`,
#: so this cannot flag them, and a name needs no header read to decide. THE one rule: reports.refused_reports reads it,
#: and every reader that skips a refused name says so through that function.
REFUSED_REPORT_NAME = re.compile(r"^w\d.*-report.*\.md$")


def refused_report_names(reports_dir: pathlib.Path | None) -> list[pathlib.Path]:
    """The files of `reports_dir` that look like a fix-lane report (REFUSED_REPORT_NAME) and that REPORT_NAME refuses,
    sorted by name; none when the directory is absent."""
    if not reports_dir or not reports_dir.is_dir():
        return []
    return sorted(p for p in reports_dir.iterdir()
                  if REFUSED_REPORT_NAME.match(p.name) and not REPORT_NAME.match(p.name))


def refused_report_message(name: str) -> str:
    """The sentence naming the file `name` and the name the lanes need (its wave and letter kept, a `PB<lead>` added)."""
    m = re.match(r"^(w\d+[a-z0-9]*)", name)
    return (f"{name} looks like a fix-lane report but its name is refused, so the lanes cannot see it: rename it to "
            f"w<wave><letter>-PB<lead note>-report.md (coord.REPORT_NAME), e.g. {m.group(1) if m else 'w<wave><letter>'}-PB1234-report.md")

#: The dispatch ledger's file name in the coordination directory.
DISPATCH_LEDGER = "inflight-groups.json"


def ledger_groups(coord_dir: pathlib.Path) -> list[dict[str, Any]]:
    """THE reader of the dispatch ledger (<coord>/inflight-groups.json): its wave GROUPS, each keyed by (wave, letter),
    written only by dispatch_ledger.record_dispatch from a planned or rendered wave. An entry with
    `hand: true` or a wave that is not a number is no dispatch: the retired guard hook wrote it from a scrape of every note id a prompt
    mentioned, with the union of their file sets. Every reader ignores
    such an entry, and the next record_dispatch drops it."""
    groups = read_json(coord_dir / DISPATCH_LEDGER, {"groups": []}).get("groups", [])
    return [g for g in groups if isinstance(g, dict) and not g.get("hand") and str(g.get("wave", "")).isdigit()
            and isinstance(g.get("letter"), str) and g["letter"]]


def fleet_stop(scratch: pathlib.Path | str, scope: str) -> pathlib.Path:
    """One fleet's own stop file in its scratch directory: `STOP-<scope>` (a wave `w1033`, the loop's `loop`)."""
    if not STOP_SCOPE.fullmatch(scope):
        raise ValueError(f"stop scope {scope!r} is not a plain name ([A-Za-z0-9._-])")
    return pathlib.Path(scratch) / f"STOP-{scope}"


# THE FLEET PATHS A DISPATCH WRITES OR NAMES: the wave's scratch directory and its own stop file. Git
# Bash drops the backslashes of an UNQUOTED Windows path, so `--scratch E:\COBOL-coord\scratch` arrives as the
# DRIVE-RELATIVE `E:COBOL-coordscratch` (`pathlib.Path("E:x").is_absolute()` is False), which Windows resolves against
# drive E:'s current directory: three wave units wrote their specs into a folder inside the main checkout and named a
# stop file nobody watches. Every writer asks these BEFORE it reserves, records or writes anything (plan_wave.main,
# make_dispatch_specs.main) and check_practices.py refuses a groups file whose stop file fails: one rule, three readers.
def absolute_problem(path: pathlib.Path | str, what: str) -> str | None:
    """Why `path` cannot be a fleet path on this host, or None: it must be ABSOLUTE (no drive-relative `E:x`, no
    root-relative `\\x`, no relative name)."""
    if not str(path) or not pathlib.Path(path).is_absolute():
        return (f"{what} {str(path)!r} is not an absolute path on this host (Git Bash drops the backslashes of an unquoted "
                "Windows path: quote it, kb/Work PB3114)")
    return None


def main_checkout(checkout: pathlib.Path) -> pathlib.Path | None:
    """The main checkout `checkout` is an agent worktree of (`<main>/.claude/worktrees/<name>`), or None when it is
    not one. Read from the path's PARTS, never from its parents by index: a checkout at a drive's top level
    (`E:\\COBOL`) has a single parent, and indexing a second one crashed every wave plan run there."""
    return checkout.parents[2] if checkout.parts[-3:-1] == (".claude", "worktrees") else None


def scratch_problem(scratch: pathlib.Path | str, checkout: pathlib.Path = REPO) -> str | None:
    """Why `scratch` cannot be a fleet's scratch directory, or None: absolute, and outside this repository's checkout,
    and outside the main checkout when this is one of its agent worktrees (main_checkout): fleet files inside either
    are one careless `git add -A` from a commit."""
    if why := absolute_problem(scratch, "the scratch directory"):
        return why
    here = pathlib.Path(checkout).resolve()
    checkouts = [here] + ([main] if (main := main_checkout(here)) else [])
    if inside := next((c for c in checkouts if pathlib.Path(scratch).resolve().is_relative_to(c)), None):
        return f"the scratch directory {scratch} is inside the repository checkout {inside}: fleet files live outside it"
    return None


def fleet_stop_problem(stop: pathlib.Path | str) -> str | None:
    """Why `stop` cannot be a fleet's own graceful-stop file, or None: absolute and named
    `STOP-<scope>` (fleet_stop's name), so never the owner's global `STOP` (global_stop)."""
    if why := absolute_problem(stop, "the fleet stop file"):
        return why
    name = pathlib.Path(stop).name
    if not (name.startswith("STOP-") and STOP_SCOPE.fullmatch(name[len("STOP-"):])):
        return (f"the fleet stop file {stop} is not named STOP-<scope> ([A-Za-z0-9._-]): a fleet's stop is its own, never "
                "the owner's global STOP (kb/Work PB2483)")
    return None


# THE COORDINATION DIRECTORY'S ONE SHORT MUTEX (the allocator's `alloc.lock`):
# held for the milliseconds of a read-modify-write of one JSON file, never across a wait. It is an atomic create
# (os.open with O_CREAT|O_EXCL) holding the PID and time, because the coordination tools are short processes that share
# no OS handle. A lock older than LOCK_STALE_S was left by a crashed holder and is broken by an atomic rename to a name
# only the breaker uses, so two breakers cannot both win; a waiter gives up after LOCK_WAIT_S.
LOCK_STALE_S = 60.0
LOCK_WAIT_S = 30.0


@contextlib.contextmanager
def locked(cdir: pathlib.Path, name: str) -> Iterator[None]:
    lock = cdir / name
    deadline = time.monotonic() + LOCK_WAIT_S
    while True:
        try:
            fd = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
            os.write(fd, f"{os.getpid()} {time.time():.3f}\n".encode())
            os.close(fd)
            break
        except FileExistsError:
            try:
                age = time.time() - lock.stat().st_mtime
            except FileNotFoundError:
                continue  # released between our create and our stat: try again at once
            if age > LOCK_STALE_S:
                # Between our stat and our rename another breaker may already have removed the stale lock and a live
                # holder created a fresh one; if the file we moved is fresh, put it back with a link (which, unlike a
                # POSIX rename, never overwrites a lock created meanwhile).
                grave = lock.with_name(f"{name}.stale.{os.getpid()}.{time.time_ns()}")
                with contextlib.suppress(OSError):
                    os.rename(lock, grave)
                    if time.time() - grave.stat().st_mtime <= LOCK_STALE_S:
                        with contextlib.suppress(OSError):
                            os.link(grave, lock)
                    os.remove(grave)
                continue
            if time.monotonic() > deadline:
                raise SystemExit(f"⛔ {name} held for more than {LOCK_WAIT_S:.0f}s: {lock} (a live holder never keeps it "
                                 f"for more than milliseconds; if no coordination tool is running, delete it)")
            time.sleep(0.02)
        except PermissionError:
            # Windows: the file is being deleted by its holder at this instant. Bounded like the wait above: a lock path
            # that can never be created (an ACL, a file stuck delete-pending) fails loudly instead of spinning.
            if time.monotonic() > deadline:
                raise SystemExit(f"⛔ {name} could not be created for {LOCK_WAIT_S:.0f}s: {lock} (access denied)")
            time.sleep(0.02)
    try:
        yield
    finally:
        sharedfile.remove(lock, missing_ok=True)


# THE UNIT'S WIND-DOWN SIGNAL(design section 4.3). The supervisor creates <coord>\STOP-UNIT to ask the
# running unit to start no new step, and exports LOOP_UNIT_ENV (the unit's type) to the unit's session, so
# scripts/hooks/dispatch_guard.py can refuse a fleet launch in a loop unit once the signal exists; an attended session
# has no LOOP_UNIT_ENV and is never refused for the loop's signal.
LOOP_UNIT_ENV = "COBOL_LOOP_UNIT"


def stop_unit(override: str | None = None) -> pathlib.Path:
    """The supervisor's wind-down signal to the running unit. Never creates the directory."""
    return coord_path(override) / "STOP-UNIT"


# THE STOP SIGNALS PRESENT, AND WHICH ARE STALE. A stop is a file whose mere existence halts what reads
# it, so one nobody lifts halts that reader silently and for good: a loop's STOP, STOP-UNIT and scratch\STOP-loop can stay
# present for days, with no line
# anywhere showing them. A stop lives for one wind-down, so one older than STALE_STOP_S was forgotten. The session probe
# prints this (its `stops` line), so the next session start sees every stop and the age of each.
STALE_STOP_S = 24 * 3600
#: The land lane's directory under the coordination directory and its HALT file, written when a landing ends QUEUE NOT
#: ACTIVE; no landing starts while it exists (land_lane.py `clear-halt` lifts it). Their home is here so stop_signals
#: finds the HALT without importing the lane.
LAND_LANE_DIR = "land-lane"
LAND_HALT = "HALT"
#: The land lane's record, in its directory, of each pull request of a train that is over that the last tick to act
#: could not close (land_lane.close_shelved_trains). Its home is here so lane_health.py prints it without importing the
#: lane.
LAND_UNCLOSED = "unclosed-prs.json"
#: The land lane's record, in its directory, of the Linux wait: the landings waiting for the Linux host, the tool's
#: answer to its question and since when it answers no (land_lane.step_linux_wait, which removes it when the question
#: answers READY). Its home is here so lane_health.py prints it without importing the lane.
LAND_LINUX_WAIT = "linux-wait.json"
#: The review lane's directory (review_lane.py), its holds, and the kind of a FINDINGS hold: the lane's
#: findings finishers ended ATTEMPT_LIMIT times with the head unchanged, so it hands the branch's review findings back to
#: the planner. Their home is here so the survey's `prune_worktrees.lane_findings_file`, which
#: the planner reads, finds that hold without importing the lane: the script DAG (scripts/script_layering.py) lets neither
#: the survey nor the planner import it.
REVIEW_LANE_DIR = "review-lane"
REVIEW_LANE_HOLDS = "holds"
REVIEW_LANE_FINDINGS = "findings"


def stop_signals(override: str | None = None, now: float | None = None) -> list[tuple[pathlib.Path, float]]:
    """Every stop file present, with its age in seconds, oldest first: the loop's `<coord>\\STOP` and `STOP-UNIT`, the
    land lane's HALT, the owner's global `scratch\\STOP` and each `STOP-<scope>` (fleet_stop's name) in `scratch` or one
    directory below it, where every fleet's scratch directory lives. Never creates anything."""
    root = coord_path(override)
    scratch = root / "scratch"
    found = [p for p in (root / "STOP", stop_unit(override), root / LAND_LANE_DIR / LAND_HALT, global_stop(override))
             if p.is_file()]
    for d in [scratch] + (sorted(p for p in scratch.iterdir() if p.is_dir()) if scratch.is_dir() else []):
        found += [p for p in sorted(d.glob("STOP-*")) if p.is_file() and p.name.startswith("STOP-")  # the glob ignores case on Windows
                  and STOP_SCOPE.fullmatch(p.name[len("STOP-"):])]
    now = time.time() if now is None else now
    return sorted(((p, max(0.0, now - p.stat().st_mtime)) for p in found), key=lambda pa: -pa[1])


def stop_report(override: str | None = None, now: float | None = None) -> tuple[int, list[str]]:
    """The probe's `stops` lines and the number of stale stops among them (stop_signals, STALE_STOP_S)."""
    signals = stop_signals(override, now)
    stale = [(p, a) for p, a in signals if a > STALE_STOP_S]
    if not signals:
        return 0, ["stops  : none present"]
    listed = ", ".join(f"{p} ({a / 3600:.1f} h)" for p, a in signals)
    if not stale:
        return 0, [f"stops  : {len(signals)} present, none stale: {listed}"]
    return len(stale), [f"stops  : ⛔ {len(stale)} of {len(signals)} older than {STALE_STOP_S // 3600} h: {listed} — a "
                        "stop nobody lifted halts whatever reads it: remove it, or ask the owner if it is theirs (kb/Work PB6058)"]


#: THE paths a worktree's dirt or diff never counts as work, one list for every reader: the harness's
#: local settings, modified in every agent's worktree; the checkpoint file (gitignored; excluded as well in case a tree
#: tracks one); and the gate's results directory (an entry ending in `/` is a directory: everything under it). A reader with its own copy that lacks the settings file would count it as work, since every
#: worktree owns `.claude/settings.local.json`, and a finisher continuing one worktree would then collide with all the others.
NEVER_WORK = (".claude/settings.local.json", "STATUS.md", "TestResults/")
#: The same list as git pathspecs: `git status --porcelain -- . *NEVER_WORK_PATHSPECS`.
NEVER_WORK_PATHSPECS = tuple(f":!{p}" for p in NEVER_WORK)


def is_work(path: str) -> bool:
    """Whether a repo-relative path (either separator) can be work: it is no NEVER_WORK file and lies under no
    NEVER_WORK directory."""
    p = path.replace("\\", "/")
    return not any(p.startswith(n) if n.endswith("/") else p == n for n in NEVER_WORK)


def porcelain_work(lines: Iterable[str]) -> list[str]:
    """The `git status --porcelain` lines that are work: each line whose path (a rename's new path, quotes removed)
    is_work."""
    return [ln for ln in lines if ln.strip() and is_work(ln[3:].split(" -> ")[-1].strip().strip('"'))]


# Every coordination read and write goes through sharedfile.py: a reader holding a coordination file open on Windows
# makes a writer's os.replace or unlink fail for milliseconds, and that one refusal is retried there.
def review_lane_holds(cdir: pathlib.Path) -> list[dict[str, Any]]:
    """Every hold record of the review lane (`<coord>/review-lane/holds/<branch slug>.json`), its path as `_path`; a file
    that is no hold record (unreadable, or naming no branch) is left out."""
    d = cdir / REVIEW_LANE_DIR / REVIEW_LANE_HOLDS
    out = []
    for p in sorted(d.glob("*.json")) if d.is_dir() else []:
        try:
            rec = read_json(p, None)
        except ValueError:
            rec = None
        if isinstance(rec, dict) and rec.get("branch"):
            rec["_path"] = str(p)
            out.append(rec)
    return out


def read_json(path: pathlib.Path, default: Any) -> Any:
    text = sharedfile.read_text(path)
    return default if text is None else json.loads(text)


def write_json(path: pathlib.Path, value: Any) -> None:
    """Write to a sibling temp file and rename over the target, so a crash never leaves a half-written file."""
    sharedfile.replace_text(path, json.dumps(value, indent=1) + "\n")


def process_name(pid: int) -> str | None:
    """The image name of the RUNNING process `pid`, or None when no running process has that id (read-only; no psutil
    here). Running is the operating system's answer (`detached.pid_alive`), never the listing's: a Windows snapshot can
    still name an exited process whose object another handle keeps, and a Linux zombie keeps its /proc entry, so a dead
    worker once read as a live Python."""
    if not pid_alive(pid):
        return None
    if os.name == "nt":
        return next((p["name"] for p in _nt_snapshot() if p["pid"] == pid), None)
    try:
        return pathlib.Path(f"/proc/{pid}/comm").read_text().strip()
    except OSError:
        return None


def process_start_time(pid: int) -> datetime.datetime | None:
    """When the live process `pid` started (UTC), or None when no process has that id or its start time cannot be read
    (read-only). It tells a lock's writer from a REUSED process id: the writer started before it wrote
    the lock; a process that started after the lock was written holds a recycled id."""
    if process_name(pid) is None:
        return None
    if os.name == "nt":
        import ctypes  # noqa: PLC0415
        from ctypes import wintypes  # noqa: PLC0415
        k32 = ctypes.WinDLL("kernel32", use_last_error=True)
        k32.OpenProcess.restype = wintypes.HANDLE
        h = k32.OpenProcess(0x1000, False, pid)   # PROCESS_QUERY_LIMITED_INFORMATION
        if not h:
            return None
        try:
            created, exited, kernel, user = (wintypes.FILETIME() for _ in range(4))
            if not k32.GetProcessTimes(h, ctypes.byref(created), ctypes.byref(exited), ctypes.byref(kernel),
                                       ctypes.byref(user)):
                return None
            ticks = (created.dwHighDateTime << 32) | created.dwLowDateTime   # 100 ns since 1601-01-01 UTC
            return datetime.datetime(1601, 1, 1, tzinfo=datetime.timezone.utc) + datetime.timedelta(microseconds=ticks // 10)
        finally:
            k32.CloseHandle(h)
    try:
        jiffies = int(pathlib.Path(f"/proc/{pid}/stat").read_text().rsplit(")", 1)[1].split()[19])   # field 22, starttime
        btime = next(int(line.split()[1]) for line in pathlib.Path("/proc/stat").read_text().splitlines()
                     if line.startswith("btime "))
        return datetime.datetime.fromtimestamp(btime + jiffies / os.sysconf("SC_CLK_TCK"), datetime.timezone.utc)
    except (OSError, ValueError, IndexError, StopIteration):
        return None


# Slack for a start time read coarsely: Linux derives it from the boot time in whole seconds (LoopLock.psm1 uses the same).
LOCK_START_SLACK = datetime.timedelta(seconds=2)


def lock_held(held: object) -> bool:
    """Whether a lock {"pid", "started_at"} names a live process that can be its writer(LoopLock.psm1
    is the PowerShell readers' copy of this rule). A live PID is not enough: Windows hands an exited supervisor's id to
    the next process. The writer started no later than started_at; a lock whose started_at does not parse cannot
    disprove its live PID and stays held."""
    pid = held.get("pid") if isinstance(held, dict) else None
    if not isinstance(pid, int) or process_name(pid) is None:
        return False
    try:
        since = datetime.datetime.fromisoformat(str(held.get("started_at")))
    except ValueError:
        return True
    started = process_start_time(pid)
    if started is None or since.tzinfo is None:
        return True
    return started <= since + LOCK_START_SLACK


def process_command(pid: int) -> str | None:
    """The command line of the live process `pid` ('' when it cannot be read), or None when no process has that id
    (read-only). With `process_name` it tells a process from a REUSED process id: an id Windows (or Linux) hands to
    another program after its owner exited answers `process_name`, but its command line is not the owner's."""
    if process_name(pid) is None:
        return None
    if os.name == "nt":
        return _nt_command_line(pid)
    try:
        return pathlib.Path(f"/proc/{pid}/cmdline").read_bytes().replace(b"\0", b" ").decode("utf-8", "replace").strip()
    except OSError:
        return ""


def runs_python(pid: int, mark: str) -> bool:
    """`pid` is a running Python process whose command line names `mark`: THE one rule by which a lane tells its own
    detached process (`land_lane.runner_alive`) from a dead one and from a stranger on a
    reused pid, its liveness asked of the operating system (`process_name`). An
    UNREADABLE command line (a process not ours to open, which `detached.pid_alive` reads as running on both systems)
    cannot tell the two apart, and calling a live one dead would start a second beside it, so it reads as alive."""
    name = process_name(pid)
    if not name or "python" not in name.lower():
        return False
    cmd = process_command(pid)
    if not cmd:
        return cmd == ""   # None: it ended since the name was read; "": unreadable, so alive (above)
    return os.path.normcase(mark) in os.path.normcase(cmd)


def _nt_snapshot() -> list[dict[str, Any]]:
    """Every live Windows process as {pid, ppid, name}, from ONE Toolhelp32 snapshot through the kernel (about 0.1 s).
    It replaced `tasklist` and a PowerShell CIM query of Win32_Process, which took 6 to 12 s on a loaded host: too slow
    for a check that runs at every attended turn's end."""
    import ctypes  # noqa: PLC0415
    from ctypes import wintypes  # noqa: PLC0415

    class Entry(ctypes.Structure):   # PROCESSENTRY32W
        _fields_ = [("dwSize", wintypes.DWORD), ("cntUsage", wintypes.DWORD), ("th32ProcessID", wintypes.DWORD),
                    ("th32DefaultHeapID", ctypes.c_void_p), ("th32ModuleID", wintypes.DWORD),
                    ("cntThreads", wintypes.DWORD), ("th32ParentProcessID", wintypes.DWORD),
                    ("pcPriClassBase", ctypes.c_long), ("dwFlags", wintypes.DWORD), ("szExeFile", ctypes.c_wchar * 260)]

    k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    k32.CreateToolhelp32Snapshot.restype = wintypes.HANDLE
    snap = k32.CreateToolhelp32Snapshot(0x2, 0)   # TH32CS_SNAPPROCESS
    if not snap or snap == wintypes.HANDLE(-1).value:
        return []
    rows = []
    try:
        e = Entry()
        e.dwSize = ctypes.sizeof(Entry)
        ok = k32.Process32FirstW(snap, ctypes.byref(e))
        while ok:
            rows.append({"pid": e.th32ProcessID, "ppid": e.th32ParentProcessID, "name": e.szExeFile})
            ok = k32.Process32NextW(snap, ctypes.byref(e))
    finally:
        k32.CloseHandle(snap)
    return rows


def _nt_command_line(pid: int) -> str:
    """`pid`'s command line through NtQueryInformationProcess (ProcessCommandLineInformation, Windows 8.1 and later),
    or '' when the process is gone or not ours to open (a protected or another user's process: none is a watcher)."""
    import ctypes  # noqa: PLC0415
    from ctypes import wintypes  # noqa: PLC0415

    class UnicodeString(ctypes.Structure):
        _fields_ = [("Length", wintypes.USHORT), ("MaximumLength", wintypes.USHORT), ("Buffer", ctypes.c_void_p)]

    k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    k32.OpenProcess.restype = wintypes.HANDLE
    h = k32.OpenProcess(0x1000, False, pid)   # PROCESS_QUERY_LIMITED_INFORMATION
    if not h:
        return ""
    try:
        query = ctypes.WinDLL("ntdll").NtQueryInformationProcess
        size = wintypes.ULONG(0)
        query(h, 60, None, 0, ctypes.byref(size))   # 60 = ProcessCommandLineInformation; this call sizes the buffer
        if not size.value:
            return ""
        buf = ctypes.create_string_buffer(size.value)
        if query(h, 60, buf, size, ctypes.byref(size)) != 0:
            return ""
        us = UnicodeString.from_buffer(buf)
        return ctypes.wstring_at(us.Buffer, us.Length // 2) if us.Buffer else ""
    finally:
        k32.CloseHandle(h)


def process_table() -> list[dict[str, Any]]:
    """Every live process as {pid, ppid, name, cmd}, or [] when the table cannot be read (read-only; no psutil here).
    Windows reads one kernel snapshot and each process's command line (`_nt_snapshot`, `_nt_command_line`); elsewhere
    it reads /proc."""
    if os.name == "nt":
        try:
            return [{**p, "cmd": _nt_command_line(p["pid"])} for p in _nt_snapshot()]
        except OSError:
            return []
    table = []
    try:
        procs = list(pathlib.Path("/proc").iterdir())
    except OSError:
        return []   # no /proc (a POSIX host without procfs): the table cannot be read
    for d in procs:
        if not d.name.isdigit():
            continue
        try:
            stat = (d / "stat").read_text()
            table.append({"pid": int(d.name),
                          "ppid": int(stat.rsplit(")", 1)[1].split()[1]),   # after `pid (comm) state`; comm may hold ')'
                          "name": (d / "comm").read_text().strip(),
                          "cmd": (d / "cmdline").read_bytes().replace(b"\0", b" ").decode("utf-8", "replace").strip()})
        except (OSError, ValueError, IndexError):
            continue   # the process ended while the table was read
    return table



def ancestors(table: list[dict[str, Any]], pid: int | None) -> list[int]:
    """`pid` and each process above it in `table` (`process_table`), nearest first: the chain a process runs under."""
    parent = {p["pid"]: p["ppid"] for p in table}
    chain: list[int] = []
    while pid and pid not in chain:
        chain.append(pid)
        pid = parent.get(pid)
    return chain

# THE LOOP'S LOCK (orchestrate.ps1 Take-Lock): {"pid", "started_at", "host", "lane"}, held while the supervisor runs;
# `lane` is the supervisor's account lane (owner.py --lane), recorded as it takes the loop. A lock whose PID is gone or
# reused (`lock_held`) is stale, exactly as the supervisor itself judges it. While the loop runs, its enqueue unit is
# the ONE landing queue: the attended session dispatches no lander (MANDATORY-PRACTICES O11).
LOOP_LOCK = "orchestrate.lock"
#: The lock the supervisor that last ran the loop released: as it ends it moves its lock here (orchestrate.ps1
#: Release-Lock), so its lane outlives it (`loop_lane`).
LOOP_LAST = "orchestrate.last.json"


def loop_state(override: str | None = None) -> tuple[str, str]:
    """('running' | 'stopped', the evidence) for the orchestrator loop, from its lock file."""
    lock = coord_path(override) / LOOP_LOCK
    try:
        held = json.loads(lock.read_text(encoding="utf-8-sig"))
    except FileNotFoundError:
        return "stopped", f"no {LOOP_LOCK}"
    except (OSError, ValueError) as exc:   # mid-write or damaged: assume the loop owns main rather than race it
        return "running", f"{LOOP_LOCK} unreadable ({exc}); assumed running"
    pid = held.get("pid") if isinstance(held, dict) else None
    if lock_held(held):
        return "running", f"{LOOP_LOCK}: PID {pid} since {held.get('started_at', '?')}"
    return "stopped", f"stale {LOOP_LOCK} (PID {pid} is gone, or now names a process that started after the lock)"


#: The settings of the supervisor that holds the loop: its account lane (the lane its lock names), its {pid,
#: started_at} and the settings its `landing_driver.py ensure` passed for that lane (landing_driver.py configure writes
#: it; DESIGN-landing-pipeline.md section 9.4). In force only while that supervisor holds the loop's lock.
LOOP_SUPERVISOR = pathlib.Path("landing-driver") / "supervisor.json"


def loop_lane(cdir: pathlib.Path) -> str | None:
    """The account lane of the supervisor that runs or last ran the loop in `cdir`: the lane its lock names (LOOP_LOCK:
    held, or left behind by a supervisor that was killed), else the lane of the lock the last supervisor released
    (LOOP_LAST). None when no supervisor has recorded one: no lock and no released one, a lock that cannot be read, or the
    lock of a supervisor older than the lane's record (a lock without `lane` is never read past, to an older record)."""
    for name in (LOOP_LOCK, LOOP_LAST):
        try:
            rec = json.loads((cdir / name).read_text(encoding="utf-8-sig"))
        except FileNotFoundError:
            continue
        except (OSError, ValueError):
            return None
        lane = rec.get("lane") if isinstance(rec, dict) else None
        return lane if isinstance(lane, str) and lane else None
    return None


def loop_addresses(cdir: pathlib.Path, lane: str) -> bool:
    """Whether the loop's own stops (its STOP and its fleet stop) address the account lane `lane`: they address the lane
    of the supervisor that runs or last ran the loop (`loop_lane`), and every lane while none has recorded one."""
    return loop_lane(cdir) in (None, lane)


#: Who writes the loop's fleet stop (scratch\STOP-loop): the supervisor alone, for its own wind-down (the hard context
#: cap, or the STOP a person wrote), recording itself as {"writer": FLEET_STOP_WRITER, "pid", "started_at", "why", "at"}.
#: stop.ps1 only clears it.
FLEET_STOP_WRITER = "orchestrate.ps1"


def loop_fleet_stop(cdir: pathlib.Path) -> str | None:
    """The loop's fleet stop while it stands, as `(<path>) <who wrote it>`, or None when none stands. A STOP A SUPERVISOR
    WROTE FOR ITSELF ENDS WITH THAT SUPERVISOR: the supervisor removes it as it ends, and a fleet stop whose writer has
    ended (the {pid, started_at} it records, judged by `lock_held`; one that records no writer is the loop lock's
    holder's) is removed here by the reader that finds it so. A person's stop is the loop's STOP or the global one."""
    path = fleet_stop(cdir / "scratch", "loop")
    try:
        text = path.read_text(encoding="utf-8-sig")
    except FileNotFoundError:
        return None
    except OSError as exc:
        return f"({path}) that cannot be read ({exc}), so it stands"
    try:
        rec = json.loads(text)
    except ValueError:
        rec = None
    writer = rec if isinstance(rec, dict) and rec.get("writer") == FLEET_STOP_WRITER else None
    if writer is None:
        try:
            held = json.loads((cdir / LOOP_LOCK).read_text(encoding="utf-8-sig"))
        except FileNotFoundError:
            held = None
        except (OSError, ValueError) as exc:
            return f"({path}) that names no writer while the loop's lock cannot be read ({exc}), so it stands"
        writer = held if isinstance(held, dict) else None
    if writer is not None and lock_held(writer):
        return (f"({path}) written by supervisor pid {writer.get('pid')} for its own wind-down"
                f"{' (' + str(writer['why']) + ')' if writer.get('why') else ''}: it ends with that supervisor")
    try:
        path.unlink(missing_ok=True)
    except OSError as exc:
        return f"({path}) whose supervisor has ended, which could not be removed ({exc}), so it stands"
    return None



def _exited_but_listed_arm() -> list[str]:
    """a Python child that has EXITED while its object is still kept is dead to `process_name` and to
    `runs_python`, however a listing still names it. The state is made, never waited for: on Windows the `Popen` keeps
    the handle after `wait()`, and the listing names the pid as the CI runner's snapshot did three times (this host's
    drops it at once); on Linux `waitid(WNOWAIT)` returns at the exit and leaves the zombie unreaped, and a zombie keeps
    its /proc name with an empty command line. The listing alone reads that pid as a live Python whose command line
    cannot be read: alive."""
    import subprocess  # noqa: PLC0415
    global _nt_snapshot
    fails: list[str] = []
    mark = "coord-selftest-exited-child"
    child = subprocess.Popen([sys.executable, "-c", "import sys; sys.stdin.read()", mark], stdin=subprocess.PIPE)
    real_snapshot = _nt_snapshot
    try:
        child.stdin.close()   # the child reads EOF and exits by itself
        if os.name == "nt":
            child.wait()
            _nt_snapshot = lambda: [*real_snapshot(), {"pid": child.pid, "ppid": os.getpid(), "name": "python.exe"}]  # noqa: E731
        else:
            os.waitid(os.P_PID, child.pid, os.WEXITED | os.WNOWAIT)
        got = (process_name(child.pid), process_command(child.pid), runs_python(child.pid, mark))
        if got != (None, None, False):
            fails.append(f"an exited child whose object is kept must read dead (name None, command None, not running); "
                         f"got {got}")
    finally:
        _nt_snapshot = real_snapshot
        child.wait()
    return fails


def _self_test() -> int:
    """loop_state on each lock shape: absent, live PID, reused PID, dead PID, unreadable; the process probes (`_exited_but_listed_arm`)."""
    import tempfile
    fails = []
    with tempfile.TemporaryDirectory() as d:
        lock = pathlib.Path(d) / LOOP_LOCK
        # the lock times come from this process's own start time, never the wall clock: the gate shifts the clock
        # (self_test_clock.py) and a real start time does not move with it
        born = process_start_time(os.getpid())
        if born is None:
            fails.append("process_start_time cannot read this process's own start time")
            born = datetime.datetime.now(datetime.timezone.utc)
        cases = [(None, "stopped"), ({"pid": os.getpid(), "started_at": "t"}, "running"),
                 ({"pid": os.getpid(), "started_at": (born + datetime.timedelta(seconds=1)).isoformat()}, "running"),
                 # a live PID whose process started after the lock was written is a reused id
                 ({"pid": os.getpid(), "started_at": (born - datetime.timedelta(days=30)).isoformat()}, "stopped"),
                 ({"pid": 2 ** 22 + 12345}, "stopped"), ("{not json", "running")]
        for content, want in cases:
            if content is None:
                lock.unlink(missing_ok=True)
            else:
                lock.write_text(content if isinstance(content, str) else json.dumps(content), encoding="utf-8", newline="\n")
            got, why = loop_state(d)
            if got != want:
                fails.append(f"lock {content!r}: want {want}, got {got} ({why})")
        # the fleet paths: what Git Bash makes of an unquoted Windows path is refused, on any host
        tmp = pathlib.Path(d).resolve()
        top = pathlib.Path(tmp.anchor) / "COBOL"
        top_wt = top / ".claude" / "worktrees" / "selftest-wt"
        if main_checkout(top) is not None or main_checkout(top_wt) != top or main_checkout(top_wt / "src") is not None:
            fails.append(f"main_checkout: {top} -> {main_checkout(top)}, {top_wt} -> {main_checkout(top_wt)}, "
                         f"{top_wt / 'src'} -> {main_checkout(top_wt / 'src')}; want None, {top}, None")
        for got, want, what in (
                (scratch_problem(tmp / "scratch"), False, "an absolute scratch outside the checkout"),
                (scratch_problem("E:COBOL-coordscratch"), True, "a drive-relative scratch"),
                (scratch_problem("scratch"), True, "a relative scratch"),
                (scratch_problem(REPO / "COBOL-coordscratch"), True, "a scratch inside the repository checkout"),
                (scratch_problem((main_checkout(REPO.resolve()) or REPO) / "COBOL-coordscratch"),
                 True, "a scratch inside the main checkout, from one of its worktrees"),
                # a checkout at a drive's top level has ONE parent: the main checkout `E:\COBOL`
                (scratch_problem(tmp / "scratch", top), False, "an outside scratch, from a drive-top checkout"),
                (scratch_problem(top / "COBOL-coordscratch", top), True, "a scratch inside a drive-top checkout"),
                (scratch_problem(tmp / "scratch", top_wt), False, "an outside scratch, from a drive-top checkout's worktree"),
                (scratch_problem(top / "COBOL-coordscratch", top_wt), True,
                 "a scratch inside a drive-top main checkout, from one of its worktrees"),
                (fleet_stop_problem(fleet_stop(tmp, "loop")), False, "the loop's STOP-loop"),
                (fleet_stop_problem("E:COBOL-coordscratchSTOP-loop"), True, "a drive-relative stop file"),
                (fleet_stop_problem(tmp / "STOP"), True, "the global stop's name"),
                (fleet_stop_problem(tmp / "STOP-"), True, "an empty scope"),
                (fleet_stop_problem(tmp / "STOP-a b"), True, "a scope that is not a plain name")):
            if (got is not None) != want:
                fails.append(f"fleet paths: {what}: want {'refused' if want else 'accepted'}, got {got!r}")
        try:
            coord_path("E:COBOL-coord")
            fails.append("coord_path: a drive-relative --coord was accepted")
        except SystemExit:
            pass
        if coord_path(str(tmp)) != tmp:
            fails.append(f"coord_path: an absolute --coord reads {coord_path(str(tmp))}, want {tmp}")
    # the turn cap: the frontmatter's `maxTurns` only, LF or CRLF, and a role without one is refused
    with tempfile.TemporaryDirectory() as d:
        agents = pathlib.Path(d)
        for name, body, want in (("lf", "---\nname: x\nmaxTurns: 321\n---\nmaxTurns: 9\n", 321),
                                 ("crlf", "---\r\nname: x\r\nmaxTurns: 77\r\n---\r\n", 77),
                                 ("body", "---\nname: x\n---\nmaxTurns: 9\n", None),
                                 ("none", "no frontmatter\nmaxTurns: 9\n", None)):
            (agents / f"{name}.md").write_bytes(body.encode("utf-8"))
            try:
                got = agent_turn_cap(name, agents)
            except ValueError:
                got = None
            if got != want:
                fails.append(f"agent_turn_cap({name}): want {want}, got {got}")
    if agent_turn_cap("cobol-implementer") < 1:
        fails.append("agent_turn_cap(cobol-implementer) is not a positive number")
    # process_table reads the REAL table (a kernel snapshot on Windows, /proc elsewhere): this process is in it, under
    # its parent, with its own command line (mailbox.py's watcher check walks exactly these fields)
    me = [p for p in process_table() if p["pid"] == os.getpid()]
    if not me or me[0]["ppid"] != os.getppid() or "coord.py" not in me[0]["cmd"]:
        fails.append(f"process_table: this process (pid {os.getpid()}, ppid {os.getppid()}) not found as itself: {me}")
    if "python" not in (process_name(os.getpid()) or "").lower() or process_name(2 ** 22 + 12345) is not None:
        fails.append(f"process_name: this process reads {process_name(os.getpid())!r}; a dead pid must read None")
    if "coord.py" not in (process_command(os.getpid()) or "") or process_command(2 ** 22 + 12345) is not None:
        fails.append(f"process_command: this process reads {process_command(os.getpid())!r}; a dead pid must read None")
    if not runs_python(os.getpid(), "coord.py") or runs_python(os.getpid(), "not-this-script.py"):
        fails.append("runs_python: this process must run coord.py and must not run not-this-script.py")
    fails += _exited_but_listed_arm()
    # the stop signals: every stop name in its place is found and aged; other names (a different case
    # included) and a directory deeper than one below scratch are not; a stop past STALE_STOP_S is stale
    with tempfile.TemporaryDirectory() as d:
        root = pathlib.Path(d)
        (root / "scratch" / "w1" / "deep").mkdir(parents=True)
        (root / LAND_LANE_DIR).mkdir()
        now = time.time()
        for rel, age in (("STOP", 7 * 86400), ("STOP-UNIT", 60), (f"{LAND_LANE_DIR}/{LAND_HALT}", 60),
                         ("scratch/STOP", 2 * 86400), ("scratch/STOP-loop", 60),
                         ("scratch/w1/STOP-w1", 60), ("scratch/w1/STOP.cob", 9 * 86400),
                         ("scratch/w1/STOPPED-ROWS.md", 9 * 86400), ("scratch/w1/stop-test.log", 9 * 86400),
                         ("scratch/w1/deep/STOP-x", 9 * 86400)):
            (root / rel).write_text("", encoding="utf-8", newline="\n")
            os.utime(root / rel, (now - age, now - age))
        got = {str(p.relative_to(root)).replace("\\", "/") for p, _ in stop_signals(str(root), now)}
        want = {"STOP", "STOP-UNIT", f"{LAND_LANE_DIR}/{LAND_HALT}", "scratch/STOP", "scratch/STOP-loop", "scratch/w1/STOP-w1"}
        if got != want:
            fails.append(f"stop_signals: found {sorted(got)}, want {sorted(want)}")
        n, lines = stop_report(str(root), now)
        if n != 2 or "⛔" not in lines[0]:
            fails.append(f"stop_report: want 2 stale with a ⛔, got {n}: {lines}")
        for rel in want:
            (root / rel).unlink()
        if stop_report(str(root), now) != (0, ["stops  : none present"]):
            fails.append(f"stop_report: an empty coord reads {stop_report(str(root), now)}")
    for f in fails:
        print(f"FAIL  {f}")
    print(f"=== COORD SELF-TEST: {'GREEN' if not fails else f'RED ({len(fails)})'} ===")
    return 1 if fails else 0


if __name__ == "__main__":
    ensure_utf8()
    import sys
    if sys.argv[1:] == ["loop-state"]:   # what a lander dispatch brief names (MANDATORY-PRACTICES O11)
        state, why = loop_state()
        print(f"LOOP STATE: {state} ({why})")
        sys.exit(0)
    if sys.argv[1:] == ["stops"]:   # the session probe's `stops` line; exit 1 when one is stale
        stale, lines = stop_report()
        print("\n".join(lines))
        sys.exit(1 if stale else 0)
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(_self_test())
    print("usage: python scripts/orchestrator/coord.py loop-state | stops | --self-test", file=sys.stderr)
    sys.exit(2)
