#!/usr/bin/env python3
"""git.py — THE ONE DOOR TO GIT: every git command a live tool runs starts here (DESIGN-pipeline.md 5.7).

    from pipeline import git                                  # a script under a live tree (sys.path holds scripts/)
    git.run("rev-parse", "HEAD", cwd=repo).stdout             # checked: a failure raises git.GitError
    git.run("merge-base", "--is-ancestor", a, b, cwd=repo, check=False).returncode   # unchecked: the caller reads it
    git.run("cat-file", "--batch", cwd=repo, input=b"...", text=False)               # bytes in and out
    git.popen("cat-file", "--batch", cwd=repo)                # a long-lived batch process the caller feeds and reads

    python scripts/pipeline/git.py -C <dir> <git arguments>   # the door for a PowerShell or shell script: git's own
                                                              # streams and exit code, under the same rules
    python scripts/pipeline/git.py --self-test                # the lock rule against a real repository, the typed error

THE RUNNER. Every command runs as `git --no-optional-locks <args>`, its standard input closed unless the caller gives
one, its output captured, with TIMEOUT_S unless the caller names another bound (no command runs unbounded). Text is
UTF-8 both ways: an `input` string is encoded to bytes here, never through a text-mode pipe (which on Windows writes
CRLF, and git then reads the CR as part of an object id or a path), and the output is decoded with errors replaced and
its line ends read as Python's text mode reads them. `text=False` is bytes in and out.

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
The self-test holds it against a real repository: with another process's `index.lock` in place every read verb
succeeds and leaves that lock as it was, and with an entry's stat information stale every read leaves the index file
as it was and answers as git does; a control arm shows that git itself does write the index there, so the arm
measures something.

THE DOOR IS HELD. scripts/pipeline/test_git_door.py refuses any other git process started by a live tool in Python,
shell or PowerShell, outside its allow-list (each entry with its reason).
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from collections.abc import Mapping, Sequence
from pathlib import Path
from typing import IO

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
    where = cwd or os.getcwd()
    try:
        p = subprocess.Popen(argv, cwd=cwd, env=None if env is None else dict(env),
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


def run(*args: str | os.PathLike, cwd: str | os.PathLike | None = None, env: Mapping[str, str] | None = None,
        input: str | bytes | None = None, text: bool = True, check: bool = True, timeout: float = TIMEOUT_S,
        capture: bool = True, stdout: IO | None = None) -> subprocess.CompletedProcess:
    """`git --no-optional-locks <args>` in `cwd` (default this process's directory) under `env` (default this
    process's environment): THE way a live tool runs git (module docstring). `input` is the standard input (closed when
    None); `text` decodes the output as UTF-8 (False: bytes); `check` raises GitError on a non-zero exit; `timeout`
    bounds the command; `capture` False leaves both streams on this process's (a hand-run tool showing git's progress);
    `stdout`, a binary file, receives the output instead of memory (a batch read of many objects)."""
    argv = ["git", NO_OPTIONAL_LOCKS, *map(os.fspath, args)]
    where = None if cwd is None else os.fspath(cwd)
    data = input.encode("utf-8") if isinstance(input, str) else input
    work_tree = reads_work_tree_index(argv[2:])
    scratch: str | None = None
    try:
        if work_tree is False:
            argv[2:2] = ["-c", "diff.autoRefreshIndex=false"]
        elif work_tree:
            at, _ = _subcommand(argv[2:])
            where_index = _spawn([*argv[:2 + at], "rev-parse", "--path-format=absolute", "--git-path", "index"], where,
                                 env, None, timeout, None, True)
            if where_index.returncode != 0:
                raise GitError(f"git rev-parse --git-path index (in {where or os.getcwd()}) failed "
                               f"({where_index.returncode}): {_decode(where_index.stderr).strip()[:300]}",
                               argv=where_index.args, cwd=where, returncode=where_index.returncode,
                               stderr=_decode(where_index.stderr))
            index = Path(_decode(where_index.stdout).strip())
            scratch = tempfile.mkdtemp(prefix="git-door-")
            private = Path(scratch) / "index"
            if index.is_file():
                shutil.copyfile(index, private)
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
    if check and done.returncode != 0:
        message = (done.stderr if text else _decode(done.stderr or b"")).strip() if capture or stdout else ""
        raise GitError(f"git {' '.join(argv[2:])} (in {where or os.getcwd()}) failed ({done.returncode})"
                       + (f": {message[:600]}" if message else ""),
                       argv=argv, cwd=where, returncode=done.returncode, stdout=done.stdout, stderr=done.stderr)
    return done


def popen(*args: str | os.PathLike, cwd: str | os.PathLike | None = None,
          env: Mapping[str, str] | None = None) -> subprocess.Popen:
    """A long-lived `git --no-optional-locks <args>` with its standard input and output as binary pipes and its errors
    discarded: a batch process (`cat-file --batch`) the caller feeds question by question and closes. The caller bounds
    each read; no work-tree diff runs this way (`run` owns the private index)."""
    argv = ["git", NO_OPTIONAL_LOCKS, *map(os.fspath, args)]
    if reads_work_tree_index(argv[2:]):
        raise GitError(f"git {' '.join(argv[2:])}: a work-tree read runs through git.run, which keeps it off the index",
                       argv=argv)
    try:
        return subprocess.Popen(argv, cwd=None if cwd is None else os.fspath(cwd),
                                env=None if env is None else dict(env), stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                stderr=subprocess.DEVNULL)
    except OSError as e:
        raise GitError(f"{' '.join(argv)} could not start: {e}", argv=argv) from e


# ── self-test: the lock rule against a real repository, the typed error ────────────────────────────────────────────
def self_test() -> int:
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
    from scratch_repo import ScratchRepo, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    fails: list[str] = []

    def check(name: str, ok: bool, detail: object = "") -> None:
        print(f"  {'ok  ' if ok else 'FAIL'} {name}" + ("" if ok else f": {detail}"))
        if not ok:
            fails.append(name)

    tmp = scratch_dir("git-door-")
    repo = ScratchRepo.init(tmp / "repo")
    repo.commit("one", {"a.txt": "a\n", "b.txt": "b\n", "c.txt": "c\n"})
    repo.git("tag", "v1")
    repo.commit("two", {"a.txt": "a2\n"})
    wt = repo.worktree(tmp / "wt", branch="topic")
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}

    # The read verbs, each with the answer git gives in a fresh state (b.txt changed in the work tree, a.txt staged).
    def prepare(root: Path) -> None:
        (root / "a.txt").write_text("a3\n", encoding="utf-8", newline="\n")
        run("add", "a.txt", cwd=root, env=env)
        (root / "b.txt").write_text("b2\n", encoding="utf-8", newline="\n")

    def make_stale(root: Path) -> None:
        """Every tracked file's stat information stale: its modification time moved, its content the same."""
        for name in ("a.txt", "b.txt", "c.txt"):
            p = root / name
            st = p.stat()
            os.utime(p, ns=(st.st_atime_ns, st.st_mtime_ns + 5_000_000_000))

    READS = (
        (("status", "--porcelain"), "M  a.txt\n M b.txt\n"),
        (("diff", "--name-only"), "b.txt\n"),
        (("diff", "--name-status"), "M\tb.txt\n"),
        (("diff", "--name-only", "HEAD"), "a.txt\nb.txt\n"),
        (("diff", "--name-only", "--cached"), "a.txt\n"),
        (("diff", "--quiet"), None),
        (("diff", "--stat"), None),
        (("diff", "-U0", "HEAD", "--", "b.txt"), None),
        (("diff", "--name-only", "v1", "HEAD"), "a.txt\n"),
        (("diff", "--name-only", "v1..HEAD"), "a.txt\n"),
        (("describe", "--tags", "--dirty"), "v1-1-g"),
        (("log", "-1", "--format=%s"), "two\n"),
        (("ls-files",), "a.txt\nb.txt\nc.txt\n"),
    )

    def index_state(root: Path) -> tuple[bytes, int]:
        index = Path(run("rev-parse", "--path-format=absolute", "--git-path", "index", cwd=root, env=env).stdout.strip())
        return index.read_bytes(), index.stat().st_mtime_ns

    for label, root in (("main worktree", repo.path), ("linked worktree", wt.path)):
        prepare(root)
        lock = Path(run("rev-parse", "--path-format=absolute", "--git-path", "index.lock", cwd=root, env=env).stdout.strip())

        # A: another process holds index.lock. Every read succeeds and leaves the lock as it was.
        lock.write_bytes(b"held by another process\n")
        held = lock.stat().st_mtime_ns
        make_stale(root)
        before = index_state(root)
        for argv, want in READS:
            r = run(*argv, cwd=root, env=env, check=False, timeout=60)
            ok = r.returncode in ((0, 1) if argv[:2] == ("diff", "--quiet") else (0,))
            check(f"{label}, lock held: git {' '.join(argv)} succeeds", ok, f"{r.returncode}: {r.stderr.strip()}")
            if want is not None:
                check(f"{label}, lock held: git {' '.join(argv)} answers as git does",
                      r.stdout.startswith(want) if argv[0] == "describe" else r.stdout == want, repr(r.stdout))
            check(f"{label}, lock held: git {' '.join(argv)} leaves the other process's lock",
                  lock.is_file() and lock.read_bytes() == b"held by another process\n" and lock.stat().st_mtime_ns == held)
        check(f"{label}, lock held: the index is unchanged", index_state(root) == before)
        lock.unlink()

        # B: no lock, every entry's stat information stale. Every read leaves the index file as it was, makes no lock,
        # and answers as git does.
        for argv, want in READS:
            make_stale(root)
            before = index_state(root)
            r = run(*argv, cwd=root, env=env, check=False, timeout=60)
            check(f"{label}, stale stat: git {' '.join(argv)} leaves the index and makes no lock",
                  index_state(root) == before and not lock.exists(), f"{r.returncode}: {r.stderr.strip()}")
            if want is not None:
                check(f"{label}, stale stat: git {' '.join(argv)} answers as git does",
                      r.stdout.startswith(want) if argv[0] == "describe" else r.stdout == want, repr(r.stdout))

        # C, the control: git ITSELF writes the index on these reads, with or without --no-optional-locks, so arm B
        # measures the door and not a repository whose stat information was never stale.
        for argv in (("diff", "--name-only"), ("describe", "--tags", "--dirty")):
            make_stale(root)
            before = index_state(root)
            subprocess.run(["git", NO_OPTIONAL_LOCKS, *argv], cwd=root, env=env, capture_output=True,
                           stdin=subprocess.DEVNULL, timeout=60)
            check(f"{label}, control: git --no-optional-locks {' '.join(argv)} run directly rewrites the stale index",
                  index_state(root) != before)
        make_stale(root)
        before = index_state(root)
        subprocess.run(["git", "status", "--porcelain"], cwd=root, env=env, capture_output=True,
                       stdin=subprocess.DEVNULL, timeout=60)
        check(f"{label}, control: git status without the flag rewrites the stale index", index_state(root) != before)

    # The classifier: which commands read the work tree into the index.
    for argv, want in ((("diff",), True), (("diff", "HEAD"), True), (("diff", "--name-only", "x", "--", "p"), True),
                       (("-C", "d", "diff", "--stat"), True), (("diff", "a", "b"), False), (("diff", "a...b"), False),
                       (("diff", "--cached"), False), (("diff", "--no-index", "x", "y"), False),
                       (("describe", "--dirty"), True), (("describe", "--tags"), None), (("status",), None),
                       (("-c", "diff", "log"), None), (("log", "--", "diff"), None)):
        check(f"reads_work_tree_index{argv} is {want}", reads_work_tree_index(argv) is want, reads_work_tree_index(argv))

    # The runner's contract.
    r = run("rev-parse", "HEAD", cwd=repo.path, env=env)
    check("run: argv is git --no-optional-locks <args>", r.args[:3] == ["git", NO_OPTIONAL_LOCKS, "rev-parse"], r.args)
    check("run: text output, line end stripped by the caller", len(r.stdout.strip()) in (40, 64), repr(r.stdout))
    b = run("cat-file", "--batch-check", cwd=repo.path, env=env, input=b"HEAD\n", text=False)
    check("run: bytes in, bytes out", isinstance(b.stdout, bytes) and b" commit " in b.stdout, b.stdout)
    t = run("cat-file", "--batch-check", cwd=repo.path, env=env, input="HEAD\nv1\n")
    check("run: a str input reaches git as LF lines (no CR in an object name)", t.stdout.count(" commit ") == 2
          and "missing" not in t.stdout, t.stdout)
    try:
        run("rev-parse", "--verify", "no-such-ref", cwd=repo.path, env=env)
        check("run: a failure raises GitError", False, "no error")
    except GitError as e:
        check("run: a failure raises GitError with git's exit code and message",
              e.returncode != 0 and not e.timed_out and "no-such-ref" in str(e) and e.cwd == str(repo.path), e)
    u = run("rev-parse", "--verify", "no-such-ref", cwd=repo.path, env=env, check=False)
    check("run: check=False returns the exit code", u.returncode != 0, u)
    try:
        run("-c", "alias.nap=!sleep 30", "nap", cwd=repo.path, env=env, timeout=2)
        check("run: a command past its bound raises GitError", False, "no error")
    except GitError as e:
        check("run: a command past its bound raises GitError(timed_out)", e.timed_out and e.returncode is None, e)
    with tempfile.TemporaryFile() as sink:
        run("cat-file", "--batch", cwd=repo.path, env=env, input=b"HEAD\n", text=False, stdout=sink)
        sink.seek(0)
        check("run: stdout= receives the output", b" commit " in sink.readline())
    p = popen("cat-file", "--batch-check", cwd=repo.path, env=env)
    out, _ = p.communicate(b"HEAD\n", timeout=60)
    check("popen: a batch process answers on its pipes", b" commit " in out and p.returncode == 0, out)
    try:
        popen("diff", cwd=repo.path, env=env)
        check("popen: a work-tree diff is refused", False, "started")
    except GitError:
        check("popen: a work-tree diff is refused", True)

    print(f"=== git.py self-test: {'GREEN' if not fails else 'RED'} ({len(fails)} failure(s)) ===")
    return 1 if fails else 0


def main(argv: list[str]) -> int:
    if argv == ["--self-test"]:
        return self_test()
    if not argv:
        print(__doc__)
        return 2
    try:
        return run(*argv, capture=False, check=False).returncode
    except GitError as e:
        print(f"git.py: {e}", file=sys.stderr)
        return 128


if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
    from standard_streams import ensure_utf8  # noqa: E402
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
