// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using System.Collections.Frozen;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The optional phrases the USAGE clause's general format (ISO §2023:13.18.60.2) prints AFTER a usage word, on
/// some of its lines and not others. The clause's other operands — <c>POINTER [ TO type-name-1 ]</c>, the two
/// prototype pointers' <c>TO</c> phrases and OBJECT REFERENCE's class phrase — belong to one usage word each and
/// are written inside that word's own grammar rule, so they cannot appear on the wrong usage and are not here.
/// <para>The grammar parses these four after EVERY usage word (<c>usageClause : (USAGE IS?)? usageKeyword
/// binarySign? noSignPhrase? floatFormatPhrase*</c>), so which usage a phrase may follow is decided at bind time,
/// by <see cref="UsagePhraseRules"/>, and nowhere else.</para></summary>
public enum UsagePhrase
{
    /// <summary><c>SIGNED</c> / <c>UNSIGNED</c> (grammar rule <c>binarySign</c>).</summary>
    Sign,
    /// <summary><c>WITH NO SIGN</c> (grammar rule <c>noSignPhrase</c>; COBOL-2023).</summary>
    NoSign,
    /// <summary>The endianness-phrase, <c>HIGH-ORDER-LEFT</c> / <c>HIGH-ORDER-RIGHT</c> (grammar rule
    /// <c>endiannessPhrase</c>, reached through <c>floatFormatPhrase</c>; COBOL-2014).</summary>
    Endianness,
    /// <summary>The encoding-phrase, <c>BINARY-ENCODING</c> / <c>DECIMAL-ENCODING</c> (grammar rule
    /// <c>encodingPhrase</c>, reached through <c>floatFormatPhrase</c>; COBOL-2014).</summary>
    Encoding,
}

/// <summary>One row of <see cref="UsagePhraseRules"/>: a phrase, the usages its general-format line admits it on,
/// and how a phrase written anywhere else is refused.</summary>
/// <param name="Phrase">The phrase.</param>
/// <param name="Admits">Exactly the usages whose §2023:13.18.60.2 line prints the phrase, as data (a model record carries
/// facts, never code: DESIGN-backend-abstraction §1.1). Keyed on the
/// RESOLVED <see cref="Usage"/>, so a vendor spelling of a standard usage (COMP-3 for PACKED-DECIMAL, register row
/// <c>usage-comp-3</c>) takes that usage's phrases, and a vendor usage with no standard twin (COMP-5) takes none.</param>
/// <param name="Construct">The construct catalogue row of the phrase, or of the usages that brought it: the edition that introduced
/// it. Below that edition no USAGE clause prints the phrase, so the refusal names no usage to write it with (kb/Work PB7772).</param>
/// <param name="Words">The phrase as a programmer writes it, for the diagnostic.</param>
/// <param name="AdmittedOn">The usages the phrase is written with, for the diagnostic.</param>
/// <param name="Refusal">The diagnostic for the phrase written on any other usage.</param>
/// <param name="Rule">The general rule that gives the phrase its meaning on the usages that admit it, cited
/// after the general format in the diagnostic, as the edition in force numbers it.</param>
public sealed record UsagePhraseRule(
    UsagePhrase Phrase, FrozenSet<Usage> Admits, string Construct, string Words, string AdmittedOn, DiagnosticDescriptor Refusal,
    Func<EditionInfo, string> Rule);

