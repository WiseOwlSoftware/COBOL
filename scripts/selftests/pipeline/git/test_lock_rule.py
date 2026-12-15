#!/usr/bin/env python3
"""The door's lock rule against a real repository (git.py, A READ TAKES NO LOCK), and its runner's contract: every read
verb succeeds and leaves another process's `index.lock` as it was; with every entry's stat information stale, every read
leaves the index file as it was, takes no lock and answers as git does; and a control shows git itself rewrites the
index there, so the arms measure the door."""
import os
import subprocess
import sys
import tempfile
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

g = selftest_cases.subject(__file__)   # scripts/pipeline/git.py

#: Each read verb with the answer git gives in the prepared state (a.txt staged, b.txt changed in the work tree), or
#: None where only the exit matters. A prefix for `describe`, whose answer carries the commit id.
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
HELD = b"held by another process\n"


def _env() -> dict[str, str]:
    return {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}


def _repo() -> tuple[ScratchRepo, ScratchRepo]:
    """A repository with a tag `v1`, a second commit, and a linked worktree on `topic`; both prepared."""
    repo = ScratchRepo.init(scratch_dir("git-door-"))
    repo.commit("one", {"a.txt": "a\n", "b.txt": "b\n", "c.txt": "c\n"})
    repo.git("tag", "v1")
    repo.commit("two", {"a.txt": "a2\n"})
    wt = repo.worktree(repo.path.parent / f"{repo.path.name}-wt", branch="topic")
    for root in (repo.path, wt.path):
        (root / "a.txt").write_text("a3\n", encoding="utf-8", newline="\n")
        ScratchRepo(root).git("add", "a.txt")
        (root / "b.txt").write_text("b2\n", encoding="utf-8", newline="\n")
    return repo, wt


def _stale(root: Path) -> None:
    """Every tracked file's stat information stale: its modification time moved, its content the same."""
    for name in ("a.txt", "b.txt", "c.txt"):
        st = (root / name).stat()
        os.utime(root / name, ns=(st.st_atime_ns, st.st_mtime_ns + 5_000_000_000))


def _git_path(root: Path, name: str) -> Path:
    return Path(ScratchRepo(root).git("rev-parse", "--path-format=absolute", "--git-path", name))


def _index(root: Path) -> tuple[bytes, int]:
    index = _git_path(root, "index")
    return index.read_bytes(), index.stat().st_mtime_ns


def _got(argv: tuple[str, ...], r, want: str) -> str:
    """The part of a read's output its answer is compared on: a prefix for `describe`, whose answer carries an id."""
    return r.stdout[:len(want)] if argv[0] == "describe" else r.stdout


def case_00_a_read_beside_a_held_lock_succeeds_and_leaves_it(expect):
    for label, root in zip(("main worktree", "linked worktree"), (w.path for w in _repo())):
        lock = _git_path(root, "index.lock")
        lock.write_bytes(HELD)
        held = lock.stat().st_mtime_ns
        _stale(root)
        before = _index(root)
        for argv, want in READS:
            r = g.run(*argv, cwd=root, env=_env(), check=False, timeout=60)
            ok = r.returncode in ((0, 1) if argv[:2] == ("diff", "--quiet") else (0,))
            expect(f"{label}, lock held: git {' '.join(argv)} succeeds", ok, f"{r.returncode}: {r.stderr.strip()}")
            if want is not None:
                expect.equal(f"{label}, lock held: git {' '.join(argv)} answers as git does", _got(argv, r, want), want)
            expect(f"{label}, lock held: git {' '.join(argv)} leaves the other process's lock",
                   lock.is_file() and lock.read_bytes() == HELD and lock.stat().st_mtime_ns == held)
        expect(f"{label}, lock held: the index is unchanged", _index(root) == before)
        lock.unlink()


def case_01_a_read_of_a_stale_index_leaves_it_and_takes_no_lock(expect):
    for label, root in zip(("main worktree", "linked worktree"), (w.path for w in _repo())):
        lock = _git_path(root, "index.lock")
        for argv, want in READS:
            _stale(root)
            before = _index(root)
            r = g.run(*argv, cwd=root, env=_env(), check=False, timeout=60)
            expect(f"{label}, stale stat: git {' '.join(argv)} leaves the index and makes no lock",
                   _index(root) == before and not lock.exists(), f"{r.returncode}: {r.stderr.strip()}")
            if want is not None:
                expect.equal(f"{label}, stale stat: git {' '.join(argv)} answers as git does", _got(argv, r, want),
                             want)


