#!/usr/bin/env python3
"""settle.py — THE SETTLERS: recompute the pinned values that are a pure function of the tree and commit what changed
as one mechanical commit (docs/rearchitecture/DESIGN-landing-pipeline.md section 5.3).

    python scripts/settle.py [--worktree DIR]    # run every merge settler in the worktree; commit `settle: <names>` if any wrote
    python scripts/settle.py --list              # the table

WHY. Some pinned values no branch can have measured: the citation baseline's entries that pass on the merged tree, and
the architecture edges file's pairs and counts the merged code does not hold. Two correct branches merge them clean
into a wrong value (each removes the baseline entries its own repair retired and leaves the other's; both lower a
`walkUses` from 18 to 17 where the merged tree holds 16), and the next gate is red on a pin nobody mis-edited.

THE TABLE (`SETTLERS`): a name, the command, the files it may write, the proof that its output is a function of the tree
alone and can only shrink, the identity of the entries of a file it writes, and, for a settler whose command reads the
BUILT tree, the gated assembly it reads. A MERGE settler (`MERGED`, `run`'s default) runs after a merge git completed
clean: `train.build`'s merges, `enqueue.land`'s merge of main. A BUILT settler (`built_for`) runs in the gate, after its
build and before the drift stage, when the assembly it reads is one the gate tests (gate.py `Gate._settle`). The table's
self-test refuses a settler that may write a source file, is run in a form allowed to add an entry, or reads a build
whose target does not read its files; `run` puts back any write that adds an entry (`shrinks`), so no command can grow a
file whatever it does.

WHAT A SETTLER NEVER DOES. It never resolves a conflict and never touches a judged value: `run` refuses a worktree with a
merge in progress, an uncommitted path or no branch of work checked out, so it runs only on a committed tree and commits
only onto a branch, and plain git does every merge (kb/Work PB5110). `RuntimeAbi.pin` has no settler: its counters are
decisions (`abi_pin.py`), and a conflict in it stays a finisher's. A hand-judged pin has no settler: its red is a
member's and is located. A settler that fails, writes outside its files or adds an entry has everything it wrote put
back, and the gate that follows judges the tree as merged.
"""
from __future__ import annotations

import argparse
import collections
import dataclasses
import json
import os
import pathlib
import subprocess
import sys
from typing import Callable, Hashable, Iterable, Mapping, Sequence

REPO = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402
import test_population  # noqa: E402  (the scrub rule: no caller's test channel narrows a settler's `dotnet test`)
import filter_population  # noqa: E402  (the population guard: a settler's vstest filter names a real test)
import git_batch  # noqa: E402  (scripts/: the blobs a settle commit changed, read to prove it only shrank)

#: The commit message's first word. Review coverage excuses a commit whose message starts with it AND whose every change
#: is a settler's file only losing entries (`settled_commit`), like the other mechanical commits
#: (prune_worktrees.mechanical); the subject alone excuses nothing.
SUBJECT = "settle:"
#: The branch a settler never commits onto: a settle commit rides a branch of work into its landing.
MAIN = "main"
#: The extensions of source a settler may never write (the self-test holds the table to it).
SOURCE_SUFFIXES = (".cs", ".py", ".ps1", ".sh", ".g4", ".csproj", ".props", ".targets", ".cob", ".cbl", ".js", ".mjs")
#: A command's first word that names the Python running this module (`run`'s `python`), so the table spells a script's
#: command as it is typed.
PYTHON = "python"


@dataclasses.dataclass(frozen=True)
class Settler:
    name: str
    argv: tuple[str, ...]          # the command as typed, run from the worktree's root (`python` first: this Python)
    writes: tuple[str, ...]        # the repository paths (a trailing `/` is a directory) it may write
    proof: str                     # why its output is a function of the tree alone and can only shrink
    entries: Callable[[object], Iterable[Hashable]]   # the identities of the entries of a file it writes, from the file's
                                   # parsed JSON (None: the file is absent), as a multiset: a file holding an identity
                                   # its parent did not is growth (`shrinks`); a shape the settler never writes raises
    built: str | None = None       # the gated assembly whose BUILT tree the command reads (the gate runs it after its
                                   # build when it tests that assembly); None: a merge settler, which reads the tree alone
    env: tuple[tuple[str, str], ...] = ()   # the variables the command runs with, beside the caller's environment


