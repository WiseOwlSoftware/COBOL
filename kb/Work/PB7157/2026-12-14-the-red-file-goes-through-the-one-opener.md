# PB7157 - the red file is appended through the one opener (2026-12-14)

Found by the pre-check of the fifth landing-pipeline integration, at the head that merged this branch with the others:

    ⛔ SELF-TESTS: scripts/selftests/_tree/one_opener/test_no_plain_append.py ended RED
    === SELF-TESTS: RED — 1 of 306 failed: scripts/selftests/_tree/one_opener/test_no_plain_append.py ===

The runner appended each red to the red file with a plain `open(path, "a")`, and its own arms wrote the file's
half-written lines the same way: four appends that did not go through `detached.open_shared_text`, the one opener of a
file a process appends records to. The tree's drift test names every such call. The branch's own runs did not include
that file: it reads every script of the live tools, and no changed file of the branch is a self-test of it.

The fix: `RedFile.append` and the three fixture appends of `red_file_arms` open the file with
`detached.open_shared_text`. No exemption was added: the red file is a record file, one record a write, which is what
the opener is for. The runner imports `detached` at its head, so the arm that read the liveness probe through a local
import reads it there.

The two self-tests re-run after the fix, `python scripts/self_tests.py --only
scripts/selftests/_tree/one_opener/test_no_plain_append.py scripts/self_tests.py`:
`=== SELF-TESTS: GREEN — 2 ran in 50s (budget 32 places machine-wide; 0s waited for places; the host's 32 processors 30% busy) ===`.

It is also the change's first use on itself. The pre-check began at 13:23:49Z; its log held the red line when read
at 13:31:39Z and not when read at 13:29:54Z, and the audit's verdict came at 13:40:37Z (`GATE AUDITS: RED ... in
1008.3s`). The red was known nine to eleven minutes before the audit ended.
