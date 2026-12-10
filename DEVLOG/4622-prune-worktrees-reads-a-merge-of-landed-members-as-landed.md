## Entry 4622 — 2026-12-10 07:12 PST — prune_worktrees reads a merge of landed members as LANDED

`train-20261210T060055Z` read UNLANDED in `prune_worktrees.py` and the loop asked the operator a DECISION about it each
time. Its only commit is a merge whose parents are both on main (the member landed itself as #2643, and the stamp
renamed its pending DEVLOG entry), with no hand resolution. `classify()` asks `carried()` when an added file is absent
from main, and `carried()` could prove a landing only by a train manifest head or by `git cherry`, which skips merge
commits.

`carried()` now also answers when every commit the branch holds beyond origin/main is a two-parent merge whose tree is
git's clean merge of its parents (`clean_merges_of_main_work`, over `git_merge.is_clean_merge`, PB5110). Nothing
names trains. A merge with a hand resolution, or one whose parent is a commit not on main, fails the test and stays
UNLANDED or CHECK. The LANDED rules in the module docstring say so.

Such a train has two merge bases with origin/main, its base and the member, and `classify()` measured the branch's
added files and declared names with `git diff origin/main...<branch>`, which takes one of them by commit time. The
merge queue's runners took the member (the fixture's commits fell in one second) and bounced the first landing. The
added files and names are now the union over every merge base (`merge_bases`), and the fixture dates the train's base
before its members, so a local run reads the same base the runners did.

Self-test: a train branch merging a member that then lands separately (its pending entry renamed on main) reads LANDED;
two merges with a hand resolution (an edit to an existing file, an added file) stay DECISION. The self-test verdict
counts moved with the seven new rows. `python scripts/prune_worktrees.py --self-test` is GREEN, and on the real
repository `train-20261210T060055Z` reads LANDED. Note: PB6994.