def citation_entries(doc: object) -> list[Hashable]:
    """A citation baseline file's entries (a JSON list; an absent file holds none), each by
    audit_code_citations.Resolved.key less the file, which the baseline file's own path names: a moved line or a rewritten
    reason is the same entry."""
    if doc is None:
        return []
    if not isinstance(doc, list):
        raise ValueError("not a JSON list")
    return [(e["citation"], e["kind"]) for e in doc]


#: The architecture edges file's rows, and the key naming the census record it is keyed to: the newest record in the
#: tree, a value of the tree like a baseline entry's line, which the ratchet moves and the census drift test checks.
EDGES_ROWS, EDGES_CENSUS = "tolerated", "census"


def edges_entries(doc: object) -> list[Hashable]:
    """The architecture edges file's entries (DESIGN-architecture-review.md section 8.1): its frame as one entry (every key
    but the rows and the census key, so a changed layer, allowed pair or rule is growth), each tolerated row (every field
    but its counts, removers and pairs, so a changed plan is growth), each pair (every field but its removers), each
    remover a row or a pair names, and one unit per count of `uses` and of `walkUses`. A deleted row or pair, a dropped
    remover and a lowered count are shrinks; anything else is growth. The file is never absent: a deleted one raises."""
    if not isinstance(doc, dict) or not isinstance(doc.get(EDGES_ROWS), list):
        raise ValueError(f"not an architecture edges file (a JSON object with a `{EDGES_ROWS}` list)")
    out: list[Hashable] = [("frame", _canonical({k: v for k, v in doc.items() if k not in (EDGES_ROWS, EDGES_CENSUS)}))]
    for row in doc[EDGES_ROWS]:
        at = (row["from"], row["to"])
        out.append(("row", *at, _canonical({k: v for k, v in row.items()
                                             if k not in ("uses", "walkUses", "removedBy", "pairs")})))
        out += [("row remover", *at, n) for n in row["removedBy"]]
        out += [("use", *at)] * _count(row, "uses") + [("walked use", *at)] * _count(row, "walkUses")
        for p in row["pairs"]:
            pair = (*at, p["from"], p["to"])
            out.append(("pair", *pair, _canonical({k: v for k, v in p.items() if k != "removedBy"})))
            out += [("pair remover", *pair, n) for n in p["removedBy"]]
    return out


def _count(row: dict, key: str) -> int:
    n = row[key]
    if not isinstance(n, int) or isinstance(n, bool) or n < 0:
        raise ValueError(f"row {row.get('from')} -> {row.get('to')}: {key} {n!r} is no count")
    return n


def _canonical(value: object) -> str:
    return json.dumps(value, sort_keys=True, ensure_ascii=False)


SETTLERS: tuple[Settler, ...] = (
    Settler("citation-baseline", (PYTHON, "scripts/spec/audit_code_citations.py", "--write-baseline"),
            ("scripts/spec/data/cite-resolve-baseline/",),
            "audit_code_citations.write_baseline rewrites the baseline from the merged tree's own RESOLVE scan and refuses "
            "to add an entry (without --grow): it can only drop an entry that no longer fails and move an entry's line",
            citation_entries),
    Settler("architecture-edges",
            ("dotnet", "test", "tests/WiseOwl.Cobol.Tests.RepoDrift", "--no-build", "--filter",
             "FullyQualifiedName~ArchitectureEdgesDriftTests.EveryProductDependency"),
            ("docs/rearchitecture/architecture-edges.json",),
            "the edges ratchet (ArchitectureEdges.Ratchet, run by ArchitectureEdgesDriftTests under "
            "WISEOWL_COBOL_ARCH_EDGES_RATCHET=1) rewrites the file from the built tree's metadata walk and its newest census "
            "record: it deletes a pair the walk no longer measures, lowers a count to what the tree holds, deletes a row "
            "both observers read zero and keys the file to the newest record; it never adds a pair or a row, raises a count "
            "or names a remover, and refuses a Release image",
            edges_entries, built="RepoDrift", env=(("WISEOWL_COBOL_ARCH_EDGES_RATCHET", "1"),)),
)
#: The settlers that read the tree alone, run after a clean merge (`run`'s default).
MERGED: tuple[Settler, ...] = tuple(s for s in SETTLERS if s.built is None)


