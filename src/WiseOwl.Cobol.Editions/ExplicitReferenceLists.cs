// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>The three USAGE syntax rules that list the only places a data item may be referenced explicitly, each stated here
/// once: an index data item (§1985:VI.5.14.3 SR5; §2023:13.18.60.3 SR10), a data-pointer (SR9) and a program-pointer (SR8).
/// The words are the rule's own, without quotation marks or full stop; the <c>...Rule</c> members put the text of the edition
/// in force in quotes and name its clause. No such list is printed for a function-pointer or a message-tag data item.</summary>
public static class ExplicitReferenceLists
{
    /// <summary>The index list of COBOL-85 (§1985:VI.5.14.3 SR5).</summary>
    public const string Index1985 =
        "An index data item can be referenced explicitly only in a SEARCH or SET statement, a relation condition, the USING "
        + "phrase of a Procedure Division header, or the USING phrase of a CALL statement";

    /// <summary>The index list from COBOL-2002 on (§2023:13.18.60.3 SR10).</summary>
    public const string Index =
        "An index data item may be referenced explicitly only in a SEARCH or SET statement, a relation condition, an intrinsic "
        + "function argument, an inline method invocation argument, the USING phrase of a procedure division header, or the "
        + "USING phrase of a CALL or INVOKE statement";

    /// <summary>The data-pointer list (§2023:13.18.60.3 SR9).</summary>
    public const string DataPointer =
        "A data-pointer data item may be referenced explicitly only in a CALL statement, an INITIALIZE statement, an INVOKE "
        + "statement, a SET statement, a relation condition, a procedure division header, the argument list of an inline "
        + "invocation of a method, as an argument in a function-identifier, in the RETURNING phrase of an ALLOCATE statement, "
        + "or in a FREE statement";

    /// <summary>The program-pointer list (§2023:13.18.60.3 SR8).</summary>
    public const string ProgramPointer =
        "A program-pointer data item may be referenced explicitly only in a CALL statement, an INITIALIZE statement, an INVOKE "
        + "statement, a SET statement, a relation condition, a procedure division header, the argument list of an inline "
        + "invocation of a method, and as an argument in a function-identifier";

    /// <summary>The index rule of the edition in force, quoted and cited.</summary>
    public static string IndexDataItemRule(this EditionInfo edition) =>
        edition.Cite(
            "\"" + Index1985 + "\" (§1985:VI.5.14.3 SR5)",
            "\"" + Index + "\" (ISO §2023:13.18.60.3 SR10)",
            y2002: "\"" + Index + "\" (ISO §2002:13.16.58.2 SR9)",
            y2014: "\"" + Index + "\" (ISO §2014:13.18.60.2 SR10)");

    /// <summary>The data-pointer rule of the edition in force, quoted and cited.</summary>
    public static string DataPointerRule(this EditionInfo edition) =>
        "\"" + DataPointer + "\" ("
        + EditionInfo.Designated(edition.CiteFrom2002("§2002:13.16.58.2 SR8", "§2023:13.18.60.3 SR9", y2014: "§2014:13.18.60.2 SR9")) + ")";

    /// <summary>The program-pointer rule of the edition in force, quoted and cited.</summary>
    public static string ProgramPointerRule(this EditionInfo edition) =>
        "\"" + ProgramPointer + "\" ("
        + EditionInfo.Designated(edition.CiteFrom2002("§2002:13.16.58.2 SR7", "§2023:13.18.60.3 SR8", y2014: "§2014:13.18.60.2 SR8")) + ")";
}
