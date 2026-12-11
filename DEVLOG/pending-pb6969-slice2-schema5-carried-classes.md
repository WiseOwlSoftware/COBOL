## PB6969 slice 2: schema 5, `[CobolDefinition]` under `--repository-definitions`, every non-FINAL class referenced through its class interfaces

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
