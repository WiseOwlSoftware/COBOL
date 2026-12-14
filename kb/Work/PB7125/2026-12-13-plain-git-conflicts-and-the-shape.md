## Plain git met these records in 9 of 414 merges, each a union of disjoint keys made by hand; the shape waits on a decision

**Measured.** `git merge-tree --write-tree` of the two parents of every merge reachable from `origin/main` (a4da84300d)
committed since 2026-12-10T08:30Z: of 414 merges, 9 conflict in at least one of the three records, 20 conflicted files
in all (the baseline 7, the measurement 9, the status reads 4). All 9 merged eight 1985 slice branches and one train into
`suite85-slices-1` between 21:29 and 23:26 (-08:00) on 2026-12-12, each resolved by hand: seven subjects say "with the
per-test records unioned", and the other two say the maps were written in `measurements.py`'s sorted order after the
union. That branch landed as pull request #2757. In each conflicted file the two sides changed disjoint keys (no entry
changed differently by both) and neither changed a field outside the entries. 19 of the 20 recorded resolutions equal
the keyed union of the two sides exactly. The twentieth (c168c67cc0, the measurement) differs in one entry, a cause the
same commit re-classified for a review finding (its message, R1-2); that commit's R1-4 put the hand-made union back into
`measurements.py`'s sorted order. None of the 9 went through the lanes' merges (`git_merge.merge`,
`train._merge_members`), which stop on a conflict, so the landing lane's attempt records, which the note's figure counts
("none was named in the 22 landing conflicts"), never saw them.

**The two shapes against the code.**
- A keyed union in `git_merge` reaches only the merges that call it. The 9 measured were agents' own `git merge` runs;
  the train's merges do not go through `git_merge` (`train.merge_in_memory` in `select`, `train._merge_members` in
  `build`); GitHub's merge group and its DIRTY reading are plain git.
- `git_merge.merged_tree` is the one definition of a clean merge, "so the survey and the landing agree on what merges
  clean", and the landing's last merge is GitHub's merge group. A union in `git_merge` gives these three files a second
  definition: the lanes' dry runs (`land_lane.write_conflict_brief` and `show_conflict_brief`, the review lane's
  conflict files, `prune_worktrees.merges_to_main_unchanged`) would read clean a pull request GitHub reads DIRTY, and
  `foresee_queue`, which models the queue, would keep plain git beside it.
- The owner's decision PB5110 (item 4: "every merge is `git merge`, the same here and in the merge queue") is held by
  `RegistryShapeDriftTests` ("Two branches that each add an entry to a shared registry must add two FILES, so plain git
  merges them locally and in GitHub's merge queue alike") and by DESIGN-landing-pipeline.md section 5.3 ("A conflict, in
  any file, is a finisher's: plain git does every merge").
- One file per test (this note's Fix) merges all 9 clean under plain git wherever they are made, the merge queue
  included. Its cost is the move: a branch that has written an old record when the split lands meets a modify/delete
  conflict at its next merge of main. Landing the split while no branch in flight writes the three files avoids it (the
  rule `compact_notes.py` keeps for a fold, PB5110 item 6); otherwise each such branch's finisher pays it with a
  mechanical carry of that branch's entries into the new files (no GnuCOBOL run).

**The replay for the fix.** a21331714f and 216c1e9977 each conflict in all three files with disjoint keys, and each
recorded merge is the keyed union: their parents and merge base are the figures a two-slice replay plants.
