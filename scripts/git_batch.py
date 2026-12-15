#!/usr/bin/env python3
"""git_batch.py — THE BATCHED GIT READS OF THE SCRIPTS: one git process for many objects.

    import git_batch                                         # a script under scripts/ (sys.path holds scripts/)
    graph = git_batch.Ancestry.read(repo, tips)              # every commit beyond origin/main the tips reach
    graph.beyond(tip)                                        # `git rev-list <tip> ^origin/main`, from memory
    graph.on_base(tip)                                       # `git merge-base --is-ancestor <tip> origin/main`
    graph.on_base_line(tip)                                  # `git rev-list --first-parent origin/main` holds <tip>
    git_batch.resolve(repo, names)                           # `git rev-parse --verify -q <name>^{commit}`, each
    git_batch.diff_names(repo, [(commit, parent), ...])      # `git diff --name-only --no-renames <parent> <commit>`
    git_batch.diff_patches(repo, [(commit, parent), ...])    # `git diff -U0 --no-renames <parent> <commit>`
    git_batch.object_ids(repo, ["<rev>:<path>", ...])        # `git rev-parse -q --verify <rev>:<path>`, each
    git_batch.patch_ids(repo, [commit, ...])                 # `git show <commit> | git patch-id --stable`, each
    git_batch.tree_entries(repo, ["<rev>:<dir>", ...])       # `git ls-tree <rev>:<dir>`, each: {file name: object id}
    git_batch.path_ids(repo, rev, [path, ...])               # `git ls-tree <rev> -- <path>...`: {path: blob id}, no blob read
    git_batch.blobs(repo, [object id, ...])                  # `git cat-file blob <object id>`, each: (object id, bytes), one at a time
                                                             # (a partial clone's missing blobs: ONE batched fetch first)

    python scripts/git_batch.py --self-test                  # each reader against the one-process-per-object form

⛔ WHY (one commit measured on both runners). A Windows process start
costs tens of milliseconds where Linux pays about one, so a script that asks git one question per object (a branch, a
commit, a pair, a file) is bounded by process creation, not by its own logic: the script self-tests summed 1,444 s on
CI's Windows runner and 144 s on Linux, and GIT_TRACE2 over prune_worktrees.py's self-test counted 4,636 git processes.
The same per-object loop is the loop's and the session probe's runtime (the survey, the landing check, the planner's
in-flight sets), so it costs every session, not only the self-tests. Each reader here answers a whole list of questions
from ONE git process, so a caller's process count is its number of questions KINDS, not its number of objects.

WHAT EACH READER GUARANTEES
  resolve      one `git cat-file --batch-check` over `<name>^{commit}`: a name that is not a commit maps to None,
               never to a wrong commit; the answer count must equal the question count, or GitError.
  Ancestry     one `git log --format=%H %T %ct %P%x00%s --stdin <tips> --not <base>` (after one resolve of the tips
               and the base): the commits beyond the base with their parents, trees, committer dates and subjects. A tip that does not resolve RAISES
               (silently absent would read as "on the base", which the survey reads as MERGED and --apply deletes).
               A missing base excludes nothing (a repository that never fetched origin/main: every commit is beyond
               it), as `git rev-list <tip>` with no exclusion would. Its answers hold for the tips it read and every
               commit they reach; `extend` reads more tips into the same graph.
  on_base_line one `git rev-list --first-parent <base>`, read once and held: the commits of the base's OWN line (what a
               merge-queue landing leaves: each pull request's commits sit on the merge commit's second parent, never on
               this line). A branch whose tip is on it was cut from the base, or fast-forwarded to it, and has no commit
               of its own; a branch whose pull request merged has its tip off it. Read lazily, so a
               caller that never asks pays no process.
  diff_names / diff_patches
               one `git diff-tree --stdin --always -r --no-renames` over `<commit> <parent>` lines, so each pair
               gets exactly one header line (its commit) in input order, even when its diff is empty; a pair's
               answer is its block. A root commit's pair names git's empty tree as its parent.
  object_ids   one `git cat-file --batch-check` over `<rev>:<path>` lines; an absent path maps to ''.
  tree_entries / blobs
               one `git cat-file --batch` each: the files of many `<rev>:<dir>` trees, then the content of the distinct
               object ids they name (a note that did not change between two commits is read once, not once per commit).
               A directory a revision lacks maps to None; an id that is no blob raises.
  patch_ids    one `git diff-tree --stdin --root -p` piped into one `git patch-id --stable`: each commit's patch id
               (the key `git cherry` matches on); a merge commit and an empty commit have none and are absent.
Every reader raises GitError when git fails: an unmeasured answer is never read as an empty one.

⛔ THE CALLERS ASK THROUGH IT: `READERS` (the survey, the landing check, the planner and the readers it
was split into) spawn no `merge-base --is-ancestor`, `rev-list --count` or `log -1` outside their self-tests;
prune_worktrees.py's `drop_remote` (one question per branch an `--apply` deletes) is the one named exception. This
self-test holds it (`per_object_questions`, over the real files and a planted one).

⛔ A READ TAKES NO LOCK. `git status` refreshes the index and, when it can, writes the refreshed index back: it takes
`index.lock` for that while it runs, even with nothing to write. The lanes read every worktree (the survey's
`uncommitted`, the checkpoint, the readiness and settle reads, the landing's own state read), so a read of a worktree
can hold the lock at the instant a writer there (the landing's merge, a commit, a checkout) asks for it, and git refuses
the writer: `Unable to create '<worktree git dir>/index.lock': File exists`. git's own switch for this is the global
`--no-optional-locks` (GIT_OPTIONAL_LOCKS=0): the refresh stays in memory and the answer is the same. So every `status`
a live tool runs outside its self-tests passes it, before the subcommand; `locking_reads` holds every live Python, shell
and PowerShell file to that (the self-test runs it over the real tree and over planted cases), and the self-test replays
the survey's read against an index whose stat information is stale (its REPLAY arm).
Measured on git 2.56: `--no-optional-locks` keeps `status` off the index, but NOT a work-tree `git diff` (its refresh
when an entry's stat information is stale) nor `describe --dirty`, which write the index with or without it.
"""
from __future__ import annotations

