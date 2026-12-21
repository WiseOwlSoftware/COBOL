// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE RULE THAT AN INDEX-NAME IS NOT AN IDENTIFIER, IN THE EDITION IN FORCE (kb/Work PB4950): every COBOL1637 message
/// (an index-name in an identifier or arithmetic position) cites <see cref="NotAnIdentifier"/> and <see cref="Contexts"/>
/// through <see cref="EditionInfo.Cite"/>, so a program compiled at <c>--std 85</c> reads the 1985 rule and one compiled
/// later reads the rule of its own edition (§2002:8.4.2.1.1 and §2002:13.16.36.2 SR7, §2014:8.4.2.1.1 and §2014:13.18.38.2 SR7, §2023:8.4.3.1.2 and §2023:13.18.38.3 SR7). The ONE place the wordings are written.
/// <para>The 1985 rule is §1985:VI.5.8.3 SR13: the index-name "not being data, cannot be associated with any data
/// hierarchy"; the 1985 standard names no closed list of contexts, so the contexts arm cites its formats, not a rule.</para>
/// </summary>
internal static class IndexNameRule
{
    /// <summary>Why an index-name is no identifier (without the "ISO " lead-in).</summary>
    public static string NotAnIdentifier(this EditionInfo edition) =>
        edition.Cite("§1985:VI.5.8.3 SR13", "§2023:8.4.3.1.2", "§2002:8.4.2.1.1", "§2014:8.4.2.1.1");

    /// <summary>The source of the contexts an index-name may appear in (without the "ISO " lead-in): §2023:13.18.38.3 SR7
    /// closes the list from COBOL-2002 on; the 1985 text gives none (§1985:VI.5.8.3 SR13 only says an index-name is not
    /// data), so at 85 this is the formats, never a rule claiming a closed list.</summary>
    public static string Contexts(this EditionInfo edition) =>
        edition.Cite("the formats of the 1985 standard", "§2023:13.18.38.3 SR7", "§2002:13.16.36.2 SR7", "§2014:13.18.38.2 SR7");

    /// <summary>The subject-and-verb that opens "... an index-name only as a subscript, ...": the rule that admits it from
    /// COBOL-2002 on, the formats that show it at 85. Each later edition's arm names its own rule through <see cref="Contexts"/>.</summary>
    public static string AdmitsIndexNameOnly(this EditionInfo edition)
    {
        string admits = $"{edition.Contexts()} admits an index-name only";
        return edition.Cite("the formats of the 1985 standard show an index-name only", admits, y2002: admits, y2014: admits);
    }

    /// <summary>The rule that makes a reference-modification leftmost-position and length arithmetic expressions (without the
    /// "ISO " lead-in): §1985:IV.4.3.8.4.3 SR2 at 85, §2023:8.4.3.3.3 SR4 later. It is not the OCCURS rule
    /// of <see cref="NotAnIdentifier"/>, which says nothing of reference modification.</summary>
    public static string ReferenceModificationBounds(this EditionInfo edition) =>
        edition.Cite("§1985:IV.4.3.8.4.3 SR2", "§2023:8.4.3.3.3 SR4", "§2002:8.4.2.3.2 SR4", "§2014:8.4.2.3.2 SR4");

    /// <summary>The clause of the COBOL1637 reference-modification message that says why the bound is outside the positions
    /// an index-name may take. From COBOL-2002 on the standard closes a list (<see cref="Contexts"/>: five
    /// contexts); the 1985 text gives none, so at 85 the clause says only what its formats show, and claims no count.</summary>
    public static string ReferenceModificationContext(this EditionInfo edition) =>
        edition.Cite(
            "the formats of the 1985 standard show an index-name only as a subscript, in PERFORM/SEARCH VARYING, in SET "
                + "and in a relation condition, and a reference-modification leftmost-position/length is none of these",
            $"a reference-modification leftmost-position/length is not one of {edition.Contexts()}'s five contexts (a "
                + "subscript, PERFORM/SEARCH VARYING, SET, a relation condition)", y2002: EditionInfo.Unswept, y2014: EditionInfo.Unswept);

    /// <summary>Why an index-name is no operand of an arithmetic expression (without the "ISO " lead-in); the message follows it with <see cref="AdmitsIndexNameOnly"/>.</summary>
    public static string NotArithmetic(this EditionInfo edition) =>
        edition.Cite("§1985:VI.5.8.3 SR13", "§2023:8.8.1.1 names no index-names", "§2002:8.8.1 names no index-names", "§2014:8.8.1 names no index-names");
}
