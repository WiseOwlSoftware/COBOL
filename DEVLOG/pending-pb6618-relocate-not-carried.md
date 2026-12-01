## PB6618: a replaced repository file that no longer carries the unit is reported replaced, not malformed

Re-probe: `MetadataRepositoryProvider.Load`'s re-locate (PB6296) passed `RepositoryReadFailure.None` to `ReportFileFault`, whose
default arm is REPO-4 (COBOL5965, "malformed record"), so a file replaced by a different build was called damaged. `NoRepositoryRecord`
and `TooLarge` fell to the same default. Fix: `ReportFileFault` reports `None` as REPO-3 (COBOL5964) "the file was replaced while this
compilation read it; compile again", and `NoRepositoryRecord`/`TooLarge` as REPO-3; the dead `again.Reason ??` fallback is deleted
(`FindInFile` always carries a reason on a miss). The REPO-3 catalog text names the replaced-file case. New
`RepositoryRelocateTests` (two tests) replace the file between locate and `Load` and assert COBOL5964 with the right sentence.
Targeted tests: RepositoryRelocateTests, RepositorySchemaDriftTests, RepositoryLocatorTests green.
