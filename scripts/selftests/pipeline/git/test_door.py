#!/usr/bin/env python3
"""THE ONE DOOR TO GIT, HELD (git.py; DESIGN-pipeline.md 5.7): no live tool starts git except through
scripts/pipeline/git.py, in any of the live tools' languages, outside ALLOWED (each entry with its reason).

  Python      a git argv (a list or tuple literal whose first element is "git" or "git.exe") in a file that starts
              processes (it imports subprocess, asyncio, process_job or detached, or calls os.system, os.popen,
              os.exec* or os.spawn*); a command string beginning `git ` handed to a process start (`os.system`,
              `shell=True`, `bash -c`); a lookup of the git executable (`shutil.which("git")`); and a FORWARDER, a
              function that hands its own `*args` to git.run or git.popen: a private runner over the door. A
              function with a `runner` parameter is a seam, no forwarder: it runs the fake a self-test hands in, and
              the door otherwise.
  shell       `git` or `git.exe` at a command position of a .sh file (or one whose first line names sh or bash).
  PowerShell  `git` or `git.exe` at a command position of a .ps1 or .psm1 file (`& git`, `$x = git …`, `(git …)`).
A PowerShell or shell script reaches git through the door's command line, `python scripts/pipeline/git.py <args>`.
An ALLOWED entry whose file starts no git process is refused too: the list holds only what it must.
"""
import ast
import re
import sys
from pathlib import Path

import selftest_cases
from standard_streams import ensure_utf8

g = selftest_cases.subject(__file__)   # scripts/pipeline/git.py
REPO = Path(__file__).resolve().parents[4]
THE_DOOR = "scripts/pipeline/git.py"

#: Each file that may start git other than through the door, and why. Nothing else may.
ALLOWED = {
    THE_DOOR: "the door itself",
    "scripts/selftests/pipeline/git/test_lock_rule.py":
        "its control arm runs git without the door, to show that git itself rewrites a stale index",
    "scripts/scratch_repo.py":
        "the self-test fixture: ScratchRepo.run hands a self-test's git command to the door in its scratch repository, "
        "with the fixture's -C, options, scrubbed environment and commit dates (scratch_repo's SPAWN arm holds every "
        "self-test to it)",
    "scripts/linux-gate.sh":
        "the Linux gate runs in WSL: its `wgit` reads the Windows worktree with the Windows git.exe through interop "
        "(Linux git would re-hash the tree across /mnt and write back its index) and passes --no-optional-locks "
        "itself; its other git commands build and read its own clones under the Linux file system, where no "
        "Windows Python runs",
    "scripts/cloud/setup-env.sh":
        "it provisions a cloud image before the repository's Python is installed: it logs the image's `git "
        "--version`",
    "scripts/toolchain.py":
        "the toolchain census starts each tool it pins by name to read its `--version` (git's row among them, "
        "_image_tool); it reads no repository, and the version a door would report is the same executable's",
    "scripts/orchestrator/orchestrate.ps1":
        "the supervisor reads its checkout's HEAD once, as it loads its script, with no Python of its own: the "
        "interpreter it runs is its -Python parameter, which a self-test replaces with a fake; rev-parse writes "
        "nothing and takes no lock",
}

_SPAWN_MODULES = frozenset({"subprocess", "asyncio", "process_job", "detached"})
_OS_SPAWN = re.compile(r"^(system|popen|exec\w*|spawn\w*|posix_spawn\w*)$")
_GIT = frozenset({"git", "git.exe"})
_COMMAND_STRING = re.compile(r"^\s*git(?:\.exe)?\s")
_SH_COMMENT = re.compile(r"(?:^|\s)#(?!\{).*$")
_SH_CALL = re.compile(r"(?:^|[;&|({`]|\$\(|\b(?:then|do|else|exec|time|if|while|until|command|xargs)\s|!\s)\s*"
                      r"git(?:\.exe)?(?=[\s)`;|&]|$)")
_PS_COMMENT = re.compile(r"(?:^|\s)#.*$")
_PS_CALL = re.compile(r"(?:^|[;|({=]|\$\(|&|\bStart-Process\s+(?:-FilePath\s+)?)\s*(?:&\s*)?['\"]?"
                      r"git(?:\.exe)?['\"]?(?=[\s)]|$)", re.IGNORECASE)


def _callee(call: ast.Call) -> str:
    parts, f = [], call.func
    while isinstance(f, ast.Attribute):
        parts.append(f.attr)
        f = f.value
    if isinstance(f, ast.Name):
        parts.append(f.id)
    return ".".join(reversed(parts))


