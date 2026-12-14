#!/usr/bin/env python3
"""The tree's drift test of THE ONE OPENER OF A FILE MORE THAN ONE PROCESS OR THREAD APPENDS TO (docs/rearchitecture/
DESIGN-orchestrator-loop.md section 4.9; scripts/detached.py `open_shared_log` and `open_shared_text`).

On Windows the C runtime's own append (`open(path, "a")`, `os.O_APPEND`) is a seek to the end and then a write, so two
writers overwrite each other's records. Every append of the live tools therefore goes through the one opener, found here
from each file's syntax tree: a call that opens a file for appending (`open`, `io.open`, `codecs.open`, `Path.open`,
`os.fdopen`, `io.FileIO` with a mode holding `a`; `os.open` with `O_APPEND`; a logging file handler, which appends by
default) or with a mode the sweep cannot read is a finding unless EXEMPT names it.

What the sweep does not read: self-test code (a file under a `selftests/` tree, a `test_*.py`, and every function whose
name says it is a self-test), which plants files in a scratch directory it owns alone; and a plain `Path.write_text` or
`open(path, "w")`, which replaces a file and appends nothing. The shell and PowerShell scripts are not Python and are not
read.
Run: python scripts/self_tests.py --only scripts/selftests/_tree/one_opener/test_no_plain_append.py"""
from __future__ import annotations

import ast
import re
import sys
from collections.abc import Iterator, Mapping
from pathlib import Path

import live_tools
import scratch_repo
import selftest_cases
import selftest_layout
from standard_streams import ensure_utf8

REPO = selftest_cases.REPO

#: THE EXEMPTIONS: (file, the function around the append as `Class.method` or `function`) -> why that append meets no
#: second writer. Each is a file only one process writes at a time. An entry that matches no append is itself a finding.
EXEMPT: dict[tuple[str, str], str] = {
    ("scripts/detached.py", "open_shared_log"):
        "the opener itself, the one place a file is opened for appending: on Windows it asks the system to place every "
        "write at the end of the file, as the C runtime's own `ab` does not",
    ("scripts/detached.py", "_append_arms.threads.write"):
        "the control of the opener's own self-test: the plain append that eight threads of the test make to a scratch file "
        "of its own, whose lost records the test shows beside the whole ones of the opener",
    ("scripts/ci_plan.py", "_write_outputs"):
        "the step's GITHUB_OUTPUT file: the runner hands it to one step at a time, and the step's own process appends to it",
    ("scripts/ci_plan.py", "plan_main"):
        "the step's GITHUB_STEP_SUMMARY file: the runner hands it to one step at a time, and the step's own process "
        "appends to it",
    ("scripts/orchestrator/cancel_superseded.py", "main"):
        "the step's GITHUB_STEP_SUMMARY file: the runner hands it to one step at a time, and the step's own process "
        "appends to it",
    ("scripts/scratch_repo.py", "ScratchRepo._configure"):
        "the config file of the scratch repository the fixture has just made: no process but the fixture writes it, "
        "before any git command of the test runs",
    ("scripts/gate_fake_host.py", "FakeHost._planted_host"):
        "the one line a planted test host adds to the harness log of its own scratch run: the fake host is the only "
        "writer",
}

#: The calls that open a file, by the name called, and the position of their mode among the positional arguments when
#: the call is a function of a module (a method's receiver is its first argument, so `Path.open(mode)` has it first).
OPENS = frozenset({"open", "FileIO", "fdopen"})
MODULE_RECEIVERS = frozenset({"io", "codecs", "os", "gzip", "bz2", "lzma", "tarfile", "zipfile", "builtins"})
HANDLERS = frozenset({"FileHandler", "WatchedFileHandler", "RotatingFileHandler", "TimedRotatingFileHandler"})
OPENERS = frozenset({"open_shared_log", "open_shared_text"})
MODE = re.compile(r"[rwxabt+U]{1,4}")


