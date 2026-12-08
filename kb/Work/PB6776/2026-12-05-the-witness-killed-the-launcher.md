# PB6776 - the witness killed Git for Windows' launcher, 2026-12-05 (branch notes-pb6769-plan-landed-note)

**Recurrence.** Pull request #2412 bounced twice from the merge queue (runs 47522791777 and 47524435566), both on the job
"Windows script self-tests 1/2" and the same case of `scripts/selftests/spec/code_reads/test_code_reads.py`: "a read after
its git has ended raises GitError naming the read", whose read was ANSWERED with the blob of `kb/Work/PB1.md`. The case
was green on this host.

**Root.** The witness ended git with `at_pin._proc.kill()`. The process `PinnedTree` starts is whatever `git` resolves to
on PATH; on the Windows runner that is Git for Windows' launcher (`cmd\git.exe` or `bin\git.exe`), which starts the real
`git.exe` as its child with the same pipes. Killing the launcher leaves the child answering, so the read after the "end"
got its blob. Reproduced here: with `C:\Program Files\Git\cmd` first on PATH the old witness fails with CI's exact line;
this host's PATH resolves `ucrt64\bin\git.exe` first, which is why the gate was green. The reader is right: it never
relies on killing git (`close` closes stdin, which ends the child; `_died` waits for the exit git's own death causes).

**Fix.** The witness makes git end by itself, the way it ended in CI: a `--no-checkout` `blob:none` partial clone, one
lazy read answered, then the promisor remote pointed at a path that does not exist, so the next read's lazy fetch fails
and git exits 128. The case now also asserts the exit (`ended (exit 128) before answering`). Green on both PATH orders.
No other self-test kills a git process (`.kill()` across `scripts/`: the rest are job objects or non-git children).
