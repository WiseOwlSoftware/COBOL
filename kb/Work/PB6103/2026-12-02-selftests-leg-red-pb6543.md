# PB6103: the same two cases red at 398/400 in wave 20262265 (PB6543 and a sibling worktree)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

Source: `E:/COBOL-coord/scratch/reports/w20262265a-PB6543-report.md` (new defects).

SIGHTING. Branch `worktree-wf_bcff6b2b-23b-1` at e56669aa05: `bash scripts/linux-gate.sh --legs unit,conformance --nice` reads
`=== LINUX GATE: RED (failed or not run: selftests; HEAD e56669aa0) ===`; the unit leg GREEN (44044), the conformance leg GREEN (29947),
and `scripts/hooks/test_forbidden_commands.py` 398/400, the file untouched by the diff and 400/400 on Windows. The two failing cases are
the URL pushes to `https://github.com/WiseOwlSoftware/COBOL`, plain (`git push <url> x`) and `--repo=<url>`, at
`scripts/hooks/test_forbidden_commands.py:460` and `:493`. Repro: `TestResults/linux-gate/selftests.log:224` in that worktree. The same red
was seen on the wave of `worktree-wf_bcff6b2b-23b-2`. Same mechanism as the note and its two addenda; no new note.
