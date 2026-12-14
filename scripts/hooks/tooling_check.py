#!/usr/bin/env python3
"""The R49 tooling readiness check, run by session_start.py at EVERY session start (and runnable by hand).

The rule: "It should not require manual intervention to use these. If my explicit permission for something is
required, automatic use of such a feature should trigger a query to me, not silently failure to use it."

So each adopted capability is CHECKED here, never assumed, and every line is one of:
  OK        present and in use
  REPAIRED  was missing and needs no permission, so this check fixed it (e.g. started the telemetry sink)
  ASK-OWNER needs the owner's permission or an owner-only action — the session MUST ask (AskUserQuestion), not skip it
  N/A       does not apply in this environment (e.g. a cloud session has no local telemetry sink)

    python scripts/hooks/tooling_check.py      # prints the block
"""
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys

REPO = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "scripts" / "orchestrator"))
import account  # noqa: E402  (the one resolver of Claude's config dir)
import coord  # noqa: E402
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

HOME = pathlib.Path.home()
CONFIG = account.config_dir()   # THIS session's account: its user settings, skills and plugins live here
CLOUD = os.environ.get("CLAUDE_CODE_REMOTE") == "true"
ROLES = ["cobol-implementer", "cobol-finisher", "cobol-refuter", "cobol-adjudicator", "cobol-clerk", "cobol-locator",
         "cobol-reviewer"]


#: Where Claude Code reads a definition from a markdown file's YAML frontmatter, and what each must name itself: an agent
#: role's `name` is its file stem, a skill's is its directory. A frontmatter that does not parse is never loaded, and
#: nothing says so: `Agent(subagent_type: "cobol-finisher")` answered "Agent type 'cobol-finisher' not found" while this
#: check printed OK, because it asked only whether the file EXISTED.
FRONTMATTER_KINDS = (("agents", "agents/*.md", lambda p: p.stem),
                     ("skills", "skills/*/SKILL.md", lambda p: p.parent.name),
                     ("commands", "commands/*.md", None))   # a command's frontmatter is optional and names nothing
FRONTMATTER = re.compile(r"\A---\r?\n(.*?)\r?\n---[ \t]*(?:\r?\n|\Z)", re.S)


def frontmatter_problems(path: pathlib.Path, want_name: str | None) -> list[str]:
    """Why Claude Code would not load this definition file: its frontmatter must parse as YAML into a mapping with a
    non-empty `description` (and, when `want_name` is given, a `name` equal to it). [] when it loads. PyYAML is the
    parser, the YAML authority this repository has (a hand-rolled subset would accept exactly the plain scalar holding
    `: ` that broke the finisher role)."""
    import yaml   # imported here so a host without PyYAML still prints every other TOOLING line (check() reports it)
    text = path.read_text(encoding="utf-8")
    m = FRONTMATTER.match(text)
    if not m:
        return ["no `---` frontmatter block at the top of the file"] if want_name else []
    try:
        data = yaml.safe_load(m.group(1))
    except yaml.YAMLError as exc:
        mark = getattr(exc, "problem_mark", None)
        where = f" (frontmatter line {mark.line + 1})" if mark else ""
        return [f"frontmatter is not valid YAML{where}: {getattr(exc, 'problem', None) or exc} — quote the value or "
                "use a block scalar (`: ` inside a plain scalar starts a mapping)"]
    if not isinstance(data, dict):
        return [f"frontmatter is a {type(data).__name__}, not a mapping"]
    problems = []
    if want_name is not None and data.get("name") != want_name:
        problems.append(f"name is {data.get('name')!r}, not {want_name!r}")
    if not isinstance(data.get("description"), str) or not data["description"].strip():
        problems.append("no non-empty description")
    return problems


