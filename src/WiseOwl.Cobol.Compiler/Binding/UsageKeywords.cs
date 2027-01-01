// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The USAGE clause's keywords and the <see cref="Usage"/> each names (ISO §2023:13.18.60.2).</summary>
internal static class UsageKeywords
{
    /// <summary>
    /// Map a COBOL usage keyword (e.g. <c>COMP-3</c>) to a <see cref="Usage"/>. Every grammar-accepted keyword
    /// (the ISO §2023:13.18.60 inventory in <c>CobolData.g4 usageClause/usageKeyword</c>) is recognized explicitly.
    /// An unrecognized keyword is reported as an internal error; it is never silently taken for
    /// <see cref="Usage.Display"/>.
    /// </summary>
    public static Usage ParseUsage(string? keyword, EditionContext edition, string where)
    {
        // The one place a USAGE spelling is recognized, so it is also the one place a nonstandard one is named
        // (ISO §2023:4.2.10): COMP-1 … COMP-5 and their COMPUTATIONAL-n long spellings are vendor
        // spellings of usages ISO defines under other words (FLOAT-SHORT, FLOAT-LONG, PACKED-DECIMAL, BINARY, …).
        // The register row carries the spellings, so a new vendor usage word is flagged by adding it to its row.
        if (keyword is not null && NonstandardExtensionRegister.ForUsageSpelling(keyword) is { } extension)
            edition.Extension(extension, $"{where}: USAGE {keyword.ToUpperInvariant()}");
        if (UsageOfKeyword(keyword) is not { } usage)
        {
            // The grammar admits nothing else: reaching here is a compiler defect (a new grammar
            // alternative without its UsageOfKeyword arm). Loud, never a silent Display misbind.
            edition.Error(DiagnosticArms.UsageKeywordUnmappedInternal.UnrecognizedUsageKeywordEveryGrammarAccepted, keyword, where);
            return Usage.Display;
        }
        string ieee60559 = edition.Edition.CiteFrom2014("ISO/IEC/IEEE 60559:2011", "ISO/IEC 60559:2020");
        switch (usage)
        {
            // FLOAT-BINARY-128 (binary128, GR16) and FLOAT-DECIMAL-16/34 (decimal64/128, GR17-18) are
            // processor-dependent language elements (Annex A.3 items 17/19): .NET has no IEEE binary128 or IEEE
            // decimal64/128 type, and GR16-18 pin the formats (a double/System.Decimal approximation would be
            // non-conforming). Documented non-support: rejected with an error (never a silent wrong
            // representation). The member flows through so the 2014 introduction gate still fires below 2014.
            case Usage.FloatBinary128:
                edition.NotProvided(DiagnosticArms.FloatUsageUnsupported.UsageFloatBinary128Binary128Processor, where, ieee60559);
                break;
            case Usage.FloatDecimal16:
                edition.NotProvided(DiagnosticArms.FloatUsageUnsupported.UsageFloatDecimal16Decimal64Processor, where, ieee60559);
                break;
            case Usage.FloatDecimal34:
                edition.NotProvided(DiagnosticArms.FloatUsageUnsupported.UsageFloatDecimal34Decimal128Processor, where, ieee60559);
                break;
        }
        return usage;
    }

    /// <summary>Is <paramref name="keyword"/> COMP-X, in either spelling?</summary>
    internal static bool IsCompX(string? keyword) => keyword is not null && (CobolKeywords.Same(keyword, "COMP-X") || CobolKeywords.Same(keyword, "COMPUTATIONAL-X"));

    /// <summary>The sign the usage word itself says (<c>UNSIGNED-INT</c>), or null for a word that leaves it to the SIGNED or UNSIGNED phrase.</summary>
    internal static bool? SignedByWord(string? keyword) =>
        keyword is null ? null
        : keyword.StartsWith("UNSIGNED-", StringComparison.OrdinalIgnoreCase) || IsCompX(keyword) ? false
        : keyword.StartsWith("SIGNED-", StringComparison.OrdinalIgnoreCase) ? true
        : null;

    /// <summary>Is <paramref name="keyword"/> a usage word no edition defines? The usage it names is then no construct of a later edition: the word is
    /// accepted at every one.</summary>
    internal static bool IsNonstandard(string? keyword) => keyword is not null && NonstandardExtensionRegister.ForUsageSpelling(keyword) is not null;