def _starts_processes(tree: ast.Module) -> bool:
    for n in ast.walk(tree):
        if isinstance(n, ast.Import) and any(a.name.split(".")[0] in _SPAWN_MODULES for a in n.names):
            return True
        if isinstance(n, ast.ImportFrom) and (n.module or "").split(".")[0] in _SPAWN_MODULES:
            return True
        if isinstance(n, ast.Call):
            name = _callee(n)
            if name.startswith("os.") and _OS_SPAWN.match(name[3:]):
                return True
    return False


def _git_argv(n: ast.AST) -> bool:
    return (isinstance(n, (ast.List, ast.Tuple)) and bool(n.elts) and isinstance(n.elts[0], ast.Constant)
            and n.elts[0].value in _GIT)


def _command_string(n: ast.AST) -> bool:
    if isinstance(n, ast.Constant) and isinstance(n.value, str):
        return bool(_COMMAND_STRING.match(n.value))
    if isinstance(n, ast.JoinedStr) and n.values and isinstance(n.values[0], ast.Constant):
        return bool(_COMMAND_STRING.match(str(n.values[0].value)))
    return False


def _is_spawn_call(call: ast.Call) -> bool:
    name = _callee(call)
    head = name.split(".")[0]
    return (head in ("subprocess", "asyncio") or (name.startswith("os.") and bool(_OS_SPAWN.match(name[3:])))
            or name.split(".")[-1] in ("run", "Popen", "check_output", "check_call", "call", "getoutput",
                                       "getstatusoutput", "create_subprocess_shell", "create_subprocess_exec"))


def _forwarded(fn: ast.FunctionDef | ast.AsyncFunctionDef | ast.Lambda) -> bool:
    """A function that hands its own `*args` (directly, or through a list it builds from them) to git.run/git.popen. A
    function with a `runner` parameter is a self-test's seam (it runs a fake when one is handed in, the door else)."""
    var = fn.args.vararg.arg if fn.args.vararg else None
    if var is None or any(a.arg == "runner" for a in (*fn.args.args, *fn.args.kwonlyargs)):
        return False
    carriers = {var}

    def carries(star: ast.AST) -> bool:
        return isinstance(star, ast.Starred) and any(isinstance(x, ast.Name) and x.id in carriers
                                                     for x in ast.walk(star.value))
    for n in ast.walk(fn):
        if isinstance(n, ast.Assign) and any(carries(s) for s in ast.walk(n.value)):
            carriers |= {t.id for t in n.targets if isinstance(t, ast.Name)}
    return any(isinstance(n, ast.Call) and _callee(n) in ("git.run", "git.popen") and any(carries(a) for a in n.args)
               for n in ast.walk(fn))


def _python(rel: str, source: str) -> list[str]:
    tree = ast.parse(source, filename=rel)
    spawns = _starts_processes(tree)
    found: set[tuple[int, str]] = set()
    for n in ast.walk(tree):
        if spawns and _git_argv(n):
            found.add((n.lineno, "a git argv: run git through git.run"))
        if isinstance(n, ast.Call):
            name = _callee(n)
            if name.split(".")[-1] == "which" and n.args and isinstance(n.args[0], ast.Constant) \
                    and n.args[0].value in _GIT:
                found.add((n.lineno, "a lookup of the git executable: run git through git.run"))
            if _is_spawn_call(n) and any(_command_string(x) for a in [*n.args, *(k.value for k in n.keywords)]
                                         for x in ast.walk(a)):
                found.add((n.lineno, "a git command string handed to a process: run git through git.run"))
        if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.Lambda)) and _forwarded(n):
            own = getattr(n, "name", "a lambda")
            found.add((n.lineno, f"{own} forwards its arguments to git.run: a private runner over the door; call "
                                 f"git.run at each site"))
    return [f"{rel}:{line}: {what}" for line, what in sorted(found)]


def _lines(rel: str, source: str, comment: re.Pattern, call: re.Pattern, block: tuple[str, str] | None) -> list[str]:
    out, inside = [], False
    for number, line in enumerate(source.splitlines(), 1):
        if block is not None:
            if inside:
                inside = block[1] not in line
                continue
            if line.lstrip().startswith(block[0]):
                inside = block[1] not in line
                continue
        code = comment.sub("", line)
        if call.search(code):
            out.append(f"{rel}:{number}: git started directly: call python scripts/pipeline/git.py")
    return out


def _findings(rel: str, source: str) -> list[str]:
    """Every door finding of one live tool (module docstring), by its language."""
    if rel.endswith(".py"):
        return _python(rel, source)
    if rel.endswith((".ps1", ".psm1")):
        return _lines(rel, source, _PS_COMMENT, _PS_CALL, ("<#", "#>"))
    if rel.endswith(".sh") or re.match(r"#!.*\b(ba)?sh\b", source.split("\n", 1)[0]):
        return _lines(rel, source, _SH_COMMENT, _SH_CALL, None)
    return []


