# PB6652 recurs in a train gate; the cache defect reaches the product (operator, 2026-12-01 23:05)

**Second occurrence.** Train 20261202T063125Z (one member, `worktree-wf_03ab6c0e-d2b-1`, PB6647/PB6648, which changes only
the flag pass and `IntrinsicArgumentRules`) was RED on this case alone: Unit 1 failed of 44,022, every other target green
(`E:\COBOL-coord\logs\train-lane-20261202T063125Z-gate1.log`, run 000001-20261202T063236Z). xUnit truncates the finding at
`COBOL5964 'E:\Temp\wiseowl-cobol-tests\11`···, so the text that replaced `does not carry the program PAY` is not on record.
The case passed 5 of 5 runs alone in the same worktree. The train's bisection blamed the member (kb/Work PB6643) and cost a train
round. The operator restored the member's report to READY.

**The mechanism reaches the product, not only the test.** `MetadataRepositoryProvider.Load`
(`src/WiseOwl.Cobol.Compiler/Binding/MetadataRepositoryProvider.cs:386-403`) opens the file fresh (`RepositoryIndex.Open`), so it
does see `index.Mvid != entry.Mvid`. It then re-locates through `RepositoryLocator.FindInFile` (line 398), which reads
`FactsOf` (`src/WiseOwl.Cobol.Runtime/Repository/RepositoryLocator.cs:333-345`). `FactsOf` answers from the process-wide
`Cache` when the length and `LastWriteTimeUtc` match. Suppose a concurrent build replaces the file with an image of the same
padded length inside one timestamp tick. The re-locate then returns the STALE entry and its old Mvid. `replacement.Mvid !=
entry.Mvid` is false, so the provider reports COBOL5964 "was replaced while this compilation read it; compile again". That
happens even when the new file is a rebuild that DOES carry the unit, which is the common case: the provider should have loaded
it (the `relocated` arm). The cache is static, and nothing evicts the entry while the stamp stays equal, so a long-lived process
(a test host, any future build server) that "compiles again" is answered from the same stale facts.

**So the fix belongs in the locator, not the test.** Pinning distinct timestamps in the test would hide a product race (CLAUDE.md
rule 4). The provider holds proof that the file changed (the Mvid it just read differs from the entry's). The re-locate it
triggers must read the file, not the cache, and must refresh the cache entry with what it read. A sweep should check every
other `FactsOf` caller that runs after such proof. The behavioral witness is the existing test plus a rebuild case: replace PAY
with another image that carries PAY at the same length and stamp, and the load must succeed.

**Harm.** A COBOL5964 that misattributes a successful rebuild as an unreadable replacement is a misleading diagnostic. It
also refuses a compilation that should succeed. The note's `process_only: true` understates this; whoever fixes it should
re-flag the note (`misleads_diagnosis`, not process-only) in the fixing change.
