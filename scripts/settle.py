#!/usr/bin/env python3
"""settle.py — THE SETTLERS: after a merge git completed clean, recompute the pinned values that are a pure function of the
merged tree and commit what changed as one mechanical commit (docs/rearchitecture/DESIGN-landing-pipeline.md section 5.3,
DESIGN-landing-pipeline.md section 5.3).

    python scripts/settle.py [--worktree DIR]    # run every settler in the worktree; commit `settle: <names>` if any wrote
    python scripts/settle.py --list              # the table

WHY. Some pinned values no branch can have measured: the citation baseline's entries that pass on the merged
tree. Two correct branches merge them clean into a wrong value (each removes the entries its own repair retired; each
leaves the other's), and the next gate is red on a pin nobody mis-edited.

THE TABLE (`SETTLERS`): a name, the command, the files it may write, and the proof that its output is a function of the
tree alone and can only shrink. The table's self-test refuses a settler that may write a source file or that is run in
a form allowed to add an entry.

WHAT A SETTLER NEVER DOES. It never resolves a conflict and never touches a judged value: `run` refuses a worktree with a
merge in progress or an uncommitted path, so it runs only after a merge git completed clean (`train.build`'s merges,
`enqueue.land`'s merge of main), and plain git does every merge (kb/Work PB5110). `RuntimeAbi.pin` has no settler: its
counters are decisions (`abi_pin.py`), and a conflict in it stays a finisher's. A hand-judged pin has no settler: its red
is a member's and is located. A settler that fails, or that writes outside its files, has everything it wrote put back,
and the gate that follows judges the tree as merged.
"""
from __future__ import annotations

import argparse
import collections
import dataclasses
import json
import pathlib
import subprocess
import sys
from typing import Callable, Hashable, Sequence

REPO = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402
import git_batch  # noqa: E402  (scripts/: the blobs a settle commit changed, read to prove it only shrank)

#: The commit message's first word. Review coverage excuses a commit whose message starts with it AND whose every change
#: is a settler's file only losing entries (`settled_commit`), like the other mechanical commits
#: (prune_worktrees.mechanical); the subject alone excuses nothing.
SUBJECT = "settle:"
#: The extensions of source a settler may never write (the self-test holds the table to it).
SOURCE_SUFFIXES = (".cs", ".py", ".ps1", ".sh", ".g4", ".csproj", ".props", ".targets", ".cob", ".cbl", ".js", ".mjs")


@dataclasses.dataclass(frozen=True)
class Settler:
    name: str
    argv: tuple[str, ...]          # a script under the worktree and its arguments, run with this Python from its root
    writes: tuple[str, ...]        # the repository paths (a trailing `/` is a directory) it may write
    proof: str                     # why its output is a function of the tree alone and can only shrink
    entry: Callable[[object], Hashable]  # the identity of one entry of a file it writes (a JSON list of entries): a
                                   # committed file holding an identity its parent did not is growth (`shrinks`)


SETTLERS: tuple[Settler, ...] = (
    Settler("citation-baseline", ("scripts/spec/audit_code_citations.py", "--write-baseline"),
            ("scripts/spec/data/cite-resolve-baseline/",),
            "audit_code_citations.write_baseline rewrites the baseline from the merged tree's own RESOLVE scan and refuses "
            "to add an entry (without --grow): it can only drop an entry that no longer fails and move an entry's line",
            # audit_code_citations.Resolved.key less the file, which the baseline file's own path names
            lambda e: (e["citation"], e["kind"])),
)


class SettleError(Exception):
    """The worktree is not one a settler may run in (a merge in progress, an uncommitted path)."""


@dataclasses.dataclass
class Settled:
    commit: str | None = None                                     # the settle commit, None when nothing changed
    ran: list[str] = dataclasses.field(default_factory=list)      # the settlers that ran clean
    failed: dict[str, str] = dataclasses.field(default_factory=dict)  # settler -> why its writes were put back

    def line(self) -> str:
        done = (f"commit {self.commit[:12]} ({', '.join(self.ran)})" if self.commit else
                f"nothing to settle ({', '.join(self.ran) or 'no settler ran'})")
        return "settle: " + done + "".join(f"; {n} NOT SETTLED: {why}" for n, why in self.failed.items())


def _git(wt: pathlib.Path, *args: str) -> subprocess.CompletedProcess:
    return subprocess.run(["git", "-C", str(wt), *args], capture_output=True, text=True, encoding="utf-8", errors="replace")


def changed_paths(wt: pathlib.Path) -> list[str]:
    """Every path the working tree changes against HEAD, untracked included (repository paths)."""
    out = _git(wt, "status", "--porcelain", "-z", "--untracked-files=all").stdout
    return [rec[3:] for rec in out.split("\0") if rec]


def owned(path: str, writes: Sequence[str]) -> bool:
    return any(path.startswith(w) if w.endswith("/") else path == w for w in writes)


def shrinks(s: Settler, before: bytes | None, after: bytes | None) -> bool:
    """Whether one file settler `s` owns changed from `before` to `after` (None: the file is absent) only by losing
    entries: each is a JSON list, and the entries of `after` (by `s.entry`) are a sub-multiset of those of `before`, so
    a moved line or a rewritten reason is no growth and a new entry is. Content that is not such a list is not a shrink."""
    def identities(raw: bytes | None) -> collections.Counter:
        entries = [] if raw is None else json.loads(raw)
        if not isinstance(entries, list):
            raise ValueError("not a JSON list")
        return collections.Counter(map(s.entry, entries))
    try:
        return not (identities(after) - identities(before))
    except (ValueError, TypeError, KeyError, IndexError):
        return False


