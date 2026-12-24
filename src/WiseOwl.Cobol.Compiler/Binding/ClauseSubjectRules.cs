// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ <b>THE CLAUSE-SUBJECT RULES — what a clause's SUBJECT must be, asked of its analyzed PICTURE and usage profile</b>.
/// Each rule is a function of a <see cref="PicInfo"/> and the edition and reads no binder state, so it is
/// a static type of its own and every asker reaches it without the data binder: the data description entry's post-forest
/// screen (<see cref="Passes.CheckClauseSubjectsPass"/>, <see cref="Passes.CheckSignClausesPass"/>) and the report group
/// description entry's walk (<c>ReportEntryBinder.BindReportEntry</c>) ask the same function, so the two entry kinds
/// cannot hold different readings of one rule. Each returns the diagnostic's words when the subject breaks the rule, else
/// null; the asker reports it and drops the clause.
/// </summary>
internal static class ClauseSubjectRules
{
    /// <summary>The BLANK WHEN ZERO clause's subject rules (§2023:13.18.8.3 SR1, SR2; §1985:VI.5.4.3 SR1, SR2): a numeric or
    /// numeric-edited item of usage display (or national, from 2002).</summary>
    public static string? BlankWhenZeroViolation(PicInfo pic, EditionInfo edition)
    {
        if (pic.Category is not (PicCategory.Numeric or PicCategory.NumericEdited))
            return edition.Cite(
                    "the BLANK WHEN ZERO clause can be specified only for an elementary item whose PICTURE is specified as numeric or "
                    + "numeric edited (§1985:VI.5.4.3 SR1)",
                    "the BLANK WHEN ZERO clause may be specified only for an elementary item described by its picture "
                    + "character-string as category numeric-edited or as numeric without the picture symbol 'S' (ISO §2023:13.18.8.3 SR1)",
                y2002: "the BLANK WHEN ZERO clause may be specified only for an elementary item described by its picture "
                    + "character-string as category numeric-edited or as numeric without the picture symbol 'S' (ISO §2002:13.16.8.2 SR1)",
                y2014: "the BLANK WHEN ZERO clause may be specified only for an elementary item described by its picture "
                    + "character-string as category numeric-edited or as numeric without the picture symbol 'S' (ISO §2014:13.18.8.2 SR1)")
                + $" — this item is of category {ItemCategory.CategoryName(pic)}";
        if (!UsageFamilies.IsDisplayOrNational(pic.Usage))
            return edition.Cite(
                    "the numeric or numeric edited data description entry to which the BLANK WHEN ZERO clause applies must be described, "
                    + "either implicitly or explicitly, as USAGE IS DISPLAY (§1985:VI.5.4.3 SR2)",
                    "the subject of a BLANK WHEN ZERO clause shall be implicitly or explicitly described as usage display or usage "
                    + "national (ISO §2023:13.18.8.3 SR2)",
                y2002: "the subject of a BLANK WHEN ZERO clause shall be implicitly or explicitly described as usage display or usage "
                    + "national (ISO §2002:13.16.8.2 SR2)",
                y2014: "the subject of a BLANK WHEN ZERO clause shall be implicitly or explicitly described as usage display or usage "
                    + "national (ISO §2014:13.18.8.2 SR2)")
                + $" — this item's usage is {UsageFamilies.UsageWord(pic.Usage)}";
        return null;
    }

    /// <summary>§1985:VI.5.14.3 SR6 — "The BLANK WHEN ZERO, JUSTIFIED, PICTURE, SYNCHRONIZED, and VALUE clauses must not
    /// be specified for data items whose usage is INDEX." The other four are refused at every edition (a usage-INDEX item
    /// has no category either of them admits, and its PICTURE and VALUE are barred by their own rules); SYNCHRONIZED is the
    /// one that was not, because the 2002 and later texts state no usage exclusion for it and leave an index item's alignment
    /// to the implementor (§2002:13.16.58.3 GR9). So the rule is asked of the edition; the usage is the
    /// item's, written or inherited (§1985:VI.5.14.4 GR1).</summary>
    public static string? SynchronizedViolation(PicInfo pic, EditionInfo edition) =>
        !edition.IndexItemMayBeSynchronized && pic.Usage is Usage.Index
            ? "the SYNCHRONIZED clause must not be specified for a data item whose usage is INDEX (§1985:VI.5.14.3 SR6: "
                + "\"The BLANK WHEN ZERO, JUSTIFIED, PICTURE, SYNCHRONIZED, and VALUE clauses must not be specified for data items "
                + "whose usage is INDEX\")"
            : null;

