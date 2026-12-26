// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// One SPECIAL-NAMES alphabet of either class (an <c>ALPHABET</c> clause, ISO §2023:12.3.7): what the
/// name references — the compile-time twin of the runtime's ONE <c>CobolCollation</c> carrier. Exactly one of the
/// arms is set for a NON-identity sequence: <paramref name="Table"/> for a literal phrase, <paramref name="Locale"/>
/// for the LOCALE phrase; both null for the identity sequences NATIVE / STANDARD-1 / STANDARD-2 (ISO/IEC 646
/// order IS the native order here — no carrier is emitted and the native fast path costs nothing).
/// <see cref="HighValue"/>/<see cref="LowValue"/> are the sequence's §2023:12.3.7.4 GR8/GR9 extremes: a table's are
/// computed by the binder; a LOCALE sequence's are U+FFFF / U+0000 under EVERY CLDR/UCA table (U+FFFF carries the
/// maximum primary, U+0000 is completely ignorable — the runtime's <c>LocaleCollation</c> materializes the same
/// answer, DESIGN-locale-facility L7), so the figurative constants can still fold at compile time.
/// <para>A national alphabet references per Table 6 a coded character set, a collating sequence, or both:</para>
/// <list type="bullet">
/// <item><c>NATIVE</c> — the native national coded character set AND collating sequence (GR7 d2): identity,
/// no table.</item>
/// <item><c>UCS-4</c> — the ISO/IEC 10646 UTF-32 coded character set AND the ISO/IEC 10646 appearance-order
/// collating sequence (GR7 f; Table 6 row UCS-4: both). On the D-N1 substrate the collating sequence is the
/// IDENTITY: the implementor correspondence (implementor item 188) maps UTF-32 character U+0000..U+FFFF to the
/// SAME native code unit, and §2023:8.5.1.4 makes each UTF-16 code element its OWN character position with "no
/// special handling or recognition of surrogate pairs" — so the codepoint-vs-code-unit divergence above
/// U+FFFF (a surrogate PAIR weighed as one supplementary codepoint) is UNREACHABLE in COBOL's per-position
/// comparison model, and ISO 10646 order over the 65,536 single-position characters IS code-unit order (D-N3).</item>
/// <item><c>UTF-16</c> / <c>UTF-8</c> — coded character sets ONLY (Table 6: their collating-sequence column is
/// EMPTY): legal where an alphabet references a coded character set (CODE-SET, SYMBOLIC … IN, CLASS … IN), an
/// SR violation where a collating sequence is required (§2023:12.3.6.3 SR2, §2023:12.4.5.7, SORT/MERGE). UTF-16 as a coded
/// set is the D-N1 native identity; UTF-8's external form matters only at a codec boundary (none exists yet —
/// the CODE-SET clause has no compiler surface, so declaring it is well-formed but inert).</item>
/// <item>literal-phrase — a user collating sequence AND coded character set (Table 6 last row): the sparse
/// <see cref="CollatingTable"/> - the same record the alphanumeric arm builds (GR7 k governs both).</item>
/// <item><c>LOCALE [locale-name-2]</c> — a locale-based national collating sequence (Table 6 row LOCALE: a
/// collating sequence, NOT a coded character set — §2023:12.3.7.3 SR16g/SR17d forbid it in CODE-SET / SYMBOLIC / CLASS):
/// the <see cref="LocaleCollatingSpec"/> arm; DETERMINATION L5 — one locale sequence serves both classes on the
/// D-N1 substrate, so the same runtime <c>LocaleCollation</c> is emitted.</item>
/// </list>
/// </summary>
/// <param name="Class">Which of the two disjoint alphabet classes the ALPHABET clause declared (FOR ALPHANUMERIC, the
/// default, or FOR NATIONAL; one record carries the class as a value, not a second type).</param>
/// <param name="Table">The non-identity collating table (a literal phrase or a code-name's), or null (an identity
/// sequence, a coded-character-set-only national alphabet, or the LOCALE arm).</param>
/// <param name="Locale">The LOCALE phrase's arm, or null.</param>
/// <param name="Phrase">The defining phrase, for diagnostics ("NATIVE", "STANDARD-1", "STANDARD-2", "UCS-4", "UTF-8",
/// "UTF-16", "literal-phrase", "LOCALE", or a supported code-name's own spelling).</param>
/// <param name="HasCollatingSequence">Table 6's collating-sequence column: false only for the national UTF-8 / UTF-16
/// alphabets (coded character set only) — referencing such an alphabet as a collating sequence is the SR violation.
/// Every alphanumeric alphabet has one.</param>
/// <param name="CodeName">The <c>ImplementorCodeNames</c> row when the definition is a code-name-1 / code-name-2 (ISO
/// §2023:12.3.7.3 SR15 / §2023:12.3.7.4 GR7 i and j), else null. It is what carries GR7 i's OTHER two obligations — the
/// set's ordinal count and its correspondence with the native set — which <see cref="CodedCharacterSet"/> reads; the
/// collating half is already in <paramref name="Table"/>.</param>
public sealed record AlphabetDef(CodedSetClass Class, CollatingTable? Table, LocaleCollatingSpec? Locale, string Phrase,
    bool HasCollatingSequence = true, ImplementorCodeName? CodeName = null)
{
    /// <summary>The identity (native-order) alphanumeric alphabet: NATIVE, STANDARD-1, STANDARD-2 (their <see cref="Phrase"/>
    /// differs — the coded character SETS differ per Table 6 even though the sequences are all the native order).</summary>
    public static AlphabetDef Native { get; } = new(CodedSetClass.Alphanumeric, null, null, "NATIVE");

    /// <summary>True for an <c>ALPHABET … FOR NATIONAL</c> alphabet.</summary>
    public bool IsNational => Class == CodedSetClass.National;

    /// <summary>True when the alphabet IS the native order of its class, or no sequence at all — no runtime carrier is emitted.</summary>
    public bool IsIdentity => Table is null && Locale is null;

    /// <summary>This alphabet when it needs a runtime carrier; null for an identity sequence, whose comparison IS the native
    /// order of its class (the fast path every collating slot keeps: D-N3).</summary>
    public AlphabetDef? NonIdentity => IsIdentity ? null : this;

    /// <summary>The sequence as one value that two source elements compare: a table by every character it places and where, a LOCALE sequence by its
    /// locale's identification, and any other by the phrase that defines it. An alphabet-name is the element's own word (ISO §2023:8.4.6.2), so two elements can
    /// give one name to two sequences and two names to one, and only this tells them apart.</summary>
    public string SequenceIdentity =>
        Locale is { } l ? $"LOCALE {l.Locale.Tag ?? "current"}"
        : Table is not { } t ? Phrase
        : "table " + Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(
            [.. System.Runtime.InteropServices.MemoryMarshal.AsBytes<ushort>(t.Codes), .. System.Runtime.InteropServices.MemoryMarshal.AsBytes<ushort>(t.Positions)]));

    /// <summary>The number of positions in the collating sequence — the CHAR domain (§2002:15.13.2 AR2, §2023:15.15.3
    /// AR2: "less than or equal to the number of positions") — or null for a LOCALE sequence, whose count the run time
    /// takes from the locale (<c>LocaleCollation.PositionCount</c>). A table's is <c>NextFree + (Repertoire −
    /// Codes.Length)</c> (GR7 k3's tail). An identity sequence's is its coded character set's, within the native
    /// repertoire: STANDARD-1 and STANDARD-2 collate "by the order in which characters appear in ISO/IEC 646"
    /// (§2002:12.2.6.3 GR7c, §2023:12.3.7.4 GR7c), 128 positions, and so does the ASCII code-name (the same set);
    /// NATIVE and UCS-4 have the 65,536 code units (D-N1/D-N3).</summary>
    public int? PositionCount => Locale is not null ? null
        : Table is { } t ? t.NextFree + (CollatingTable.Repertoire - t.Codes.Length)
        : Math.Min(CodedSet!.OrdinalCount, CollatingTable.Repertoire);

    /// <summary>The positions of an IDENTITY sequence over FEWER characters than the native set (STANDARD-1, STANDARD-2,
    /// the ASCII code-name: the native set's first 128), else null. It needs no comparison carrier, since the order of
    /// those characters is the native order, but the extent is its own: CHAR's domain and the HIGH-VALUE
    /// character are read from it.</summary>
    public int? BoundedIdentityPositions => IsIdentity && PositionCount is int p && p < CollatingTable.Repertoire ? p : null;

    /// <summary>The sequence's HIGH-VALUE character (§2002:12.2.6.3 GR8 / §2023:12.3.7.4 GR8 / §2023:8.3.3.6.4 GR6: "the
    /// character that has the highest ordinal position in the program collating sequence"): the table's; for a bounded
    /// identity sequence the character at its last position (U+007F, DEL, under STANDARD-1); else U+FFFF (a LOCALE
    /// sequence's maximum and the native pin of both classes alike).</summary>
    public char HighValue => Table?.HighValue
        ?? (BoundedIdentityPositions is int positions ? (char)(positions - 1) : WiseOwl.Cobol.Runtime.NativeCollatingSequence.HighValue);

    /// <summary>The sequence's LOW-VALUE character (§2023:12.3.7.4 GR9 / §2023:8.3.3.6.4 GR7): the table's, else U+0000.</summary>
    public char LowValue => Table?.LowValue ?? WiseOwl.Cobol.Runtime.NativeCollatingSequence.LowValue;

    /// <summary>The CODED CHARACTER SET this alphabet defines (ISO §2023:12.3.7.4 GR7 Table 6), or null
    /// for a LOCALE alphabet — Table 6's one blank coded-character-set row (the reference sites raise COBOL1669
    /// through <c>SpecialNamesBinder.CodedCharacterSetOf</c>, the ONE resolver).</summary>
    public CodedCharacterSet? CodedSet => Locale is not null ? null : new CodedCharacterSet(Phrase, IsNational, Table, CodeName);
}