    /// <summary>The usage a USAGE clause's keyword names, or null for a word no arm maps: the recognition alone, reporting nothing,
    /// so a reader that only asks which usage a clause names (<c>UsageClauseRules.BoundUsageClause</c>) can ask it of every clause.</summary>
    internal static Usage? UsageOfKeyword(string? keyword)
    {
        switch (keyword?.ToUpperInvariant().Replace("COMPUTATIONAL", "COMP"))
        {
            case null or "DISPLAY": return Usage.Display;
            // COMPUTATIONAL (COMP, §2023:13.18.60.3 SR6) is its own usage; BINARY and the vendor COMP-4 are BINARY.
            case "COMP": return Usage.Computational;
            case "COMP-4" or "BINARY": return Usage.Binary;
            case "COMP-3" or "PACKED-DECIMAL": return Usage.Packed;
            case "COMP-5": return Usage.Comp5;
            case "COMP-1": return Usage.Float;
            case "COMP-2": return Usage.Double;
            case "INDEX": return Usage.Index;
            // USAGE NATIONAL / BIT: the only gate is the introduction gate (0900 below 2002; the registry rows
            // are silent at 2002+), as for POINTER and BINARY-CHAR. Picture conformance (SR5/SR12/SR13/SR20) is
            // checked by PictureAnalyzer.Analyze (UsagePictureScreen). An elementary entry with no PICTURE is caught
            // by the usage-inheritance pass (DescriptionInheritance.UsageInheritanceWalk), since a group header may
            // legally pass the usage down to its subordinates (§2023:13.18.60.4 GR1).
            case "NATIONAL":
                return Usage.National;
            case "BIT":
                return Usage.Bit;
            // USAGE POINTER: the only gate is the introduction gate (0900 below 2002; the registry row is
            // silent at 2002+), like OBJECT REFERENCE. The caller synthesizes PicInfo.PointerItem
            // (PICTURE-less, the IndexItem pattern).
            case "POINTER":
                return Usage.Pointer;
            // USAGE PROGRAM-POINTER: the introduction gate (0900 below 2002) fires from
            // DataDescriptionGates.Of; the caller synthesizes PicInfo.ProgramPointerItem (PICTURE-less, the
            // PointerItem pattern).
            case "PROGRAM-POINTER" or "PROCEDURE-POINTER":
                return Usage.ProgramPointer;
            // USAGE FUNCTION-POINTER: the introduction gate (0900 below 2014)
            // fires from DataDescriptionGates.Of; the caller synthesizes PicInfo.FunctionPointerItem with the mandatory
            // TO function-prototype-name operand (PICTURE-less, the ProgramPointerItem pattern).
            case "FUNCTION-POINTER":
                return Usage.FunctionPointer;
            // USAGE MESSAGE-TAG (§2023:13.18.60.4 GR9): the data half of the asynchronous messaging
            // facility (Annex A.3 item 4). It exists from 2023 only (§2023:8.9 reserves the word then; Annex E.2 item
            // 25); below that the VersionConformancePass answers with COBOL0900 (usage-message-tag-2023). The
            // caller binds PicInfo.MessageTagItem, the message-tag carrier.
            case "MESSAGE-TAG":
                return Usage.MessageTag;
            // OBJECT REFERENCE: the only gate is the introduction gate (0900 below 2002; the registry row is
            // silent at 2002+); the caller synthesizes PicInfo.ObjectReferenceItem with the declared class name
            // (PICTURE-less per §2023:13.18.60.4, the IndexItem pattern).
            case "OBJECT REFERENCE":
                return Usage.ObjectReference;
            // The fixed-width binary usages: the only gate is the introduction gate
            // (0900 below 2002; the registry row is silent at 2002+, like POINTER / OBJECT REFERENCE). The
            // caller synthesizes PicInfo.BinaryItem (PICTURE-less per §2023:13.16.3 SR8; the IndexItem pattern).
            case "BINARY-CHAR":
                return Usage.BinaryChar;
            case "BINARY-SHORT" or "SIGNED-SHORT" or "UNSIGNED-SHORT":
                return Usage.BinaryShort;
            case "BINARY-LONG" or "BINARY-INT" or "SIGNED-INT" or "UNSIGNED-INT":
                return Usage.BinaryLong;
            // The long of the C language is eight bytes here on every platform, so a record is the same on all of them.
            case "BINARY-DOUBLE" or "BINARY-LONG-LONG" or "BINARY-C-LONG" or "SIGNED-LONG" or "UNSIGNED-LONG":
                return Usage.BinaryDouble;
            // COMP-X with a numeric PICTURE; an X PICTURE makes it a fixed-width usage (UsageClauseRules.SizeCompX).
            case "COMP-X":
                return Usage.Binary;
            case "FLOAT-SHORT":   // the implementor-defined float trio (§2023:13.18.60.4 GR13)
                return Usage.FloatShort;
            case "FLOAT-LONG":
                return Usage.FloatLong;
            case "FLOAT-EXTENDED":
                return Usage.FloatExtended;
            // The COBOL-2014 IEEE-754 interchange float family (§2023:13.18.60.4 GR14-18). binary32/64 map exactly to
            // native float/double (the pinned ISO/IEC 60559:2020 formats are conforming). The
            // introduction gate (0900 below 2014) fires from DataDescriptionGates.Of.
            case "FLOAT-BINARY-32":
                return Usage.FloatBinary32;
            case "FLOAT-BINARY-64":
                return Usage.FloatBinary64;
            case "FLOAT-BINARY-128":
                return Usage.FloatBinary128;
            case "FLOAT-DECIMAL-16":
                return Usage.FloatDecimal16;
            case "FLOAT-DECIMAL-34":
                return Usage.FloatDecimal34;
            default:
                return null;
        }
    }
}