import ast
import os
import pathlib
import re
import subprocess
import sys
import tempfile
from typing import Callable, Iterable, Iterator, Sequence
from standard_streams import ensure_utf8

BASE = "refs/remotes/origin/main"
#: The scripts whose code outside their self-tests asks git through these readers, never per object.
READERS = ("scripts/prune_worktrees.py", "scripts/orchestrator/landing_check.py", "scripts/orchestrator/plan_wave.py",
           "scripts/orchestrator/inflight.py", "scripts/orchestrator/clusters.py", "scripts/orchestrator/reports.py")
#: The one named exception: (the reader, the top-level function that may ask one question per branch it deletes).
PER_OBJECT_EXCEPTION = ("scripts/prune_worktrees.py", "drop_remote")
#: A per-object ancestry or last-commit question spelled as a git argument list.
PER_OBJECT_QUESTION = re.compile(r"""["']merge-base["']\s*,\s*["']--is-ancestor["']|["']rev-list["']\s*,\s*["']--count["']"""
                                 r"""|["']log["']\s*,\s*["']-1["']""")
_TOP_LEVEL_DEF = re.compile(r"^def (\w+)\(", re.MULTILINE)
EMPTY_TREE = "4b825dc642cb6eb9a060e54bf8d69288fbee4904"   # git's empty tree: a root commit's diff is taken against it


class GitError(RuntimeError):
    pass


def run(repo: pathlib.Path | str, *args: str, stdin: str | None = None) -> subprocess.CompletedProcess:
    """`git -C <repo> <args>`, text in and out as UTF-8 (errors replaced), output captured, unchecked."""
    return subprocess.run(["git", "-C", str(repo), *args], input=stdin, capture_output=True, text=True,
                          encoding="utf-8", errors="replace")


#: A caller's own git runner, `git(*args, cwd=<repo>, stdin=<text>)` (prune_worktrees.git's shape): a self-test's fake
#: answers the readers' batched commands through it. None runs git here (`run`).
Runner = Callable[..., subprocess.CompletedProcess]


def _checked(repo: pathlib.Path | str, *args: str, stdin: str | None = None, git: Runner | None = None) -> str:
    r = git(*args, cwd=repo, stdin=stdin) if git else run(repo, *args, stdin=stdin)
    if r.returncode != 0:
        raise GitError(f"git {' '.join(args[:3])} in {repo} failed ({r.returncode}): {r.stderr.strip()[:300]}")
    return r.stdout


def _batch_check(repo: pathlib.Path | str, specs: Sequence[str], git: Runner | None = None) -> list[tuple[str, str] | None]:
    """[(object id, type) | None] per spec, from ONE `git cat-file --batch-check` (`<spec> missing` -> None)."""
    if not specs:
        return []
    bad = [s for s in specs if not s or "\n" in s]
    if bad:
        raise GitError(f"git cat-file --batch-check cannot ask about {bad[0]!r}")
    lines = _checked(repo, "cat-file", "--batch-check=%(objectname) %(objecttype)",
                     stdin="".join(f"{s}\n" for s in specs), git=git).splitlines()
    if len(lines) != len(specs):
        raise GitError(f"git cat-file --batch-check answered {len(lines)} lines for {len(specs)} questions")
    out: list[tuple[str, str] | None] = []
    for line in lines:
        oid, _, kind = line.rpartition(" ")
        out.append(None if kind in ("missing", "ambiguous") else (oid, kind))
    return out


def resolve(repo: pathlib.Path | str, names: Iterable[str], git: Runner | None = None) -> dict[str, str | None]:
    """{name: its full commit id, or None when it names no commit} for every name, from ONE process."""
    uniq = list(dict.fromkeys(n for n in names if n))
    return {n: (a[0] if a and a[1] == "commit" else None)
            for n, a in zip(uniq, _batch_check(repo, [f"{n}^{{commit}}" for n in uniq], git))}


def object_ids(repo: pathlib.Path | str, specs: Sequence[str], git: Runner | None = None) -> list[str]:
    """[the object id of each `<rev>:<path>`, '' when absent], from ONE process."""
    return [a[0] if a else "" for a in _batch_check(repo, list(specs), git)]


def _object_stream(repo: pathlib.Path | str, specs: Sequence[str],
                   lazy: bool = True) -> Iterator[tuple[str, str, bytes] | None]:
    """(object id, type, content) | None per spec, in the questions' order, from ONE `git cat-file --batch` (`<spec>
    missing` and an ambiguous abbreviation -> None). The answers are written to a temporary file and read back one at a
    time, so a caller that reduces each object as it arrives holds one object, not the whole output. A short or torn
    output raises GitError. `lazy` False answers a partial clone's absent object `missing` instead of fetching it (git's
    GIT_NO_LAZY_FETCH), which is how `blobs` learns what to fetch in one batch."""
    if not specs:
        return
    bad = [s for s in specs if not s or "\n" in s]
    if bad:
        raise GitError(f"git cat-file --batch cannot ask about {bad[0]!r}")
    with tempfile.TemporaryFile() as out:
        r = subprocess.run(["git", "-C", str(repo), "cat-file", "--batch"], stdout=out, stderr=subprocess.PIPE,
                           input="".join(f"{s}\n" for s in specs).encode("utf-8"),
                           env=None if lazy else {**os.environ, "GIT_NO_LAZY_FETCH": "1"})
        if r.returncode != 0:
            raise GitError(f"git cat-file --batch in {repo} failed ({r.returncode}): {r.stderr.decode('utf-8', 'replace').strip()[:300]}")
        out.seek(0)
        for answered in range(len(specs)):
            try:
                header = out.readline().split()
                if header[-1] in (b"missing", b"ambiguous"):
                    yield None
                    continue
                size = int(header[2])
                data = out.read(size)
                if len(data) != size or out.read(1) != b"\n":
                    raise ValueError("the output ends inside an object")
            except (ValueError, IndexError) as e:
                raise GitError(f"git cat-file --batch answered {answered} objects for {len(specs)} questions: {e}") from e
            yield header[0].decode("ascii"), header[1].decode("ascii"), data


