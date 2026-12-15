#!/usr/bin/env python3
"""PreToolUse hook — BLOCK the shell commands this repo's rules forbid, with the reason fed back to the agent.

Owner decision: prose rules are forgotten, a hook is not, and a PreToolUse hook
fires inside subagents and Workflow agents too. Each rule below was written in a skill or memory AND broken anyway:

  git stash / --autostash   the stash stack is SHARED by every linked worktree (common git dir), so one agent can
                            pop another's stash. WIP goes into a commit (workstream skill, references/landing.md).
  bare push to main         main takes only queued pull requests (the ruleset binds administrators); the ONE route is
                            `python scripts/orchestrator/enqueue.py land <branch>` (kb/Work PB3023: main merged in, the
                            gate, the DEVLOG stamp, then one pull request into GitHub's merge queue; owner decision Q23,
                            kb/Work PB3024). A push to a work branch is fine.
  a unit's push to another  inside an orchestrator unit (COBOL_COORD_DIR set) a `git push` whose remote is not THIS
  repository                repository, any flags: a unit never publishes another repo (kb/Work/PB2044: a unit
                            must not push the public skills repo's main with `git push -q origin HEAD:main`). Its
                            own work branch it pushes like any session.
  a push that publishes a   a `git push` to THIS repository whose unpublished commits (what the push sends: its source
  licence stamp             refs `--not --remotes=<remote>`) carry a per-copy licence stamp in a file they change, a
                            message or an annotated tag they send: the matcher is verify_publishable's tree matcher,
                            the scan scripts/hooks/git_pre_push.py's (a pushed commit carrying the stamp stays served by
                            SHA on GitHub even after a force-push). Fails closed: a push after a commit-making git call
                            on the same line, or fed by xargs, is refused, because the scan runs before the line does;
                            so is a push whose git reads do not finish within the guard's budget (GUARD_BUDGET_S: a
                            limit per read would let a slow git through as "not this repository").
  a backslash run in a      the Bash TOOL halves every run of two or more backslashes that does not end at a double
  Bash heredoc body         quote, after this hook and before bash runs (kb/Work PB5234; a single
                            backslash and the PowerShell tool are byte-exact), so a quoted heredoc body that holds one
                            arrives altered; write the file with the Write tool instead.
  a build or test outside   `dotnet build|test|run|…`, MSBuild, the gate (`build-local.ps1`, `gate.py`, `linux-gate.sh`)
  `pipeline run`            and the suite runners (`harness/run.py`, `self_tests.py`) spend the shared host, which only
                            the governor bounds (DESIGN-pipeline.md section 5.6): they run through `python
                            scripts/pipeline/cli.py run` (`scripts/pipeline/run_rule.py` states what is refused).
  `cd` in a backgrounded    a location change (`cd`, `pushd`, `Set-Location`, ...) inside an and-or list that a single
  list, then more           `&` sends to the background, with another command after that `&` (MANDATORY-PRACTICES
                            P14(b)): `cd X && a & b &` runs `a` in a background subshell under X and
                            `b` in the CALLER's directory, so an audit written that way can report a false OK.
                            Use absolute paths or `git -C <dir>`.

  a recursive delete of a   `rm -r|-rf|--recursive`, `rmdir|rd /s`, `Remove-Item -Recurse` whose target the shell expands
  variable path             (`"$rd"`, `$R/$id`, `$(…)`, `$env:X`, `%X%`): an empty variable makes it the filesystem root,
                            and the harness warns the owner for each one (MANDATORY-PRACTICES P17). A probe runs through
                            `scripts/orchestrator/run_probe.py` in a new directory, so nothing needs deleting; a file
                            that must go is removed by its literal path.

  a kill by process name    `Stop-Process -Name`, `taskkill /IM`, `pkill`, `killall`, and any command line that both
                            lists processes by name (Get-Process, ps, pgrep, pidof, tasklist, wmic, Win32_Process) and
                            kills (Stop-Process, `.Kill()`, kill, taskkill, `xargs kill`, Terminate), in any order or pipe:
                            a name matches every process of that image on the host, and one agent's cleanup killed
                            another agent's gate compiles (MANDATORY-PRACTICES P18). Stop only what you
                            started, by its pid.

  WSL lifecycle commands   `wsl --terminate/--shutdown/--update/--export/--import/--unregister/--install` (owner
                            rule): they can end the owner's open session or burn tens of GB, so only the owner runs
                            them. Commands inside a distro (`wsl -d Ubuntu -e ...`) stay allowed. This is the guard that
                            matters most under an unattended `bypassPermissions` run, where prompts do not protect.

Exit 2 blocks the call and returns stderr to the agent. Anything unparseable passes (a hook must never wedge a session).
"""
import json
import os
import pathlib
import re
import sys
import time

_START = time.monotonic()

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import shell_location  # noqa: E402  (the one parser of a command's location changes)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import run_rule  # noqa: E402  (scripts/pipeline/: the run rule, standard library only)

ensure_utf8()


def block(reason: str) -> None:
    sys.stderr.write("BLOCKED by scripts/hooks/forbidden_commands.py: " + reason + "\n")
    sys.exit(2)


def _budget_s() -> float:
    """GUARD_BUDGET_S: 15 s, or WISEOWL_COBOL_GUARD_BUDGET_S when it reads as a number, kept within 0 and 15 s: the
    variable can only lower the default, so the watchdog always decides with the rest of Claude Code's 30 s kill left for
    the interpreter's start (a killed hook is not a refusal). Only the
    self-test, which runs the hook outside that kill so that no case's verdict depends on the host's load, raises the
    ceiling to 600 s (WISEOWL_COBOL_GUARD_SELFTEST=1; the ceiling bounds `inf` and any typo, which would leave no useful
    watchdog)."""
    try:
        budget = float(os.environ.get("WISEOWL_COBOL_GUARD_BUDGET_S") or 15)
    except ValueError:
        return 15.0
    ceiling = 600.0 if os.environ.get("WISEOWL_COBOL_GUARD_SELFTEST") == "1" else 15.0
    return min(ceiling, budget) if budget > 0 else 0.0   # NaN compares false: it is 0, which refuses


#: The seconds this hook may spend reading git for a push's rules (2b, 2c), counted from its start.
#: Claude Code kills the hook at its settings.json timeout (30 s), and a killed hook is not a refusal: the command runs.
#: 15 s leaves the rest of the 30 s for the interpreter's start, which `_START` does not see, on a host at 100 % CPU.
#: So no git read has a limit of its own, which would turn a slow git into a "no" (a push from a clone of this
#: repository outside it would pass unscanned under gate load). The first git read starts a watchdog instead, and the
#: command is refused when the budget runs out before the hook has decided.
GUARD_BUDGET_S = _budget_s()
_WATCHDOG: list[object] = []


def _out_of_time(when: str) -> None:
    """Refuse the command now, from any thread (`sys.exit` would end only the watchdog's own thread). The exit runs even
    when writing the reason fails. `when` names the arm that refused (the timer's thread, or the first git read finding
    the budget already spent), which the self-test reads."""
    try:
        sys.stderr.write("BLOCKED by scripts/hooks/forbidden_commands.py: git did not answer within this guard's "
                         f"{GUARD_BUDGET_S:g} s budget ({when}), so this push's rules could not be checked and it is refused "
                         "unchecked (kb/Work PB6780: an unchecked push could publish a per-copy licence stamp to a public "
                         "repository). The host may be busy: run the command again.\n")
        sys.stderr.flush()
    finally:
        os._exit(2)


def _start_watchdog() -> None:
    """Start, once, the timer that refuses the command when GUARD_BUDGET_S runs out; refuse at once when it already has."""
    if _WATCHDOG:
        return
    left = _START + GUARD_BUDGET_S - time.monotonic()
    if left <= 0:
        _out_of_time("spent before the first git read")
    import threading  # only a push reads git: importing it for every tool call would cost each one
    timer = threading.Timer(left, _out_of_time, args=("ran out while git ran",))
    timer.daemon = True
    try:
        timer.start()
    except Exception:  # noqa: BLE001 — no thread (a host out of memory): git cannot be timed, so it is not read
        _out_of_time("no thread could time git")
    _WATCHDOG.append(timer)


