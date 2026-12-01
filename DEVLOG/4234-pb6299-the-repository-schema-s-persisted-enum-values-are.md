## Entry 4234 — 2026-12-01 09:03 PST — PB6299: the repository schema's persisted enum values are pinned under the schema version

**Mechanism.** The repository schema persists enum members as `int`s in custom-attribute arguments
(DESIGN-external-repository §6.2 "Encoding" rule 1), so a value that moves reads an old module as another fact. The
RepositoryEnums.cs header and the design said `PublicAPI.Shipped.txt` pinned each value under the ABI pin. It did not:
every `RepositoryUsage`/`RepositoryCategory`/... value line sits in `PublicAPI.Unshipped.txt`, which `RuntimeAbiPinDriftTests`
does not hash, and `RepositoryVocabularyDriftTests` checked only that each member has some `= n` in source.

**Re-probe.** On this tree `PublicAPI.Shipped.txt` holds 8 `Runtime.Repository` lines and none of the enum values;
`RepositoryUsage.Float = 4` and `Double = 5` are Unshipped lines 1078-1079.

**Fix.** `src/WiseOwl.Cobol.Runtime/Repository/RepositorySchema.pin` is a measured table: `schema 2` and every
`Enum.Member = value` of the 13 enums an attribute of the namespace persists (found by reflection over the attributes'
constructor parameters and properties, so `SignEncoding` and `ObjectReferenceKind` are in it and `RepositoryReadFailure`
is not). `RepositoryVocabularyDriftTests.ThePersistedVocabulary_IsPinnedAtTheSchemaVersion` is red on any difference
and when the build's `CurrentSchemaVersion` is not the pin's. Its write mode (`WISEOWL_COBOL_WRITE_SCHEMA_PIN=1`) writes
only at a schema version the pin does not record, so the vocabulary cannot change under one version (§6.6). The
int-backed check now covers the persisted set too. The RepositoryEnums.cs header and design §6.2 rule 1, §6.6 and §17.2
now state the guard that exists.

**Witness.** The note's scenario (Float and Double swapped in the source and in the two Unshipped lines, which the
analyzers demand): the build is clean, `RuntimeAbiPinDriftTests` passes, and the new fact is red, write mode included:
"the persisted vocabulary changed under repository schema 2: pinned and no longer declared [RepositoryUsage.Float = 4;
RepositoryUsage.Double = 5] ...". Reverted after the probe.

**Self-review.** One rule, one home: the pin is the only guard of the values; the source-regex check stays as the
authoring convention design §17.2 names. No production code changed; no behaviour changed.