def tree_entries(repo: pathlib.Path | str, specs: Sequence[str]) -> list[dict[str, str] | None]:
    """[{file name: its object id} of each `<rev>:<path>` directory, or None when the revision has no such directory],
    from ONE process (`git ls-tree <rev>:<path>` for each, without the process). Files only: a subdirectory or a
    submodule is not an entry. A spec that names a file, not a directory, raises GitError."""
    out: list[dict[str, str] | None] = []
    for spec, found in zip(specs, _object_stream(repo, specs)):
        if found is None:
            out.append(None)
            continue
        oid, kind, data = found
        if kind != "tree":
            raise GitError(f"{spec} is a {kind}, not a tree")
        width, entries, at = len(oid) // 2, {}, 0   # the raw object id is half as long as its hex (20 bytes SHA-1, 32 SHA-256)
        while at < len(data):
            sp = data.index(b" ", at)
            nul = data.index(b"\0", sp)
            if data[at:sp] in (b"100644", b"100755", b"120000"):
                entries[data[sp + 1:nul].decode("utf-8", "replace")] = data[nul + 1:nul + 1 + width].hex()
            at = nul + 1 + width
        out.append(entries)
    return out


def path_ids(repo: pathlib.Path | str, rev: str, paths: Sequence[str]) -> dict[str, str] | None:
    """{path: blob id} of the files `paths` name in commit `rev` (a directory names its own entries; no recursion), from
    ONE `git ls-tree`, which reads trees only: in a partial clone it fetches no blob, so the ids it gives can be fetched
    in one batch (`blobs`). A path the commit lacks is absent; None when `rev` names no commit. The paths go on the command
    line, so a long list is asked in runs of at most PATH_ARGS_BUDGET characters each (Windows caps a command line at
    32,767), one process per run (a pin's read-ahead names hundreds of files). The process runs IN `repo`
    (its working directory, not `-C`): the paths are relative to it, and the self-tests' read tracer resolves a path
    argument against the process's own directory. No path asked is no file named: `{}` once `rev` verifies as a commit
    (`git ls-tree <rev> --` with no path would list the root tree)."""
    if not paths:
        r = subprocess.run(["git", "rev-parse", "-q", "--verify", f"{rev}^{{commit}}"], cwd=repo, capture_output=True)
        return {} if r.returncode == 0 else None
    out: dict[str, str] = {}
    for run_of in _argument_runs(list(paths)):
        r = subprocess.run(["git", "ls-tree", "-z", f"{rev}^{{commit}}", "--", *run_of], cwd=repo, capture_output=True)
        if r.returncode != 0:
            return None
        for rec in r.stdout.decode("utf-8").split("\0"):
            if rec:
                meta, _, path = rec.partition("\t")
                _, kind, oid = meta.split()
                if kind == "blob":
                    out[path] = oid
    return out


#: The characters of path arguments one `path_ids` process takes: well under Windows' 32,767-character command line.
PATH_ARGS_BUDGET = 16_000


def _argument_runs(args: list[str]) -> Iterator[list[str]]:
    """`args` in order, cut into runs whose lengths (a separator each included) stay within PATH_ARGS_BUDGET; an empty
    list is no run."""
    run_of: list[str] = []
    size = 0
    for a in args:
        if run_of and size + len(a) + 1 > PATH_ARGS_BUDGET:
            yield run_of
            run_of, size = [], 0
        run_of.append(a)
        size += len(a) + 1
    if run_of:
        yield run_of


def blobs(repo: pathlib.Path | str, oids: Iterable[str]) -> Iterator[tuple[str, bytes]]:
    """(object id, its content) for every distinct id, from ONE process in a full clone, one blob at a time: a caller that
    reduces each blob as it arrives (counts, a parsed frontmatter) holds one blob, however many ids it asked. An id that
    names no blob raises GitError: a caller that read it out of a tree must find it. The order is the questions' in a full
    clone; in a partial clone the blobs it already held come first.

    ⛔ A PARTIAL CLONE FETCHES ITS MISSING BLOBS IN ONE REQUEST (a merge-queue run depends on it). CI checks out
    with `filter: blob:none`, and `git cat-file --batch` fetches each absent blob from the promisor remote by itself, one
    round trip per blob: the witness-loss audit read a base commit's 4,214 inventory records that way and was cancelled
    after 8.5 minutes. The first pass reads with lazy fetching off; the ids it reports missing are fetched in ONE `git
    fetch --stdin` from the promisor remote (`fetch_missing`), and only they are read again."""
    uniq = list(dict.fromkeys(o for o in oids if o))
    missing: list[str] = []
    for oid, found in zip(uniq, _object_stream(repo, uniq, lazy=False)):
        if found is None:
            missing.append(oid)
        elif found[1] != "blob":
            raise GitError(f"{oid} is not a blob in {repo}")
        else:
            yield oid, found[2]
    if missing:
        fetch_missing(repo, missing)
        for oid, found in zip(missing, _object_stream(repo, missing)):
            if found is None or found[1] != "blob":
                raise GitError(f"{oid} is not a blob in {repo}")
            yield oid, found[2]


def fetch_missing(repo: pathlib.Path | str, oids: Sequence[str]) -> None:
    """Fetch the objects `oids` a partial clone lacks from its promisor remote, in ONE request: the command git runs for
    one lazily fetched object (promisor-remote.c), given every id at once. Nothing to do without a promisor remote: an
    object a full clone lacks is not there to fetch, and the reader that asked raises on it."""
    remotes = [key[len("remote."):-len(".promisor")] for key, _, value in
               (line.partition(" ") for line in run(repo, "config", "--get-regexp", r"^remote\..*\.promisor$")
                .stdout.splitlines()) if value.strip() == "true"]
    if not remotes:
        return
    # Bytes, not text: a text pipe on Windows writes CRLF, and `fetch --stdin` reads the CR as part of the id.
    r = subprocess.run(["git", "-C", str(repo), "-c", "fetch.negotiationAlgorithm=noop", "fetch", remotes[0], "--no-tags",
                        "--no-write-fetch-head", "--recurse-submodules=no", "--filter=blob:none", "--stdin"],
                       input="".join(f"{o}\n" for o in oids).encode("ascii"), capture_output=True)
    if r.returncode != 0:
        raise GitError(f"git fetch of {len(oids)} missing object(s) in {repo} failed ({r.returncode}): "
                       f"{r.stderr.decode('utf-8', 'replace').strip()[:300]}")