try:
    data = json.load(sys.stdin)
except Exception:  # noqa: BLE001
    sys.exit(0)

cmd = (data.get("tool_input") or {}).get("command", "") or ""

# EVERY rule reads the command line through the ONE model of it, the shared parser `shell_location.steps` (its simple
# commands in order, each with its words (quoted text is one word), the heredoc bodies it introduces cut out beside it
# at their own delimiter lines, every place a shell takes a command line from walked as the command line it is (a `$( …
# )` / backquote / PowerShell expression or script block, a `bash -c` / `pwsh -Command` / `cmd /c` payload, `eval` /
# `iex`, a heredoc, here-string or pipe a shell reads as its script), and every `git` invocation read by
# `shell_location.git_calls`. No rule scans the raw text: a private view of it reads a heredoc body as commands, a
# command written after a heredoc as body, or a `<<` inside quotes as the start of
# one (a private view lets a stash, a push to main or a bare test filter through after a heredoc).
# The cwd is "." so a relative location stays relative: a relative `cd` never leaves this
# repository unless it names a registered submodule (rule 2). A parse failure leaves the rules nothing to judge.
try:
    STEPS = shell_location.steps(cmd, ".", shell_location.shell_of(data.get("tool_name")))
except Exception:  # noqa: BLE001 — a hook must never wedge a session
    STEPS = []
GIT_CALLS = [call for st in STEPS for call in shell_location.git_calls(st)]
#: For each of GIT_CALLS, the index in STEPS of the step it stands in.
GIT_CALL_STEP = [i for i, st in enumerate(STEPS) for _ in shell_location.git_calls(st)]

# 1. git stash (listing/showing is harmless) and --autostash (as a flag, or switched on through `-c <x>.autostash=…`)
for call in GIT_CALLS:
    if call.subcommand == "stash" and (call.args[:1] or ("",))[0] not in ("list", "show"):
        block("`git stash` is forbidden in this repo — the stash stack is shared by every worktree and another "
              "agent's pop takes your entry. Commit WIP on your own branch (`git commit -m \"WIP checkpoint: ...\"`); "
              "to compare against a clean tree use `git worktree add --detach <path> <sha>`.")
    if (any(a.startswith("--autostash") for a in call.args)
            or any(re.fullmatch(r"[\w.-]*\.autostash(?:=(?!(?:false|no|off|0)$).*)?", o, re.I) for o in call.options)):
        block("`--autostash` uses the shared stash stack (see `git stash`). Commit WIP first, then rebase.")

# 2. a push that targets main directly — THIS repo only (another repo reached by `cd`/`-C` has its own rules).
# "This repo" is recognized by its FOLDER NAME, derived from where this hook lives — never a hard-coded literal: the
# literal of the repo's folder name would fail OPEN when the folder is renamed, so no name is listed;
# a RELATIVE `cd` never leaves the repo.
_ROOT_DIR = pathlib.Path(__file__).resolve().parents[2]
_ROOT = _ROOT_DIR.name.lower()
_THIS_REPO = {_ROOT, "cobol"}
# A path registered in .gitmodules is ANOTHER repository nested under this one (tools/claude-skills is the public
# skills repo, whose main has no ci-gate), so a push of ITS main is not a push to this repo's main. The folder-name
# rule below would otherwise catch it, because the submodule's path contains the repo's name.
_GITMODULES = _ROOT_DIR / ".gitmodules"
_SUBMODULES = [tuple(p.lower().split("/")) for p in re.findall(r"^\s*path\s*=\s*(\S+)",
               _GITMODULES.read_text(encoding="utf-8"), re.M)] if _GITMODULES.exists() else []


def _is_this_repo(target: str | None) -> bool:
    """Whether a git call's directory is THIS repository. Undetermined (None: an unknown variable, `cd -`) is this
    repository, so the rule fails closed; a relative path is too, unless it ends in a registered submodule."""
    if target is None:
        return True
    t = target.lower().replace("\\", "/")
    segs = [s for s in t.split("/") if s and s != "."]
    if any(len(segs) >= len(sub) and tuple(segs[-len(sub):]) == sub for sub in _SUBMODULES):
        return False  # a registered submodule, absolute or relative: another repository
    if not (t.startswith(("/", "~")) or re.match(r"[a-z]:", t)):
        return True
    return any(s in _THIS_REPO or any(s.startswith(n + "-") for n in _THIS_REPO) for s in segs)


def _names_main(refspec: str) -> bool:
    """A push argument whose destination is main: `main`, `HEAD:main`, `+x:refs/heads/main`."""
    return refspec.lstrip("+").rsplit(":", 1)[-1] in ("main", "refs/heads/main")


# Each push is judged in the directory IT runs in (`GitCall.cwd`: every location change either shell accepts, a `-C`,
# a `-WorkingDirectory`, read by the one shared parser): a `cd` to another repository elsewhere in the
# line does not exempt a push to this one.
for call in GIT_CALLS:
    if call.subcommand == "push" and _is_this_repo(call.cwd) and any(_names_main(a) for a in call.args):
        block("a direct push to main is refused by the server (required `ci-gate` check). Land with "
              "`python scripts/orchestrator/enqueue.py land <branch>` (kb/Work PB3023): it merges origin/main in, "
              "runs the gate, stamps the DEVLOG entry and queues one pull request into GitHub's merge queue (it "
              "refuses while `ruleset.py check` does not report the queue ACTIVE). It is idempotent; run it with "
              "run_in_background and block on its `=== ENQUEUE: ` line.")
# 2b. inside an orchestrator unit, a `git push` to ANOTHER repository, whatever its flags (kb/Work/PB2044).
# Rule 2 guards THIS repo's main and deliberately leaves another repository to its own rules, so an attended session may
# push the sites and the public skills repo. A unit has no such need and runs under `bypassPermissions`: a unit must not
# publish the public skills repo's main with `git push -q origin HEAD:main` from a scratch clone. The
# supervisor exports COBOL_COORD_DIR into every unit's environment and hooks (also in its subagents) inherit it; attended
# and cloud sessions never have it set. Refusing EVERY push in a unit would also refuse a unit's push of its own work
# branch of this repository, which CLAUDE.md rule 7 asks of every checkpoint (kb/Work PB5234). So the repository is
# judged by what the push publishes to, the remote's URL, never by a folder
# name: a scratch clone of another repository under `E:/COBOL-coord` (whose name starts with this repo's) is another
# repository. The destination is resolved by `_push_urls` (its docstring lists what it reads): the first positional word
# or `--repo`, else the branch's `pushRemote`, `remote.pushDefault`, the branch's remote, `origin`; a remote's PUSH URLs
# are asked of git in the directory the push runs in (`GitCall.cwd`), and EVERY one must be this repository. A push
# redirected by `--git-dir`, `GIT_DIR`-style variables in the line or a `url.*.insteadOf` is refused (`_redirected`). A
# push whose repository cannot be determined (an unknown directory) is refused inside a unit: the rule fails closed. A
# git that does not answer is refused in every session, by the watchdog (GUARD_BUDGET_S).
_HOOK_CWD = pathlib.Path(data.get("cwd") or os.getcwd())


def _selftest_stall() -> None:
    """The self-test's stand-in for a git that does not answer: under WISEOWL_COBOL_GUARD_SELFTEST=1, a git read first
    sleeps WISEOWL_COBOL_GUARD_STALL_S seconds, so the watchdog's thread is proved to fire on every host however fast its
    git is (a 0.1 s budget alone can pass on a fast Linux host). A stall can only make the hook
    refuse, never pass a push."""
    if os.environ.get("WISEOWL_COBOL_GUARD_SELFTEST") == "1" and (stall := os.environ.get("WISEOWL_COBOL_GUARD_STALL_S")):
        time.sleep(float(stall))


