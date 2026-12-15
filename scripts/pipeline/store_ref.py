#!/usr/bin/env python3
"""store_ref.py — THE STORE REF: the target records of the one store (`keys.Store`) travel to CI on one ref
(kb/Work PB5235; DESIGN-test-build-ci.md 3.14.14; DESIGN-pipeline.md 5.2 "The nets").

    python scripts/pipeline/store_ref.py publish [--remote R]   # send this host's target records to R's ref

THE REF holds one commit, with no parent, whose tree is `<target>/<floor>.json`, so a record is found by the key CI
computes (`buildgraph.key`, the target's floor) and by nothing else. A record there is the PUBLISHED projection of a
host's record (PUBLISHED_FIELDS): the evidence (the run directory, the worktree) stays on the host that made it.
`publish` (the landing, when it pushes its branch) sends the union of the ref's records and this host's target records
(`keys.Store.target_records`), less those older than PRUNE_DAYS, as a new parentless commit pushed with a lease on the
commit it read, so two publishers never lose each other's records (the loser re-reads and re-sends) and the ref's
history is one commit deep. `fetch_published` (CI's plan, scripts/ci_plan.py) reads it; `Published.target_record`, the
one store's own reader's name, holds every record read to `keys.is_pass`, the store's one rule.

This module moves no key (it carries records, it decides none), so it is not key code (`keys.KEY_CODE`).
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import tempfile
from collections.abc import Callable, Iterable
from datetime import datetime, timedelta, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
if str(REPO / "scripts") not in sys.path:
    sys.path.append(str(REPO / "scripts"))
from pipeline import git  # noqa: E402  — THE one door to git
from pipeline import keys  # noqa: E402  — THE one store and its acceptance rule

#: The ref of the repository the records travel on.
STORE_REF = "refs/cobol-build-store/passes"
#: What a published record carries (PB5207: target, key, platform, configuration, toolchain, counts; a generated target's
#: output digest and file count, which a dependent's key is computed from; and where it came from, by commit and run, so
#: a CI log can name the record it accepted).
PUBLISHED_FIELDS = ("target", "key", "result", "assembly", "facets", "counts", "outputs", "files", "head", "tree",
                    "run", "when")
#: A record older than this is pruned when the ref is next published: a branch gated earlier than that re-runs its
#: targets in CI, which costs minutes and never a verdict.
PRUNE_DAYS = 21
#: The identity of the ref's commits (they are data, never a person's work).
_STORE_IDENTITY = {"GIT_AUTHOR_NAME": "cobol-build-store", "GIT_AUTHOR_EMAIL": "cobol-build-store@localhost",
                   "GIT_COMMITTER_NAME": "cobol-build-store", "GIT_COMMITTER_EMAIL": "cobol-build-store@localhost"}
_RECORD_PATH = re.compile(r"([\w.-]+)/([0-9a-f]{64})\.json")


def published(rec: dict) -> dict:
    """A host record as the ref carries it: PUBLISHED_FIELDS only."""
    return {f: rec[f] for f in PUBLISHED_FIELDS if f in rec}


def _when(rec: dict) -> datetime | None:
    try:
        return datetime.strptime(str(rec.get("when")), "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)
    except ValueError:
        return None


class StoreRefError(RuntimeError):
    """The store ref names something that is not a commit of records (a blob, a tree, a tag)."""


class Published:
    """The records one commit of the store ref holds, read once (`git ls-tree` and one `git cat-file --batch`). Its
    `target_record` asks `keys.is_pass`, the store's own rule. `refused`: each entry of the commit's tree that is no pass, as
    `<path>: <why>` (a path that is not `<target>/<key>.json`, a body that is not JSON, a record that is not a pass of the
    target and key its path names), so a reader can say what it ignored."""

    def __init__(self, records: dict[tuple[str, str], dict], commit: str | None, refused: tuple[str, ...] = ()):
        self.records, self.commit, self.refused = records, commit, refused

    @classmethod
    def read(cls, repo: Path, commit: str | None) -> "Published":
        if not commit:
            return cls({}, None)
        kind = git.run("cat-file", "-t", commit, text=False, cwd=repo).stdout.decode().strip()
        if kind != "commit":
            raise StoreRefError(f"{STORE_REF} names a {kind} ({commit[:12]}), not a commit of records")
        listing = git.run("ls-tree", "-r", "-z", "--full-tree", commit, text=False, cwd=repo).stdout.decode(
            "utf-8", "surrogateescape")
        wanted: list[tuple[str, str, str]] = []
        refused: list[str] = []
        for entry in listing.split("\0"):
            meta, tab, path = entry.partition("\t")
            if not tab:
                continue
            m = _RECORD_PATH.fullmatch(path)
            if m and meta.split()[1] == "blob":
                wanted.append((m.group(1), m.group(2), meta.split()[2]))
            else:
                refused.append(f"{path}: not <target>/<64-hex key>.json")
        out = git.run("cat-file", "--batch", input="".join(f"{oid}\n" for *_, oid in wanted).encode(), text=False,
                      cwd=repo).stdout
        records: dict[tuple[str, str], dict] = {}
        at = 0
        for target, k, _ in wanted:
            nl = out.index(b"\n", at)
            size = int(out[at:nl].split()[2])
            body = out[nl + 1:nl + 1 + size]
            at = nl + 1 + size + 1
            path = f"{target}/{k}.json"
            try:
                rec = json.loads(body.decode("utf-8"))
            except ValueError:
                refused.append(f"{path}: not JSON")
                continue
            if keys.is_pass(rec, target, k):
                records[(target, k)] = rec
            else:
                refused.append(f"{path}: not a pass of {target} at the key its path names")
        return cls(records, commit, tuple(refused))

    def target_record(self, target: str, k: str) -> dict | None:
        rec = self.records.get((target, k))
        return rec if keys.is_pass(rec, target, k) else None


def remote_store_commit(repo: Path, remote: str) -> str | None:
    """The commit the remote's store ref names, or None when it has none; raises git.GitError when the remote
    cannot be read (a caller must not read that as "no records" and publish over them)."""
    out = git.run("ls-remote", remote, STORE_REF, text=False, cwd=repo).stdout.decode().split()
    return out[0] if out else None


def fetch_published(repo: Path, remote: str) -> Published:
    """The remote's store ref, fetched with its blobs (`--no-filter`: CI's checkout is a blob:none partial clone, which
    would otherwise fetch each record on demand), and read."""
    commit = remote_store_commit(repo, remote)
    if commit is None:
        return Published({}, None)
    git.run("fetch", "--quiet", "--no-tags", "--no-filter", remote, f"+{STORE_REF}:{STORE_REF}", text=False, cwd=repo)
    return Published.read(repo, commit)


def write_records(repo: Path, records: dict[tuple[str, str], dict]) -> str:
    """A parentless commit whose tree is `<target>/<key>.json` for each record, written through a private index."""
    with tempfile.TemporaryDirectory(prefix="build-store-") as tmp:
        index = {**os.environ, "GIT_INDEX_FILE": str(Path(tmp) / "index")}
        lines = []
        for (target, k), rec in sorted(records.items()):
            body = (json.dumps(rec, indent=1, sort_keys=True) + "\n").encode("utf-8")
            oid = git.run("hash-object", "-w", "--stdin", input=body, text=False, cwd=repo).stdout.decode().strip()
            lines.append(f"100644 {oid}\t{target}/{k}.json\n")
        git.run("update-index", "--add", "--index-info", input="".join(lines).encode(), env=index, cwd=repo,
                text=False)
        tree = git.run("write-tree", env=index, cwd=repo, text=False).stdout.decode().strip()
    return git.run("commit-tree", tree, "-m", f"cobol-build-store: {len(records)} pass record(s) (kb/Work PB5235)",
                   env={**os.environ, **_STORE_IDENTITY}, cwd=repo, text=False).stdout.decode().strip()


def publish(repo: Path, store: keys.Store, targets: Iterable[str], remote: str = "origin", now: datetime | None = None,
            attempts: int = 3, say: Callable[[str], None] = print) -> str | None:
    """PUBLISH THIS HOST'S TARGET RECORDS: the union of the remote ref's records and `store`'s records of `targets`
    (projected), less those older than PRUNE_DAYS, pushed as one parentless commit with a lease on the commit read,
    re-read and re-sent when another publisher moved the ref first; every record pruned leaves the ref naming an empty
    tree. Returns the ref's commit; None when the remote has no ref and this host no record. Raises on a remote that
    cannot be read or a lease lost `attempts` times."""
    now = now or datetime.now(timezone.utc)
    cutoff = now - timedelta(days=PRUNE_DAYS)
    local = {tk: published(rec) for tk, rec in store.target_records(targets).items()}
    for _ in range(attempts):
        theirs = fetch_published(repo, remote)
        merged = {tk: rec for tk, rec in {**theirs.records, **local}.items() if (_when(rec) or cutoff) > cutoff}
        if merged == theirs.records:
            say(f"build store: {remote} {STORE_REF} already holds every pass ({len(merged)} record(s)); nothing pushed")
            return theirs.commit
        if not merged and theirs.commit is None:
            say("build store: no pass to publish")
            return None
        commit = write_records(repo, merged)
        pushed = git.run("push", "--quiet", f"--force-with-lease={STORE_REF}:{theirs.commit or ''}", remote,
                         f"{commit}:{STORE_REF}", check=False, text=False, cwd=repo)
        if pushed.returncode == 0:
            added = len(set(merged) - set(theirs.records))
            say(f"build store: published {len(merged)} record(s) to {remote} {STORE_REF} ({added} new, "
                f"{len(theirs.records) + added - len(merged)} pruned) at {commit[:12]}")
            return commit
        say(f"build store: {remote} {STORE_REF} moved while publishing ({pushed.stderr.decode().strip()}); re-reading")
    raise RuntimeError(f"could not publish {STORE_REF} to {remote}: the lease was lost {attempts} times")


def publish_repo(repo: Path, remote: str = "origin", say: Callable[[str], None] = print) -> str | None:
    """`publish` of the checkout `repo`: its store (`keys.Store.for_repo`) and the targets of its targets file."""
    import buildgraph  # noqa: PLC0415  (scripts/: the targets; imported here so CI's plan, which reads, loads less)
    return publish(repo, keys.Store.for_repo(repo), buildgraph.load_targets().order, remote, say=say)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    pub = sub.add_parser("publish", help=f"send this host's target records to the remote's {STORE_REF}")
    pub.add_argument("--remote", default="origin")
    args = ap.parse_args(argv)
    publish_repo(REPO, args.remote)
    return 0


if __name__ == "__main__":
    from standard_streams import ensure_utf8  # noqa: E402,PLC0415
    ensure_utf8()
    sys.exit(main())