def _called(func: ast.expr) -> tuple[str, str]:
    """(the receiver as written, the name called) of a call's function: `os.open` -> ("os", "open"), `path.open` ->
    ("path", "open"), `open` -> ("", "open"), `Path(p).open` -> ("<expr>", "open")."""
    if isinstance(func, ast.Name):
        return "", func.id
    if isinstance(func, ast.Attribute):
        receiver = func.value
        return (receiver.id if isinstance(receiver, ast.Name) else ast.unparse(receiver) if isinstance(receiver, ast.Attribute)
                else "<expr>"), func.attr
    return "", ""


def _says_append(mode: ast.expr) -> bool | None:
    """True for a constant file mode that appends, False for any other constant (a mode without `a`, or a string that is
    no mode, such as the `parent` of `host.open("parent")`), None for an expression the sweep cannot read."""
    if isinstance(mode, ast.Constant) and isinstance(mode.value, str):
        return bool(MODE.fullmatch(mode.value)) and "a" in mode.value
    return None


def _keyword(call: ast.Call, name: str) -> ast.expr | None:
    return next((k.value for k in call.keywords if k.arg == name), None)


def _appends(call: ast.Call) -> str | None:
    """What the call does to append, or None when it does not (module docstring)."""
    receiver, name = _called(call.func)
    if (receiver, name) == ("os", "open"):
        flags = call.args[1] if len(call.args) > 1 else _keyword(call, "flags")
        named = {n.id if isinstance(n, ast.Name) else n.attr for n in ast.walk(flags)
                 if isinstance(n, (ast.Name, ast.Attribute))} if flags is not None else set()
        return "os.open with O_APPEND" if "O_APPEND" in named else None
    if name in HANDLERS:
        mode = _keyword(call, "mode") or (call.args[1] if len(call.args) > 1 else None)
        says = True if mode is None else _says_append(mode)
        return None if says is False else f"{name}, whose mode is {'append by default' if mode is None else 'unreadable'}"
    if name not in OPENS:
        return None
    # `open(path, mode)`, `io.open(path, mode)`, `os.fdopen(fd, mode)`: the mode is second. `path.open(mode)`: first.
    second = not receiver or receiver in MODULE_RECEIVERS or name != "open"
    index = 1 if second else 0
    mode = _keyword(call, "mode") or (call.args[index] if len(call.args) > index else None)
    if mode is None:
        return None
    says = _says_append(mode)
    if says is None:
        # an unreadable positional argument of `x.open(y)` may be anything (`pymupdf.open(pdf)`); a keyword or a second
        # argument of a function that opens a file is a mode
        return f"{name} with a mode the sweep cannot read" if (second or _keyword(call, "mode") is not None) else None
    return f"{name} for appending" if says else None


def _self_test_name(name: str) -> bool:
    """A function that is self-test code by its name, as scratch_repo's audit reads it."""
    low = name.lower()
    return "self_test" in low or "selftest" in low


def _calls(tree: ast.Module) -> Iterator[tuple[ast.Call, str]]:
    """Every call of the module outside its self-test functions (and everything nested in them), with the function or
    method around it (`<module>` outside any)."""
    def walk(node: ast.AST, around: tuple[str, ...]) -> Iterator[tuple[ast.Call, str]]:
        for child in ast.iter_child_nodes(node):
            inside = around
            if isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                if _self_test_name(child.name):
                    continue
                inside = around + (child.name,)
            elif isinstance(child, ast.ClassDef):
                inside = around + (child.name,)
            elif isinstance(child, ast.Call):
                yield child, ".".join(around) or "<module>"
            yield from walk(child, inside)

    yield from walk(tree, ())


def _self_test_file(rel: str) -> bool:
    """A file that is self-test code as a whole: one under a `selftests/` tree, or a standalone `test_*.py`."""
    return selftest_layout.in_tree(rel) or Path(rel).name.startswith("test_")