def _git_out(cwd: pathlib.Path, *args: str, config: tuple[str, ...] = ()) -> list[str] | None:
    """The lines git prints for `git -C cwd [-c k=v ...] args`; None when git answers with a failure or prints nothing.
    A git that cannot be started refuses the command, and one that does not answer within GUARD_BUDGET_S is refused by
    the watchdog: neither is ever read as an answer."""
    import subprocess  # only a unit's push reaches git: importing it for every tool call cost ~11 ms
    _start_watchdog()
    _selftest_stall()
    try:
        r = subprocess.run(["git", "-C", str(cwd), *[w for kv in config for w in ("-c", kv)], *args],
                           capture_output=True, text=True, encoding="utf-8", errors="replace")   # bounded by the watchdog
    except (OSError, subprocess.SubprocessError) as e:
        block(f"git cannot be started ({type(e).__name__}), so this push's rules cannot be checked and it is refused "
              "unchecked (kb/Work PB6780).")
    lines = [ln.strip() for ln in r.stdout.splitlines()] if r.returncode == 0 else []
    return [ln for ln in lines if ln] or None


def _repo_key(url: str) -> str:
    """One key per repository however its remote is spelled. A URL (`scheme://[user@]host[:port]/O/R`) or git's scp form
    (`[user@]host:O/R`) is keyed by its last two path segments, OWNER/REPO, whatever the host, port, user or leading
    slashes: `https://github.com:443/O/R.git`, `ssh://git@ssh.github.com:443/O/R`, `git@github.com:/O/R` and an
    `~/.ssh/config` alias `gh:O/R` all name O/R (each is this repository, not "elsewhere"). A host that only
    mirrors O/R keys the same, which costs a scan, never a pass. A local path (`E:/x`, `/e/x`, `../x`, `file://`) is its
    resolved path."""
    u = url.strip().replace("\\", "/").rstrip("/")
    u = re.sub(r"\.git$", "", u, flags=re.I).rstrip("/")
    if re.match(r"^file://", u, re.I):
        u = u[len("file://"):]
    elif m := (re.match(r"^[a-z][a-z0-9+.-]*://[^/]*(/.*)?$", u, re.I)
               or (None if re.match(r"^[a-z]:/", u, re.I) else re.match(r"^[^/:]+:(.*)$", u))):
        return "remote:" + "/".join([s for s in (m.group(1) or "").split("/") if s][-2:]).lower()
    return "path:" + str(pathlib.Path(u).resolve()).lower()


# `git push`'s options that take their value as the NEXT word (`--repo=x` spells it in the same word); every other option
# is a flag or spells its value with `=` (git-push(1))
_PUSH_VALUE_OPTIONS = {"--repo", "--receive-pack", "--exec", "-o", "--push-option"}


def _push_repository(args: tuple[str, ...]) -> str | None:
    """The repository a `git push` names: its first positional word, which git prefers (measured: `git push
    --repo=origin ../b.git` pushes to b.git), else `--repo=X` / `--repo X`; None when it names none (the default push
    remote is then used)."""
    repo = positional = None
    i = 0
    while i < len(args):
        a = args[i]
        if a.startswith("--repo="):
            repo = a[len("--repo="):]
        elif a in _PUSH_VALUE_OPTIONS:
            if a == "--repo" and i + 1 < len(args):
                repo = args[i + 1]
            i += 1
        elif not a.startswith("-") and ">" not in a and "<" not in a and positional is None:
            positional = a
        i += 1
    return positional if positional is not None else repo


# git's own inputs that move or rewrite a push's destination out of reach of the remote's configuration: a repository
# chosen by `--git-dir` or the environment (GIT_DIR, GIT_COMMON_DIR, GIT_CONFIG*, which can carry `url.*.insteadOf`), the
# location of the user's own configuration (HOME, XDG_CONFIG_HOME, USERPROFILE, HOMEDRIVE/HOMEPATH: a `.gitconfig`
# there can carry a `pushInsteadOf`, and the hook's git reads its own), a URL rewrite given with `-c`,
# and `--config-env`, whose value the hook's git reads never see. A push that carries one is refused outright.
_GIT_ENV_WORD = re.compile(r"^(?:\$?env:)?(?:GIT_(?:DIR|COMMON_DIR|CONFIG\w*)|HOME|XDG_CONFIG_HOME|USERPROFILE|HOMEDRIVE"
                           r"|HOMEPATH)(?:\+?=|$)", re.I)   # `X=`, `X+=` or the bare name
#: The same variables set through .NET from PowerShell (`[Environment]::SetEnvironmentVariable('HOME', …)`), which every
#: process the line starts afterwards inherits.
_SET_ENV_CALL = re.compile(r"SetEnvironmentVariable\(\s*['\"](?:GIT_|HOME|XDG_CONFIG_HOME|USERPROFILE)", re.I)  # HOME*
_URL_REWRITE = re.compile(r"^url\..*\.(?:push)?insteadof=", re.I)


def _redirected(call) -> bool:
    """Whether the push's git was pointed elsewhere by `--git-dir`, `--config-env`, a `-c url.*.insteadOf` /
    `pushInsteadOf`, or an environment variable set anywhere in the command line (`GIT_DIR=x git push`, `export HOME=x;
    git push`, `$env:GIT_DIR = 'x'; git push`). The hook's own environment is the push's too, and the git processes this
    hook starts inherit it, so what they read is what the push would read."""
    return (any(o.startswith(("--git-dir", "--config-env")) or _URL_REWRITE.match(o) for o in call.options)
            or any(_GIT_ENV_WORD.match(w) or _SET_ENV_CALL.search(w) for st in STEPS for w in st.words))


def _push_urls(call, cwd: pathlib.Path) -> list[str] | None:
    """The URLs a `git push` publishes to, as far as this hook resolves them: the first positional word, else `--repo`,
    else the current branch's `pushRemote`, `remote.pushDefault`, the branch's own remote, `origin`. A remote name is read
    to its push URLs by `git remote get-url --push --all` (`remote.<name>.pushurl` over `url`, `url.*.insteadOf` and
    `pushInsteadOf` applied); a URL or path is its own, and None (refused) when the repository configures a URL rewrite,
    which git would apply to it. The call's own `-c k=v` options reach git. Not resolved, and refused instead:
    `--git-dir` and the environment (`_redirected`). None when it cannot be determined."""
    config = tuple(o for prev, o in zip(("",) + call.options, call.options) if prev == "-c")
    repo = _push_repository(call.args)
    if repo is None:
        branch = (_git_out(cwd, "symbolic-ref", "--short", "-q", "HEAD", config=config) or [""])[0]
        keys = ([f"branch.{branch}.pushremote"] if branch else []) + ["remote.pushdefault"] \
            + ([f"branch.{branch}.remote"] if branch else [])
        repo = next((v[0] for k in keys if (v := _git_out(cwd, "config", "--get", k, config=config))), "origin")
    if re.search(r"[:/\\]", repo):
        if _git_out(cwd, "config", "--get-regexp", r"^url\..*\.(push)?insteadof$", config=config):
            return None
        return [repo]
    return _git_out(cwd, "remote", "get-url", "--push", "--all", repo, config=config)


def _push_destinations(call) -> list[bool] | None:
    """For each URL a push publishes to (`_push_urls`), whether it is THIS repository's origin; None when the push's
    destination cannot be determined (an unknown directory, a redirected git, a git that does not answer)."""
    if call.cwd is None or _redirected(call):
        return None
    urls = _push_urls(call, _HOOK_CWD / call.cwd)
    # this repository's own remote is asked only here, for a push: asked at import it cost every tool call a git
    # process (0.070 s became 0.725 s median, kb/Work PB5234)
    this_remote = _git_out(_ROOT_DIR, "remote", "get-url", "origin")
    if urls is None or this_remote is None:
        return None
    return [_repo_key(u) == _repo_key(this_remote[0]) for u in urls]


def _pushes_elsewhere(call) -> bool:
    """Whether a push publishes to a repository other than this one (or one this hook cannot determine)."""
    here = _push_destinations(call)
    return here is None or not all(here)




def _fail_closed(rules) -> None:
    """Run a push's rules (2b, 2c); any exception in them refuses the command. A crashed hook is not a
    refusal (Claude Code runs the command), so an ImportError in the scan's modules, an OSError starting a process or
    an undecodable line must never let a push through unchecked. The other rules keep the module's policy: anything
    unparseable passes."""
    try:
        rules()
    except SystemExit as e:
        if e.code == 2:   # block(): the rules' own refusal
            raise
        block(f"this `git push` could not be checked (a module it reads exited {e.code!r}), so it is refused unchecked "
              "(kb/Work PB6780).")
    except Exception as e:  # noqa: BLE001 — every failure of a push's rules is a refusal, never a pass
        block(f"this `git push` could not be checked ({type(e).__name__}: {str(e)[:200]}), so it is refused unchecked "
              "(kb/Work PB6780: an unchecked push could publish a per-copy licence stamp to a public repository).")