def definition_problems(claude_dir: pathlib.Path, roles: list[str]) -> list[str]:
    """Every agent role, skill and command definition under `claude_dir` that Claude Code would not load, plus every
    required role whose file is missing; [] when all load."""
    try:
        import yaml  # noqa: F401
    except ImportError:
        return ["PyYAML is not installed, so no definition can be proved to load (`python -m pip install pyyaml`)"]
    out = [f"agents/{r}.md is missing" for r in roles if not (claude_dir / "agents" / f"{r}.md").exists()]
    for _, pattern, name_of in FRONTMATTER_KINDS:
        for path in sorted(claude_dir.glob(pattern)):
            rel = path.relative_to(claude_dir).as_posix()
            out += [f"{rel}: {p}" for p in frontmatter_problems(path, name_of(path) if name_of else None)]
    return out


def load(p):
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except Exception:  # noqa: BLE001
        return {}


# The permission mode the owner decided for sessions in this repository (an owner decision): scripts/start-session.ps1
# starts every session with --dangerously-skip-permissions, which Claude Code records as `bypassPermissions`. A session
# started any other way runs in its account's `permissions.defaultMode` (account 2's is "auto"), where the classifier
# can refuse `enqueue.py land`. The self-test holds start-session.ps1 to the flag this constant stands for.
OWNER_PERMISSION_MODE = "bypassPermissions"
START_SESSION = REPO / "scripts" / "start-session.ps1"


def session_permission_mode(payload: dict | None) -> tuple[str | None, str]:
    """(the session's permission mode, where it was read), measured, never assumed: the hook payload's `permission_mode`
    when Claude Code sends one, else the last mode the session's transcript recorded (a `permission-mode` record, and a
    `permissionMode` field on each user record: as this repository's transcripts show). (None, why) when
    neither says."""
    payload = payload or {}
    if payload.get("permission_mode"):
        return str(payload["permission_mode"]), "the hook payload"
    path = payload.get("transcript_path")
    if not path:
        return None, "no permission_mode and no transcript_path in the hook payload"
    mode = None
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            for line in f:
                if '"permissionMode"' not in line:
                    continue
                try:
                    mode = json.loads(line).get("permissionMode") or mode
                except ValueError:
                    continue
    except OSError as exc:
        return None, f"the transcript is unreadable ({exc})"
    return (mode, "the transcript") if mode else (None, "the transcript records no permission mode yet")


def permission_mode_line(payload: dict | None, default_mode: str | None) -> tuple[str, str]:
    """(status, detail) of the TOOLING line `permission mode`."""
    mode, source = session_permission_mode(payload)
    fix = (f"the owner decided `{OWNER_PERMISSION_MODE}` for this repository (2026-09-20): restart the session with "
           "`pwsh scripts/start-session.ps1` (it passes --dangerously-skip-permissions), or the auto-mode classifier "
           "can refuse `enqueue.py land` and the agent must then hand the branch off as READY-TO-LAND "
           "(MANDATORY-PRACTICES L13)")
    if mode == OWNER_PERMISSION_MODE:
        return "OK", f"{mode} (read from {source})"
    if mode:
        return "ASK-OWNER", f"this session runs `{mode}` (read from {source}), NOT the owner's mode — {fix}"
    return "N/A", (f"UNMEASURED: {source}; this account's settings default to `{default_mode or 'default'}`"
                   + ("" if default_mode == OWNER_PERMISSION_MODE else f" — if this session was not started by "
                      f"start-session.ps1 it is not in the owner's mode: {fix}"))