def patch_ids(repo: pathlib.Path | str, commits: Iterable[str], git: Runner | None = None) -> dict[str, str]:
    """{commit: its stable patch id} for every commit that HAS one, from TWO processes whatever the count
    (`git diff-tree --stdin --root -p --no-renames | git patch-id --stable`). Two commits that make the same change
    (a cherry-pick, a replay onto another base) share an id: it is the key `git cherry` matches on, read for a whole
    list at once. A merge commit and a commit whose diff is empty have no patch, so they are absent from the answer."""
    uniq = list(dict.fromkeys(c for c in commits if c))
    if not uniq:
        return {}
    diffs = _checked(repo, "diff-tree", "--stdin", "--root", "-p", "--no-renames",
                     stdin="".join(f"{c}\n" for c in uniq), git=git)
    out: dict[str, str] = {}
    for line in _checked(repo, "patch-id", "--stable", stdin=diffs, git=git).splitlines():
        pid, _, commit = line.partition(" ")
        if pid and commit:
            out[commit.strip()] = pid
    return out


class Ancestry:
    """The commits beyond a base that a set of tips reach, with each one's parents and tree."""

    def __init__(self, repo: pathlib.Path | str | None, base: str | None,
                 parents: dict[str, tuple[str, ...]], trees: dict[str, str] | None = None,
                 names: dict[str, str | None] | None = None):
        self.repo, self.base = repo, base
        self._parents, self._trees = dict(parents), dict(trees or {})
        self._times: dict[str, int] = {}
        self._subjects: dict[str, str] = {}
        self._names: dict[str, str | None] = dict(names or {})
        self._beyond: dict[str, frozenset[str]] = {}
        self._base_tree: str | None = None
        self._base_line: frozenset[str] | None = None

    @classmethod
    def read(cls, repo: pathlib.Path | str, tips: Iterable[str], base: str = BASE) -> "Ancestry":
        """The graph of `tips` beyond `base`: one resolve of the tips and the base, one `git log`."""
        graph = cls(repo, base, {})
        graph.extend(tips)
        return graph

    @classmethod
    def of(cls, parents: dict[str, Sequence[str]], names: dict[str, str] | None = None,
           subjects: dict[str, str] | None = None) -> "Ancestry":
        """A graph from a known parent map (a self-test's fake: no repository, no git)."""
        graph = cls(None, None, {c: tuple(p) for c, p in parents.items()}, names=dict(names or {}))
        graph._subjects.update(subjects or {})
        return graph

    def sha(self, name: str) -> str | None:
        """The full commit id of `name` (a branch, an abbreviation, a full id), resolved once and cached; None when it
        names no commit."""
        if name not in self._names:
            self.names(name)
        return self._names[name]

    def names(self, *names: str) -> dict[str, str | None]:
        """Resolve every name not yet known in ONE process; {name: full commit id | None}."""
        todo = [n for n in dict.fromkeys(names) if n and n not in self._names]
        if todo:
            if self.repo is None:
                self._names.update({n: (n if n in self._parents else None) for n in todo})
            else:
                self._names.update(resolve(self.repo, todo))
        return {n: self._names.get(n) for n in names}

    def extend(self, tips: Iterable[str]) -> None:
        """Read `tips` (and every commit they reach beyond the base) into the graph: one resolve, one `git log` for
        the tips not already in it. A tip that names no commit raises GitError."""
        tips = list(dict.fromkeys(t for t in tips if t))
        known = self.names(*tips, *([self.base] if self.base else []))
        missing = [t for t in tips if not known[t]]
        if missing:
            raise GitError(f"not a commit in {self.repo}: {', '.join(missing[:5])}")
        todo = [known[t] for t in tips if known[t] not in self._parents]
        if not todo or self.repo is None:
            return
        base = known.get(self.base) if self.base else None
        out = _checked(self.repo, "log", "--format=%H %T %ct %P%x00%s", "--stdin",
                       stdin="".join(f"{c}\n" for c in todo) + (f"--not\n{base}\n" if base else ""))
        for line in out.splitlines():
            ids, _, subject = line.partition("\0")
            commit, tree, when, *parents = ids.split()
            self._parents[commit], self._trees[commit], self._times[commit] = tuple(parents), tree, int(when)
            self._subjects[commit] = subject
        self._beyond.clear()

    def subject(self, commit: str) -> str:
        """The subject line of a commit beyond the base."""
        return self._subjects[self._full(commit)]

    def time(self, commit: str) -> int:
        """The committer date (seconds since the epoch) of a commit beyond the base."""
        return self._times[self._full(commit)]

    def newest_first(self, commits: Iterable[str]) -> list[str]:
        """`commits` (beyond the base) newest first by committer date, as `git rev-list` lists them."""
        return sorted(commits, key=lambda c: (-self._times.get(c, 0), c))

    def base_tree(self) -> str:
        """The base's tree id ('' when the base names no commit), read once."""
        if self._base_tree is None:
            base = self.sha(self.base) if self.base and self.repo is not None else None
            self._base_tree = object_ids(self.repo, [f"{base}^{{tree}}"])[0] if base else ""
        return self._base_tree

    def on_base(self, commit: str) -> bool:
        """`commit` (a tip this graph read, or a commit one reaches) is the base or an ancestor of it."""
        return self._full(commit) not in self._parents

    def on_base_line(self, commit: str) -> bool:
        """`commit` is on the base's first-parent line (`git rev-list --first-parent <base>`): a commit of the base's own
        history, as opposed to one a merged branch brought in through a merge commit's second parent. False when the
        base names no commit. The line is read once, in one process."""
        if self._base_line is None:
            base = self.sha(self.base) if self.base and self.repo is not None else None
            self._base_line = (frozenset(_checked(self.repo, "rev-list", "--first-parent", base).split())
                               if base else frozenset())
        return self._full(commit) in self._base_line

    def is_ancestor(self, ancestor: str, commit: str) -> bool:
        """`git merge-base --is-ancestor <ancestor> <commit>` for two names this graph read: from memory when `ancestor`
        is beyond the base (it is then an ancestor exactly when `commit` reaches it beyond the base); asked of git when
        it is on the base, the one case the graph cannot see (`commit` may or may not contain that much of the base)."""
        a, c = self.sha(ancestor), self.sha(commit)
        if not a or not c:
            return False
        if a in self._parents:
            return a in self.beyond(c)
        return self.repo is not None and run(self.repo, "merge-base", "--is-ancestor", a, c).returncode == 0

    def beyond(self, commit: str) -> frozenset[str]:
        """Every commit `commit` reaches that the base does not (`git rev-list <commit> ^<base>`); empty when it is on
        the base."""
        start = self._full(commit)
        if start in self._beyond:
            return self._beyond[start]
        seen: set[str] = set()
        stack = [start] if start in self._parents else []
        while stack:
            c = stack.pop()
            if c in seen:
                continue
            seen.add(c)
            stack.extend(p for p in self._parents[c] if p in self._parents and p not in seen)
        self._beyond[start] = frozenset(seen)
        return self._beyond[start]

    def own(self, commit: str) -> list[str]:
        """The commits beyond the base that are `commit`'s own work: its first-parent line down to the base (`git
        rev-list --first-parent --no-merges <commit> ^<base>`), merge commits aside. A branch merged into it (another
        branch's commits, reached through a merge's second parent) and the merge that brought it are not its own."""
        out, c = [], self._full(commit)
        while c in self._parents:
            ps = self._parents[c]
            if len(ps) <= 1:
                out.append(c)
            c = ps[0] if ps else ""
        return out

    def parents(self, commit: str) -> tuple[str, ...]:
        """The parents of a commit beyond the base."""
        return self._parents[self._full(commit)]

    def tree(self, commit: str) -> str:
        """The tree of a commit beyond the base."""
        return self._trees[self._full(commit)]

    def _full(self, commit: str) -> str:
        if commit in self._parents:
            return commit
        return self._names.get(commit) or commit