def _unit_push_rule() -> None:
    for call in GIT_CALLS:
        if call.subcommand == "push" and _pushes_elsewhere(call):
            block("a `git push` to another repository (or one whose remote this hook cannot read) is refused inside an "
                  "orchestrator unit. A unit pushes only its own work branch of THIS repository and lands it with "
                  "`python scripts/orchestrator/enqueue.py land <branch>`; a change to ANOTHER repository (the public "
                  "skills repo, a site) is never published by a unit: hand it off as an owed push and the attended "
                  "session or the owner publishes it (kb/Work/PB2044).")


if os.environ.get("COBOL_COORD_DIR"):
    _fail_closed(_unit_push_rule)
# 2c. a push to THIS repository that would publish a per-copy licence stamp. The repository is public, and the gate's
# tree check (verify_publishable.check_tree) runs after a checkpoint push, not before it: a branch that pushed OCR text
# carrying a purchaser's name and download date would stay served by its SHA even after a force-push (only a history
# rewrite and a GitHub Support purge remove it). So every push whose destination is this repository's origin
# (`_push_destinations`: any of its URLs) is scanned first, attended or in a unit: every file changed by a commit it
# would publish (its source refs, `_push_sources`, `--not --remotes=<remote>`), read whole at that commit, those
# commits' messages and the annotated tags it sends, through verify_publishable's tree matcher; the scan is
# git_pre_push.scan, the one git's own pre-push hook (`.githooks/pre-push`) runs for a push made any other way. The rule
# runs before any step of the command line, so a push to ANY repository that follows a step that could change what it
# publishes or where (anything but a location change or a literal `_PRINTS_ONLY` program, and any git call:
# `_writes_nothing`), or that takes its refspecs from xargs, is refused and pushed in its own command. A push whose
# destination cannot be determined from a directory that is this repository, or whose commits git cannot read, is
# refused: the rule fails closed, and a git that does not answer in time refuses the push from any directory (the
# watchdog; `git_pre_push.GitDidNotAnswer` inside the scan). A push elsewhere (another repository, a submodule) is not
# judged here. Git runs only for a push, as rule 2b's does.


def _push_sources(args: tuple[str, ...]) -> list[str] | None:
    """What a `git push` publishes, as revisions for `git log`: each refspec's source side (`+src:dst`; a `:dst`
    deletion publishes nothing), `--branches` for `--all`/`--branches`, `--all` for `--mirror`, `--tags` for `--tags`,
    and HEAD for a push that names no refspec; [] for `--delete`; None when the refspecs come from stdin."""
    positional, selectors, i = [], [], 0
    while i < len(args):
        a = args[i]
        if a in ("--delete", "-d"):
            return []
        if a == "--stdin":
            return None
        if a in ("--all", "--branches"):
            selectors.append("--branches")
        elif a == "--mirror":
            selectors.append("--all")
        elif a == "--tags":
            selectors.append("--tags")
        elif a == "--follow-tags":
            selectors.append("--follow-tags")
        elif a in _PUSH_VALUE_OPTIONS:
            i += 1
        elif not a.startswith("-") and ">" not in a and "<" not in a:
            positional.append(a)
        i += 1
    refspecs = positional[1:]   # the first positional word is the repository (`_push_repository`)
    sources = [s for r in refspecs if (s := r.lstrip("+").split(":", 1)[0])]
    # `--follow-tags` adds tags to what the refs publish; it selects no ref itself, so alone it still pushes HEAD
    return sources + selectors if refspecs or set(selectors) - {"--follow-tags"} else ["HEAD"] + selectors


def _tracking_remote(args: tuple[str, ...]) -> str | None:
    """The remote whose tracking refs hold what is already published: the remote the push names, `origin` for a push
    that names none, None (every remote's) for a push to a URL or path."""
    repo = _push_repository(args)
    if repo is None:
        return "origin"
    return None if re.search(r"[:/]", repo.replace(chr(92), "/")) else repo


#: The programs a push may follow on one command line besides a location change: each prints literal text or a listing,
#: and has no option that writes a file or sets a variable (`uniq a .git/config`, `sort -o`
#: and `printf -vHOME` write, so a list of "readers" is not a list of programs that cannot write). No git call is here:
#: `git -c core.fsmonitor=<cmd> status` runs a command, `git fetch . +wip:topic` moves a branch and `git log --output=f`
#: writes a file, so a push follows no git call on its line.
_PRINTS_ONLY = frozenset({"echo", "ls", "dir", "pwd", "true", "write-output", "write-host", "get-location", "gl",
                          "get-childitem", "gci"})
#: An output discarded (`2>&1`, `>/dev/null`, `*> $null`, `> nul`): no file is written. The target is the WHOLE word
#: (with `\b`, `>> $null.git/config` read as a discard, and bash expands the unset `$null`
#: to nothing, so it appended to `.git/config`; `> nul.cfg` wrote a file).
_DISCARDED = re.compile(r"[0-9&*]*>>?\s*(?:&[0-9]|/dev/null|\$null|nul)(?=\s|$)", re.I)
#: What makes a step's text more than literal words: a redirection (`>`, joined to its word or not: `'x'>>.git/config`),
#: an expansion or substitution (`$`, a backquote, cmd's `%`), each of which can write or set what git reads.
_ACTIVE = re.compile(r"[>$`%]")


def _writes_nothing(step) -> bool:
    """Whether a step that runs before a push on its line can change neither what the push publishes nor where: a location
    change, a `_PRINTS_ONLY` program, or a PowerShell literal piped into what follows (`'y' | …`), whose text holds no
    redirection to a file, expansion or substitution (`_ACTIVE`). Anything else (any git call, a script, `printf … >>
    .git/config`) runs before the push yet after this hook has judged it, so it fails closed."""
    if _ACTIVE.search(_DISCARDED.sub("", step.text)):
        return False
    if step.location is not None:
        return True
    words = step.words
    if shell_location.git_calls(step):
        return False
    if step.shell == shell_location.POWERSHELL and len(words) == 1 and step.text.strip()[:1] in ("'", '"'):
        return True
    return bool(words) and shell_location.program(words[0]) in _PRINTS_ONLY


def _push_follows_a_writer(_k: int) -> None:
    """Refuse the push at GIT_CALLS[_k] when an earlier step of the line, or an earlier git call in its own step, could
    change what it publishes or where: the hook judges every push before any step has run (`git remote
    set-url origin <this> && git push` was judged by the OLD url and passed)."""
    here = GIT_CALL_STEP[_k]
    writer = next((st for st in STEPS[:here] if not _writes_nothing(st)), None)
    mover = next((c for c, s in zip(GIT_CALLS[:_k], GIT_CALL_STEP[:_k]) if s == here), None)
    if writer is not None or mover is not None:
        what = ("`git " + (mover.subcommand or "") + "`") if mover is not None else "`" + writer.text.strip()[:80] + "`"
        block(f"this `git push` follows {what} on the same command line, and the push is judged when this hook runs, before "
              "any step of the line has run, so a step that commits, rewrites a remote or a configuration, or writes a file "
              "would change what it publishes, or where, after it was judged (kb/Work PB6136 review R1-1, PB6785). Run the "
              "push as its own command after the others have run (a location change, `echo` or `ls` may come before it).")


_STAMP_REMEDY = ("Remove it from the file (and from any commit message), rebuild the commits that carry it (`git commit "
                 "--amend`, or a new branch from origin/main with the clean change) so no unpushed commit holds it, and "
                 "push again. Never quote the matched text into a command, a note or a message.")


