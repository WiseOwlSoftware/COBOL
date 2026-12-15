#!/usr/bin/env python3
"""self_test_inputs.py — WHAT A SCRIPT SELF-TEST READ, recorded with its PASS, so a gate re-runs a self-test only when
something it reads has changed (docs/rearchitecture/DESIGN-test-build-ci.md §3.14.10).

    python scripts/self_test_inputs.py <self-test path>…   # each one's static inputs on this tree
    python scripts/self_test_inputs.py --self-test

⛔ WHY. A self-test whose inputs did not change cannot change its verdict, so a gate that re-runs it learns nothing and
pays for it: every implementer gate ran all 68, the slowest 4-8 minutes on a quiet host, and a fleet's
gates ran them all at once until they passed the runner's time limit and failed every gate.
scripts/self_tests.py therefore records, with each PASS, the CONTENT of everything the self-test read, and a
gate reuses that PASS while all of it is unchanged (every gate, kb/Work PB3022). The gate runs the self-tests at all only
for a change that TOUCHES TOOLING (scripts/inert_lane.py `Lane.tooling`): it is the tooling lane's, and
these recorded inputs are what keep that lane to the self-tests the change can affect. CI's merge group and the Linux
gate run every self-test and record.

THE INPUTS OF A RUN (`Deps`) are OBSERVED, not guessed — a list of what a script mentions is far wider than what its
self-test reads (a hand-derived closure over mentions reached the whole tree from most orchestrator scripts):
  TRACED   every self-test the runner RUNS runs with this module's TRACER as the `sitecustomize` of every Python process
           it starts (PYTHONPATH): through the interpreter's audit hooks (PEP 578) it records each file opened (a
           module's compiled `__pycache__` file counts as its source), each directory listed and each path handed to a
           child process, inside the repository, one JSON record per line (TRACER, `trace_record`). A child's path
           argument is placed from the directory the child resolves it in: its working directory, and for a `git`
           child the directory its leading `-C` pairs name;
  STATIC  what the trace cannot see, from the source (`Deriver`): the self-test's own file; the RUNNER (a change to how
           self-tests run re-runs them all); `# SELF-TEST-READS: <path> …` declarations on a header comment line; and,
           for a PowerShell or bash self-test, whose own reads no audit hook sees, the closure over the files its
           non-comment lines MENTION (a token naming a tracked file or directory relative to the repository root, to the
           mentioning file's directory or to a directory above it, as `Join-Path $PSScriptRoot 'stop.ps1'` does; a
           directory only as a bare word with no `/` and no `.` beside the mentioning file, so `kb/Work` in a message
           string never pulls in the register; variable NAMES are dropped first, `_without_names`, so
           `"$ROOT/scripts/x.sh"` mentions `scripts/x.sh` and `local arch` names no directory), followed through the PowerShell and bash scripts it reaches (a Python script it
           runs is traced when it runs) — except a script it READS AS TEXT;
  READ AS TEXT  a script that a PowerShell or bash script only reads as data (`awk … scripts/guard-fast.sh` to check
           its shape) or names in a message is an input as ITSELF, its content, and its own mentions are not followed:
           it is not run, so what it would read is not read. Following it would key the NIST guard's self-test
           (scripts/guard-verify.sh) on all of scripts/selftests through the guard script it greps, and re-run that
           long self-test on every branch that edits any self-test. Whether a mention is run or read is DECLARED, never guessed — `# SELF-TEST-TEXT:
           <script> …` on a header line of the mentioning script (`Deriver.text_only`) — and the declaration is CHECKED
           against that script's code each time the inputs are derived: it must name a tracked PowerShell or bash
           script the code mentions, and every simple command that mentions it (a logical line split at pipes,
           separators, groupings and command substitutions, `_segments`) must be a TEXT_COMMANDS command (awk, grep,
           sed, cat, echo, Get-Content, Select-String …) holding it as an operand, on a logical line whose every command
           is one (so nothing its output flows into runs it: `cat x.sh | bash`, `eval "$(cat x.sh)"`), with no
           `system(`, `getline`, awk `print |`, sed `e` or redirection into a script (READER_RUNS_RE) that could run
           it. A sourced, executed, assigned or invoked mention fails the derivation (the
           runner records no PASS), so the rule can only narrow a key where the code proves nothing is run. An
           undeclared mention stays followed: a missed re-run is a silent wrong GREEN, a wide key only a slow gate;
  GIT      a `git` child a traced process runs inside the repository reads what `git_reads` says, by the DECLARED
           GRAMMAR of its subcommand (GIT_GRAMMAR: its options, which of them take a value, what its arguments are):
           nothing for git's configuration (`config`'s read modes, `remote get-url <name>`) or a location query
           (`rev-parse --show-toplevel`, `--exec-path`); the NAMES (`ls-files`) or the CONTENT (`ls-files -s`, `grep`) under its pathspec (a wildcard one: under the directory of its literal prefix;
           an absolute one made relative to the repository; the magic PATHSPEC_MAGIC models), the whole tree when that
           is the command's MEANING (no pathspec, `*.py` at the root); and for a HISTORY read (`rev-parse <rev>`,
           `log`) the objects its revisions name (`rev:<expression>`, `Tree.revision`; `HEAD` when a log names none):
           an object is immutable, so the PASS holds while each revision names the same one. Anything else is an
           UNKEYED READ: a subcommand, option or argument form the grammar does not declare, pathspec magic it does not
           model, a path outside the repository or past its top, a trace line that is not one whole record, and a
           `git` child run in a directory that is neither inside the repository nor under the run's scratch
           (`traced_env`'s `scratch`; compared by canonical path, so an alias of either is that directory): the same
           string is absolute on one host and inside the repository on another, so it is refused on every host. The runner
           fails the self-test and records no PASS (scripts/self_tests.py): it is never keyed as
           the whole tree, which would hide the self-test's hermeticity defect as a test that re-runs on every gate, and
           never as a path no tracked file can appear under (`Tree.under` refuses one), whose key would never change;
  IMPORTS  each module NAME an import looked for, per directory inside the repository it searched (the audit event
           `import`, raised before the search, so a failed import counts): a top-level name in every sys.path entry, a
           submodule's last name in each entry of its package's `__path__` (`import a.b` raises its event BEFORE `a`
           loads: the tracer holds the name until `a` is in sys.modules, or the process ends). The import system's own
           directory listings (`FileFinder._fill_cache`) are NOT recorded as listings: read so, every
           Python self-test that imports from scripts/ was keyed on every NAME in scripts/ and the repository root, and
           any new file there re-ran them all. The IMPORT KEY keeps only what an import can find: the entries of the
           searched directory that answer one of its names (`Tree.importable`: `name`, a package or namespace
           directory, with its `__init__<s>` entries, and `name<s>` for each suffix importlib gives, IMPORT_SUFFIXES),
           compared by the import system's own CASE RULE on each platform: the directory as the file system finds it
           (without case on Windows), a module entry exactly, an `__init__` file as the file system finds it.
CODE AND DATA. A file a run read only as PYTHON CODE — a module's source or cached bytecode its import loaded
(importlib's `get_data` called from `get_code`), the script a Python process runs as its main (the interpreter's own open,
with no Python frame, and zipimport's probe of it), the script a traced process hands a Python child to run (`S`, the
first argument after the interpreter's options) — is keyed by its CODE ID (`Tree.code`): the digest of its syntax tree
without positions and without docstrings, so a comment, docstring, blank-line or formatting change keeps every key that
read it and a change of one token moves them (owner decision, kb/Work/PB7203/2026-12-15-comment-only-runs-nothing.md: "a
comment-only change need not run any tests"; a docstring counts as a comment, and a test that reads one through `__doc__`
is not provided for). A file the run ALSO read as data (an `open` of it by any other caller, a path handed to a
non-Python child, a SELF-TEST-READS declaration, the runner) is keyed by its bytes, as is a module that does not parse.
A run's Deps hold, per input file, its git blob id or its code id (`-` when the run looked for an untracked path), per directory it
saw a digest of what it saw (`Tree.digest`: the names in a listed directory, the paths or the content under a git
pathspec or a STATIC directory), per revision a history read named its object id, and per searched directory its
import key. A recorded PASS is REUSED only while every
one of them is unchanged on the current tree (`Deps.changed` is empty): an edit to anything it read, a new file in a
directory it listed, a tracked file where it found none, a module, package or extension that appeared or went under an
imported name (a new scripts/json.py re-runs every self-test that imported json; a new scripts/zz.py re-runs none that
did not import zz) — each re-runs it. The blob ids are the index's for an unedited file and `git hash-object`'s
for an edited one (a gate tests the working tree), a submodule's commit for anything under it.

⛔ WHAT NOTHING HERE SEES, named rather than hidden — reads that raise no audit event, so no record exists to key or to
fail on: a PowerShell or bash process's own reads of a path it builds at run time (declare it: `SELF-TEST-READS`) and
the git commands it runs itself; `os.stat`-style probes, `importlib.util.find_spec` among them (it raises no `import`
event); a module search outside the default path finder (a meta path finder, path hook or zip importer a self-test
installs, a `.pth` file); a sys.path directory OUTSIDE the repository (its modules are the environment, as the
interpreter is). Every read the trace DOES record is keyed or fails the run (UNKEYED READ); none is widened or
dropped. One keyed read is still narrower than its content: a file or directory git IGNORES is keyed by its absence
from the tree (`-`, the tracked names), not by what it holds — see the unresolved-read rule above. A trace that does
not contain a Python self-test's own file means the tracer did not run: the runner records no PASS for it. The same
`sitecustomize` begins with the CLOCK SHIM (scripts/self_test_clock.py): it moves the Python clock only
in the proof run of a self-test that can read it, and does nothing otherwise. The backstop for all of these is CI (and
the Linux gate), which never reuse a PASS.
"""
from __future__ import annotations

import ast
import bisect
import hashlib
import importlib.machinery
import json
import os
import posixpath
import re
import subprocess
import sys
import warnings
from collections.abc import Callable, Iterable
from dataclasses import dataclass, field
from pathlib import Path
import self_test_clock as clock  # this directory's: the shim every traced process starts with
from standard_streams import ensure_utf8
from pipeline import git  # (the one door to git)

REPO = Path(__file__).resolve().parents[1]
#: The runner itself: a change to how a self-test is run (its environment, isolation, tracer) re-runs every self-test.
RUNNER = ("scripts/self_tests.py", "scripts/self_test_inputs.py", "scripts/self_test_clock.py")
#: Scripts whose own reads the tracer cannot see: their mentions are followed (`Deriver.static`).
UNTRACED_SCRIPTS = (".ps1", ".psm1", ".sh")
READS_RE = re.compile(r"^#\s*SELF-TEST-READS:\s*(\S.*?)\s*$", re.MULTILINE)
#: `# SELF-TEST-TEXT: <script> …` on a header line of a PowerShell or bash script: the scripts it reads as text or
#: names in a message, and never runs.
TEXT_RE = re.compile(r"^#\s*SELF-TEST-TEXT:\s*(\S.*?)\s*$", re.MULTILINE)
TOKEN_RE = re.compile(r"[\w.\-/\\]+")
#: A variable reference (`$ROOT`, `${X:-`, `$env`, `$PSScriptRoot`): dropped before tokens are taken, so
#: `"$ROOT/scripts/x.sh"` mentions `scripts/x.sh` rather than the unresolvable `ROOT/scripts/x.sh`.
VAR_RE = re.compile(r"\$\{?[A-Za-z_]\w*(?::?[-=+?])?")
#: The target of an assignment (`arch=x64`, `x+=1`, `--flag=value`).
ASSIGNED_RE = re.compile(r"\b[A-Za-z_]\w*(?=\+?=[^=])")
#: A bash declaration keyword where a simple command starts (a line's start, after `;`, `&`, `|`, a grouping, a
#: backtick, or `then`/`do`/`else`); DECLARATION_WORD_RE is one word of its operands, a quoted string kept whole, so a
#: declaration ends at the next unquoted separator.
DECLARATION_RE = re.compile(r"(?:^|(?<=[;&|({`]))\s*(?:(?:then|do|else)\s+)?(?:local|declare|typeset|readonly|export)"
                            r"(?=\s|$)")
DECLARATION_WORD_RE = re.compile(r"""\s+((?:[^\s'";&|(){}`]|'[^']*'|"[^"]*")+)""")
#: A declared name or an option of a declaration (`local -a os arch`): a word, never a path.
DECLARED_NAME_RE = re.compile(r"-[A-Za-z]+|[A-Za-z_]\w*")
#: The commands a SELF-TEST-TEXT script may stand as an operand of: each reads a file as data, or prints its name as
#: words, and runs none.
TEXT_COMMANDS = frozenset({"awk", "gawk", "grep", "egrep", "fgrep", "sed", "cat", "head", "tail", "wc", "diff", "cmp",
                           "comm", "sort", "cut", "sha256sum", "echo", "printf", "Get-Content", "gc", "Select-String",
                           "sls", "Get-FileHash", "Write-Host", "Write-Output"})
#: Words that precede a command without being one (`if grep -q …`).
SHELL_PREFIXES = frozenset({"if", "then", "else", "elif", "do", "while", "until", "!", "time"})
#: Words that stand where a command would and run nothing (`fi`, `[ -s x ]`, `:`): a TEXT line may hold them.
SHELL_NEUTRAL = frozenset({"", "fi", "done", "esac", "[", "[[", "]", "]]", "test", "true", "false", ":"})
#: What lets a reader run a command after all — awk's `system(`, a `getline` from a command or a `print`/`printf` into
#: a pipe, a lone `e` in a sed command (its execute command or flag; `-e` matches too, refused rather than parsed), or
#: output written to a PowerShell or bash script that may be run later: a line holding one is never a text read.
READER_RUNS_RE = re.compile(r"system\s*\(|getline|\bprintf?\b[^;}]*\||\bsed\b[^|;]*\be\b|"
                            r">>?\s*\S*\.(?:sh|ps1|psm1)\b")
#: The environment the tracer reads: where its records go, and the repository whose reads it records.
TRACE_ENV = "COBOL_SELF_TEST_TRACE"
TRACE_ROOT_ENV = "COBOL_SELF_TEST_TRACE_ROOT"
TRACE_SCRATCH_ENV = "COBOL_SELF_TEST_TRACE_SCRATCH"
UNTRACKED = "-"
#: What a run can have seen (`Tree.digest`): of a directory, the names in it, every path under it, all their content
#: (the working tree's), or the INDEX's entries at it and under it (`index`: mode, object and stage, so a `git add` or a
#: conflict moves it); of a revision expression (`rev`), the object it resolves to. A git command can also read ONE
#: PATH (`file`, `git_reads`): a `.gitignore` check-ignore consults, keyed as a file the run looked for (`Deps.files`),
#: so one appearing where there was none re-runs it.
DIGESTS = ("entries", "paths", "content", "index", "rev")
#: The kinds `git_reads` returns that are not directory digests: one path, keyed as a file read.
FILE_READ = "file"
#: The prefix of a CODE ID (`Tree.code`): what `Deps.files` holds for a file a run read only as Python code.
CODE_PREFIX = "code:"
OBJECT_ID_RE = re.compile(r"[0-9a-f]{40}|[0-9a-f]{64}")
#: The file suffixes an import finds a module by (source, bytecode, extension) on THIS interpreter: an entry `name<s>`
#: of a searched directory can answer `import name` (`Tree.importable`). From importlib, never a hand list.
IMPORT_SUFFIXES = tuple(importlib.machinery.all_suffixes())