def toolchain_line(run=None) -> tuple[str, str, str]:
    """(status, what, detail) for every tool of the toolchain.env the gate holds this host to (toolchain.expected: the
    merged tree's) on this host (scripts/toolchain.py compare, the host scope):
    OK when each reports the manifest's version; ASK-OWNER naming each tool that is absent or of another version, since
    installing or upgrading a tool (winget on the Windows dev box) is the owner's machine to change; UNREAD naming each
    tool whose version the host could not read just now (toolchain.Reported.unread), which is no
    install for the owner to make and must not be reported as one."""
    import toolchain   # scripts/, on the path above
    try:
        # The manifest the gate holds this host to (toolchain.expected): origin/main's unless this
        # tree moves it, so a worktree cut before a bump that has landed is not reported as a host to change.
        manifest = toolchain.expected().manifest
    except (OSError, ValueError) as exc:
        return "ASK-OWNER", "toolchain (toolchain.env)", f"the manifest cannot be read: {exc}"
    found = toolchain.compare(manifest, "host", *([run] if run else []))
    if not found.bad and not found.unread:
        return "OK", "toolchain (toolchain.env)", toolchain.summary(manifest, "host")
    said = []
    if found.bad:
        said.append(f"{'; '.join(found.bad)} — the gate refuses this host (NOT RUN [toolchain]) while a tool it runs "
                    "differs. A session installs nothing and edits no toolchain.env: a host's tools move only in a "
                    "toolchain bump, the operator's unit (toolchain.env's header, kb/Work PB5459), so ask the owner")
    if found.unread:
        said.append(f"{'; '.join(found.unread)} — {toolchain.UNREAD_ADVICE}; the gate stops NOT RUN "
                    "[toolchain-unread] while a tool it runs is unread")
    return ("ASK-OWNER" if found.bad else "UNREAD"), "toolchain (toolchain.env)", " · ".join(said)


def linux_host_line(run=None, wsl: bool | None = None) -> tuple[str, str, str]:
    """(status, what, detail) for the LINUX HOST of this box, the WSL distribution scripts/linux-gate.sh runs itself
    in, against the manifest the gate holds a host to (scripts/toolchain.py linux_host, the gate scope: what that script
    checks before it runs a leg). OK when each tool there reports the manifest's version; ASK-OWNER naming each that is
    absent or of another version, and what that stops: the Linux reproduction tool is NOT RUN on this box, and nothing
    else says so before a landing needs it; UNREAD when the host could not be read just now; N/A on a host that is
    Linux itself, a cloud session, or a Windows box with no WSL (`wsl`: whether it has one, by default whether
    `wsl.exe` is on PATH)."""
    import toolchain   # scripts/, on the path above
    what = "toolchain of the Linux host (WSL)"
    if CLOUD or os.name != "nt":
        return "N/A", what, "this host is not a Windows box: the line above is its own toolchain"
    if not (shutil.which("wsl.exe") is not None if wsl is None else wsl):
        return "N/A", what, "this box has no WSL: scripts/linux-gate.sh cannot run on it"
    try:
        manifest = toolchain.expected().manifest
    except (OSError, ValueError) as exc:
        return "ASK-OWNER", what, f"the manifest cannot be read: {exc}"
    found = toolchain.linux_host(manifest, *([run] if run else []))
    if not found.bad and not found.unread:
        return "OK", what, f"{toolchain.summary(manifest, 'gate', 'Linux')}: scripts/linux-gate.sh can run here"
    said = []
    if found.bad:
        said.append(f"{'; '.join(found.bad)} — {toolchain.LINUX_HOST_OFF}, so ask the owner")
    if found.unread:
        said.append(f"{'; '.join(found.unread)} — {toolchain.UNREAD_ADVICE}")
    return ("ASK-OWNER" if found.bad else "UNREAD"), what, " · ".join(said)


#: The directory git runs this repository's hooks from: the tracked `.githooks/`, whose pre-push hook
#: refuses a push that would publish a per-copy licence stamp. Relative, so each worktree runs its own checkout's copy.
#: Set in the repository's own config, which overrides a global `core.hooksPath` (this host's names a directory that
#: does not exist, so git would run no hook here at all).
HOOKS_PATH = ".githooks"