def _stamp_push_rule(_k: int, call) -> None:
    _push_follows_a_writer(_k)
    _here = _push_destinations(call)
    if _here is None:
        # Unknown is not "elsewhere": a push redirected by `--git-dir`, `GIT_DIR` or a URL rewrite, or one
        # whose git fails, may publish to this repository from any directory, and git's own pre-push hook does not run
        # for a `--git-dir` push from outside it. A directory that does not exist YET is refused too: the hook reads the
        # disk before any step of the line runs, so `git clone <this> d && cd d && git commit … && git push` (or a `cd ~/x`
        # after the line sets HOME) would push from a directory it judged absent. Refusing
        # costs nothing where the directory never appears, since git cannot push from it.
        block("this `git push`'s destination cannot be determined (a `--git-dir` or `GIT_DIR` redirect, a URL rewrite, "
              "a directory that does not exist yet when the line starts, or a git that cannot read the directory or "
              "its remote), so it may publish to this PUBLIC repository and cannot be scanned for a per-copy licence "
              "stamp (kb/Work PB6136, PB6780). Push a named remote (`git push origin <branch>`) as its own command, from "
              "the repository's own directory, with no redirect.")
    if not any(_here):
        return
    if any(call in shell_location.git_calls(st) and any(shell_location.program(w) == "xargs" for w in st.words)
           for st in STEPS):
        block("this `git push` to this repository takes its refspecs from `xargs`, which this hook cannot read, so what "
              "it publishes cannot be scanned for a per-copy licence stamp (kb/Work PB6136). Push named refspecs.")
    import git_pre_push  # noqa: E402  (THE push-time stamp scan; imported only for a push)
    _sources = _push_sources(call.args)
    _findings = (None if _sources is None
                 else git_pre_push.scan(_HOOK_CWD / call.cwd, _sources, _tracking_remote(call.args)))
    if _findings is None:
        block("this `git push` publishes to this repository, but the commits it would send cannot be read (git did not "
              "answer, or the refspecs come from stdin), so they cannot be scanned for a per-copy licence stamp "
              "(kb/Work PB6136; the repository is public). Push named refspecs from a directory git can read.")
    if _findings:
        block("this `git push` would publish a per-copy licence stamp (a purchaser's name, an order number or a "
              "download date) to a PUBLIC repository, and GitHub serves a pushed commit by its SHA even after a "
              "force-push (kb/Work PB6136, PB4814): " + "; ".join(_findings[:10])
              + (f"; and {len(_findings) - 10} more" if len(_findings) > 10 else "") + ". " + _STAMP_REMEDY)


for _k, call in enumerate(GIT_CALLS):
    if call.subcommand == "push":
        _fail_closed(lambda: _stamp_push_rule(_k, call))

# 3. a run of two or more backslashes, not ending at a double quote, inside a Bash heredoc body
# (kb/Work PB5234): the Bash tool hands bash `eval '<command>'` with every such run
# halved (`\\n` arrives as `\n`, four backslashes as two), AFTER this hook has read the command; a single
# backslash (`\n`, `\d`, `C:\Users`), a run that ends at `"`, the Write tool and the PowerShell tool all arrive
# byte-exact, and bash runs a heredoc exactly as POSIX specifies. This rule does not refuse ANY backslash
# escape in a body, since most arrive intact. The bodies are the
# ones the model cut out at their delimiter lines, never the text after the first `<<`.
_HALVED_RUN = re.compile(r'(?<!\\)\\{2,}(?![\\"])')
if data.get("tool_name") != "PowerShell" and any(_HALVED_RUN.search(body) for st in STEPS for body in st.heredocs):
    block("this heredoc body holds a run of two or more backslashes, and the Bash tool halves such a run before bash "
          "runs it (kb/Work PB5234: `\\\\n` arrives as `\\n`; a single backslash and a run that ends at a "
          "double quote arrive intact). Write the file with the Write tool (into your own scratch directory, "
          "MANDATORY-PRACTICES P16) and run it, or use the PowerShell tool, which is byte-exact.")

# 4. a build, a test run or a suite runner outside `pipeline run` (DESIGN-pipeline.md section 5.6, the one budget): only
# the governor's `run` class bounds them on the shared host, so a tool call starts none directly. `run_rule.refused` is the
# one statement of what is refused; a command `pipeline run` runs after `--` is its argument, never a step, and the
# pipeline command holds it to the same rule. A `dotnet test` with a property-less filter term is refused here as any
# `dotnet test` is; `pipeline run --cases` refuses such a term itself (`run_rule.bare_filter_terms`).
for st in STEPS:
    if (_started := run_rule.refused(st.words)) is not None:
        block(f"`{_started}` builds, tests or runs a suite, and on this shared host every such run goes through the "
              f"governor (DESIGN-pipeline.md section 5.6): `python {run_rule.PIPELINE_CLI} run --cases <target>[:<filter>] "
              f"…` for test cases (`--cases selftest:<path>` for a self-test), `python {run_rule.PIPELINE_CLI} run --build "
              "-- <command>` for a reproduction on a built compiler, `--repeat N` for a stress run. It runs BelowNormal "
              "in a job with the host's CPU cap, in the run pool's slot.")

# 5. WSL lifecycle commands (owner rule): `wsl --terminate/--shutdown/--update/--export/--import/--unregister/--install`
# can end the owner's open session, race a procedure they run by hand, or burn tens of GB of disk, so NO agent or unattended
# unit runs them; the owner does. Reads and commands INSIDE a distro (`wsl -d Ubuntu -e ...`) stay allowed. Only a segment
# whose command IS wsl is checked, so a commit message or a grep pattern that mentions the flags passes.
WSL_LIFECYCLE = re.compile(r"^(?:\w+=\S*\s+)*(?:&\s+)?(?:\S*[\\/])?wsl(?:\.exe)?\s+(?:[^|;&]*\s)?"
                           r"(?:--terminate|-t|--shutdown|--update|--export|--import|--unregister|--install)\b")
for _st in STEPS:   # every simple command, a `-c` payload's and a pipeline's later sides too
    if WSL_LIFECYCLE.match(_st.text):
        block("WSL lifecycle commands (`--terminate`, `--shutdown`, `--update`, `--export`, `--import`, `--unregister`, "
              "`--install`) are the OWNER's to run (owner 2026-10-04: they can end an open session or burn disk). Give the "
              "owner the exact command and wait; commands inside a distro (`wsl -d Ubuntu -e ...`) are fine.")

# 6. a location change inside a BACKGROUNDED and-or list that another command follows (MANDATORY-PRACTICES P14(b)).
# A single `&` ends an and-or list and runs THE WHOLE LIST in a background subshell (bash) or job
# (PowerShell 7), so a `cd` joined to it by `&&`/`||` moves only that subshell: `cd X && a & b &` runs `a` under X and
# `b` in the caller's directory. An audit written that way can report a false OK. A
# `cd` in its OWN list (`cd X; a & b`) moves the calling shell and stays allowed, as do `cd X && a` and `cd X && a &`
# with nothing after the `&`. The list structure is the shared parser's (`shell_location.steps`): it
# knows quotes, escapes, comments, heredocs, redirections and PowerShell's call operator, and it marks the first step
# after such a list with the list's location changes (`Step.stranded`).
for _after in STEPS:
    if _after.stranded:
        _moves = " ".join(t or "(home)" for t in _after.stranded)
        block(f"a location change to `{_moves[:60]}` sits in an and-or list that a single `&` sends to the background, "
              f"and `{_after.text[:50]}` follows the `&`: the backgrounded list ends there, so the location change "
              "binds only that background subshell and every command after the `&` runs in the CALLER's directory "
              "(2026-10-11: a landing audit written this way reported a false OK). Use absolute paths or `git -C <dir>` "
              "instead of `cd` (MANDATORY-PRACTICES P14(b), kb/Work PB3095); independent commands go as parallel tool "
              "calls in one turn.")