#: ⛔ THE TRACER — written as `sitecustomize.py` into a directory the runner puts first on PYTHONPATH, so every Python
#: process a traced self-test starts (itself, and every child that inherits its environment) records its reads. It
#: records only paths inside the traced repository, keeps them in memory and writes one file per process at exit;
#: it never prints, so no self-test's output changes. F = a file opened, M = a file opened as Python CODE (`_as_code`:
#: a module's source or bytecode its import loads, the main script the interpreter opens itself), D = a directory
#: listed, X = a path argument of a child process (a script it runs), S = the script a Python child runs (the first
#: argument after the interpreter's options, `_script`), G = a `git` child started inside the repository (its cwd and
#: its arguments),
#: I = a module name an import looked for in a directory inside the repository (a top-level name in each sys.path
#: entry, a submodule's in its package's `__path__`): the audit event `import` comes before the search, so a failed
#: import is recorded too.
#: A RECORD is one JSON array on one line (`TRACE_SHAPES`). JSON escapes every newline, so a record holding one (a
#: multi-line `python -c` program handed to a child) is never split into several, and `read_trace` reads a line that
#: is not one whole record as UNKEYED. A child's argv is its
#: argument LIST: on Windows `subprocess` raises the audit event with the command line `list2cmdline` built, which
#: `_argv` parses back by the rules that built it (a whitespace split cut a path holding a space into fragments).
TRACER = r'''
import atexit, json, os, sys
_root, _out = os.environ.get("COBOL_SELF_TEST_TRACE_ROOT"), os.environ.get("COBOL_SELF_TEST_TRACE")
if _root and _out:
    _prefix = os.path.normcase(os.path.abspath(_root)) + os.sep
    _seen = set()

    def _real(path):
        return os.path.normcase(os.path.realpath(path)) + os.sep

    # the run's own directories under their canonical names: the repository, and each scratch root the runner names
    _own = [_real(d) for d in [_root] + os.environ.get("COBOL_SELF_TEST_TRACE_SCRATCH", "").split(os.pathsep) if d]

    def _owned(directory):
        try:
            return _real(directory).startswith(tuple(_own))
        except Exception:
            return False

    def _inside(path, cwd=None):
        try:
            if isinstance(path, int):
                return None
            path = os.fsdecode(path)
            full = os.path.normcase(os.path.abspath(os.path.join(cwd, path) if cwd else path))
        except Exception:
            return None
        if full.startswith(_prefix):
            return full[len(_prefix):]
        return "" if full + os.sep == _prefix else None

    def _record(kind, path, cwd=None):
        rel = _inside(path, cwd)
        if rel is not None:
            _seen.add((kind, rel))

    _pending = []

    def _place(name, where):
        for d in list(where):   # a namespace package's __path__ is every portion of it
            rel = _inside(d)
            if rel is not None:
                _seen.add(("I", rel, name))

    def _place_pending():
        still = []
        for dotted in _pending:
            head, _, tail = dotted.rpartition(".")
            if head in sys.modules:
                _place(tail, getattr(sys.modules[head], "__path__", None) or ())
            else:
                still.append(dotted)   # its parent is not imported (yet): nothing was searched for it (yet)
        _pending[:] = still

    def _argv(line):
        # a Windows command line -> its argument list, by the rules list2cmdline quotes for (CommandLineToArgvW's):
        # space and tab separate outside quotes; 2n backslashes before a quote are n and the quote toggles quoting,
        # 2n+1 are n and a literal quote; backslashes before anything else are literal
        out, cur, have, quoted, i, n = [], [], False, False, 0, len(line)
        while i < n:
            c = line[i]
            if c == "\\":
                j = i
                while j < n and line[j] == "\\":
                    j += 1
                if j < n and line[j] == '"':
                    cur.append("\\" * ((j - i) // 2))
                    if (j - i) % 2:
                        cur.append('"')
                        j += 1
                else:
                    cur.append("\\" * (j - i))
                i, have = j, True
            elif c == '"':
                quoted, have, i = not quoted, True, i + 1
            elif c in " \t" and not quoted:
                if have:
                    out.append("".join(cur))
                    cur, have = [], False
                i += 1
            else:
                cur.append(c)
                have, i = True, i + 1
        if have:
            out.append("".join(cur))
        return out

    def _as_code():
        # whether the open now auditing loads Python code: importlib's loader reading a module's source or bytecode
        # (get_data called from get_code; pkgutil.get_data's call of get_data is data), the interpreter opening its
        # main script itself (no Python frame at all), or zipimport probing that script for a zip archive
        try:
            f = sys._getframe(2)   # 0 is this function, 1 the hook, 2 the code that raised the event
        except ValueError:
            return True
        c = f.f_code
        if c.co_filename == "<frozen importlib._bootstrap_external>" and c.co_name == "get_data":
            return f.f_back is not None and f.f_back.f_code.co_name == "get_code"
        return c.co_filename == "<frozen zipimport>" and c.co_name == "_read_directory"

    _PYTHON = ("python", "pythonw")

    def _script(args):
        # the script a Python interpreter's arguments run: the first one after its options; None for -c, -m and -
        i = 0
        while i < len(args):
            a = args[i]
            if a == "--":
                return args[i + 1] if i + 1 < len(args) else None
            if a == "-" or not a.startswith("-"):
                return None if a == "-" else a
            if a == "--check-hash-based-pycs":
                i += 2
                continue
            if not a.startswith("--"):
                for j, ch in enumerate(a[1:]):
                    if ch in "cm":
                        return None
                    if ch in "WX":
                        i += j == len(a) - 2   # its value is the next argument unless attached
                        break
            i += 1
        return None

    def _hook(event, args):
        if event == "open":
            _record("M" if _as_code() else "F", args[0])
        elif event == "import":
            # what an import can find: its name in each directory it searches (kb/Work PB5227, the import key)
            try:
                _place_pending()
                head, _, tail = args[0].rpartition(".")
                if not head:
                    _place(tail, args[2] or ())
                elif head in sys.modules:
                    _place(tail, getattr(sys.modules[head], "__path__", None) or ())
                else:
                    # `import a.b` raises the event for a.b BEFORE it imports a: the submodule is searched in a's
                    # __path__, known once a is in sys.modules (set before a's own code runs)
                    _pending.append(args[0])
            except Exception:
                pass
        elif event in ("os.listdir", "os.scandir"):
            # the import system's directory cache is no read of the directory (kb/Work PB5227): an import reads the
            # module file it opens ("open") and the entries that could answer its name ("import"), never all names
            _caller = sys._getframe(1).f_code
            if _caller.co_name == "_fill_cache" and _caller.co_filename.startswith("<frozen importlib"):
                return
            _record("D", "." if args[0] is None else args[0])
        elif event == "subprocess.Popen":
            argv, cwd = args[1], args[2]
            try:
                cwd = os.fsdecode(cwd) if cwd is not None else os.getcwd()
            except Exception:
                return
            if isinstance(argv, (str, bytes)):   # Windows: the command line; POSIX passes the list
                argv = _argv(os.fsdecode(argv)) if os.name == "nt" else [argv]
            argv = [os.fsdecode(a) for a in (argv or ()) if isinstance(a, (str, bytes, os.PathLike))]
            if not argv:
                return
            exe = os.path.basename(argv[0]).lower()
            git = exe in ("git", "git.exe")
            _record("X", argv[0], cwd)
            if exe.rstrip("0123456789.").removesuffix(".exe").rstrip("0123456789.") in _PYTHON:
                script = _script(argv[1:])
                if script is not None:
                    _record("S", script, cwd)
                    rest = list(argv[1:])
                    rest.remove(script)
                    for a in rest:
                        _record("X", a, cwd)
                    return
            # a path argument is recorded from the directory its command resolves it in: the child's own, and for git
            # the one its leading -C pairs name, each -C directory given from the one before it
            where, rest = cwd, argv[1:]
            while git and len(rest) >= 2 and rest[0] == "-C":
                _record("X", rest[1], where)
                where, rest = os.path.join(where, rest[1]), rest[2:]
            for a in rest:
                _record("X", a, where)
            if git:
                rel = _inside(where)
                if rel is not None:
                    _seen.add(("G", rel, tuple(rest)))  # every argument: the pathspec decides
                elif not _owned(where):
                    # neither the repository nor the run's scratch: whatever that path is on this host
                    _seen.add(("O", os.path.abspath(where), tuple(rest)))

    sys.addaudithook(_hook)

    def _write():
        try:
            _place_pending()   # a submodule whose parent loaded after the last import event
        except Exception:
            pass
        name = os.path.join(_out, "%d-%s.trace" % (os.getpid(), os.urandom(6).hex()))
        try:
            with open(name, "w", encoding="utf-8", newline="") as fh:
                fh.write("".join(json.dumps(list(r)) + "\n" for r in sorted(_seen)))
        except OSError:
            # Only an orphan that outlived its self-test's run gets here (the runner removed the trace directory after
            # reading it), and it must not print into whatever output it still has: its reads came too late to count.
            pass

    atexit.register(_write)
'''


def git_blob_id(data: bytes, width: int = 40) -> str:
    """The git object id of a blob holding `data`: SHA-1 for a 40-digit id, SHA-256 for a 64-digit one (the repository's
    object format, read from the width of an id it gave)."""
    h = hashlib.sha256() if width == 64 else hashlib.sha1()
    h.update(b"blob %d\0" % len(data) + data)
    return h.hexdigest()


def _without_docstrings(tree: ast.Module) -> ast.Module:
    """`tree` with the docstring of the module and of every class and function removed (an empty body keeps a `pass`):
    for a key a docstring is a comment (owner decision, kb/Work/PB7203/2026-12-15-comment-only-runs-nothing.md)."""
    for node in ast.walk(tree):
        if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
            body = node.body
            if (body and isinstance(body[0], ast.Expr) and isinstance(body[0].value, ast.Constant)
                    and isinstance(body[0].value.value, str)):
                node.body = body[1:] or [ast.Pass()]
    return tree


# ── the tracked tree ───────────────────────────────────────────────────────────────────────────────────────────────


@dataclass
class Tree:
    """The tracked files of one checkout and their content ids (git blob ids; a submodule's commit)."""
    repo: Path
    blobs: dict[str, str]
    gitlinks: frozenset[str]
    index: dict[str, str] = field(default_factory=dict)   # path → its index entries (`Tree.load`); {}: as `blobs`
    paths: list[str] = field(init=False)
    dirs: frozenset[str] = field(init=False)
    _folded: dict[str, str] = field(init=False)
    _digests: dict[tuple[str, str], str] = field(init=False, default_factory=dict)
    _entry_sets: dict[str, frozenset[str]] = field(init=False, default_factory=dict)
    _revisions: dict[str, str] = field(init=False, default_factory=dict)
    _index_paths: list[str] = field(init=False, default_factory=list)
    _codes: dict[tuple[str, str], str] = field(init=False, default_factory=dict)

    def __post_init__(self) -> None:
        self.paths = sorted(self.blobs)
        if not self.index:   # a planted tree: its index is its files, each at stage 0
            self.index = {p: f"{'160000' if p in self.gitlinks else '100644'} {b} 0" for p, b in self.blobs.items()}
        self._index_paths = sorted(self.index)
        dirs = {""}
        for p in self.paths:
            parts = p.split("/")[:-1]
            for i in range(1, len(parts) + 1):
                dirs.add("/".join(parts[:i]))
        self.dirs = frozenset(dirs)
        # Windows compares paths without case, and the trace records them normcase'd.
        self._folded = {os.path.normcase(p.replace("/", os.sep)): p for p in (*self.paths, *self.dirs)}

    @classmethod
    def load(cls, repo: Path) -> "Tree":
        """`git ls-files -s` for the index (kept whole as `index`, every stage of a conflicted path), then `git
        hash-object` for every file the working tree has edited (the
        marker DELETED for one it has removed) and for every UNTRACKED file git does not ignore: a gate tests the working
        tree, uncommitted edits and not-yet-added files included, so an untracked helper a self-test imports is keyed
        by its content, never by the "-" of a path that is absent (train 1052 review: a false REUSED)."""
        blobs, gitlinks, index = {}, set(), {}
        for entry in git.run("ls-files", "-s", "-z", cwd=repo).stdout.split("\0"):
            if not entry:
                continue
            meta, path = entry.split("\t", 1)
            mode, blob, _stage = meta.split(" ")
            blobs[path] = blob
            index[path] = f"{index[path]}\n{meta}" if path in index else meta
            if mode == "160000":
                gitlinks.add(path)
        edited = [p for p in git.run("ls-files", "-m", "-z", cwd=repo).stdout.split("\0") if p and p not in gitlinks]
        present = [p for p in edited if (repo / p).is_file()]
        blobs.update((p, "DELETED") for p in edited if p not in present)
        present += [p for p in git.run("ls-files", "-o", "--exclude-standard", "-z", cwd=repo).stdout.split("\0")
                    if p and "__pycache__/" not in p and (repo / p).is_file()]   # a .pyc is keyed by its source (owner)
        if present:
            ids = git.run("hash-object", "--stdin-paths", cwd=repo, input="\n".join(present) + "\n").stdout.split()
            blobs.update(zip(present, ids))
        return cls(repo, blobs, frozenset(gitlinks), index)

    def under(self, d: str) -> list[str]:
        """Every tracked path under directory `d` (`""`: the whole tree). ⛔ `d` must be a repository-relative POSIX path:
        anything else (absolute, a drive, a backslash, `..`) names no place a tracked file can appear, so its key would
        never change — it is an error here, at the call, never an empty list."""
        if d.startswith("/") or d.endswith("/") or "\\" in d or DRIVE_RE.match(d) or ".." in d.split("/") or d == ".":
            raise ValueError(f"{d!r} is not a repository-relative path: no key may be made of it")
        if not d:
            return list(self.paths)
        return self.paths[bisect.bisect_left(self.paths, d + "/"):bisect.bisect_left(self.paths, d + "0")]

    def entries(self, d: str) -> list[str]:
        """The names directly in directory `d` that the tree tracks (files and directories)."""
        cut = len(d) + 1 if d else 0
        return sorted({p[cut:].split("/", 1)[0] for p in self.under(d)})

    def indexed(self, d: str) -> list[str]:
        """The index's paths at `d` or under it (`""`: all of them): a path's own entry counts, so `git diff -- x.py`
        is keyed by x.py's entry."""
        self.under(d)   # the same refusal of a path that is not repository-relative
        if not d:
            return list(self._index_paths)
        at = bisect.bisect_left(self._index_paths, d)
        own = self._index_paths[at:at + 1] if self._index_paths[at:at + 1] == [d] else []
        return own + self._index_paths[bisect.bisect_left(self._index_paths, d + "/"):
                                       bisect.bisect_left(self._index_paths, d + "0")]

    def digest(self, kind: str, d: str) -> str:
        """What a run saw of directory `d` (`""`: the whole tree), as one digest — by KIND (DIGESTS): `entries`, the
        names directly in it (a directory listing); `paths`, every tracked path under it (`git ls-files`); `content`,
        every tracked path under it and its content id (a STATIC directory input, `git diff` or `ls-files -s`);
        `index`, the index's entries at it and under it (`git status`, `git diff` against the index)."""
        if (kind, d) not in self._digests:
            if kind == "entries":
                lines = self.entries(d)
            elif kind == "paths":
                lines = self.under(d)
            elif kind == "content":
                lines = [f"{p}\0{self.blobs[p]}" for p in self.under(d)]
            elif kind == "index":
                lines = [f"{p}\0{self.index[p]}" for p in self.indexed(d)]
            elif kind == "rev":
                return self.revision(d)
            else:
                raise ValueError(f"a tree digest kind is one of {DIGESTS}, not {kind!r}")
            self._digests[(kind, d)] = hashlib.sha256("\n".join(lines).encode("utf-8")).hexdigest()[:20]
        return self._digests[(kind, d)]

    def resolve(self, expressions: Iterable[str]) -> None:
        """Resolve revision expressions (`rev:` keys) to their object ids in one `git cat-file --batch-check`: an
        object is immutable, so the id is what a history read saw (GIT_GRAMMAR, HISTORY). `-` for one that names none."""
        todo = sorted({e for e in expressions if e not in self._revisions})
        if todo:
            out = git.run("cat-file", "--batch-check=%(objectname)", cwd=self.repo,
                          input="\n".join(todo) + "\n").stdout.splitlines()
            if len(out) != len(todo):
                raise ValueError(f"git cat-file answered {len(out)} lines for {len(todo)} revisions")
            for e, line in zip(todo, out):
                self._revisions[e] = line if OBJECT_ID_RE.fullmatch(line) else UNTRACKED

    def revision(self, expression: str) -> str:
        self.resolve([expression])
        return self._revisions[expression]

    def _real_dir(self, d: str) -> str:
        """Directory `d` in the tree's own case, matched as the FILE SYSTEM matches a sys.path entry (os.path.normcase:
        without case on Windows); `d` itself when the tree has no such directory yet."""
        real = self._folded.get(os.path.normcase(d.replace("/", os.sep))) if d else ""
        return real if real is not None and real in self.dirs else d

    def importable(self, d: str, names: Iterable[str]) -> list[str]:
        """The entries of directory `d` that could answer an import of one of `names` there (the import key): `name` (a package or namespace directory) and `name<suffix>` for each IMPORT_SUFFIXES, what the import
        system's directory cache is consulted for; and, for a `name` that is a directory, its `__init__<suffix>` entries,
        which decide whether it is a regular or a namespace package. THE CASE RULE, the import system's own on each
        platform: the directory is matched as the file system matches it (`_real_dir`), a cache entry exactly
        (FileFinder compares the exact name unless PYTHONCASEOK), an `__init__` file as the file system finds it (it is
        stat'ed, not looked up in the cache)."""
        real = self._real_dir(d)
        if real not in self._entry_sets:
            self._entry_sets[real] = frozenset(self.entries(real))
        present = self._entry_sets[real]
        found = {e for n in names for e in (n, *(n + s for s in IMPORT_SUFFIXES)) if e in present}
        inits = {os.path.normcase("__init__" + s) for s in IMPORT_SUFFIXES}
        for n in [e for e in found if posixpath.join(real, e) in self.dirs]:
            found.update(f"{n}/{c}" for c in self.entries(posixpath.join(real, n)) if os.path.normcase(c) in inits)
        return sorted(found)

    def blob(self, path: str) -> str:
        return self.blobs.get(path, UNTRACKED)

    def code(self, path: str) -> str:
        """The CODE ID of a Python module (module docstring, CODE AND DATA): CODE_PREFIX and the digest of its syntax
        tree (`ast.parse`) with its docstrings removed (`_without_docstrings`), dumped without line and column
        attributes, so comments, docstrings, blank lines and layout are not in it and every other token is. The source is
        the working tree's file, read once and checked against the tree's blob id (`git_blob_id`), so the id is of the
        content the tree was loaded with. A path that is no tracked `.py` file (a submodule's, an untracked or deleted
        one) keys by `blob`, and so does a source that cannot be read, no longer has the tree's blob id, or does not PARSE
        on this interpreter: its bytes are all a key can hold of it, and a file that fails to import keys like any data."""
        blob = self.blob(path)
        if not path.endswith(".py") or blob in (UNTRACKED, "DELETED") or path in self.gitlinks:
            return blob
        held = self._codes.get((path, blob))
        if held is None:
            held = blob
            try:
                source = (self.repo / path).read_bytes()
                if git_blob_id(source, len(blob)) == blob:
                    with warnings.catch_warnings():
                        warnings.simplefilter("ignore")   # a SyntaxWarning (an invalid escape) is no failure to parse
                        tree = _without_docstrings(ast.parse(source, filename=path))
                    held = CODE_PREFIX + hashlib.sha256(ast.dump(tree, include_attributes=False).encode("utf-8")).hexdigest()
            except (OSError, SyntaxError, ValueError):
                pass
            self._codes[(path, blob)] = held
        return held

    def file_id(self, path: str, as_code: bool) -> str:
        """What a key holds of one file a run read: its code id when it was read only as code, else its blob id."""
        return self.code(path) if as_code else self.blob(path)

    def owner(self, rel: str) -> str | None:
        """The tracked path a repository-relative path names: itself, the gitlink of the submodule it sits in, or —
        for a compiled module (`__pycache__/m.cpython-3xx.pyc`) — its source. None when it names none."""
        if rel in self.blobs or rel in self.dirs:
            return rel
        head, _, name = rel.rpartition("/")
        if head.rpartition("/")[2] == "__pycache__" and name.endswith(".pyc"):
            return self.owner(posixpath.join(posixpath.dirname(head), name.split(".", 1)[0] + ".py"))
        for g in self.gitlinks:
            if rel.startswith(g + "/"):
                return g
        return None

    def unfold(self, folded: str) -> str:
        """A trace record's normcase'd OS path → the repository-relative path, in the tree's own case when tracked."""
        tracked = self._folded.get(folded)
        if tracked is not None:
            return tracked
        rel = folded.replace(os.sep, "/")
        head = posixpath.dirname(rel)
        while head:  # keep a tracked directory's own case, so an untracked file under it still maps (`owner`)
            known = self._folded.get(os.path.normcase(head.replace("/", os.sep)))
            if known is not None:
                return known + rel[len(head):]
            head = posixpath.dirname(head)
        return rel