def hooks_path_line(repo: pathlib.Path = REPO) -> tuple[str, str, str]:
    """(status, what, detail) for git's hooks directory in `repo`: OK when its local `core.hooksPath` is HOOKS_PATH,
    REPAIRED after setting it (no permission is needed: it is this repository's own config), ASK-OWNER when git
    cannot set it."""
    what = f"git hooks (core.hooksPath {HOOKS_PATH}, the pre-push stamp scan)"

    def git(*args: str) -> subprocess.CompletedProcess:
        return subprocess.run(["git", "-C", str(repo), *args], capture_output=True, text=True, timeout=60)
    try:
        now = git("config", "--local", "--get", "core.hooksPath").stdout.strip()
        if now == HOOKS_PATH:
            return "OK", what, "git runs .githooks/pre-push on every push from this repository (kb/Work PB6136)"
        r = git("config", "--local", "core.hooksPath", HOOKS_PATH)
    except (OSError, subprocess.SubprocessError) as exc:
        return "ASK-OWNER", what, f"git could not be run: {exc}"
    if r.returncode != 0:
        return "ASK-OWNER", what, f"`git config --local core.hooksPath {HOOKS_PATH}` failed: {r.stderr.strip()}"
    return "REPAIRED", what, (f"was {now or 'unset'}, so git ran no pre-push stamp scan; set it "
                              f"(`git config --local core.hooksPath {HOOKS_PATH}`, kb/Work PB6136)")


