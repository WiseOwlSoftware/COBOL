// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The edition gates a data description's PICTURE and USAGE carry, and the one rule that keeps them first and alone.
/// <para>One mapping, two readers. <c>VersionConformancePass.GateDataItem</c> reports the introduction gate of each
/// resolved item from <see cref="Of(PicInfo?, Usage?)"/>, and the binder asks the same mapping whether a description it is
/// about to screen is the targeted edition's language at all (<see cref="RefuseIfUnavailable"/>, <see cref="UsageRefused"/>).
/// Two copies of the mapping would let the binder stand down for a construct the pass never reports, or screen one it
/// does.</para>
/// <para>The gate first and alone. Below the edition that introduced a national or boolean
/// PICTURE, the floating-point edited PICTURE or a 2002 usage, the entry is no data description of the targeted edition:
/// COBOL-85's PICTURE symbols (§1985:VI.5.9.3 SR2) and its USAGE clause (§1985:VI.5.14.2) have none of them. The one fault
/// is the introduction gate's COBOL0900, so the rules of the edition that introduced the construct (§2023:13.16.3 SR8 and
/// SR10, §2023:13.18.60.3, the VALUE, BLANK WHEN ZERO and SIGN rules written against its category) are not asked, and the
/// description binds as a refused one: <see cref="PicInfo.RefusedByGate(PicInfo, string)"/>, which every later screen
/// already reads as "no category, no size".</para>
/// <para>A USAGE this implementation does not provide is refused the same way (<see cref="UsageFamilies.IsNotProvided"/>):
/// FLOAT-BINARY-128 and FLOAT-DECIMAL-16/-34 (Annex A.3 items 17 and 19) are refused by <c>UsageKeywords.ParseUsage</c> under COBOL1564 where
/// the clause is written, so the description binds refused (<see cref="PicInfo.NotProvided"/>) and that is its one report.</para>
/// </summary>
internal static class DataDescriptionGates
{
    /// <summary>The introduction construct of a resolved description, or null when it is version-invariant. The PICTURE
    /// shape (<see cref="PicInfo.ConstructId"/>) wins where both answer, because it is the finer identity: a national-edited
    /// picture is construct <c>national-edited-2002</c>, and its item is also of category national.</summary>
    /// <param name="pic">The bound profile; null on a group header.</param>
    /// <param name="ownUsage">The usage written for the entry, which a group header keeps when it sheds its profile
    /// (<c>DescriptionInheritance.UsageInheritanceWalk</c>).</param>
    internal static string? Of(PicInfo? pic, Usage? ownUsage) =>
        pic?.ConstructId() ?? OfUsage(pic?.Category, pic?.Usage, ownUsage);

    /// <summary>The introduction construct of <paramref name="item"/>'s description. A usage written with a word no edition defines
    /// (<see cref="DataItem.UsageIsNonstandard"/>) is an extension of every edition and has none.</summary>
    internal static string? Of(DataItem item) => Of(item.Pic, item.OwnUsage, item.UsageIsNonstandard);

    private static string? Of(PicInfo? pic, Usage? ownUsage, bool nonstandardUsage) =>
        nonstandardUsage ? pic?.ConstructId() : Of(pic, ownUsage);

    /// <summary>The introduction construct of a usage, or null when the usage is version-invariant.</summary>
    internal static string? OfUsage(Usage usage) => OfUsage(null, usage, null);