# 7. a RECURSIVE DELETE whose target the shell EXPANDS at run time (MANDATORY-PRACTICES
# P17): `rd=$R/$id; rm -rf "$rd"` is `rm -rf /` when a variable in it is empty, and the harness warns the
# owner for every one. A target is judged by the shared model's `Step.expands` (`_scan`): a `$`
# inside single quotes is literal, and a variable in ANOTHER command of the line is no target of this one. Each shell's
# recursive delete: Bash `rm` with a recursive flag in any spelling (`-r`, `-R`, `-rf`, `-fr`, `--recursive`, before a
# `--`), cmd.exe `rmdir|rd /s`, PowerShell `Remove-Item` and its aliases with `-Recurse` (any prefix of it). NOT refused:
# a literal target, and a delete that is not recursive (`rm "$f"`, one file). The command word is the step's first, past
# assignments and the leaders that run the rest of the words as the command (`sudo`, a `do` of a loop, `&`); a delete
# whose target arrives through a pipe (`xargs rm -rf`, `find … -exec rm -rf {}`, `… | Remove-Item -Recurse`) names no
# target in the line, and a recursive flag that is itself a variable (`rm $opts "$d"`) cannot be told: neither is judged.
_LEADERS = {"sudo", "doas", "command", "builtin", "exec", "nohup", "time", "&", "!",
            "if", "then", "else", "elif", "while", "until", "do"}
_BASH_RECURSIVE = re.compile(r"^(?:-[A-Za-z]*[rR][A-Za-z]*|--recursive)$")
_PS_DELETE = {"remove-item", "rm", "ri", "del", "rd", "rmdir", "erase"}
_PS_RECURSE = re.compile(r"^-r(?:e(?:c(?:u(?:r(?:s(?:e)?)?)?)?)?)?(?::\S*)?$", re.I)
_PS_PATH = re.compile(r"^-(?:path|literalpath|lp|pspath)(?::(.*))?$", re.I)
_PS_VALUED = {"-filter", "-include", "-exclude", "-credential", "-stream"}   # their value is no target


def _command_word(words: tuple[str, ...]) -> int | None:
    """The index of the step's command word: past `NAME=value` assignments and the leaders (`_LEADERS`)."""
    for k, w in enumerate(words):
        if w.lower() not in _LEADERS and not re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", w):
            return k
    return None


def _recursive_delete_targets(st, shell: str) -> list[int]:
    """The word indexes of the targets of the step's recursive delete; [] when the step is none."""
    w = st.words
    k = _command_word(w)
    if k is None:
        return []
    name, rest = shell_location.program(w[k]), range(k + 1, len(w))
    if shell == shell_location.BASH and name == "rm":
        recursive, targets, operands = False, [], False
        for i in rest:
            if not operands and w[i] == "--":
                operands = True
            elif not operands and w[i].startswith("-") and w[i] != "-":
                recursive = recursive or bool(_BASH_RECURSIVE.match(w[i]))
            else:
                targets.append(i)
        return targets if recursive else []
    if shell == shell_location.CMD and name in ("rmdir", "rd"):
        return [i for i in rest if not w[i].startswith("/")] if any(w[i].lower().startswith("/s") for i in rest) else []
    if shell == shell_location.POWERSHELL and name in _PS_DELETE:
        recursive, targets, i = False, [], k + 1
        while i < len(w):
            a = w[i]
            if (m := _PS_PATH.match(a)) is not None:
                if m.group(1) is None:
                    targets.append(i + 1)
                    i += 1
                else:
                    targets.append(i)
            elif _PS_RECURSE.match(a):
                recursive = recursive or not a.lower().endswith(":$false")
            elif a.lower() in _PS_VALUED:
                i += 1
            elif not a.startswith("-"):
                targets.append(i)
            i += 1
        return [t for t in targets if t < len(w)] if recursive else []
    return []


for _st in STEPS:   # every simple command, in the shell that runs it (`Step.shell`: a `cmd /c` payload is cmd.exe's)
    _hit = [_st.words[i] for i in _recursive_delete_targets(_st, _st.shell) if _st.expands[i]]
    if _hit:
        block(f"a recursive delete of `{_hit[0][:60]}`, a path the shell expands at run time (`{_st.text[:60]}`): "
              "when a variable in it is empty the target is the filesystem root, and the owner is warned for every "
              "one (owner 2026-11-15, kb/Work PB5764, MANDATORY-PRACTICES P17). Run a probe program through "
              "`python scripts/orchestrator/run_probe.py --root <your scratch directory, written literally> ...`, "
              "which gives each run a NEW directory, so nothing needs deleting; a file that must go is removed by "
              "its one literal path.")

# 8. a KILL BY PROCESS NAME (MANDATORY-PRACTICES P18): a name matches EVERY process of that image on the host, other
# agents' included. `Get-Process dotnet-stack,cobol | Stop-Process -Force`, run by one implementer to clean up its own
# sampling, kills the cobol.exe compiles of another agent's gate (exit 4294967295, empty streams), which that gate reads
# as failed cases. A by-name kill has two halves, and the rule judges the WHOLE command line, not a pipe's two
# neighbours (a `Where-Object` stage between them, `-Id (Get-Process cobol).Id`, `ForEach-Object { $_.Kill() }`, `kill
# $(pgrep cobol)` and `pgrep cobol | xargs kill` each passes a rule that reads only `Get-Process | Stop-Process`): a
# step that ENUMERATES processes by name or all of them
# (`_enumerates`: Get-Process / gps / PowerShell's ps without -Id, Bash ps without -p, pgrep, pidof, tasklist and wmic or
# a Win32_Process query not filtered to one ProcessId, .NET's GetProcesses / GetProcessesByName) and a step that KILLS
# (`_kills`: Stop-Process / spps / kill, taskkill, pkill, killall, a kill run by xargs / find -exec / timeout, a `.Kill()` or
# `.Terminate()` call, Invoke-CimMethod / Invoke-WmiMethod Terminate, Remove-CimInstance / Remove-WmiObject, wmic's
# delete or call terminate) in one command line, in any order, pipe, substitution, loop or script block, is refused; so
# is a step that is both at once (`_kills_by_name`: Stop-Process -Name, taskkill /IM or an image /FI, pkill, killall).
# Allowed: a kill of a pid the agent started, with no enumeration in the line (`$p = Start-Process … -PassThru; Stop-Process
# -Id $p.Id`, `$p.Kill()`, Bash `kill $pid`, `taskkill /PID n`), and every listing that kills nothing. A line that lists
# by name AND kills its own pid is refused too: list in one call, kill in the next.
_PS_STOP = {"stop-process", "spps", "kill"}
_KILLERS = {"stop-process", "spps", "kill", "taskkill", "tskill", "pkill", "killall", "pskill"}
_RUNS_A_COMMAND = {"xargs", "parallel", "find", "timeout", "nice", "nohup", "env", "watch"}  # a later word is the command
_PS_GET_PROCESS = {"get-process", "gps"}
_PS_BY_NAME = re.compile(r"^-(?:n(?:a(?:m(?:e)?)?)?|processname)(?::.*)?$", re.I)
_PS_BY_ID = re.compile(r"^-(?:id|pid|inputobject|i(?:n(?:p(?:u(?:t(?:o(?:b(?:j(?:e(?:c(?:t)?)?)?)?)?)?)?)?)?)?)(?::.*)?$", re.I)
_KILL_METHOD = re.compile(r"\.(?:kill|terminate)\s*\(", re.I)
_DOTNET_ENUM = re.compile(r"::getprocesses(?:byname)?\s*\(", re.I)
_CIM_GET = {"get-ciminstance", "gcim", "get-wmiobject", "gwmi"}
_CIM_INVOKE = {"invoke-cimmethod", "invoke-wmimethod", "icim", "iwmi"}      # a kill with `Terminate`
_CIM_REMOVE = {"remove-ciminstance", "remove-wmiobject", "rcim", "rwmi"}  # removing a Win32_Process ends it
_ONE_PID = re.compile(r"\b(?:processid|handle)\s*=", re.I)
_NAME_FILTER = re.compile(r"\b(?:name|caption|commandline|executablepath)\s*(?:=|like\b|-eq\b|-like\b|-match\b)", re.I)


def _image_filter(args) -> bool:
    """Whether tasklist / taskkill args select by image (`/IM x`, or a `/FI` filter that is not `PID …`)."""
    for i, a in enumerate(args):
        flag = a.lower().lstrip("/-")
        if flag == "im":
            return True
        if flag == "fi" and i + 1 < len(args) and not args[i + 1].strip().lower().startswith("pid"):
            return True
    return False