def _diff_tree(repo: pathlib.Path | str, pairs: Sequence[tuple[str, str]], args: Sequence[str],
               pathspec: Sequence[str], git: Runner | None) -> list[list[str]]:
    """The output lines of ONE `git diff-tree --stdin --always -r --no-renames <args>` per (commit, parent) pair, in
    input order: `--always` gives every pair its header line (the commit) even when its diff is empty. A pair whose
    parent is EMPTY_TREE (a root commit) is sent as the commit alone, which `--root` diffs against the empty tree
    (`<commit> <parent>` takes only a commit as the parent)."""
    if not pairs:
        return []
    lines = _checked(repo, "diff-tree", "--stdin", "--always", "--root", "-r", "--no-renames", *args,
                     *(["--", *pathspec] if pathspec else []),
                     stdin="".join(f"{c}\n" if p == EMPTY_TREE else f"{c} {p}\n" for c, p in pairs),
                     git=git).splitlines()
    blocks: list[list[str]] = []
    want = iter(c for c, _ in pairs)
    nxt = next(want)
    for line in lines:
        if nxt is not None and line == nxt:
            blocks.append([])
            nxt = next(want, None)
        elif blocks:
            blocks[-1].append(line)
        else:
            raise GitError(f"git diff-tree --stdin answered {line!r} before its first header")
    if len(blocks) != len(pairs):
        raise GitError(f"git diff-tree --stdin answered {len(blocks)} blocks for {len(pairs)} pairs")
    return blocks


def diff_names(repo: pathlib.Path | str, pairs: Sequence[tuple[str, str]], *pathspec: str,
               git: Runner | None = None) -> list[set[str]]:
    """[the files each (commit, parent) pair changes], renames off (a moved file counts at both paths). Both sides of a
    pair are object ids (`git diff-tree --stdin` reads hex, never a ref name)."""
    return [{s for s in b if s.strip()} for b in _diff_tree(repo, pairs, ["--name-only"], pathspec, git)]


def diff_patches(repo: pathlib.Path | str, pairs: Sequence[tuple[str, str]], *pathspec: str,
                 git: Runner | None = None) -> list[str]:
    """[the -U0 patch of each (commit, parent) pair], renames off; object ids on both sides, as diff_names."""
    return ["\n".join(b) for b in _diff_tree(repo, pairs, ["-p", "-U0"], pathspec, git)]


def per_object_questions(rel: str, source: str) -> list[str]:
    """`line <n> in <function>` of each per-object git question in `source`'s code above its `def self_test(`, but the
    named exception's (PER_OBJECT_EXCEPTION). `rel` is the file's repository path."""
    selftest = re.search(r"^def self_test\(", source, re.MULTILINE)
    code = source[:selftest.start()] if selftest else source
    hits = []
    for m in PER_OBJECT_QUESTION.finditer(code):
        defs = _TOP_LEVEL_DEF.findall(code, 0, m.start())
        function = defs[-1] if defs else ""
        if (rel, function) != PER_OBJECT_EXCEPTION:
            hits.append(f"line {code.count(chr(10), 0, m.start()) + 1} in {function or 'module level'}")
    return hits


#: The git subcommands whose read takes the index lock unless the global NO_OPTIONAL_LOCKS precedes them.
OPTIONAL_LOCK_READS = frozenset({"status"})
NO_OPTIONAL_LOCKS = "--no-optional-locks"
#: git's global options that take a value as the next argument.
_GLOBAL_VALUED = frozenset({"-C", "-c"})
#: A shell or PowerShell `git … <OPTIONAL_LOCK_READS>` whose global options (before the subcommand) are group 1.
_SHELL_READ = re.compile(r"""(?<![\w.$-])git(?:\.exe)?((?:\s+(?:-[Cc]\s+(?:"[^"]*"|'[^']*'|\S+)|--?[\w-]+(?:=\S+)?))*)"""
                         r"\s+(" + "|".join(sorted(OPTIONAL_LOCK_READS)) + r")\b")


def _argv_tokens(call: ast.Call) -> list[str | None]:
    """The call's positional arguments flattened through list and tuple literals, starred lists and `+`: each string
    constant, and None for anything else (a path held in a name, an expression)."""
    out: list[str | None] = []

    def add(n: ast.AST) -> None:
        if isinstance(n, (ast.List, ast.Tuple)):
            for e in n.elts:
                add(e)
        elif isinstance(n, ast.Starred):
            add(n.value)
        elif isinstance(n, ast.BinOp) and isinstance(n.op, ast.Add):
            add(n.left)
            add(n.right)
        else:
            out.append(n.value if isinstance(n, ast.Constant) and isinstance(n.value, str) else None)
    for a in call.args:
        add(a)
    return out


