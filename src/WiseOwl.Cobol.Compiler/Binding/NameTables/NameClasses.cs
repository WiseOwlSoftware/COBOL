// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>
/// ONE TOKEN PER IDENTIFIABLE NAME CLASS (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10), "Typed identification
/// is a token, not a union"; kb/Work PB6274): each is the class a position asks
/// <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/> for, with
/// the type its identification answers and the lookup of its table. A class whose name is identified by a typed funnel of its
/// own (a data-name, condition-name or index-name, a qualifiable name with a candidate set; a procedure-name, whose answer is the
/// sum <see cref="ProcedureIdentification"/>; an object-class-name or interface-name, the group tier's) has no token here:
/// <c>IdentificationAnswerDriftTests</c> holds every <see cref="NameClass"/> member to exactly one of the two.
/// </summary>
internal static class NameClasses
{
    // ---- one word of an element's tables ----------------------------------------------------------------------------------

    public static readonly NameClassOf<Model.CommunicationDescription> CommunicationDescription = new(NameClass.CommunicationDescription,
        NameReading.Word, static (t, _, key, _, _) => t.Entries.Entered(t.Communication.Named(key)));

    public static readonly NameClassOf<FileModel> File = new(NameClass.File,
        NameReading.Word, static (t, _, key, reach, _) => t.Entries.Entered(t.Files.FileNamed(key, reach)));

    public static readonly NameClassOf<ConstantDef> Constant = new(NameClass.Constant,
        NameReading.Word, static (t, _, key, _, _) => t.Entries.Entered(t.Constants.ConstantNamed(key)));

    public static readonly NameClassOf<Binding.ProgramPrototype> ProgramPrototype = new(NameClass.ProgramPrototype,
        NameReading.Word, static (t, _, key, _, _) => t.Entries.Entered(t.Prototypes.ProgramPrototypeNamed(key)));

    /// <summary>A DEBUG-ITEM register or member, answered as the place a reference reads.</summary>
    public static readonly NameClassOf<DebugRegisterPlace> DebugRegister = new(NameClass.DebugRegister,
        NameReading.Word, static (t, _, key, _, _) => t.DebugRegisters.Named(key));

    /// <summary>A type-name, answered as the type declaration's item, in the binder's active scope.</summary>
    public static readonly NameClassOf<DataItem> TypeName = new(NameClass.TypeName,
        NameReading.Word, static (t, _, key, _, _) => t.Entries.Entered(t.Types.TypeDeclarationNamed(key)));

    /// <summary>A CAPACITY register's candidate tables (no one entry: the set carries each candidate's).</summary>
    public static readonly NameClassOf<CapacityRegisterCandidates> CapacityRegister = new(NameClass.CapacityRegister,
        NameReading.Word, static (t, _, key, _, _) => (t.CapacityRegisters.CapacityRegisterNamed(key), default));

    /// <summary>A function-prototype-name, keyed by the word the &gt;&gt;COBOL-WORDS directive made of its token.</summary>
    public static readonly NameClassOf<FunctionPrototypeReference> FunctionPrototype = new(NameClass.FunctionPrototype,
        NameReading.FunctionWord, static (t, _, key, _, _) => t.Prototypes.FunctionPrototypeNamed(key));

    // ---- the configuration section's nine classes (a reference is a §2023:8.3.2.2 use of the word) ------------------------

    public static readonly NameClassOf<SwitchStatusName> SwitchCondition = new(NameClass.SwitchCondition,
        NameReading.ConfigurationWord, static (t, _, key, _, _) => t.Configuration.SwitchConditionNamed(key), UserWordKind.ConditionName);

    public static readonly NameClassOf<UserClassDef> ClassName = new(NameClass.ClassName,
        NameReading.ConfigurationWord, static (t, _, key, _, _) => t.Configuration.UserClassNamed(key), UserWordKind.ClassName);

    public static readonly NameClassOf<AlphabetDef> Alphabet = new(NameClass.Alphabet,
        NameReading.ConfigurationWord, static (t, _, key, _, _) => t.Configuration.AlphabetNamed(key), UserWordKind.AlphabetName);

