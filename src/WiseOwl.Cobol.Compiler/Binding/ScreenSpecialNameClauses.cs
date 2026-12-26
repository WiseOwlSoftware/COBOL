// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The SPECIAL-NAMES clauses <c>CURSOR IS data-name-1</c> and <c>CRT STATUS IS data-name-2</c> of one source unit (ISO §2023:12.3.7;
/// docs/rearchitecture/DESIGN-screen-facility.md section 2.7) and the data items they name. The paragraph is walked before any data
/// item is declared, so <see cref="Write"/> keeps the clause and <see cref="Resolve"/> names its item once the unit's data division is
/// bound, judging it by the clause's syntax rules: the item's description (§2023:12.3.7.3 SR29 for data-name-1, SR30 for data-name-2)
/// and the GLOBAL clause of a program that contains programs (SR4). A contained program shares its container's instance
/// (<c>ConfigurationStep</c>), so its ACCEPT screen statements store into the container's two items.
/// <para>The class definition's outer level may write neither clause (SR1); that placement rule is <see cref="OoEnvironmentRules"/>'s.</para>
/// </summary>
internal sealed class ScreenSpecialNameClauses
{
    /// <summary>The unit whose SPECIAL-NAMES paragraph writes the clauses, which alone resolves them; null when no clause is written.</summary>
    private DataBinder? _writer;
    private Core.CursorClauseContext? _cursorClause;
    private Core.CrtStatusClauseContext? _crtStatusClause;

    /// <summary>Data-name-1 of the CURSOR clause, the cursor locator (§2023:9.2.5), or null: no clause, or a clause the rules refuse.</summary>
    public DataItem? Cursor { get; private set; }

    /// <summary>Data-name-2 of the CRT STATUS clause, which receives the CRT status (§2023:9.2.3), or null.</summary>
    public DataItem? CrtStatus { get; private set; }

    /// <summary>Keep a clause that <paramref name="unit"/>'s own SPECIAL-NAMES paragraph writes. The unit stops sharing the clauses it
    /// inherited: a factory and an instance definition each write their own (§2023:12.3.7.3 SR2).</summary>
    public static void Write(DataBinder unit, Core.CursorClauseContext? cursor, Core.CrtStatusClauseContext? crtStatus)
    {
        var slice = unit.State.Configuration;
        if (!ReferenceEquals(slice.ScreenClauses._writer, unit)) slice.ScreenClauses = new ScreenSpecialNameClauses { _writer = unit };
        var clauses = slice.ScreenClauses;
        if (cursor is not null) clauses._cursorClause ??= cursor;
        if (crtStatus is not null) clauses._crtStatusClause ??= crtStatus;
    }

    /// <summary>Drop the clauses <paramref name="unit"/> wrote: the outer level of a class definition may write neither
    /// (§2023:12.3.7.3 SR1), so it names no item.</summary>
    public static void Discard(DataBinder unit) => unit.State.Configuration.ScreenClauses = new();

    /// <summary>Name the two data items and judge them by the clause's syntax rules. Only the unit that writes the clauses does
    /// anything here; a unit that shares them reads what its container resolved.</summary>
    public static void Resolve(DataBinder unit)
    {
        var clauses = unit.State.Configuration.ScreenClauses;
        if (!ReferenceEquals(clauses._writer, unit)) return;
        var edition = unit.Edition;
        if (clauses._cursorClause is { } cursorClause)
            clauses.Cursor = ItemOf(unit, cursorClause.dataReference(), "CURSOR",
                "an ACCEPT screen statement stores the position of the cursor in the item the CURSOR clause names ("
                    + edition.Edition.CiteRuleFrom2002("§2002:14.8.1.3 GR23", "§2023:14.9.1.4 GR23", "§2014:14.9.1.3 GR23") + ")",
                CursorFault, DiagnosticCatalog.CursorClauseItem, Sr(edition.Edition, 29, 25),
                "Data-name-1 shall be described in the working-storage or local-storage section as either an elementary unsigned "
                + "integer of 6 digits described implicitly or explicitly as usage display, or an alphanumeric group item consisting of two "
                + "elementary unsigned integers of 3 digits described implicitly or explicitly as usage display");
        if (clauses._crtStatusClause is { } crtClause)
            clauses.CrtStatus = ItemOf(unit, crtClause.dataReference(), "CRT STATUS",
                "an ACCEPT screen statement stores the CRT status in the item the CRT STATUS clause names ("
                    + edition.Edition.CiteFrom2002("§2002:9.2.3", "§2023:9.2.3", "§2014:9.2.3") + ")",
                CrtStatusFault, DiagnosticCatalog.CrtStatusClauseItem, Sr(edition.Edition, 30, 26),
                "Data-name-2 shall be described in the working-storage or local-storage section as an alphanumeric data item 4 "
                + "characters in length");
    }

