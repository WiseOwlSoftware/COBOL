// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Tests.RepoDrift.Architecture;

/// <summary>
/// The classification of every text-carrying member of the backend input (DESIGN-backend-abstraction §6;
/// <see cref="BackendContractDriftTests"/>), keyed as <see cref="BackendInput.KeyOf"/> spells it. The NEUTRAL rows are the
/// §6 "curated allow-list" of legitimately neutral strings; the LEAK rows are today's offenders, each tolerated only
/// with the §1.3 row and the kb/Work notes that remove it. The leak rows only ever shrink: a landing that removes a leak
/// deletes its member here, and the drift test refuses a row whose member is gone. This file is the enforcement data of
/// one test, never a work list: the work is the notes the rows name (CLAUDE.md rule 8).
/// </summary>
internal static class BackendContract
{
    public static readonly ContractTable Table = new(
    [
        new(NeutralKind.CobolWord,
        [
            "Bound.BoundAlterEntry.NewName", "Bound.BoundDebugSubject.SubjectName", "Bound.BoundDebugTarget.Name", "Bound.BoundDeclarative.SectionName",
            "Bound.BoundMethod.CobolName", "Bound.BoundNumLiteral.FoldedFunction", "Bound.BoundNumericLiteral.FoldedFunction",
            "Bound.BoundParagraph.CobolName", "Bound.BoundProgramAddress.Prototype", "Bound.BoundSendToServer.ServerName",
            "Bound.BoundSetSwitches.Switches", "Bound.BoundSwitchCondition.ImplementorName",
            // the EC-EXTERNAL exception-names (§2023:14.8.4), one table the binder, the checking fold and the emitter read (kb/Work PB6536)
            "Model.ExternalConditions.All", "Model.ExternalConditions.Names",
            "Bound.InitializeCategories.Spelling()", "Bound.SetCapacityKinds.Text()",
            // intrinsic-function-names as their catalog rows spell them (kb/Work PB4370)
            "Bound.IntrinsicCarrierRules.CrossAligningFunctions", "Bound.IntrinsicCarrierRules.ExactParseFunctions",
            "Bound.IntrinsicCarrierRules.SdidiQuotientFunctions", "Bound.IntrinsicCarrierRules.StandardArgumentKeepsAllDigits",
            // ... and the native-body and selection sets the carrier prediction and the renderer key on (kb/Work PB5891 review R5-2;
            // catalog names since kb/Work PB2627; moved from FunctionValueLane by kb/Work PB6311)
            "Bound.IntrinsicCarrierRules.NativeSdidiBodies", "Bound.IntrinsicCarrierRules.NativeSdidiBodiesWithExactResult",
            "Bound.IntrinsicCarrierRules.NativeSdidiBodiesWithWholeResult", "Bound.IntrinsicCarrierRules.SelectionFunctions",
            // ... and the two function classifications that route a call to the SDIDI body (moved from IntrinsicRenderer by kb/Work PB6257)
            "Bound.IntrinsicCarrierRules.StandardValueFixedByRule", "Bound.IntrinsicCarrierRules.EquivalentExpressionUnaryArms",
            // ... and the functions with a wide row, keyed to the rule their wide-form work bound follows (kb/Work PB6749)
            "Bound.IntrinsicCarrierRules.WideWorkRules",
            // a call's catalog facts the bound layer's carrier prediction reads (kb/Work PB5891 review R5-2)
            "Model.IntrinsicCarrierFacts.Name",
            "Model.ApplyCommitModel.Identifiers",
            "Model.ItemCategory.CategoryName()", "Model.ItemCategory.Spell()", "Model.ItemCategory.Sr14PhraseOf()",
            "Model.ItemCategory.Sr4PhraseOf()", "Model.FileKeyMatching.CategoryOfItem()",
            "Model.StrongTypeModel.DeclaredTypeName()", "Model.StrongTypeModel+TypeRestriction.Name",
            "Model.UsageFamilies.HyphenateEnumName()", "Model.UsageFamilies.UsageWord()",
            // a data division clause's data-name-n operand as written (kb/Work PB5932, listing step 6b remainder slice 2)
            "Model.WrittenDataName.Name", "Model.WrittenDataName.Qualifiers", "Model.WrittenDataName.Written",
            // ... and the same words as the programmer wrote them, which a listing and a diagnostic print (kb/Work PB6176)
            "Model.WrittenDataName.NameAsWritten", "Model.WrittenDataName.QualifiersAsWritten", "Model.WrittenDataName.SpelledName",
            "Model.CommunicationDescription.WrittenName", "Model.Condition88.WrittenName", "Model.DataItem.IndexNamesWritten",
            "Model.DataItem.WrittenName", "Model.FileModel.WrittenName", "Model.IndexDeclaration.WrittenName",
            "Model.BoundUnit.ExternalizedName", "Model.BoundUnit.Name",
            "Model.Condition88.Name",
            "Model.RangeCollationId.Name",   // alphabet-name-1 as written, for the carrier's comment (kb/Work PB5932)
            "Model.CommunicationDescription.Name",
            "Model.DataItem.CobolName", "Model.DataItem.ExternalizedAs", "Model.DataItem.IndexNames",
            "Model.DataItem.RedefinesTargetName",
            "Model.DataItem.TypeName", "Model.DataItem.TypeRefName", "Model.DataItem.WrittenTypeName",
            "Model.DynamicLengthStructure.Name", "Model.DynamicLengthStructure.PhysicalStructureName",
            "Model.FileModel.CobolName",
            "Model.FileModel.FileLevelCollating",
            "Model.FileModel.RecordDelimiter",
            // the RERUN clause's implementor-name-1 as written (kb/Work PB5198)
            "Model.RerunRecordsClause.Device",
            "Model.FileModel.SelectName",
            "Model.IndexDeclaration.Name", "Model.KeyLevelCollatingClause.Alphabet",
            "Model.LocaleSymbol.Name",
            "Model.ObjectRefDescriptor.Name",
            "Model.OccursSpec.CapacityName",
            "Model.OmittedFormalGuard.FormalName", "Model.OoClassUnit.Name",
            "Model.PicInfo.RestrictedPrototypeName", "Model.PicInfo.RestrictedTypeName", "Model.RaisingTarget.Name",
            "Model.RecordKey.RecordKeyName", "Model.RecordKeySource.Name",
            "Model.ReportClauseName.Name",
            "Model.SelectWhenSpec.ConditionName",   // condition-name-1 of a SELECT WHEN clause as written (kb/Work PB5578)
            // a parameterized definition's published skeleton and an expansion's identity: externalized names and words (kb/Work PB2104)
            "Model.ExpansionIdentity.ActualIdentities", "Model.ExpansionIdentity.DefinitionIdentity",
            "Model.PublishedSkeleton.ExternalizedName", "Model.PublishedSkeleton.Name",
            "Model.ResolutionRecord.Identity", "Model.ResolutionRecord.Word", "Model.SkeletonRecord.Formals",
            // each published unit's repository record, written at bind time (kb/Work PB4319): the words the publishing element
            // wrote, the externalized names (identities, ISO §2023:8.13) and the entry convention's name, in the persisted vocabulary
            "Model.RepositoryRecord.Name", "Model.RepositoryRecord.ExternalizedName", "Model.RepositoryRecord.EntryConvention",
            "Model.RepositoryRecord.CobolEntryConvention", "Model.RaisingRecord.Identity", "Model.FormalRecord.Name",
            "Model.ClassRecord.Superclasses", "Model.ClassRecord.EmittedBase", "Model.ClassRecord.SuperSearches", "Model.ClassRecord.FactorySuperSearches", "Model.ClassRecord.Implements", "Model.ClassRecord.FactoryImplements",
            "Model.MethodRecord.Name", "Model.MethodRecord.ExternalizedName", "Model.MethodRecord.PropertyName",
            "Model.MethodRecord.EntryConvention", "Model.PropertyRecord.Name", "Model.PropertyRecord.ExternalizedName",
            "Model.PrototypeRecord.ExternalizedName", "Model.StructureRecord.Name", "Model.StructureRecord.PhysicalStructureName",
            "Model.DescriptionRecord.Name", "Model.DescriptionRecord.RedefinesTarget", "Model.DescriptionRecord.TypeName",
            "Model.OccursRecord.Depending", "Model.OccursRecord.OutsideTheRecord", "Model.OccursRecord.Capacity",
            "Model.PicRecord.RestrictedTypeName", "Model.PicRecord.RestrictedPrototypeName", "Model.PicRecord.ObjectRefName",
            "Model.PicRecord.ObjectRefIdentity", "Model.LocaleEditRecord.LocaleName",
            // the OO symbols and a method's name scope, in compiler.model since kb/Work PB2402: the words the source wrote,
            // the externalized names (ISO §2023:8.13) and the rosters and name indexes keyed by them
            "Model.OoClassSymbol.Name", "Model.OoClassSymbol.ExternalizedName", "Model.OoClassSymbol.BaseName",
            "Model.OoClassSymbol.FormalBaseName", "Model.OoClassSymbol.Bases", "Model.OoClassSymbol._methods",
            "Model.OoClassSymbol._factoryMethods", "Model.OoInterfaceSymbol.Name", "Model.OoInterfaceSymbol.ExternalizedName",
            "Model.OoInterfaceSymbol._protos", "Model.OoMethodSymbol.Name",
            "Model.OoMethodSymbol.ExternalizedName", "Model.OoMethodSymbol._externalizedName", "Model.OoMethodSymbol.PropertyName",
            "Model.OoMethodSymbol.SourceName",
            // the standard class BASE and its two §2023:16.2 method-names, in compiler.model since kb/Work PB2403
            "Model.OoStandardClasses.BaseName", "Model.OoStandardClasses.NewMethodName",
            "Model.OoStandardClasses.FactoryObjectMethodName",
            // the alphabet-names of the range-collation carriers the frozen data binding hands a backend (DataBindResult, kb/Work
            // PB2361; the data-, condition-, screen-, capacity-register, index- and type-names are the symbol table's since listing
            // step 6b, kb/Work PB5932, and no backend reads them)
            "Model.DataBindResult.RangeCollations",
        ]),
        new(NeutralKind.ClrName,
        [
            // the identifier of a guarded formal's omitted boolean: the program class's presence member or the method's presence parameter (kb/Work PB971, PB6878)
            "Model.OmittedProbe+Carrier.PresenceMember", "Model.OmittedFormalGuard.PresenceName",
            // the generated operand walk's manifest: the field and property names of each walked node, read by its drift test only
            // (BoundOperandWalkDriftTests, kb/Work PB6224)
            "Bound.BoundOperandWalk.Manifest()",
            // where an expansion's types live and what this module calls them (kb/Work PB2104)
            "Model.ExpansionPlacement.ClrNamespace", "Model.ExpansionPlacement.FactoryTypeName", "Model.ExpansionPlacement.LocalFactoryName",
            "Model.ExpansionPlacement.LocalName", "Model.ExpansionPlacement.TypeName", "Model.ExpansionPlacements.ByName",
            "Model.ClassRef.TypeName",   // the emitted name of an object reference's class, a CLR name (kb/Work PB6849)
            "Model.StorageType+Record.StructName",   // the emitted name of a group's record struct, a CLR name (kb/Work PB6869)
            "Model.ClrTypeName.Name",   // the key of ExpansionPlacements.ByName (kb/Work PB5932)
            "Model.BoundUnit.ClassName", "Model.DataItem.StructName", "Model.DataItem.ProfileName",
            // the factory type a published class record names, as metadata names it (kb/Work PB4319)
            "Model.ClassRecord.FactoryType",
            // the repository schema's constructor table: each attribute's simple name and the property each constructor
            // parameter initializes, CLR names a metadata reader and the renderer key the positional half by (kb/Work PB6295)
            "Model.SchemaConstructor.PropertyName()", "Model.SchemaConstructor._positions", "Model.SchemaConstructor.s_byName",
            "Model.BitLayout.FillerClrNameStem", "Model.ModuleNamespace.RegistrarClass",
            // the type names every back end reserves in a module, and the NumProfile member names of an item's profile with
            // their values as structure, which each back end spells (kb/Work PB6834, review R1-1 and R1-2)
            "Model.ModuleNamespace.MainClass", "Model.ModuleNamespace.GroupAtomsClass", "Model.ModuleNamespace.ReservedTypeNames",
            "Model.PicInfo.ProfileValues()",
            "Model.CsNameScope._claimed", "Model.CsNameScope._reserved", "Model.CsNameScope.EveryScopeReserved",
            "Model.CsNameScope.HostEntryReserved", "Model.CsNameScope.ProgramClassReserved",
            "Model.CsNameScope.RecordStructReserved",
            "Model.CsNames.Allocate()", "Model.CsNames.DeriveImportedTypeNames()", "Model.CsNames.SimpleName()", "Model.CsNames.CSharpNamespace()",
            "Model.CsNames.CSharpReservedKeywords", "Model.CsNames.HostEntryMembers", "Model.CsNames.ImportedNamespaces",
            // the CLR namespaces a module imports, by name (ModuleDecl.Imports, kb/Work PB6939): metadata names, which each back end spells
            "Model.CsNames.SystemNamespace", "Model.CsNames.RuntimeNamespace", "Model.CsNames.RuntimeIoNamespace",
            "Model.CsNames.RuntimeExceptionsNamespace", "Model.CsNames.RuntimeGlobalizationNamespace",
            "Model.CsNames.ImportedTypeNames", "Model.CsNames.ProgramClassMembers", "Model.CsNames.RecordStructMembers",
            "Model.DataItem.Sanitize()", "Model.DataItem.IdentifierCharacters()", "Model.DataItem.WordIdentifier()",
            // the synthesized CLR names of the OO model (NamingConvention, the one naming of every compiler-made member and
            // type) and the names the symbols and a method's formals are emitted under, in compiler.model since kb/Work PB2402
            "Model.NamingConvention.AccessorSuffix()", "Model.NamingConvention.AddressCarrierName()",
            "Model.NamingConvention.AddressCarrierPrefix", "Model.NamingConvention.CapacityRegisterName()",
            "Model.NamingConvention.CapacityRegisterPrefix", "Model.NamingConvention.ClassNamedMethodName()",
            "Model.NamingConvention.ClassNamedMethodPrefix", "Model.NamingConvention.CobolWordDerivedPrefixes",
            "Model.NamingConvention.DebugRegisterName()", "Model.NamingConvention.DebugRegisterPrefix",
            "Model.NamingConvention.FactoryClassName()", "Model.NamingConvention.FactoryClassPrefix",
            "Model.NamingConvention.FormalParameterName()", "Model.NamingConvention.FormalParameterPrefix",
            "Model.NamingConvention.GetAccessorName()", "Model.NamingConvention.ImportedTypeName()",
            "Model.NamingConvention.InstanceFileKeyName()", "Model.NamingConvention.InstanceFileKeyPrefix",
            "Model.NamingConvention.SetAccessorName()", "Model.NamingConvention.SumCounterName()",
            "Model.NamingConvention.SumCounterPrefix", "Model.OoClassSymbol.FactoryOrInstanceClrNames",
            // every type an object reference to a class may be typed by, its interfaces when it is carried (kb/Work PB6939, PB6947)
            "Model.OoClassSymbol.ReferenceClrNames",
            // the class interfaces and copies of multiple class inheritance (kb/Work PB5580): allocated CLR names of one family
            "Model.NamingConvention.ClassInterfaceName()", "Model.NamingConvention.ClassInterfacePrefix",
            "Model.NamingConvention.FactoryInterfaceName()", "Model.NamingConvention.FactoryInterfacePrefix",
            "Model.NamingConvention.CopyClassName()", "Model.NamingConvention.CopyClassPrefix",
            "Model.NamingConvention.SuperTargetName()", "Model.NamingConvention.SuperTargetPrefix",
            // the SUPER entry an unqualified SUPER dispatches through, and the class key both are formed from (kb/Work PB5580)
            "Model.NamingConvention.SuperEntryName()", "Model.NamingConvention.SuperEntryPrefix",
            "Model.NamingConvention.SuperClassKey()", "Model.NamingConvention.SuperName()",
            "Model.NamingConvention.OnLastSegment()",
            "Model.OoInterfaceSymbol.ImplementedClrNames", "Model.OoMethodBinding.FormalName()", "Model.OoFormal.ParamName",
            "Model.OoFormal.AreaParam", "Model.OoFormal.OmittedFlag", "Model.ImportedFrom.ClrNamespace", "Model.ImportedFrom.AssemblyName",
            // the one carrier and area-pointer name of a formal, both header arms (kb/Work PB3213)
            "Model.FormalCarrier.AreaPointerName()",
            "Model.ExpansionIdentity.Homes",
        ]),
        new(NeutralKind.LiteralValue,
        [
            "Bound.BoundAllLiteral.Literal", "Bound.BoundBoolAll.Bits", "Bound.BoundBoolLiteral.Bits",
            "Model.PaddingCharacterSpec.Literal",
            "Bound.BoundCallProgram.LiteralName", "Bound.BoundCancel.Targets", "Bound.BoundInvokeArg.NumericLiteral",
            "Bound.BoundInvokeUniversal.MethodLiteral", "Bound.BoundNumLiteral.Text", "Bound.BoundNumericLiteral.Image",
            "Bound.BoundNumericLiteral.Text", "Bound.BoundProgramAddress.NameLiteral", "Bound.BoundSetEntry.NameLiteral",
            "Bound.BoundSetFunctionAddress.NameLiteral", "Bound.BoundStopLiteral.Text", "Bound.BoundStringLiteral.Value",
            "Bound.BoundUserClassCondition.Members", "Bound.InitializeStoreValue.Raw",
            // the digit string a digit fill repeats into a numeric MOVE receiver: the ALL literal's own literal or the figurative's
            // one digit, a COBOL literal value every backend renders as a number (kb/Work PB6322)
            "Bound.MoveClassifier.FillNumberDigits()",
            "Model.Condition88.FalseValue", "Model.Condition88.Values", "Model.CurrencyDefinition.Text",
            "Model.DataItem.PictureText", "Model.DataItem.RawValue", "Model.DataItem.ValueAt()",
            "Model.KeySuppression.Value", "Model.LocaleEditSpec.Picture",
            "Model.PicInfo.CurrencyString", "Model.PicInfo.EditMask",
            "Model.PictureClauseIdentity.CharacterString", "Model.PictureClauseIdentity.CurrencyString",
            "Model.PictureClauseIdentity.Editing", "Model.PictureClauseIdentity.EditingText()",
            "Model.PictureClauseIdentity.Spelled()",
            "Model.SuppressWhenOperand.Characters", "Model.TableValuePhrase.Literals", "Model.TableValuePlan.LiteralAt()",
            // a skeleton's recorded source and the directive lines of the state it was compiled under: COBOL source text, which both backends
            // write as an attribute string alike (kb/Work PB2104)
            "Model.CompileState.CobolWordsMap", "Model.CompileState.CompilationVariables", "Model.CompileState.DirectiveFolds",
            "Model.SkeletonRecord.Source", "Model.ExpansionToWrite.Text", "Model.ExpansionToWrite.ClientWritten",   // the texts of the client's tokens of that source (kb/Work PB4721)
            // a published record's PICTURE, editing and currency strings, as the publishing element wrote them (kb/Work PB4319)
            "Model.CurrencyRecord.Text", "Model.EditRuleRecord.Neg", "Model.EditRuleRecord.Pos", "Model.LocaleEditRecord.Picture",
            "Model.PicRecord.CurrencyString", "Model.PicRecord.EditMask", "Model.PictureClauseRecord.CharacterString",
            "Model.PictureClauseRecord.CurrencyString", "Model.PictureClauseRecord.Editing",
            "Model.TableValueSpec.FromText", "Model.TableValueSpec.FromWritten", "Model.TableValueSpec.Literals",
            "Model.TableValueSpec.ToText", "Model.TableValueSpec.ToWritten",
            // the OPTIONS paragraph's INITIALIZE ... TO literal (ISO §2023:11.9.10), in compiler.model since kb/Work PB2402
            "Model.OptionsInitialize.FillLiteral",
        ]),
        new(NeutralKind.RuntimeDatum,
        [
            "Bound.BoundDeclarative.EcEntries", "Bound.BoundExceptionSelector.Ec", "Bound.BoundIntrinsicCall.OrderingTable",
            "Bound.BoundRaise.EcName", "Bound.BoundRaise.Location",
            "Bound.BoundRaising.EcName", "Bound.BoundRaising.Location", "Bound.BoundRaising.PdRaising",
            "Bound.BoundRaising.StatementName",
            "Bound.EcStatementInfo.Enabled", "Bound.EcStatementInfo.Location", "Bound.EcStatementInfo.StatementName",
            // the key of the AS NESTED callee table: an externalized program-name, the run-time program table's (kb/Work PB5932)
            "Model.ExternalizedProgramName._name",
            // the key of every method roster: a method's externalized name (ISO §2023:11.7.4 GR1b; kb/Work PB5932)
            "Model.ExternalizedMethodName._name",
            "Bound.BoundDebugTarget.CdKey", "Model.BoundUnit.RegistryKey", "Model.CommunicationDescription.Key", "Model.FileModel.AssignTarget", "Model.FileModel.ExternalName",
            "Model.LocalePhrase.Tag", "Model.LocaleRef.Tag", "Model.LocaleSymbol.External", "Model.LocaleSymbol.Tag",
            "Model.ObjectRefDescriptor.Spelled", "Model.LocaleEditRecord.External",
            // the assemblies an expansion is imported from or written to: file paths the backend references (kb/Work PB2104)
            "Model.ExpansionPlacement.HoldingFile", "Model.ExpansionPlacements.ReferencedAssemblies",
            // the assemblies the compilation imported a class or interface from, and an external file connector's §2023:12.4.5.3
            // GR1 identity, which the runtime compares across describers: answers the binder writes (kb/Work PB2403)
            "Model.ImportedTypes.Assemblies", "Model.FileModel.SelectFingerprint",
            // a class's run-unit keys and file-connector key bands, which the runtime recognizes, and the assembly an imported
            // class came from (kb/Work PB2402 moved them to compiler.model)
            "Model.OoClassSymbol.RunUnitKey", "Model.OoClassSymbol.HalfKey()", "Model.NamingConvention.ExternalFileBand",
            "Model.NamingConvention.InstanceFileBand", "Model.NamingConvention.FactoryFileBand", "Model.ImportedFrom.AssemblyFile",
            // the externalized names of a source element's REPOSITORY program-specifiers, which a CALL hands the program table
            // (ISO §2023:12.3.8.4 GR10; DataBindResult, kb/Work PB2361)
            "Model.ConfigurationFacts.ProgramSpecifierNames",
            // the source file a statement is written in, where every backend places its sequence point (DESIGN-listing.md section 6.9)
            "Bound.StatementSpan.File",
        ]),
        new(NeutralKind.DiagnosticText,
        [
            "Bound.BoundBoolError.Feature", "Bound.BoundConditionError.Feature", "Bound.BoundFailure.Feature",
            // the ledger wording of an unreported refusal (kb/Work PB6310): diagnostic text the binder notes, which no backend reads
            "Bound.IBoundErrorNode`1.RefusalNote()",
            "Bound.BoundConditionError.WiseOwl.Cobol.Compiler.Binding.Bound.IBoundErrorNode<WiseOwl.Cobol.Compiler.Binding.Bound.BoundConditionError>.RefusalNote()", "Bound.BoundDeferredToExpansion.Construct",
            "Bound.BoundExprError.Feature", "Bound.BoundObjectView.Written", "Bound.BoundOpenFile.Unsupported",
            "Bound.BoundOperandError.Feature", "Bound.BoundRead.Unsupported", "Bound.BoundRejected.Code",
            "Bound.BoundRewrite.Unsupported", "Bound.BoundUnsupported.Feature", "Bound.BoundWrite.Unsupported",
            "Bound.ImplicitMovePhrase.Cite", "Bound.ImplicitMovePhrase.Statement", "Bound.ImplicitMovePhrase.Via()",
            "Bound.ImplicitMovePhrase.Where()", "Bound.ImplicitMovePhrase.WhereOf()",
            "Bound.InitializeErrorAction.Feature", "Bound.TableElementMove.Unsupported",
            "Bound.IntoPhraseRules.ArmB1985", "Bound.IntoPhraseRules.ArmB2023",
            "Bound.IntoPhraseRules.EntryFace", "Bound.IntoPhraseRules.Statement",
            "Bound.IntoPhraseRules.StrongReceiverCite", "Bound.IntoPhraseRules.StrongReceiverCount",
            // how a diagnostic names a compiler temporary, whose own name no source spells (kb/Work PB5660)
            "Model.SectionDataItem.TemporaryPhrase",
            // how a receiver names itself in the emitter's internal-error message (kb/Work PB5386)
            "Bound.PropertyReceiverKey.Face", "Bound.ReceiverBracketKey.Face", "Bound.WrittenReceiverKey.Face",
            // a rule's citation and wording as each edition numbers it, for a diagnostic (kb/Work PB5352)
            "Model.EditionCite.At()", "Model.EditionCite.AtEveryOrganization()", "Model.EditionCite.Iso2023", "Model.EditionCite.Sequential1985",
            "Model.EditionCite.Relative1985", "Model.EditionCite.Indexed1985", "Model.EditionCite.Iso2002", "Model.EditionCite.Iso2014",
            "Model.DescriptionClauses.AlignedOrDynamicLengthMismatch()", "Model.DescriptionCopyAttribute.Reason",
            "Model.ItemCategory.Face()", "Model.RecordClauseFacts.LowerName",
            "Model.RecordClauseFacts.UpperName", "Model.SectionDataItem.NonSectionKind()", "Model.TierCIsland.Reason()",
            "Model.UsageFamilies.NoValueClauseRule()", "Model.UsagePhraseRule.AdmittedOn", "Model.UsagePhraseRule.Rule",
            "Model.UsagePhraseRule.Words", "Model.VariableLengthCompatibility.DynamicLengthOrVariableLengthGroup()",
            "Model.VariableLengthCompatibility.Mismatch()", "Model.VariableLengthCompatibility.PairRefusal()",
            "Model.VariableLengthCompatibility.Reason()",
            "Model.FileModel.BeyondAssign", "Model.FileModel.EntryShapeFindings", "Model.FileModel.EntryFace", "Model.FileModel.OrganizationFace()", "Model.OccursKey.Written",
            "Model.PictureClauseIdentity.Phrases()", "Model.RaisingTarget.Spelled", "Model.RecordKey.Face",
            "Model.RedefinesClass.RejectReason", "Model.SameClause.Written", "Model.SuppressWhenOperand.Written",
            // a file description clause as written, which the external connector's agreement diagnostic shows (kb/Work PB5362)
            "Model.FdClauseValue.Written",
            // how a diagnostic names an arithmetic mode's intermediate data item and its bounds (kb/Work PB194, PB2402)
            "Model.ArithmeticModes.IntermediateName()", "Model.ArithmeticModes.IntermediateExtremes()",
            // the --numeric-display option's spellings: the CLI's help and option error, and the listing's OPTIONS section
            // value; never emitted as code (kb/Work PB6172 moved the option type to compiler.model)
            "Model.NumericDisplayFormOption.OptionSpellings",
            // the construct-registry id a PICTURE shape's edition gate reports (COBOL0900), never emitted (kb/Work PB2421)
            "Model.PicInfo.ConstructId()",
            // how a diagnostic names a section and the TYPE / SAME AS subject that copied an item in (kb/Work PB6448 moved
            // both off the data binder; PB1629)
            "Model.EntrySectionWords.Words()", "Model.DataItem.ViaReference",
        ]),
        new(NeutralKind.IdentityKey,
        [
            "Model.DataItem.PointerRestrictionIdentity", "Model.PictureClauseIdentity.Key",
            // the corresponding external data item an external file's clauses name, compared across describers (kb/Work PB2418)
            // a value whose parts stay apart (kb/Work PB5888 review R1-1): the external record's externalized name and the
            // length-prefixed Key the run-time descriptor carries
            "Model.DataItem.ExternalizedRecordName()", "Model.ExternalDataItemIdentity.Record",
            // ... and the one ISO §2023:13.18.22.4 GR5 reading both that name and an FD's ExternalName are formed by (kb/Work PB2724)
            "Model.ExternalClauseName.Of()",
            "Model.ExternalDataItemIdentity.Key",
            // the run-unit storage an external record lies in, the Record part of that identity: an FD IS EXTERNAL file's
            // record-area cell, keyed FD::<file> for every describer of the file (kb/Work PB3212)
            "Model.DataItem.ExternalStorageName()", "Model.FileModel.ExternalAreaName()", "Model.FileModel.ExternalAreaPrefix",
            // an expansion's key and the labeled digests it is made of: compared for identity, written as attribute strings (kb/Work PB2104)
            "Model.ExpansionIdentity.Key", "Model.ExpansionIdentity.Parts",
            "Model.StrongTypeModel.EssentialCharacteristicsKey()", "Model.StrongTypeModel.AnalyzedProfileKey()",
            "Model.StrongTypeModel.TypeIdentityKey()", "Model.StrongTypeModel+TypeRestriction.Key",
            // the type-identity key's carrier text, one frozen switch compared across run units, never a printer's spelling (kb/Work PB6849)
            "Model.Carrier.KeyText",
            "Model.StrongTypeModel.ElementaryLayoutKey()", "Model.DynamicLengthStructure.DefinitionKey",
            "Model.DynamicLengthStructure.KeyOf()", "Model.ObjectRefDescriptor.Identity",
            // a method's dispatch key: the roster's identity of a method, compared, never emitted as C# (kb/Work PB2402)
            "Model.OoMethodSymbol.DispatchKey",
            // what a file description entry specifies in the clauses an external connector's entries agree in, compared across describers at compile time (kb/Work PB5300)
            "Model.FileModel.FdClauses", "Model.FdClauseValue.Value",
        ]),
    ],
    [
        // L4: a node names a storage member (an index cell, a data-address pointer, an ALTER field, a file's instance
        // key, a factory class) by text instead of carrying the symbol whose CLR name the backend reads.
        new("L4", ["PB3251"], ["Model.FileModel.InstanceKeyField"]),
        new("L4", [],
        [
            "Bound.BoundIndexRef.IndexField", "Bound.BoundSearch.IndexField", "Bound.SetIndexTarget.IndexField",
            "Model.IndexDeclaration.Cell", "Model.PositionIndexCell.Cell",
            "Model.PositionPointerDynBase.PointerField", "Model.PositionPointerOffset.PointerField",
            "Model.RedefinesClass.BasedPointerField", "Bound.BoundOdoExtent.BasedAddress",
            "Bound.BoundAlterEntry.AlterField", "Bound.BoundGoToAlterable.AlterField",
            "Bound.BoundSetObjectRef.SourceFactoryCs",
            // the storage tier's channels, cell backings and bridges and the linkage roots the emitter does not declare, each
            // naming a storage member by text: on the backend input since the frozen data binding replaced the binder on it
            // (DataBindResult, kb/Work PB2361), which measured them where the binder had hidden them
            "Model.StorageTierSlice.StaticRootFields", "Model.StorageTierSlice._staticRootFields",
            "Model.StorageTierSlice.StaticBasedBridgeAddrs", "Model.StorageTierSlice._staticBasedBridgeAddrs",
            "Model.StorageTierSlice.StaticAddressableCells", "Model.StorageTierSlice._staticAddressableCells",
            "Model.StorageTierSlice.StaticIndexCells", "Model.StorageTierSlice._staticIndexCells",
            "Model.StorageTierSlice.AddressableBackings", "Model.StorageTierSlice._addressableBackings",
            "Model.StorageTierSlice.BasedBridges", "Model.StorageTierSlice._basedBridges",
            "Model.StorageTierSlice.AddressableCellOf", "Model.StorageTierSlice._addressableCellOf",
            "Model.LinkageFacts.SuppressedRootFields", "Model.DataBindResult.CellLifetimes", "Model.DataBindResult.CellFieldsOf()",
            // the factory singleton field every class emits, named by text (in compiler.model since kb/Work PB2402)
            "Model.NamingConvention.FactoryInstanceField",
        ]),
        // L6: the binder still declared in the bound layer (its text members and the parse tree it returns), which the
        // edges file tolerates until StatementBinder moves to Binding/Procedure.
        new("L6", ["PB2347"],
        [
            "Bound.StatementBinder.FirstToken()", "Bound.StatementBinder.NestedCallables",
            "Bound.StatementBinder.Children()",
        ]),
        // L9: C# source text, runtime type and member spellings, and C# operators on the model and the bound tree.
        new("L9", ["PB3252"],
        [
            "Model.PicInfo.DefaultInitializer",
            "Model.ObjectRefDescriptor.ClrTypeName",
            "Model.OmittedProbe+Carrier.CarrierField",
            "Model.OmittedProbe+MethodFlag.FlagParam", "Model.DataItem.ListedFieldType",
            "Model.HostType.CsType",
        ]),
        new("L9", [],
        [
            // (kb/Work PB6490 removed BoundRelational.Op, BoundLogical.Op and BoundKeyedStart.Op: they carry the relation and the
            // logical operation as enums, which Lowering.Emit.CSharpOperators spells.)
            "Bound.BoundCodedSetClassCondition.Kind",
        ]),
    ]);
}