class _Sweep:
    """The sweep's reading of a set of sources: its findings, the exemptions that matched an append, and how many
    calls of the opener it saw (a sweep that saw none read nothing)."""

    def __init__(self, sources: Mapping[str, str], exempt: Mapping[tuple[str, str], str]) -> None:
        self.findings: list[str] = []
        self.used: set[tuple[str, str]] = set()
        self.opener_calls: dict[str, int] = {}
        for rel, text in sorted(sources.items()):
            if _self_test_file(rel):
                continue
            for call, member in _calls(ast.parse(text, filename=rel)):
                name = _called(call.func)[1]
                if name in OPENERS:
                    self.opener_calls[name] = self.opener_calls.get(name, 0) + 1
                what = _appends(call)
                if what is None:
                    continue
                if (rel, member) in exempt:
                    self.used.add((rel, member))
                else:
                    self.findings.append(f"{rel}:{call.lineno}: {member}: {what}; open the file with detached.open_shared_text "
                                         f"(text) or detached.open_shared_log (bytes), or, when no second process writes it, "
                                         f"name it in EXEMPT of {Path(__file__).name} with the reason")
        self.findings += [f"{rel}: {member}: exempt from the one opener, and appends to no file: delete the entry"
                          for rel, member in sorted(set(exempt) - self.used)]


def _swept(source: str, rel: str = "scripts/x.py", exempt: Mapping[tuple[str, str], str] | None = None) -> _Sweep:
    return _Sweep({rel: source}, exempt or {})


#: Each way to open a file for appending that the sweep reads, as one call in a function.
APPENDING = (
    'open(p, "a")', "open(p, 'ab')", 'open(p, "a+", encoding="utf-8")', 'open(p, mode="at")', 'open(p, "ab", buffering=0)',
    'open(p, "wb" if more else "ab")', "open(p, mode)", 'open(p, mode=mode)',
    'path.open("a", encoding="utf-8", newline="\\n")', 'Path(p).open(mode="ab")', 'self.log.open("a")',
    'io.open(p, "a")', 'codecs.open(p, "a", "utf-8")', 'os.fdopen(fd, "a")', 'io.FileIO(p, "a")',
    'os.open(p, os.O_WRONLY | os.O_APPEND | os.O_CREAT)', "os.open(p, O_APPEND)", "os.open(p, flags=os.O_APPEND)",
    "logging.FileHandler(p)", 'logging.FileHandler(p, "a")', 'FileHandler(p, mode="a")', "RotatingFileHandler(p)",
    "handlers.WatchedFileHandler(p, mode=mode)",
)

#: What is no append, or is no file opened here: the same calls with another mode, and the calls of other things.
NOT_APPENDING = (
    "open(p)", 'open(p, "r")', 'open(p, "rb")', 'open(p, "w")', 'open(p, "wb")', 'open(p, "x")', 'open(p, "r+b")',
    'open(p, "w+")', 'open("a")', 'open(p, mode="r")', "path.open()", 'path.open("r")', 'path.open("w", encoding="utf-8")',
    'Path(p).open(mode="rb")', "pymupdf.open(pdf)", 'host.open("parent")', "webbrowser.open(url)", 'io.open(p, "w")',
    'os.fdopen(fd, "w")', "os.open(p, os.O_RDONLY)", "os.open(p, os.O_WRONLY | os.O_CREAT | os.O_EXCL)",
    'logging.FileHandler(p, "w")', 'logging.FileHandler(p, mode="w")', "logging.StreamHandler()",
    "open_shared_log(p)", "open_shared_text(p)", "detached.open_shared_log(p)", "detached.open_shared_text(p)",
)