def check(payload: dict | None = None):
    out = []
    add = lambda status, what, detail="": out.append(f"  {status:9} {what}" + (f" — {detail}" if detail else ""))

    add("OK", "Workflow tool", "STANDING owner opt-in (R49): run fleets through Workflow without asking")

    if CLOUD:
        add("N/A", "permission mode", "cloud session")
    else:
        default_mode = (load(CONFIG / "settings.json").get("permissions") or {}).get("defaultMode")
        status, detail = permission_mode_line(payload, default_mode)
        add(status, "permission mode", detail)

    broken = definition_problems(REPO / ".claude", ROLES)
    add("OK" if not broken else "ASK-OWNER", "role agents and skills (.claude/agents, skills, commands)",
        "every definition's frontmatter parses and names itself, so each LOADS; workflows select roles with agentType"
        if not broken else "; ".join(broken) + " — Claude Code never loads such a file (`Agent(subagent_type)` answers "
        "'not found'): fix it, or restore it from git, before dispatching")

    # CI and every host run toolchain.env's versions, and the gate stops NOT RUN [toolchain] on a host
    # that does not, so the session hears of a drifted tool here first, from what each tool itself reports.
    add(*toolchain_line())
    # The Linux reproduction tool runs in WSL on this box, under the same manifest: a WSL the last toolchain bump left
    # behind stops it NOT RUN, and the session hears of it here, before a landing needs the tool.
    add(*linux_host_line())

    proj = load(REPO / ".claude" / "settings.json")
    hooks = json.dumps(proj.get("hooks", {}))
    add("OK" if "forbidden_commands.py" in hooks else "ASK-OWNER", "guard hook (forbidden_commands.py)",
        "" if "forbidden_commands.py" in hooks else "not registered in .claude/settings.json — restore from git")
    add(*hooks_path_line())

    if CLOUD:
        add("N/A", "telemetry sink", "cloud session")
    else:
        # Claude Code IGNORES telemetry-enabling variables in project settings files (they may only turn it off),
        # so the switch lives in the account's USER settings, <config dir>/settings.json.
        env = load(CONFIG / "settings.json").get("env", {})
        if env.get("CLAUDE_CODE_ENABLE_TELEMETRY") != "1":
            add("ASK-OWNER", "telemetry", f"not enabled in {CONFIG / 'settings.json'} for this account — ask to enable "
                "(CLAUDE_CODE_ENABLE_TELEMETRY=1, OTLP http/json → 127.0.0.1:4318); effective from the next session")
        else:
            sink = REPO / "scripts" / "telemetry" / "otlp_sink.py"
            try:
                import socket
                with socket.socket() as s:
                    s.settimeout(0.5)
                    up = s.connect_ex(("127.0.0.1", 4318)) == 0
                if not up:
                    subprocess.run([sys.executable, str(sink), "--ensure"], timeout=20)
                add("OK" if up else "REPAIRED", "telemetry sink",
                    "usage: python scripts/telemetry/usage_report.py" + ("" if up else " (sink was down; started)"))
            except Exception as exc:  # noqa: BLE001
                add("ASK-OWNER", "telemetry sink", f"could not start: {exc}")

    # a named account's config dir carries its seed (model_rules.json accounts.seed: settings, plugins, skills,
    # the shared memory junction, the Claude in Chrome flags). Seeding rewrites its .claude.json, which the running
    # session also writes, so the check asks rather than repairs.
    rules = coord.rules()
    try:
        acct = account.current(rules)
    except account.UnknownAccount as exc:
        acct = None
        if not CLOUD:
            add("ASK-OWNER", "Claude account", f"{exc} — ask the owner which account this is")
    if CLOUD:
        add("N/A", "Claude account seed", "cloud session")
    elif acct is not None:
        missing = account.seed_problems(acct, rules, REPO)
        add("OK" if not missing else "ASK-OWNER", f"Claude account seed ({acct.name})",
            ("the default account, the source of every seed" if not acct.explicit else f"{CONFIG} is seeded")
            if not missing else f"{'; '.join(missing)} — ask the owner to run `pwsh scripts/account-profile.ps1 "
            f"-ConfigDir {CONFIG}` with no session of that account running; effective from the next session")

    user = load(CONFIG / "settings.json")
    lsp_plugin = any(k.startswith("csharp-lsp@") and v for k, v in (user.get("enabledPlugins") or {}).items())
    ls = shutil.which("csharp-ls") or next((str(p) for p in [HOME / ".dotnet" / "tools" / "csharp-ls.exe",
                                                             HOME / ".dotnet" / "tools" / "csharp-ls"] if p.exists()), None)
    if CLOUD:
        add("N/A", "C# LSP", "cloud session")
    elif lsp_plugin and ls:
        add("OK", "C# LSP (csharp-lsp + csharp-ls)", "use the LSP tool for C# definitions/references before grep (P13)")
    else:
        need = ([] if lsp_plugin else ["enable plugin csharp-lsp@claude-plugins-official"]) + \
               ([] if ls else ["install the server: dotnet tool install --global csharp-ls"])
        add("ASK-OWNER", "C# LSP", "; ".join(need) + " — ask before installing; effective from the next session")

    # The weekly review covers a SKILL SET, so a review under any account whose skill set contains this account's
    # counts (account.skill_review): a freshly seeded account is not asked again for its source's review.
    if CLOUD:
        add("N/A", "/skill-doctor", "cloud session")
    elif acct is None:
        add("N/A", "/skill-doctor", "the account is unknown (the Claude account line above asks which it is)")
    elif (review := account.skill_review(acct, rules)) is not None:
        add("OK", "/skill-doctor", f"reviewed {review.age_days} day(s) ago"
            + ("" if review.by == acct.name else f" under {review.by}, whose skill set contains this account's"))
    else:
        add("ASK-OWNER", "/skill-doctor", f"owner-only interactive command, due (weekly; no review in "
            f"{account.SKILL_REVIEW_DAYS} days covers this account's skill set): ask the owner to open the Stats tab of `/plugin` "
            f"(where `/skill-doctor` moved), prune what it flags, then touch {(acct.config_dir / account.SKILL_REVIEW_STAMP).as_posix()}")

    asks = sum(1 for l in out if "ASK-OWNER" in l)
    unread = sum(1 for l in out if l.lstrip().startswith("UNREAD"))
    head = ("TOOLING (kb/Work R49) — every line is checked, not assumed. "
            + (f"⛔ {asks} ASK-OWNER line(s): ask the owner about EACH at the start of this session "
               "(AskUserQuestion, one bare question each) — never skip one silently. " if asks else "")
            + (f"⛔ {unread} UNREAD line(s): a fact this check needs could not be read just now; the line says what "
               "happened (kb/Work PB5616). " if unread else "")
            + ("\n" if asks or unread else "all ready.\n"))
    return head + "\n".join(out) + "\n"