# ── the static inputs: what the trace cannot see ───────────────────────────────────────────────────────────────────


def declared_reads(text: str, header_lines: int) -> list[str]:
    header = "\n".join(text.splitlines()[:header_lines])
    return [p for m in READS_RE.finditer(header) for p in m.group(1).split()]


PS_BLOCK_COMMENT_RE = re.compile(r"<#.*?#>", re.DOTALL)


def _code(line: str) -> str:
    """A PowerShell or bash line without its comment: from the first `#` that starts a word outside quotes."""
    quote = None
    for i, c in enumerate(line):
        if quote:
            if c == quote:
                quote = None
        elif c in "'\"":
            quote = c
        elif c == "#" and (i == 0 or line[i - 1].isspace()):
            return line[:i]
    return line


def _without_names(code: str) -> str:
    """A code line without the variable NAMES it holds, which are words and never paths: its variable references
    (VAR_RE), the target of an assignment (`arch=x64`, `--flag=`), and the keyword, options and bare names of each
    bash declaration (`local -a os arch ext`). An assigned value and every command after the declaration's separator
    keep their mentions: `local f="$ROOT/scripts/x.sh"; bash y.sh` mentions both scripts."""
    code = VAR_RE.sub(" ", code)
    kept, at = [], 0
    for m in DECLARATION_RE.finditer(code):
        if m.start() < at:
            continue
        kept.append(code[at:m.start()] + " ")
        at = m.end()
        while word := DECLARATION_WORD_RE.match(code, at):
            if not DECLARED_NAME_RE.fullmatch(word.group(1)):
                kept.append(word.group(0))
            at = word.end()
    kept.append(code[at:])
    return ASSIGNED_RE.sub(" ", "".join(kept))


def _script_tokens(text: str) -> set[str]:
    """The tokens of a PowerShell or bash script's CODE: block comments (`<# … #>`), line comments and variable
    names (`_without_names`) dropped."""
    text = PS_BLOCK_COMMENT_RE.sub("", text)
    return {t for line in text.splitlines() for t in TOKEN_RE.findall(_without_names(_code(line)))}


def _logical_lines(text: str) -> list[tuple[int, str]]:
    """(first line number, code) of each logical line of a PowerShell or bash script: comments dropped as
    `_script_tokens` drops them, a line ending in `\\` (bash) or a backtick (PowerShell) joined to the next."""
    text = PS_BLOCK_COMMENT_RE.sub(lambda m: "\n" * m.group(0).count("\n"), text)
    out: list[tuple[int, str]] = []
    pending, start = "", 0
    for n, line in enumerate(text.splitlines(), 1):
        code = _code(line).rstrip()
        if not pending:
            start = n
        if code.endswith(("\\", "`")):
            pending += code[:-1] + " "
            continue
        out.append((start, pending + code))
        pending = ""
    if pending:
        out.append((start, pending))
    return out


def _segments(line: str) -> list[str]:
    """The simple commands of one logical line: split at `|`, `;`, `&&`, `||`, `&` (never the `&` of a redirection),
    parentheses and braces outside quotes, and at a command substitution (`$(`, a backtick) anywhere but inside single quotes — so the command a
    double-quoted `"$(bash x.sh)"` runs is a segment of its own."""
    segs, cur, quote, i = [], [], None, 0
    while i < len(line):
        c = line[i]
        if quote == "'":
            cur.append(c)
            if c == "'":
                quote = None
        elif c == "`" or line.startswith("$(", i):
            segs.append("".join(cur))
            cur = []
            i += 2 if c == "$" else 1
            continue
        elif quote == '"':
            cur.append(c)
            if c == '"':
                quote = None
        elif c in "'\"":
            quote = c
            cur.append(c)
        elif c == "&" and (line[i - 1:i] == ">" or line[i + 1:i + 2] == ">"):
            cur.append(c)   # a redirection (`2>&1`, `&>`), not a separator
        elif c in "|;&(){}":
            segs.append("".join(cur))
            cur = []
        else:
            cur.append(c)
        i += 1
    segs.append("".join(cur))
    return [s for s in (s.strip() for s in segs) if s]


def _command_word(segment: str) -> str:
    """The command a simple command runs: its first word past SHELL_PREFIXES and `NAME=value` assignments."""
    for word in segment.split():
        w = word.strip("'\"")
        if w in SHELL_PREFIXES or re.fullmatch(r"[A-Za-z_]\w*=\S*", word):
            continue
        return w
    return ""


class Deriver:
    """The static half of a self-test's inputs (module docstring), each file's mentions resolved once."""

    def __init__(self, tree: Tree, header_lines: int):
        self.tree, self.header_lines = tree, header_lines
        self._mentions: dict[str, tuple[set[str], set[str]]] = {}
        self._text_only: dict[str, set[str]] = {}

    def resolve(self, token: str, here: str, declared: bool = False) -> tuple[set[str], set[str]]:
        """The tracked files and directories one token names (module docstring, STATIC). A MENTIONED directory counts
        only as a bare word beside the mentioning file (`testdata`); a DECLARED one (`declared`) anywhere."""
        t = token.replace("\\", "/").strip("/")
        while t.startswith("./"):
            t = t[2:]
        if not t or t in (".", ".."):
            return set(), set()
        bare = "/" not in t and "." not in t
        bases, d = [""], here
        while d:
            bases.append(d)
            d = posixpath.dirname(d)
        files, dirs = set(), set()
        for b in bases:
            p = posixpath.normpath(posixpath.join(b, t))
            if p.startswith(".."):
                continue
            owner = self.tree.owner(p)
            if owner is None:
                continue
            if owner in self.tree.blobs:
                files.add(owner)
            elif declared or (bare and b == here):
                dirs.add(owner)
        return files, dirs

    def mentions(self, rel: str) -> tuple[set[str], set[str]]:
        if rel not in self._mentions:
            try:
                text = (self.tree.repo / rel).read_text(encoding="utf-8")
            except (OSError, UnicodeDecodeError):
                text = ""
            files, dirs = set(), set()
            here = posixpath.dirname(rel)
            for tok in _script_tokens(text):
                f, d = self.resolve(tok, here)
                files |= f
                dirs |= d
            self._mentions[rel] = (files, dirs)
        return self._mentions[rel]

    def text_only(self, rel: str) -> set[str]:
        """The scripts PowerShell or bash script `rel` declares it reads as text and never runs (`# SELF-TEST-TEXT:` on
        a header line), each CHECKED against its code (module docstring, READ AS TEXT): a ValueError unless the declaration
        names a tracked PowerShell or bash script that `rel` mentions, every simple command of `rel` that mentions it is
        a TEXT_COMMANDS command holding it as an operand, and every other command of that logical line is one too (or
        SHELL_NEUTRAL), with no reader on it that runs a command or writes a script (READER_RUNS_RE): so
        `cat x.sh | bash`, `eval "$(cat x.sh)"` and `source <(cat x.sh)` are refused with `bash x.sh`. A declaration the code does not bear out fails the
        derivation: a mention that may RUN the script is never a text read."""
        if rel in self._text_only:
            return self._text_only[rel]
        try:
            text = (self.tree.repo / rel).read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            text = ""
        declared: set[str] = set()
        for token in (p for m in TEXT_RE.finditer("\n".join(text.splitlines()[:self.header_lines]))
                      for p in m.group(1).split()):
            files, _ = self.resolve(token, "")
            if len(files) != 1 or not next(iter(files)).endswith(UNTRACED_SCRIPTS):
                raise ValueError(f"{rel}: `SELF-TEST-TEXT: {token}` names no tracked PowerShell or bash script")
            declared |= files
        stale = declared - self.mentions(rel)[0]
        if stale:
            raise ValueError(f"{rel}: `SELF-TEST-TEXT` names {', '.join(sorted(stale))}, which its code never mentions")
        here = posixpath.dirname(rel)
        for n, line in _logical_lines(text) if declared else ():
            segments = _segments(line)
            commands = [_command_word(seg) for seg in segments]
            runs = next((seg for seg, command in zip(segments, commands)
                         if command not in TEXT_COMMANDS and command not in SHELL_NEUTRAL), None)
            if runs is None and READER_RUNS_RE.search(line):
                runs = line
            for seg, command in zip(segments, commands):
                words = seg.split()
                at = next(i for i, w in enumerate(words) if w.strip("'\"") == command) if command else len(words)
                for i, word in enumerate(words):
                    hit = {f for t in TOKEN_RE.findall(VAR_RE.sub(" ", word))
                           for f in self.resolve(t, here)[0]} & declared
                    if hit and (i <= at or command not in TEXT_COMMANDS or runs is not None):
                        raise ValueError(
                            f"{rel}:{n}: `SELF-TEST-TEXT` declares {', '.join(sorted(hit))} read as text, but this "
                            f"line may run it (`{(runs or seg).strip()[:80]}`): only an operand of a command in "
                            f"TEXT_COMMANDS on a line whose every command is one, with no reader that runs or writes a "
                            f"script (READER_RUNS_RE, scripts/self_test_inputs.py), is a text read")
        self._text_only[rel] = declared
        return declared

    def closure(self, test: str) -> set[str]:
        """Every tracked file `static` reaches, a static directory's files included: what a script self-test may RUN
        that no Python tracer sees, with the scripts it reads as text (the clock proof uses it to find the clock reads of
        the scripts it runs)."""
        files, dirs = self.static(test)
        return files.union(*(self.tree.under(d) for d in dirs))

    def static(self, test: str) -> tuple[set[str], set[str]]:
        """(files, directories) the trace cannot see for self-test `test` — its own file, the runner, its declared
        reads, and for an untraced script the closure over its mentions (module docstring)."""
        files = {test, *(r for r in RUNNER if r in self.tree.blobs)}
        dirs: set[str] = set()
        text = (self.tree.repo / test).read_text(encoding="utf-8")
        for declared in declared_reads(text, self.header_lines):
            f, d = self.resolve(declared, "", declared=True)
            if not f and not d:
                raise ValueError(f"{test}: `SELF-TEST-READS: {declared}` names no tracked file or directory")
            files |= f
            dirs |= d
        if test.endswith(UNTRACED_SCRIPTS):
            queue, seen = [test], {test}
            while queue:
                script = queue.pop()
                f, d = self.mentions(script)
                files |= f
                dirs |= d
                for p in f - seen - self.text_only(script):
                    seen.add(p)
                    if p.endswith(UNTRACED_SCRIPTS):
                        queue.append(p)
        return files, dirs