def built_for(assemblies: Iterable[str], settlers: Sequence[Settler] = SETTLERS) -> tuple[Settler, ...]:
    """The settlers whose command reads the built tree of one of `assemblies` (the targets a gate tests)."""
    wanted = set(assemblies)
    return tuple(s for s in settlers if s.built is not None and s.built in wanted)


#: vstest's filter flag: a settler whose command carries it runs a filtered `dotnet test`.
FILTER = "--filter"


def filter_refusal(s: Settler, wt: pathlib.Path, vstest: filter_population.Runner) -> str | None:
    """Why `s` may not run, or None. A settler whose command is a filtered `dotnet test` first asks the population guard
    (scripts/filter_population.py, `check`, through the discovery runner `vstest`) whether its filter names a test of the
    project it runs: vstest answers a filter that matches nothing with a passing run of no test, which would read as
    nothing to settle."""
    if FILTER not in s.argv:
        return None
    project = next((a for a in s.argv[2:] if not a.startswith("-")), None)
    if project is None or s.argv.index(FILTER) + 1 >= len(s.argv):
        return "its filtered command names no project or no filter"
    verdict = filter_population.check(s.argv[s.argv.index(FILTER) + 1], [str(wt / project)], [], run=vstest)
    if verdict.rc == filter_population.RC_OK:
        return None
    return "its filter names no test it can run: " + " ".join(line.strip() for line in verdict.lines if line.strip())[:600]


def _discovery(wt: pathlib.Path, env: Mapping[str, str], spawn: Callable[..., dict],
               timeout_s: float) -> filter_population.Runner:
    """The guard's discovery, run as the settler itself is: from the worktree, under its environment (in English, so
    vstest's markers read), through the caller's `spawn`."""
    def run(cmd: list[str]) -> tuple[int, str]:
        try:
            r = subprocess.run(cmd, cwd=wt, capture_output=True, text=True, encoding="utf-8", errors="replace",
                               timeout=timeout_s, **spawn(env={**env, "DOTNET_CLI_UI_LANGUAGE": "en"}))
        except (OSError, subprocess.TimeoutExpired) as e:
            return -1, f"{type(e).__name__}: {e}"
        return r.returncode, (r.stdout or "") + (r.stderr or "")
    return run


class SettleError(Exception):
    """The worktree is not one a settler may run in (a merge in progress, an uncommitted path, no branch of work)."""


@dataclasses.dataclass
class Settled:
    commit: str | None = None                                     # the settle commit, None when nothing changed
    ran: list[str] = dataclasses.field(default_factory=list)      # the settlers that ran clean
    failed: dict[str, str] = dataclasses.field(default_factory=dict)  # settler (or `commit`) -> why its writes were put back

    def line(self) -> str:
        done = (f"commit {self.commit[:12]} ({', '.join(self.ran)})" if self.commit else
                f"nothing to settle ({', '.join(self.ran) or 'no settler ran'})")
        return "settle: " + done + "".join(f"; {n} NOT SETTLED: {why}" for n, why in self.failed.items())


def _git(wt: pathlib.Path, *args: str) -> subprocess.CompletedProcess:
    """git IN the worktree (its working directory, not `-C`): the paths it is handed are the worktree's, as the
    self-tests' read tracer resolves a path argument against the process's own directory."""
    return subprocess.run(["git", *args], cwd=wt, capture_output=True, text=True, encoding="utf-8", errors="replace")


def changed_paths(wt: pathlib.Path) -> list[str]:
    """Every path the working tree changes against HEAD, untracked included (repository paths)."""
    out = _git(wt, "status", "--porcelain", "-z", "--untracked-files=all").stdout
    return [rec[3:] for rec in out.split("\0") if rec]


