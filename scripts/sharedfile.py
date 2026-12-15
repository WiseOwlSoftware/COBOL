#!/usr/bin/env python3
"""sharedfile.py — THE ONE WINDOWS SHARE-RETRY RULE for files several processes read and replace.

Windows refuses to replace, remove or open a file that another process is opening, reading or replacing at that
instant, because Python opens files without FILE_SHARE_DELETE: a reader can make a writer's `os.replace` fail with
WinError 5 and an `unlink` fail with WinError 32, as on the coordination files.
The refusal lasts milliseconds, so every read, replace and remove of a shared file retries a `PermissionError` briefly,
and a refusal that outlasts the retries is raised, never swallowed.

The callers: the orchestrator's coordination files (`scripts/orchestrator/coord.py`: `read_json`, `write_json`, the
short mutex's release) and the gate settings every gate polls each second
(`scripts/pipeline/capacity.py`). One module holds the retry loop for both callers, and
`--self-test` fails on a second `PermissionError` retry loop around a file operation anywhere under `scripts/`.

A FILE ANOTHER PROCESS WRITES is waited for and read by `await_text`. The writer replaces it whole (`replace_text`, or a
temp file renamed onto the name), so a reader that sees the name sees all of the text; but the rename's own handle
holds the file for an instant after the name appears, and a plain read in that instant is refused. So a wait for the
name followed by a plain read is a race the reader loses under load, and `--self-test` fails on one anywhere under
`scripts/`: a path a wait asks about (a predicate handed to a call of any name, or a `while` loop's test, that asks
`<path>.exists()` or `os.path.exists(<path>)`) and that the same function then reads plainly.

    python scripts/sharedfile.py --self-test
"""
from __future__ import annotations

import ast
import os
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path
from typing import Callable, TypeVar
from standard_streams import ensure_utf8

T = TypeVar("T")

#: How often, and how long apart, a refused operation is tried: 100 x 20 ms, two seconds at most.
RETRIES, PAUSE_S = 100, 0.02


def retry(fn: Callable[[], T]) -> T:
    """`fn()`, retried while Windows refuses it with a `PermissionError`; the last refusal is raised."""
    for attempt in range(RETRIES):
        try:
            return fn()
        except PermissionError:
            if attempt == RETRIES - 1:
                raise
            time.sleep(PAUSE_S)
    raise AssertionError("unreachable: the last attempt returns or raises")


