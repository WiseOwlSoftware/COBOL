# PB5459: `toolchain-bump-uv-0.13.12` is to land with the next train (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`toolchain-bump-uv-0.13.12` (worktree `E:\COBOL-wt\toolchain-uv`, report w20262271a-toolchain-report.md, READY at
ad5f29d933) moves `toolchain.env` and `scripts/cloud/setup-env.sh` to uv 0.13.12 for nightly run 46828093477's `latest`
red. Its gate at that head is GREEN (`E:\COBOL-coord\scratch\gate-toolchain-uv-2.log`). `enqueue.py land` refused it
alone (READY branches wait for a train, kb/Work PB6357). prune_worktrees reads it as DECISION only because no fix-lane
report names it in the lane's branch-line form.
**Decision: land** with the next train. The dev box already runs uv 0.13.12, so until it lands each gate on the old
main pin can read `NOT RUN [toolchain]` (this note's defect); landing it soon is the remedy, not a reinstall.
