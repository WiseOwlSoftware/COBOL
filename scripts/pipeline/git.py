#!/usr/bin/env python3
"""git.py — THE ONE DOOR TO GIT: every git command a live tool runs starts here (DESIGN-pipeline.md 5.7).

    from pipeline import git                                  # a script under a live tree (sys.path holds scripts/)
    git.run("rev-parse", "HEAD", cwd=repo).stdout             # checked: a failure raises git.GitError
    git.run("merge-base", "--is-ancestor", a, b, cwd=repo, check=False).returncode   # unchecked: the caller reads it
    git.run("cat-file", "--batch", cwd=repo, input=b"...", text=False)               # bytes in and out
    git.answer("rev-parse", "--verify", "-q", ref, cwd=repo)  # its output, or None when git exits non-zero
    git.popen("cat-file", "--batch", cwd=repo)                # a long-lived batch process the caller feeds and reads

    python scripts/pipeline/git.py -C <dir> <git arguments>   # the door for a PowerShell or shell script: git's own
                                                              # streams and exit code, under the same rules

THE RUNNER. Every command runs as `git --no-optional-locks <args>` (the flag after the caller's leading `-C` pairs),
the caller's `cwd` handed to git as its first `-C` (so a directory that is gone, a worktree removed after it was
listed, is git's own failure, exit 128, never a process that could not start), its standard input closed unless the
caller gives one, its output captured, with TIMEOUT_S unless the caller names
another bound (no command runs unbounded; past it, git and every process it started are killed). Text is UTF-8 both
ways: an `input` string is encoded to bytes here, never through a text-mode pipe (which on Windows writes CRLF, and git
then reads the CR as part of an object id or a path), and the output is decoded with errors replaced and its line ends
read as Python's text mode reads them. `text=False` is bytes in and out.

THE TYPED ERROR. A command that git refuses (`check=True`, the default: a non-zero exit), one that outlives its bound,
and one that cannot start (no git on PATH) each raise GitError, which carries the argv, the directory, git's exit code,
both streams and `timed_out`. `check=False` returns the exit code to read; a timeout and a failure to start still
raise, since neither is an answer of git's.

⛔ A READ TAKES NO LOCK. The lanes read every worktree while writers (a landing's merge, a commit, a checkout) work in
it, and git refuses a writer whose `index.lock` another process holds: `Unable to create '<git dir>/index.lock': File
exists`. Two reads take that lock even though they change nothing, both to write back the stat information they
refreshed:
  status    always, unless optional locks are off: the global `--no-optional-locks` (GIT_OPTIONAL_LOCKS=0) keeps the
            refresh in memory, with the same answer. Every command here passes it.
  diff      a diff that reads the work tree, whenever an entry's stat information is stale, and `describe --dirty`
            (or `--broken`) on every run, WITH OR WITHOUT `--no-optional-locks` (measured on git 2.56.1: the index
            file is rewritten). `-c diff.autoRefreshIndex=false` keeps diff off the index but changes its answer:
            `--name-only` and `--name-status` then list every stat-stale file as changed. So such a read runs
            against a PRIVATE COPY of the index (`GIT_INDEX_FILE`, copied from the path `git rev-parse --git-path
            index` names): git's refresh writes only the copy, under the copy's own lock, the answer is git's own, and
            the repository's `index.lock` is neither created nor waited on. A diff between two revisions reads no
            work tree; it is run with `diff.autoRefreshIndex=false`, so a work-tree diff this door misreads as one
            still cannot take the lock.
The cases of scripts/selftests/pipeline/git/test_lock_rule.py hold it against a real repository: with another
process's `index.lock` in place every read verb succeeds and leaves that lock as it was, and with an entry's stat
information stale every read leaves the index file as it was and answers as git does; a control case shows that git
itself does write the index there, so the cases measure something.

THE DOOR IS HELD. scripts/selftests/pipeline/git/test_door.py refuses any other git process started by a live tool in
Python, shell or PowerShell, outside its allow-list (each entry with its reason).
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
import time
from collections.abc import Mapping, Sequence
from pathlib import Path
from typing import IO

if str(Path(__file__).resolve().parents[1]) not in sys.path:   # scripts/, when this file runs as a script
    sys.path.append(str(Path(__file__).resolve().parents[1]))
from standard_streams import ensure_utf8  # noqa: E402  (scripts/: the one UTF-8 setup of an entry point)

#: The bound on one command, in seconds, when the caller names none: longer than any fetch, push or clone the tools run,
#: short enough that a wedged git (a credential prompt with no terminal, a hung remote) ends as a GitError.
TIMEOUT_S = 900.0
NO_OPTIONAL_LOCKS = "--no-optional-locks"
#: git's global options that take their value as the next argument.
_GLOBAL_VALUED = frozenset({"-C", "-c", "--git-dir", "--work-tree", "--namespace", "--exec-path", "--super-prefix",
                            "--config-env", "--list-cmds"})
#: The diff options that compare the index or nothing with a revision, so the work tree is not read.
_NO_WORK_TREE = frozenset({"--cached", "--staged", "--no-index"})


class GitError(RuntimeError):
    """A git command that failed, outlived its bound or could not start: the argv, the directory, git's exit code (None
    when it never ended), both streams and whether the bound ended it."""

    def __init__(self, message: str, *, argv: Sequence[str] = (), cwd: str | None = None, returncode: int | None = None,
                 stdout: str | bytes = "", stderr: str | bytes = "", timed_out: bool = False):
        super().__init__(message)
        self.argv = tuple(argv)
        self.cwd = cwd
        self.returncode = returncode
        self.stdout = stdout
        self.stderr = stderr
        self.timed_out = timed_out


def _subcommand(args: Sequence[str]) -> tuple[int, str]:
    """(the index of the subcommand in `args`, the subcommand); (len(args), '') for none."""
    i = 0
    while i < len(args):
        a = args[i]
        if a in _GLOBAL_VALUED:
            i += 2
        elif a.startswith("-"):
            i += 1
        else:
            return i, a
    return len(args), ""


def reads_work_tree_index(args: Sequence[str]) -> bool | None:
    """Whether the command refreshes the index from the work tree and writes it back with or without optional locks
    (module docstring, A READ TAKES NO LOCK): True for a work-tree `diff` and `describe --dirty`/`--broken`; False for a
    `diff` that reads no work tree (`--cached`, `--no-index`, two revisions, a range); None for every other command."""
    at, sub = _subcommand(args)
    rest = list(args[at + 1:])
    if sub == "describe":
        return True if any(a.startswith(("--dirty", "--broken")) for a in rest) else None
    if sub != "diff":
        return None
    if "--" in rest:
        rest = rest[:rest.index("--")]
    if any(a in _NO_WORK_TREE for a in rest):
        return False
    revisions = [a for a in rest if not a.startswith("-")]
    return not (len(revisions) >= 2 or any(".." in r for r in revisions))


def _env_with(env: Mapping[str, str] | None, **extra: str) -> dict[str, str]:
    out = dict(os.environ if env is None else env)
    out.update(extra)
    return out


def _decode(data: bytes | None) -> str:
    return "" if data is None else data.decode("utf-8", "replace").replace("\r\n", "\n").replace("\r", "\n")


def _kill_tree(p: subprocess.Popen) -> None:
    """End git and every process it started (a hook, an alias's shell, a credential helper): one of them still holding
    the output pipes would otherwise keep the read after the kill waiting on it, past the bound. git is alive here, so
    the tree is whole: Windows walks it by parent (`taskkill /T`), POSIX kills the session git leads."""
    if os.name == "nt":
        subprocess.run(["taskkill", "/T", "/F", "/PID", str(p.pid)], stdin=subprocess.DEVNULL,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    else:
        try:
            os.killpg(p.pid, 9)
        except OSError:
            pass
    p.kill()


#: Seconds to collect what a killed tree had written before its pipes closed.
_DRAIN_S = 10.0


def _spawn(argv: list[str], cwd: str | None, env: Mapping[str, str] | None, stdin: bytes | None, timeout: float,
           stdout: IO | None, capture: bool) -> subprocess.CompletedProcess:
    """`argv` (whose `-C` names `cwd`, the directory the messages say) from this process's directory."""
    where = cwd or os.getcwd()
    try:
        p = subprocess.Popen(argv, env=None if env is None else dict(env),
                             stdin=subprocess.PIPE if stdin is not None else subprocess.DEVNULL,
                             stdout=stdout if stdout is not None else (subprocess.PIPE if capture else None),
                             stderr=subprocess.PIPE if capture or stdout is not None else None,
                             **({} if os.name == "nt" else {"start_new_session": True}))
    except OSError as e:
        raise GitError(f"{' '.join(argv)} (in {where}) could not start: {e}", argv=argv, cwd=cwd) from e
    with p:
        try:
            out, err = p.communicate(stdin, timeout=timeout)
        except subprocess.TimeoutExpired:
            _kill_tree(p)
            try:
                out, err = p.communicate(timeout=_DRAIN_S)
            except subprocess.TimeoutExpired:
                out, err = b"", b""
            raise GitError(f"{' '.join(argv)} (in {where}) did not end within {timeout:g} s", argv=argv, cwd=cwd,
                           stdout=out or b"", stderr=err or b"", timed_out=True) from None
        except BaseException:
            _kill_tree(p)
            raise
    return subprocess.CompletedProcess(argv, p.returncode, out, err)


def _argv(user: list[str], *door: str) -> list[str]:
    """`git <leading -C pairs> --no-optional-locks <door> <the rest>`: the door's options after the caller's leading
    `-C` pairs, so a reader of the argv (the self-test tracer, scripts/self_test_inputs.py) still finds the directory
    first."""
    lead = 0
    while lead + 1 < len(user) and user[lead] == "-C":
        lead += 2
    return ["git", *user[:lead], NO_OPTIONAL_LOCKS, *door, *user[lead:]]


def run(*args: str | os.PathLike, cwd: str | os.PathLike | None = None, env: Mapping[str, str] | None = None,
        input: str | bytes | None = None, text: bool = True, check: bool = True, timeout: float = TIMEOUT_S,
        capture: bool = True, stdout: IO | None = None,
        lock_waits: Sequence[float] = ()) -> subprocess.CompletedProcess:
    """`git --no-optional-locks <args>` in `cwd` (git's first `-C`; default this process's directory) under `env`
    (default this process's environment): THE way a live tool runs git (module docstring). `input` is the standard input (closed when
    None); `text` decodes the output as UTF-8 (False: bytes); `check` raises GitError on a non-zero exit; `timeout`
    bounds the command; `capture` False leaves both streams on this process's (a hand-run tool showing git's progress);
    `stdout`, a binary file, receives the output instead of memory (a batch read of many objects). `lock_waits` is for
    a command that writes the index or the history: when git refuses it because another process holds `index.lock`, it
    runs again after each of these pauses in turn (a transient clash with another writer), and the last attempt is the
    answer."""
    user = [os.fspath(a) for a in args]
    for wait in (*lock_waits, None):
        done = _attempt(user, cwd, env, input, text, timeout, capture, stdout)
        stderr = done.stderr if isinstance(done.stderr, str) else _decode(done.stderr)
        if wait is None or done.returncode == 0 or "index.lock" not in stderr:
            break
        _pause(wait)
    if check and done.returncode != 0:
        message = stderr.strip() if capture or stdout is not None else ""
        raise GitError(f"git {' '.join(user)} (in {cwd or os.getcwd()}) failed ({done.returncode})"
                       + (f": {message[:600]}" if message else ""), argv=done.args,
                       cwd=None if cwd is None else os.fspath(cwd), returncode=done.returncode, stdout=done.stdout,
                       stderr=done.stderr)
    return done


#: The pause between the attempts of a command that met another process's `index.lock` (`run`'s lock_waits).
_pause = time.sleep


def _attempt(user: list[str], cwd: str | os.PathLike | None, env: Mapping[str, str] | None,
             input: str | bytes | None, text: bool, timeout: float, capture: bool,
             stdout: IO | None) -> subprocess.CompletedProcess:
    """One attempt of `run`, unchecked."""
    where = None if cwd is None else os.fspath(cwd)
    user = user if where is None else ["-C", where, *user]
    data = input.encode("utf-8") if isinstance(input, str) else input
    work_tree = reads_work_tree_index(user)
    argv = _argv(user, *(["-c", "diff.autoRefreshIndex=false"] if work_tree is False else []))
    scratch: str | None = None
    try:
        if work_tree:
            at, _ = _subcommand(user)
            where_index = _spawn(_argv([*user[:at], "rev-parse", "--path-format=absolute", "--git-path", "index"]),
                                 where, env, None, timeout, None, True)
            if where_index.returncode != 0:
                raise GitError(f"git rev-parse --git-path index (in {where or os.getcwd()}) failed "
                               f"({where_index.returncode}): {_decode(where_index.stderr).strip()[:300]}",
                               argv=where_index.args, cwd=where, returncode=where_index.returncode,
                               stderr=_decode(where_index.stderr))
            index = Path(_decode(where_index.stdout).strip())
            scratch = tempfile.mkdtemp(prefix="git-door-")
            private = Path(scratch) / "index"
            if index.is_file():
                # copy2, never copyfile: the copy keeps the index file's own modification time, git's racy-git
                # reference. An entry whose file is not older than the index is re-read by content; a fresh time on
                # the copy would make an edit made in the index's own second look settled, and the diff would miss it.
                shutil.copy2(index, private)
            env = _env_with(env, GIT_INDEX_FILE=str(private))
        r = _spawn(argv, where, env, data, timeout, stdout, capture)
    finally:
        if scratch is not None:
            shutil.rmtree(scratch, ignore_errors=True)
    out = r.stdout if stdout is None and capture else None
    err = r.stderr if capture or stdout is not None else None
    done = subprocess.CompletedProcess(argv, r.returncode,
                                       _decode(out) if text and out is not None else (out if out is not None else ""),
                                       _decode(err) if text and err is not None else (err if err is not None else ""))
    return done


def answer(*args: str | os.PathLike, cwd: str | os.PathLike | None = None, env: Mapping[str, str] | None = None,
           input: str | bytes | None = None, text: bool = True, timeout: float = TIMEOUT_S) -> str | bytes | None:
    """git's output when it exits 0, None when it answers with a failure (`run`, unchecked): the form of a question
    whose "no" is git's non-zero exit (a ref that does not resolve, a key that is not set). A timeout and a failure to
    start still raise GitError: neither is an answer."""
    r = run(*args, cwd=cwd, env=env, input=input, text=text, check=False, timeout=timeout)
    return r.stdout if r.returncode == 0 else None


def popen(*args: str | os.PathLike, cwd: str | os.PathLike | None = None,
          env: Mapping[str, str] | None = None) -> subprocess.Popen:
    """A long-lived `git --no-optional-locks <args>` with its standard input and output as binary pipes and its errors
    on this process's standard error: a batch process (`cat-file --batch`) the caller feeds question by question and
    closes, whose own message says why it ended early (a partial clone's failed fetch of an absent blob). The caller
    bounds each read; no work-tree diff runs this way (`run` owns the private index)."""
    user = [os.fspath(a) for a in args]
    user = user if cwd is None else ["-C", os.fspath(cwd), *user]
    argv = _argv(user)
    if reads_work_tree_index(user):
        raise GitError(f"git {' '.join(user)}: a work-tree read runs through git.run, which keeps it off the index",
                       argv=argv)
    try:
        return subprocess.Popen(argv, env=None if env is None else dict(env), stdin=subprocess.PIPE,
                                stdout=subprocess.PIPE)
    except OSError as e:
        raise GitError(f"{' '.join(argv)} could not start: {e}", argv=argv) from e


def main(argv: list[str]) -> int:
    if not argv:
        print(__doc__)
        return 2
    try:
        return run(*argv, capture=False, check=False).returncode
    except GitError as e:
        print(f"git.py: {e}", file=sys.stderr)
        return 128


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