def settled_commit(repo: pathlib.Path | str, commit: str, parent: str, subject: str, paths: Sequence[str],
                   settlers: Sequence[Settler] = SETTLERS) -> bool:
    """THE REVIEW EXCUSE OF A SETTLE COMMIT (DESIGN-landing-pipeline.md section 5.3; prune_worktrees.mechanical): the
    one-parent `commit` (over `parent`, changing `paths`) is the settlers' own only when its subject starts with
    SUBJECT, every path is a file a settler owns, and every such file only lost entries (`shrinks`, read from the two
    commits' blobs). A path's ownership alone excuses nothing: a hand-grown baseline committed under any subject is a
    ratchet raised, which a reviewer must see."""
    if not subject.startswith(SUBJECT) or not paths:
        return False
    owner = {p: next((s for s in settlers if owned(p, s.writes)), None) for p in paths}
    if None in owner.values():
        return False
    after, before = git_batch.path_ids(repo, commit, paths), git_batch.path_ids(repo, parent, paths)
    if after is None or before is None:
        return False
    content = dict(git_batch.blobs(repo, [*after.values(), *before.values()]))
    return all(shrinks(owner[p], content.get(before.get(p, "")), content.get(after.get(p, ""))) for p in paths)


def _put_back(wt: pathlib.Path, paths: Sequence[str]) -> None:
    """Undo a settler's writes: tracked paths back to HEAD, untracked ones removed."""
    if not paths:
        return
    _git(wt, "checkout", "-q", "HEAD", "--", *[p for p in paths if _git(wt, "cat-file", "-e", f"HEAD:{p}").returncode == 0])
    _git(wt, "clean", "-q", "-f", "--", *paths)


def run(wt: pathlib.Path, *, settlers: Sequence[Settler] = SETTLERS, say: Callable[[str], None] = print,
        python: str = sys.executable, timeout_s: float = 1800) -> Settled:
    """Run every settler in `wt` after a clean merge and commit what they changed as ONE commit `settle: <names>`.
    SettleError when the worktree has a merge in progress or an uncommitted path (a settler never touches a conflict)."""
    if _git(wt, "rev-parse", "-q", "--verify", "MERGE_HEAD").returncode == 0:
        raise SettleError(f"{wt} has a merge in progress: a settler never resolves a conflict")
    if dirty := changed_paths(wt):
        raise SettleError(f"{wt} has {len(dirty)} uncommitted path(s) ({dirty[0]}): a settler runs only on a committed merge")
    out = Settled()
    for s in settlers:
        before = set(changed_paths(wt))
        try:
            r = subprocess.run([python, *s.argv], cwd=wt, capture_output=True, text=True, encoding="utf-8",
                               errors="replace", timeout=timeout_s)
            rc, said = r.returncode, (r.stdout + r.stderr).strip()
        except (OSError, subprocess.TimeoutExpired) as e:
            rc, said = -1, f"{type(e).__name__}: {e}"
        mine = [p for p in changed_paths(wt) if p not in before]   # what this settler added to the earlier ones'
        outside = [p for p in mine if not owned(p, s.writes)]
        if rc != 0 or outside:
            _put_back(wt, mine)
            out.failed[s.name] = (f"wrote outside its files ({', '.join(outside[:3])})" if outside and rc == 0 else
                                  f"exit {rc}: {said.splitlines()[-1] if said else 'no output'}")
            continue
        out.ran.append(s.name)
    if changed := changed_paths(wt):
        _git(wt, "add", "-A", "--", *changed)
        names = ", ".join(n for n in out.ran)
        c = _git(wt, "commit", "-q", "-m", f"{SUBJECT} {names}\n\nThe settlers (scripts/settle.py, kb/Work PB7083) recomputed "
                 "what the merged tree determines; nothing here was judged.")
        if c.returncode != 0:
            _put_back(wt, changed)
            out.failed["commit"] = (c.stderr or c.stdout).strip().splitlines()[-1] if (c.stderr or c.stdout).strip() else "git commit failed"
        else:
            out.commit = _git(wt, "rev-parse", "HEAD").stdout.strip()
    say(out.line())
    return out


def table_findings(settlers: Sequence[Settler] = SETTLERS) -> list[str]:
    """What the table may not hold: a settler that may write a source file, or one run in a form allowed to grow."""
    bad = []
    for s in settlers:
        bad += [f"{s.name}: may write {w}, a source file" for w in s.writes if w.endswith(SOURCE_SUFFIXES)]
        bad += [f"{s.name}: writes nothing it names (an empty `writes`)"] if not s.writes else []
        bad += [f"{s.name}: runs with --grow, which may add an entry"] if "--grow" in s.argv else []
        bad += [f"{s.name}: carries no proof that it only shrinks"] if not s.proof.strip() else []
        bad += [f"{s.name}: names no entry identity, so no commit of it can be proven a shrink"] if not callable(s.entry) else []
    return bad


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--worktree", type=pathlib.Path, default=pathlib.Path.cwd())
    ap.add_argument("--list", action="store_true", help="print the table")
    a = ap.parse_args(argv)
    if a.list:
        for s in SETTLERS:
            print(f"{s.name}: {' '.join(s.argv)} -> {', '.join(s.writes)}\n    {s.proof}")
        return 0
    try:
        res = run(a.worktree)
    except SettleError as e:
        print(f"settle: REFUSED — {e}")
        return 2
    return 1 if res.failed else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