def case_02_control_git_itself_rewrites_the_stale_index(expect):
    # git run WITHOUT the door (the allow-listed control of test_door.py): a work-tree diff and describe --dirty rewrite
    # the stale index even with --no-optional-locks, and status does without it; so the arms above measure the door.
    repo, _ = _repo()
    for argv in (("--no-optional-locks", "diff", "--name-only"), ("--no-optional-locks", "describe", "--tags",
                                                                  "--dirty"),
                 ("status", "--porcelain")):
        _stale(repo.path)
        before = _index(repo.path)
        subprocess.run(["git", *argv], cwd=repo.path, env=_env(), capture_output=True, stdin=subprocess.DEVNULL,
                       timeout=60)
        expect(f"control: git {' '.join(argv)} run directly rewrites the stale index", _index(repo.path) != before)


def case_03_the_classifier_names_the_reads_that_write_the_index(expect):
    for argv, want in ((("diff",), True), (("diff", "HEAD"), True), (("diff", "--name-only", "x", "--", "p"), True),
                       (("-C", "d", "diff", "--stat"), True), (("diff", "a", "b"), False), (("diff", "a...b"), False),
                       (("diff", "--cached"), False), (("diff", "--no-index", "x", "y"), False),
                       (("describe", "--dirty"), True), (("describe", "--tags"), None), (("status",), None),
                       (("-c", "diff", "log"), None), (("log", "--", "diff"), None)):
        expect.equal(f"reads_work_tree_index{argv}", g.reads_work_tree_index(argv), want)


def case_04_the_runner_s_contract(expect):
    repo, _ = _repo()
    r = g.run("rev-parse", "HEAD", cwd=repo.path, env=_env())
    expect.equal("argv is git -C <cwd> --no-optional-locks <args>", r.args,
                 ["git", "-C", str(repo.path), g.NO_OPTIONAL_LOCKS, "rev-parse", "HEAD"])
    gone = g.run("rev-parse", "HEAD", cwd=repo.path / "no-such-directory", env=_env(), check=False)
    expect("a cwd that is gone is git's own failure (exit 128), never a process that could not start",
           gone.returncode == 128 and "no-such-directory" in gone.stderr, f"{gone.returncode}: {gone.stderr}")
    expect("text output", isinstance(r.stdout, str) and len(r.stdout.strip()) in (40, 64), repr(r.stdout))
    b = g.run("cat-file", "--batch-check", cwd=repo.path, env=_env(), input=b"HEAD\n", text=False)
    expect("bytes in, bytes out", isinstance(b.stdout, bytes) and b" commit " in b.stdout, repr(b.stdout))
    t = g.run("cat-file", "--batch-check", cwd=repo.path, env=_env(), input="HEAD\nv1\n")
    expect("a str input reaches git as LF lines (no CR in an object name)",
           t.stdout.count(" commit ") == 2 and "missing" not in t.stdout, t.stdout)
    try:
        g.run("rev-parse", "--verify", "no-such-ref", cwd=repo.path, env=_env())
        expect("a failure raises GitError", False, "no error")
    except g.GitError as e:
        expect("a failure raises GitError with git's exit code and the directory",
               e.returncode not in (0, None) and not e.timed_out and e.cwd == str(repo.path), str(e))
    u = g.run("rev-parse", "--verify", "no-such-ref", cwd=repo.path, env=_env(), check=False)
    expect("check=False returns the exit code", u.returncode != 0, str(u))
    expect("answer: git's output when it exits 0, None when it answers with a failure",
           g.answer("rev-parse", "--verify", "-q", "v1", cwd=repo.path, env=_env()) not in (None, "")
           and g.answer("rev-parse", "--verify", "-q", "no-such-ref", cwd=repo.path, env=_env()) is None)
    c = g.run("-C", str(repo.path), "rev-parse", "HEAD", env=_env())
    expect.equal("the door's flag follows the caller's leading -C pair", c.args[:4],
                 ["git", "-C", str(repo.path), g.NO_OPTIONAL_LOCKS])
    try:
        g.run("-c", "alias.nap=!sleep 30", "nap", cwd=repo.path, env=_env(), timeout=2)
        expect("a command past its bound raises GitError", False, "no error")
    except g.GitError as e:
        expect("a command past its bound raises GitError(timed_out), its tree killed",
               e.timed_out and e.returncode is None,
               str(e))
    with tempfile.TemporaryFile() as sink:
        g.run("cat-file", "--batch", cwd=repo.path, env=_env(), input=b"HEAD\n", text=False, stdout=sink)
        sink.seek(0)
        expect("stdout= receives the output", b" commit " in sink.readline())
    p = g.popen("cat-file", "--batch-check", cwd=repo.path, env=_env())
    out, _ = p.communicate(b"HEAD\n", timeout=60)
    expect("popen: a batch process answers on its pipes", b" commit " in out and p.returncode == 0, repr(out))
    try:
        g.popen("diff", cwd=repo.path, env=_env())
        expect("popen: a work-tree diff is refused", False, "started")
    except g.GitError:
        expect("popen: a work-tree diff is refused", True)