# ── the trace ──────────────────────────────────────────────────────────────────────────────────────────────────────


def install_tracer(directory: Path) -> Path:
    """Write the tracer as `sitecustomize.py` into `directory`, which `traced_env` puts first on PYTHONPATH, behind the
    clock shim (scripts/self_test_clock.py `SHIM`: it moves the clock only for a run that sets `SHIFT_ENV`)."""
    directory.mkdir(parents=True, exist_ok=True)
    (directory / "sitecustomize.py").write_text(clock.SHIM + TRACER, encoding="utf-8", newline="\n")
    return directory


def traced_env(env: dict[str, str], tracer_dir: Path, trace_out: Path, repo: Path,
               scratch: Iterable[Path | str]) -> dict[str, str]:
    """`env` for a traced run of the repository at `repo`, its trace written under `trace_out`. `scratch` names the
    directories outside the repository that are the run's own (the temp directory its processes are handed, the
    runner's scratch): a git child in any other directory outside the repository is an UNKEYED READ (OUTSIDE)."""
    env = dict(env)
    prior = env.get("PYTHONPATH")
    env["PYTHONPATH"] = str(tracer_dir) + (os.pathsep + prior if prior else "")
    env[TRACE_ENV], env[TRACE_ROOT_ENV] = str(trace_out), str(repo)
    env[TRACE_SCRATCH_ENV] = os.pathsep.join(str(d) for d in scratch)
    return env


#: ⛔ WHAT A GIT COMMAND READS (`git_reads`) — a DECLARED GRAMMAR per subcommand a traced self-test may run inside the
#: repository: which options it takes (and which of them take a value, so a value is
#: never read as an argument), what its positional arguments are, and what it reads. A subcommand, option or argument
#: form not declared here is NOT UNDERSTOOD, and its read is UNKEYED: the runner fails the self-test, never keys a
#: guess. Declared: the subcommands the self-tests run in the real checkout (`ls-files`, `rev-parse`; `ls-tree`, which
#: ci_plan.py's self-test runs on the real HEAD's tree to plan the real targets file), `log` and `grep`, cheap to model exactly, and `merge-base` and `show`
#: (toolchain.expected, which gate_host.Host.toolchain runs on the real checkout); and the four the gate's audits run on
#: the real checkout: `cat-file` (one object), `diff` and `status` (the WORKING TREE: below) and `check-ignore`.
#:
#: THE WORKING TREE. `diff` and `status` compare the working tree, the index and a commit. `Tree` holds all three: the
#: working tree's content (`content`, the tracked files and the untracked ones git does not ignore), the index's entries
#: (`index`) and the revisions (`rev`). `status` reads all three under its pathspecs (HEAD for the commit), and only in a
#: format that prints no branch (`--porcelain`, `--short`: the long format and `--branch` read the upstream's refs, which
#: no key holds); `diff` reads what its form compares (`_worktree_reads`). A submodule's checkout is no part of `Tree`
#: (its gitlink is the index's commit), so a working-tree read whose pathspecs cover a gitlink is UNKEYED unless it says
#: `--ignore-submodules` (all).
#:
#: CHECK-IGNORE. `check-ignore <path>…` answers from the `.gitignore` of each directory from the root to each path's
#: own (`file` reads, present or absent) and, without `--no-index`, from whether the path is in the index (`index`);
#: `.git/info/exclude` and `core.excludesFile` are git's configuration, which no key holds, as `config` reads. Its
#: `--stdin` form names its paths where no trace sees them: undeclared.
#:
#: HISTORY. A command that reads history (`log`, `rev-parse <rev>`, a `<rev>:<path>`) answers from COMMITS, which no
#: working-tree key holds, and a ref moves on every commit. Its read is keyed by what it names: each REVISION it
#: reads, resolved to its object id (`rev:<expression>`, `Tree.revision`; `HEAD` when a history command names none).
#: Objects are immutable, so a PASS reused while every named revision resolves to the same object is sound: `rev-parse
#: HEAD` re-runs on every new commit, `log -- <path>` re-runs when HEAD moves, `<rev>:<path>` when that blob changes.
@dataclass(frozen=True)
class GitGrammar:
    """One subcommand's declared form. `reads`: "nothing" (git's configuration, not the tracked tree), "paths" (the
    tracked names under its pathspecs), "content" (the names and their content), "history" (the revisions it names:
    `rev:` keys; its `location_flags` alone read nothing). `positionals`: "pathspecs", "revisions", "key" (a
    configuration name or pattern, or one remote's name: exactly one, or as many as its read mode takes), or "pattern"
    (grep: its first positional is a PATTERN unless `-e` gives it). `verb`: the one sub-subcommand modelled, which must
    be the first positional (`remote get-url`); "" for none. `modes`: for a "key" subcommand, each READ mode flag with
    the fewest and most positionals it takes (`config --get-regexp <pattern> [<value-pattern>]`, `config --list`); with
    no mode flag it takes exactly one (`config <name>`, an implicit `--get`), or "tree-ish" (`ls-tree`: exactly one revision, then pathspecs that
    narrow what it lists of that revision's tree, so they parse but key nothing). A second positional with no mode is a
    value WRITTEN, and every writing flag (`--add`, `--unset`, `--replace-all`, `--edit`, …) is undeclared, so a write
    is never keyed. `positionals` "object" (`cat-file`): one revision, after an object type for the typed form
    (`cat-file blob <rev>`). `reads` "worktree" (`diff`, `status`) and "ignore" (`check-ignore`): THE WORKING TREE and
    CHECK-IGNORE above."""
    reads: str
    positionals: str
    verb: str = ""
    modes: tuple[tuple[str, int, int], ...] = ()
    required: frozenset[str] = frozenset()     # one of these must be given (`status`: a format that prints no branch)
    flags: frozenset[str] = frozenset()        # options with no value
    valued: frozenset[str] = frozenset()       # options with a value: `--x=v`, or `--x v` / `-x v` (the next word)
    content_flags: frozenset[str] = frozenset()   # flags that make a "paths" read a "content" one
    location_flags: frozenset[str] = frozenset()  # flags that ask only for the repository's location
    optional: frozenset[str] = frozenset()     # flags that also take `=<value>` in the same word (`--short=7`)
    count_flags: bool = False                  # `-<N>` (log's `-1`)


GIT_GRAMMAR = {
    "ls-files": GitGrammar(
        "paths", "pathspecs",
        flags=frozenset({"-z", "-c", "--cached", "-o", "--others", "--exclude-standard", "--full-name",
                         "--error-unmatch", "--directory", "--no-empty-directory"}),
        content_flags=frozenset({"-s", "--stage", "-m", "--modified", "-d", "--deleted"})),
    "rev-parse": GitGrammar(
        "history", "revisions",
        flags=frozenset({"--verify", "--quiet", "-q", "--short", "--abbrev-ref", "--symbolic-full-name"}),
        optional=frozenset({"--short", "--abbrev-ref"}),
        location_flags=frozenset({"--show-toplevel", "--absolute-git-dir", "--git-dir", "--git-common-dir",
                                  "--show-prefix", "--show-cdup", "--is-inside-work-tree", "--is-bare-repository",
                                  "--is-inside-git-dir", "--path-format=absolute", "--path-format=relative"})),
    "ls-tree": GitGrammar(   # a revision's tree: immutable, so keyed by the revision it names, as `rev-parse` is
        "history", "tree-ish",
        flags=frozenset({"-r", "-t", "-d", "-z", "-l", "--long", "--name-only", "--name-status", "--object-only",
                         "--full-name", "--full-tree"})),
    # `merge-base <a> <b>` and `show <rev>:<path>`: a function of the objects their revisions name, so keyed by them as
    # `rev-parse` is (toolchain.expected reads the merge base with origin/main and the manifest at it).
    "merge-base": GitGrammar("history", "revisions", flags=frozenset({"--all"})),
    "show": GitGrammar("history", "revisions", flags=frozenset({"--no-color", "--no-patch", "-s"}),
                       valued=frozenset({"--format", "--pretty"})),
    "log": GitGrammar(
        "history", "revisions",
        flags=frozenset({"--oneline", "--no-merges", "--reverse", "--first-parent", "-p", "--stat", "--name-only",
                         "--name-status", "--no-color", "--no-decorate"}),
        valued=frozenset({"--format", "--pretty", "-n", "--max-count", "--skip"}), count_flags=True),
    "config": GitGrammar(   # a READ of git's configuration, not the tracked tree; every writing form is undeclared
        "nothing", "key",
        modes=(("--get", 1, 2), ("--get-all", 1, 2), ("--get-regexp", 1, 2), ("--list", 0, 0), ("-l", 0, 0)),
        flags=frozenset({"--get", "--get-all", "--get-regexp", "--list", "-l", "--global", "--local", "--system",
                         "--worktree", "--bool", "--int", "--path", "-z", "--null", "--show-origin", "--show-scope",
                         "--name-only", "--includes", "--no-includes"})),
    "remote": GitGrammar(   # `remote get-url <name>`: the remote's URL, a read of git's configuration as `config` is
        "nothing", "key", verb="get-url", flags=frozenset({"--push", "--all"})),
    "cat-file": GitGrammar(   # one object: its existence, type, size or content; `--batch*` read stdin, undeclared;
        "history", "object", flags=frozenset({"-e", "-t", "-s", "-p"})),   # `:[<stage>:]<path>`, the index's entry
    "diff": GitGrammar(
        "worktree", "revisions",
        flags=frozenset({"--cached", "--staged", "--name-only", "--name-status", "--no-renames", "-z", "--stat",
                         "--numstat", "--shortstat", "--no-color", "--quiet", "--exit-code", "-p", "--patch",
                         "--no-patch", "--no-ext-diff", "--no-textconv", "--ignore-submodules", "--full-index",
                         "--binary", "-R", "-M", "--find-renames"}),   # rename detection reads only the two sides
        valued=frozenset({"--diff-filter", "--unified", "--src-prefix", "--dst-prefix"}),
        optional=frozenset({"--ignore-submodules", "--find-renames"}), count_flags=True),
    "status": GitGrammar(
        "worktree", "pathspecs", required=frozenset({"--porcelain", "-s", "--short"}),
        flags=frozenset({"--porcelain", "-s", "--short", "-z", "--no-renames", "--ignore-submodules", "-uno",
                         "-unormal", "-uall", "--untracked-files"}),
        optional=frozenset({"--porcelain", "--untracked-files", "--ignore-submodules"})),
    "check-ignore": GitGrammar(
        "ignore", "pathspecs", flags=frozenset({"-q", "--quiet", "-v", "--verbose", "-n", "--non-matching", "-z",
                                                "--no-index"})),
    "grep": GitGrammar(
        "content", "pattern",
        flags=frozenset({"-n", "-l", "-L", "-c", "--count", "-i", "-w", "-v", "-E", "-F", "-G", "-P", "-I", "-z", "-q",
                         "-h", "-H", "--name-only", "--full-name", "--no-color", "--line-number"}),
        valued=frozenset({"-e", "--max-depth"})),
}
#: git's own global options that change nothing a command reads; any other global option (`--git-dir`, `--work-tree`,
#: `--literal-pathspecs`, a `-C` after another option, which the tracer does not follow) is not understood.
GIT_GLOBAL_INERT = frozenset({"--no-pager", "-p", "--paginate", "-P", "--no-optional-locks", "--no-replace-objects",
                              "--no-advice"})
GIT_GLOBAL_VALUED = frozenset({"-c"})
#: A git invocation that is no subcommand and reads nothing of the repository.
GIT_GLOBAL_QUERIES = frozenset({"--version", "--exec-path", "--html-path", "--man-path", "--info-path"})
#: Pathspec magic modelled EXACTLY (`_pathspec`): `top` (`:/`), from the root; `glob` and the default, a wildcard
#: narrowed to its literal prefix's directory; `literal`, no wildcard; `exclude` (`:!`, `:^`), which narrows nothing,
#: so the key is the positive pathspecs' (a superset of the read by meaning). Any other (`icase`, `attr:…`) is unkeyed.
PATHSPEC_MAGIC = frozenset({"top", "glob", "literal", "exclude"})
PATHSPEC_SHORT = {"/": "top", "!": "exclude", "^": "exclude"}
WILDCARDS = "*?["
DRIVE_RE = re.compile(r"[A-Za-z]:")
COUNT_RE = re.compile(r"-[0-9]+")
#: `diff`'s count flags are its context width (`-U0`); `log`'s, its count (`-1`).
DIFF_COUNT_RE = re.compile(r"-U[0-9]*")
#: The object types `cat-file <type> <object>` names.
OBJECT_TYPES = frozenset({"blob", "tree", "commit", "tag"})
#: An index object (gitrevisions `:[<n>:]<path>`): the entry of `path` at stage n (0 when none is given). The path is
#: from the top of the tree unless it begins `./` or `../`, which are from the directory git runs in.
INDEX_OBJECT_RE = re.compile(r":(?:[0-3]:)?(?P<path>.+)")
#: Every form of `--ignore-submodules` that leaves a submodule's checkout unread (`all`, its default).
IGNORE_SUBMODULES_ALL = frozenset({"--ignore-submodules", "--ignore-submodules=all"})


@dataclass(frozen=True)
class UnkeyedRead:
    """A read the trace cannot place inside the repository (`git_reads`, `read_trace`): a DEFECT of the self-test (it
    reads outside its scratch) or a gap here (a form `git_reads` does not model). Never keyed: the runner fails the
    self-test with UNKEYED_READ and records no PASS."""
    what: str     # the read as recorded: `git <argv>`, or a trace record
    where: str    # its repository directory ("." the root); a git child outside the run's own directories: that directory
    why: str

    def __str__(self) -> str:
        return f"`{self.what}` in {self.where}: {self.why}"


#: The label of the runner's red for an unkeyed read (scripts/self_tests.py), greppable.
UNKEYED_READ = "UNKEYED READ"
#: Why a git child outside the run's own directories is one, on every host: the same string is an absolute path on one
#: host and a path inside the repository on another, so a self-test that runs git there has a verdict per host.
OUTSIDE = ("it runs outside the repository and outside the run's scratch (the temp directory a self-test is handed), "
           "in whatever that path is on this host")


def repo_path(path: str, where: str, root: Path) -> str | None:
    """The repository-relative POSIX path a git path argument names, given from repository directory `where` of the
    repository at `root`, or None when it names no place inside the repository. An absolute path (`/…`, `X:/…`,
    `X:\\…`) inside the root is made relative to it; None for one outside the root, on another drive or UNC, a
    drive-relative one (`X:x`), one that climbs past the top (`../..`), and on POSIX one with a backslash (git's glob
    escape). The caller makes None an UNKEYED read: a key no tracked file can appear under never changes."""
    if "\\" in path:
        if os.sep != "\\":
            return None
        path = path.replace("\\", "/")   # git for Windows takes either separator
    base = where
    drive = os.name == "nt" and DRIVE_RE.match(path)
    if drive or posixpath.isabs(path):
        if drive and path[2:3] != "/":
            return None
        try:
            path = os.path.relpath(os.path.normpath(path), os.path.normpath(root)).replace(os.sep, "/")
        except ValueError:
            return None
        base = ""
    p = posixpath.normpath(posixpath.join(base, path))
    if p == ".." or p.startswith("../") or posixpath.isabs(p) or DRIVE_RE.match(p):
        return None
    return "" if p == "." else p