def _enumerates(st) -> bool:
    """Whether the step lists processes by name or all of them: what a by-name kill reads its targets from."""
    w = st.words
    k = _command_word(w)
    if any(_DOTNET_ENUM.search(x) for x in w):
        return True
    for j, x in enumerate(w):                              # anywhere in the step: `foreach ($p in Get-Process cobol)`
        if st.shell == shell_location.POWERSHELL and (shell_location.program(x) in _PS_GET_PROCESS
                                                       or (j == k and x.lower() == "ps")):
            return not any(_PS_BY_ID.match(a) for a in w[j + 1:])
    if k is None:
        return False
    name, args = shell_location.program(w[k]), w[k + 1:]
    if st.shell == shell_location.BASH and name == "ps":
        return not any(a in ("-p", "--pid", "-q", "--quick-pid") or re.match(r"^(?:-p\d|--pid=)", a) for a in args)
    if name in ("pgrep", "pidof"):
        return True
    if name == "tasklist":
        return not any(a.lower().lstrip("/-") == "fi" for a in args) or _image_filter(args)
    text = " ".join(args)
    if name == "wmic" and any(a.lower() == "process" for a in args) or (
            name in _CIM_GET and re.search(r"win32_process\b", text, re.I)):
        return not _ONE_PID.search(text) or bool(_NAME_FILTER.search(text))
    return False


def _kills(st) -> bool:
    """Whether the step stops a process, by whatever it was handed."""
    w = st.words
    if any(_KILL_METHOD.search(x) for x in w):
        return True
    k = _command_word(w)
    if k is None:
        return False
    name, args = shell_location.program(w[k]), w[k + 1:]
    if name in _KILLERS or name in _CIM_REMOVE or name in _CIM_INVOKE and any(a.lower() == "terminate" for a in args):
        return True
    if name in _RUNS_A_COMMAND and any(shell_location.program(a) in _KILLERS for a in args):
        return True
    return name == "wmic" and any(a.lower() == "delete" or a.lower() == "terminate" for a in args)


def _kills_by_name(st) -> bool:
    """Whether the one step is both halves: a kill whose own arguments name the image."""
    w = st.words
    k = _command_word(w)
    if k is None:
        return False
    name, args = shell_location.program(w[k]), w[k + 1:]
    if name == "taskkill":
        return _image_filter(args)
    if st.shell == shell_location.BASH and name in ("pkill", "killall"):
        return True
    return st.shell == shell_location.POWERSHELL and name in _PS_STOP and any(_PS_BY_NAME.match(a) for a in args)


_ENUMERATION = next((st for st in STEPS if _enumerates(st)), None)
_KILL = next((st for st in STEPS if _kills(st)), None)
_BY_NAME = next((st for st in STEPS if _kills_by_name(st)), None)
if _BY_NAME is not None or (_ENUMERATION is not None and _KILL is not None):
    _what = (f"`{_BY_NAME.text[:60]}`" if _BY_NAME is not None
             else f"`{_KILL.text[:50]}` stops what `{_ENUMERATION.text[:50]}` lists")
    block(f"a kill by process NAME ({_what}): a name matches every process of that image on the host, including "
          "other agents' gates and builds (kb/Work PB6034: a `Get-Process cobol | Stop-Process` killed another gate's "
          "compiles, MANDATORY-PRACTICES P18). A command line that lists processes by name (Get-Process, ps, pgrep, "
          "pidof, tasklist, wmic, Win32_Process) and kills (Stop-Process, .Kill(), kill, taskkill, xargs kill, "
          "Terminate) is refused in any order or pipe. Stop only what you started, by its pid: keep the object "
          "`Start-Process -PassThru` returns and run `Stop-Process -Id $p.Id` (Bash: `kill $pid`); list in one call "
          "and kill in another if you must look first.")

# 9. a .NET FILE CALL WITH A RELATIVE PATH AFTER A POWERSHELL LOCATION CHANGE. `cd`/`Set-Location`/`Push-Location`
# move PowerShell's location (`$PWD`) and never the process's current directory, which every .NET API that takes a path
# resolves a relative path against: it stays where the tool started, the main checkout. So
# `cd <worktree>; [IO.File]::WriteAllText('tests/x.cs', …)` reads and writes the MAIN CHECKOUT's file: an edit meant
# for a worktree lands in the main checkout, where it blocks every planner that reads a clean tree. The calls judged
# (`_dotnet_path_calls`): a static call on a path-taking .NET type (`[IO.File]`, `[IO.Directory]`, `[IO.FileInfo]`,
# `[IO.StreamWriter]`, `[IO.Path]::GetFullPath`, `[Xml.Linq.XDocument]::Load`, `[Xml.XmlWriter]::Create`,
# `[IO.Compression.ZipFile]`, `[Reflection.Assembly]::LoadFrom` and kin), the same file types built by `New-Object` or
# by a cast (`[IO.FileInfo]'x'`, `'x' -as [IO.FileInfo]`), and the instance methods `.Save(…)`, `.Load(…)` (an `[xml]`
# document), `.MoveTo(…)`, `.CopyTo(…)` (a FileInfo) and `.Replace(dest, backup)` on a receiver that is visibly a file
# item (a string's `.Replace` is spelled the same). EVERY path argument
# is judged, each of a two-path method (`Copy`, `Move`, `Replace`, `ExtractToDirectory`): an absolute literal (`'E:/…'`,
# `"C:\…"`, `\\server`, `/…`), a path built from the location (`$PWD`, `"$PWD/x"`, `(Get-Location)`, `(Resolve-Path …)`,
# `(Convert-Path …)`, `(Join-Path …)`, `$ExecutionContext…`) or an item's `.FullName` passes (an item built from a
# relative path, by `::new`, `New-Object` or a cast, is itself judged where it is built); a relative literal or another
# variable is refused, because the hook cannot know what the variable holds. A step that sets the process directory itself
# (`[Environment]::CurrentDirectory = …`, `[IO.Directory]::SetCurrentDirectory(…)`) clears the calls after it until the
# next location change, and a call in a step whose location did not move passes.
_IO_TYPES = r"(?:System\.)?IO\.(?:File|Directory|FileInfo|DirectoryInfo|StreamWriter|StreamReader|FileStream)"
_STATIC_PATH_CALL = re.compile(
    r"\[\s*(" + _IO_TYPES + r"|(?:System\.)?IO\.Path|(?:System\.)?IO\.Compression\.ZipFile|"
    r"(?:System\.)?Xml\.Linq\.X(?:Document|Element)|(?:System\.)?Xml\.Xml(?:Reader|Writer)|"
    r"(?:System\.)?Reflection\.Assembly)\s*\]\s*::\s*(\w+)\s*\(", re.I)
_NEW_OBJECT_PATH = re.compile(r"\bNew-Object\s+(?:-TypeName\s+)?" + _IO_TYPES + r"\b\s*(?:-ArgumentList\s+|-Args\s+)?",
                              re.I)
_INSTANCE_PATH_CALL = re.compile(r"(?<!:)\.(?:Save|Load|MoveTo|CopyTo)\s*\(", re.I)
#: `.Replace(` after a variable or a closing parenthesis: judged only when that receiver is visibly a file item.
_REPLACE_CALL = re.compile(r"(\$[\w:]+|\))\s*\.Replace\s*\(", re.I)
_FILE_ITEM = (r"(?:\b(?:Get-Item|gi|Get-ChildItem|gci|ls|dir)\b|\[\s*(?:System\.)?IO\.(?:File|Directory)Info\s*\]|"
              r"\bNew-Object\s+(?:-TypeName\s+)?(?:System\.)?IO\.(?:File|Directory)Info\b)")
_FILE_ITEM_RE = re.compile(_FILE_ITEM, re.I)
_INFO_TYPE = r"\[\s*(?:System\.)?IO\.(?:File|Directory)Info\s*\]"
#: A cast that builds a file item from its operand: `[IO.FileInfo]'x'`, `[IO.FileInfo]$p`, `[IO.FileInfo](…)`.
_CAST_PATH = re.compile(_INFO_TYPE + r"(?!\s*::)\s*(?=['\"$(])", re.I)
#: The same by `-as`: `'x' -as [IO.FileInfo]`.
_AS_PATH = re.compile(r"""('[^']*'|"[^"]*"|\$[\w:]+)\s+-as\s+""" + _INFO_TYPE, re.I)
#: The path arguments (by position) of the methods whose paths are not just the first argument.
_PATH_ARGS = {"copy": (0, 1), "move": (0, 1), "replace": (0, 1, 2), "extracttodirectory": (0, 1),
              "createfromdirectory": (0, 1), "getcurrentdirectory": (), "getlogicaldrives": ()}
