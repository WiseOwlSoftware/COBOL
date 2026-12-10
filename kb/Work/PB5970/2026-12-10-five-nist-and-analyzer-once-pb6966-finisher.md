# PB5970 sighting (2026-12-10): five NIST file programs and AnalyzerBuildsOnce, PB6966's finisher gate

Gate run `000001-20261210T094126Z` of `worktree-wf_12a71ea2-48a-7` (head bcab1957e1, a clean merge of origin/main into the
PB6966 branch, whose change is one compile-time REWRITE length argument and no runtime I/O code) went RED with six HARNESS
NON-OBSERVATIONs beside two real reds of the branch: NIST SQ217A, IC114A, SQ116A, SQ204A and SQ214A each TimedOut twice at
120000 ms with 0.8-3.6 s of processor time, and `AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll`
TimedOut twice at 360000 ms. Every NIST stack the harness took has the run-unit thread in `Kernel32.MoveFileEx` under
`SidecarLockFiles.LockFileHolder.Rename`, called from `SequentialConnector.Write` through `CobolFile.WriteShared`, the frame
the 2026-12-08 sighting on kb/Work PB4398 caught live. Stacks: `TestResults/build-local/000001-20261210T094126Z/hung-stacks-*.txt`
in that worktree (`hung-stacks-212016-104550305.txt` is SQ217A's first attempt). The gate held slot 2 of 3.