def owned(path: str, writes: Sequence[str]) -> bool:
    return any(path.startswith(w) if w.endswith("/") else path == w for w in writes)


def shrinks(s: Settler, before: bytes | None, after: bytes | None) -> bool:
    """Whether one file settler `s` owns changed from `before` to `after` (None: the file is absent) only by losing
    entries: the identities of `after` (`s.entries`) are a sub-multiset of those of `before`, so a moved line or a
    rewritten reason is no growth and a new entry is. Content the settler's identity cannot read is not a shrink."""
    def identities(raw: bytes | None) -> collections.Counter:
        return collections.Counter(s.entries(None if raw is None else json.loads(raw)))
    try:
        return not (identities(after) - identities(before))
    except (ValueError, TypeError, KeyError, IndexError, AttributeError):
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


def _grown(wt: pathlib.Path, s: Settler, paths: Sequence[str]) -> list[str]:
    """The files of `paths` (those settler `s` just wrote) that now hold an entry HEAD's did not (`shrinks`)."""
    ids = git_batch.path_ids(wt, "HEAD", paths) or {}
    head = dict(git_batch.blobs(wt, ids.values())) if ids else {}
    return [p for p in paths
            if not shrinks(s, head.get(ids.get(p, "")), (wt / p).read_bytes() if (wt / p).is_file() else None)]


def _put_back(wt: pathlib.Path, paths: Sequence[str]) -> None:
    """Undo a settler's writes: tracked paths back to HEAD, untracked ones removed."""
    if not paths:
        return
    _git(wt, "checkout", "-q", "HEAD", "--", *[p for p in paths if _git(wt, "cat-file", "-e", f"HEAD:{p}").returncode == 0])
    _git(wt, "clean", "-q", "-f", "--", *paths)


def _refusal(wt: pathlib.Path) -> str | None:
    """Why `wt` is no worktree a settler may run in, or None."""
    if _git(wt, "rev-parse", "-q", "--verify", "MERGE_HEAD").returncode == 0:
        return f"{wt} has a merge in progress: a settler never resolves a conflict"
    if dirty := changed_paths(wt):
        return f"{wt} has {len(dirty)} uncommitted path(s) ({dirty[0]}): a settler runs only on a committed tree"
    branch = _git(wt, "symbolic-ref", "-q", "--short", "HEAD")
    if branch.returncode != 0:
        return f"{wt} has a detached HEAD: a settler commits only onto a branch of work"
    if branch.stdout.strip() == MAIN:
        return f"{wt} has {MAIN} checked out: a settler never commits onto it"
    return None