    /// <summary>The JUSTIFIED clause's subject rule (§2023:13.18.32.3 SR3; §1985:VI.5.6.3 SR3): an alphabetic, alphanumeric,
    /// boolean or national item.</summary>
    public static string? JustifiedViolation(PicInfo pic, EditionInfo edition)
    {
        // COBOL-85 states the index data item's refusal as a rule of its own; from 2002 the closed list of categories refuses it.
        if (pic.Usage is Usage.Index && !edition.HasClassNational)
            return "the JUSTIFIED clause must not be specified for an index data item (§1985:VI.5.6.3 SR4)";
        if (pic.Category is not (PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean)
            || pic.EditMask is not null)
            return "the JUSTIFIED clause " + edition.Choose(
                    "cannot be specified for any data item described as numeric or for which editing is specified",
                    "may be specified only for a data item whose category is alphabetic, alphanumeric, boolean, or national")
                + $" ({edition.CiteRule("§1985:VI.5.6.3 SR3", "§2023:13.18.32.3 SR3",
                    y2002: "§2002:13.16.30.2 SR3",
                    y2014: "§2014:13.18.32.2 SR3")}) — this item is of category "
                + ItemCategory.CategoryName(pic);
        return null;
    }

    /// <summary>⛔ THE ONE ELEMENTARY-SUBJECT TEST for the SIGN clause, read by the data description entry
    /// (<see cref="CheckSignClausesPass.Run"/>) and the report group description entry (<c>ReportEntryBinder.BindReportEntry</c>) alike:
    /// SR1's first two bullets are one test — "a numeric … entry whose picture character-string contains the
    /// symbol 'S'" — and SR2 names "an elementary item" of either kind. Null when legal, or when the entry's
    /// PICTURE was itself refused (a recovery profile answers no question about the source).</summary>
    /// <param name="pic">The entry's analyzed PICTURE / usage profile, its usage already inherited.</param>
    /// <param name="pictureText">The picture character-string the entry WROTE (null when none).</param>
    /// <param name="entryKind">"data description entry" / "report group description entry", for the message.</param>
    /// <param name="reportGroup">Whether the entry is a report group description entry: COBOL-85 states the two rules once for the
    /// Nucleus's data description entry (§1985:VI.5.12.3) and once for the Report Writer's (§1985:XIII.3.17.3), and the message
    /// cites the one of the entry's own module.</param>
    public static string? SignClauseElementaryDefect(PicInfo? pic, string? pictureText, string entryKind, EditionInfo edition,
        bool reportGroup)
    {
        if (pic is null || pic.IsRecovery) return null;
        // SR1 — the PICTURE character-string describes a signed numeric item, and it was WRITTEN (a PICTURE-less signed
        // usage such as BINARY-LONG SIGNED or FLOAT-LONG has no character-string to hold an S). The rule asks the PICTURE,
        // not the item's category: at --std 85 BLANK WHEN ZERO makes PIC S9(5) numeric edited (§1985:VI.5.4.4 GR2) and the
        // PICTURE still contains the 'S', and Table 1 of §1985:XIII.3.9.3 SR11 marks SIGN and BLANK WHEN ZERO permitted
        // together. The 2002 and later texts refuse that PICTURE under the BLANK WHEN ZERO rule first.
        if (!pic.PictureIsSignedNumeric || pictureText is null)
            return $"the SIGN clause may be specified for an elementary {entryKind} only when it is numeric and its "
                + $"picture character-string contains the symbol 'S' ({edition.CiteRule(reportGroup ? "§1985:XIII.3.17.3 SR1" : "§1985:VI.5.12.3 SR1", "§2023:13.18.52.3 SR1",
                    y2002: "§2002:13.16.50.2 SR1",
                    y2014: "§2014:13.18.52.2 SR1")}) — this entry "
                + (pictureText is null
                    ? $"has no PICTURE clause (USAGE {UsageFamilies.UsageWord(pic.Usage)})"
                    : pic.Category is PicCategory.Numeric
                        ? $"is numeric but PICTURE {pictureText} has no 'S'"
                        : $"is of category {ItemCategory.CategoryName(pic)} (PICTURE {pictureText})");
        // SR2 — the usage of the elementary subject, written or inherited (§2023:13.18.60.4 GR1).
        if (pic.Usage is not (Usage.Display or Usage.National))
            return "the usage of an elementary item for which the SIGN clause is specified shall be "
                + edition.Cite("display", "display or national", y2002: "display or national", y2014: "display or national") + " ("
                + edition.CiteRule(reportGroup ? "§1985:XIII.3.17.3 SR2" : "§1985:VI.5.12.3 SR2", "§2023:13.18.52.3 SR2",
                    y2002: "§2002:13.16.50.2 SR2",
                    y2014: "§2014:13.18.52.2 SR2")
                + $") — this entry's usage is {UsageFamilies.UsageWord(pic.Usage)}";
        return null;
    }
}
