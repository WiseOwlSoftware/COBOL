## Entry 4676 — 2026-12-11 09:49 PST — PB6176: a diagnostic about a data item prints its own name and its REDEFINES target as written; PB6969 slice 2: schema 5, `[CobolDefinition]` under `--repository-definitions`, every non-FINAL class referenced through its class interfaces; PB5577 S3: the CLASS clause, the content-validation entries and VALIDATE stage three; PB6999: the record-area channel's sending image as an emit-tree node; PB6874, PB6886, PB6890: image-stored SET amounts and MOVE senders as emit-tree nodes; an access segment's type read from the decided storage

### PB6176: a diagnostic about a data item prints its own name and its REDEFINES target as written

Re-probe (build 0/0, `--std 2002`, U+10A0 words): `01 R<U+10A0>2 REDEFINES NOSUCH<U+10A0>X`, `SAME AS`, VALUE, OCCURS and table-element diagnostics printed the item's own name as the private-use stand-in ('R2', 'S3'), and COBOL1654 printed the REDEFINES target as 'NOSUCHX'.

Fix, at the one place a name is read for a message: `DataItem.DisplayName` (`WrittenName ?? CobolName ?? "FILLER"`), `DisplayNameOrMember` and `FileModel.DisplayName` replace `CobolName` in about 500 binder message interpolations; `DataBinder.BindEntry` names the entry by its written spelling (`entryName`) for the messages raised while it binds; a REDEFINES target carries `RedefinesTargetWritten` (the target's token) and messages read `RedefinesTargetDisplayName`. Arm swept: the `x.CobolName`, `x.CobolName ?? "FILLER"` and `x.CobolName ?? x.ClrName` shapes (a paragraph's name in ProcedureRangeRules and the compiler-temporary names stay, listed in the drift test). A FILLER named by a bare `{x.CobolName}` now prints FILLER instead of nothing.

Tests: `UndefinedNameWrittenTextTests.DiagnosticsAboutAnItem_PrintItsOwnNameAndRedefinesTargetAsWritten` (2002, 2014, 2023), `DiagnosticItemNameDriftTests` (a message that interpolates `CobolName` or `RedefinesTargetName` is refused), conformance case `pb6176-redefines-and-own-name-printed-as-written`. The CIL admission pins, the repository record reasons and the backend contract list name the new members.

Still open on PB6176: a PROGRAM-ID name in the listing and a DEBUG or capacity register entry.

### PB6969 slice 2: schema 5, `[CobolDefinition]` under `--repository-definitions`, every non-FINAL class referenced through its class interfaces

Wave 20262460 group A (mythos), the second of the three slices of "A copy of an imported class" (docs/OO_DESIGN.md). PB6969 stays open for
slice 3.

**Re-probe.** At main c612e51077, built 0/0, `ExternalRepositoryClassImportTests` 17/17: two imported classes on two lineages are still
refused COBOL8989, row 2002-GR-11.2.3-2 PARTIAL.

**Mechanism 1: every class that is not FINAL is carried (R3).** `OoClassTableBuilder.Build` sets `IsCarried` on every non-FINAL class written
in the group, so the class emits `__CLASSIF_`/`__FACTORYIF_` and every non-ONLY reference to it is typed by them. The first run of the OO
tests showed what that shape had never exercised: CS0266 where an interface-typed item reaches the universal type (the ACTIVE-CLASS formal
carrier, an INVOKE argument temporary) and CS0311 in `CobolArgAdapt.StoreReturn<T>` for a RETURNING; all three now convert through one
helper, `CallEmitter.ObjectReferenceAs`, which an interface-name reference needed already. A class interface did not extend the interfaces its
class implements (CS0266 from `__CLASSIF_PSC` to `PSI`); `EmitClassInterfaces` now adds them, from the class and every non-carried class of
its lineage, with their inherited interfaces' methods hidden (§2023:11.8.4 GR2, §2023:11.6.4 GR2). The expansion tests showed that an
expansion must keep its class type (its placement names it), so a class of an expansion assembly or an expansion placed in its group is not
carried (`BinderDriver.CollectUnits(…, expansionAssembly)`).

