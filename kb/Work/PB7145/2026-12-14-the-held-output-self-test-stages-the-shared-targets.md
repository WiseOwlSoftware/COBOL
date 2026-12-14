# PB7145: a self-test that stages the generator project did not stage the repository's targets file

Found by the pre-check of the fourth landing-pipeline integration (`python scripts/gate.py --audits-only` at
ebb1dcf800), before the gate:

    self-test scripts/test_held_analyzer_output.py: RED (exit 1)
      FAIL  the generator project builds from a scratch copy
      src\Directory.Build.targets(7,3): error MSB4020: The value "" of the "Project" attribute in element <Import> is invalid.

**Why.** The fix put the completion record and the copy rules in a new file at the repository's root,
`Directory.Build.targets`, and `src/Directory.Build.targets` imports it by walking up
(`GetPathOfFileAbove`). `scripts/test_held_analyzer_output.py` builds a scratch copy of the source generator's project
and stages the files that configure its build by name: the root's props, the package versions, the SDK pin, the package
sources, and src's props and targets. The new root file was not in its list, so the import found nothing above the
staged `src/`. The build tests that stage by scope (`InterruptedBuildDriftTests`, `AnalyzerBuildsOnceDriftTests`) name
the prefix `Directory.Build.` and took the new file with no change, which is why the builder's runs were green: this
self-test runs on Windows only and was not among the ones the change was run against.

**The fix.** `stage` copies the root's `Directory.Build.targets` too. The import stays unconditional: a staged copy
without the file fails by name, as it did here, and a condition would drop the completion rules without a word.

**Its siblings.** `git grep` for a staging of the build's shared files by name finds this one list; every other reader
stages by scope or reads the files where they are.

**Proof.** `python scripts/self_tests.py --only scripts/process_job.py scripts/test_held_analyzer_output.py`:
`self-test scripts/test_held_analyzer_output.py: GREEN in 6.3s`.
