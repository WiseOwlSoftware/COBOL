// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>What a USAGE clause specifies: its usage and the phrase in effect on it, the one written or the one the standard
/// implies where none is. ISO §2023:13.18.60.4 GR2 makes the clause "the manner in which a data item is represented in the
/// storage of a computer", and each phrase is a part of the clause (§2023:13.18.60.2) that decides that manner:
/// <list type="bullet">
/// <item>SIGNED / UNSIGNED: GR12's table gives BINARY-CHAR SIGNED and BINARY-CHAR UNSIGNED each its own range, as "each of
/// these usages"; SIGNED is the default, the alternative of optional words alone (§2023:5.2.6.3).</item>
/// <item>WITH NO SIGN: GR11, "reserves no storage for representing any sign value"; without it a sign is represented.</item>
/// <item>the endianness-phrase: GR19 a) and b) make it the byte order, and c) and d) imply one where none is written, from
/// the OPTIONS paragraph or the implementor's default. §2023:14.9.25.4 GR6 c) counts it among an item's "usage
/// specifications" by name.</item>
/// </list>
/// <para>⛔ The rules that ask whether two entries specify THE SAME USAGE compare this: §2023:13.18.60.3 SR2 (a group's clause
/// and a subordinate's) and the "same … USAGE clauses" of an activation (§2023:14.8.2.3.2, §2023:14.8.3.3, §2023:9.3.6).
/// Whether two items' stored characters read alike is another question, <see cref="PicInfo.SameStoredForm"/>'s.</para></summary>
/// <param name="Usage">The usage under this implementation's identifications (<see cref="UsageFamilies.Representation"/>:
/// COMPUTATIONAL is BINARY, COMP-1 and COMP-2 are FLOAT-SHORT and FLOAT-LONG).</param>
/// <param name="Phrase">The phrase in effect, null for a usage whose line of the general format prints none.</param>
internal readonly record struct UsageSpecification(Usage Usage, UsagePhraseInEffect? Phrase)
{
    /// <summary>The specification of the USAGE clause the elementary description <paramref name="pic"/> was analyzed from, or a
    /// group's clause whose representation entry bind synthesized as <paramref name="pic"/>.</summary>
    public static UsageSpecification Of(PicInfo pic) => new(UsageFamilies.Representation(pic.Usage), pic.Usage switch
    {
        _ when UsageFamilies.IsFixedWidthBinary(pic.Usage) => pic.Signed ? UsagePhraseInEffect.Signed : UsagePhraseInEffect.Unsigned,
        Usage.Packed => PackedPhrase(pic.PackedNoSign),
        _ when UsageFamilies.IsStandardFloat(pic.Usage) =>
            pic.FloatLittleEndian ? UsagePhraseInEffect.HighOrderRight : UsagePhraseInEffect.HighOrderLeft,
        _ => null,
    });

    /// <summary>The specification of a written USAGE clause: <paramref name="usage"/>, its NO SIGN phrase, and the profile entry
    /// bind synthesized from the clause for a usage that takes no PICTURE (<paramref name="pictureless"/>, which carries the
    /// sign and endianness phrases). The phrase is null when that profile is missing, as for an entry whose PICTURE its usage
    /// refuses.</summary>
    public static UsageSpecification OfClause(Usage usage, PicInfo? pictureless, bool noSign) =>
        usage is Usage.Packed ? new(usage, PackedPhrase(noSign))
        : pictureless is { } pic && pic.Usage == usage ? Of(pic)
        : new(UsageFamilies.Representation(usage), null);

    /// <summary>The optional phrase of the general format this one is a value of (<see cref="UsagePhraseRules"/>).</summary>
    public UsagePhrase? PhraseKind => Phrase switch
    {
        null => null,
        UsagePhraseInEffect.Signed or UsagePhraseInEffect.Unsigned => UsagePhrase.Sign,
        UsagePhraseInEffect.WithSign or UsagePhraseInEffect.NoSign => UsagePhrase.NoSign,
        _ => UsagePhrase.Endianness,
    };

    /// <summary>The phrase as the clause writes it, after a space, for a message; empty for a PACKED-DECIMAL that represents a
    /// sign, which no phrase states.</summary>
    public string PhraseWords => Phrase switch
    {
        UsagePhraseInEffect.Signed => " SIGNED",
        UsagePhraseInEffect.Unsigned => " UNSIGNED",
        UsagePhraseInEffect.NoSign => " WITH NO SIGN",
        UsagePhraseInEffect.HighOrderLeft => " HIGH-ORDER-LEFT",
        UsagePhraseInEffect.HighOrderRight => " HIGH-ORDER-RIGHT",
        _ => "",
    };

    /// <summary>The text two separately compiled descriptions compare (§2023:14.8.2.3.2).</summary>
    public string Key => Usage + PhraseWords;

    private static UsagePhraseInEffect PackedPhrase(bool noSign) => noSign ? UsagePhraseInEffect.NoSign : UsagePhraseInEffect.WithSign;
}

/// <summary>The phrase in effect on a USAGE clause (<see cref="UsageSpecification"/>).</summary>
internal enum UsagePhraseInEffect
{
    /// <summary>SIGNED, written or by default (§2023:13.18.60.4 GR12).</summary>
    Signed,
    /// <summary>UNSIGNED (§2023:13.18.60.4 GR12).</summary>
    Unsigned,
    /// <summary>PACKED-DECIMAL with no phrase: a sign is represented (§2023:13.18.60.4 GR11).</summary>
    WithSign,
    /// <summary>PACKED-DECIMAL WITH NO SIGN (§2023:13.18.60.4 GR11).</summary>
    NoSign,
    /// <summary>Big-endian, written or implied (§2023:13.18.60.4 GR19 a), c), d)).</summary>
    HighOrderLeft,
    /// <summary>Little-endian, written or implied (§2023:13.18.60.4 GR19 b), c), d)).</summary>
    HighOrderRight,
}