def _callee(call: ast.Call) -> str:
    """The callee's dotted name (`git`, `RealClose._git`, `git_batch.run`); '' for any other callee."""
    parts, f = [], call.func
    while isinstance(f, ast.Attribute):
        parts.append(f.attr)
        f = f.value
    if isinstance(f, ast.Name):
        parts.append(f.id)
    return ".".join(reversed(parts))


def _locking_read(tokens: list[str | None], runs_git: bool) -> str | None:
    """The subcommand of a git call that takes the index lock (OPTIONAL_LOCK_READS) with no NO_OPTIONAL_LOCKS before it;
    None for any other call. `runs_git`: the callee is a git runner, so its argv may leave out the leading `git`."""
    if tokens and tokens[0] in ("git", "git.exe"):
        tokens = tokens[1:]
    elif not runs_git:
        return None
    seen: list[str] = []
    i = 0
    while i < len(tokens):
        t = tokens[i]
        if t is None:
            i += 1
        elif t.startswith("-"):
            seen.append(t)
            i += 2 if t in _GLOBAL_VALUED else 1
        else:
            return t if t in OPTIONAL_LOCK_READS and NO_OPTIONAL_LOCKS not in seen else None
    return None


def locking_reads(rel: str, source: str) -> list[str]:
    """`<rel>:<line>: git <subcommand> without --no-optional-locks` for each git read in `source` that takes the index
    lock (module docstring, A READ TAKES NO LOCK). In a Python file: a call outside its self-test code
    (scratch_repo.self_test_scopes) whose argv is a git argv (a literal list beginning with "git") or whose callee is a
    git runner (a dotted name holding `git`). In a shell or PowerShell file: a `git … status` that is no comment."""
    if rel.endswith(".py"):
        import scratch_repo  # noqa: PLC0415  (scripts/: the one reading of what is self-test code)
        tree = ast.parse(source, filename=rel)
        named, reached = scratch_repo.self_test_scopes(tree, scratch_repo.standalone_test(rel))
        tests = {id(n) for s in (*named, *reached) for n in ast.walk(s)}
        found = {(node.lineno, sub) for node in ast.walk(tree)
                 if isinstance(node, ast.Call) and id(node) not in tests
                 and (sub := _locking_read(_argv_tokens(node), "git" in _callee(node).lower()))}
        return [f"{rel}:{line}: git {sub} without {NO_OPTIONAL_LOCKS}" for line, sub in sorted(found)]
    return [f"{rel}:{n}: git {m.group(2)} without {NO_OPTIONAL_LOCKS}"
            for n, line in enumerate(source.splitlines(), 1)
            for m in _SHELL_READ.finditer(line.split("#", 1)[0])
            if NO_OPTIONAL_LOCKS not in m.group(1).split()]


def locking_reads_in(root: pathlib.Path) -> list[str]:
    """`locking_reads` over every live tool (live_tools.tracked) that is Python, shell or PowerShell."""
    import live_tools  # noqa: PLC0415  (scripts/: the one listing of the live tools)
    import scratch_repo  # noqa: PLC0415
    return [h for rel in live_tools.tracked(root, (".py", ".sh", ".ps1", ".psm1"), scratch_repo.git_env())
            for h in locking_reads(rel, (root / rel).read_text(encoding="utf-8"))]


