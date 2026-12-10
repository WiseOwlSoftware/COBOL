# PB5970 sighting (2026-12-10): five NIST file programs and AnalyzerBuildsOnce, PB6966's finisher gate

Gate run `000001-20261210T094126Z` of `worktree-wf_12a71ea2-48a-7` (head bcab1957e1, a clean merge of origin/main into the
PB6966 branch, whose change is one compile-time REWRITE length argument and no runtime I/O code) went RED with six HARNESS
NON-OBSERVATIONs beside two real reds of the branch: NIST SQ217A, IC114A, SQ116A, SQ204A and SQ214A each TimedOut twice at
120000 ms with 0.8-3.6 s of processor time, and `AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll`
TimedOut twice at 360000 ms. Every NIST stack the harness took has the run-unit thread in `Kernel32.MoveFileEx` under
`SidecarLockFiles.LockFileHolder.Rename`, called from `SequentialConnector.Write` through `CobolFile.WriteShared`, the frame
the 2026-12-08 sighting on kb/Work PB4398 caught live. Stacks: `TestResults/build-local/000001-20261210T094126Z/hung-stacks-*.txt`
in that worktree (`hung-stacks-212016-104550305.txt` is SQ217A's first attempt). The gate held slot 2 of 3.

The re-gate at head 3259a8584b (run `000002-20261210T111900Z`, after the waiting slot queue of 41 min) fixed the branch's own two reds and
went RED on SQ214A and SQ224A alone, each TimedOut twice at 120000 ms with 1.4-3.4 s of processor time; AnalyzerBuildsOnce passed.
Of the 17 stack files that run took, every one taken of a NIST program (SQ205A, IC114A, SQ214A twice, SQ116A, SQ224A twice, SQ217A;
SQ205A, IC114A, SQ116A and SQ217A then passed on their retry) has the run-unit thread inside `SidecarLockFiles.LockFileHolder.Rename`,
eight of eight. Every one of these programs passes alone on the branch's build (`dotnet test --no-build` filtered to the first run's
five with the branch's goldens, 30/30 in 5 s; to SQ224A and SQ205A, 8/8 in 2 s). The hang is the rename of a sidecar lock file (kb/Work PB4398), not a starved processor.
