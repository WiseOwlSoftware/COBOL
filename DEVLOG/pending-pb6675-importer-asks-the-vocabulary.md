## PB6675: the repository importer asks RepositoryVocabulary's pairs; a drift test refuses a second translation

**Mechanism.** `RepositoryVocabulary` is the one translation between the compiler's model enums and the repository's
persisted vocabulary (DESIGN-external-repository §6.2 rule 1), and its pairs are pinned by `RepositoryVocabularyDriftTests`.
The importer, `MetadataRepositoryProvider.MethodOf`, did not call them: it rebuilt a method's accessor mark with its own
`RepositoryAccessor` switch (`_ => '\0'`) and mapped `RepositoryRaisingKind` with a switch whose `default` arm meant
"interface". `AccessorMark` and `FromPersisted(RepositoryRaisingKind)` had no product caller (census R0-0084: test-only), so
a member added to either vocabulary would round-trip green while the importer read it as an ordinary method or an interface.

**Re-probe.** At f6c9b6da28 the two copies were present (`MetadataRepositoryProvider.cs:738` and `:750-765`) and the pair's
only callers were in `RepositoryVocabularyDriftTests` (grep of `AccessorMark`/`PersistedAccessor`/`RepositoryVocabulary.`).

**Fix.** `MethodOf` calls `RepositoryVocabulary.AccessorMark(r.Accessor)` and switches on
`RepositoryVocabulary.FromPersisted(raised.Kind)`, one arm per `RaisingTargetKind` member and a discard that throws
`UnreachableException`; the inline copies are deleted. The reader's `Kinds<T>` already refuses a value that is no member, so
no repository file reaches either discard. No behavior change.

**Boundary.** `RepositoryVocabularyDriftTests.NoCompilerSourceButTheVocabulary_TranslatesAPersistedMember` sweeps the committed
compiler C# (TreeScope `CompilerSources`, the vocabulary excepted) for a `case`/`=>` arm on a member of the nine translated
persisted enums; it checks its pattern finds every enum's arms in the vocabulary itself and catches both deleted copies
(planted lines). `ObjectReferenceKind` is not listed: its other switches read the runtime's activation vocabulary as such.
DESIGN-external-repository §6.2 rule 1 and its test list name the rule.

**Sibling sweep.** A grep for every persisted member in a switch arm under `src/` found only the two copies; the codec's
`RepositoryCodec.PropertiesOf` tests `RepositoryAccessor` with `is`, a fact of the record and no translation.

**Verdicts.** Build 0/0; `dotnet test` Unit filtered to the repository classes: Passed 179/179; the five vocabulary drift
tests passed, the new one among them. `compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 24064 cases (baseline f6c9b6da28f7,
new 945bc27c0e88-dirty) ===` (the dirt was this entry, the note and the design doc, none an oracle input).