def _pathspec(spec: str) -> tuple[frozenset[str], str] | None:
    """A pathspec's magic words and pattern (`:(top,glob)x`, `:/x`, `:!x`, `x`), or None for a form not parsed."""
    if not spec.startswith(":"):
        return frozenset(), spec
    if spec.startswith(":("):
        end = spec.find(")")
        if end < 0:
            return None
        return frozenset(m.strip() for m in spec[2:end].split(",")), spec[end + 1:]
    i, magic = 1, set()
    while i < len(spec) and spec[i] in PATHSPEC_SHORT:
        magic.add(PATHSPEC_SHORT[spec[i]])
        i += 1
    if i < len(spec) and spec[i] == ":":
        i += 1
    return frozenset(magic), spec[i:]


def _spec_read(spec: str, where: str, root: Path) -> tuple[str | None, str]:
    """(the directory a positive pathspec reads under, or None for an exclusion; "" when unkeyed with the reason)."""
    parsed = _pathspec(spec)
    if parsed is None:
        return None, f"pathspec {spec!r} is not a form git_reads parses"
    magic, pattern = parsed
    if magic - PATHSPEC_MAGIC or {"glob", "literal"} <= magic:
        return None, f"pathspec magic {', '.join(sorted(magic - PATHSPEC_MAGIC) or ['glob+literal'])} of {spec!r} is not modelled"
    if not pattern and not magic:
        return None, "an empty pathspec is not one git accepts"
    if "exclude" in magic:
        return None, ""
    if "literal" not in magic and (wild := min((pattern.find(c) for c in WILDCARDS if c in pattern), default=-1)) >= 0:
        pattern = posixpath.dirname(pattern[:wild])
    p = repo_path(pattern or ".", "" if "top" in magic else where, root)
    return (p, "") if p is not None else (None, f"pathspec {spec!r} names no place inside the repository")


def _revisions(arg: str, where: str, root: Path) -> list[str] | None:
    """The revision expressions one revision argument names, each resolvable alone (`Tree.revision`): a range's ends
    (`a..b`, `a...b`, `^a`), a `<rev>:<path>` with its path made root-relative (`./`, `../` are from `where`, as git
    resolves them). None for a form not modelled (whitespace, a path outside the repository)."""
    if not arg or any(c.isspace() for c in arg):
        return None
    if ":" in arg and not arg.startswith(":"):
        rev, _, path = arg.partition(":")
        if path.startswith(("./", "../")):
            path = repo_path(path, where, root)
            if path is None:
                return None
        elif path and repo_path(path, "", root) is None:
            return None
        return [f"{rev}:{path}"] if rev else None
    ends = [e.removeprefix("^") for e in re.split(r"\.\.\.?", arg)]
    return ends if all(ends) else None


def _ignore_reads(paths: list[str], indexed: bool, where: str, root: Path) -> list[tuple[str, str]]:
    """What `check-ignore` reads for `paths` (CHECK-IGNORE, GIT_GRAMMAR): the `.gitignore` of every directory from the
    root to each path's own, and with the index each path's entries. [] when a path names no place in the repository."""
    reads: set[tuple[str, str]] = set()
    for path in paths:
        p = repo_path(path.rstrip("/") or ".", where, root)
        if not p:   # the root itself, or outside the repository
            return []
        parts = p.split("/")
        reads.update((FILE_READ, "/".join(parts[:i] + [".gitignore"])) for i in range(len(parts)))
        if indexed:
            reads.add(("index", p))
    return sorted(reads)


def _worktree_reads(sub: str, flags: set[str], revisions: set[tuple[str, str]], specs: list[str], where: str,
                    root: Path, unkeyed: Callable[[str], "UnkeyedRead"]) -> list[tuple[str, str]] | UnkeyedRead:
    """What `diff` or `status` reads (THE WORKING TREE, GIT_GRAMMAR) under its pathspecs: `status` the working tree,
    the index and HEAD; `diff` with two revisions (or a range) only them, with one the revision and the working tree,
    with none the index and the working tree, and with `--cached` the revision (HEAD when it names none) and the index."""
    dirs: set[str] = set()
    for spec in specs:
        p, why = _spec_read(spec, where, root)
        if why:
            return unkeyed(why)
        if p is not None:
            dirs.add(p)
    dirs = dirs or {""}
    revs = sorted(r for _, r in revisions)
    cached = bool(flags & {"--cached", "--staged"})
    if sub == "diff" and len(revs) > 2:
        return unkeyed("`git diff` of more than two revisions (a combined diff) is not modelled")
    if sub == "status":
        kinds, revs = ("content", "index"), ["HEAD"]
    elif len(revs) == 2:
        if cached:
            return unkeyed("`git diff --cached` of two revisions is not a form git accepts")
        kinds = ()
    elif cached:
        kinds, revs = ("index",), revs or ["HEAD"]
    else:
        kinds = ("content",) if revs else ("content", "index")
    if "content" in kinds and not flags & IGNORE_SUBMODULES_ALL:
        tree_gitlinks = [g for g in _gitlinks(root) if any(not d or g == d or g.startswith(d + "/") for d in dirs)]
        if tree_gitlinks:
            return unkeyed(f"its pathspecs cover the submodule {tree_gitlinks[0]}, whose checkout no key holds: give "
                           f"--ignore-submodules")
    return sorted({(k, d) for k in kinds for d in dirs} | {("rev", r) for r in revs})


def _gitlinks(root: Path) -> list[str]:
    """The repository's submodule paths, from its `.gitmodules` (the working tree's: what git reads)."""
    try:
        text = (root / ".gitmodules").read_text(encoding="utf-8")
    except OSError:
        return []
    return [line.split("=", 1)[1].strip() for line in text.splitlines() if line.strip().startswith("path")
            and "=" in line]


def git_reads(args: list[str], where: str, root: Path) -> list[tuple[str, str]] | UnkeyedRead:
    """What a git command run in directory `where` (its arguments after the leading `-C <dir>`s) of the repository at
    `root` reads, by its DECLARED GRAMMAR (GIT_GRAMMAR): (kind, what) pairs — `paths`, `content` or `index` of a
    directory ("" the whole tree), `rev` of a revision expression, `file` of one path — or an UnkeyedRead for any form
    the grammar does not declare.

    THREE OUTCOMES. RESOLVED: each pathspec keys the directory it reads under (`_spec_read`: an absolute path made
    relative to the root, a wildcard narrowed to its literal prefix's directory, `scripts/spec/work*.py` reading under
    scripts/spec), each revision its object (`rev:`). THE WHOLE TREE BY MEANING: a tree-reading command with no
    pathspec, a wildcard at the root (`*.py`), only exclusions — that IS its read set, not a fallback. UNKEYED: a
    subcommand, option or argument form not declared, pathspec magic not modelled, a path outside the repository or
    past its top. A location query (`rev-parse --show-toplevel`, `--exec-path`) reads nothing."""
    unkeyed = lambda why: UnkeyedRead("git " + " ".join(args), where or ".", why)  # noqa: E731
    i = 0
    while i < len(args) and args[i].startswith("-"):
        if args[i] in GIT_GLOBAL_VALUED and i + 1 < len(args):
            i += 2
        elif args[i] in GIT_GLOBAL_INERT:
            i += 1
        elif args[i] in GIT_GLOBAL_QUERIES and i == len(args) - 1:
            return []
        else:
            return unkeyed(f"global option {args[i]} is not modelled")
    if i >= len(args):
        return []
    sub, rest = args[i], args[i + 1:]
    grammar = GIT_GRAMMAR.get(sub)
    if grammar is None:
        return unkeyed(f"subcommand {sub!r} has no declared grammar (GIT_GRAMMAR)")
    flags, positional, after, j = set(), [], None, 0
    while j < len(rest):
        a = rest[j]
        if a == "--":
            after = rest[j + 1:]
            break
        if a.startswith("-") and a != "-":
            name = a.split("=", 1)[0]
            if name in grammar.valued:
                if "=" not in a:
                    if j + 1 >= len(rest):
                        return unkeyed(f"option {a} takes a value and has none")
                    j += 1
                flags.add(name)
                if name == "-e":
                    flags.add("pattern-given")
            elif a in grammar.flags or a in grammar.content_flags or a in grammar.location_flags or (
                    grammar.count_flags and (DIFF_COUNT_RE if sub == "diff" else COUNT_RE).fullmatch(a)):
                flags.add(a)
            elif "=" in a and name in grammar.optional:
                flags.update((name, a))
            else:
                return unkeyed(f"option {a} is not declared for `git {sub}`")
        else:
            positional.append(a)
        j += 1
    if sub == "ls-files" and flags & {"-o", "--others"} and "--exclude-standard" not in flags:
        return unkeyed("`ls-files --others` without --exclude-standard lists ignored files, which no key holds")
    if grammar.required and not flags & grammar.required:
        return unkeyed(f"`git {sub}` is modelled only with one of {', '.join(sorted(grammar.required))}")
    if grammar.positionals == "object":
        if len(positional) == 2 and positional[0] in OBJECT_TYPES and not flags:
            positional = positional[1:]
        if len(positional) != 1 or after is not None:
            return unkeyed(f"`git {sub}` is modelled only as one object, or an object type and one object")
        if (m := INDEX_OBJECT_RE.fullmatch(positional[0])) is not None:
            path = m.group("path")
            p = repo_path(path, where if path.startswith(("./", "../")) else "", root)
            if not p:
                return unkeyed(f"the index object {positional[0]!r} names no path inside the repository")
            return [("index", p)]
    if grammar.reads == "ignore":
        if not positional and not after:
            return unkeyed(f"`git {sub}` with no path is not modelled")
        return _ignore_reads(positional + list(after or []), "--no-index" not in flags, where, root) or unkeyed(
            "a path it checks names no place inside the repository")
    if grammar.location_flags and flags & grammar.location_flags:
        if positional or after is not None or flags - grammar.location_flags:
            return unkeyed(f"a location query of `git {sub}` mixed with other arguments is not modelled")
        return []
    if grammar.verb:
        if not positional or positional[0] != grammar.verb:
            return unkeyed(f"`git {sub}` is modelled only as `git {sub} {grammar.verb}`")
        positional = positional[1:]
    if grammar.positionals == "key":   # a configuration read; a positional its mode does not take is a value WRITTEN
        modes = [m for m in grammar.modes if m[0] in flags]
        if len(modes) > 1:
            return unkeyed(f"`git {sub}` with two read modes ({', '.join(m[0] for m in modes)}) is not modelled")
        _, fewest, most = modes[0] if modes else ("", 1, 1)
        if not fewest <= len(positional) <= most or after is not None:
            return unkeyed(f"`git {sub}` is modelled only as a configuration read "
                           f"({modes[0][0] if modes else 'one key'}: {fewest}..{most} argument(s))")
        return []
    reads: set[tuple[str, str]] = set()
    specs = list(after or [])
    if grammar.positionals == "pathspecs":
        specs = positional + specs
    else:
        if grammar.positionals == "pattern" and "pattern-given" not in flags:
            if not positional:
                return unkeyed(f"`git {sub}` with no pattern is not modelled")
            positional = positional[1:]   # the PATTERN, never a path
        if grammar.positionals == "pattern" and positional:
            return unkeyed(f"`git {sub}` over a revision is not modelled")
        if grammar.positionals == "tree-ish":   # one revision, then pathspecs within its tree
            if not positional:
                return unkeyed(f"`git {sub}` with no revision is not modelled")
            positional, specs = positional[:1], positional[1:] + specs
        for a in positional:
            if after is None and (any(c in a for c in WILDCARDS) or a.startswith(":")):
                return unkeyed(f"{a!r} before `--` could be a revision or a pathspec: give `--`")
            revs = _revisions(a, where, root)
            if revs is None:
                return unkeyed(f"{a!r} is not a revision form git_reads models")
            reads.update(("rev", r) for r in revs)
    if grammar.reads == "worktree":
        return _worktree_reads(sub, flags, reads, specs, where, root, unkeyed)
    if grammar.reads == "history":
        if not reads:
            if sub == "rev-parse":
                return unkeyed("`git rev-parse` with no revision and no location flag is not modelled")
            reads.add(("rev", "HEAD"))
        for spec in specs:   # history under a pathspec: its commits are named by the revisions; the spec must parse
            _, why = _spec_read(spec, where, root)
            if why:
                return unkeyed(why)
        return sorted(reads)
    kind = "content" if grammar.reads == "content" or flags & grammar.content_flags else "paths"
    dirs: set[str] = set()
    for spec in specs:
        p, why = _spec_read(spec, where, root)
        if why:
            return unkeyed(why)
        if p is not None:   # None: an exclusion, which narrows nothing
            dirs.add(p)
    return sorted({(kind, d) for d in (dirs or {""})})   # no positive pathspec: the whole tree, by meaning


@dataclass(frozen=True)
class Trace:
    files: frozenset[str]          # repository-relative paths opened or run (tracked or not)
    dirs: frozenset[str]           # tracked directories listed ("" is the repository root)
    git_in_repo: frozenset[str]    # `<dir>: git <command>` for each git child run inside the repository
    git_read: frozenset[tuple[str, str]] = frozenset()   # what those commands read (`git_reads`)
    imports: frozenset[tuple[str, str]] = frozenset()    # (directory, module name) an import looked for there
    unkeyed: frozenset[UnkeyedRead] = frozenset()        # what it read that no key can hold: the runner fails it
    code: frozenset[str] = frozenset()   # tracked `files` read ONLY as Python code (M, S; module docstring CODE AND DATA)

    def saw(self, path: str) -> bool:
        return path in self.files


def _in_git_dir(rel: str) -> bool:
    return rel == ".git" or rel.startswith(".git/") or "/.git/" in rel


#: The records TRACER writes, one JSON array per line: its kind, then each field's type. Anything else on a line (a
#: record cut short by a killed process, another format) is not a record, and `read_trace` reads it as UNKEYED.
TRACE_SHAPES = {"F": (str,), "M": (str,), "D": (str,), "X": (str,), "S": (str,), "I": (str, str), "G": (str, list),
                "O": (str, list)}


def trace_record(line: str) -> list | None:
    """One trace line → its record, [kind, *fields] as TRACE_SHAPES declares it; None for a line that is not one."""
    try:
        record = json.loads(line)
    except ValueError:
        return None
    shape = TRACE_SHAPES.get(record[0]) if isinstance(record, list) and record and isinstance(record[0], str) else None
    if shape is None or len(record) != 1 + len(shape) or not all(isinstance(v, t) for v, t in zip(record[1:], shape)):
        return None
    if shape[-1] is list and not all(isinstance(a, str) for a in record[-1]):
        return None
    return record


def trace_line(*record) -> str:
    """The line TRACER writes for one record (the fixtures that plant a trace write it with this)."""
    return json.dumps(list(record)) + "\n"