def case_010_every_way_to_open_a_file_for_appending_is_a_finding(expect):
    missed = [call for call in APPENDING if len(_swept(f"def f():\n    {call}\n").findings) != 1]
    expect.equal("each call that opens a file for appending, or with a mode the sweep cannot read, is exactly one finding",
                 missed, [])
    only = _swept('def f():\n    open(p, "a")\n').findings
    expect("a finding names the file, the line and the function, and says what to do",
           len(only) == 1 and only[0].startswith("scripts/x.py:2: f: open for appending; open the file with "
                                                 "detached.open_shared_text (text) or detached.open_shared_log (bytes)"),
           repr(only))


def case_020_what_appends_nothing_is_not_a_finding(expect):
    flagged = [call for call in NOT_APPENDING if _swept(f"def f():\n    {call}\n").findings]
    expect.equal("a call that opens a file for reading or for writing, a call that is no file's opening, and the opener "
                 "itself are no finding", flagged, [])
    seen = _swept("def f():\n    open_shared_log(a)\n    detached.open_shared_text(b)\n    open_shared_text(c)\n").opener_calls
    expect.equal("the sweep counts the calls of each opener, which the tree's case reads to know it read something",
                 seen, {"open_shared_log": 1, "open_shared_text": 2})


def case_030_self_test_code_is_not_swept(expect):
    plant = 'open(p, "a")\n'
    sources = {
        "scripts/selftests/x/test_y.py": f"def case_a(expect):\n    {plant}",
        "scripts/test_z.py": f"def check():\n    {plant}",
        "scripts/w.py": f"def self_test():\n    def plant():\n        {plant}",
        "scripts/v.py": f"def _self_test(root):\n    {plant}",
        "scripts/u.py": f"class Fixture:\n    def plain(self):\n        {plant}",
        "scripts/t.py": f"def run():\n    {plant}",
    }
    found = _Sweep(sources, {}).findings
    expect.equal("a file under a selftests tree, a test_*.py and a function named for a self-test are not swept; any other "
                 "function and method are, named as the finding names them",
                 sorted(f.split(": ", 2)[0] + " " + f.split(": ", 2)[1] for f in found),
                 ["scripts/t.py:2 run", "scripts/u.py:3 Fixture.plain"])


def case_040_an_exemption_names_a_file_and_a_function_and_a_stale_one_is_a_finding(expect):
    source = 'class A:\n    def put(self):\n        open(p, "a")\n    def other(self):\n        open(q, "ab")\n'
    exempt = {("scripts/x.py", "A.put"): "only one process writes it"}
    swept = _swept(source, exempt=exempt)
    expect.equal("an append the table names by file and function is no finding, and another in the same file is",
                 [f.split(": ", 2)[1] for f in swept.findings], ["A.other"])
    stale = _swept("def f():\n    return 1\n", exempt=exempt)
    expect.equal("an exemption that matches no append is a finding naming it",
                 stale.findings, ["scripts/x.py: A.put: exempt from the one opener, and appends to no file: delete the entry"])
    moved = _swept('def g():\n    open(p, "a")\n', exempt=exempt)
    expect("the same file's append under another function is not covered by the exemption of the first",
           len(moved.findings) == 2, repr(moved.findings))
    expect("every exemption of the table gives its reason, a sentence", all(len(why.split()) >= 8 for why in EXEMPT.values()),
           repr([k for k, why in EXEMPT.items() if len(why.split()) < 8]))


def case_050_the_live_tools_hold_no_plain_append(expect):
    files = live_tools.tracked(REPO, (".py",), scratch_repo.git_env())
    swept = _Sweep({rel: (REPO / rel).read_text(encoding="utf-8") for rel in files}, EXEMPT)
    expect.equal("every append of the live tools goes through detached.open_shared_log or detached.open_shared_text, "
                 "and each exemption names a file only one process writes", swept.findings, [])
    expect("the sweep read the tree: a file the opener's own append is exempted in, and a call of each form of the opener",
           ("scripts/detached.py", "open_shared_log") in swept.used and set(swept.opener_calls) == OPENERS,
           f"exemptions used {sorted(swept.used)}, openers called {swept.opener_calls}, {len(files)} files")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
