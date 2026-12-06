# PB2316: the carried extract owes 71 stored 1985 code reads, so it cannot ride wave 20262277 A's branch (2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

Wave 20262277 A cherry-picked 8441189687 (CobolReport over four owned collaborators) onto main 9da03345c3 with the group's other
branches. The build was 0/0, Unit `Passed! - Failed: 0, Passed: 44096`, and RepoDrift was green after one 2002 re-site. Then
`python scripts/gate.py --audits-only` went RED on CODE READ LANDING: "this change moves the code 71 stored code read(s) of
edition 1985 name". Each of those reads cites `src/WiseOwl.Cobol.Runtime/IO/ReportWriter.cs#<member>` for a member the extract
moves. The audit splits them into 9 RE-SITE rows, where one member moved with its text unchanged
(`python scripts/spec/code_reads.py resite --edition 1985 RULE-ID`), and 62 RE-READ rows, where the moved text changed or left no
unique member. Those 62 owe a reader and a refuter (`code_reads.py plan --edition 1985`, then `code_reads.py import --replace`),
under kb/Work PB6056, PB6090 and PB6614. This audit did not exist when the predecessor gated on 2026-11-24.

**Decision (wave 20262277 A).** The extract was reverted on this branch (462e7cf928, 9d00a4f0bb), so the group's eight
behaviour notes land without waiting on a 1985 reading campaign. PB2316 stays open, and `worktree-wf_05bb8d55-c0a-5` (8441189687)
still carries the work. Its finisher needs a code-read slice first:
1. re-site the 9 pure moves;
2. re-read the 62 with a reader and a refuter (a fleet step, not one implementer's), importing with `--replace`;
3. cherry-pick 8441189687 onto main, rewrite `cite-resolve-baseline.json` (`audit_code_citations.py --write-baseline`; it shrank
   1842 to 1835 at this attempt), and re-site `2002-GR-13.16.55.3-8` to `ReportGroupPresentation.cs#LowerLimit` (main added that
   row after the predecessor's re-site batches);
4. resolve the conflict in `GR-14.9.49.4-4`: main's code-location (the ProgramClassEmitter and NameTables sites) plus
   `ReportGroupPresentation.cs#RunBeforeReporting`, with the retired witness written in its notes.

The audit's full list of rows is in the wave's audit log, `E:/COBOL-coord/scratch/w20262277a/audits2.log` (the CODE READ LANDING
section).