def read_trace(trace_out: Path, tree: Tree) -> Trace:
    """The reads of one run's trace, each placed in the tree (TRACER's record kinds). A record this cannot place — a
    git command `git_reads` does not model, a git child outside the run's own directories (`O`), a line that is not
    one whole record (`trace_record`) — is an UnkeyedRead, never dropped."""
    files, dirs, git, git_read, imports, unkeyed = set(), set(), set(), set(), set(), set()
    as_code, as_data = set(), set()   # tracked files read as code (M, S) and as anything else
    for f in sorted(trace_out.glob("*.trace")):
        for line in f.read_text(encoding="utf-8").split("\n"):
            if not line:
                continue
            record = trace_record(line)
            if record is None:
                unkeyed.add(UnkeyedRead(f"trace line {line[:120]!r}", ".", "not one whole record the tracer writes"))
                continue
            kind, folded = record[0], record[1]
            if kind == "I":
                where, name = folded, record[2]
                where = tree.unfold(where.rstrip(os.sep)) if where not in ("", ".") else ""
                if not _in_git_dir(where):  # kept when empty: a file can appear there
                    imports.add((where, name))
            elif kind == "O":
                unkeyed.add(UnkeyedRead(f"git {' '.join(record[2])}", folded, OUTSIDE))
            elif kind == "G":
                where, args = tree.unfold(folded) if folded else "", list(record[2])
                git.add(f"{where or '.'}: git {' '.join(args)}")
                read = git_reads(args, where, tree.repo)
                if isinstance(read, UnkeyedRead):
                    unkeyed.add(read)
                else:
                    git_read.update(read)
            else:
                rel = tree.unfold(folded.rstrip(os.sep)) if folded not in ("", ".") else ""
                if _in_git_dir(rel):
                    continue
                owner = tree.owner(rel) if rel else ""
                if owner is not None and owner in tree.blobs:
                    files.add(owner)   # a tracked file, or anything inside a submodule (its gitlink)
                    (as_code if kind in ("M", "S") else as_data).add(owner)
                elif kind == "D":
                    dirs.add(owner if owner is not None else rel)   # a tracked file appearing there changes its names
                elif "__pycache__" not in rel:
                    files.add(rel)  # looked for and not tracked: a tracked file appearing there must re-run it
    return Trace(frozenset(files), frozenset(dirs), frozenset(git), frozenset(git_read), frozenset(imports),
                 frozenset(unkeyed), frozenset(as_code - as_data))


# ── the deps of one run ────────────────────────────────────────────────────────────────────────────────────────────


@dataclass(frozen=True)
class Deps:
    """Everything one run read, with what it read: {path: blob id, its code id (`Tree.code`, CODE_PREFIX) for a file
    it read only as Python code, or UNTRACKED where it found none} and
    {`<kind>:<directory>`: Tree.digest} — `entries:d` for a directory it listed, `paths:d` for the names a git command
    listed, `content:d` for a STATIC directory input or a git command that read content (`content:` is the whole
    tree), `rev:<expression>` for a revision a history read named (its object id) — and {directory: {"names": the module names an import looked for there, "found": `Tree.importable`}}, the
    IMPORT KEY: the entries of a searched directory that could answer one of those names, so a new or removed module,
    package or extension of an imported name re-runs the run, and an unrelated new file beside them does not."""
    files: dict[str, str]
    trees: dict[str, str]
    imports: dict[str, dict[str, list[str]]]

    @classmethod
    def of(cls, tree: Tree, files: set[str], seen: set[tuple[str, str]] = frozenset(),
           imported: set[tuple[str, str]] = frozenset(), code: Iterable[str] = frozenset()) -> "Deps":
        """`files` read, directories `seen` as (kind, directory) pairs — a `content` read of a single tracked file
        is that file, and a `file` read (FILE_READ) is that path, present or not — and modules `imported` as
        (directory, name) pairs. A file of `code` (read only as code: `Trace.code`, less what the caller knows was
        read as data) is keyed by its code id, every other by its blob id."""
        files = set(files) | {d for kind, d in seen if (kind == "content" and d in tree.blobs) or kind == FILE_READ}
        tree.resolve(d for kind, d in seen if kind == "rev")
        trees = {f"{kind}:{d}": tree.digest(kind, d) for kind, d in seen
                 if not (kind == "content" and d in tree.blobs) and kind != FILE_READ}
        names: dict[str, set[str]] = {}
        for d, name in imported:
            names.setdefault(d, set()).add(name)
        imports = {d: {"names": sorted(n), "found": tree.importable(d, n)} for d, n in sorted(names.items())}
        code = frozenset(code) - {d for kind, d in seen if kind in ("content", FILE_READ)}
        return cls({p: tree.file_id(p, p in code) for p in sorted(files)}, dict(sorted(trees.items())), imports)

    def changed(self, tree: Tree) -> list[str]:
        """What differs on `tree` from what the run read (empty: the PASS still holds). An import key names each
        entry that appeared or went: `imports:<directory>/<entry>`."""
        out = [p for p, held in self.files.items() if tree.file_id(p, held.startswith(CODE_PREFIX)) != held]
        tree.resolve(k[4:] for k in self.trees if k.startswith("rev:"))   # every revision in one git process
        for key, digest in self.trees.items():
            kind, _, d = key.partition(":")
            if tree.digest(kind, d) != digest:
                out.append(key)
        for d, seen in self.imports.items():
            now = tree.importable(d, seen["names"])
            out += [f"imports:{posixpath.join(d, e)}" for e in sorted(set(now).symmetric_difference(seen["found"]))]
        return out

    def to_json(self) -> dict:
        return {"files": self.files, "trees": self.trees, "imports": self.imports}

    @classmethod
    def from_json(cls, data: dict) -> "Deps":
        """A record without the import key (written before it existed) raises KeyError: its run is keyed on less than
        a run now is, so it is no PASS (self_tests.py `lookup` counts it unusable and re-runs)."""
        return cls(dict(data["files"]), dict(data["trees"]),
                   {d: {"names": list(v["names"]), "found": list(v["found"])} for d, v in data["imports"].items()})


def run_deps(test: str, tree: Tree, deriver: Deriver, trace: Trace) -> Deps:
    """The Deps of one PASSED run: its trace plus its static inputs (a static directory is read whole)."""
    files, dirs = deriver.static(test)
    seen = {("entries", d) for d in trace.dirs} | {("content", d) for d in dirs} | set(trace.git_read)
    # a static file is read as data (a declaration, a mention an untraced script follows, the runner), except the
    # self-test's own file, which the trace says how it was read
    return Deps.of(tree, files | set(trace.files), seen, set(trace.imports), trace.code - (files - {test}))


def main(argv: list[str] | None = None) -> int:
    args = sys.argv[1:] if argv is None else argv
    if args[:1] == ["--self-test"]:
        return self_test()
    sys.path.insert(0, str(REPO / "scripts"))
    import self_tests  # noqa: E402 — the runner owns HEADER_LINES
    tree = Tree.load(REPO)
    deriver = Deriver(tree, self_tests.HEADER_LINES)
    for test in args:
        files, dirs = deriver.static(test)
        print(f"{test}: {len(files)} static files, {len(dirs)} directories")
        for p in sorted(files):
            print(f"  {p}")
        for d in sorted(dirs):
            print(f"  {d}/ ({len(tree.under(d))} files)")
    return 0