def registered_hooks_leave_wip_commits_alone() -> list[str]:
    """THE HOOK-WIP REPRO, over every PreToolUse hook .claude/settings.json registers (a property of the registered hooks,
    which this check holds). The DEVLOG rule is the LANDING's (`devlog.py
    check`), so a commit in a WORKTREE with nothing but code staged (an implementer's WIP checkpoint) draws no DEVLOG ask
    or deny from ANY hook, in either shell and either shape (`cd <wt> && git commit`, `git -C <wt> commit`). [] when
    none asks; else the failure."""
    sys.path.insert(0, str(REPO / "scripts"))
    from scratch_repo import ScratchRepo, remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    root = scratch_dir("tooling-check-hooks-")
    try:
        scratch = ScratchRepo.init(root / "repo")
        scratch.commit("base", {"code.py": "x = 1\n"})
        wt = scratch.worktree(root / "wt", branch="impl").path
        scratch.write({"code.py": "x = 9\n"}, cwd=wt)
        scratch.git("add", "code.py", cwd=wt)
        settings = load(REPO / ".claude" / "settings.json")
        hooks = [(m.get("matcher", ""), h["command"]) for m in settings["hooks"].get("PreToolUse", []) for h in m["hooks"]]
        script = re.compile(r'"\$CLAUDE_PROJECT_DIR/([^"]+)"')
        asked, ran, missing = [], 0, set()
        for tool, command in (("Bash", f"cd {wt.as_posix()} && git commit -m 'WIP checkpoint: x'"),
                              ("Bash", f"git -C {wt.as_posix()} commit -m 'WIP checkpoint: x'"),
                              ("PowerShell", f"Set-Location {wt}; git commit -m 'WIP checkpoint: x'")):
            payload = json.dumps({"hook_event_name": "PreToolUse", "tool_name": tool, "cwd": str(REPO),
                                  "tool_input": {"command": command}})
            for matcher, cmd in hooks:
                if not re.fullmatch(matcher, tool) or not (m := script.search(cmd)):
                    continue
                if not (REPO / m.group(1)).is_file():
                    missing.add(m.group(1))
                    continue
                ran += 1
                hook_out = subprocess.run([sys.executable, str(REPO / m.group(1))], input=payload, capture_output=True,
                                          text=True, encoding="utf-8", errors="replace",
                                          env=dict(os.environ, CLAUDE_PROJECT_DIR=str(REPO))).stdout
                if "DEVLOG" in hook_out:
                    asked.append(f"{m.group(1)} on `{command}`")
        staged = scratch.git("diff", "--cached", "--name-only", cwd=wt).split()
        scratch.git("worktree", "remove", "--force", str(wt))
    finally:
        remove_tree(root)
    if staged == ["code.py"] and not asked and not missing and ran >= 3:
        return []
    return [f"the PB2605 repro: a worktree WIP commit without a DEVLOG entry drew a DEVLOG ask from a registered hook, "
            f"or the case ran nothing: staged={staged}; asked by: {asked}; hooks run: {ran}; registered but missing: "
            f"{sorted(missing)}"]