def read_text(path: Path) -> str | None:
    """The file's text (UTF-8), or None when it does not exist."""
    try:
        return retry(lambda: path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        return None


def replace_text(path: Path, text: str) -> None:
    """Write `text` to a sibling temp file and rename it over `path`, so a crash never leaves a half-written file and
    a reader sees the old text or the new one. A rename refused past the retries removes the temp file and raises.
    The temp file is named by process AND thread, so two threads of one process replacing the same file never write
    one temp file (the self-test runner's workers record passes from threads)."""
    tmp = path.with_name(f"{path.name}.{os.getpid()}.{threading.get_ident()}.tmp")
    tmp.write_text(text, encoding="utf-8", newline="\n")
    try:
        retry(lambda: os.replace(tmp, path))
    except BaseException:
        tmp.unlink(missing_ok=True)
        raise


#: How long apart a file another process has not written yet is looked for again.
AWAIT_PAUSE_S = 0.05


def await_text(path: Path, what: str, limit_s: float = 120.0) -> str:
    """The text of a file another process writes, waited for. A name that is not there yet is looked for again, and a
    share refusal (the writer's rename still holds the file) is retried as every read's is. `limit_s` is a hang guard,
    never a verdict: past it the wait raises a TimeoutError naming `what` it never saw."""
    start = time.monotonic()
    while (text := read_text(path)) is None:
        if time.monotonic() - start > limit_s:
            raise TimeoutError(f"never saw {what}")
        time.sleep(AWAIT_PAUSE_S)
    return text


def remove(path: Path, *, missing_ok: bool) -> None:
    """Delete `path`. A missing file is an error unless `missing_ok`."""
    try:
        retry(path.unlink)
    except FileNotFoundError:
        if not missing_ok:
            raise


# ── the drift check: no second copy of the loop ──────────────────────────────────────────────────────────────────

#: The file operations a share refusal hits: methods (`os.replace`, `Path.unlink`, …) and the builtin `open`. A loop
#: that retries one of them on `PermissionError` is a copy of `retry`. `os.open` is not one: an O_EXCL lock create
#: waits on its lock's own deadline (`coord.locked`, `capacity._Mutex`), a different rule with a different bound.
FILE_METHODS = frozenset({"replace", "rename", "remove", "unlink", "read_text", "write_text", "read_bytes",
                          "write_bytes"})
FILE_FUNCTIONS = frozenset({"open"})


def _catches_permission_error(handler: ast.ExceptHandler) -> bool:
    names = handler.type.elts if isinstance(handler.type, ast.Tuple) else [handler.type]
    return any(isinstance(n, ast.Name) and n.id == "PermissionError" for n in names)


def _calls_file_op(nodes: list[ast.stmt]) -> bool:
    return any(isinstance(n, ast.Call) and (
        (isinstance(n.func, ast.Attribute) and n.func.attr in FILE_METHODS)
        or (isinstance(n.func, ast.Name) and n.func.id in FILE_FUNCTIONS))
        for stmt in nodes for n in ast.walk(stmt))


def retry_loops(source: str) -> list[int]:
    """The line of every loop in `source` that retries a file operation on `PermissionError`: a `for`/`while` whose
    body holds a `try` that calls one of FILE_METHODS or FILE_FUNCTIONS and handles `PermissionError`."""
    try:
        tree = ast.parse(source)
    except SyntaxError:
        return []
    found = []
    for loop in ast.walk(tree):
        if not isinstance(loop, (ast.For, ast.While)):
            continue
        for node in ast.walk(loop):
            if isinstance(node, ast.Try) and _calls_file_op(node.body) and any(
                    _catches_permission_error(h) for h in node.handlers if h.type is not None):
                found.append(loop.lineno)
                break
    return found


#: The plain reads of a path, and the two ways a script asks whether a path is there: the path's own method, and the
#: function of `os.path` given the path.
READ_METHODS = frozenset({"read_text", "read_bytes", "open"})
EXISTS_METHODS = frozenset({"exists", "is_file"})
EXISTS_FUNCTIONS = frozenset({"exists", "isfile"})


def _is_os_path(node: ast.AST) -> bool:
    return ast.unparse(node) == "os.path"


def _asked_to_exist(node: ast.AST) -> set[str]:
    """The source of every path `node` asks about: the receiver of a `.exists` or `.is_file` it mentions, called or
    handed on as a bound method, and the argument of an `os.path.exists(...)` or `os.path.isfile(...)` it calls."""
    asked = set()
    for n in ast.walk(node):
        if isinstance(n, ast.Call) and isinstance(n.func, ast.Attribute) and _is_os_path(n.func.value):
            if n.func.attr in EXISTS_FUNCTIONS and n.args:
                asked.add(ast.unparse(n.args[0]))
        elif isinstance(n, ast.Attribute) and n.attr in EXISTS_METHODS and not _is_os_path(n.value):
            asked.add(ast.unparse(n.value))
    return asked


def _is_predicate(argument: ast.AST) -> bool:
    """Whether a call's `argument` is something the callee asks later, and may ask again: a lambda, or a path's
    `.exists` handed on uncalled. An existence asked once, its answer handed on (`check(name, p.exists(), True)`), is
    no wait."""
    return isinstance(argument, ast.Lambda) or (isinstance(argument, ast.Attribute) and argument.attr in EXISTS_METHODS)


def plain_reads_of_awaited_files(source: str) -> list[int]:
    """The line of every plain read of a path the same function waits for. The wait: a call handed a predicate that
    asks whether the path is there (`_is_predicate`, `_asked_to_exist`), WHATEVER THE CALLEE'S NAME, so a wait helper
    written tomorrow is one; or a `while` loop whose test asks. The read: `<path>.read_text`, `.read_bytes` or `.open`,
    or the builtin `open(<path>)`, of that same expression. A function is read with the functions nested in it; the
    module's own statements are a scope of their own."""
    try:
        tree = ast.parse(source)
    except SyntaxError:
        return []
    functions = [n for n in ast.walk(tree) if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))]
    top = ast.Module(body=[s for s in tree.body if not isinstance(s, (ast.FunctionDef, ast.AsyncFunctionDef,
                                                                       ast.ClassDef))], type_ignores=[])
    found: set[int] = set()
    for scope in [*functions, top]:
        awaited: set[str] = set()
        for n in ast.walk(scope):
            if isinstance(n, ast.Call):
                awaited |= {e for a in [*n.args, *(k.value for k in n.keywords)] if _is_predicate(a)
                            for e in _asked_to_exist(a)}
            elif isinstance(n, ast.While):
                awaited |= _asked_to_exist(n.test)
        for n in ast.walk(scope):
            if not isinstance(n, ast.Call):
                continue
            if isinstance(n.func, ast.Attribute) and n.func.attr in READ_METHODS and ast.unparse(n.func.value) in awaited:
                found.add(n.lineno)
            elif isinstance(n.func, ast.Name) and n.func.id in FILE_FUNCTIONS and n.args and ast.unparse(n.args[0]) in awaited:
                found.add(n.lineno)
    return sorted(found)