def self_test() -> int:
    import tempfile
    from scratch_repo import ScratchRepo  # this directory's
    fails: list[str] = []

    def check(name: str, got, want) -> None:
        print(f"  {'ok  ' if got == want else 'FAIL'} {name}" + ("" if got == want else f": got {got!r}, want {want!r}"))
        if got != want:
            fails.append(name)

    def _raises(call) -> bool:
        try:
            call()
        except (KeyError, TypeError, ValueError):
            return True
        return False

    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        planted = {
            "scripts/o/test_x.ps1": "<#\nkb/Work in a block comment\n#>\n. (Join-Path $Here 'testdata/lib.ps1')\n"
                                    "$s = Join-Path $Here 'stop.ps1'   # docs/ignored.md in a line comment\n"
                                    "Write-Host 'no kb/Work note names it'\n$t = Join-Path $Here testdata\n",
            "scripts/o/testdata/lib.ps1": "& python scripts/o/runner.py\n$d = 'data.json'\n",
            "scripts/o/stop.ps1": "exit 0\n",
            "scripts/o/runner.py": "print(1)\n",
            "scripts/o/testdata/data.json": "{}\n",
            "scripts/o/test_y.py": "#!/usr/bin/env python3\n# SELF-TEST-READS: kb/Work docs/ignored.md\nprint(1)\n",
            "scripts/o/test_z.py": "# SELF-TEST-READS: no/such/path\n",
            "scripts/o/pk/__init__.py": "",
            "scripts/o/nspkg/sub.py": "",   # a namespace package: no __init__
            "docs/ignored.md": "x\n",
            "kb/Work/n.md": "x\n",
            # READ AS TEXT: b.sh mentions the directory `fixtures`; read_a.sh only reads b.sh, run_a.sh runs it
            "scripts/t/b.sh": "ls fixtures\n",
            "scripts/t/fixtures/x.txt": "x\n",
            "scripts/t/read_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\nif grep -q x \"$ROOT/scripts/t/b.sh\"; "
                                   "then echo 'see scripts/t/b.sh'; fi\nawk '/x/ { print FILENAME }' \\\n"
                                   "    scripts/t/b.sh > \"$d/out.txt\" 2>&1\n",
            "scripts/t/run_a.sh": "#!/bin/bash\nbash \"$ROOT/scripts/t/b.sh\"\n",
            "scripts/t/both_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\ngrep x scripts/t/b.sh\n"
                                   ". scripts/t/c.sh\n",
            "scripts/t/c.sh": ". scripts/t/b.sh\n",
            "scripts/t/names.sh": "#!/bin/bash\nlocal -a os fixtures ext\nfixtures=x64\necho \"${fixtures/a/b}\"\n"
                                  "if x; then declare fixtures; fi\n",
            # a declaration drops only its names: what follows its separator, and its values, still mention
            "scripts/t/decl_then_run.sh": "#!/bin/bash\nlocal x=1; bash scripts/t/b.sh\n",
            "scripts/t/decl_subst.sh": "#!/bin/bash\nlocal out=\"$(bash scripts/t/b.sh)\"\n",
            "scripts/t/decl_and_source.sh": "#!/bin/bash\nexport A=1 && . scripts/t/b.sh\n",
            "scripts/t/decl_value.sh": "#!/bin/bash\nlocal os f=\"$ROOT/scripts/t/b.sh\"\nbash \"$f\"\n",
            # a text reader whose output something runs
            "scripts/t/pipe_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\ncat scripts/t/b.sh | bash\n",
            "scripts/t/eval_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\neval \"$(cat scripts/t/b.sh)\"\n",
            "scripts/t/procsub_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\nsource <(cat scripts/t/b.sh)\n",
            "scripts/t/awkpipe_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\n"
                                      "awk '{ print | \"bash\" }' scripts/t/b.sh\n",
            "scripts/t/copy_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\ncat scripts/t/b.sh > \"$d/y.sh\"\n"
                                   "bash \"$d/y.sh\"\n",
            "scripts/t/sourced_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\ngrep x scripts/t/b.sh\n"
                                     ". \"$ROOT/scripts/t/b.sh\"\n",
            "scripts/t/subst_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\ngrep x \"$(bash scripts/t/b.sh)\"\n",
            "scripts/t/assign_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\nf=scripts/t/b.sh\n",
            "scripts/t/awk_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\nawk '{ system($0) }' scripts/t/b.sh\n",
            "scripts/t/stale_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/b.sh\necho hi\n",
            "scripts/t/data_a.sh": "#!/bin/bash\n# SELF-TEST-TEXT: scripts/t/fixtures/x.txt\ncat scripts/t/fixtures/x.txt\n",
        }
        for rel, text in planted.items():
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_text(text, encoding="utf-8", newline="\n")
        blobs = {rel: f"blob-{i}" for i, rel in enumerate(planted)}
        blobs["tools/sub"] = "commit-1"
        tree = Tree(root, blobs, frozenset({"tools/sub"}))
        deriver = Deriver(tree, 5)
        files, dirs = deriver.static("scripts/o/test_x.ps1")
        check("arm: a PowerShell self-test's static inputs follow what its CODE mentions — beside it, below it, from "
              "the root, through the scripts it reaches — never a comment, and a mentioned directory only as a bare "
              "word beside it", (sorted(files), sorted(dirs)),
              (["scripts/o/runner.py", "scripts/o/stop.ps1", "scripts/o/test_x.ps1", "scripts/o/testdata/data.json",
                "scripts/o/testdata/lib.ps1"], ["scripts/o/testdata"]))
        files, dirs = deriver.static("scripts/o/test_y.py")
        check("arm: a Python self-test's static inputs are its own file and its declared reads (the trace sees the "
              "rest)", (sorted(files), sorted(dirs)), (["docs/ignored.md", "scripts/o/test_y.py"], ["kb/Work"]))
        try:
            deriver.static("scripts/o/test_z.py")
            check("arm: a declared read that names nothing tracked is an error, never an empty set", "derived", "raised")
        except ValueError as e:
            check("arm: a declared read that names nothing tracked is an error, never an empty set",
                  "no/such/path" in str(e), True)
        files, dirs = deriver.static("scripts/t/read_a.sh")
        check("arm: READ AS TEXT - a script a self-test only reads (grep, awk over a continued line) or names in a "
              "message is an input as itself, and the directory IT mentions is not",
              (sorted(files), sorted(dirs)), (["scripts/t/b.sh", "scripts/t/read_a.sh"], []))
        check("arm: READ AS TEXT - a script a self-test RUNS (`bash \"$ROOT/...\"`, a variable-led path) contributes "
              "what it mentions", deriver.static("scripts/t/run_a.sh"),
              ({"scripts/t/b.sh", "scripts/t/run_a.sh"}, {"scripts/t/fixtures"}))
        check("arm: a variable NAME is never a mentioned directory - declared, assigned or referenced",
              deriver.static("scripts/t/names.sh"), ({"scripts/t/names.sh"}, set()))
        check("arm: READ AS TEXT - a script read here but run through another script it runs is followed",
              deriver.static("scripts/t/both_a.sh")[1], {"scripts/t/fixtures"})
        for planted_test in ("scripts/t/decl_then_run.sh", "scripts/t/decl_subst.sh", "scripts/t/decl_and_source.sh",
                             "scripts/t/decl_value.sh"):
            check(f"arm: a declaration drops only its names - the command after its separator, or its value, still "
                  f"mentions what it runs ({planted_test})", deriver.static(planted_test),
                  ({"scripts/t/b.sh", planted_test}, {"scripts/t/fixtures"}))
        for name, planted_test, says in (("sourced", "scripts/t/sourced_a.sh", "sourced_a.sh:4"),
                                         ("read into a pipe that runs it", "scripts/t/pipe_a.sh", "pipe_a.sh:3"),
                                         ("read into an eval", "scripts/t/eval_a.sh", "eval_a.sh:3"),
                                         ("read into a sourced process substitution", "scripts/t/procsub_a.sh",
                                          "procsub_a.sh:3"),
                                         ("read by an awk that prints into a command", "scripts/t/awkpipe_a.sh",
                                          "awkpipe_a.sh:3"),
                                         ("copied into a script", "scripts/t/copy_a.sh", "copy_a.sh:3"),
                                         ("run in a command substitution inside quotes", "scripts/t/subst_a.sh",
                                          "subst_a.sh:3"),
                                         ("assigned", "scripts/t/assign_a.sh", "assign_a.sh:3"),
                                         ("read by an awk that can run a command", "scripts/t/awk_a.sh", "awk_a.sh:3"),
                                         ("never mentioned", "scripts/t/stale_a.sh", "never mentions"),
                                         ("not a script", "scripts/t/data_a.sh", "no tracked PowerShell or bash")):
            try:
                got = Deriver(tree, 5).static(planted_test)
            except ValueError as e:
                got = says in str(e) or str(e)
            check(f"arm: READ AS TEXT - a declaration whose script is {name} fails the derivation, never narrows it",
                  got, True)
        check("arm: a compiled module counts as its source, and a path inside a submodule as its gitlink",
              (tree.owner("scripts/o/__pycache__/runner.cpython-314.pyc"), tree.owner("tools/sub/skills/x.py")),
              ("scripts/o/runner.py", "tools/sub"))

        deps = Deps.of(tree, {"scripts/o/runner.py", "scripts/o/new.txt"}, {("entries", "kb/Work"), ("content", "docs")})
        whole = Deps.of(tree, set(), {("content", "")})
        names = Deps.of(tree, set(), {("paths", "kb")})
        check("arm: an unchanged tree changes nothing", (deps.changed(tree), whole.changed(tree), names.changed(tree)),
              ([], [], []))
        planted_tree = lambda **more: Tree(root, {**blobs, **more}, frozenset({"tools/sub"}))  # noqa: E731
        edited = planted_tree(**{"scripts/o/runner.py": "blob-edited"})
        added = planted_tree(**{"kb/Work/m.md": "blob-new"})
        appeared = planted_tree(**{"scripts/o/new.txt": "blob-new"})
        deeper = planted_tree(**{"docs/sub/new.md": "blob-new"})
        check("arm: an edited input, a new file in a listed directory, a tracked file where the run found none and a "
              "new file anywhere under a directory read whole each invalidate the PASS",
              (deps.changed(edited), deps.changed(added), deps.changed(appeared), deps.changed(deeper)),
              (["scripts/o/runner.py"], ["entries:kb/Work"], ["scripts/o/new.txt"], ["content:docs"]))
        check("arm: a git command that read the whole tree's content re-runs on any edit; one that listed names "
              "re-runs on a new name under its pathspec, never on an edit",
              (whole.changed(edited), names.changed(edited), names.changed(added)),
              (["content:"], [], ["paths:kb"]))
        posix_root, outside = root.as_posix(), (root.parent / "elsewhere").as_posix()

        def outcome(argv: list[str], where: str = ""):
            got = git_reads(argv, where, root)
            return ("UNKEYED", got.what, got.where) if isinstance(got, UnkeyedRead) else got
        check("arm: THREE OUTCOMES, RESOLVED — by the declared grammar: an absolute path inside the repository made "
              "relative to it, literal or wildcard, with either separator; `:(top)`/`:/` from the root, `:(literal)` "
              "literal, an exclusion narrowing nothing; an ls-files positional is a pathspec; an option's value never "
              "an argument; a revision (`rev-parse`, `log`, `ls-tree`'s tree-ish, its paths keying nothing) keyed by "
              "what it names, `HEAD` for a log naming none; grep's pattern never a path (kb/Work PB5227 review round 2)",
              [outcome(c, w) for c, w in (
                  (["ls-files", "--", f"{posix_root}/scripts/*.py"], ""),
                  (["ls-files", "-z", "--", str(root / "docs")], "scripts"),
                  (["ls-files", "--", ":(top)scripts/o"], "docs"),
                  (["ls-files", "--", ":/docs"], "scripts"),
                  (["ls-files", "--", ":(literal)scripts/o*"], ""),
                  (["ls-files", "--", "scripts", ":!scripts/o"], ""),
                  (["ls-files", "-z", "scripts/o"], ""),
                  (["-c", "core.quotePath=false", "ls-files", "-z", "--", ".github/"], ""),
                  (["ls-files", "-s", "--", "src/", "tests/"], ""),
                  (["ls-files", "-o", "--exclude-standard", "--", "x"], "docs"),
                  (["grep", "-n", "kb/Work/.*md"], ""),
                  (["grep", "-l", "-e", "kb/Work", "--", "docs"], ""),
                  (["rev-parse", "HEAD"], ""), (["rev-parse", "--short", "origin/main"], ""),
                  (["rev-parse", "--verify", "--quiet", "abc^{tree}"], ""), (["rev-parse", "HEAD:./x"], "docs"),
                  (["log", "--format=%H", "--", "scripts/x.py"], ""), (["log", "-1", "--format", "%s", "a..b"], ""),
                  (["ls-tree", "-r", "-z", "--full-tree", "HEAD^{tree}"], ""),
                  (["ls-tree", "--name-only", "HEAD", "docs", "scripts/x.py"], ""))],
              [[("paths", "scripts")], [("paths", "docs")], [("paths", "scripts/o")], [("paths", "docs")],
               [("paths", "scripts/o*")], [("paths", "scripts")], [("paths", "scripts/o")], [("paths", ".github")],
               [("content", "src"), ("content", "tests")], [("paths", "docs/x")],
               [("content", "")], [("content", "docs")],
               [("rev", "HEAD")], [("rev", "origin/main")], [("rev", "abc^{tree}")], [("rev", "HEAD:docs/x")],
               [("rev", "HEAD")], [("rev", "a"), ("rev", "b")],
               [("rev", "HEAD^{tree}")], [("rev", "HEAD")]])
        check("arm: THE WORKING TREE, CHECK-IGNORE and one OBJECT, by the declared grammar — status reads the working "
              "tree, the index and HEAD under its pathspecs; diff with two revisions or a range reads them, with one the "
              "revision and the working tree, with none the index and the working tree, with --cached the index and "
              "HEAD; check-ignore reads the .gitignore of each directory to the path and, without --no-index, its index "
              "entry; cat-file one object, typed or not, an index object (`:<path>`, `:<n>:./<path>`) its index "
              "entry; rename detection (`-M`, `--find-renames`) reads nothing more; global `-c` options read nothing",
              [outcome(c, w) for c, w in (
                  (["status", "--porcelain", "--", "src", ":(exclude)src/x"], ""),
                  (["-c", "core.quotepath=false", "diff", "--name-only", "-z", "a...b"], ""),
                  (["diff", "-U0", "--no-renames", "--diff-filter=AM", "a", "b", "--", "kb"], ""),
                  (["diff", "--name-only", "HEAD", "--", "docs"], ""),
                  (["diff", "--name-only", "--diff-filter=U", "--", "docs"], ""),
                  (["diff", "--cached", "--name-only"], ""),
                  (["check-ignore", "-q", "x/y.txt"], "docs"), (["check-ignore", "--no-index", "-q", "a.txt"], ""),
                  (["cat-file", "-e", "HEAD:docs/x"], ""), (["cat-file", "blob", "abc"], ""),
                  (["cat-file", "blob", ":conformance/a b.cpy"], "docs"), (["cat-file", "-e", ":2:./y"], "docs"),
                  (["-c", "diff.autoRefreshIndex=false", "-c", "diff.renameLimit=0", "diff", "-M", "--name-status",
                    "-z", "a", "HEAD"], ""), (["diff", "--find-renames=50%", "--name-only", "HEAD"], ""))],
              [[("content", "src"), ("index", "src"), ("rev", "HEAD")], [("rev", "a"), ("rev", "b")],
               [("rev", "a"), ("rev", "b")], [("content", "docs"), ("rev", "HEAD")],
               [("content", "docs"), ("index", "docs")], [("index", ""), ("rev", "HEAD")],
               [("file", ".gitignore"), ("file", "docs/.gitignore"), ("file", "docs/x/.gitignore"),
                ("index", "docs/x/y.txt")], [("file", ".gitignore")],
               [("rev", "HEAD:docs/x")], [("rev", "abc")], [("index", "conformance/a b.cpy")], [("index", "docs/y")],
               [("rev", "HEAD"), ("rev", "a")], [("content", ""), ("rev", "HEAD")]])
        check("arm: THREE OUTCOMES, NOTHING OR THE WHOLE TREE BY MEANING — a location query reads nothing; no pathspec, "
              "a wildcard at the root and only exclusions read the whole tree: that is the read set, not a fallback",
              [outcome(c, w) for c, w in (
                  (["rev-parse", "--show-toplevel"], "docs"), (["--exec-path"], ""),
                  (["rev-parse", "--path-format=absolute", "--git-common-dir"], ""),
                  (["config", "--global", "user.name"], ""), (["remote", "get-url", "origin"], ""),
                  (["config", "--get-regexp", r"^url\..*\.(push)?insteadof$"], ""),
                  (["config", "--get", "branch.x.remote", "^o"], ""), (["config", "--get-all", "remote.o.url"], ""),
                  (["config", "--list", "--show-origin", "--local"], ""), (["config", "-l"], ""),
                  (["remote", "get-url", "--push", "--all", "origin"], ""),
                  (["ls-files", "-z"], ""), (["ls-files", "--", f"{posix_root}/*.md"], "docs"),
                  (["ls-files", "--", "../*.py"], "docs"), (["ls-files", "--", ":!docs"], ""))],
              [[], [], [], [], [], [], [], [], [], [], [], [("paths", "")], [("paths", "")], [("paths", "")], [("paths", "")]])
        unkeyed_rows = [
            (["ls-files", "--", f"{outside}/scripts"], ""), (["ls-files", "--", f"{outside}/*.py"], ""),
            (["ls-files", "--", "../../x"], "docs"), (["ls-files", "--", "/*.py"], ""),
            (["ls-files", "--", "//server/share/x"], ""), (["rev-parse", "HEAD:../x"], ""),
            (["ls-files", "--", ":(icase)docs"], ""), (["ls-files", "--", ":(attr:x)docs"], ""),
            (["ls-files", "--", ":(glob,literal)docs"], ""), (["ls-files", "--", ""], ""),
            (["fetch", "origin", "main"], ""), (["diff", "--no-index", "a", "b"], ""), (["--git-dir=x", "status"], ""),
            (["status"], ""), (["status", "--porcelain", "-b"], ""), (["cat-file", "--batch-check"], ""),
            (["cat-file", "-p", "a", "b"], ""), (["cat-file", "blob", ":../../x"], "docs"), (["cat-file", "-e", ":"], ""),
            (["check-ignore", "--stdin"], ""), (["check-ignore", "-q"], ""),
            (["check-ignore", "--", "../../x"], "docs"), (["diff", "a", "b", "c"], ""),
            (["diff", "--cached", "a", "b"], ""), (["diff", "-c", "HEAD"], ""), (["diff", "--", ":(icase)x"], ""),
            (["-c", "a=b", "-C", "x", "status"], ""),
            (["ls-files", "--", "a\\b"] if os.sep == "/" else ["ls-files", "--", "E:x"], ""),
            # one undeclared option per declared subcommand, and each argument form the grammar refuses
            (["ls-files", "--with-tree", "HEAD", "x"], ""), (["ls-files", "-o", "--", "x"], ""),
            (["rev-parse", "--git-path", "x"], ""), (["rev-parse"], ""), (["rev-parse", "--show-toplevel", "HEAD"], ""),
            (["log", "--since=1.day", "HEAD"], ""), (["log", "-n"], ""), (["log", "*.py"], ""),
            (["grep", "-f", "patterns.txt"], ""), (["grep", "foo", "HEAD"], ""), (["grep"], ""),
            (["ls-tree", "-r"], ""), (["ls-tree", "--format=%(path)", "HEAD"], ""), (["ls-tree", "HEAD", "../x"], ""),
            (["config", "user.name", "x"], ""), (["config", "--unset", "user.name"], ""),
            (["remote", "-v"], ""), (["remote", "add", "x", "y"], ""), (["remote", "get-url"], ""),
            (["remote", "get-url", "--expire", "origin"], ""),
            (["config", "--get-regexp"], ""), (["config", "--list", "x"], ""), (["config", "--get", "--list", "x"], ""),
            (["config", "--add", "a.b", "c"], ""), (["config", "--unset-all", "a.b"], ""),
            (["config", "--file", "f", "--list"], ""), (["config", "--get", "a", "b", "c"], ""),
            (["symbolic-ref", "--short", "-q", "HEAD"], "")]   # the checked-out BRANCH: no tree content, no key
        check("arm: THREE OUTCOMES, UNKEYED — a path outside the repository, past its top or UNC, pathspec magic not "
              "modelled, an empty pathspec, a subcommand with no declared grammar, a global option not modelled, a "
              "drive-relative path (Windows) or a backslash (POSIX), and for each declared subcommand an undeclared "
              "option or argument form, is an UnkeyedRead carrying its command and directory, never a key (the owner "
              "2026-11-10; kb/Work PB5227 review round 2)",
              [outcome(c, w) for c, w in unkeyed_rows],
              [("UNKEYED", "git " + " ".join(c), w or ".") for c, w in unkeyed_rows])
        check("arm: Tree.under refuses a path that is not repository-relative (an outside path's key would never "
              "change), at the call", [_raises(lambda d=d: tree.under(d)) for d in ("../x", posix_root + "/scripts",
                                                                                     "a\\b", "/x", "x/")],
              [True] * 5)
        # A HISTORY READ is keyed by the objects its revisions name (GIT_GRAMMAR, HISTORY): a new commit re-runs a
        # `HEAD` read, and a `<rev>:<path>` read only when that blob changes.
        hist = ScratchRepo.init(root / "history")
        hist.commit("one", {"a.txt": "a\n", "b.txt": "b\n"})
        hist_tree = lambda: Tree.load(hist.path)  # noqa: E731
        history = Deps.of(hist_tree(), set(), {("rev", "HEAD"), ("rev", "HEAD:a.txt"), ("rev", "no-such-ref")})
        hist.commit("two", {"b.txt": "b2\n"})
        after_b = history.changed(hist_tree())
        hist.commit("three", {"a.txt": "a2\n"})
        check("arm: a history read is keyed by its revisions' objects: unchanged on the same tree, a new commit re-runs "
              "a HEAD read, a `HEAD:a.txt` read re-runs only when a.txt changes; a revision that names nothing is `-`",
              (Deps.of(hist_tree(), set(), {("rev", "no-such-ref")}).trees, after_b, history.changed(hist_tree())),
              ({"rev:no-such-ref": UNTRACKED}, ["rev:HEAD"], ["rev:HEAD", "rev:HEAD:a.txt"]))
        # THE WORKING TREE: a `git add` moves only the index, an edit only the content; a .gitignore appearing where
        # check-ignore found none moves its `file` read
        worktree = Deps.of(hist_tree(), set(), {("index", ""), ("content", ""), ("file", "sub/.gitignore")})
        (hist.path / "a.txt").write_text("a3\n", encoding="utf-8", newline="\n")
        edited_only = worktree.changed(hist_tree())
        hist.git("add", "a.txt")
        added_too = worktree.changed(hist_tree())
        (hist.path / "sub").mkdir()
        (hist.path / "sub" / ".gitignore").write_text("x\n", encoding="utf-8", newline="\n")
        check("arm: THE WORKING TREE is keyed exactly: an edit moves the content alone, its `git add` the index too, and "
              "a .gitignore appearing where a check-ignore found none moves that read",
              (edited_only, added_too, "sub/.gitignore" in worktree.changed(hist_tree())),
              (["content:"], ["content:", "index:"], True))

        out = root / "trace-out"
        out.mkdir()
        tracer = install_tracer(root / "tracer-dir")
        child = ("import os, subprocess, sys\nopen(os.path.join('scripts', 'o', 'run' + 'ner.py')).read()\n"
                 "os.listdir('kb/Work')\nsubprocess.run([sys.executable, '-c', 'pass', 'scripts/o/stop.ps1'])\n")
        subprocess.run([sys.executable, "-c", child], cwd=root, check=True,
                       env=traced_env(dict(os.environ), tracer, out, root, ()))
        seen = read_trace(out, tree)
        check("arm: the tracer records a file opened by a built name, a directory listed and a path handed to a child "
              "process, in every Python process the self-test starts",
              (seen.saw("scripts/o/runner.py"), "kb/Work" in seen.dirs, seen.saw("scripts/o/stop.ps1"),
               len(list(out.glob("*.trace"))) >= 2), (True, True, True, True))
        # THE RECORD FORMAT (a multi-line argument must not split into several records): a child's argument holding a newline
        # (a multi-line `python -c` program) or a space (a path) is ONE record on every OS; a line that is not one whole
        # record is UNKEYED, never dropped and never read as a path
        whole = root / "trace-whole"
        whole.mkdir()
        program = "import sys\nprint('two lines')\n"
        subprocess.run([sys.executable, "-c", "import subprocess, sys\n"
                        f"subprocess.run([sys.executable, '-c', {program!r}, 'scripts/o/a b.txt', 'q\\\\\"u o'])\n"],
                       cwd=root, check=True, capture_output=True, env=traced_env(dict(os.environ), tracer, whole, root, ()))
        seen = read_trace(whole, tree)
        check("arm: a child's multi-line program, a path holding a space and an argument holding a quote are each one "
              "record (no fragment of any is a read), and nothing is unkeyed; `q\\\"u o` is the command line's hardest form, a "
              "backslash before a quote beside a space",
              (seen.saw("scripts/o/a b.txt"), [f for f in seen.files if "two lines" in f and "\n" not in f],
               any("two lines" in f and "\n" in f for f in seen.files), 'q/"u o' in {f.replace("\\", "/") for f in seen.files},
               sorted(map(str, seen.unkeyed))), (True, [], True, True, []))
        torn = root / "trace-torn"
        torn.mkdir()
        (torn / "1.trace").write_text(trace_line("F", "scripts/o/runner.py") + '["F", "scripts/o/run\n'
                                      + "F\tscripts/o/runner.py\n" + '["Q", "x"]\n' + '["G", ".", "ls-files"]\n',
                                      encoding="utf-8", newline="")
        seen = read_trace(torn, tree)
        check("arm: a record cut short, a line of the old tab format, a record of no kind and one of the wrong shape are "
              "each UNKEYED; the whole record beside them is read",
              (seen.saw("scripts/o/runner.py"), len(seen.unkeyed),
               all(u.why == "not one whole record the tracer writes" for u in seen.unkeyed)), (True, 4, True))
        # A GIT CHILD: its arguments are placed where git resolves them, and its directory is the run's own
        with tempfile.TemporaryDirectory() as run, tempfile.TemporaryDirectory() as other:
            # the run's scratch holds what the runner hands a self-test: its repositories and its temp directory
            mine, handed = os.path.join(run, "repo"), os.path.join(run, "temp")
            os.mkdir(mine)
            os.mkdir(handed)
            ScratchRepo.init(mine).write({"docs/ignored.md": "a scratch repository's own file\n"})

            def git_child(name: str, where: str, *args: str, scratch: tuple[str, ...] = (run,)) -> Trace:
                """The trace of a process that runs `git -C <where> <args>` from the repository, through the fixture,
                its temp directory the one inside the run's scratch."""
                to = root / name
                to.mkdir()
                program = (f"import sys\nsys.path.insert(0, {str(Path(__file__).resolve().parent)!r})\n"
                           f"from scratch_repo import ScratchRepo\nScratchRepo({where!r}).run(*{list(args)!r})\n")
                subprocess.run([sys.executable, "-c", program], cwd=root, check=True, capture_output=True,
                               env=traced_env({**os.environ, "TEMP": handed, "TMP": handed, "TMPDIR": handed},
                                              tracer, to, root, scratch))
                return read_trace(to, tree)

            seen = git_child("trace-git-scratch", mine, "add", "docs/ignored.md")
            check("arm: `git -C <a scratch repository> add docs/ignored.md`, run from the repository, is no read of the "
                  "repository's docs/ignored.md (git resolves the argument in the scratch repository), and a git child "
                  "in the run's scratch is no record",
                  (seen.saw("docs/ignored.md"), sorted(seen.git_in_repo), sorted(map(str, seen.unkeyed))),
                  (False, [], []))
            seen = git_child("trace-git-inside", "scripts", "-C", "o", "ls-files", "runner.py")
            check("arm: an argument of a git child run inside the repository is placed in the directory its -C pairs "
                  "name, each given from the one before it: `git -C scripts -C o ls-files runner.py` reads "
                  "scripts/o/runner.py and no runner.py of the root",
                  (seen.saw("scripts/o/runner.py"), seen.saw("runner.py"), sorted(seen.git_in_repo),
                   sorted(map(str, seen.unkeyed))),
                  (True, False, ["scripts/o: git --no-optional-locks ls-files runner.py"], []))
            seen = git_child("trace-git-outside", other, "status")
            check("arm: a git child in a directory that is neither the repository nor the run's scratch is UNKEYED, "
                  "named with its directory",
                  [(u.what, os.path.normcase(u.where), u.why) for u in seen.unkeyed],
                  [("git --no-optional-locks status", os.path.normcase(os.path.abspath(other)), OUTSIDE)])
            seen = git_child("trace-git-named", other, "status", scratch=(run, other))
            check("arm: the same child is no record once the runner names that directory among the run's scratch",
                  sorted(map(str, seen.unkeyed)), [])
            seen = git_child("trace-git-nested", os.path.join(other, "made", "up"), "status", scratch=(run, other))
            check("arm: a directory under a scratch root is the run's own, whether or not it exists",
                  sorted(map(str, seen.unkeyed)), [])
            seen = git_child("trace-git-form", "E:/wt/made-up", "status")
            check("arm: a directory of one host's form is refused on every host: where the form is absolute it is "
                  "outside the run's directories, and where it is relative it is a git command in the repository that "
                  "the grammar does not declare",
                  [u.why == OUTSIDE for u in seen.unkeyed], [os.name == "nt"])
        imports = root / "trace-imports"
        imports.mkdir()
        subprocess.run([sys.executable, "-c", "import sys\nsys.path.insert(0, 'scripts/o')\nimport runner\n"
                        "import os\nos.listdir('scripts/o/testdata')\n"], cwd=root, check=True, capture_output=True,
                       env=traced_env(dict(os.environ), tracer, imports, root, ()))
        seen = read_trace(imports, tree)
        check("arm: an import records the module file it opens, never the sys.path directory the import system "
              "caches a listing of; a listing the code makes itself is still one (kb/Work PB5227)",
              (seen.saw("scripts/o/runner.py"), sorted(seen.dirs)), (True, ["scripts/o/testdata"]))

        # THE IMPORT KEY: the names an import looked for, and the entries that could answer them
        keyed = root / "trace-import-key"
        keyed.mkdir()
        subprocess.run([sys.executable, "-c", "import sys\nsys.path.insert(0, 'scripts/o')\nimport runner, colorsys\n"
                        "try:\n    import zz_absent\nexcept ImportError:\n    pass\n"
                        "try:\n    from pk import sub_absent\nexcept ImportError:\n    pass\n"
                        "try:\n    import nspkg.absent\nexcept ImportError:\n    pass\n"   # parent not yet loaded
                        "sys.path.insert(0, 'scripts/o/Gen')\n"                    # a directory that does not exist yet
                        "try:\n    import gfoo\nexcept ImportError:\n    pass\n"],
                       cwd=root, check=True, capture_output=True, env=traced_env(dict(os.environ), tracer, keyed, root, ()))
        seen = read_trace(keyed, tree)
        gen = next(d for d, n in seen.imports if n == "gfoo" and os.path.normcase(d) == os.path.normcase("scripts/o/Gen"))
        check("arm: the tracer records each module name an import looked for in a directory inside the repository — "
              "found or not, a top-level name in each sys.path entry, a submodule in its package's directory, also one "
              "whose package `import a.b` had not loaded when the import began (review R2-1)",
              sorted(i for i in seen.imports if i[0].startswith("scripts/") and i[0] != gen
                     and i[1] in ("runner", "colorsys", "zz_absent", "pk", "sub_absent", "nspkg", "absent")),
              [("scripts/o", "colorsys"), ("scripts/o", "nspkg"), ("scripts/o", "pk"), ("scripts/o", "runner"),
               ("scripts/o", "zz_absent"), ("scripts/o/nspkg", "absent"), ("scripts/o/pk", "sub_absent")])
        keyed_deps = run_deps("scripts/o/test_y.py", tree, deriver, seen)
        check("arm: the import key holds only the entries that answer an imported name, and a package directory's "
              "`__init__` (it decides regular or namespace)",
              keyed_deps.imports["scripts/o"]["found"], ["nspkg", "pk", "pk/__init__.py", "runner.py"])
        suffix = next(s for s in IMPORT_SUFFIXES if s != ".py")
        cases = {
            "(a) an unrelated new file in a searched directory": planted_tree(**{"scripts/o/unrelated.py": "b"}),
            "(b) a new module shadowing an imported standard-library one": planted_tree(**{"scripts/o/colorsys.py": "b"}),
            "(c) a new module answering a failed import": planted_tree(**{"scripts/o/zz_absent" + suffix: "b"}),
            "(c) a new submodule answering a failed import from a package": planted_tree(
                **{"scripts/o/pk/sub_absent.py": "b"}),
            "(d) a new package directory with an imported module's name": planted_tree(
                **{"scripts/o/colorsys/__init__.py": "b"}),
            "(e) the imported module's file removed": Tree(root, {k: v for k, v in blobs.items()
                                                                if k != "scripts/o/runner.py"}, frozenset({"tools/sub"})),
            "(R2-1) a new submodule answering `import nspkg.absent`": planted_tree(**{"scripts/o/nspkg/absent.py": "b"}),
            "(R2-2) a namespace package gaining __init__": planted_tree(**{"scripts/o/nspkg/__init__.py": "b"}),
            "(R2-2) a regular package losing __init__": Tree(root, {k: v for k, v in blobs.items()
                                                                  if k != "scripts/o/pk/__init__.py"}, frozenset({"tools/sub"})),
            "(R2-2) a directory appearing where a module file is": planted_tree(**{"scripts/o/runner/x.py": "b"}),
            "(R2-5) a module in a sys.path directory created later, in its own case": planted_tree(
                **{"scripts/o/Gen/gfoo.py": "b"}),
            "(R2-5) a file whose name differs in case from the import": planted_tree(**{"scripts/o/Gen/GFOO.py": "b"}),
        }
        check("arm: an unrelated new file leaves the Deps unchanged; a new shadowing module, a new module or package "
              "answering an imported name and a removed module each change them (kb/Work PB5227)",
              {name: keyed_deps.changed(t) for name, t in cases.items()},
              {"(a) an unrelated new file in a searched directory": [],
               "(b) a new module shadowing an imported standard-library one": ["imports:scripts/o/colorsys.py"],
               "(c) a new module answering a failed import": [f"imports:scripts/o/zz_absent{suffix}"],
               "(c) a new submodule answering a failed import from a package": ["imports:scripts/o/pk/sub_absent.py"],
               "(d) a new package directory with an imported module's name": ["imports:scripts/o/colorsys",
                                                                              "imports:scripts/o/colorsys/__init__.py"],
               "(e) the imported module's file removed": ["scripts/o/runner.py", "imports:scripts/o/runner.py"],
               "(R2-1) a new submodule answering `import nspkg.absent`": ["imports:scripts/o/nspkg/absent.py"],
               "(R2-2) a namespace package gaining __init__": ["imports:scripts/o/nspkg/__init__.py"],
               "(R2-2) a regular package losing __init__": ["scripts/o/pk/__init__.py", "imports:scripts/o/pk",
                                                            "imports:scripts/o/pk/__init__.py"],   # its only file
               "(R2-2) a directory appearing where a module file is": ["imports:scripts/o/runner"],
               "(R2-5) a module in a sys.path directory created later, in its own case": [f"imports:{gen}/gfoo.py"],
               "(R2-5) a file whose name differs in case from the import": []})
        check("arm: the import key survives its record (to_json → from_json), and a record without it is no PASS",
              (Deps.from_json(json.loads(json.dumps(keyed_deps.to_json()))) == keyed_deps,
               _raises(lambda: Deps.from_json({"files": {}, "trees": {}}))), (True, True))

        # CODE AND DATA: a file read only as Python code is keyed by its syntax tree, every other read by its bytes
        def write(rel: str, text: str) -> None:
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_text(text, encoding="utf-8", newline="\n")

        code_src = '"""A module."""\nX = 1  # one\n\n\ndef f(a):\n    return a + X\n'
        code_files = {"scripts/o/mod_code.py": code_src, "scripts/o/both.py": "Y = 2\n",
                      "scripts/o/main_code.py": "import sys\n", "scripts/o/pk/res.py": "Z = 3\n",
                      "scripts/o/arg.txt": "a\n"}
        for rel, text in code_files.items():
            write(rel, text)
        bid = lambda text: git_blob_id(text.encode("utf-8"))  # noqa: E731 — the id git gives the file's bytes
        code_tree = planted_tree(**{rel: bid(text) for rel, text in code_files.items()})
        traced = root / "trace-code"
        traced.mkdir()
        subprocess.run([sys.executable, "-c", "import pkgutil, subprocess, sys\nsys.path.insert(0, 'scripts/o')\n"
                        "import mod_code, both, pk\nopen('scripts/o/both.py').read()\npkgutil.get_data('pk', 'res.py')\n"
                        "subprocess.run([sys.executable, '-X', 'utf8', 'scripts/o/main_code.py', 'scripts/o/arg.txt'])\n"],
                       cwd=root, check=True, capture_output=True, env=traced_env(dict(os.environ), tracer, traced, root, ()))
        seen = read_trace(traced, code_tree)
        check("arm: CODE AND DATA - the tracer reads a module an import loaded and the script a Python child runs as "
              "code; a module also opened as data, a file pkgutil.get_data reads and a child's other argument as data",
              (sorted(p for p in seen.code if p in code_files),
               all(seen.saw(p) for p in ("scripts/o/both.py", "scripts/o/pk/res.py", "scripts/o/arg.txt"))),
              (["scripts/o/main_code.py", "scripts/o/mod_code.py"], True))
        mod, data = "scripts/o/mod_code.py", "scripts/o/both.py"
        code_deps = Deps.of(code_tree, {mod, data}, code=seen.code)

        def edited(rel: str, text: str) -> Tree:
            write(rel, text)
            return planted_tree(**{**{r: bid(t) for r, t in code_files.items()}, rel: bid(text)})

        comment_only = edited(mod, code_src.replace("# one", "# a comment, reworded").replace("\n\n\n", "\n\n"))
        same_code = (code_deps.changed(comment_only), comment_only.code(mod) == code_tree.code(mod))
        docstring = code_deps.changed(edited(mod, code_src.replace("A module.", "A module, reworded.")))
        one_token = code_deps.changed(edited(mod, code_src.replace("a + X", "a - X")))
        broken = edited(mod, "def f(:\n").code(mod)
        stale = planted_tree(**{r: bid(t) for r, t in code_files.items()}).code(mod)   # the file no longer has that id
        write(mod, code_src)
        data_comment = code_deps.changed(edited(data, "Y = 2  # a comment\n"))
        write(data, "Y = 2\n")
        check("arm: CODE AND DATA - a comment, blank-line or docstring change to a module read as code keeps its key "
              "(owner decision: a comment-only change runs no test); one token moves it; a source that does not parse, "
              "or whose file no longer has the tree's blob id, keys by its bytes; a comment change to a file read as "
              "data moves its key",
              (same_code, docstring, one_token, broken, stale, code_deps.files[data], data_comment),
              (([], True), [], [mod], bid("def f(:\n"), bid(code_src), bid("Y = 2\n"), [data]))
        check("arm: CODE AND DATA - a code id survives its record (to_json -> from_json) and is what Deps.changed reads",
              (Deps.from_json(json.loads(json.dumps(code_deps.to_json()))) == code_deps,
               code_deps.files[mod].startswith(CODE_PREFIX)), (True, True))
    print(f"self_test_inputs.py --self-test: {'ALL GREEN' if not fails else f'{len(fails)} FAILED'}")
    return 1 if fails else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
