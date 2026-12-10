# PB5575: wave 20262221 group A BLOCKED on 61 stale 1985 code reads

Wave 20262221 group A replayed the four predecessor branches onto `ecfe312f6d`. It is BLOCKED at `5d056db0bb` on branch
`worktree-wf_dd592772-57f-1` (report `E:/COBOL-coord/scratch/reports/w20262221a-PB5575-report.md`). The one red gate audit
is CODE READ LANDING (`gate.py --audits-only`, log `E:/COBOL-coord/scratch/w20262221a/audits2.log`). Unit 43648/43648,
Conformance 29787/29787 and RepoDrift 288/288 pass.

The cause: 61 stored 1985 code reads name rules and members that this branch moved. PB2410's grammar regroup moved rules out
of `CobolParserCore.g4` and `CobolSpecialNames.g4`, and PB6285's extract moved `OperandText.cs#AsDeviceString` and
`#NonElementaryMoveSender`. The list is in `E:/COBOL-coord/scratch/w20262221a/crl-final.log`. An implementer cannot
dispatch the reader and the independent refuter that a re-read needs.

To finish it: run `code_reads.py plan --edition 1985` at this branch's head, have a reader and a refuter re-read the 61 rows,
run `code_reads.py import --edition 1985 --replace --pin <head>`, and gate. The other option the report names is to revert
the PB2410 and PB6285 commits so the other seven notes land first.
