// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The USAGE clause's keywords and the <see cref="Usage"/> each names (ISO §2023:13.18.60.2).</summary>
internal static class UsageKeywords
{
    /// <summary>
    /// Map a COBOL usage keyword (e.g. <c>COMP-3</c>) to a <see cref="Usage"/>. EVERY grammar-accepted keyword
    /// (the ISO §2023:13.18.60 inventory in <c>CobolData.g4 usageClause/usageKeyword</c>) is recognized EXPLICITLY —
    /// the historical silent catch-all mapped the whole 2002 inventory (NATIONAL, BIT, POINTER, OBJECT
    /// REFERENCE, the FLOAT-x and BINARY-x families) to <see cref="Usage.Display"/>, a wrong-answer misbind (the
    /// W2 loud-guard sweep). An unrecognized keyword is a LOUD internal error — never Display. (The former
    /// <c>out bool skeleton</c> overload is DELETED, P5.11c: every keyword has been LIVE since the 14g.1
    /// introduction-gate migration and nothing ever set the flag — the parameter was constant-false dead code.)
    /// </summary>
    public static Usage ParseUsage(string? keyword, EditionContext edition, string where)
    {
        // ⛔ THE ONE PLACE A USAGE SPELLING IS RECOGNIZED, so it is also the one place a NONSTANDARD one is named
        // (ISO §2023:4.2.10): COMP-1 … COMP-5 and their COMPUTATIONAL-n long spellings are vendor
        // spellings of usages ISO defines under other words (FLOAT-SHORT, FLOAT-LONG, PACKED-DECIMAL, BINARY, …).
        // The register row carries the spellings, so a new vendor usage word is flagged by adding it to its row.
        if (keyword is not null && NonstandardExtensionRegister.ForUsageSpelling(keyword) is { } extension)
            edition.Extension(extension, $"{where}: USAGE {keyword.ToUpperInvariant()}");
        if (UsageOfKeyword(keyword) is not { } usage)
        {
            // The grammar admits nothing else — reaching here is a compiler defect (a new grammar
            // alternative without its UsageOfKeyword arm). LOUD, never a silent Display misbind.
            edition.Error(DiagnosticCatalog.UsageKeywordUnmappedInternal,
                $"internal: unrecognized USAGE keyword '{keyword}' — {where} (ISO §2023:13.18.60; every "
                + "grammar-accepted usage keyword must have an explicit UsageOfKeyword mapping)");
            return Usage.Display;
        }
        string ieee60559 = edition.Edition.CiteFrom2014("ISO/IEC/IEEE 60559:2011", "ISO/IEC 60559:2020");
        switch (usage)
        {
            // FLOAT-BINARY-128 (binary128, GR16) and FLOAT-DECIMAL-16/34 (decimal64/128, GR17-18) are
            // PROCESSOR-DEPENDENT language elements (Annex A.3 items 17/19): .NET has no IEEE binary128 or IEEE
            // decimal64/128 type, and GR16-18 PIN the formats (a double/System.Decimal approximation would be
            // NON-conforming — the P12 re-scout catch). Documented non-support — rejected LOUD (never a silent wrong
            // representation). The member flows through so the 2014 introduction gate still fires below 2014.
            case Usage.FloatBinary128:
                edition.Error(DiagnosticCatalog.FloatUsageUnsupported, $"{where}: USAGE FLOAT-BINARY-128 ({ieee60559} binary128, "
                    + "ISO " + edition.Edition.CiteFrom2014("§2014:13.18.60.3 GR15", "§2023:13.18.60.4 GR16") + $") is a processor-dependent language element not supported by WiseOwl COBOL "
                    + "(" + edition.Edition.CiteFrom2014("Annex A.3 item 11", "Annex A.3 item 17") + $"): .NET provides no IEEE 754 binary128 type, and the rule pins the format so a "
                    + "double-backed approximation would be non-conforming");
                break;
            case Usage.FloatDecimal16:
                edition.Error(DiagnosticCatalog.FloatUsageUnsupported, $"{where}: USAGE FLOAT-DECIMAL-16 ({ieee60559} decimal64, "
                    + "ISO " + edition.Edition.CiteFrom2014("§2014:13.18.60.3 GR16", "§2023:13.18.60.4 GR17") + $") is a processor-dependent language element not supported by WiseOwl COBOL "
                    + "(" + edition.Edition.CiteFrom2014("Annex A.3 item 13", "Annex A.3 item 19") + $"): .NET provides no IEEE 754 decimal64 type (System.Decimal is a different "
                    + "format)");
                break;
            case Usage.FloatDecimal34:
                edition.Error(DiagnosticCatalog.FloatUsageUnsupported, $"{where}: USAGE FLOAT-DECIMAL-34 ({ieee60559} decimal128, "
                    + "ISO " + edition.Edition.CiteFrom2014("§2014:13.18.60.3 GR17", "§2023:13.18.60.4 GR18") + $") is a processor-dependent language element not supported by WiseOwl COBOL "
                    + "(" + edition.Edition.CiteFrom2014("Annex A.3 item 13", "Annex A.3 item 19") + $"): .NET provides no IEEE 754 decimal128 type");
                break;
        }
        return usage;
    }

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
            // USAGE NATIONAL / BIT — LIVE (Phase 4a track (a)): only the introduction gate remains (0900
            // below 2002; the registry rows are silent at 2002+), the POINTER/BINARY-CHAR pattern. Picture
            // conformance (SR5/SR12/SR13/SR20) is Analyze's job; a picture-LESS elementary entry is caught at
            // the group-fixup pass (DescriptionInheritance.UsageInheritanceWalk — a group header legally sheds the usage to
            // its subordinates per §2023:13.18.60.4 GR1).
            case "NATIONAL":
                return Usage.National;
            case "BIT":
                return Usage.Bit;
            // USAGE POINTER — LIVE (Phase-4b increment 1): only the introduction gate remains (0900 below
            // 2002; the registry row is silent at 2002+), like OBJECT REFERENCE. The caller synthesizes
            // PicInfo.PointerItem (PICTURE-less, the IndexItem pattern).
            case "POINTER":
                return Usage.Pointer;
            // USAGE PROGRAM-POINTER — LIVE (P10 Step 7): the introduction gate (0900 below 2002) fires from
            // DataDescriptionGates.Of; the caller synthesizes PicInfo.ProgramPointerItem (PICTURE-less, the
            // PointerItem pattern). The restricted TO-prototype form stages loud at the BindEntry site.
            case "PROGRAM-POINTER":
                return Usage.ProgramPointer;
            // USAGE FUNCTION-POINTER: the introduction gate (0900 below 2014)
            // fires from DataDescriptionGates.Of; the caller synthesizes PicInfo.FunctionPointerItem with the MANDATORY
            // TO function-prototype-name operand (PICTURE-less, the ProgramPointerItem pattern). Refusing it here
            // with the 0899 staged-loud band would leave the entry with no PicInfo at all, and
            // `01 FP USAGE FUNCTION-POINTER TO FPROTO.` would draw a COBOL0881 "a PICTURE clause shall be
            // specified" AND a COBOL0844 calling the item "of category alphanumeric" on top of the stage.
            case "FUNCTION-POINTER":
                return Usage.FunctionPointer;
            // USAGE MESSAGE-TAG (§2023:13.18.60.4 GR9) — the data half of the asynchronous messaging
            // facility (Annex A.3 item 4). It exists from 2023 only (§2023:8.9 reserves the word then; Annex E.2 item
            // 25); below that the VersionConformancePass answers with COBOL0900 (usage-message-tag-2023). The
            // caller binds PicInfo.MessageTagItem, the message-tag carrier.
            case "MESSAGE-TAG":
                return Usage.MessageTag;
            // LIVE as of the Phase-3 OO spine: only the introduction gate remains (0900 below 2002 — the
            // registry row is silent at 2002+); the caller synthesizes PicInfo.ObjectReferenceItem with the
            // declared class name (PICTURE-less per §2023:13.18.60.4, the IndexItem pattern).
            case "OBJECT REFERENCE":
                return Usage.ObjectReference;
            // The fixed-width binary usages — LIVE (Phase 4 M2-DATA-1): only the introduction gate remains
            // (0900 below 2002; the registry row is silent at 2002+, like POINTER / OBJECT REFERENCE). The
            // caller synthesizes PicInfo.BinaryItem (PICTURE-less per §2023:13.16.3 SR8; the IndexItem pattern).
            case "BINARY-CHAR":
                return Usage.BinaryChar;
            case "BINARY-SHORT":
                return Usage.BinaryShort;
            case "BINARY-LONG":
                return Usage.BinaryLong;
            case "BINARY-DOUBLE":
                return Usage.BinaryDouble;
            case "FLOAT-SHORT":   // the implementor-defined float trio (§2023:13.18.60.4 GR13) — LIVE (Phase 6a, D16)
                return Usage.FloatShort;
            case "FLOAT-LONG":
                return Usage.FloatLong;
            case "FLOAT-EXTENDED":
                return Usage.FloatExtended;
            // The COBOL-2014 IEEE-754 interchange float family (§2023:13.18.60.4 GR14-18). binary32/64 map EXACTLY to
            // native float/double (the pinned ISO/IEC 60559:2020 formats are conforming) — LIVE (P12 wave 3). The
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
