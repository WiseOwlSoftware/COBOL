## The help of every PowerShell script parses: a comment on the line before the help block spoiled eight (PB7129)

Eight PowerShell scripts of the repository opened with `#Requires -Version 7.x` on line 1 and the `<#` of their
comment-based help on line 2. `Get-Help <script> -Full` showed the line PowerShell generates from the parameters,
`autostart.ps1 [[-DelaySeconds] <int>] ...`, and none of the script's own `.SYNOPSIS`, `.DESCRIPTION` or parameter
text. Nothing failed, so an operator who asked a script for its help read its parameter names and nothing else. PB7116
found it while building `install-driver-task.ps1`, whose help began to parse the moment a blank line followed its
`#Requires`. The note named seven scripts; the sweep found an eighth, `account-profile.ps1`.

**The cause is any comment on the line before the block, not `#Requires` alone.** The probes on pwsh 7.7.1 lose the help
with a `#Requires`, another `#` line, a `#!` line, a block comment, two `#Requires` lines, a lower-case `#requires` and
CRLF line endings before the `<#`. They keep it when the block opens the file, when a blank line separates it, when it
ends the file, and when a comment touches the END of the block. So the fix is one blank line at the head of each of the
eight (the head of `orchestrate.ps1` only, since another branch edits the rest of it), and the check asks PowerShell for
the help, never the shape of the first two lines.

**The check.** `scripts/selftests/_tree/powershell_help/test_synopsis.py`, the first test of the `_tree` directory (a
test whose subject is no file), lists every tracked `.ps1`, takes each one that carries a `.SYNOPSIS`, asks one `pwsh`
process for its `Get-Help` synopsis and compares it with the text the script's own help block gives the keyword. A planted
case holds the reading itself: a script a `#Requires` line touches shows the generated line and is the finding, the same
script with a blank line, one that opens with the block and one with no help are not; a script that writes the keyword in
`#` lines, where PowerShell reads no help, is a finding too. On the tree before the fix the check found 13 scripts that
carry a `.SYNOPSIS` and 8 that show the generated line; after it, 13 of 13 show their own. The sweep of every tracked
PowerShell file found 14 help-bearing blocks (13 script heads and the one function's in `LfText.psm1`) and no other
comment before one.

**Two texts, one fix and one left alone.** The enqueue unit's step 4 told it to write a finisher's brief, then register
the job, then start it: a session that died between the write and the register left a brief no job owned, and no lane
reads a scratch directory. The step now registers first, under an id that names the brief (`<role>-<branch>-<tip12>`, the
lane's own form), writes the brief to `{SCRATCH}\<id>-brief.md`, then starts the job; a row of `self_test_arms.py`'s
`WIRING` holds the order. `register` is an ensure on the id, so the step says what to do with an earlier job at the same
tip: go on with it while it was never started, take `-2` after the tip once it ended. `decide.md` registers and starts in
one command, so its brief has only one place.

`Send-Held` in `orchestrate.ps1` read as the mailbox post for a HELD branch, the state of landing design 7.4 and 7.5 that
waits for the branch that holds it. It is not: its rows are loop design 3.2's, a DECISION row a `decide` unit answered
and the survey still reads DECISION. A HELD row never reaches it, and its subject and body name only DECISION and the
decide unit's three answers, so the text is unchanged. The word names two states in the two designs; the note of the
change says where.