def _tracked_sources(repo: Path) -> list[tuple[str, Path, str | None, str]]:
    """(relative path, path, source or None, why unreadable) of every tracked Python file under scripts/."""
    out = subprocess.run(["git", "ls-files", "-z", "--", "scripts"], cwd=repo, check=True, capture_output=True).stdout
    rows = []
    for rel in sorted(p for p in out.decode("utf-8").split("\0") if p.endswith(".py")):
        try:
            rows.append((rel, repo / rel, (repo / rel).read_text(encoding="utf-8"), ""))
        except (OSError, UnicodeDecodeError) as e:
            rows.append((rel, repo / rel, None, str(e)))
    return rows


def second_copies(repo: Path) -> list[str]:
    """`path:line` of every share-retry loop under scripts/ outside this module (tracked files only)."""
    me = Path(__file__).resolve()
    hits = []
    for rel, path, source, why in _tracked_sources(repo):
        if path.resolve() == me:
            continue
        if source is None:
            hits.append(f"{rel}: unreadable, so unchecked ({why})")  # a file the scan cannot read is a finding
            continue
        hits += [f"{rel}:{line}" for line in retry_loops(source)]
    return hits


def plain_reads(repo: Path) -> list[str]:
    """`path:line` of every plain read of a file its function waited for, under scripts/ (tracked files only)."""
    hits = []
    for rel, _path, source, why in _tracked_sources(repo):
        if source is None:
            hits.append(f"{rel}: unreadable, so unchecked ({why})")
            continue
        hits += [f"{rel}:{line}" for line in plain_reads_of_awaited_files(source)]
    return hits


def _hold_as_a_rename_does(path: Path) -> Callable[[], None]:
    """Open `path` as a rename opens the file it moves (DELETE access, every share), on Windows; -> what closes it."""
    import ctypes
    from ctypes import wintypes
    k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    k32.CreateFileW.restype = wintypes.HANDLE
    k32.CreateFileW.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD, wintypes.LPVOID, wintypes.DWORD,
                                wintypes.DWORD, wintypes.HANDLE]
    k32.CloseHandle.argtypes = [wintypes.HANDLE]
    delete_access, every_share, open_existing = 0x00010000, 0x7, 3
    handle = k32.CreateFileW(str(path), delete_access, every_share, None, open_existing, 0, None)
    if handle in (None, wintypes.HANDLE(-1).value):
        raise ctypes.WinError(ctypes.get_last_error())
    return lambda: k32.CloseHandle(handle)


# ── the self-test ─────────────────────────────────────────────────────────────────────────────────────────────────


