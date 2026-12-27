// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Cst;

using Core = CobolParserCore;

/// <summary>The one reader of a level-number's value. Every grammar arm that spells a level-number (a data
/// description entry, a report group entry, a screen entry, a constant entry) writes it as <c>levelNumber : INTEGERLIT</c>, and every
/// stage after <c>LevelNumberPass</c> asks its value here, never by parsing the token text itself: separate readers would give different
/// answers for one spelling (0, -1 or null on a failed parse, or a comparison of the text with "66" and "88", so <c>088</c> would be no
/// condition-name to one while the data binder binds it as one).
/// <para>The answer is the value of the digit run: <c>088</c> is 88. Whether that spelling is a level-number is
/// <c>LevelNumberPass</c>'s question (§2023:8.3.2.2.13 and §2023:13.18.33.3 SR3 allow one or two digits), asked once where every
/// level-number passes; it reports the three-digit spelling and the binder goes on with the value, so every later stage agrees
/// with the binder. A digit run too long for an <see cref="int"/>, which the same pass refuses as out of range, and an absent
/// level-number answer null, and each caller states what an entry with no usable level-number is to it.</para></summary>
public static class LevelNumberCst
{
    /// <summary>The level-number's value, or null when <paramref name="ln"/> is absent or its digits exceed an <see cref="int"/>.</summary>
    public static int? Value(this Core.LevelNumberContext? ln) => ln is null ? null : ValueOf(ln.GetText());

    private static int? ValueOf(string digits) => int.TryParse(digits, System.Globalization.NumberStyles.None,
        System.Globalization.CultureInfo.InvariantCulture, out int n) ? n : null;

    /// <summary>Is the number written a level-number at all: 1 through 49, or one of the special level-numbers 66, 77 and 88
    /// (§2023:13.18.33.1)? A number that is none (<c>50</c>, <c>78</c>, <c>00</c>, a digit run beyond an int) states no place in a hierarchy, so the
    /// binders give its entry a place that says nothing about the entries around it.</summary>
    public static bool IsLevelNumber(this Core.LevelNumberContext? ln) => IsLevel(ln.Value());

    /// <summary><see cref="IsLevelNumber(Core.LevelNumberContext?)"/> of an integer no entry has taken yet, spelled as a level-number is
    /// (<see cref="IsWrittenAsALevelNumber"/>).</summary>
    public static bool IsLevelNumber(string digits) => IsWrittenAsALevelNumber(digits) && IsLevel(ValueOf(digits));

    private static bool IsLevel(int? value) => value is >= 1 and <= 49 or 66 or 77 or 88;

    /// <summary>Is the digit run <paramref name="digits"/> written as a level-number is: "expressed as a one-digit or two-digit number"
    /// (§2023:8.3.2.2.13)? <c>LevelNumberPass</c> asks it of every entry's level-number, and the parse's error recovery of an integer that
    /// may be the next entry's.</summary>
    public static bool IsWrittenAsALevelNumber(string digits) => digits.Length <= 2;

    /// <summary>The report group description entries of <paramref name="rd"/>: those whose level-number is 1 through 49 (§2023:13.18.33.3 SR4). An
    /// entry of any other level-number is COBOL1746's and takes no place in the report group's hierarchy: counted, it would make the entry
    /// before it a group.</summary>
    public static Core.ReportGroupEntryContext[] ReportGroupEntries(this Core.ReportDescriptionEntryContext rd) =>
        System.Array.FindAll(rd.reportGroupEntry(), IsReportGroupEntry);

    /// <summary>Has <paramref name="entry"/> a level-number the report section admits (<see cref="ReportGroupEntries"/>)?</summary>
    public static bool IsReportGroupEntry(this Core.ReportGroupEntryContext entry) => entry.levelNumber().Value() is >= 1 and <= 49;

    /// <summary>Is an entry of no level-number the report section admits written below <paramref name="entry"/>, before the next entry of its level
    /// or a higher one? A rule that requires an entry of some kind below it stands down then: the refused entry may be that one.</summary>
    public static bool HasRefusedEntryBelow(this Core.ReportGroupEntryContext entry)
    {
        var entries = ((Core.ReportDescriptionEntryContext)entry.Parent).reportGroupEntry();
        for (int i = System.Array.IndexOf(entries, entry) + 1; i < entries.Length; i++)
        {
            if (!entries[i].IsReportGroupEntry()) return true;
            if (entries[i].levelNumber().Value() <= entry.levelNumber().Value()) return false;
        }
        return false;
    }
}
