# PB6526: R2 re-pinned at aa5961d00741 for the data-binding shards (account 1, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

**The condition the decision waited on has been met.** At pin 8b1cc81d2, every production shard in `shards.json` has a
`batch-*/batch-args.json` except data-binding-7 … 13. The only other unreviewed shards are the "tests, scripts and CI" ones,
whose scope is a separate open choice.

**The re-pin.** The detached tree `.claude/worktrees/pin-r2-be8b678b3` is at origin/main aa5961d00741 and builds with 0 warnings
and 0 errors. `census.py --commit aa5961d00741` recorded `=== ARCH CENSUS: RECORDED … aa5961d00741….json ===`, and
`member_index.py --record` recorded the members index. Both records are on this branch. Then
`r2_inputs.py --pin <tree> --out E:/COBOL-coord/scratch/r2-be8b678b3` printed
`=== R2 INPUTS: WROTE 149 shard inputs, 0 pending, at aa5961d00741 ===`.

**Shard mapping.** Each new-pin data-binding shard's files were intersected with the old pin's shard map:

| new-pin shard | files from the old data-binding-7 … 13 | files new since 8b1cc81d2 | files reviewed in another shard at the old pin |
|---|---|---|---|
| data-binding-7 | 34 | 1 | 0 |
| data-binding-8 | 25 | 1 | 0 |
| data-binding-9 | 32 | 0 | 0 |
| data-binding-10 | 23 | 0 | 0 |
| data-binding-11 | 18 | 0 | 0 |
| data-binding-12 | 4 | 1 | 0 |
| data-binding-13 | 25 | 2 | 0 |
| data-binding-6 | 11 | 1 | 14 |
| data-binding-14 | 4 | 3 | 1 |
| data-binding-1 … 5 | 0 | 9 | 97 |

The new-pin shards data-binding-6 … 14 are R2's remaining production scope. Data-binding-1 … 5 hold 9 new files and are not
re-run.

**Batches.** Batch 1a covers data-binding-7, -8 and -9 with `--mix new`. It is Workflow wf_c23a2297-44f, and its sizer
estimate was 7.68 weekly points. The full set of nine shards was refused because its estimate, 20.1 points, did not fit
the day's 17.5 points of room. The rest (data-binding-10 … 14 and -6) is sized again from batch 1a's measured cost.

**Tooling lead.** `member_index.py --record` writes beside its own script. Run inside the pin tree, as its B7 message
directs, it writes into that tree. `r2_inputs.py` reads `REPO/docs/…`, the main checkout, so it failed until the file was
copied there.