    public static readonly NameClassOf<NationalAlphabetDef> NationalAlphabet = new(NameClass.NationalAlphabet,
        NameReading.ConfigurationWord, static (t, _, key, _, _) => t.Configuration.NationalAlphabetNamed(key), UserWordKind.AlphabetName);

    public static readonly NameClassOf<SymbolicCharacterName> SymbolicCharacter = new(NameClass.SymbolicCharacter,
        NameReading.ConfigurationWord, static (t, _, key, _, _) => t.Configuration.SymbolicCharacterNamed(key), UserWordKind.SymbolicCharacter);

    /// <summary>An ordering-name, answered as the literal of its ORDER TABLE clause.</summary>
    public static readonly NameClassOf<string> OrderingName = new(NameClass.OrderingName,
        NameReading.ConfigurationWord, static (t, _, key, _, _) => t.Configuration.OrderingNamed(key), UserWordKind.OrderingName);

    public static readonly NameClassOf<Model.DynamicLengthStructure> DynamicLengthStructure = new(NameClass.DynamicLengthStructure,
        NameReading.ConfigurationWord, static (t, _, key, _, _) => t.Configuration.DynamicLengthStructureNamed(key), UserWordKind.DynamicLengthStructureName);

    public static readonly NameClassOf<LocaleSymbol> Locale = new(NameClass.Locale,
        NameReading.ConfigurationWord, static (t, _, key, _, _) => t.Configuration.LocaleNamed(key), UserWordKind.LocaleName);

    /// <summary>A mnemonic-name, answered as its implementor-name row: this element's own, else the nearest container's.</summary>
    public static readonly NameClassOf<ImplementorName> Mnemonic = new(NameClass.Mnemonic,
        NameReading.ConfigurationWord, static (t, _, key, _, _) => t.Configuration.MnemonicNamed(key), UserWordKind.MnemonicName);

    // ---- the REPORT SECTION's classes, read from the written context -------------------------------------------------------

    public static readonly NameClassOf<ReportModel> Report = new(NameClass.Report,
        NameReading.Context, static (t, written, _, reach, _) => NameKeys.WordOf(written!) is { } key ? t.Entries.Entered(t.Reports.ReportNamed(key, reach)) : default);

    /// <summary>Every report group the reference may reach (the class's funnel words two or more).</summary>
    public static readonly NameClassOf<ReportCandidates<(ReportModel Report, ReportGroupModel Group)>> ReportGroup = new(NameClass.ReportGroup,
        NameReading.Context, static (t, written, _, reach, _) => (t.Reports.ReportGroupsNamed(written!, reach), default));

    /// <summary>Every sum counter the reference may reach within the report it is written in.</summary>
    public static readonly NameClassOf<ReportCandidates<(ReportModel Report, ReportSumFamily Family)>> SumCounter = new(NameClass.SumCounter,
        NameReading.Context, static (t, written, _, _, site) =>
            written is Core.DataReferenceContext dref ? (t.Reports.SumCountersReached(dref, site.Report), default) : default);

    /// <summary>A VARYING counter in scope where the name is written.</summary>
    public static readonly NameClassOf<ReportVaryingModel> ReportVarying = new(NameClass.ReportVarying,
        NameReading.Context, static (t, written, _, _, site) =>
            NameKeys.WordOf(written!) is { } key && site.Varyings is { } varyings
                && ReportNames.VaryingCounterNamed(key, varyings) is { } counter ? (counter, t.Reports.VaryingCounterEntry(counter)) : default);

    public static readonly NameClassOf<ReportCandidates<DataBinder.ReportEntryLocation>> ReportEntry = new(NameClass.ReportEntry,
        NameReading.Context, static (t, written, _, _, _) =>
            written is Core.DataReferenceContext dref ? (t.Reports.ReportEntriesWritten(dref), default) : default);

    public static readonly NameClassOf<ReportCandidates<ReportEntryFamily>> ReportSumOperand = new(NameClass.ReportSumOperand,
        NameReading.Context, static (t, written, _, _, _) =>
            written is Core.DataReferenceContext dref ? (t.Reports.RolledEntriesNamed(dref), default) : default);
}
