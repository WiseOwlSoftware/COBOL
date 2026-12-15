#!/usr/bin/env python3
"""run_rule.py — THE RUN RULE: which commands only `pipeline run` may start (DESIGN-pipeline.md section 5.6).

A build, a test run and a suite runner spend the shared host; the governor (`capacity.py`) bounds them only when they run
inside its `run` class. So an agent or a person at a Claude tool call starts none of them directly: the PreToolUse hook
(`scripts/hooks/forbidden_commands.py`) refuses each simple command `refused` names, and `pipeline run` (`cli.py run`)
is the one way to run them: `--cases` for test cases, `--build` for the solution build a reproduction needs. A command
`pipeline run` runs after `--` is held to the same rule, so `pipeline run -- dotnet test` is no second way.

This module imports nothing beyond the standard library: the hook reads it on every tool call.

WHAT IS REFUSED (`refused`, over one simple command's words, as `shell_location.steps` splits them):
  - `dotnet` with one of DOTNET_VERBS as its first word that is not an option (`dotnet build`, `dotnet test`, …);
  - the programs of PROGRAMS (MSBuild, the VSTest console);
  - the scripts of SCRIPTS, as the command itself or as the script an interpreter (INTERPRETERS) runs: the gate, the
    Linux gate, the suite runners.
  A word is judged only where it is the command: past `NAME=value` assignments and the leaders that run the rest of the
  line (LEADERS), and, after a runner that takes a command (RUNNERS: `nice`, `timeout`, `xargs` …), wherever it stands.
  So `git diff scripts/self_tests.py` and a commit message that says "dotnet test" are not refused.

THE FILTER RULE (`bare_filter_terms`): a `--filter` term with no property (`~X`) matches nothing and exits 0, a silent
green; `pipeline run --cases` refuses one in a case.
"""
from __future__ import annotations

import re
from collections.abc import Sequence

#: The `dotnet` verbs that build or test.
DOTNET_VERBS = frozenset({"build", "test", "msbuild", "run", "publish", "pack", "vstest", "watch"})
#: Programs that build or test by themselves.
PROGRAMS = frozenset({"msbuild", "vstest.console"})
#: The scripts that build or run a suite, by the end of their repository path (matched on whole path components).
SCRIPTS = ("scripts/build-local.ps1", "scripts/gate.py", "scripts/linux-gate.sh", "conformance-suite/harness/run.py",
           "scripts/self_tests.py")
#: Interpreters whose first argument that is not an option is the script they run.
INTERPRETERS = frozenset({"python", "python3", "py", "pwsh", "powershell", "bash", "sh"})
#: Interpreter options that take a value, so the word after one is no script.
_VALUED_OPTIONS = frozenset({"-x", "-w", "-executionpolicy", "-ep", "-workingdirectory", "-wd", "-configurationname"})
#: Words that run the rest of the line as the command (the hook's leaders).
LEADERS = frozenset({"sudo", "doas", "command", "builtin", "exec", "nohup", "time", "&", "!", "if", "then", "else",
                     "elif", "while", "until", "do", "call"})
#: Programs that take a command among their arguments: every later word may be the command.
RUNNERS = frozenset({"nice", "ionice", "timeout", "env", "xargs", "parallel", "watch", "start-process", "start", "wsl",
                     "cmd", "find"})
#: The script that is the `pipeline` command; `pipeline run` is its verb `run`.
PIPELINE_CLI = "scripts/pipeline/cli.py"

_ASSIGNMENT = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*=")


def program(word: str) -> str:
    """The program a word names, lower case, without its folder or `.exe` (`C:/x/dotnet.exe` -> dotnet)."""
    return re.sub(r"\.exe$", "", word.replace("\\", "/").rsplit("/", 1)[-1].lower())


def _path(word: str) -> str:
    return word.replace("\\", "/").strip("'\"").lower()


def script_of(word: str) -> str | None:
    """The entry of SCRIPTS the word names (its path ends with that entry, on whole components), or None."""
    path = _path(word)
    return next((s for s in SCRIPTS if path == s or path.endswith("/" + s) or path == "./" + s), None)


def _interpreted(words: Sequence[str], k: int) -> int | None:
    """The index of the script the interpreter at `k` runs: its first argument that is not an option."""
    i = k + 1
    while i < len(words):
        w = words[i]
        if w.lower() in ("-file", "-f"):
            return i + 1 if i + 1 < len(words) else None
        if w.lower() in ("-c", "-command", "-m"):
            return None             # inline code or a module: the hook walks a command payload as its own steps
        if w.startswith("-"):
            i += 2 if w.lower() in _VALUED_OPTIONS else 1
            continue
        return i
    return None


def _at(words: Sequence[str], k: int) -> str | None:
    """What the command whose program is the word at `k` starts that the rule refuses, or None."""
    name = program(words[k])
    if name == "dotnet":
        verb = next((w for w in words[k + 1:] if not w.startswith("-")), None)
        return f"dotnet {verb}" if verb is not None and verb.lower() in DOTNET_VERBS else None
    if name in PROGRAMS:
        return name
    if (script := script_of(words[k])) is not None:
        return script
    if name in INTERPRETERS and (i := _interpreted(words, k)) is not None:
        return script_of(words[i])
    return None


def command_index(words: Sequence[str]) -> int | None:
    """The index of the command word: past `NAME=value` assignments and LEADERS."""
    return next((k for k, w in enumerate(words) if w.lower() not in LEADERS and not _ASSIGNMENT.match(w)), None)


def refused(words: Sequence[str]) -> str | None:
    """What this simple command starts that only `pipeline run` may (the module docstring), or None."""
    k = command_index(words)
    if k is None:
        return None
    if (found := _at(words, k)) is not None:
        return found
    if program(words[k]) in RUNNERS:
        return next((f for j in range(k + 1, len(words)) if (f := _at(words, j)) is not None), None)
    return None


def bare_filter_terms(value: str) -> list[str]:
    """The terms of a test `--filter` value that name no property (`~X`, `!~X`, `=X`): each matches nothing."""
    return [t for t in re.split(r"[|&]", value) if t.strip().startswith(("~", "!~", "="))]
