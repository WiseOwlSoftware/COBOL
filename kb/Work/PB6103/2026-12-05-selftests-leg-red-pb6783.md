# PB6103: the same two cases red again in wave 20262331 (PB6783); mechanism and sites re-read on main 3e839fe56b

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged. PB5390 (open, same mechanism, filed 2026-11-12) also covers it.

Source: `E:/COBOL-coord/scratch/reports/w20262331b-PB6783-report.md` (New defects). The lead: `scripts/hooks/test_forbidden_commands.py` fails two
`git push <github url>` cases in the WSL clone on both runs; repro `bash scripts/linux-gate.sh --legs selftests`.

SIGHTING. The two cases are `("git push https://github.com/WiseOwlSoftware/COBOL x", False)` at `scripts/hooks/test_forbidden_commands.py:493` and
`("git push --repo=https://github.com/WiseOwlSoftware/COBOL", False)` at `:526` (line numbers at main 3e839fe56b; the note's 427/458/461 have moved).

MECHANISM (by reading, not re-run: this host is Windows, whose origin is the GitHub URL). `scripts/hooks/forbidden_commands.py#_push_destinations`
(line 327, called by `_pushes_elsewhere` line 341) compares `_repo_key(u) == _repo_key(this_remote[0])` at line 338, where `this_remote` is
`git remote get-url origin` in the hook's root (line 335). In the Linux selftests clone, origin is a local path, so `_repo_key` (line 249) returns its resolved
path while the push URL keys to `github.com/wiseowlsoftware/cobol`; they differ, the hook judges the GitHub URL another repository, and the literal
expected verdict False is wrong there. Not a hook defect. Same mechanism as the note: no new note.