def run(wt: pathlib.Path, *, settlers: Sequence[Settler] = MERGED, say: Callable[[str], None] = print,
        python: str = sys.executable, timeout_s: float = 1800, env: Mapping[str, str] | None = None,
        spawn: Callable[..., dict] = dict, may_commit: Callable[[], str | None] | None = None,
        vstest: filter_population.Runner | None = None) -> Settled:
    """Run `settlers` in `wt` and commit what they changed as ONE commit `settle: <names>`. Each command runs from the
    worktree's root under `env` (None: this process's) less every variable that narrows a `dotnet test` run
    (`test_population.scrubbed_env`), and its own variables, with the subprocess keywords `spawn` adds
    (a gate's slot); a filtered `dotnet test` whose filter names no test (`filter_refusal`, its discovery through
    `vstest`, None: run like the settler) does not run; a settler that fails, writes outside its files or adds an entry
    to one (`shrinks`, against HEAD's blob) has its writes put back. `may_commit`, asked once before the commit when anything changed, answers why not to
    commit (None: commit), and an answer puts every write back. SettleError when the worktree has a merge in progress,
    an uncommitted path, or no branch of work checked out (a detached HEAD, or main)."""
    if why := _refusal(wt):
        raise SettleError(why)
    out = Settled()
    for s in settlers:
        before = set(changed_paths(wt))
        command = [python if s.argv[0] == PYTHON else s.argv[0], *s.argv[1:]]
        started = {**test_population.scrubbed_env(None if env is None else dict(env)), **dict(s.env)}
        if (refused := filter_refusal(s, wt, vstest or _discovery(wt, started, spawn, timeout_s))) is not None:
            out.failed[s.name] = refused
            continue
        try:
            r = subprocess.run(command, cwd=wt, capture_output=True, text=True, encoding="utf-8", errors="replace",
                               timeout=timeout_s, **spawn(env=started))
            rc, said = r.returncode, (r.stdout + r.stderr).strip()
        except (OSError, subprocess.TimeoutExpired) as e:
            rc, said = -1, f"{type(e).__name__}: {e}"
        mine = [p for p in changed_paths(wt) if p not in before]   # what this settler added to the earlier ones'
        outside = [p for p in mine if not owned(p, s.writes)]
        grown = _grown(wt, s, mine) if rc == 0 and not outside else []
        if rc != 0 or outside or grown:
            _put_back(wt, mine)
            out.failed[s.name] = (f"wrote outside its files ({', '.join(outside[:3])})" if outside and rc == 0 else
                                  f"added an entry to {grown[0]}: a settler only shrinks its files" if grown else
                                  f"exit {rc}: {said.splitlines()[-1] if said else 'no output'}")
            continue
        out.ran.append(s.name)
    if changed := changed_paths(wt):
        if (refused := may_commit() if may_commit is not None else None) is not None:
            _put_back(wt, changed)
            out.failed["commit"] = refused
        else:
            _git(wt, "add", "-A", "--", *changed)
            names = ", ".join(n for n in out.ran)
            c = _git(wt, "commit", "-q", "-m", f"{SUBJECT} {names}\n\nThe settlers (scripts/settle.py, kb/Work PB7083) "
                     "recomputed what the tree determines; nothing here was judged.")
            if c.returncode != 0:
                _put_back(wt, changed)
                out.failed["commit"] = (c.stderr or c.stdout).strip().splitlines()[-1] if (c.stderr or c.stdout).strip() else "git commit failed"
            else:
                out.commit = _git(wt, "rev-parse", "HEAD").stdout.strip()
    say(out.line())
    return out


def table_findings(settlers: Sequence[Settler] = SETTLERS) -> list[str]:
    """What the table may not hold: a settler that may write a source file, one run in a form allowed to grow, one that
    names no file, proof or identity, and a built settler whose files are not inputs of the target that builds what it
    reads (the gate runs it only when that target is tested, so a file another target reads would go unsettled)."""
    bad = []
    by_assembly = None
    for s in settlers:
        bad += [f"{s.name}: may write {w}, a source file" for w in s.writes if w.endswith(SOURCE_SUFFIXES)]
        bad += [f"{s.name}: writes nothing it names (an empty `writes`)"] if not s.writes else []
        bad += [f"{s.name}: runs with --grow, which may add an entry"] if "--grow" in s.argv else []
        bad += [f"{s.name}: carries no proof that it only shrinks"] if not s.proof.strip() else []
        bad += [f"{s.name}: names no entry identity, so no commit of it can be proven a shrink"] if not callable(s.entries) else []
        if s.built is not None:
            if by_assembly is None:
                import buildgraph  # noqa: PLC0415  (scripts/: the targets file, read only for a built settler)
                by_assembly = buildgraph.load_targets().by_assembly()
            target = by_assembly.get(s.built)
            bad += ([f"{s.name}: reads the build of {s.built}, which no test target of scripts/build_targets.json is"]
                    if target is None else
                    [f"{s.name}: writes {w}, which {target.name} (the target of {s.built}) does not read"
                     for w in s.writes if not target.matches(w)])
    return bad


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--worktree", type=pathlib.Path, default=pathlib.Path.cwd())
    ap.add_argument("--list", action="store_true", help="print the table")
    a = ap.parse_args(argv)
    if a.list:
        for s in SETTLERS:
            when = f"after the gate's build of {s.built}" if s.built else "after a clean merge"
            print(f"{s.name} ({when}): {' '.join([*(f'{k}={v}' for k, v in s.env), *s.argv])} -> {', '.join(s.writes)}"
                  f"\n    {s.proof}")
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
