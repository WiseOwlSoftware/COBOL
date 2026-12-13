## The citation settler, the per-source baseline and the entries-only rule are built; the edges settler is left

Built on branch `w20262477c-pins` (wave 20262477 group C), per DESIGN-landing-pipeline.md sections 5.3 and 5.4:

- `scripts/settle.py`: the one table of settlers (name, command, the files it may write, the proof it only shrinks);
  `run` refuses a worktree with a merge in progress or an uncommitted path, puts back every write of a settler that fails
  or writes outside its files, and commits what the rest changed as one `settle: <names>` commit. `train.build` runs it
  after its members merge clean and before the audits; `enqueue.land` after each merge of main that moved the head.
  `prune_worktrees.mechanical` counts a commit that changes only the settlers' files as mechanical, so it needs no review.
- `scripts/spec/data/cite-resolve-baseline.json` (1705 entries, a `count` beside them) is now one file per source file
  under `scripts/spec/data/cite-resolve-baseline/` (669 files, the same 1705 entries, no count), written and read by
  `audit_code_citations.py`. The migration preserved every entry (multiset of file, line, citation, kind and reason
  equal); `--write-baseline` on the merged tree then refreshed the lines of 25 sources whose citations had moved.
- `RegistryShapeDriftTests.EveryPinAndBaseline_HoldsEntriesOnly`: no top-level count, total or ceiling in a pin or
  baseline file (mutation-checked: a planted `walkUsesCount` in architecture-edges.json turns it red).
- `NameTableOwnershipDriftTests` loses `StringMembersCeiling` and `ComparisonsCeiling`: an added entry is a decision
  carrying its reason, seen in the file's diff.

**Left, and why.** (1) The edges ratchet's settler (`walkUses` and `census` of architecture-edges.json): its ratchet is a
run of `ArchitectureEdgesDriftTests` with `WISEOWL_COBOL_ARCH_EDGES_RATCHET=1` over the BUILT merged tree, so it belongs
where the gate builds (after the build, before the drift stage of PB7078), not in `train.build`'s merge step, which
builds nothing. (2) The base-scoped growth audit of section 5.4 ("compares the entry set with the base and requires each
added entry's decision"): each entry already carries its reason, which the drift tests require; an audit that reads the
base's entry set for every pin is a gate audit of its own, not yet written.

**Acceptance.** Read from `lane_measure.py` (PB7082) over the seven days after the landing: landing conflicts naming
the citation baseline, 3 of 13 before (train-measure SUMMARY.md, section 5) to 0; reds on a count two branches both
moved, 0 for the citation baseline and the two name-table ceilings (they no longer exist).