def case_05_a_same_second_edit_is_seen_through_the_private_index(expect):
    # git's racy-git rule: an entry whose cached time is not older than the index file's is re-read by content. Plant
    # one: an edit that keeps the size and the time git cached, with the index dated that same instant. A private copy
    # dated later would read the entry as settled and miss the edit.
    repo = ScratchRepo.init(scratch_dir("git-door-racy-"))
    f = repo.path / "r.txt"
    repo.write({"r.txt": "aaa\n"})
    cached = f.stat().st_mtime_ns - 1000 * 1_000_000_000   # older than the index git writes next: no smudged entry
    os.utime(f, ns=(cached, cached))
    repo.commit("one")
    f.write_bytes(b"bbb\n")
    os.utime(f, ns=(cached, cached))
    index = _git_path(repo.path, "index")
    os.utime(index, ns=(cached, cached))
    expect.equal("a work-tree diff through the door names the same-second edit",
                 g.run("diff", "--name-only", cwd=repo.path, env=_env()).stdout, "r.txt\n")


def case_06_a_writer_waits_out_a_held_lock(expect):
    repo = ScratchRepo.init(scratch_dir("git-door-waits-"))
    repo.commit("one", {"w.txt": "one\n"})
    (repo.path / "w.txt").write_text("two\n", encoding="utf-8", newline="\n")
    lock = _git_path(repo.path, "index.lock")
    lock.write_text("held", encoding="utf-8", newline="\n")
    try:
        g.run("add", "--", "w.txt", cwd=repo.path, env=_env())
        expect("without lock_waits a writer meeting a held index.lock is refused", False)
    except g.GitError as e:
        expect("without lock_waits a writer meeting a held index.lock is refused, git's words kept",
               "index.lock" in str(e), str(e))
    paused: list[float] = []

    def release(wait: float) -> None:
        paused.append(wait)
        lock.unlink()
    saved, g._pause = g._pause, release
    try:
        done = g.run("add", "--", "w.txt", cwd=repo.path, env=_env(), lock_waits=(0.01, 0.02))
    finally:
        g._pause = saved
    expect.equal("with lock_waits it waits once, then writes", (done.returncode, paused), (0, [0.01]))
    expect.equal("the write landed", g.run("diff", "--cached", "--name-only", cwd=repo.path, env=_env()).stdout,
                 "w.txt\n")


def case_07_the_command_line_door(expect):
    repo, _ = _repo()
    r = subprocess.run([sys.executable, g.__file__, "-C", str(repo.path), "log", "-1", "--format=%s"], env=_env(),
                       capture_output=True, text=True, encoding="utf-8", stdin=subprocess.DEVNULL, timeout=120)
    expect("python git.py <args>: git's output and exit code", r.returncode == 0 and r.stdout == "two\n",
           f"{r.returncode}: {r.stdout!r} {r.stderr!r}")
    r = subprocess.run([sys.executable, g.__file__, "-C", str(repo.path), "rev-parse", "--verify", "nope"], env=_env(),
                       capture_output=True, text=True, encoding="utf-8", stdin=subprocess.DEVNULL, timeout=120)
    expect("python git.py <args>: git's failure exit code", r.returncode == 128, f"{r.returncode}: {r.stderr!r}")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
