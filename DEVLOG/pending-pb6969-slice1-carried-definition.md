## PB6969 slice 1: a skeleton's source, resolutions and compile state become one CarriedDefinition

**Mechanism.** The copy-of-an-imported-class design (docs/OO_DESIGN.md, "A copy of an imported class", reviewed with amendments R1 to R4)
builds in three slices. Slice 1 is the behaviour-neutral extract: the triple a parameterized definition publishes so that another
compilation can bind it again (its post-text-manipulation source, its own REPOSITORY's class and interface resolutions, and its
`CompileState`) is now one record, `CarriedDefinition`, which `SkeletonRecord` holds as `Definition` beside its formals. Slice 2 gives
`ClassRecord` the same record under `--repository-definitions on`.

**Re-probe.** On main 64e587677a built 0/0, `ExternalRepositoryClassImportTests` passes whole, its two-lineage case still refused COBOL8989
(row 2002-GR-11.2.3-2 PARTIAL, unchanged by this slice).

**Fix shape.** The record's one writer (`RepositoryAttributes.SkeletonAttribute`), one reader (`RepositoryReader.Skeleton`), the expansion
key (`ExpansionKey.Of`), the producer (`SkeletonSource.ToRecord`) and the importer's re-parse (`OoExpansion.ImportedSkeleton`) read the
nested record. The `[CobolSkeleton]` attribute, the schema and every expansion key are unchanged: the key's parts digest the same values, and
no resolution or actual surfaces a skeleton record (each names a class or interface symbol). `BackendContract` names
`Model.CarriedDefinition.Source` in place of `Model.SkeletonRecord.Source`.

**R4 (a).** `CompileStateDriftTests` now states its reasons for every definition a module may carry. The `CopyNames` reason held a
skeleton's 2023 edition; it now holds a class definition's (2002 on), asserted by `ACarriedDefinitionsEdition_HasNoCopyNameWords`.
`AClassDefinitionsOwnEnvironmentDivision_TravelsInItsCarriedText` re-parses a non-parameterized class with its own SPECIAL-NAMES
(DECIMAL-POINT IS COMMA, a CURRENCY SIGN with a PICTURE SYMBOL) and REPOSITORY from its carried text to the tree its group read.
`GroupParseAgreementDriftTests.Shape` is shared with it (internal, one copy).

**Found.** A directive written inside a definition is not carried (the state is taken at the first line and the carried text holds no
directive line); filed as slice 2's first question in kb/Work/PB6969/2026-12-10-slice1-carried-definition.md.

**Rows.** None closed or re-verdicted: PB6969 stays open for slices 2 and 3.