**Mechanism 2: schema 5 and the carried class definition (R1).** `[CobolSkeleton]` keeps the formals; the source, resolutions and
`CompileState` move to `[CobolDefinition]`, which a non-FINAL class's type carries too when its module is compiled with the new
`--repository-definitions on|off` (default off; CLI, `CompilerDriver.Options`, `EditionContext`, the listing's options section, and
`CompileStateDriftTests` naming it as changing no meaning). `ClassRecord.Definition` is read back by `RepositoryReader.Definition`;
`ExpansionKey.Normalized` drops it. The producer is `CarriedDefinitions.OfClass`; `CarriedDefinitions.Resolution` is the one resolution of a
carried definition's specifier, which the skeleton's `ExpansionPlacementPass` now reads too.

**The directive probe the slice-1 addendum asked for.** A `>>DEFINE` or `>>TURN` written inside a class would be lost (one state, taken at the
first line; no directive line in the text), so such a definition is withheld with the new warning COBOL9437. `>>LEAP-SECOND` cannot be
written inside a class: §2023:7.3.17.3 SR1 refuses it (COBOL2652). The probe also showed a defect outside the slice: an imported skeleton's
expansion is bound with the importing group's compilation variables, not the recorded ones (reported as a lead).

**Tests.** `RepositoryReaderTests`: `AClassThatIsNotFinal_CarriesItsDefinition_OnlyUnderRepositoryDefinitionsOn`,
`ADirectiveInsideTheDefinition_WithholdsIt_WithCOBOL9437` (>>DEFINE, >>TURN), `ALeapSecondDirectiveInsideAClass_IsRefused_NotWithheld`;
`CliParserTests.RepositoryDefinitions_DefaultsToOff_SelectsOn_AndRejectsAnythingElse`; `RepositoryCodecTests` (a non-FINAL class is
Carried); `OoNameResolutionDriftTests` adjudicates the new specifier reader. Golden `11.3-CLASS-ID/pb6969_class_reference_holds_subclass_object`
(accepted 2002, 2014, 2023): a subclass object through class-, interface- and universal-typed references, ACTIVE-CLASS, ONLY and FACTORY OF.

