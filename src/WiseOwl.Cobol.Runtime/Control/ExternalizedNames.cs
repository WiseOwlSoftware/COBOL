// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The formation and mapping rules of a name externalized to the operating environment, ISO §2023:8.3.2.2 2): "The
/// implementor defines the formation and mapping rules of these names." Documented as DOC-A.1-68 in
/// <c>docs/conformance</c> §7, and written once here so that the side that registers a name (a PROGRAM-ID /
/// FUNCTION-ID / CLASS-ID / INTERFACE-ID / METHOD-ID / REPOSITORY / EXTERNAL <c>AS literal</c>, formed at bind
/// time) and the side that looks one up (a CALL / CANCEL / program- or function-address target, an INVOKE method
/// name, an EXTERNAL item's shared key, formed at run time) can never disagree (an AS
/// literal registered untrimmed while every CALL target is trimmed would leave <c>PROGRAM-ID. S AS "trail  "</c>
/// unreachable even by <c>CALL "trail  "</c>).
/// <list type="bullet">
/// <item><b>Formation</b> (<see cref="Form"/>): the name is the literal's or the identifier's content with its
/// leading and trailing spaces removed; spaces inside the name are kept. Only the space character is removed,
/// the national space of this implementation's UTF-16 repertoire is the same U+0020, never other white space,
/// because a tab or a no-break space is a character of the name, not padding.</item>
/// <item><b>Mapping</b> (<see cref="Same"/>, <see cref="Comparer"/>): two externalized names are the same name
/// when they are the same COBOL word, equal under the one Annex C fold, <see cref="CobolNames"/> (§2023:8.1.3.2 GR3b
/// and GR4 b); DOC-A.1-219), so <c>CALL "sub-p"</c> reaches <c>PROGRAM-ID. SUB-P</c> and
/// <c>CALL "prüf"</c> reaches <c>PROGRAM-ID. PRÜF</c>, by the same equality the compiler's name tables use.
/// §2023:8.3.2.2 2) then makes every source element that names the same externalized name refer to the same
/// instance. The comparer is 2023's at every edition, so a name below 2023 is first written in its edition's
/// spelling (<see cref="FormInEdition"/>) (by the binder for a literal, by the emitted C# for a data item's value)
/// and then meets the registered name by this one equality.</item>
/// </list>
/// </summary>
[GeneratedCodeCallable]
public static class ExternalizedNames
{
    /// <summary>Form an externalized name from a written literal's content or an identifier's value: leading
    /// and trailing spaces removed (DOC-A.1-68). A null value forms the zero-length name, which only a class can have (§2023:11.3.3 SR1) and which
    /// therefore names no program, function or method.</summary>
    /// <param name="written">The literal's content or the identifier's value.</param>
    public static string Form(string? written) => (written ?? "").Trim(' ');

    /// <summary>Form an externalized name that names a word, as the edition <paramref name="dialectLevel"/> compares
    /// words: <see cref="Form"/>, then the edition's spelling (<see cref="CobolNames.EditionSpelling"/>). A name names what a word names (a PROGRAM-ID, a METHOD-ID) and the lexer wrote that word in the
    /// edition's Annex C spelling, so below 2023 <c>CALL "X&lt;final sigma&gt;"</c> reaches
    /// <c>PROGRAM-ID. X&lt;sigma&gt;</c> (Annex E.2 item 14 deleted the pair's mapping at 2023 only). The one function
    /// for both ways the name arrives: a literal written in source text (the binder calls it) and an identifier's
    /// value held in a data item (the emitted C# calls it, with the compiled program's edition, because the run time
    /// compares every name by the 2023 mapping and carries no edition of its own).</summary>
    /// <param name="value">The literal's content or the identifier's value; null forms the zero-length name.</param>
    /// <param name="dialectLevel">The edition as its year.</param>
    [GeneratedCodeCallable]
    public static string FormInEdition(string? value, int dialectLevel) => CobolNames.EditionSpelling(Form(value), dialectLevel);

    /// <summary>The externalized name of the function that <paramref name="content"/>, the value of a function-address-identifier's
    /// identifier-1, names in an element whose REPOSITORY paragraph has the function prototypes <paramref name="prototypes"/>. That
    /// value is a function-prototype-name, never an externalized name: "Identifier-1 shall reference a function prototype
    /// specified in the REPOSITORY paragraph" (ISO §2023:8.4.3.12.4 GR1), and a function-address-identifier is not among the places
    /// §2023:8.3.2.2 lets an externalized name be written in. A value that is none of the prototypes breaks the requirement and has no
    /// stated result; it is answered as it stands, so that the function is then located by it, or is not (GR4).</summary>
    /// <param name="content">Identifier-1's value, already in the edition's spelling.</param>
    /// <param name="prototypes">Each function-prototype-name followed by its externalized name.</param>
    [GeneratedCodeCallable]
    public static string OfFunctionPrototype(string? content, string[] prototypes)
    {
        ArgumentNullException.ThrowIfNull(prototypes);
        string word = Form(content);
        for (int i = 0; i + 1 < prototypes.Length; i += 2)
            if (Same(prototypes[i], word))
                return prototypes[i + 1];
        return word;
    }

    /// <summary>True when <paramref name="written"/> is not already in its formed shape: the one question a
    /// bind-time screen asks before warning that an AS literal's spaces are not part of the name.</summary>
    /// <param name="written">The literal's content.</param>
    public static bool HasFormationSpaces(string written) =>
        written.Length > 0 && (written[0] == ' ' || written[^1] == ' ');

    /// <summary>The mapping rule as an equality: the Annex C fold. Two nulls (two NULL addresses) are the same; a
    /// null and a name are not.</summary>
    /// <param name="a">One formed name, or null.</param>
    /// <param name="b">The other formed name, or null.</param>
    public static bool Same(string? a, string? b) => CobolNames.Same(a, b);

    /// <summary>The mapping rule as a key comparer, for every table keyed by an externalized name.</summary>
    public static StringComparer Comparer => CobolNames.Comparer;
}