    /// <summary>The introduction USAGE / PICTURE-category construct, keyed on the resolved <c>(Pic.Category, Pic.Usage)</c>
    /// and the written usage. The <c>Pic.Usage</c> member (never <c>IsFloat</c>/<c>Carrier</c>) carries the identity of the
    /// picture-less usages (<c>FloatLong</c>/<c>FloatExtended</c> share a <c>double</c> carrier with COMP-2) and the
    /// resolved usage is read beside the written keyword because a national-form numeric, numeric-edited or boolean item
    /// (§2023:13.18.60.3 SR12) is category-neutral, and the §2023:13.18.60.4 GR1 inherited spelling
    /// (<c>01 G USAGE NATIONAL. 05 L PIC 9(3).</c>) leaves the leaf no written usage at all.</summary>
    private static string? OfUsage(PicCategory? cat, Usage? pu, Usage? ou) =>
        cat is PicCategory.National || pu is Usage.National || ou is Usage.National ? Constructs.NationalData2002
        : cat is PicCategory.Boolean || ou is Usage.Bit ? Constructs.BooleanData2002
        : pu is Usage.Pointer || ou is Usage.Pointer ? Constructs.UsagePointer2002
        : cat is PicCategory.ProgramPointer || pu is Usage.ProgramPointer || ou is Usage.ProgramPointer
            ? Constructs.UsageProgramPointer2002
        : cat is PicCategory.FunctionPointer || pu is Usage.FunctionPointer || ou is Usage.FunctionPointer
            ? Constructs.UsageFunctionPointer2014
        : cat is PicCategory.ObjectReference || pu is Usage.ObjectReference || ou is Usage.ObjectReference
            ? Constructs.UsageObjectReference2002
        // USAGE MESSAGE-TAG: a 2023 introduction (§2023:8.9; Annex E.2 item 25): below 2023 the word is a user-defined
        // word and this gate is the whole edition answer.
        : cat is PicCategory.MessageTag || pu is Usage.MessageTag || ou is Usage.MessageTag ? Constructs.UsageMessageTag2023
        : pu is { } fixedPu && UsageFamilies.IsFixedWidthBinary(fixedPu)
          || ou is { } fixedOu && UsageFamilies.IsFixedWidthBinary(fixedOu)
            ? Constructs.UsageBinaryCharFamily2002
        : pu is Usage.FloatShort || ou is Usage.FloatShort ? Constructs.UsageFloatShort2002
        : pu is Usage.FloatLong || ou is Usage.FloatLong ? Constructs.UsageFloatLong2002
        : pu is Usage.FloatExtended || ou is Usage.FloatExtended ? Constructs.UsageFloatExtended2002
        // The 2014 IEEE interchange floats binary32/64: the introduction gate below 2014. The FLOAT-BINARY-128 /
        // FLOAT-DECIMAL-16/34 non-support forms have no construct row: their operative diagnostic is COBOL1564
        // (processor-dependent non-support, Annex A.3), fired by ParseUsage at every edition.
        : pu is Usage.FloatBinary32 || ou is Usage.FloatBinary32 ? Constructs.UsageFloatBinary322014
        : pu is Usage.FloatBinary64 || ou is Usage.FloatBinary64 ? Constructs.UsageFloatBinary642014
        : null;

    /// <summary>Whether <paramref name="usage"/> is a construct the edition in force lacks, or one this implementation does not provide:
    /// its gate, or COBOL1564, is then the entry's report, and the rules written about the usage (§2023:13.16.3 SR8's PICTURE prohibition, SR10's VALUE prohibition,
    /// the TO phrase of the pointer usages) are not asked.</summary>
    internal static bool UsageRefused(Usage usage, EditionContext edition) =>
        UsageFamilies.IsNotProvided(usage) || OfUsage(usage) is { } gate && edition.GateRefuses(gate);

    /// <summary>The profile the entry binds: <paramref name="pic"/> itself, or its refused form when its
    /// description is a construct the edition in force lacks or a usage this implementation does not provide. Idempotent, and a
    /// profile already refused stays as it is.</summary>
    /// <param name="pic">The profile as analyzed.</param>
    /// <param name="ownUsage">The usage written for the entry.</param>
    /// <param name="edition">The edition in force.</param>
    /// <param name="nonstandardUsage">The usage was written with a word no edition defines, which no edition refuses.</param>
    internal static PicInfo RefuseIfUnavailable(PicInfo pic, Usage? ownUsage, EditionContext edition, bool nonstandardUsage = false) =>
        pic.IsRecovery ? pic
        : UsageFamilies.IsNotProvided(pic.Usage) ? PicInfo.NotProvided(pic)
        : Of(pic, ownUsage, nonstandardUsage) is { } gate && edition.GateRefuses(gate) ? PicInfo.RefusedByGate(pic, gate)
        : pic;
}