/// <summary>⛔ THE ONE TABLE OF WHICH USAGE EACH OPTIONAL USAGE-CLAUSE PHRASE MAY FOLLOW — ISO §2023:13.18.60.2's general
/// format, read off the PRINTED page (PDF p.533 = printed folio 503): <c>BINARY-CHAR { SIGNED | UNSIGNED }</c> and
/// its three siblings, <c>PACKED-DECIMAL [ WITH NO SIGN ]</c>, <c>FLOAT-BINARY-32/-64/-128 [ endianness-phrase
/// ]</c> and <c>FLOAT-DECIMAL-16/-34</c> followed by a bracketed choice-indicator group over { encoding-phrase,
/// endianness-phrase }. Every other line prints none of the four.
/// <para>The rule is written once, not once per phrase in <c>DataEntryBinder.BindEntry</c>: an arm per phrase could leave the
/// SIGNED / UNSIGNED arm unwritten, and <c>PIC 9(2) USAGE COMP UNSIGNED</c>, <c>USAGE DISPLAY
/// SIGNED</c> and <c>PIC S9(3) PACKED-DECIMAL UNSIGNED</c> would compile clean with the word ignored.
/// <c>UsageClauseRules.ScreenUsagePhrases</c> asks this table for every phrase the clause carries, and
/// <c>UsageClausePhraseDriftTests</c> holds the table total over <see cref="UsagePhrase"/>, holds the grammar's
/// phrase rules to its rows, checks every grammar usage word against the printed figure, and pins this file as
/// the only reader of the four refusal descriptors.</para></summary>
public static class UsagePhraseRules
{
    /// <summary>The row for <paramref name="phrase"/>.</summary>
    public static UsagePhraseRule Of(UsagePhrase phrase) => phrase switch
    {
        UsagePhrase.Sign => Sign,
        UsagePhrase.NoSign => NoSign,
        UsagePhrase.Endianness => Endianness,
        UsagePhrase.Encoding => Encoding,
        _ => throw new ArgumentOutOfRangeException(nameof(phrase), phrase, "no §2023:13.18.60.2 row for this phrase"),
    };

    /// <summary>Every <see cref="Usage"/> a family's predicate holds for: the predicate stays the family's one statement
    /// (<see cref="UsageFamilies"/>), and the row stores what it answered.</summary>
    private static FrozenSet<Usage> Every(Func<Usage, bool> family) => Enum.GetValues<Usage>().Where(family).ToFrozenSet();

    /// <summary><c>BINARY-CHAR { SIGNED | UNSIGNED }</c> and its three siblings; §2023:13.18.60.4 GR12 tabulates the
    /// signed and unsigned ranges of those four usages and of no other.</summary>
    private static readonly UsagePhraseRule Sign = new(UsagePhrase.Sign, Every(UsageFamilies.IsFixedWidthBinary),
        Constructs.UsageBinaryCharFamily2002,
        "SIGNED / UNSIGNED phrase", "USAGE BINARY-CHAR, BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE",
        DiagnosticCatalog.UsageSignPhraseScope,
        edition => edition.CiteFrom2002("§2002:13.16.58.3 GR11", "§2023:13.18.60.4 GR12", y2014: "§2014:13.18.60.3 GR11"));

    /// <summary><c>PACKED-DECIMAL [ WITH NO SIGN ]</c>; §2023:13.18.60.4 GR11 gives the phrase its meaning.</summary>
    private static readonly UsagePhraseRule NoSign = new(UsagePhrase.NoSign, Every(static u => u is Usage.Packed),
        Constructs.UsagePackedNoSign2023,
        "WITH NO SIGN phrase", "USAGE PACKED-DECIMAL",
        DiagnosticCatalog.UsageNoSignPhraseScope, _ => "§2023:13.18.60.4 GR11");

    /// <summary>The five standard floating-point usages; §2023:13.18.60.4 GR19c/d scope the IMPLIED phrase the same
    /// way. The implementor-defined float usages (COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED) are outside it.</summary>
    private static readonly UsagePhraseRule Endianness = new(UsagePhrase.Endianness, Every(UsageFamilies.IsStandardFloat),
        Constructs.UsageFloatFormatPhrase2014,
        "endianness-phrase (HIGH-ORDER-LEFT / HIGH-ORDER-RIGHT)",
        "a standard floating-point usage — FLOAT-BINARY-32/-64/-128 or FLOAT-DECIMAL-16/-34",
        DiagnosticCatalog.UsageEndiannessPhraseScope,
        edition => edition.CiteFrom2014("§2014:13.18.60.3 GR18c/d", "§2023:13.18.60.4 GR19c/d"));

    /// <summary>Only FLOAT-DECIMAL-16/-34; §2023:13.18.60.4 GR20a says the same in prose ("any standard decimal
    /// floating-point usage").</summary>
    private static readonly UsagePhraseRule Encoding = new(UsagePhrase.Encoding, Every(UsageFamilies.IsStandardDecimalFloat),
        Constructs.UsageFloatFormatPhrase2014,
        "encoding-phrase (BINARY-ENCODING / DECIMAL-ENCODING)",
        "a standard decimal floating-point usage — FLOAT-DECIMAL-16 or FLOAT-DECIMAL-34",
        DiagnosticCatalog.UsageEncodingPhraseScope,
        edition => edition.CiteFrom2014("§2014:13.18.60.3 GR19a", "§2023:13.18.60.4 GR20a"));
}