def self_test() -> int:
    global RETRIES, PAUSE_S, AWAIT_PAUSE_S
    fails: list[str] = []

    def check(name: str, got, want) -> None:
        print(f"  {'ok  ' if got == want else 'FAIL'} {name}" + ("" if got == want else f": got {got!r}, want {want!r}"))
        if got != want:
            fails.append(name)

    def refused(times: int, value: str = "done"):
        calls = {"n": 0}

        def fn():
            calls["n"] += 1
            if calls["n"] <= times:
                raise PermissionError(13, "planted share refusal")
            return value
        return fn, calls

    saved = RETRIES, PAUSE_S, AWAIT_PAUSE_S
    RETRIES, PAUSE_S, AWAIT_PAUSE_S = 5, 0.0, 0.0
    try:
        fn, calls = refused(4)
        check("arm: a refusal shorter than the retries is retried until the call succeeds", (retry(fn), calls["n"]),
              ("done", 5))
        fn, calls = refused(5)
        try:
            retry(fn)
            check("arm: a refusal that outlasts the retries is raised", "returned", "raised")
        except PermissionError:
            check("arm: a refusal that outlasts the retries is raised", calls["n"], 5)
        boom = {"n": 0}

        def other():
            boom["n"] += 1
            raise FileExistsError("not a share refusal")
        try:
            retry(other)
        except FileExistsError:
            pass
        check("arm: any other error is raised at once, never retried", boom["n"], 1)

        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            target = root / "settings.json"
            check("arm: read_text of a missing file is None", read_text(target), None)
            replace_text(target, "one\n")
            replace_text(target, "two\n")
            check("arm: replace_text replaces the text and leaves no temp file",
                  (read_text(target), sorted(p.name for p in root.iterdir())), ("two\n", ["settings.json"]))
            real_replace = os.replace
            os.replace = lambda *a, **k: (_ for _ in ()).throw(PermissionError(5, "planted: held open"))
            try:
                replace_text(target, "three\n")
                check("arm: a replace refused past the retries raises and removes its temp file", "returned", "raised")
            except PermissionError:
                check("arm: a replace refused past the retries raises and removes its temp file",
                      (read_text(target), sorted(p.name for p in root.iterdir())), ("two\n", ["settings.json"]))
            finally:
                os.replace = real_replace
            remove(target, missing_ok=False)
            check("arm: remove deletes the file", target.exists(), False)
            remove(target, missing_ok=True)
            try:
                remove(target, missing_ok=False)
                check("arm: remove of a missing file raises unless missing_ok", "returned", "raised")
            except FileNotFoundError:
                check("arm: remove of a missing file raises unless missing_ok", True, True)
        class Late:
            """A path stand-in: not there for two reads, refused for two (its writer's rename holds it), then read."""
            reads = 0

            def read_text(self, encoding: str) -> str:
                self.reads += 1
                if self.reads <= 2:
                    raise FileNotFoundError(2, "not written yet")
                if self.reads <= 4:
                    raise PermissionError(13, "planted share refusal")
                return "4242"
        late = Late()
        check("arm: await_text looks again for a name that is not there and retries a refused read",
              (await_text(late, "the planted file"), late.reads), ("4242", 5))
        with tempfile.TemporaryDirectory() as d:
            try:
                await_text(Path(d) / "never", "the file nobody writes", limit_s=0.0)
                check("arm: a file that never appears ends the wait past its hang guard, named", "returned", "raised")
            except TimeoutError as e:
                check("arm: a file that never appears ends the wait past its hang guard, named", str(e),
                      "never saw the file nobody writes")
    finally:
        RETRIES, PAUSE_S, AWAIT_PAUSE_S = saved

    if os.name == "nt":
        with tempfile.TemporaryDirectory() as d:
            held = Path(d) / "driver.json"
            held.write_text("77", encoding="utf-8", newline="\n")
            close = _hold_as_a_rename_does(held)
            closed: list[float] = []
            real_sleep = time.sleep

            def closing_sleep(seconds: float) -> None:
                if not closed:
                    close()
                closed.append(seconds)
            try:
                try:
                    plain = held.read_text(encoding="utf-8")
                except PermissionError:
                    plain = "refused"
                check("replay, the control: while a rename's handle holds a file that already has its name, a plain "
                      "read of it is refused", plain, "refused")
                time.sleep = closing_sleep
                try:
                    got = await_text(held, "the held file")
                finally:
                    time.sleep = real_sleep
                check("replay: await_text reads it once the handle is closed, after one refusal", (got, len(closed)),
                      ("77", 1))
            finally:
                if not closed:
                    close()

    planted = ("import os, time\n"
               "def write(tmp, path):\n"
               "    for attempt in range(100):\n"
               "        try:\n"
               "            os.replace(tmp, path)\n"
               "            return\n"
               "        except PermissionError:\n"
               "            time.sleep(0.02)\n")
    check("arm: a planted second copy of the retry loop is found", retry_loops(planted), [3])
    lock_wait = ("import os, time\n"
                 "while True:\n"
                 "    try:\n"
                 "        fd = os.open('x', os.O_CREAT | os.O_EXCL)\n"
                 "        break\n"
                 "    except PermissionError:\n"
                 "        time.sleep(0.02)\n")
    check("arm: an O_EXCL lock-create wait (os.open) is the lock's own rule, not a copy", retry_loops(lock_wait), [])
    read_loop = ("for attempt in range(100):\n"
                 "    try:\n"
                 "        with open('x') as f:\n"
                 "            data = f.read()\n"
                 "        break\n"
                 "    except (OSError, PermissionError):\n"
                 "        pass\n")
    check("arm: a builtin open retried on PermissionError (in a tuple) is found", retry_loops(read_loop), [1])
    tolerated = ("def drop(path):\n"
                 "    try:\n"
                 "        path.unlink(missing_ok=True)\n"
                 "    except PermissionError:\n"
                 "        pass\n")
    check("arm: a single tolerated refusal outside a loop is not a retry loop", retry_loops(tolerated), [])
    hits = second_copies(Path(__file__).resolve().parents[1])
    check("arm: no script under scripts/ carries a second share-retry loop (use sharedfile.retry)", hits, [])

    waited = ("def launched(out):\n"
              "    _wait_for(out.exists, 'the record')\n"
              "    return json.loads(out.read_text(encoding='utf-8'))\n")
    check("arm: a plain read of a path the function waited for is found", plain_reads_of_awaited_files(waited), [3])
    both = ("def pid(root, mark, ensured):\n"
            "    detached._wait_for(lambda: ensured.exists() and (root / 'p.pid').exists(), 'both')\n"
            "    with open(root / 'p.pid') as f:\n"
            "        return int(f.read())\n")
    check("arm: a path asked inside a lambda and read with the builtin open is found; the file only waited for is not",
          plain_reads_of_awaited_files(both), [3])
    polled = ("def grand(gpid):\n"
              "    while not gpid.exists() and tries():\n"
              "        run()\n"
              "    return int(gpid.read_bytes())\n")
    check("arm: a path a while loop's test waits for is found", plain_reads_of_awaited_files(polled), [4])
    through = ("def launched(out, flag, other):\n"
               "    _wait_for(flag.exists, 'the flag')\n"
               "    return sharedfile.await_text(out, 'the record') + other.read_text()\n")
    check("arm: a read through await_text, a file waited for and never read, and a read of a path no wait asks are not "
          "found", plain_reads_of_awaited_files(through), [])
    apart = ("def a(mark):\n"
             "    _wait_for(mark.exists, 'the mark')\n"
             "def b(mark):\n"
             "    return mark.read_text()\n")
    check("arm: a wait in one function and a read in another are two paths, not one", plain_reads_of_awaited_files(apart),
          [])
    guarded = ("def level_pid(d, name, level):\n"
               "    path = os.path.join(d, f'{name}.{level}.pid')\n"
               "    hang_guard(lambda: os.path.exists(path), 'the pid')\n"
               "    return int(open(path, encoding='utf-8').read())\n")
    check("arm: a path os.path.exists asks about, in a predicate handed to a wait of any name, is found",
          plain_reads_of_awaited_files(guarded), [4])
    looped = ("def pid(pidfile):\n"
              "    while not (os.path.isfile(pidfile) and open(pidfile).read().strip()):\n"
              "        time.sleep(0.02)\n"
              "    return int(open(pidfile).read())\n")
    check("arm: a path a while loop's test asks os.path about is found, in the test and after the loop",
          plain_reads_of_awaited_files(looped), [2, 4])
    once = ("def kept(path, mark):\n"
            "    check('it is kept', os.path.exists(path), True)\n"
            "    if mark.is_file():\n"
            "        return open(path).read() + mark.read_text()\n")
    check("arm: an existence asked once (its answer handed to a call, or an if's test) is no wait",
          plain_reads_of_awaited_files(once), [])
    hits = plain_reads(Path(__file__).resolve().parents[1])
    check("arm: no script under scripts/ reads plainly a file it waited for (use sharedfile.await_text)", hits, [])

    print(f"sharedfile.py --self-test: {'ALL GREEN' if not fails else f'{len(fails)} FAILED'}")
    return 1 if fails else 0


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(self_test())
    print(__doc__)
    sys.exit(2)