# ── self-test: each reader against the one-process-per-object form it replaces ──────────────────────────────────────
def self_test() -> int:
    from scratch_repo import ScratchRepo, isolate, remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one fixture)
    fails: list[str] = []

    def check(name: str, ok: bool, detail: object = "") -> None:
        print(f"  {'ok  ' if ok else 'FAIL'} {name}" + ("" if ok else f": {detail}"))
        if not ok:
            fails.append(name)

    tmp = scratch_dir("git-batch-selftest-")
    try:
        isolate()
        repo = ScratchRepo.init(tmp / "repo")
        r = repo.path
        repo.commit("root", {"a.txt": "one\n", "kb/Work/PB1.md": "status: open\n"})
        root = repo.git("rev-parse", "HEAD")
        repo.git("update-ref", BASE, "HEAD")
        repo.git("switch", "-q", "-c", "side")
        repo.commit("side", {"b.txt": "two\n"})
        repo.git("switch", "-q", "main")
        repo.commit("main", {"a.txt": "uno\n", "kb/Work/PB1.md": "status: landed\n"})
        repo.git("merge", "-q", "--no-ff", "side", "-m", "merge side")
        merge = repo.git("rev-parse", "HEAD")
        repo.git("switch", "-q", "-c", "empty")
        repo.git("commit", "-q", "--allow-empty", "-m", "nothing")
        empty = repo.git("rev-parse", "HEAD")

        got = resolve(r, ["main", "side", root[:10], "nope", "HEAD:a.txt"])
        want = {n: (repo.run("rev-parse", "--verify", "-q", f"{n}^{{commit}}").stdout.strip() or None)
                for n in ("main", "side", root[:10], "nope", "HEAD:a.txt")}
        check("resolve: each name as `rev-parse --verify -q <name>^{commit}` answers it (None for a non-commit)",
              got == want and got["nope"] is None and got["HEAD:a.txt"] is None, (got, want))

        graph = Ancestry.read(r, ["main", "side", "empty"])
        for tip in ("main", "side", "empty", root):
            listed = set(repo.git("rev-list", tip, f"^{BASE}").split())
            check(f"Ancestry.beyond({tip[:10]}) is `rev-list <tip> ^base`", graph.beyond(graph.sha(tip) or tip) == listed,
                  (sorted(graph.beyond(graph.sha(tip) or tip)), sorted(listed)))
            check(f"Ancestry.on_base({tip[:10]}) is `merge-base --is-ancestor <tip> base`",
                  graph.on_base(graph.sha(tip) or tip)
                  == (repo.run("merge-base", "--is-ancestor", tip, BASE).returncode == 0))
        check("Ancestry: parents and tree as `rev-list --parents` / `<c>^{tree}` read them",
              graph.parents(merge) == tuple(repo.git("rev-list", "--parents", "-n", "1", merge).split()[1:])
              and graph.tree(merge) == repo.git("rev-parse", f"{merge}^{{tree}}"))
        asked = [(a, b) for a in ("side", "empty", root, "main") for b in ("main", "side", "empty")]
        got_anc = [graph.is_ancestor(a, b) for a, b in asked]
        want_anc = [repo.run("merge-base", "--is-ancestor", a, b).returncode == 0 for a, b in asked]
        check("Ancestry.is_ancestor is `merge-base --is-ancestor` (from memory beyond the base, from git on it)",
              got_anc == want_anc, list(zip(asked, got_anc, want_anc)))
        try:
            Ancestry.read(r, ["main", "no-such-branch"])
            check("Ancestry: a tip that names no commit raises (never 'on the base')", False)
        except GitError:
            check("Ancestry: a tip that names no commit raises (never 'on the base')", True)
        nobase = Ancestry.read(r, ["side"], base="refs/remotes/origin/nosuch")
        check("Ancestry: a missing base excludes nothing (every commit the tip reaches)",
              nobase.beyond(nobase.sha("side")) == set(repo.git("rev-list", "side").split()))
        fake = Ancestry.of({"c2": ("c1",), "c1": ()})
        check("Ancestry.of: a known parent map, no git", fake.beyond("c2") == {"c1", "c2"} and fake.on_base("c0"))
        onmain = Ancestry.read(r, ["side", "empty"], base="main")   # main holds the merge: `side` is its second parent
        line = set(repo.git("rev-list", "--first-parent", "main").split())
        every = repo.git("rev-list", "main").split()
        check("Ancestry.on_base_line: `rev-list --first-parent <base>` holds it; a merged branch's own commit is off it",
              all(onmain.on_base_line(c) == (c in line) for c in every) and onmain.on_base_line(merge)
              and onmain.on_base_line(root) and onmain.sha("side") in every and not onmain.on_base_line("side")
              and not onmain.on_base_line("empty"), (line, every))
        check("Ancestry.on_base_line: a missing base, or a graph with no repository, holds nothing",
              not nobase.on_base_line(nobase.sha("side")) and not fake.on_base_line("c1"))

        pairs = [(merge, p) for p in graph.parents(merge)] + [(empty, merge), (root, EMPTY_TREE)]
        names = diff_names(r, pairs)
        each = [set(repo.git("diff", "--name-only", "--no-renames", p, c).split()) for c, p in pairs]
        check("diff_names: one block per pair, empty diffs included, as `git diff --name-only` per pair",
              names == each, (names, each))
        patches = diff_patches(r, pairs, "kb/Work/")
        each_p = [repo.git("diff", "-U0", "--no-renames", p, c, "--", "kb/Work/") for c, p in pairs]
        check("diff_patches: each pair's -U0 patch of the pathspec, as `git diff -U0` per pair",
              [("+status: landed" in x, "-status: open" in x) for x in patches]
              == [("+status: landed" in x, "-status: open" in x) for x in each_p], (patches, each_p))

        ids = object_ids(r, [f"{merge}:a.txt", f"{merge}:b.txt", f"{root}:b.txt"])
        check("object_ids: each `<rev>:<path>` as `rev-parse -q --verify` answers it ('' when absent)",
              ids == [repo.run("rev-parse", "-q", "--verify", s).stdout.strip()
                      for s in (f"{merge}:a.txt", f"{merge}:b.txt", f"{root}:b.txt")], ids)

        global PATH_ARGS_BUDGET
        asked_paths = ["a.txt", "b.txt", "no/such.txt", "kb/Work/PB1.md"]
        whole, saved = path_ids(r, merge, asked_paths), PATH_ARGS_BUDGET
        PATH_ARGS_BUDGET = 8   # one path per run
        try:
            cut = path_ids(r, merge, asked_paths)
        finally:
            PATH_ARGS_BUDGET = saved
        check("path_ids: a list longer than the command-line budget is asked in runs, with the one run's answer (PB6776)",
              cut == whole and set(whole or {}) == {"a.txt", "b.txt", "kb/Work/PB1.md"}
              and list(_argument_runs(["abcd", "efgh", "ij"])) == [["abcd", "efgh", "ij"]], (cut, whole))
        check("path_ids: a revision that names no commit is None", path_ids(r, "0" * 40, ["a.txt"]) is None)
        check("path_ids: no path asked names no file, never the root tree's; None still when the revision names no "
              "commit; and an empty list is no argument run",
              path_ids(r, merge, []) == {} and path_ids(r, "0" * 40, []) is None and list(_argument_runs([])) == [],
              (path_ids(r, merge, []), list(_argument_runs([]))))

        specs = [f"{root}:kb/Work", f"{merge}:kb/Work", f"{merge}:kb", f"{merge}:no/such/dir"]
        listed = tree_entries(r, specs)
        each_tree = [{n: repo.git("rev-parse", f"{s}/{n}") for n in repo.git("ls-tree", "--name-only", s).split()}
                     if repo.run("rev-parse", "-q", "--verify", s).returncode == 0 else None for s in specs]
        each_tree[2] = {}   # kb holds only the directory Work: files only
        check("tree_entries: each `<rev>:<dir>` as `ls-tree` lists its files (subdirectories left out; None for no such "
              "directory)", listed == each_tree and listed[3] is None, (listed, each_tree))
        try:
            tree_entries(r, [f"{merge}:a.txt"])
            check("tree_entries: a spec that names a file raises", False)
        except GitError:
            check("tree_entries: a spec that names a file raises", True)
        wanted = [oid for entries in listed if entries for oid in entries.values()]
        got_blobs = list(blobs(r, [*wanted, *wanted, ""]))
        check("blobs: each distinct object id as `cat-file blob` reads it, once however often it is asked",
              dict(got_blobs) == {o: repo.run("cat-file", "blob", o, binary=True).stdout for o in set(wanted)}
              and len(got_blobs) == len(set(wanted)), got_blobs)
        try:
            list(blobs(r, ["0" * 40]))
            check("blobs: an id that names no blob raises", False)
        except GitError:
            check("blobs: an id that names no blob raises", True)
        check("tree_entries and blobs: no questions, no process", tree_entries(r, []) == [] and list(blobs(r, [])) == [])

        repo.git("switch", "-q", "-c", "orig", root)
        repo.commit("orig", {"c.txt": "three\n"})
        orig = repo.git("rev-parse", "HEAD")
        repo.git("switch", "-q", "-c", "replayed", "main")
        repo.git("cherry-pick", orig)
        replayed = repo.git("rev-parse", "HEAD")
        pids = patch_ids(r, [orig, replayed, merge, empty, root, orig, ""])
        each_pid = {c: run(r, "patch-id", "--stable", stdin=repo.run("show", c).stdout).stdout.split()[0]
                    for c in (orig, replayed, root)}
        check("patch_ids: each commit as `git show | git patch-id --stable` gives it, a root commit included, merges absent",
              pids == each_pid and merge not in pids and empty not in pids, (pids, each_pid))
        check("patch_ids: a cherry-pick of a commit shares its id (the key `git cherry` matches on)",
              pids[orig] == pids[replayed] and orig != replayed)
        check("patch_ids: no commits, no process", patch_ids(r, []) == {} and patch_ids(r, [""]) == {})

        # REPLAY: a read of a worktree takes no index lock. A writer there (the landing's merge) was refused because
        # a lane's `git status` held `index.lock`; status takes it to write back the index it refreshed. The index is
        # made stale for one entry (its file's stat information changed, its content not), so a status that writes
        # the index back is seen to: the control, the bare form, rewrites it; the survey's read leaves it as it is,
        # and answers the same while a writer holds the lock.
        import prune_worktrees  # noqa: PLC0415  (scripts/: the survey, whose read of every worktree is replayed)
        lw = ScratchRepo.init(tmp / "lockfree")
        lw.commit("base", {"f.txt": "same\n"})
        index = pathlib.Path(lw.git("rev-parse", "--absolute-git-dir")) / "index"

        stamps = iter(range(1_000_000_000, 1_000_000_100))

        def stale() -> bytes:
            """The index's bytes once f.txt's modification time differs from every time the index has recorded."""
            t = next(stamps)
            os.utime(lw.path / "f.txt", (t, t))
            return index.read_bytes()

        before = stale()
        control = lw.run("status", "--porcelain")
        check("REPLAY control: the bare `git status` writes back the index it refreshed (so it took index.lock)",
              control.returncode == 0 and index.read_bytes() != before, control.stderr)
        before = stale()
        dirty = prune_worktrees.uncommitted(lw.path)
        check("REPLAY: the survey's read of a worktree (prune_worktrees.uncommitted) leaves the index as it was",
              dirty == 0 and index.read_bytes() == before, dirty)
        lock = index.with_name("index.lock")
        lock.write_bytes(b"a writer's")
        try:
            held = prune_worktrees.uncommitted(lw.path)
            check("REPLAY: while a writer holds index.lock, the read answers the same and leaves the writer's lock",
                  held == 0 and lock.read_bytes() == b"a writer's", held)
        finally:
            lock.unlink()
    finally:
        remove_tree(tmp)
    planted = ("def survey(b):\n    git('merge-base', '--is-ancestor', b, 'origin/main')\n\n"
               "def drop_remote(b):\n    git('merge-base', '--is-ancestor', b, 'x')\n\n"
               "def self_test():\n    git('log', '-1', 'x')\n")
    check("callers: a planted per-branch question is a hit; drop_remote's is excused only in prune_worktrees.py, and a "
          "self-test's is no code",
          per_object_questions("scripts/other.py", planted) == ["line 2 in survey", "line 5 in drop_remote"]
          and per_object_questions(PER_OBJECT_EXCEPTION[0], planted) == ["line 2 in survey"],
          per_object_questions("scripts/other.py", planted))
    root = pathlib.Path(__file__).resolve().parents[1]
    hits = {rel: h for rel in READERS if (h := per_object_questions(rel, (root / rel).read_text(encoding="utf-8")))}
    check("callers: the survey, the landing check and the planner's readers ask git no per-object ancestry or "
          "last-commit question: they read it from Ancestry, diff_names/diff_patches and object_ids", not hits, hits)
    planted_reads = {
        "scripts/a.py": ("import subprocess\n"
                         "def dirty(wt):\n"
                         "    return git(wt, 'status', '--porcelain')\n"
                         "def flagged(wt):\n"
                         "    return _git(wt, '--no-optional-locks', 'status')\n"
                         "def argv(wt):\n"
                         "    return subprocess.run(['git', '-C', str(wt), 'status', '-z'])\n"
                         "def late(wt):\n"
                         "    return subprocess.run(['git', 'status', '--no-optional-locks'])\n"
                         "def other(wt):\n"
                         "    return git(wt, '-c', 'status.short=true', 'log', '-1')\n"
                         "def tool(p):\n"
                         "    return p.add_parser('status')\n"
                         "def self_test():\n"
                         "    return git('.', 'status')\n"),
        "scripts/b.sh": ("git status --porcelain\n"
                         "git -C \"$wt\" --no-optional-locks status\n"
                         "wgit status\n"
                         "# git status in a comment\n"
                         "git.exe -C x status -s\n"),
    }
    found = [h for rel, src in planted_reads.items() for h in locking_reads(rel, src)]
    check("locking_reads: a status by a git runner, by a git argv and in a shell line is a hit (the flag after the "
          "subcommand too); the flag before it, another subcommand, a parser and a self-test are not",
          found == ["scripts/a.py:3: git status without --no-optional-locks",
                    "scripts/a.py:7: git status without --no-optional-locks",
                    "scripts/a.py:9: git status without --no-optional-locks",
                    "scripts/b.sh:1: git status without --no-optional-locks",
                    "scripts/b.sh:5: git status without --no-optional-locks"], found)
    real = locking_reads_in(root)
    check("locking_reads: no live tool runs a status that takes the index lock", not real, real)
    print(f"=== git_batch self-test: {'GREEN' if not fails else 'RED'} ({len(fails)} failure(s)) ===")
    return 1 if fails else 0


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(self_test())
    print(__doc__)
    sys.exit(2)