def self_test() -> int:
    """The permission-mode line on each measured shape, start-session.ps1 still starting the owner's mode, the agent and
    skill definitions, the toolchain line, and no registered hook asking for a DEVLOG entry on a WIP commit."""
    import tempfile
    fails = []
    with tempfile.TemporaryDirectory() as d:
        tr = pathlib.Path(d) / "t.jsonl"
        tr.write_text('{"type":"permission-mode","permissionMode":"auto"}\n{"type":"user","permissionMode":"auto"}\n'
                      'not json "permissionMode"\n{"type":"user","permissionMode":"bypassPermissions"}\n', encoding="utf-8", newline="\n")
        empty = pathlib.Path(d) / "e.jsonl"
        empty.write_text('{"type":"user"}\n', encoding="utf-8", newline="\n")
        cases = [({"permission_mode": "bypassPermissions"}, "auto", "OK"),
                 ({"permission_mode": "auto"}, "auto", "ASK-OWNER"),
                 ({"permission_mode": "default", "transcript_path": str(tr)}, None, "ASK-OWNER"),   # the payload wins
                 ({"transcript_path": str(tr)}, "auto", "OK"),                                     # the LAST record
                 ({"transcript_path": str(empty)}, "auto", "N/A"),
                 ({"transcript_path": str(pathlib.Path(d) / "missing.jsonl")}, None, "N/A"),
                 (None, "auto", "N/A")]
        for payload, default, want in cases:
            got, detail = permission_mode_line(payload, default)
            if got != want:
                fails.append(f"{payload} (default {default}): want {want}, got {got} — {detail}")
        if "start-session.ps1" not in permission_mode_line({"permission_mode": "auto"}, None)[1]:
            fails.append("a wrong mode does not name the fix (start-session.ps1)")
    flag = "--dangerously-skip-permissions"
    if not any(l.lstrip().startswith("& $ClaudeExe") and flag in l    # the launch itself, not its dry-run echo
               for l in START_SESSION.read_text(encoding="utf-8").splitlines()):
        fails.append(f"{START_SESSION.name} no longer starts claude with {flag}: OWNER_PERMISSION_MODE "
                     f"({OWNER_PERMISSION_MODE}) no longer describes how sessions start")
    # a definition Claude Code cannot parse is a failure, never OK — the finisher role's exact defect
    # (an unquoted description holding `DONE: its commits`), a name that is not the file's, a missing description.
    with tempfile.TemporaryDirectory() as d:
        claude = pathlib.Path(d)
        (claude / "agents").mkdir()
        (claude / "skills" / "good-skill").mkdir(parents=True)
        role = "---\nname: {name}\ndescription: {desc}\nmodel: opus\n---\n\nbody\n"
        for stem, name, desc in [("good", "good", "fixes one branch, gates it, and returns DONE; reviewed next"),
                                 ("colon", "colon", "fixes one branch, gates it, and returns DONE: its commits are reviewed"),
                                 ("renamed", "other", "a role whose name is not its file"),
                                 ("silent", "silent", "''")]:
            (claude / "agents" / f"{stem}.md").write_text(role.format(name=name, desc=desc), encoding="utf-8", newline="\n")
        (claude / "skills" / "good-skill" / "SKILL.md").write_text(
            "---\nname: good-skill\ndescription: a skill that loads\n---\n", encoding="utf-8", newline="\n")
        got = definition_problems(claude, ["good", "colon", "absent"])
        want = {"agents/absent.md is missing": "a required role's missing file",
                "agents/colon.md: frontmatter is not valid YAML": "the finisher role's `: ` in a plain scalar (PB3097)",
                "agents/renamed.md: name is 'other'": "a name that is not the file stem",
                "agents/silent.md: no non-empty description": "an empty description"}
        for prefix, what in want.items():
            if not any(g.startswith(prefix) for g in got):
                fails.append(f"definition_problems does not report {what}: {got}")
        if len(got) != len(want):
            fails.append(f"definition_problems reports {len(got)} problem(s), want {len(want)} (a loadable file is "
                         f"never reported): {got}")
    live = definition_problems(REPO / ".claude", ROLES)
    if live:
        fails.append(f"this repository's own definitions would not load: {live}")
    fails += registered_hooks_leave_wip_commits_alone()
    # an unset or other core.hooksPath is REPAIRED to .githooks, and a set one is OK
    sys.path.insert(0, str(REPO / "scripts"))
    from scratch_repo import ScratchRepo, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    hooked = ScratchRepo.init(scratch_dir("tooling-check-hookspath-") / "repo")
    hooked.git("config", "core.hooksPath", "E:/nowhere/hooks")
    got = [hooks_path_line(hooked.path)[0], hooks_path_line(hooked.path)[0]]
    if got != ["REPAIRED", "OK"] or hooked.git("config", "--local", "--get", "core.hooksPath") != HOOKS_PATH:
        fails.append(f"core.hooksPath is not repaired to {HOOKS_PATH} and then OK: {got}")
    # a tool reporting another version than toolchain.env's, or none, is ASK-OWNER naming it.
    import toolchain
    manifest = toolchain.expected().manifest
    status, _, detail = toolchain_line(lambda command: toolchain.NotOnPath())
    if (status != "ASK-OWNER" or "absent (not on PATH) (toolchain.env" not in detail or "NOT RUN [toolchain]" not in detail
            or "installs nothing and edits no toolchain.env" not in detail):   # no session's install
        fails.append(f"a host with no tools is not ASK-OWNER naming each: {status} — {detail}")
    # a tool that did not answer is no install to ask the owner for; it is named as what happened.
    status, _, detail = toolchain_line(lambda command: toolchain.TimedOut(toolchain.PROBE_LIMIT_S))
    if (status != "UNREAD" or f"did not answer within {toolchain.PROBE_LIMIT_S} s" not in detail or "absent" in detail
            or "NOT RUN [toolchain-unread]" not in detail or "install the manifest" in detail):
        fails.append(f"a host whose tools did not answer is not UNREAD naming what happened: {status} — {detail}")
    # git's manifest line is this OS's (GIT_LINUX_VERSION or GIT_WINDOWS_VERSION): the one row `host` holds here.
    git = next(t.key for t in toolchain.held("host") if t.command and t.command[0] == "git")
    reports = {"dotnet": manifest["DOTNET_SDK_VERSION"], "java": f'java version "{manifest["JDK_VERSION"]}"',
               "pwsh": f"PowerShell {manifest['PWSH_VERSION']}", "git": f"git version {manifest[git]}",
               "gh": f"gh version {manifest['GH_VERSION']}", "jq": f"jq-{manifest['JQ_VERSION']}",
               "uv": f"uv {manifest['UV_VERSION']}", "semgrep": manifest["SEMGREP_VERSION"]}
    status, _, detail = toolchain_line(lambda command: toolchain.Answered(reports[command[0]], 0)
                                       if command[0] in reports else toolchain.NotOnPath())
    python_matches = toolchain.platform.python_version() == manifest["PYTHON_VERSION"]
    if (status == "OK") != python_matches:
        fails.append(f"a host whose tools all report the manifest's versions is not OK: {status} — {detail}")
    # THE LINUX HOST'S LINE (a Windows box's; N/A elsewhere, whatever the host answers).
    if os.name == "nt" and not CLOUD:
        linux = {**reports, "git": f"git version {manifest['GIT_LINUX_VERSION']}"}

        def on_linux(python: str):
            return lambda command: (toolchain.Answered(python, 0) if command == toolchain.LINUX_INTERPRETER
                                    else toolchain.Answered(linux[command[0]], 0))
        status, _, detail = linux_host_line(on_linux(manifest["PYTHON_VERSION"]), wsl=True)
        if status != "OK" or "scripts/linux-gate.sh can run here" not in detail:
            fails.append(f"a Linux host on the manifest is not OK: {status} — {detail}")
        status, _, detail = linux_host_line(on_linux("3.0.0"), wsl=True)
        if (status != "ASK-OWNER" or f"python 3.0.0 (toolchain.env {manifest['PYTHON_VERSION']})" not in detail
                or "scripts/linux-gate.sh stops NOT RUN on this box" not in detail or "ask the owner" not in detail):
            fails.append(f"a Linux host off the manifest is not ASK-OWNER naming the tool and what it stops: {status} — {detail}")
        status, _, detail = linux_host_line(lambda command: toolchain.TimedOut(toolchain.PROBE_LIMIT_S), wsl=True)
        if status != "UNREAD" or "absent" in detail:
            fails.append(f"a Linux host that does not answer is not UNREAD: {status} — {detail}")
        status, _, detail = linux_host_line(lambda command: toolchain.NotOnPath(), wsl=False)
        if status != "N/A" or "no WSL" not in detail:
            fails.append(f"a box with no WSL is not N/A: {status} — {detail}")
    elif linux_host_line(lambda command: toolchain.NotOnPath(), wsl=True)[0] != "N/A":
        fails.append("the Linux host's line is not N/A on a host that is no Windows box")
    for f in fails:
        print(f"FAIL  {f}")
    print(f"=== TOOLING_CHECK SELF-TEST: {'GREEN' if not fails else f'RED ({len(fails)})'} ===")
    return 1 if fails else 0


if __name__ == "__main__":
    ensure_utf8()
    if "--self-test" in sys.argv[1:]:
        sys.exit(self_test())
    print(check())