#: The static calls this rule judges on a type that is not one of the file types (`_IO_TYPES`); its other calls take no path.
_PATH_METHODS_OF = {"path": {"getfullpath"}, "zipfile": {"extracttodirectory", "createfromdirectory", "open", "openread"},
                    "xdocument": {"load"}, "xelement": {"load"}, "xmlreader": {"create"}, "xmlwriter": {"create"},
                    "assembly": {"loadfrom", "loadfile", "unsafeloadfrom"}}
_SETS_PROCESS_DIR = re.compile(r"\[\s*(?:System\.)?Environment\s*\]\s*::\s*CurrentDirectory\s*=|"
                               r"\[\s*(?:System\.)?IO\.Directory\s*\]\s*::\s*SetCurrentDirectory\s*\(", re.I)
_ANCHORED_PATH = re.compile(
    r"""^\s*["']?(?:[A-Za-z]:[\\/]|\\\\|/)"""                                      # an absolute literal
    r"""|^\s*\(?\s*"?\s*(?:\$PWD\b|\$\{PWD\}|\$\(\s*\$PWD\b|\$\(\s*Get-Location\b|\$ExecutionContext\b"""
    r"""|\(?\s*(?:Resolve-Path|Convert-Path|Join-Path|Get-Location)\b)"""         # built from the location
    r"""|^\s*\(?\s*(?:\$[\w:]+|\(.*\))\.FullName\b""", re.I)                        # an item's absolute name


def _quoted_spans(text: str) -> list[tuple[int, int]]:
    """The spans of PowerShell's string literals in `text` ('…' with '' as a quote, "…" with ` as escape). A `$( )` in a
    double-quoted string is code, but the shared parser walks it as a step of its own, which this rule judges there."""
    spans, k = [], 0
    while k < len(text):
        q = text[k]
        if q not in "'\"":
            k += 1
            continue
        j = k + 1
        while j < len(text):
            if q == '"' and text[j] == "`":
                j += 2
                continue
            if text[j] == q:
                if j + 1 < len(text) and text[j + 1] == q:
                    j += 2
                    continue
                break
            j += 1
        spans.append((k, j))
        k = j + 1
    return spans


def _arguments(text: str, k: int, closer: str | None) -> list[str]:
    """The comma-separated arguments of `text` from `k` up to the `closer` that ends them at depth 0 (`)` for a call's
    list; None for a `New-Object` argument list, which runs to the step's end), quotes and nested brackets respected."""
    args, cur, depth, j = [], [], 0, k
    spans = {a: b for a, b in _quoted_spans(text) if a >= k}
    while j < len(text):
        c = text[j]
        if j in spans:
            cur.append(text[j:spans[j] + 1])
            j = spans[j] + 1
            continue
        if c in "([{":
            depth += 1
        elif c in ")]}":
            if depth == 0:
                if c == closer:
                    break
            else:
                depth -= 1
        elif c == "," and depth == 0:
            args.append("".join(cur))
            cur = []
            j += 1
            continue
        cur.append(c)
        j += 1
    args.append("".join(cur))
    return [a.strip() for a in args]


def _operand(text: str, k: int) -> str:
    """The operand that starts at `text[k]`: a quoted string, a parenthesized expression, or a variable with its members."""
    spans = dict(_quoted_spans(text))
    if k in spans:
        return text[k:spans[k] + 1]
    if text[k] == "(":
        depth, j = 0, k
        while j < len(text):
            if j in spans:
                j = spans[j] + 1
                continue
            depth += {"(": 1, ")": -1}.get(text[j], 0)
            if depth == 0:
                return text[k:j + 1]
            j += 1
        return text[k:]
    return re.match(r"\$[\w:{}]*(?:\.\w+)*", text[k:]).group(0)


def _file_item_receiver(text: str, m: re.Match) -> bool:
    """Whether the receiver of the `.Replace(` at `m` is visibly a file item: a parenthesized expression that builds one
    (`(Get-Item …)`), `$_`/`$PSItem` in a command that lists files, or a variable the command assigns one to."""
    receiver = m.group(1)
    if receiver == ")":
        spans = _quoted_spans(text)
        depth, j = 0, m.start(1)
        while j >= 0:
            if not any(a <= j <= b for a, b in spans):
                depth += {")": 1, "(": -1}.get(text[j], 0)
                if depth == 0:
                    return bool(_FILE_ITEM_RE.search(text[j:m.start(1) + 1]))
            j -= 1
        return False
    if receiver.lower() in ("$_", "$psitem"):
        return bool(_FILE_ITEM_RE.search(cmd))
    return bool(re.search(re.escape(receiver) + r"\s*=\s*\(?\s*" + _FILE_ITEM, cmd, re.I))


def _dotnet_path_calls(text: str):
    """Each .NET call in `text` that takes a path, as (the call as written, its path arguments). A call written inside a
    string literal is text, not a call."""
    quoted = _quoted_spans(text)
    found = []
    for m in _STATIC_PATH_CALL.finditer(text):
        cls, method = m.group(1).rsplit(".", 1)[-1].lower(), m.group(2).lower()
        if cls in _PATH_METHODS_OF and method not in _PATH_METHODS_OF[cls]:
            continue
        args = _arguments(text, m.end(), ")")
        if cls == "path" and len(args) > 1:
            found.append((m, args[1:2]))                     # GetFullPath(path, basePath): the base decides
        else:
            found.append((m, [args[i] for i in _PATH_ARGS.get(method, (0,)) if i < len(args)]))
    for m in _NEW_OBJECT_PATH.finditer(text):
        args = _arguments(text, m.end(), None)
        found.append((m, [re.sub(r"^@?\(\s*", "", args[0])]))
    for m in _INSTANCE_PATH_CALL.finditer(text):
        args = _arguments(text, m.end(), ")")
        if not re.fullmatch(r"\d+", args[0]):               # `String.CopyTo(0, chars, 0, n)` copies characters
            found.append((m, args[:1]))
    for m in _REPLACE_CALL.finditer(text):
        if _file_item_receiver(text, m):
            found.append((m, _arguments(text, m.end(), ")")[:2]))
    for m in _CAST_PATH.finditer(text):
        found.append((m, [_operand(text, m.end())]))
    for m in _AS_PATH.finditer(text):
        found.append((m, [m.group(1)]))
    for m, paths in sorted(found, key=lambda f: f[0].start()):
        if not any(a <= m.end() - 1 <= b for a, b in quoted):     # the call's own end: an `-as` starts at its operand
            yield m.group(0), paths


def _relative_dotnet_call(text: str) -> str | None:
    """The first .NET call in `text` with a path argument that is not anchored, as written; None when every one is."""
    for call, paths in _dotnet_path_calls(text):
        if any(p and not _ANCHORED_PATH.match(p) for p in paths):
            return call
    return None


_process_dir_set = False
for _st in STEPS:
    if _st.shell != shell_location.POWERSHELL:
        continue
    if _st.location is not None:
        _process_dir_set = False         # a location change: the process directory set before it is not this location
        continue
    if _SETS_PROCESS_DIR.search(_st.text):
        _process_dir_set = True
        continue
    if _process_dir_set or _st.cwd == ".":
        continue
    if (_call := _relative_dotnet_call(_st.text)) is not None:
        block(f"`{_call[:70]}` follows a PowerShell location change (to `{_st.cwd or 'a directory the line does not fix'}`), "
              "but .NET resolves a relative path against the PROCESS directory, which `cd`/`Set-Location` never move: "
              "the call reads or writes the file of the directory the tool started in, the main checkout "
              "(kb/Work PB7070: a worktree edit written this way landed in the main checkout). Use the Edit or Write tool, "
              "or an absolute path for EVERY path argument (`(Join-Path $PWD 'x')`, `\"$PWD/x\"`, `(Resolve-Path x).Path`, "
              "`$item.FullName`, `'E:/…'`), or `Get-Content`/"
              "`Set-Content`, which resolve against the PowerShell location.")

sys.exit(0)