    /// <summary>"§edition:clause SRn" of the SPECIAL-NAMES paragraph: the rule is numbered <paramref name="number"/> in 2014 and
    /// 2023 and <paramref name="number2002"/> in 2002.</summary>
    private static string Sr(EditionInfo edition, int number, int number2002) =>
        edition.CiteRuleFrom2002($"§2002:12.2.6.2 SR{number2002}", $"§2023:12.3.7.3 SR{number}", $"§2014:12.3.6.2 SR{number}");

    /// <summary>The item one clause names, or null after a report: the name resolves to one data item (§2023:8.4.2.2), which meets
    /// the clause's description rule and, in a program that contains programs, is GLOBAL (SR4).</summary>
    private static DataItem? ItemOf(DataBinder unit, Core.DataReferenceContext reference, string clause, string stored,
        Func<DataItem, EditionInfo, string?> fault, DiagnosticDescriptor descriptor, string rule, string ruleText)
    {
        var edition = unit.Edition;
        DiagnosticCursor at;
        using (edition.At(reference)) at = edition.Cursor;
        var written = unit.DataNameOperands.ClauseDataName(reference, clause, "");
        if (unit.DataNameOperands.ResolveClauseOperand(written, clause, at, out bool _, stored: stored) is not { } item) return null;
        using var here = edition.At(reference);
        if (fault(item, edition.Edition) is { } why)
        {
            edition.Error(descriptor, $"{clause} '{written.Written}' {why}. {ruleText} ({rule})");
            return null;
        }
        if (unit.UnitContainsPrograms && !item.IsGlobalName)
        {
            edition.Error(DiagnosticCatalog.ScreenSpecialNameNotGlobal, $"{clause} '{written.Written}' is not described with the GLOBAL "
                + "clause, and this program contains a program, whose ACCEPT screen statements store into the same item. In a program "
                + "definition, data-name-1 and data-name-2 shall be described with the GLOBAL clause if the program definition contains "
                + $"one or more program definitions ({Sr(edition.Edition, 4, 4)})");
            return null;
        }
        return item;
    }

    private static string? SectionFault(DataItem item) =>
        item.Section is EntrySection.WorkingStorage or EntrySection.LocalStorage ? null
        : item.Section is { } section ? $"is described in the {section.Words()}" : "is described in no section of the data division";

    /// <summary>An unsigned integer of <paramref name="digits"/> digits of usage display.</summary>
    private static bool IsUnsignedDisplayInteger(DataItem item, int digits) =>
        item.Pic is { IsUnscaledInteger: true, Signed: false, Usage: Usage.Display } pic && pic.Digits == digits;

    /// <summary>Which part of SR29 the CURSOR item breaks, as the phrase the diagnostic prints; null when it meets the rule.</summary>
    private static string? CursorFault(DataItem item, EditionInfo edition)
    {
        if (SectionFault(item) is { } section) return section;
        if (item.IsElementary)
            return IsUnsignedDisplayInteger(item, 6) ? null : "is an elementary item that is not an unsigned integer of 6 digits of usage display";
        if (item.GroupUsage is not GroupUsage.None) return "is a group that is not an alphanumeric group item";
        return item.Children.Count == 2 && item.Children.All(child => child.IsElementary && IsUnsignedDisplayInteger(child, 3))
            ? null
            : "is a group that does not consist of two elementary unsigned integers of 3 digits of usage display";
    }

    /// <summary>Which part of SR30 the CRT STATUS item breaks; null when it meets the rule.</summary>
    private static string? CrtStatusFault(DataItem item, EditionInfo edition) =>
        SectionFault(item) is { } section ? section
        : !ItemCategory.IsAlphanumeric(item, edition) ? $"is {ItemCategory.Face(item, edition)}, not an alphanumeric data item"
        : RecordTree.HasOdoOnOrBeneath(item) ? "is a group whose size an OCCURS DEPENDING ON clause varies, not an item 4 characters in length"
        : item.ByteWidth != 4 ? $"is {item.ByteWidth} character position{(item.ByteWidth == 1 ? "" : "s")} long, not 4"
        : null;
}