def _tree() -> dict[str, list[str]]:
    import live_tools  # noqa: PLC0415  (scripts/: the one listing of the live tools)
    out: dict[str, list[str]] = {}
    for rel in live_tools.tracked(REPO):
        path = REPO / rel
        if rel.endswith((".py", ".sh", ".ps1", ".psm1")) or path.suffix == "":
            try:
                source = path.read_text(encoding="utf-8")
            except UnicodeDecodeError:
                continue
            if hit := _findings(rel, source):
                out[rel] = hit
    return out


def case_00_python_arms_on_planted_sources(expect):
    spawn = "import subprocess\n"
    for label, source, want in (
        ("an argv list", spawn + "subprocess.run(['git', 'status'])\n", 1),
        ("an argv tuple bound to a name", spawn + "cmd = ('git.exe', '-C', d)\nsubprocess.run([*cmd, 'log'])\n", 1),
        ("data in a file that starts no process", "WORDS = ('git', 'commit', '-m')\n", 0),
        ("os.system with a command string", "import os\nos.system('git fetch origin')\n", 1),
        ("bash -c with an f-string", spawn + "subprocess.run(['bash', '-c', f'git log {x}'])\n", 1),
        ("a message string", spawn + "print('git status failed')\n", 0),
        ("which('git')", "import shutil\nGIT = shutil.which('git')\n", 1),
        ("the door called", "from pipeline import git\ngit.run('status', cwd=r)\n", 0),
        ("a forwarder", "from pipeline import git\ndef _git(repo, *args):\n    return git.run(*args, cwd=repo)\n", 1),
        ("a forwarder through a list", "from pipeline import git\ndef sh(*a):\n    argv = ['-C', d, *a]\n"
                                       "    return git.run(*argv)\n", 1),
        ("a forwarder through map()", "from pipeline import git\nclass R:\n    def run(self, *args):\n"
                                      "        return git.run('-C', d, *map(str, args))\n", 1),
        ("a seam for a fake runner is no forwarder", "from pipeline import git\ndef ask(r, *args, runner=None):\n"
                                                     "    return (runner or git.run)(*args, cwd=r)\n", 0),
        ("a fixed command is no forwarder", "from pipeline import git\ndef head(r):\n"
                                            "    return git.run('rev-parse', 'HEAD', cwd=r)\n", 0),
    ):
        expect.equal(f"python: {label}", len(_findings("scripts/x.py", source)), want)


def case_01_shell_and_powershell_arms_on_planted_sources(expect):
    for label, rel, source, want in (
        ("sh: a bare call", "scripts/a.sh", "#!/bin/bash\ngit status\n", 1),
        ("sh: a substitution", "scripts/a.sh", 'head="$(git -C "$d" rev-parse HEAD)"\n', 1),
        ("sh: after &&", "scripts/a.sh", "cd x && git.exe log\n", 1),
        ("sh: a comment", "scripts/a.sh", "# git status here\necho hi\n", 0),
        ("sh: a message", "scripts/a.sh", 'echo "the git directory"\n', 0),
        ("sh: an extensionless script", "scripts/run", "#!/usr/bin/env bash\nif git diff --quiet; then :; fi\n", 1),
        ("ps: & git", "scripts/a.ps1", "$h = & git -C $d rev-parse HEAD\n", 1),
        ("ps: assignment", "scripts/a.ps1", "$ff = git merge --ff-only -q origin/main 2>&1\n", 1),
        ("ps: a subexpression", "scripts/a.ps1", 'Log "at $(git rev-parse --short HEAD)"\n', 1),
        ("ps: a comment", "scripts/a.ps1", "# git merge --ff-only after a publish\n", 0),
        ("ps: a block comment", "scripts/a.psm1", "<#\n git status\n#>\n$x = 1\n", 0),
        ("ps: the door", "scripts/a.ps1", "& $py scripts/pipeline/git.py -C $d rev-parse HEAD\n", 0),
        ("ps: Start-Process", "scripts/a.ps1", "Start-Process git -ArgumentList 'fetch'\n", 1),
    ):
        expect.equal(label, len(_findings(rel, source)), want)


def case_02_no_live_tool_starts_git_outside_the_door(expect):
    found = _tree()
    outside = [line for rel, hits in sorted(found.items()) if rel not in ALLOWED for line in hits]
    expect(f"every git process of the live tools starts in {THE_DOOR} or an ALLOWED file ({len(outside)} outside)",
           not outside, "\n  " + "\n  ".join(outside))
    stale = [rel for rel in ALLOWED if rel not in found]
    expect("every ALLOWED file still starts git (an entry that does not is removed)", not stale, ", ".join(stale))
    expect("the door is read: git.py starts git", THE_DOOR in found)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
