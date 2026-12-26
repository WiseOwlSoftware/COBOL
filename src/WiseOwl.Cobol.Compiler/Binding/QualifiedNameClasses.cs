// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Compiler.Binding.ReportSection;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ ONE ROW PER §2023:8.4.2.2.2 QUALIFIED-NAME FORMAT — the resolution each routes through, so the uniqueness
/// obligation ISO §2023:8.4.2.2.3 SR1 places on EVERY user-defined name ("For each non unique user-defined name that is
/// explicitly referenced, uniqueness shall be established through a sequence of qualifiers that precludes any
/// ambiguity of reference") has a named enforcement site per name class, or a named reason there is none.
///
/// <para>WHY A REGISTER. The rule was enforced class by class, and one class was never done: index-names had no
/// candidate set at all, so two tables' <c>INDEXED BY IX</c> silently shared one cell and the Format-3 spelling
/// that disambiguates them was "not defined". A name class added by a later edition must not be able to repeat
/// that: <c>QualifiedNameClassDriftTests</c> reads the format list out of the standard's §2023:8.4.2.2.2 text and fails
/// when a format has no row here, when a row names a format the standard does not print, or when a row's
/// resolution member does not exist.</para></summary>
internal static class QualifiedNameClasses
{
    /// <summary>How a format's references are judged.</summary>
    internal enum Disposition
    {
        /// <summary>References are resolved and counted at the named member.</summary>
        Resolved,
        /// <summary>No reference can reach resolution: the facility that declares the name is refused by name at the
        /// named member (a DECLINED optional module or processor-dependent element).</summary>
        Declined,
    }

    /// <summary>One §2023:8.4.2.2.2 format: its printed name, the member that owns its resolution (or decline), the rule that
    /// member enforces, and the OTHER resolutions of names written in the format, each of which hands its candidate set to the one
    /// §2023:8.4.2.2.3 SR1 verdict (<see cref="VerdictSites"/>).</summary>
    internal sealed record Row(string Format, Disposition Disposition, Type Owner, string Member, string Rule,
        IReadOnlyList<VerdictSite>? VerdictSites = null);

    /// <summary>A resolution of a name class written in a row's format that counts its own candidates — a report group or a sum
    /// counter is a qualified-data-name (§2023:8.4.2.2.2 Format 1) resolved before, or instead of, the ordinary data-name lookup —
    /// and hands them to <see cref="ReferenceUniqueness.UniqueOrReportAmbiguous{T}"/>, never wording or disposing of an ambiguity itself.
    /// <c>QualifiedNameClassDriftTests</c> holds each named member to existing and to calling the verdict.</summary>
    internal sealed record VerdictSite(Type Owner, string Member, string NameClass);

    internal static readonly IReadOnlyList<Row> All =
    [
        new("qualified-data-name", Disposition.Resolved, typeof(SymbolTable), "DataNameCandidates",
            "§2023:8.4.2.2.3 SR1 + SR4 — counted by ReferenceUniqueness.UniqueOrReportAmbiguous (data division) and "
            + "NameResolution.ReportUnidentified (procedure division)",
            [
                new(typeof(ReportGroupResolution), "Resolve", "a report group (GENERATE, USE BEFORE REPORTING, SUM UPON)"),
                new(typeof(CounterResolver), "SumCounterFamilyFor", "a sum counter, beside the data items of its spelling"),
                new(typeof(ReportItemReferences), "SumCounterOperand85", "a sum counter as a COBOL-85 data division clause operand"),
                new(typeof(ReportSumResolver), "ScreenRolledAddend", "a report section entry as a SUM clause's data-name-1"),
            ]),
        new("qualified-condition-name", Disposition.Resolved, typeof(ConditionBinder), "ConditionOf",
            "§2023:8.4.2.2.3 SR1 + SR5"),
        new("qualified-index-name", Disposition.Resolved, typeof(NameResolution), "ResolveIndexName",
            "§2023:8.4.2.2.3 SR1 + SR6 — counted by ReferenceUniqueness.UniqueOrReportAmbiguous (kb/Work PB919)"),
        new("qualified-procedure-name", Disposition.Resolved, typeof(ProcedureNames), "ProcedureNamed",
            "§2023:8.4.2.2.3 SR1 + SR7"),
        new("qualified-screen-name", Disposition.Resolved, typeof(ScreenSection.ScreenScope), "Resolve",
            "§2023:8.4.2.2.3 SR1 — the screen items a qualified-screen-name names; ScreenStatementBinder refuses none and several"),
        new("qualified-record-key-name", Disposition.Resolved, typeof(FileNames), "RecordKeyNamesOf",
            "§2023:8.4.2.2.3 SR1 — every file's record-key-names (Format 6: one file-name qualifier) and the data-name reading "
            + "are one KeyNameReading set, counted by ReferenceUniqueness.UniqueOrReportAmbiguous (kb/Work PB1099)"),
        new("qualified-linage-counter", Disposition.Resolved, typeof(CounterResolver), "LinageFileOf",
            "§2023:8.4.2.2.3 SR8"),
        new("qualified-report-counter", Disposition.Resolved, typeof(CounterResolver), "ReportOf",
            "§2023:8.4.2.2.3 SR9 + SR10"),
    ];
}
