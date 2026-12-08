**2026-12-08, sighting by the finisher of train-20261205T184917Z (PB6798).** Gate run `000006-20261208T091234Z`
(merged head 18d231e91c: origin/main 9845fe1cb4 plus a messaging-transport connect change reached only from
`MessagingPeer`, and a comment edit; no file I/O code) went RED on four HARNESS NON-OBSERVATIONs, each TimedOut twice at
120 s with 1.2-2.1 s of processor time on a 55-59 % busy host (32 logical processors): NIST IC114A, SQ204A, SQ214A and
OBSQ5A, the same four programs as the 2026-11-24 sighting. SQ217A, SQ116A, SQ222A and SQ127A timed out once and passed on
retry. Every child wrote nothing to stdout or stderr before the kill. The four cases pass alone on the same build in 15 s
(`dotnet test --filter` over them, 4/4).

Repro path: `TestResults/build-local/000006-20261208T091234Z/Conformance.observations.log` in that worktree. The re-gate ran
with a watcher that takes `dotnet-stack report` of any NIST child alive past 60 s; the finisher's report for the branch names
any stack it captured.