**Re-recorded (intended).** `RepositorySchema.pin` (`WISEOWL_COBOL_WRITE_SCHEMA_PIN=1`, schema 5); `runtime-member-names.txt`
(`CobolSkeletonAttribute.New` is now `.ctor()`, the intended signature change, and `CobolDefinitionAttribute`'s two entries); the 14
characterization snapshots `tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_{arithmetic,call,conditionals,group_move,initialize,intrinsics,move_basic,occurs,perform,redefines,renames,seq_file,string_ops}.85.g.cs.txt`
and `char_typedef.2002.g.cs.txt` (`WISEOWL_COBOL_UPDATE_SNAPSHOTS=1`), each only the module's schema digit 4 to 5.

**Targeted verdicts.** Unit (Repository, Expansion, Oo, CliParser, CompileStateDrift, RuntimeMemberNames, RuntimeAbiPin, OptionsSection):
4616/4616; RepositoryReaderTests 34/34; Conformance OO/repository classes 834/834; the OO suite theory rows 528/528 plus the new golden and
one dropped id 4/4; Characterization 39/39.

### PB5577 S3: the CLASS clause, the content-validation entries and VALIDATE stage three

**Re-probe.** At `--std 2002` the build refused a program with `05 R-NAME PIC X(4) CLASS IS ALPHABETIC-UPPER` and a nameless
`88 VALUES 1 THRU 50 VALID` with two COBOL1708 declines (EXIT 65). After the fix the same program runs and prints `done`.

**Mechanism.** The data phase captures two things:
- the CLASS clause with its entry (`ValidationClauses.Class`);
- each format-5 entry, named or nameless, as a `ContentValidationEntry` of its conditional variable. `DataBinder.BindCondition` binds
  its value set as it binds a format-3 entry.

`DeclinedFacilityPass.IsBuilt` lets the CLASS clause and the VALID/INVALID phrase through. `ValidateBinder.ScreenEntry` does two
things:
- it asks CLASS SR1 and format-5 SR27, each COBOL9446 (new, `ContentValidationRule`);
- it binds the CLASS operand once as a class condition through the class condition's own rules.

Each VALIDATE element carries one `ContentValid` condition:
- the CLASS tests: its own, plus a group's above it within the operand, retargeted to the element;
- the 88 entries' sets. A false WHEN omits its entry (GR22), the VALID sets are united (GR23), and the INVALID sets are united and
  negated (GR24);
- the default temporary, read under the GR1 condition when stage three reads the default.

`ValidateEmitter` makes the indicator bit flags, adds stage three (asked only when the format test holds, GR5) and raises
EC-VALIDATE-CONTENT after EC-VALIDATE-FORMAT. `StatementRaiseDeclarations` declares it.

**Found and fixed beside it.**
- The format-5 connective rule (§2002:13.16.61.2 SR29) was unchecked. It is now `CheckContentEntryConnective`, COBOL2177.
- A descending format-5 range cited format 3's literal names and rule. It now cites SR28/SR38.
- The 2014 number of SR27 is SR30.

**Preflight findings, fixed.**
- Two new Binding -> Validation pairs. The "is this stage built" and "the format-5 phrase of an entry" questions now live in Binding
  (`ValidationClauses.IsBuilt`, `ContentValidationEntry.PhraseOf`). `DeclinedFacilityPass` and `LevelNumberRules` read them, and
  `LevelNumberRules.HasContentValidationPhrase` is deleted.
- The CLASS subject screen asked the class lattice, which answers alphanumeric for a strongly-typed group. `IsCharacterClass` now
  refuses that group too: its class is its type-name (§2023:8.5.2.1). It is listed in `StrongGroupClassScreenDriftTests`.
- `ClassTestOn`'s throw arm is pinned as a partial function.
- EC-VALIDATE-CONTENT leaves `declined-raise-sites.json`.
- `compiler-facts.json` is regenerated (COBOL9446).
- The `validation-clauses-2002` construct row writes the still-declined INVALID WHEN clause in place of CLASS.

**Decisions.**
- The VARYING validation leg moves from S3 to S4: only the WHEN and INVALID WHEN conditions read its counters.
- No per-occurrence indicator: the format test is asked again of unchanged content (GR5, GR9).

**Staged refusals (COBOL7363):**
- a WHEN condition that reads storage of the operand;
- a container's WHEN entry in a contained program;
- a group CLASS clause over a subordinate of another class.

**Review round 1 (R1-1), fixed.** Stage three checked a group before its subordinates, because the binder's step list was flat
and put a group before them; §2002:14.8.46.3 GR6c asks the reverse. A group that is an element of its own is now a `ValidateGroup`
step holding its subordinates' steps, and each stage of the emitter states its `GroupOrder`: stages one and two take the group first,
stage three takes it last (stage four will take the same order, GR6d). The reviewer's probe also showed a second fault: a function in
a WHEN condition was activated before stage one, in definition order, because the statement hoisted it. `ValidateBinder.BindWhen` now
attaches those activations to the condition as a per-evaluation window, so they run at the check, after stage two's moves
(§2023:8.4.3.2.4 GR1).

**Review round 2 (R2-1), fixed.** Attaching the activations to each WHEN condition activated a function once per place the check
rendered that condition, and a check whose VALID entries all carry a WHEN phrase renders each one twice (whether any entry applies,
then whether the value is in an applying entry's set): a function written once ran twice per check. `BindWhen` now drains each
condition's activations onto the element's `ContentChecks`, and `ContentChecks.On` runs them once, in entry order, ahead of the
composed check (`BoundUdfEvaluated` around it), so each entry's condition-1 is decided once per check (§2002:13.16.61.3 GR22).

**Goldens.**
- `cases/14.9.50-VALIDATE/pb5577-validate-content-order` (2002/2014/2023): nested groups and a table of groups print the check order
  A B H C X T X T G, and a WHEN function reads a DESTINATION receiver after stage two.
- `cases/14.9.50-VALIDATE/pb5577-validate-content-when-once` (2002/2014/2023): two VALID entries with WHEN, two INVALID entries with
  WHEN, and a VALID entry beside one with WHEN each activate every WHEN function once per check.
- `cases/14.9.50-VALIDATE/pb5577-validate-content-stage` (2002/2014/2023, 12 cases computed from the spec). It runs identically at
  2002 and 2023.
- Refusals: `pb5577-class-numeric-subject`, `pb5577-valid-and-invalid`, `pb5577-content-entry-false`,
  `pb5577-content-entry-connective`, `pb5577-content-entry-descending`.
- `pb3831-validate-class-boolean` and `pb563-validate-value-format5-no-connective` are converted to accepted programs.
- The declined CLASS and format-5 goldens are deleted.

**Rows.** record_verdicts batch `w20262462a-pb5577-s3`: 29 rows re-witnessed. The GAP count is unchanged at 0. The verdicts stay
DOCUMENTED-NON-SUPPORT until S5.

**Tests.**
- Conformance, filtered: Passed 121/121.
- Unit, filtered: Passed 61/61.
- RepoDrift, filtered: Passed 4/4.
- `generate.py --check`: GREEN.

### PB6999: the record-area channel's sending image as an emit-tree node

kb/Work PB6999's second half (wave 20262463 group A). The first half (train 20261211T051346Z) made the two record-area STORE primitives return statement nodes; the
sending half, `RecordAreaImage.Of` (the image a WRITE, REWRITE, RELEASE or SEND sends, APPLY COMMIT saves, a communication statement passes and a debug item shows), was
still text built on `StorageImage.Of`, which held PB6977's `TransactionEmitter.EmitMembers`.

**Mechanism.** `Of` is a read, so its twin returns an expression: `RecordAreaImage.TryNode(tree, record, transfer, use, out image)` builds `Of`'s arms as nodes of the
file input-output family wherever `PlaceTree` builds the place, and answers false otherwise. Two `PlaceTree` members carry it: `StorageImage` (new, the twin of
`StorageImage.Of`: a group's sending image or a variable-length operand's current image under a one-way transfer; an elementary item's characters, packed for usage
bit, paired for usage national) and `CurrentImage(group, transfer)`, now asking the record's capability as well as the one-way transfer's through
`PlaceRenderer.VarGroupStruct(group, transfer)` (renamed from `VarGroupTransferStruct`; the one struct decision the text's `ComposeVarGroup` makes). `Of` takes the unit's
`TreeEmission` and returns the node as a hole (`EmitHole.Text`) where it builds, its old body (`RecordAreaImage.Text`) otherwise; `SendImage` and
`SequentialIoEmitter.FloorLengthArg` take the tree as well, so every caller moved (ReleasedRecord, Transaction, Communication, Messaging, DebugTrigger, Keyed and Sort
through FloorLengthArg). `CurrentRecord` passes no tree: the operand-text visitor that reads it has none. No member joined the raw-text ratchet (no hatch door was added).

**Re-probe.** `rawrite.cob` (group, alphanumeric, national, usage-bit and COMP records written and read back) printed `RG=[ABC123] RA=[XYZ   ] RB=[01000001] RC=0065`
on the new build, and its WRITE lines print `RG.AsImage()`, `RA`, `NationalImage.Bytes(RN)`, `CobolBits.Pack(RB, 8)` (nodes) and `CobolNum.FormatImage(RC, _P_6)` (text).

**Found on the way.** The first oracle capture failed the emit-tree check on `pb348_release_from_figurative_image_2002`/`_2014`: `PlaceTree.Read` of an SD's
`01 SRT-NUM PIC 9(3).` is typed `long` where the class declares the field `string`. `PlaceTree.StorageImage` refuses that arm unless the read is a string (as
`NumericMove` does); the typing disagreement is a lead in the report.

**Proof.** `compare_oracle.py --conversion --families FileInputOutput,Unconverted --no-build` against base f1d33078e32e: `=== ARCH-ORACLE: CONVERSION — 2151 of 24571 cases
moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical`. Test `RecordAreaStoreTests.TheImageAWriteSends_IsAFileInputOutputNode_WhereThePlaceBuilds`
pins the shape; `RecordAreaUseDriftTests`' two patterns follow the new `Of` signature.

**Register.** PB6999 `landed` (`closes_rows: []`, a behaviour-neutral conversion). PB6977, PB6978 and PB6979 drop it from `blocked_by`; PB6978 and PB6979 each carry an
addendum saying their remaining need is a general `PlaceTree` write twin, not a record-area primitive. DESIGN-emit-tree.md section 4 states the sending half.

**Self-review and pins.** Preflight found two reds, both fixed: `PlaceTree.StorageImage`'s default arm is a partial function over the PICTURE (`StorageImage.Of`'s), so
`ThrowArmRatchetDriftTests` pins PlaceTree at 12 (was 11) with the reason; a refusal message spelled two runtime type names (`RuntimeApiGuardTests`). The elementary arms of
`PlaceTree.StorageImage` restate `StorageImage.ElementaryCharacterImage`'s as its tree twin (the PB6873 twin pattern); the oracle's identical IL holds them equal.

### PB6874, PB6886, PB6890: image-stored SET amounts and MOVE senders as emit-tree nodes; an access segment's type read from the decided storage

Wave 20262464 group A (account 1). The examined notes asked for one lowering for two shapes: the SET amount (kb/Work PB6874) and the numeric MOVE sender
(kb/Work PB6886) that is a fixed-point item stored as its character image.

**Re-probe.** On main 52fe76447d, `probes/img.cob` (six leaves of a group the program moves as a whole: zoned, signed with a fraction, 20 digits, COMP, SIGN LEADING
SEPARATE, COMP-3) gave text for every MOVE from a leaf (`R1 = (long)(CobolNum.Store(CobolNum.ParseImageSending(G.N1, _P_1), 0, _P_10, CobolRounding.Truncation));`) and every
SET amount (`Int128 __amt0 = (Int128)(CobolNum.ParseImageSending(G.N1, _P_1));`).

**The root was kb/Work PB6890.** Admitting the shape, `PlaceTree.TryRead` of the leaf answered `long`: the procedure binder builds an access path before
`StorageFormPass` decides the leaf is stored as its image, and each segment fixed its `StorageType` when built. `AccessSegment` now holds the source of its type, a fixed
type or a data item and which of its storages the step reaches, and resolves it when `Type` is asked. `TestSegments` builds its bare-typed steps through the same source.
PB6890 flips to `landed`; the refusals it named that are not this group's shapes (SET Format 4 into an image-stored variable, `GroupMove.FieldImage`,
`ReceivingStore.IsCharacterArea`) stay as unconverted shapes of their own notes, their comments corrected.

**The lowering.** `NumValue.OfImage`, the tree's one windowed reader, the twin of `NumericRenderer.WindowedNum`'s fixed-point lanes: the image decoded through the
item's profile at its picture's scale, `CobolNum.ParseImageSending` (or `ParseImageU128Sending` for an unsigned 16-byte item) where §2023:14.6.13.2 GR2's check applies.
`NumericMove.Sent` asks it under `SendingRef.MoveToNumeric`, so the native store, the mask edit and both floating-point conversions take an image-stored sender;
`SetNodes.NumericItem` asks it under `SendingRef.Normal`, so SET index TO, UP/DOWN BY, a pointer's amount and SET SIZE take an image-stored amount. A floating-point item stored
as its image and an item in a window or view (kb/Work PB6878) keep the text. `NumericImageDecodeSiteDriftTests` gains the tree's twin of its rule: only `NumValue.cs` (and the
published-record decode) names a fixed-point image decode as nodes.

**Tests.** `NumericMoveTests.AnImageStoredSender_IsItsDecodedImage_AsMoveStatementNodes`, `SetNodesTests.AnImageStoredAmount_IsItsDecodedImage_AsSetStatementNodes`,
`NumericImageDecodeSiteDriftTests.OnlyTheTreesOneWindowedReader_DecodesAFixedPointImageAsNodes`. The probe's output and `.g.cs` are byte-identical before and after.
`python scripts/arch/compare_oracle.py --conversion --families Move,Set,PointersAndAllocation,Display` (baseline 52fe76447dcc, new 973e388ab4ae) printed `=== ARCH-ORACLE: CONVERSION — 228 of 24571 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 52fe76447dcc, new 973e388ab4ae) ===`, exit 0. The Display family is listed because PB6890's fix corrects the tree of a DISPLAY of an occurs-depending group whose DEPENDING item is stored as its image (the count's `CobolPosition` read now names the `string` overload the text's call already bound; two cases, IL unchanged). No conformance row moves (a behaviour-neutral conversion).

