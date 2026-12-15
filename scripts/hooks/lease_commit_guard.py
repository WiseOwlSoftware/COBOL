#!/usr/bin/env python3
"""git's `pre-commit` and `pre-merge-commit` hook (`.githooks/`): no commit in a worktree while a gate or a
landing holds its lease.

A gate measures the tree at its head; a commit made beside it by another agent moves that head mid-gate and the gate ends
RED on a moved tree it never judged (TreeMoved, the review lane's conflict finisher and a hand merge). A landing merges
main and stamps the DEVLOG in the worktree; a commit beside it races the merge. So while the worktree's live holder
(scripts/pipeline/worktree_lease.py `live_holder`: the lock read through its stale layers, so a gate killed over a landing's lease
leaves the landing holding it) is a `gate`'s, a `land`'s or a `probe`'s lease (NO_COMMIT), a commit is refused unless
the committing process presents that lease's id (WISEOWL_COBOL_LEASE, which the holder sets for its own children: the
landing's own merge and stamp commits).

    python scripts/hooks/lease_commit_guard.py              # the hook: exit 1 refuses the commit

A worktree that is not linked, a live holder that is no lease, a lock every layer of which is stale and any other
holder's lease pass: those holders' own work is commits. Anything unreadable passes with a line on stderr (a hook must
never wedge every commit).
"""
from __future__ import annotations

import os
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))
from pipeline import worktree_lease  # noqa: E402  (THE worktree lease)
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import git  # noqa: E402  (the one door to git)


def refusal(worktree: pathlib.Path, present: str | None) -> str | None:
    """Why a commit in `worktree` is refused now, or None."""
    try:
        lease = worktree_lease.worktree_holder(worktree).lease
    except worktree_lease.NotLinked:
        return None
    if lease is None or lease.kind not in worktree_lease.NO_COMMIT or present == lease.id:
        return None
    return (f"COMMIT REFUSED (kb/Work PB7079): {worktree} is under {lease.describe()}. A commit now moves the tree the "
            f"{lease.kind} is judging. Wait for it to end (`python scripts/pipeline/worktree_lease.py show {worktree}`), then commit.")


def main(argv: list[str]) -> int:
    try:
        top = git.answer("rev-parse", "--show-toplevel", timeout=30)
        why = refusal(pathlib.Path(top.strip()),
                      os.environ.get(worktree_lease.PRESENT_ENV)) if top is not None else None
    except Exception as e:  # noqa: BLE001 — a hook must never wedge every commit
        print(f"lease commit guard: not checked ({type(e).__name__}: {e})", file=sys.stderr)
        return 0
    if why:
        print(why, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
