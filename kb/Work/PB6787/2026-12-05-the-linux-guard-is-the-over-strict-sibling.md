# PB6787: the Linux NIST guard is the over-strict sibling (2026-12-05, account 1)

This file stands beside the note (CLAUDE.md rule 8). It was found by account 1's hand Linux gate on PB6796's branch, which is
main plus a change to `scripts/linux-gate.sh`'s clone. That change cannot reach this.

`bash scripts/linux-gate.sh --legs guard` at 56e3ceb76 failed two programs:
- NC401M: `DIFF — REGRESSION! (exited 1, but not on the declared EC-I-O-PERMANENT-ERROR: abnormal run-unit termination: I-O status 35 on TFIL (OPEN); the file has no FILE STATUS clause and no USE pro…`
- ST146A: the same for `EC-I-O-LOGIC-ERROR`, on `I-O status 47 on SQ-FS1 (READ)`.

The site is `scripts/guard-verdict.sh:372`, whose TERMINATES arm matches the declared `EC-` name whole. Since PB6783 an 85 run's
report names the I-O status and no `EC-` condition, so the guard now refuses the right ending. The note's
`CorpusManifest.AssertAbnormalEndNames` 85 arm has the opposite problem: it accepts any fatal status.

One rule should serve both readers. At 85, a TERMINATES row's declared condition maps to the status class the report names
(`EC-I-O-PERMANENT-ERROR` → 3x, `EC-I-O-LOGIC-ERROR` → 4x). Both readers should check that class. The evidence is preserved in
the branch worktree's `TestResults/linux-gate/guard-forensics/{NC401M,ST146A}`. CI's merge group does not run this leg, so main
reads green.
