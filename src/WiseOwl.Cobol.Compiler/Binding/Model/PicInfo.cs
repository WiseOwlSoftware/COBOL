// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The data category a PICTURE describes (ISO/IEC 1989:2023 §2023:8.4.2).</summary>
public enum PicCategory
{
    /// <summary>A group item (no PIC) — maps to a C# <c>record struct</c>.</summary>
    Group,
    /// <summary>Alphanumeric (<c>X</c>) or alphabetic (<c>A</c>) — maps to <see cref="string"/>.</summary>
    Alphanumeric,
    /// <summary>Numeric (<c>9</c>/<c>S</c>/<c>V</c>/<c>P</c>) — maps to <see cref="long"/> or <see cref="decimal"/>.</summary>
    Numeric,
    /// <summary>Numeric-edited (<c>Z * $ , . + - CR DB B 0</c>) — a formatted display image; later slice.</summary>
    NumericEdited,
    /// <summary>National (<c>PIC N</c> / <c>USAGE NATIONAL</c>, ISO §2023:8.5.2.10 / §2023:13.18.40.4 GR9/GR14) — LIVE
    /// (Phase 4a track (a)): one .NET UTF-16 <see cref="char"/> per national position over the string substrate
    /// (the documented D-N1 implementor choice; §2023:13.18.60.4 GR8 + §2023:8.1.2 NOTE 2 leave the size implementor-
    /// specified). Width machinery is CHARACTER-position based throughout. A REDEFINES class does not refuse a
    /// national leaf: one predicate carries the byte-window carriage gate, and a national leaf on either side of a REDEFINES
    /// class is a MOVE receiver like its DISPLAY twin (§2023:13.18.60.4 GR2, pinned by
    /// <c>conformance:cases/13.18.60-USAGE/pb572_national_redefines_receiver</c>).</summary>
    National,
    /// <summary>Boolean (<c>PIC 1</c>, optionally <c>USAGE BIT</c>, ISO §2023:8.5.2.5 / §2023:13.18.40.4 GR8) — LIVE
    /// (Phase 4a track (a)): one alphanumeric character '0'/'1' per boolean position (the §2023:13.18.40.4 GR14 R14
    /// representation license — a permanently conforming choice, D-B1); byte=char holds, so boolean leaves ride
    /// every character surface. True bit-packing stays an optional future representation (residue).</summary>
    Boolean,
    /// <summary>Object reference (ISO §2023:8.5.2.14; USAGE OBJECT REFERENCE [class-name], §2023:13.18.60.4) — LIVE as of
    /// the Phase-3 OO spine: a PICTURE-less elementary item holding a .NET object reference (typed → the class's
    /// C# type, universal → <c>object?</c>; <see cref="PicInfo.ObjectRef"/>). Occupies NO character
    /// positions — it never participates in a group's character image (its size is implementor-defined storage,
    /// not part of the §2023:13.18.60.4 GR4 image rules; a whole-group image over one is rejected loud).</summary>
    ObjectReference,
    /// <summary>Data pointer (USAGE POINTER, ISO §2023:8.5.2.6 / §2023:13.18.60) — LIVE as of Phase-4b increment 1: a
    /// PICTURE-less elementary item holding a data address, carried by the runtime <c>ManagedPointer</c>
    /// (feedback_one_mechanism_per_job — the ONE managed-ref carrier; never an 8-byte handle). Increment 1 holds
    /// only NULL (SET TO NULL / pointer, equality); ADDRESS OF / BASED / ALLOCATE are increment 2+.</summary>
    Pointer,
    /// <summary>Program pointer (USAGE PROGRAM-POINTER, ISO §2023:8.5.2.15 / §2023:13.18.60.4 GR24) — LIVE (P10 Step 7): a
    /// PICTURE-less elementary item that may contain the address of a program — for a COBOL program, an
    /// OUTERMOST program's externalized identity — carried by the runtime <c>ProgramPointer</c> and resolved
    /// through the ONE run-unit <c>ProgramTable</c> (SET … TO ENTRY §2023:8.4.3.13; CALL §2023:14.9.4.3 SR1; relations
    /// §2023:8.8.4.2.16). Occupies NO character positions (the Pointer/ObjectReference image posture).</summary>
    ProgramPointer,
    /// <summary>Function pointer (USAGE FUNCTION-POINTER TO function-prototype-name-1, ISO §2023:8.5.2.7 /
    /// §2023:13.18.60.4 GR26) — LIVE: a PICTURE-less elementary item that "may contain the
    /// address of a function", carried by the runtime <c>FunctionPointer</c> and resolved through the ONE
    /// run-unit <c>ProgramTable</c> (<c>ADDRESS OF FUNCTION</c> §2023:8.4.3.12; SET Format 8 §2023:14.9.39.4 GR14;
    /// relations §2023:8.8.4.2.16). ⛔ EVERY function-pointer is RESTRICTED: §2023:13.18.60.2's general format prints
    /// <c>FUNCTION-POINTER TO function-prototype-name-1</c> with no brackets (measured on the printed folio 503),
    /// unlike its bracketed POINTER and PROGRAM-POINTER neighbours — so <see cref="PicInfo.RestrictedPrototypeName"/>
    /// is never null on this category and GR26's signature invariant always has a prototype to compare against.
    /// Occupies NO character positions (the Pointer/ProgramPointer image posture).</summary>
    FunctionPointer,
    /// <summary>Message tag (USAGE MESSAGE-TAG, ISO §2023:8.5.2.9 / §2023:13.18.60.4 GR9) — LIVE: a PICTURE-less
    /// elementary item of class message-tag, carried by the runtime <c>MessageTag</c> (a managed slot, DOC-A.1-212); its
    /// initial state and NULL are <c>MessageTag.Null</c> (§2023:13.18.63.4 GR4). Occupies NO character positions of its own
    /// (the Pointer/FunctionPointer image posture).</summary>
    MessageTag,
}

/// <summary>A SIGN clause's content (ISO §2023:13.18.52): position (LEADING/TRAILING) and SEPARATE CHARACTER mode.
/// Captured per data-description entry — including on a GROUP item, whose clause applies to every subordinate
/// signed numeric item with the NEAREST enclosing clause taking precedence (§2023:13.18.52.4 GR1–3).</summary>
public sealed record SignSpec(bool Leading, bool Separate);

/// <summary>The GROUP-USAGE clause (ISO §2023:13.18.29; data-model design D20): None for an ordinary
/// group — "an alphanumeric group item" (GR3) — Bit / National for a bit group / national group, declared by the
/// clause or implied for every group subordinate to one (SR2/SR3).</summary>
public enum GroupUsage
{
    /// <summary>No GROUP-USAGE clause specified or implied — an alphanumeric group item (§2023:13.18.29.4 GR3).</summary>
    None,
    /// <summary>GROUP-USAGE BIT — a bit group: class and category boolean, treated as an elementary item of usage bit
    /// described with PICTURE 1(m) (§2023:13.18.29.4 GR1).</summary>
    Bit,
    /// <summary>GROUP-USAGE NATIONAL — a national group: class and category national, treated as an elementary item
    /// of usage national described with PICTURE N(m) (§2023:13.18.29.4 GR2).</summary>
    National,
}

/// <summary>The physical representation a <c>USAGE</c> clause selects.</summary>
public enum Usage
{
    /// <summary>USAGE DISPLAY (the default) — character form.</summary>
    Display,
    /// <summary>USAGE BINARY (and the vendor spelling COMP-4) — radix 2 (§2023:13.18.60.4 GR4).</summary>
    Binary,
    /// <summary>USAGE COMPUTATIONAL, which COMP abbreviates (§2023:13.18.60.3 SR6; §1985:VI.5.14.3 SR4) — a usage of its own
    /// in every edition, whose radix and format the implementor specifies (§2023:13.18.60.4 GR6; §1985:VI.5.14.4 GR4; Annex A
    /// item 208). WiseOwl COBOL's choice is the BINARY representation: <see cref="UsageFamilies.Representation"/> is the one
    /// place that says so, and every representation question asks it. The member keeps the usage the program declared,
    /// so a message names COMPUTATIONAL, never BINARY, for a COMP item.</summary>
    Computational,
    /// <summary>COMP-3 / PACKED-DECIMAL — packed decimal.</summary>
    Packed,
    /// <summary>COMP-5 — native binary (no PICTURE truncation).</summary>
    Comp5,
    /// <summary>COMP-1 — single-precision float.</summary>
    Float,
    /// <summary>COMP-2 — double-precision float.</summary>
    Double,
    /// <summary>USAGE INDEX — an index data item (class index, ISO §2023:13.18.60): holds an occurrence number, which in
    /// the typed-native model IS the index representation (a <c>long</c>, DESIGN §3.5). Only SET, SEARCH,
    /// and relation conditions may reference it; SET copies it UNCHANGED (no PICTURE store, §2023:14.9.39.4 GR2b).</summary>
    Index,
    /// <summary>USAGE OBJECT REFERENCE (ISO §2023:13.18.60.4 / §2023:8.5.2.14) — LIVE (the Phase-3 OO spine): a .NET
    /// reference field (typed or universal — <see cref="PicInfo.ObjectRef"/>); zero character positions.</summary>
    ObjectReference,

    // ── The post-'85 §2023:13.18.60 usage inventory — every member is LIVE (each keyword's ConstructRegistry
    // introduction gate fires COBOL0900 below its edition, silent at/above; UsageKeywords.ParseUsage maps
    // the full grammar inventory explicitly). The former W2 usage-skeleton scaffolding — the sentinel shapes,
    // IsUnimplementedSkeleton, and the throw guards on the storage-mapping switches — is DELETED (P5.11c):
    // nothing had constructed a skeleton usage since the 14g.1 introduction-gate migration. ──

    /// <summary>USAGE NATIONAL (ISO §2023:13.18.60.3 SR12/SR13/SR20 / §2023:8.5.2.10) — LIVE (Phase 4a track (a)):
    /// the usage of every category-national item (implied by PIC N without a USAGE clause, SR13a); stored as a
    /// .NET string, one UTF-16 char per national position (D-N1). The SR12 national-form NUMERIC/boolean legs
    /// (PIC 9/PIC 1 USAGE NATIONAL) are LIVE too: the item is its DISPLAY twin in a different
    /// character set, and BLANK WHEN ZERO defines it numeric-edited like the twin.</summary>
    National,
    /// <summary>USAGE BIT (ISO §2023:13.18.60.3 SR5 / §2023:8.5.2.5 category boolean) — LIVE (Phase 4a track (a)):
    /// maps to the SAME one-'0'/'1'-character-per-position string storage as a display-form boolean item (the
    /// §2023:13.18.40.4 GR14 R14 representation license, D-B1); the member stays distinct for declaration fidelity
    /// (SR5 checking) and a future opt-in packed representation.</summary>
    Bit,
    /// <summary>USAGE POINTER (ISO §2023:13.18.60 / §2023:8.5.2.6 data-pointer) — LIVE (Phase-4b increment 1): the
    /// ManagedPointer carrier (<see cref="PicCategory.Pointer"/>).</summary>
    Pointer,
    /// <summary>USAGE PROGRAM-POINTER (ISO §2023:13.18.60.4 GR24 / §2023:8.5.2.15) — LIVE (P10 Step 7): the ProgramPointer
    /// carrier (<see cref="PicCategory.ProgramPointer"/>); the restricted TO-prototype form (GR25) stages loud.</summary>
    ProgramPointer,
    /// <summary>USAGE FUNCTION-POINTER (ISO §2023:13.18.60) — recognized, STAGED LOUD (P10 Step 7): function
    /// prototypes are the P13 repository work; ParseUsage rejects with the named 0899-band descriptor and the
    /// member exists so the 2014 introduction gate (DataDescriptionGates.Of) still fires below 2014.</summary>
    FunctionPointer,
    /// <summary>USAGE MESSAGE-TAG (ISO §2023:13.18.60.4 GR9; COBOL-2023, Annex E.2 item 25) — LIVE: the
    /// message-tag carrier (<see cref="PicCategory.MessageTag"/>), the data-item half of the asynchronous messaging
    /// facility (Annex A.3 item 4). Below 2023 the COBOL0900 introduction gate (usage-message-tag-2023) answers.</summary>
    MessageTag,
    /// <summary>USAGE FLOAT-SHORT (ISO §2023:13.18.60; the §2023:13.18.59 D16 split) — LIVE (Phase 6a): the implementor-
    /// defined float trio maps FLOAT-SHORT → <c>float</c> (§2023:13.18.60.4 GR13; <see cref="PicInfo.IsFloat"/> /
    /// <see cref="PicInfo.IsSingle"/>).</summary>
    FloatShort,
    /// <summary>USAGE FLOAT-LONG (ISO §2023:13.18.60) — LIVE (Phase 6a): maps to <c>double</c>.</summary>
    FloatLong,
    /// <summary>USAGE FLOAT-EXTENDED (ISO §2023:13.18.60) — LIVE (Phase 6a): maps to <c>double</c> (no .NET quad;
    /// the §2023:13.18.60.4 GR13 subset nesting).</summary>
    FloatExtended,
    /// <summary>USAGE FLOAT-BINARY-32 (ISO §2023:13.18.60.4 GR14 — ISO/IEC 60559:2020 binary32; COBOL-2014) — LIVE
    /// (P12 wave 3): maps EXACTLY to .NET <c>float</c> (the pinned IEEE interchange format is conforming).</summary>
    FloatBinary32,
    /// <summary>USAGE FLOAT-BINARY-64 (ISO §2023:13.18.60.4 GR15 — binary64; COBOL-2014) — LIVE (P12 wave 3): maps
    /// EXACTLY to .NET <c>double</c> (conforming).</summary>
    FloatBinary64,
    /// <summary>USAGE FLOAT-BINARY-128 (ISO §2023:13.18.60.4 GR16 — binary128; COBOL-2014) — PROCESSOR-DEPENDENT
    /// NON-SUPPORT (Annex A.3 item 17): .NET has no IEEE binary128 type, and GR16 PINS the format (backing it by
    /// <c>double</c> would be non-conforming), so ParseUsage rejects it LOUD (COBOL1564). The member exists so
    /// the 2014 introduction gate still fires below 2014.</summary>
    FloatBinary128,
    /// <summary>USAGE FLOAT-DECIMAL-16 (ISO §2023:13.18.60.4 GR17 — ISO/IEC 60559:2020 decimal64; COBOL-2014) —
    /// PROCESSOR-DEPENDENT NON-SUPPORT (Annex A.3 item 19): .NET has no IEEE decimal64 type (System.Decimal is a
    /// different format), and GR17 PINS it, so ParseUsage rejects it LOUD (COBOL1564).</summary>
    FloatDecimal16,
    /// <summary>USAGE FLOAT-DECIMAL-34 (ISO §2023:13.18.60.4 GR18 — decimal128; COBOL-2014) — PROCESSOR-DEPENDENT
    /// NON-SUPPORT (Annex A.3 item 19): rejected LOUD (COBOL1564), the FLOAT-DECIMAL-16 twin.</summary>
    FloatDecimal34,
    /// <summary>USAGE BINARY-CHAR [SIGNED|UNSIGNED] (ISO §2023:13.18.60.4 GR12) — LIVE (Phase 4 M2-DATA-1): a
    /// PICTURE-less native 1-byte two's-complement integer (SIGNED −128..127, UNSIGNED 0..255), realized on the
    /// COMP-5 BinaryCapacity discipline (<see cref="PicInfo.BinaryItem"/>).</summary>
    BinaryChar,
    /// <summary>USAGE BINARY-SHORT (ISO §2023:13.18.60.4 GR12) — LIVE (Phase 4): a native 2-byte integer
    /// (SIGNED −32768..32767, UNSIGNED 0..65535).</summary>
    BinaryShort,
    /// <summary>USAGE BINARY-LONG (ISO §2023:13.18.60.4 GR12) — LIVE (Phase 4): a native 4-byte integer
    /// (SIGNED −2^31..2^31−1, UNSIGNED 0..2^32−1).</summary>
    BinaryLong,
    /// <summary>USAGE BINARY-DOUBLE (ISO §2023:13.18.60.4 GR12) — LIVE (Phase 4): a native 8-byte integer
    /// (SIGNED −2^63..2^63−1, UNSIGNED 0..2^64−1; stored as <see cref="Int128"/>).</summary>
    BinaryDouble,
}

/// <summary>The two usage FAMILIES the standard names as terms and then legislates over by name — ISO §2023:3.166
/// "standard binary floating-point usages: usages float-binary-32, float-binary-64, and float-binary-128" and
/// §2023:3.167 "standard decimal floating-point usages: usages float-decimal-16 and float-decimal-34". Written down
/// ONCE: at least four rules key on these exact sets (§2023:13.18.60.4 GR19c/GR19d/GR20, §2023:11.9.8.3 SR1-SR3, §2023:11.9.9.3
/// SR1-SR6, §15.x's standard-decimal-arithmetic argument rules), and the alternative is the same or-chain spelled
/// out at each of them — where the NEXT member of a family (a future float-binary-256, say) would be added to some
/// and missed at others.</summary>
public static class UsageFamilies
{
    /// <summary>⛔ THE ONE PLACE A USAGE IS IDENTIFIED WITH ANOTHER: the usage whose storage form, width, capacity and
    /// clause identity <paramref name="usage"/> takes. USAGE COMPUTATIONAL leaves its radix and format to the implementor
    /// (§2023:13.18.60.4 GR6; §1985:VI.5.14.4 GR4; Annex A item 208, docs/CONFORMANCE.md), and WiseOwl COBOL represents it
    /// exactly as USAGE BINARY (§2023:13.18.60.4 GR4). COMP-1 and COMP-2 are this implementation's spellings of FLOAT-SHORT and
    /// FLOAT-LONG (<see cref="UsageWord"/>), so each is that usage. Every other usage is its own representation. A site that asks
    /// how an item is stored asks this, one that asks whether two entries specify the same usage asks
    /// <see cref="UsageSpecification"/>, and a site that names the usage reads the member.</summary>
    public static Usage Representation(Usage usage) => usage switch
    {
        Usage.Computational => Usage.Binary,
        Usage.Float => Usage.FloatShort,
        Usage.Double => Usage.FloatLong,
        _ => usage,
    };

    /// <summary>ISO §2023:3.166 — the standard BINARY floating-point usages.</summary>
    public static bool IsStandardBinaryFloat(Usage u) =>
        u is Usage.FloatBinary32 or Usage.FloatBinary64 or Usage.FloatBinary128;

    /// <summary>ISO §2023:3.167 — the standard DECIMAL floating-point usages.</summary>
    public static bool IsStandardDecimalFloat(Usage u) => u is Usage.FloatDecimal16 or Usage.FloatDecimal34;

    /// <summary>⛔ THE USAGES THIS IMPLEMENTATION DOES NOT PROVIDE: FLOAT-BINARY-128 (Annex A.3 item 17) and the standard decimal
    /// floating-point usages (item 19), processor-dependent elements whose formats §2023:13.18.60.4 GR16 to GR18 pin and .NET has no type
    /// for. <c>UsageKeywords.ParseUsage</c> refuses each where it is written (COBOL1564), and an item of one binds as a refused description
    /// (<c>DataDescriptionGates.RefuseIfUnavailable</c>), so nothing that reads the item reports again.</summary>
    public static bool IsNotProvided(Usage u) => u is Usage.FloatBinary128 || IsStandardDecimalFloat(u);

    /// <summary>The union — every usage the §2023:13.18.60.2 general format prints an endianness-phrase on (and the
    /// only usages §2023:13.18.60.4 GR19c/d give an implied phrase). The implementor-defined float usages
    /// (COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED) are deliberately OUTSIDE it: GR13/GR21 leave their
    /// representation to the implementor, and WiseOwl COBOL pins them big-endian (Annex A.1 item 48).</summary>
    public static bool IsStandardFloat(Usage u) => IsStandardBinaryFloat(u) || IsStandardDecimalFloat(u);

    /// <summary>The four fixed-width binary usages — ISO §2023:13.18.60.4 GR12, "The usages binary-char, binary-short,
    /// binary-long, and binary-double define integer numeric data items", the set the standard names member by
    /// member wherever a rule reads it (§2023:14.9.25.3 SR8, §2023:13.18.60.4 GR12's range table) and the only usages
    /// whose §2023:13.18.60.2 general-format line prints the SIGNED / UNSIGNED choice (<see cref="UsagePhraseRules"/>).
    /// Written down ONCE for the reason the float families above are: the same four-member or-chain spelled
    /// out at each reader is where the next reader drifts.</summary>
    public static bool IsFixedWidthBinary(Usage u) =>
        u is Usage.BinaryChar or Usage.BinaryShort or Usage.BinaryLong or Usage.BinaryDouble;

    /// <summary>⛔ THE USAGE PAIR THE CHARACTER-FORM CLAUSES NAME — "usage display or usage national" — written down
    /// ONCE. ISO §2023:13.18.8.3 SR2 ("The subject of the entry shall be implicitly or explicitly
    /// described as usage display or usage national") is the SCREEN of BLANK WHEN ZERO and §2023:13.18.8.4 GR2 ("If the
    /// subject of the entry is described by its picture character-string as category numeric, the BLANK WHEN ZERO
    /// clause defines the item as numeric-edited") is its PROMOTION; the promotion once spelled the pair as the
    /// single <c>Usage.Display</c> its screen had been widened beyond, so a national-usage numeric item was
    /// admitted by the screen and never defined numeric-edited. Both ask this predicate, so a usage a rule admits
    /// is admitted by the screen and the promotion alike. It answers the USAGE sentence only; a rule that also
    /// requires an elementary item or a category adds that itself. The item-level twin (a group's usage, a
    /// strongly-typed group's leaves) is <c>ItemCategory.IsDisplayOrNationalUsage</c>.</summary>
    public static bool IsDisplayOrNational(Usage u) => u is Usage.Display or Usage.National;

    /// <summary>⛔ THE PICTURE-LESS USAGES — ISO §2023:13.16.3 SR8's named set, written down ONCE. "The PICTURE
    /// clause shall not be specified for the subject of a RENAMES clause or for an item whose usage is
    /// binary-char, binary-short, binary-long, binary-double, float-short, float-long, float-extended, index,
    /// message-tag, object reference, pointer, function-pointer, or program-pointer. For any other entry
    /// describing an elementary item, a PICTURE clause shall be specified except as indicated in Syntax rule 9."
    /// So the predicate is a BICONDITIONAL and both directions are load-bearing: true ⇒ a written PICTURE is a
    /// violation and the usage alone fixes the representation; false ⇒ a PICTURE is REQUIRED (SR9's
    /// VALUE-implied picture aside), and an elementary item without one is nonconforming, not a zero-length cell.
    ///
    /// <para>⛔ ONE table, THREE readers — <c>DataEntryBinder.BindEntry</c> screens an entry's OWN clause against it,
    /// <c>UsageInheritancePass</c> screens the usage an elementary item acquires by §2023:13.18.60.4 GR1
    /// group inheritance, and the drift test <c>UsageInheritanceTests</c> enumerates <see cref="Usage"/> against
    /// it. The same fact written down twice as two hand-lists (the shed list
    /// in <c>ResolveIndexItems</c> and the inherited set in <c>InheritUsageClauses</c>) can disagree, and a usage in neither
    /// produces a ZERO-LENGTH elementary item with no diagnostic.</para>
    ///
    /// <para><b>DETERMINATION — the five COBOL-2014 standard float usages.</b> SR8's list names float-short,
    /// float-long and float-extended but NOT float-binary-32/-64/-128 or float-decimal-16/-34, which §2023:13.18.60.2
    /// acquired later; read literally, SR8's second sentence would then REQUIRE a picture character-string on a
    /// binary32 item. No picture character-string can describe one: §2023:13.18.60.4 GR14/GR15/GR16/GR17/GR18 PIN each
    /// of those usages to a named ISO/IEC 60559:2020 interchange format, and §2023:13.18.40 has no form that denotes
    /// one. They are therefore treated as picture-less, which is also what the compiler has always done on the
    /// written-clause path (COBOL1521). COMP-1 / COMP-2 need no determination — they are this implementation's
    /// spellings of float-short / float-long (docs/CONFORMANCE.md item 22), which SR8 names.</para></summary>
    public static bool IsPictureless(Usage u) => u
        // ── §2023:13.16.3 SR8's list, verbatim ──
        is Usage.BinaryChar or Usage.BinaryShort or Usage.BinaryLong or Usage.BinaryDouble
        or Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
        or Usage.Index or Usage.ObjectReference
        or Usage.Pointer or Usage.FunctionPointer or Usage.ProgramPointer
        // message-tag is SR8's thirteenth entry (PicturelessUsageSetDriftTests.EverySr8NamedUsage_WithAMember_IsPictureless)
        or Usage.MessageTag
        // ── COMP-1 / COMP-2: the implementor spellings of SR8's float-short / float-long ──
        or Usage.Float or Usage.Double
        // ── the DETERMINATION above: the standard float usages SR8's list predates ──
        || IsStandardFloat(u);

    /// <summary>⛔ THE ONE SET of usages whose subject admits NO VALUE clause at all — ISO §2023:13.16.3 SR10's four
    /// CLASSES, spelled as the usages §2023:8.5.2.1 Table 2 files under them.
    ///
    /// <para><b>The rule is class-keyed, and it is the data description entry's.</b> §2023:13.16.3 SR10: "The VALUE
    /// clause shall not be specified for data items of class index, message-tag, object, or pointer." Table 2
    /// puts category index in class index (USAGE INDEX), category message-tag in class message-tag, category
    /// object-reference in class object (USAGE OBJECT REFERENCE), and categories data-pointer, function-pointer
    /// and program-pointer in class pointer (USAGE POINTER / FUNCTION-POINTER / PROGRAM-POINTER). So six usages,
    /// one rule. <c>ValueClauseUsageSetDriftTests</c> re-derives the set from SR10 and Table 2 on every run.</para>
    ///
    /// <para>§2023:13.18.63.3 SR9 is the VALUE clause's own restatement of four of them: "The VALUE clause shall not be
    /// specified if a USAGE clause with a phrase of FUNCTION-POINTER, MESSAGE-TAG, OBJECT-REFERENCE, or
    /// PROGRAM-POINTER is also specified." It names the usages a programmer WRITES; SR10 names the classes, and
    /// is the one that reaches USAGE INDEX and the plain data-pointer. ⛔ USAGE INDEX was the arm this set was
    /// missing while it was written from SR9 alone: `77 I USAGE INDEX VALUE 7.` compiled clean
    /// at every edition and the value was LIVE — `SET N TO I` yielded 007, so illegal source silently acquired a
    /// defined initial occurrence number. (No VALUE NULL escape exists for any of them: §2023:8.4.3.10.1 makes NULL "a
    /// predefined address of class pointer or a predefined content of class message-tag", an identifier under
    /// §2023:8.4.3 and not a literal.)</para>
    ///
    /// <para>§2023:13.18.63.4 GR4 is what makes the prohibition harmless rather than a loss of expressiveness: "When
    /// VALUE clauses take effect, data items with a VALUE clause are initialized to the specified value and data
    /// items of class message-tag, class object, and class pointer are initialized to null." The null initial
    /// value is the standard's, with no clause written.</para>
    ///
    /// <para>MESSAGE-TAG's arm is live: `01 M USAGE MESSAGE-TAG VALUE "X".` draws COBOL2168, the
    /// standard's own refusal of the clause on that usage. The FUNCTION-POINTER arm is the one a rule written only over
    /// reachable arms would miss.</para></summary>
    public static bool AdmitsNoValueLiteral(Usage u) => u
        // —— §2023:13.16.3 SR10, class by class through §2023:8.5.2.1 Table 2 ——
        is Usage.Index                                                          // class index
        or Usage.MessageTag                                                     // class message-tag
        or Usage.ObjectReference                                                // class object
        or Usage.Pointer or Usage.FunctionPointer or Usage.ProgramPointer;      // class pointer

    /// <summary>The ISO rule a <see cref="AdmitsNoValueLiteral"/> refusal cites for <paramref name="u"/> — the
    /// VALUE clause's own §2023:13.18.63.3 SR9 where it names the usage, else the data description entry's
    /// §2023:13.16.3 SR10, which names the class. One sentence for both sites that screen the rule (the entry's own
    /// USAGE clause in <c>BindEntry</c>, and the usage an elementary item ACQUIRES from its group under
    /// §2023:13.18.60.4 GR1 in <c>UsageInheritancePass</c>), so the two spellings of one item cannot cite differently.</summary>
    public static string NoValueClauseRule(Usage u, EditionInfo edition) => u switch
    {
        Usage.FunctionPointer or Usage.ObjectReference or Usage.ProgramPointer
            // COBOL-2002 and 2014 have no VALUE rule that names these usages: the data description entry's names the class.
            => edition.CiteRuleFrom2002("§2002:13.14.2 SR10", "§2023:13.18.63.3 SR9; §2023:13.16.3 SR10", y2014: "§2014:13.16.2 SR10"),
        Usage.MessageTag => "ISO §2023:13.18.63.3 SR9; §2023:13.16.3 SR10",
        // COBOL-85 states the index exclusion in the USAGE clause's own rules (kb/Work PB4950).
        Usage.Index => edition.Choose("an index data item — ", "a data item of class index — ") + edition.CiteRuleByChain("§2023:13.16.3 SR10",
            y2002: "§2002:13.14.2 SR10",
            y2014: "§2014:13.16.2 SR10"),
        _ => "a data item of class pointer — " + edition.CiteRuleFrom2002("§2002:13.14.2 SR10", "§2023:13.16.3 SR10", y2014: "§2014:13.16.2 SR10"),
    };

    /// <summary>The §2023:13.18.60 USAGE keyword for a usage, for the §2023:13.18.63.3 SR14 diagnostic text — always a
    /// spelling the programmer could have WRITTEN.
    ///
    /// <para>⛔ DERIVED, not enumerated. <see cref="Usage"/> has 24 members and the enum name hyphenated on its
    /// case/digit boundaries IS the §2023:13.18.60 keyword for all but five of them, so the default arm covers every
    /// member a future usage adds. The bare <c>ToString().ToUpperInvariant()</c> this replaced rendered them as
    /// 'PROGRAMPOINTER', 'FLOATBINARY32' and 'BINARYCHAR' — words no COBOL program contains. The five whose enum
    /// name is not the COBOL word carry an explicit spelling, and <c>UsageWordDriftTests</c> asserts every
    /// member's rendering is made of RESERVED COBOL words, so "automatic" stays true.</para></summary>
    public static string UsageWord(Usage usage) => usage switch
    {
        Usage.Binary => "BINARY",                   // COMP-4 is the dialect spelling
        Usage.Computational => "COMPUTATIONAL",     // COMP is its abbreviation (§2023:13.18.60.3 SR6)
        Usage.Packed => "PACKED-DECIMAL",           // COMP-3 / COMPUTATIONAL-3 are the dialect synonyms
        Usage.Comp5 => "COMPUTATIONAL-5",           // no §2023:13.18.60.2 spelling — the dialect word IS the name
        Usage.Float => "FLOAT-SHORT",               // §2023:13.18.60.2's word; COMP-1 / COMPUTATIONAL-1 the dialect one
        Usage.Double => "FLOAT-LONG",               // COMP-2 / COMPUTATIONAL-2
        Usage.ObjectReference => "OBJECT REFERENCE",   // TWO words in the general format, not one hyphenated
        _ => HyphenateEnumName(usage.ToString()),
    };

    /// <summary>PascalCase (with trailing digit groups) → the COBOL hyphenated word: a hyphen before each
    /// interior capital and before each digit run that follows a non-digit. <c>FloatBinary32</c> →
    /// <c>FLOAT-BINARY-32</c>, <c>BinaryChar</c> → <c>BINARY-CHAR</c>, <c>Display</c> → <c>DISPLAY</c>.</summary>
    private static string HyphenateEnumName(string name)
    {
        var sb = new System.Text.StringBuilder(name.Length + 4);
        for (int i = 0; i < name.Length; i++)
        {
            if (i > 0 && (char.IsUpper(name[i]) || (char.IsDigit(name[i]) && !char.IsDigit(name[i - 1]))))
                sb.Append('-');
            sb.Append(char.ToUpperInvariant(name[i]));
        }
        return sb.ToString();
    }
}

/// <summary>
/// The analyzed PICTURE + USAGE of an elementary item: its category, the numeric profile (digit count, decimal
/// scale, sign) and the .NET type WiseOwl COBOL represents it with. This is pure spec analysis — no byte storage.
/// </summary>
/// <remarks>
/// <para><b>Numeric profile.</b> <see cref="Digits"/> is the count of <c>9</c> positions, <see cref="Scale"/> the
/// number of them after the implied decimal point (<c>V</c>), <see cref="Signed"/> whether an <c>S</c> is present.
/// These drive every <c>CobolNum</c> operation (PIC truncation / ROUNDED / SIZE ERROR).</para>
/// <para>Slice scope: <c>X/A/9/S/V</c> with <c>(n)</c> repetition, and the common usages. Editing symbols and
/// <c>P</c> scaling are recognized into <see cref="PicCategory.NumericEdited"/> / profile but full formatting is a
/// later slice.</para>
/// </remarks>
public sealed record PicInfo(
    PicCategory Category,
    Usage Usage,
    int Length,
    int Digits,
    int Scale,
    bool Signed)
{
    /// <summary>
    /// Where a signed item presents its sign in its DISPLAY image (only meaningful when <see cref="Signed"/>), in the
    /// runtime's own <see cref="NumericSign"/> vocabulary: over-punch for USAGE DISPLAY (trailing by default, leading
    /// under SIGN LEADING), a separate <c>+</c>/<c>-</c> under SIGN SEPARATE, or a binary leading minus for
    /// COMP/COMP-3/COMP-5 (DESIGN §6.4). A typed fact, never the member's name as text: every
    /// screen reads it as the enum, and only a renderer spells it.
    /// </summary>
    public NumericSign SignKind { get; init; } = NumericSign.TrailingOverpunch;

    /// <summary>The item is signed and its sign occupies a character position of its own (SIGN ... SEPARATE:
    /// "this character position is not a digit position", ISO §2023:13.18.52.4 GR6a). The ONE statement of the
    /// separate-sign rule every width and screen reads.</summary>
    public bool HasSeparateSign => Signed && SignKind is NumericSign.LeadingSeparate or NumericSign.TrailingSeparate;

    /// <summary>The item is stored as characters and its operational sign shares a position with a digit, so what it holds is read by the
    /// module's <c>--sign-encoding</c> (ISO §2023:13.18.52.4 GR4; <see cref="WiseOwl.Cobol.Runtime.ModuleRepresentation"/>).</summary>
    public bool HasOverpunchedSign => Category is PicCategory.Numeric && Signed && UsageFamilies.IsDisplayOrNational(Usage)
        && SignKind is NumericSign.LeadingOverpunch or NumericSign.TrailingOverpunch;

    /// <summary>The character positions of a numeric item's zoned (character-form) image: its digit positions
    /// plus the separate sign's own position (<see cref="HasSeparateSign"/>).</summary>
    public int ZonedWidth => Digits + (HasSeparateSign ? 1 : 0);

    /// <summary>This profile is <see cref="Recovery"/>'s — a placeholder for an entry whose PICTURE has ALREADY
    /// been rejected, kept only so the doomed emit stays crash-free (the DEVLOG-597 discipline). It is not an
    /// analysis of anything, so a LATER screen must not read it as one: the §2023:13.18.60.4 GR1 inheritance pass
    /// skips its usage × picture screen on a recovery profile, because the written-clause path never reached
    /// that screen either (<c>PictureAnalyzer.Analyze</c> returns Recovery before it) and the two arms of one
    /// rule must agree. A description is refused by a syntax rule or by its edition gate
    /// (<see cref="RefusingGate"/>); both bind this one profile.</summary>
    public bool IsRecovery { get; init; }

    /// <summary>The refused description tells nothing about the item: its PICTURE, TYPE or SAME AS clause gave no usable
    /// description, so the category, usage and length of this profile are placeholders (<see cref="Recovery"/>). A description refused
    /// only by its edition gate, or only because the usage is not provided, is NOT one: the program said what the item is
    /// (<see cref="RefusedByGate(PicInfo, string)"/>, <see cref="NotProvided"/>), so a statement that breaks a rule for such an item breaks it at
    /// any edition and is a second mistake. A reference to an item whose description is a placeholder answers "refused, already
    /// reported" to every statement (<c>ReferenceResolver</c>, <c>RefResolution.DescriptionRefused</c>), so no statement ever reads it.
    /// Implies <see cref="IsRecovery"/>.</summary>
    public bool IsPlaceholder { get; private init; }

    /// <summary>The construct whose edition gate refused this description (<see cref="RefusedByGate(PicInfo, string)"/>), or
    /// null. Below the edition that introduced a data construct — a national or boolean PICTURE, the floating-point edited
    /// PICTURE, a 2002 usage — the construct is no description of the targeted edition, so the description binds as a
    /// refused one (kb/Work PB7430), and <see cref="ConstructId"/> answers this name so the introduction gate still reports
    /// it. Neither compared nor keyed: no program that compiles holds one.</summary>
    public string? RefusingGate { get; init; }

    /// <summary>⛔ THE 'S' A COBOL-85 BLANK WHEN ZERO PROMOTION TAKES OUT OF THE PROFILE. At --std 85 a
    /// signed numeric PICTURE written with BLANK WHEN ZERO is "considered to be numeric edited" (§1985:VI.5.4.4 GR2), so
    /// <see cref="Category"/> is numeric edited and <see cref="Signed"/> false, yet the PICTURE character-string still
    /// describes a SIGNED NUMERIC item, and that is what the SIGN clause's subject rule asks ("may be specified only for a
    /// numeric data description entry whose PICTURE contains the character 'S'", §1985:VI.5.12.3 SR1, and its Report
    /// Writer twin §1985:XIII.3.17.3 SR1, whose Table 1 of §1985:XIII.3.9.3 SR11 permits SIGN beside BLANK WHEN ZERO). Read
    /// from the recorded PICTURE (<see cref="Clause"/>), never stored beside it: a numeric edited profile whose written
    /// character-string holds an 'S' is exactly such a promotion, because the composition rules refuse 'S' beside every
    /// editing symbol and the 2002 and later texts refuse it beside the clause (§2023:13.18.40.3 SR22).</summary>
    public bool BlankWhenZeroSigned =>
        !IsRecovery && Category is PicCategory.NumericEdited && Clause is { } clause
        && clause.CharacterString.AsSpan().IndexOfAny('S', 's') >= 0;

    /// <summary>Whether BLANK WHEN ZERO made this item numeric-edited (ISO §2023:13.18.8.4 GR2; §1985:VI.5.4.4 GR2): its PICTURE
    /// character-string describes a numeric item, for it holds no symbol but '9', 'S', 'V' and 'P' and their repetition counts
    /// (§2023:13.18.40.4 GR11). Read from the recorded PICTURE as <see cref="BlankWhenZeroSigned"/> is.</summary>
    public bool IsBlankWhenZeroPromotion() =>
        !IsRecovery && Category is PicCategory.NumericEdited && Clause is { } clause
        && clause.CharacterString.AsSpan().IndexOfAnyExcept("9SVPsvp()0123456789") < 0;

    /// <summary>The numeric profile <see cref="IsBlankWhenZeroPromotion()"/> was made from.</summary>
    public PicInfo WithoutBlankWhenZeroPromotion() => this with
    {
        Category = PicCategory.Numeric, EditMask = null, EditingRules = null, Signed = BlankWhenZeroSigned, Length = Digits,
    };

    /// <summary>Whether the PICTURE character-string describes a signed numeric item — category numeric with an 'S', or a
    /// COBOL-85 BLANK WHEN ZERO promotion of one (<see cref="BlankWhenZeroSigned"/>). The ONE question every SIGN clause
    /// subject rule asks of a profile (the elementary screen, the 1985 group screen, the inherited-clause rule).</summary>
    public bool PictureIsSignedNumeric => !IsRecovery && ((Category is PicCategory.Numeric && Signed) || BlankWhenZeroSigned);

    /// <summary>The SEPARATE sign of a <see cref="BlankWhenZeroSigned"/> profile: the numeric edited image gains the sign's
    /// own character position, leading or trailing (§1985:VI.5.12.4 GR6a: "The operational sign will be presumed to be
    /// the leading (or, respectively, trailing) character position"), a fixed '+' insertion that shows '+' or '-' as the
    /// separate sign does, and BLANK WHEN ZERO blanks it with the rest of the item (§1985:VI.5.4.4 GR1). Any other profile,
    /// and a sign that is not SEPARATE (an embedded sign has no position of its own in an edited image), is returned
    /// unchanged. Applied once where the clause reaches the profile: the analysis of the entry's own clause and
    /// <c>DescriptionInheritance.WithInheritedSign</c> for one it did not write.</summary>
    public PicInfo WithBlankWhenZeroSeparateSign(SignSpec? sign) =>
        BlankWhenZeroSigned && sign is { Separate: true } && EditMask is { } mask
            ? this with { EditMask = sign.Leading ? "+" + mask : mask + "+", Length = Length + 1 }
            : this;

    /// <summary>⛔ THE CATEGORY AS AN ANALYSIS OF THE WRITTEN SOURCE — <see langword="null"/> for a
    /// <see cref="IsRecovery"/> profile, whose <see cref="Category"/> is a STORAGE placeholder that only keeps the
    /// doomed emit crash-free. <see cref="Category"/> answers "what shape does the carrier have";
    /// this answers "what category did the program declare", and for an entry whose declaration was already
    /// rejected the honest answer is <i>none known</i>. Every §2023:8.5.2.1 class/category READER that a syntax-rule
    /// screen consults (<c>OperandClass.ClassOfItem</c>, <c>OperandClass.OperandCategory</c>,
    /// <c>ArithmeticReceiverBinder.ScreenResultant</c>) reads THIS, so the nullable type forces it to handle the recovery
    /// case, and each handles it by their existing contract — "not statically decidable" fails OPEN. Reading
    /// <see cref="Category"/> there turned <c>PIC 9V9V9</c> into "item 'W-BAD' of category alphanumeric is not
    /// a numeric operand" beside the real COBOL1934, at every operand position the item appeared in.</summary>
    public PicCategory? AnalyzedCategory => IsRecovery ? null : Category;

    /// <summary>The <c>type-name-1</c> of a RESTRICTED data-pointer — <c>USAGE POINTER TO type-name-1</c>
    /// (ISO §2023:13.18.60.2 general format; §2023:13.18.60.4 GR23). Null for an ordinary data-pointer and for every
    /// non-pointer item. It is the guarantee Annex D.9.2.2 describes: "a restricted data-pointer … shall contain
    /// only the predefined address NULL or the address of a data item of the specified type", enforced by the
    /// ALLOCATE / SET ADDRESS OF / CALL screens (§2023:14.9.3.3 SR4/SR5, §2023:14.9.39.3 SR19, §2023:14.8.2.3.2).
    /// <para>The OTHER source of a restriction carries no PicInfo at all: Annex D.9.2.2 item 2 and its normative
    /// §2023:8.4.3.11.4 GR2 make <c>ADDRESS OF identifier-1</c> a restricted data-pointer whenever identifier-1 is a
    /// strongly-typed group item or another restricted data-pointer — see
    /// <c>StrongTypeModel.AddressOfRestriction</c>.</para></summary>
    public string? RestrictedTypeName { get; init; }

    /// <summary>The TYPE DECLARATION <see cref="RestrictedTypeName"/> resolves to — the <c>ForestSlice.TypeDeclarations</c>
    /// entry, attached post-build by <c>ExpandTypesPass.ResolveRestrictedTypes</c> (inside the ONE <c>ExpandTypes</c>
    /// pass, so the template's own nested TYPE references are already expanded). Null when the item carries no
    /// restriction, and when the name resolves to no type declaration in this source element.
    /// <para>It exists because §2023:8.5.3.1's "same type" is declaration EQUIVALENCE, of which the type-name is one
    /// conjunct: within a source element §2023:8.3.2.2 makes the type-name one type of user-defined word, so the name alone decides, but
    /// two source elements may declare non-equivalent types under one name and a restriction compared by name
    /// only would admit the crossing the restriction exists to forbid. Read ONLY through
    /// <c>StrongTypeModel.PointerRestriction</c> / <c>SameRestriction</c>; deliberately excluded from the
    /// same-type profile compare, which already compares <see cref="RestrictedTypeName"/> and would not
    /// terminate on a type whose pointer member is restricted back to it.</para></summary>
    public DataItem? RestrictedTypeDecl { get; init; }

    /// <summary>The <c>{function|program}-prototype-name-1</c> of the RESTRICTED prototype-pointer forms —
    /// <c>USAGE FUNCTION-POINTER TO function-prototype-name-1</c> (§2023:13.18.60.4 GR26) and <c>USAGE PROGRAM-POINTER
    /// TO program-prototype-name-1</c> (GR25). ⛔ ONE FIELD FOR BOTH CARRIERS, because the two general rules are
    /// ONE rule written twice and so are the two syntax rules that consume it — §2023:14.9.39.3 SR20 ("The
    /// function-prototypes associated with identifier-12 and identifier-13 shall have the same signature") and
    /// SR22 ("the program-prototypes associated with identifier-7 and identifier-8 shall have the same
    /// signature"). They are ONE rule (a same-signature test over the
    /// associated prototypes) over TWO carriers, written once. The CATEGORY says which namespace the name is
    /// resolved in (a function-prototype-name per §2023:8.4.6.6, a program-prototype-name per §2023:8.4.6.8); the RULE over
    /// it is the same compare either way (<c>PrototypeSignatures.Same</c>).
    /// <para>Distinct from <see cref="RestrictedTypeName"/> on purpose: that one names a TYPE (§2023:13.18.60.4 GR23,
    /// whose declaration-shape rule is SR18's TYPEDEF requirement), not a prototype, and its restriction is a
    /// type-identity test rather than a signature test. Null for an unrestricted program-pointer and for every
    /// non-pointer item; NEVER null on <see cref="PicCategory.FunctionPointer"/>, whose TO phrase is unbracketed
    /// in the general format.</para></summary>
    public string? RestrictedPrototypeName { get; init; }

    /// <summary>USAGE PACKED-DECIMAL WITH NO SIGN (ISO/IEC 1989:2023 §2023:13.18.60.4 GR11, a 2023 addition): the item
    /// reserves NO trailing sign nibble, so its storage is exactly the digit nibbles — <c>ceil(Digits/2)</c> bytes
    /// (vs a plain packed item's <c>Digits/2+1</c>). The VALUE semantics are identical to an unsigned (S-less)
    /// packed item ("always considered to have a zero, or positive value"); SR31 forbids an <c>S</c> in the
    /// picture. Only <see cref="StorageWidth"/> / byte-length / physical layout differ — the store/truncation path
    /// is unchanged. Meaningful only when <see cref="Usage"/> is <see cref="Usage.Packed"/>.</summary>
    public bool PackedNoSign { get; init; }

    /// <summary>The effective FLOAT-BINARY endianness of a STANDARD binary floating-point item (USAGE
    /// FLOAT-BINARY-32/-64): <c>true</c> = HIGH-ORDER-RIGHT, the item's IEEE interchange bytes are
    /// LITTLE-endian (ISO §2023:13.18.60.4 GR19b). Derived ONCE, in <see cref="FloatItem"/>, from a TWO-LEVEL source
    /// the standard itself orders: the ITEM's own endianness-phrase on its USAGE clause (§2023:13.18.60.2 general
    /// format) where it wrote one, else the unit's effective OPTIONS FLOAT-BINARY clause (§2023:11.9.8), whose phrase
    /// is implied only "for … any data item described with a standard binary floating-point usage in which an
    /// endianness-phrase is not specified" (§2023:11.9.8.3 SR2/SR3 — so the per-item phrase wins by the implying
    /// clause's own wording, not by preference); §2023:11.9.8.3 SR1 makes the no-clause default the implementor's
    /// documented choice, ours HIGH-ORDER-LEFT / big-endian, Annex A.1 item 48. <c>DataBinder</c> performs that
    /// merge at the single call site and screens the phrase's applicability (COBOL1716/1717/1718). Always
    /// <c>false</c> for the implementor-defined float usages (COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED,
    /// GR13/GR21 — pinned big-endian; GR19c scopes the clause AND the phrase to the standard usages). Rides
    /// <see cref="ProfileValues"/> into the runtime's <c>NumProfile.FloatLittleEndian</c>, the one switch the
    /// IEEE image lanes read — so §2023:14.9.25.4 GR6 item 2c ("When the usage specifications of the receiving data
    /// item differ from those of the sending operand only in endianness specifications, the data … is transferred
    /// … in the endianness of the receiving operand, but without any other change") is satisfied structurally by
    /// the typed-native model: the value lives as a native float and only its IMAGE is byte-ordered, so the MOVE
    /// is a value copy that lands in the receiver's own order for free.</summary>
    public bool FloatLittleEndian { get; init; }

    /// <summary>The FLOATING-POINT form of a numeric-edited PICTURE (ISO §2023:13.18.40.4 GR13 b — a significand and an
    /// exponent separated by the symbol <c>E</c>; data-model design D21): the item's category is still
    /// numeric-edited (§2023:8.5.2.13) and its <see cref="EditMask"/> is the whole expanded string, but its VALUE is a
    /// significand with its own power of ten (the exact <c>CobolDec</c> lane), it has no fixed <see cref="Scale"/>
    /// (0 here) and no <see cref="DigitPositions"/> (0), and every edited store / read dispatches on THIS flag inside
    /// the runtime entry helpers (<c>CobolEdit.Format</c> / <c>TryFormat</c> / <c>NumericRenderer.FieldNum</c>)
    /// — never at a call site. The mask's structure is <c>CobolEdit.FloatMask.Parse(EditMask, commaMode)</c>, the ONE
    /// parser (the analyzer validated the form; consumers read it through the runtime type).</summary>
    public bool IsFloatEdited { get; init; }

    /// <summary>The 2002-introduction gate this PICTURE's SHAPE carries, or null when the shape is version-invariant: the
    /// ONE answer every Analyze site asks (the forest and report printable items, <c>VersionConformancePass.GateDataItem</c>,
    /// and the report SUM counter's scale picture, <c>ReportSumModel.SkeletonGate</c>, whose PicInfo is otherwise
    /// discarded). The floating-point numeric-edited form (symbol E, data-model design D21) keys on
    /// <see cref="IsFloatEdited"/>; NATIONAL-EDITED (§2023:8.5.2.11, §2023:13.18.40.4 GR10) on the
    /// category-national picture's edit mask, which is what the category IS in this model (the same
    /// <c>{ Category, EditMask: not null }</c> pair alphanumeric-edited uses). A fact of the analysed picture, so it
    /// lives on the picture, and the binder asks it without reading the validation layer. A METHOD, never a
    /// property: a property must be classified in <c>StrongTypeModel.AnalyzedProfile</c> (whose slots the type-identity
    /// key compiled into the program renders) or <c>StrongTypeModel.NotEssentialProfileMembers</c>, and
    /// this derived fact is neither compared nor keyed.</summary>
    public string? ConstructId() =>
        RefusingGate is { } gate ? gate
        : IsFloatEdited ? Constructs.PicExternalFloat2002
        : this is { Category: PicCategory.National, EditMask: not null } ? Constructs.NationalEdited2002
        : null;

    /// <summary>The digit positions of a FLOATING-POINT numeric-edited item's significand (<c>CobolEdit.FloatMask.SigDigits</c>,
    /// §2023:13.18.40.3 SR15); 0 for every other item. The compile-time reader of the ONE mask parser, so a final-transfer
    /// quotient can ask whether the receiver is coarse enough for a 34-digit round-to-odd quotient.</summary>
    public int FloatSignificandDigits() =>
        IsFloatEdited && EditMask is { } mask
            ? WiseOwl.Cobol.Runtime.CobolEdit.FloatMask.Parse(mask, DecimalPointIsComma).SigDigits : 0;

    /// <summary>PICTURE format 2 — the LOCALE phrase (ISO §2023:13.18.40.2): the item is fixed-point
    /// numeric-edited (§2023:13.18.40.4 GR16) whose length is the SIZE phrase's integer-1 (GR17 — <see cref="Length"/>
    /// carries it; the picture contributes only the digit shape), whose editing/de-editing is the named-else-current
    /// locale's LC_MONETARY at each use (§2023:13.18.40.5 GR9–r15 — <c>CobolLocaleEdit</c>), and whose
    /// <see cref="EditMask"/> is NULL (there is no fixed mask — the currency string, separators and sign are
    /// runtime locale data). ⛔ Like <see cref="IsFloatEdited"/>, every edited store / read dispatches on THIS
    /// property inside the runtime entry helpers (<c>NumericMove.Edited</c> / <c>NumericMove.TryEdited</c> /
    /// <c>NumericRenderer.FieldNum</c>) — never at a call site.</summary>
    public LocaleEditSpec? LocaleEdit { get; init; }

    /// <summary>The EXPANDED edited picture (repeats unrolled, uppercased, the implied point <c>V</c> retained,
    /// and the mask's currency symbol CANONICALIZED to <c>$</c> — see <see cref="CurrencyString"/>) — the mask
    /// <c>CobolEdit.Format</c> (numeric-edited) or <c>CobolEdit.FormatSimpleInsertion</c> (the character-edited
    /// categories) renders into.
    /// <para>⛔ IT IS ALSO WHAT MAKES AN ITEM'S CATEGORY THE **EDITED** ONE, because <see cref="PicCategory"/>
    /// carries neither edited character category as a member: an alphanumeric-edited item is
    /// <c>{ Category: Alphanumeric, EditMask: not null }</c> (§2023:8.5.2.4/§2023:13.18.40.4 GR7) and a national-edited item
    /// is <c>{ Category: National, EditMask: not null }</c> (§2023:8.5.2.11/GR10) — the ONE pair every
    /// screen that needs the finer §2023:8.5.2 category matches on. §2023:8.5.2.1 Table 2 is why that is sound: the edited
    /// category and its plain one share a CLASS, and only the rules worded in CATEGORIES need to tell them
    /// apart.</para>
    /// <para>Null on a plain alphanumeric / national / numeric item — ⛔ AND on a format-2 (locale)
    /// NumericEdited item (<see cref="LocaleEdit"/>): a NumericEdited category does not guarantee
    /// a mask, so a <c>{ Category: NumericEdited, EditMask: { } m }</c> pattern must carry a LocaleEdit arm beside
    /// it and a <c>pic.EditMask!</c> deref is reachable-null.</para></summary>
    public string? EditMask { get; init; }

    /// <summary>For a numeric-edited item whose PICTURE uses a currency symbol: the currency STRING that symbol
    /// stands for (ISO §2023:12.3.7.4 GR13 — the unit's CURRENCY SIGN SET, <c>SpecialNamesBinder.CurrencySigns</c>), when it is
    /// not the single character <c>$</c>. <c>PictureAnalyzer</c> canonicalizes the mask's symbol to <c>$</c> and
    /// records the string here, so every edit/de-edit call site passes ONE per-item argument
    /// (<c>currencyString:</c>) and <c>CobolEdit</c> expands the rendered currency position into it — a
    /// multi-character string widens the item by its extra length (§2023:13.18.40.4 GR14, already in
    /// <see cref="Length"/>). Null when the picture has no currency symbol, or its string is <c>$</c>.</summary>
    public string? CurrencyString { get; init; }

    /// <summary>⛔ THE CLASS OF THE CURRENCY LITERAL BEHIND THE PICTURE'S CURRENCY SYMBOL (ISO §2023:12.3.7.3 SR28):
    /// <see cref="LiteralClass.Alphanumeric"/> or <see cref="LiteralClass.National"/> — the class of
    /// literal-7 of the CURRENCY SIGN clause that defined the symbol (the implied clause of SR25 is alphanumeric) —
    /// or <see langword="null"/> when the picture uses no currency symbol. SR28 says "If literal-7 is of class
    /// alphanumeric, the associated currency symbol may be used only to define a numeric-edited item with usage
    /// display. If literal-7 is of class national, … only … with usage national", so the screen that asks it needs
    /// the class at the moment the item's usage is final, which for an item whose usage comes from its group
    /// (§2023:13.18.60.4 GR1) is a later pass than the analyzer — it rides the profile exactly as
    /// <see cref="CurrencyString"/> does. Unlike that property it is NOT elided for <c>$</c>: the implied
    /// <c>$</c> has a class too.</summary>
    public LiteralClass? CurrencyClass { get; init; }

    /// <summary>The identity of the PICTURE clause this profile was analyzed from — the expanded character-string
    /// with its currency STRING and, when it has a period or comma symbol, the declaring source element's
    /// DECIMAL-POINT IS COMMA state (<see cref="PictureClauseIdentity"/>). Set by
    /// <c>PictureAnalyzer.Analyze</c> only; <see langword="null"/> for an item with no PICTURE clause (a pointer,
    /// an index, a PICTURE-less usage such as BINARY-LONG, a synthesized RENAMES/filler view) and for a
    /// <see cref="IsRecovery"/> profile. The one input every "the same PICTURE clause" rule reads.</summary>
    public PictureClauseIdentity? Clause { get; init; }

    /// <summary>⛔ THE DECIMAL-POINT MODE BELONGS TO THE ITEM, NOT TO THE UNIT THAT HAPPENS TO EMIT IT.
    /// ISO §2023:12.3.7.4 GR14b makes the comma the decimal separator in a PICTURE character-string
    /// and in an edited item "for the basic format of the PICTURE clause" — a property of the source element
    /// that DESCRIBES the item (§2023:12.3.4 GR1 hands it to a CONTAINED unit only), so a separately compiled
    /// class under DECIMAL-POINT IS COMMA keeps it for its formals no matter which unit INVOKEs them. Every editing,
    /// de-editing, receiver-scale and edited-image consumer reads THIS, never <c>ctx.Data.DecimalPointIsComma</c>
    /// (<c>DecimalPointModeDriftTests</c>). Read off <see cref="Clause"/>, the one record of the declaring unit's
    /// state: it is <see langword="false"/> for a profile with no analyzed PICTURE and for one with neither a
    /// period nor a comma symbol, where the mode cannot change a single edited character.</summary>
    public bool DecimalPointIsComma => Clause?.DecimalPointIsComma ?? false;

    /// <summary>For a numeric-edited (or alphanumeric-edited) item carrying one or more PICTURE EDITING phrases
    /// (ISO §2023:13.18.40.2 Format 1, COBOL-2023): the resolved single-character render rules keyed on character-1's
    /// position in <see cref="EditMask"/> — the simple-insertion (IS) form and the single-occurrence sign-control
    /// (FOR) form. Threaded to <c>CobolEdit.Format</c>/<c>DeEdit</c>. Null on every non-editing item AND on the
    /// render-staged forms (multi-character literals / floating character-1) which <c>PictureAnalyzer</c> rejects
    /// loud (COBOL0899) as a documented P14 render GAP — so a non-null value always renders 1:1.</summary>
    public IReadOnlyList<WiseOwl.Cobol.Runtime.CobolEdit.EditRule>? EditingRules { get; init; }

    /// <summary>⛔ THE ONE "is this an EDITED CHARACTER item?" predicate — category alphanumeric-edited
    /// (ISO §2023:8.5.2.4 / §2023:13.18.40.4 GR7) or category national-edited (§2023:8.5.2.11 / GR10), the two categories
    /// §2023:13.18.40.5 Table 7 gives "Simple insertion" and nothing else. Read by every site that treats the two
    /// ALIKE — the MOVE / ACCEPT / STRING receiver arms, and the two whole-width-fill guards in
    /// <c>ElementaryMoveConverter.Convert</c> that must route a figurative or ALL-literal source THROUGH the editor
    /// rather than around it (§2023:14.9.25.4 GR6: "any editing specified for … the receiving data item" applies to
    /// every valid elementary move, so an insertion position keeps its own character — <c>MOVE SPACES TO
    /// PIC XX/XX</c> yields <c>  /  </c>, NIST NC223A INI-TEST-GF-1).
    /// <para>It exists because those sites each spelled the pair out and every one of them named only the
    /// ALPHANUMERIC half, so no national-edited item could be moved into, accepted into, or filled. A site that must tell the two categories APART — Table 16's separate ROWS, INITIALIZE's
    /// category-name match, the edition gate — reads <see cref="Category"/> beside <see cref="EditMask"/>
    /// instead; this predicate is only for the rules that do not distinguish them.</para></summary>
    public bool IsCharacterEdited =>
        Category is PicCategory.Alphanumeric or PicCategory.National && EditMask is not null;

    /// <summary>True when every PICTURE position is <c>A</c> — category alphabetic (ISO §2023:8.5.2). INITIALIZE
    /// category matching (§2023:14.9.20.4 GR5c/GR6c) must distinguish alphabetic from alphanumeric receivers; both map
    /// to <see cref="PicCategory.Alphanumeric"/> storage, so the category needs this flag.</summary>
    public bool IsAlphabetic { get; init; }

    /// <summary>True for the WIDE storage tier: a fixed-point picture of 19–38 digits (legal 19–31 at COBOL-2002+,
    /// ISO §2023:8.3.3.3.2 / the composite rules §2023:14.7) stores as <see cref="Int128"/> — the design's graduated substrate
    /// (numeric design D1 / SSOT §18 #4). ≤18 digits stay hardware-native <see cref="long"/>.</summary>
    public bool IsWide => Category is PicCategory.Numeric && !IsFloat && Digits > 18;

    /// <summary>The most decimal digits a scaled fixed-point value holds on the <see cref="Int128"/> carrier
    /// (<c>Int128.MaxValue</c> ≈ 1.7×10³⁸, so every 38-digit magnitude fits) — the numeric engine's intermediate
    /// width (the native renderer's Int128 lane, <c>NumericLanes.Additive</c> and its siblings) and the widest item a compiler-synthesized intermediate may
    /// be described as (<c>SendingValueTemp</c>). One number, so an intermediate item and the engine that stores
    /// into it cannot disagree about where the carrier ends.</summary>
    public const int ScaledCarrierDigits = 38;

    /// <summary>The most decimal digits the UNSCALED value of ANY <see cref="Int128"/> holds: 2^127 is about 1.7x10^38, a
    /// 39-digit number. It is the digit bound of a 16-byte binary container (<see cref="UnscaledDigitBound"/>) and the bound
    /// the native renderer assumes for an operand whose own bound is unknown (an intrinsic value, a windowed view), so an
    /// operation on such an operand is decided on a bound like every other.</summary>
    public const int CarrierDigitBound = 39;

    /// <summary>The most decimal digits the value of a <see cref="long"/> holds: 2^63 is about 9.2x10^18, a 19-digit number.</summary>
    public const int LongDigitBound = 19;

    /// <summary>
    /// ⛔ THE ONE "is this the description of an INTEGER DATA ITEM?" primitive (ISO §2023:5.5 2)b)2.).
    /// The standard's own definition of the term is a CONJUNCTION of three conditions, and every screen in this
    /// compiler that asks the question reads THIS rather than re-deriving it: "a <b>fixed-point</b> numeric data
    /// item, other than an intrinsic function, whose description does not include any digit positions to the
    /// right of the radix point".
    /// </summary>
    /// <remarks>
    /// <para>
    /// ⚠ <b>THE "FIXED-POINT" CONJUNCT IS THE ONE THAT WAS MISSING, TWICE.</b> A floating-point item
    /// (§2023:14.6.8.3 — "a data item described with the FLOAT-SHORT usage, the FLOAT-LONG usage, the FLOAT-EXTENDED
    /// usage, or any standard floating-point usage", plus the COMP-1/COMP-2 synonyms) is PICTURE-less, so
    /// <see cref="FloatItem"/> gives it <c>Scale: 0</c> and the radix-point conjunct is VACUOUSLY satisfied.
    /// Both the §2023:15.3 type-6 intrinsic-argument screen and <c>OperandClass.IsIntegerOperand</c> tested
    /// the scale alone; a <c>USAGE COMP-2</c> item therefore read as an integer at both, and
    /// <c>PERFORM … F TIMES</c> over 3.7 iterated three times with no diagnostic (§2023:14.9.28.3 SR2). The two
    /// screens are complements over <see cref="Scale"/> (one asks <c>&gt; 0</c>, the other <c>&lt;= 0</c>), so a
    /// single predicate serves both and neither can grow the arm the other lacks.
    /// </para>
    /// <para>
    /// <see cref="Scale"/> ≤ 0 rather than = 0: a trailing-P picture (<c>PIC 9P</c>, scale −1) has no digit
    /// position to the right of the radix point and IS an integer item (its value is a multiple of ten); a
    /// leading-P (<c>PIC P9</c>, scale 2) is not. USAGE INDEX is excluded because §2023:8.5.2.1 Table 2 makes an
    /// index data item class INDEX, never a numeric data item, though its storage <see cref="PicInfo"/> carries
    /// category Numeric at scale 0 and would otherwise answer true (kb/Work R27).
    /// </para>
    /// </remarks>
    public bool IsIntegerDescription => IsClassNumericFixedPoint && Scale <= 0;

    /// <summary>True for a class-numeric, fixed-point description whose scale is exactly zero — an integer with no
    /// symbol 'P' and no digit position to the right of the radix point, the shape "an elementary numeric integer data
    /// item without the symbol P" asks of a STRING / UNSTRING POINTER, COUNT IN and TALLYING item (§2023:14.9.43.3 SR7,
    /// §2023:14.9.48.3 SR5–SR6). ⛔ NOT the bare "integer" of a syntax rule (§2023:13.18.38.3 SR17, §2023:13.18.43.3 SR6): §2023:5.5 SR2b
    /// 2. admits a trailing-P description there, and that is <see cref="IsIntegerDescription"/>.
    /// ⛔ NEVER WRITTEN AS <c>Pic is { Category: Numeric, IsFloat: false, Scale: 0 }</c>: that pattern admits USAGE INDEX,
    /// whose storage profile is category Numeric at scale 0 (see <see cref="IsClassNumericFixedPoint"/>), so an index data
    /// item was accepted as an OCCURS DEPENDING ON object and as a STRING / UNSTRING pointer or tally.</summary>
    public bool IsUnscaledInteger => IsClassNumericFixedPoint && Scale == 0;

    /// <summary>True when an item of this unscaled-integer description can hold the non-negative <paramref name="value"/> — the
    /// "of sufficient size to contain a value equal to 1 plus the size of the data item referenced" a STRING / UNSTRING POINTER asks
    /// (§2023:14.9.43.3 SR7, §2023:14.9.48.3 SR6). A DISPLAY / PACKED / plain COMPUTATIONAL item holds the
    /// <see cref="Digits"/> its PICTURE gives; a BinaryCapacity item (COMP-5, BINARY-CHAR ...) holds its whole container range
    /// (§2023:13.18.60.4 GR12; DOC-A.1-208) and nothing past it. That range contains every value a COMP-5 item's PICTURE describes, and
    /// a BINARY-CHAR, -SHORT, -LONG or -DOUBLE item has no PICTURE: its <see cref="Digits"/> count the digits its largest value is
    /// written with (999 for a one-byte item), which is no capacity (kb/Work PB8138).</summary>
    public bool CanHoldUnscaledValue(long value)
    {
        if (Truncation != NumericTruncation.BinaryCapacity)
            return value <= (Digits >= 19 ? long.MaxValue : (long)Math.Pow(10, Digits) - 1);
        return value <= StorageWidth switch
        {
            1 => Signed ? sbyte.MaxValue : byte.MaxValue,
            2 => Signed ? short.MaxValue : ushort.MaxValue,
            4 => Signed ? int.MaxValue : uint.MaxValue,
            _ => long.MaxValue,
        };
    }

    /// <summary>The count of TRAILING symbol 'P' positions of a numeric PICTURE (ISO §2023:13.18.40.4 GR14: the assumed
    /// decimal point lies to the right of the digits, so the signed <see cref="Scale"/> is NEGATIVE — <c>PIC 99P</c>
    /// is −1). Zero for any other description. <see cref="PictureAnalyzer"/> derives the signed scale from the
    /// symbols; this reads it back, ONCE, for every consumer that needs the P positions themselves
    /// (<c>FieldCharacters</c>' sending image) or only their presence (<see cref="HasPScaling"/>).</summary>
    public int TrailingPScaling => Category is PicCategory.Numeric && Scale < 0 ? -Scale : 0;

    /// <summary>The count of LEADING symbol 'P' positions of a numeric PICTURE (ISO §2023:13.18.40.4 GR14: the assumed
    /// decimal point lies to the left of the digits, so every digit is fractional and the signed
    /// <see cref="Scale"/> EXCEEDS <see cref="Digits"/> by the P count — <c>PIC PP99</c> is scale 4 over 2 digits;
    /// a <c>V</c> alone never does, its scale is at most the digit count). Zero for any other description.</summary>
    public int LeadingPScaling => Category is PicCategory.Numeric && Scale > Digits ? Scale - Digits : 0;

    /// <summary>True when the PICTURE of a numeric item contains the symbol 'P' — the predicate behind every
    /// "without the symbol 'P' in its picture character-string" syntax rule (ISO §2023:14.9.43.3 SR8 and §2023:14.9.48.3 SR4 for
    /// STRING/UNSTRING operands). A <c>V</c> alone is NOT a P: <c>PIC 9V9</c> has a non-zero <see cref="Scale"/> and no
    /// P positions.</summary>
    public bool HasPScaling => TrailingPScaling > 0 || LeadingPScaling > 0;

    /// <summary>True for a description whose item is of CLASS NUMERIC and FIXED-POINT (ISO §2023:8.5.2.1 Table 2).
    /// <para>⛔ THE ONE PLACE THE USAGE INDEX TRAP IS WRITTEN DOWN (kb/Work R27). §2023:8.5.2.1
    /// Table 2 makes an index data item class INDEX, never numeric — but its storage
    /// <see cref="PicInfo"/> is <see cref="IndexItem"/>, which carries category <see cref="PicCategory.Numeric"/>
    /// with <c>Digits = 0</c>, so a bare <c>Category is Numeric &amp;&amp; !IsFloat</c> test admits it. Anything
    /// that then treats the item as a numeric RECEIVER stores through a zero-digit profile, whose capacity
    /// reduction is <c>value % 10^0</c> — ZERO, silently. §2023:14.2.3 GR9 splits the
    /// argument crossing three ways ("if the formal parameter is numeric, a COMPUTE statement without the
    /// ROUNDED phrase" / "if the formal parameter is of class index, object, or pointer, a SET statement" /
    /// "otherwise, a MOVE statement"), and an activating-side landing guarded on the bare test sent
    /// <c>BY CONTENT</c> an index of 3 across as 0. <see cref="IsIntegerDescription"/> narrows this by scale; callers
    /// asking "is this a FIXED-POINT numeric receiver" want THIS one. A caller asking "is this a COMPUTE receiving
    /// operand" — which a floating-point item is too — wants <see cref="IsClassNumeric"/>.</para></summary>
    public bool IsClassNumericFixedPoint => IsClassNumeric && !IsFloat;

    /// <summary>True for a description whose item is of CLASS NUMERIC, fixed-point OR floating-point, and never a
    /// USAGE INDEX item (see <see cref="IsClassNumericFixedPoint"/> for the trap). The population §2023:14.2.3 GR9's
    /// numeric alternative and §2023:14.8.2.3.3 2) a) speak of — "if the formal parameter is numeric, a COMPUTE statement
    /// without the ROUNDED phrase" — which has NO floating-point exemption: a FLOAT-SHORT or FLOAT-LONG formal is such a
    /// receiver, landed by <c>FloatResultant</c> rather than <c>CobolNum.Store</c>.</summary>
    public bool IsClassNumeric => Category is PicCategory.Numeric && Usage is not Usage.Index;

    /// <summary>True for an UNSIGNED BinaryCapacity item whose 16-byte container range [0, 2^128) exceeds every
    /// signed carrier — its CLR carrier is <see cref="UInt128"/> (owner decision: the item
    /// owns its full container range, DOC-A.1-208). Reads of such an item enter the numeric renderer on
    /// the unsigned-wide lane (<c>NumX.U</c>), whose value paths keep the full range and whose arithmetic funnel
    /// is <c>CobolNum.Widen</c>.</summary>
    public bool IsUnsignedWideBinary => Category is PicCategory.Numeric && !Signed
        && Truncation == NumericTruncation.BinaryCapacity && StorageWidth == 16;

    /// <summary>True for an UNSIGNED BinaryCapacity item whose 8-byte container range [0, 2^64) exceeds
    /// <c>long</c> but fits <see cref="Int128"/> — its CLR carrier is <c>ulong</c> (the F75 tier: the fold said
    /// 2^64−1 while the <c>long</c> field topped out at 2^63−1). Its reads ride the ordinary Int128 engine
    /// (every <c>ulong</c> value fits), cast at the read site.</summary>
    public bool IsUnsignedLongBinary => Category is PicCategory.Numeric && !Signed
        && Truncation == NumericTruncation.BinaryCapacity && StorageWidth == 8;

    /// <summary>The bits of a native binary item's container (COMP-5, BINARY-CHAR … -DOUBLE), whose unchecked store keeps the low-order BITS of a value past
    /// it (DOC-A.1-70), or 0 for an item whose store keeps low-order digits.</summary>
    public int NativeBinaryBits => Category is PicCategory.Numeric && !IsFloat && Truncation == NumericTruncation.BinaryCapacity ? 8 * StorageWidth : 0;

    /// <summary>⛔ AN UPPER BOUND ON THE DECIMAL DIGITS OF THIS ITEM'S UNSCALED VALUE — the fact the native renderer's
    /// carrier decisions are made on (<c>NumX.Digits</c>). A DISPLAY / PACKED / plain
    /// COMPUTATIONAL item holds at most <see cref="Digits"/>; a BinaryCapacity (COMP-5, BINARY-CHAR … -DOUBLE) item
    /// owns its whole container range (§2023:13.18.60.4 GR12 / DOC-A.1-208) — values past the PICTURE's digits are legal — so its bound
    /// is the container's: 2^(8w−1) &lt; 10^3 / 10^5 / 10^10 / 10^19 for the signed 1/2/4/8-byte widths, one more
    /// digit unsigned at 8 bytes (2^64 &lt; 1.85·10^19), and the 16-byte container 39 digits (2^127 ≈ 1.7·10^38 — the
    /// Int128 engine's own magnitude; its unsigned-wide lane funnels through <c>CobolNum.Widen</c>, loud beyond
    /// that). Never smaller than the PICTURE and never smaller than the container: a bound that undershoots would
    /// let an overflowing operation skip its check. (A bound over the carrier's 38 digits simply routes every
    /// consumer to the checked or SDIDI form.)</summary>
    public int UnscaledDigitBound
    {
        get
        {
            int pictured = Math.Max(Digits, DigitPositions);
            if (Truncation != NumericTruncation.BinaryCapacity) return Math.Min(pictured, CarrierDigitBound);
            int container = StorageWidth switch { 1 => 3, 2 => 5, 4 => 10, 8 => Signed ? 19 : 20, _ => CarrierDigitBound };
            return Math.Min(Math.Max(pictured, container), CarrierDigitBound);
        }
    }

    private readonly int? _digitPositions;
    /// <summary>The ISO §2023:13.18.40.3 SR14 DIGIT-POSITION count that the 1–31 (18 pre-2002) capacity cap is measured
    /// against: the '9'/Z/* positions, each 'P' (§2023:13.18.40.4 — counted in the maximum digit positions though it stores
    /// no digit), and the floating '+'/'-'/currency digit positions (a floating string of a symbol appearing k≥2 times
    /// contributes k−1 — the leftmost is the sign/currency position). For a numeric-EDITED item this can EXCEED
    /// <see cref="Digits"/> (which counts only '9'); for a pure-numeric or any non-analyzer PicInfo it defaults to
    /// <see cref="Digits"/> (the two coincide). (CA33.)</summary>
    public int DigitPositions { get => _digitPositions ?? Digits; init => _digitPositions = value; }

    /// <summary>The character positions of a numeric or numeric-edited PICTURE that hold a digit character when zero suppression
    /// takes effect in none of them: the digit positions of §2023:13.18.40.3 SR14 (<see cref="DigitPositions"/>) without the
    /// <c>P</c> positions, in which no character stands, and with each <c>0</c> insertion position. <c>-9(3)</c> has 3,
    /// <c>99B99</c> 4, <c>ZZ9.99</c> and <c>$$$9.99</c> 5, <c>ZZ00</c> 4, <c>S9(3)V99</c> 5, <c>ZZ9PP</c> 3. A floating-point
    /// edited item suppresses no zero and shows every <c>9</c> of its significand and its exponent. 0 for every other
    /// category. The FULL clause of a screen item is tested with it (§2023:13.18.26.3 GR3 c: "there shall be no digit position
    /// in which zero suppression has taken effect").</summary>
    public int DigitCharacterPositions => Category switch
    {
        PicCategory.Numeric => Digits,
        PicCategory.NumericEdited when EditMask is { } mask =>
            IsFloatEdited ? mask.Count(c => c is '9') : DigitPositions - mask.Count(c => c is 'P') + mask.Count(c => c is '0'),
        PicCategory.NumericEdited => DigitPositions,   // format 2, the LOCALE phrase: no mask
        _ => 0,
    };

    /// <summary><see cref="DigitPositions"/>' backing as the analyzer wrote it — null when it defaulted to <see cref="Digits"/>.
    /// Read only by the repository codec, which persists the backing so a decoded profile is record-equal to its original
    /// (DESIGN-external-repository §6.1, §6.3).</summary>
    internal int? WrittenDigitPositions => _digitPositions;

    /// <summary>⛔ DOES THE ITEM HOLD A SIGN? (the ONE answer): a numeric item holds one when its picture has
    /// <c>S</c> (<see cref="Signed"/>); a fixed-point numeric-edited item when its mask carries a sign editing symbol
    /// (<c>+</c>, <c>-</c>, <c>CR</c>, <c>DB</c>, §2023:13.18.40.5) or an extended editing sign control symbol, a character-1 of a FOR
    /// phrase (§2023:13.18.40.3 SR12), and a format-2 (LOCALE) item, which has no mask, by the
    /// picture's <c>+</c> (<see cref="Signed"/>, §2023:13.18.40.4 GR18). A floating-point numeric-edited item's sign is its
    /// significand's, which <c>CobolEdit.FloatMask.SigSign</c> reads (its exponent <c>+</c> is not the value's sign).</summary>
    public bool HoldsSign =>
        this is { Category: PicCategory.NumericEdited, EditMask: { } mask, LocaleEdit: null }
            ? mask.Any(c => c is '+' or '-') || EditingRules?.Any(r => !r.SimpleInsertion) is true || WiseOwl.Cobol.Runtime.CobolNames.Contains(mask, "CR") || WiseOwl.Cobol.Runtime.CobolNames.Contains(mask, "DB")
            : Signed;

    /// <summary>The stored digit-position span and P-signed scale of a FIXED-POINT item — plain numeric
    /// (Digits/Scale), numeric-edited (the MASK's geometry: DigitPositions less its P positions, at
    /// <c>CobolEdit.MaskScale</c> — the '.' or V, P-signed; SR6 "no truncation of digits or sign" spans the
    /// digit positions, P excluded because P scales and stores nothing), or locale-edited format 2
    /// (DigitPositions at the analyzer's Scale — there is no mask for MaskScale to read, and 'P' does not
    /// exist in format 2). The scale is <see cref="ReceiverScale"/>, the ONE receiver-scale rule, never a
    /// second spelling of it here. The ONE (digits, scale) shape the §2023:13.18.63.3
    /// SR2/SR6 VALUE-fit check and the §2023:14.7.7 SR2 composite of operands both align on. Callers exclude floating-point forms
    /// first (<see cref="IsFloat"/> / <see cref="IsFloatEdited"/> — no fixed decimal
    /// alignment exists for them).</summary>
    internal (int Digits, int Scale) StoredShape =>
        (Category is PicCategory.NumericEdited ? DigitPositions - (EditMask ?? "").Count(c => c == 'P') : Digits, ReceiverScale());

    /// <summary>The ONE PicInfo-keyed receiver-scale rule (one home for <c>ReceiverContext.SendingTo</c>,
    /// <c>NumericStoreEmitter.ScaleOf</c> and the
    /// report-writer SUM binder, so each answers the same question; a copy that fell to
    /// <c>Scale</c> = 0 for a locale item would truncate a fractional sender): a format-2 (LOCALE) receiver's scale is the
    /// picture's digits right of '.' (<see cref="Scale"/> — the analyzer set it; there is no mask); a masked
    /// numeric-edited receiver's is the MASK's (<c>CobolEdit.MaskScale</c> — an edited PicInfo's own
    /// <see cref="Scale"/> is 0); everything else <see cref="Scale"/>. ⛔ A FLOATING-POINT edited receiver rides the
    /// mask arm too, and what it answers is a WORKING-SCALE HINT, not a decimal point location: the item has no fixed
    /// scale (its <see cref="Scale"/> is 0), its value is a significand at its own exponent, and the hint only sizes an
    /// intermediate's landing (<c>Roslyn.ReceiverContext.FloatEdited</c> (the C# back end)). A rule that needs the item's
    /// SHAPE - DIVIDE ... REMAINDER's subsidiary quotient, §2023:14.9.12.4 GR6c - asks the form first
    /// (<c>DivideRemainderEmitter.SubsidiaryShapeOf</c>), never this scale.</summary>
    public int ReceiverScale() =>
        LocaleEdit is not null ? Scale
        : this is { Category: PicCategory.NumericEdited, EditMask: { } mask }
            ? WiseOwl.Cobol.Runtime.CobolEdit.MaskScale(mask, EditingRules as WiseOwl.Cobol.Runtime.CobolEdit.EditRule[], '$', DecimalPointIsComma)
        : Scale;

    /// <summary>⛔ THE ONE FOLD OF "WHAT A SET OF RESULTANTS CAN HOLD": the widest
    /// <see cref="ReceiverScale"/> and the widest INTEGER digit-position count (<see cref="DigitPositions"/> less the
    /// scale — over-counting is safe, under-counting is not) over <paramref name="pics"/>, so one value rendered
    /// for the set loses no digit any receiver can hold. A null PICTURE (an index, an object) contributes
    /// nothing. <c>ReceiverContext.OfSet</c> builds an arithmetic statement's context from it.</summary>
    public static (int Scale, int IntegerDigits) WidestReceiving(IEnumerable<PicInfo?> pics)
    {
        int scale = 0, integerDigits = 0;
        foreach (var pic in pics)
        {
            int s = pic?.ReceiverScale() ?? 0;
            scale = Math.Max(scale, s);
            integerDigits = Math.Max(integerDigits, pic is null ? 0 : Math.Max(0, pic.DigitPositions - s));
        }
        return (scale, integerDigits);
    }

    /// <summary>For a <see cref="PicCategory.ObjectReference"/> item: the FULL §2023:13.18.60.2 description —
    /// kind × FACTORY × ONLY × name (<see cref="ObjectRefDescriptor"/>). Null for every other category.
    /// <para>⛔ It replaced a single <c>string? ObjectClassName</c>: the general format prints
    /// four INDEPENDENT axes and the scalar carried one, so ACTIVE-CLASS and ONLY were rejected outright and
    /// every consumer re-derived the KIND by interrogating the class table. Ask the descriptor.</para></summary>
    public ObjectRefDescriptor? ObjectRef { get; init; }

    /// <summary>An object-reference item's representation (the Phase-3 OO spine; PICTURE-less per
    /// §2023:13.18.60.4 — the <see cref="PicInfo.IndexItem"/> synthesis pattern). <paramref name="desc"/> is the
    /// whole §2023:13.18.60.2 description; <see cref="ObjectRefDescriptor.Universal"/> is the bare form.</summary>
    public static PicInfo ObjectReferenceItem(ObjectRefDescriptor desc) =>
        new(PicCategory.ObjectReference, Usage.ObjectReference, Length: 0, Digits: 0, Scale: 0, Signed: false)
        { ObjectRef = desc };

    /// <summary>A USAGE POINTER item's representation (Phase-4b; PICTURE-less per §2023:13.18.60 — the IndexItem
    /// synthesis pattern). Occupies NO character positions (never part of a group's §2023:13.18.60.4 GR4 image).
    /// <para><paramref name="restrictedTypeName"/> is the <c>TO type-name-1</c> of the RESTRICTED data-pointer
    /// form (§2023:13.18.60.2 general format; §2023:13.18.60.4 GR23 — "If type-name-1 is specified, this data item is a
    /// restricted data-pointer. A restricted data-pointer shall contain only the predefined address NULL or the
    /// address of a data item of the specified type."). Null = an ordinary, unrestricted data-pointer. It is a
    /// type NAME rather than a resolved <see cref="DataItem"/> because a restriction is to a TYPE, not to a
    /// member position, and because the naming entry may be bound before the type declaration it references
    /// (the TYPE-clause forward-reference discipline).</para></summary>
    public static PicInfo PointerItem(string? restrictedTypeName = null) =>
        new(PicCategory.Pointer, Usage.Pointer, Length: 0, Digits: 0, Scale: 0, Signed: false)
        { RestrictedTypeName = restrictedTypeName };

    /// <summary>A USAGE PROGRAM-POINTER item's representation (P10 Step 7; PICTURE-less per §2023:13.16.3 SR8 —
    /// the PointerItem synthesis pattern). Occupies NO character positions (§2023:13.18.60.4 GR24 leaves alignment/
    /// size/representation implementor-defined — this implementation's representation is the managed
    /// <c>ProgramPointer</c> identity carrier, never storage bytes).</summary>
    public static PicInfo ProgramPointerItem(string? restrictedPrototypeName = null) =>
        new(PicCategory.ProgramPointer, Usage.ProgramPointer, Length: 0, Digits: 0, Scale: 0, Signed: false)
        { RestrictedPrototypeName = restrictedPrototypeName };

    /// <summary>A USAGE FUNCTION-POINTER item's representation (PICTURE-less per
    /// §2023:13.16.3 SR8 — the ProgramPointerItem synthesis pattern). Occupies NO character positions
    /// (§2023:13.18.60.4 GR26 leaves alignment/size/representation implementor-defined — this implementation's
    /// representation is the managed <c>FunctionPointer</c> identity carrier, never storage bytes; the
    /// determination is published as <c>docs/CONFORMANCE.md</c> §7 row DOC-A.1-210).
    /// <para><paramref name="restrictedPrototypeName"/> is the MANDATORY <c>TO function-prototype-name-1</c>:
    /// §2023:13.18.60.2's general format prints it unbracketed, so every function-pointer is restricted and GR26's
    /// "shall contain only the predefined address NULL or the address of a function with the same signature as
    /// that identified by the specified function-prototype-name-1" always has a prototype to name.</para></summary>
    public static PicInfo FunctionPointerItem(string restrictedPrototypeName) =>
        new(PicCategory.FunctionPointer, Usage.FunctionPointer, Length: 0, Digits: 0, Scale: 0, Signed: false)
        { RestrictedPrototypeName = restrictedPrototypeName };

    /// <summary>The synthesized profile of a PICTURE-less fixed-width binary item (USAGE BINARY-CHAR/-SHORT/
    /// -LONG/-DOUBLE, ISO §2023:13.18.60.4 GR12; PICTURE prohibited per §2023:13.16.3 SR8). Category numeric, realized as
    /// a native two's-complement integer of the fixed byte width (1/2/4/8) under the COMP-5 BinaryCapacity
    /// truncation discipline (numeric design D6). SIGNED is the default (GR12); UNSIGNED clears the operational
    /// sign and widens the positive range (same storage width, GR21). The spec gives no implied PICTURE, so the
    /// DISPLAY digit count is WiseOwl COBOL's documented implementor choice: the decimal width of the range's
    /// maximum magnitude — CHAR 3 / SHORT 5 / LONG 10 / DOUBLE 19 (signed) · 20 (unsigned).</summary>
    public static PicInfo BinaryItem(Usage usage, bool signed)
    {
        int digits = usage switch
        {
            Usage.BinaryChar => 3,
            Usage.BinaryShort => 5,
            Usage.BinaryLong => 10,
            Usage.BinaryDouble => signed ? 19 : 20,
            _ => throw new ArgumentException($"not a fixed-width binary usage: {usage}", nameof(usage)),
        };
        return new PicInfo(PicCategory.Numeric, usage, Length: digits, Digits: digits, Scale: 0, Signed: signed)
            { SignKind = SignKindFor(usage, signed, sign: null) };
    }

    /// <summary>The synthesized profile of a REPORT COUNTER — PAGE-COUNTER or LINE-COUNTER (ISO §2023:8.4.3.15.4
    /// GR1): "PAGE-COUNTER and LINE-COUNTER reference temporary unsigned integer data items of class and
    /// category numeric, which are maintained for each report." UNSIGNED and scale 0, exactly as GR1 words it,
    /// so every receiving screen and conversion the compiler already owns treats an assignment to PAGE-COUNTER
    /// (§2023:8.4.3.15.3 SR1) like an assignment to any other unsigned integer item.
    /// <para>⛔ THE ONE STATEMENT OF THE REGISTERS' DESCRIPTION: an UNSIGNED 32-bit binary
    /// integer — the shape of <see cref="BinaryItem"/> for <c>BINARY-LONG UNSIGNED</c>, 10 digits, 4 bytes, capacity
    /// 4,294,967,295. The standard gives the counters no size and no usage, so CLAUDE.md rule 1's latitude order takes
    /// GnuCOBOL's, which declares both <c>CB_USAGE_UNSIGNED_INT</c> (cobc/tree.c <c>build_report</c>, surveyed with
    /// cobc 3.2.0). <c>AlgebraicRanges.DescribeCounter</c> reads this profile for the extremes, the character image,
    /// the byte length and the usage screens; <c>PageAdvance.CounterModulus</c> is the runtime's twin of its 32 bits
    /// and <c>ReportCounterDescriptionDriftTests</c> pins the two together.</para>
    /// <para>⚠ THE SHAPE IS NOT A USAGE CLAUSE. The profile reuses <see cref="Usage.BinaryLong"/> for its width, but a
    /// register is not "a data item described with usage binary-long": the usage-keyed rules that read an implicit
    /// description (STRING §2023:14.9.43.3 SR1, §2023:8.8.4.2.5) refuse it, while §2023:14.9.25.3 SR8 — keyed on a written usage — does
    /// not (<c>MoveTable16.ShapeRefusal</c>), so <c>MOVE PAGE-COUNTER TO</c> an alphanumeric item stays legal.</para></summary>
    public static PicInfo ReportCounterItem() => BinaryItem(Usage.BinaryLong, signed: false);

    /// <summary>The synthesized profile of a REPORT SECTION <b>sum counter</b> (ISO §2023:13.18.54.4 GR1): "The sum
    /// counter is a conceptual data item that behaves as a data item of the category numeric. The number of
    /// decimal digits in the sum counter, both integral and fractional, is derived from the corresponding number
    /// of digits, excluding insertion editing characters, in the PICTURE clause of the entry containing the SUM
    /// clause. The sum counter is signed, whether or not the corresponding PICTURE clause has an operational
    /// sign." The counter is engine state, never storage: the engine accumulates in a native integer, and the
    /// procedure division sees the counter as its character image (the register is image-carried,
    /// <c>StorageFormPass</c>) — <paramref name="digits"/>/<paramref name="scale"/> taken from the
    /// entry's own analyzed PICTURE, and SIGNED unconditionally per GR1's last sentence.
    /// <para>⛔ ITS USAGE IS DISPLAY — implementor latitude, recorded in docs/CONFORMANCE.md A.4.11. GR1 gives the counter a category (numeric), a digit count and a sign, and NO usage; the standard
    /// states a usage wherever it makes a conceptual item one (§2023:14.9.1.4 GR7: DATE "behaves as if it had been
    /// described as an unsigned elementary integer data item of usage display"), so the choice is the implementor's. DISPLAY is the one the neighbours
    /// make (Micro Focus sizes the counter "by the PICTURE clause" in character positions) and the only one under
    /// which the counter has CHARACTER positions at all: §2023:8.4.3.3.3 SR1 admits reference modification of "a numeric
    /// data item of usage display or national", and FUNCTION LENGTH, LENGTH OF and every other size consumer then
    /// read the digit count GR1 derives (a PIC 9999 counter is 4 positions, never the binary size 2). It is the
    /// profile of <c>PIC S9(digits)V9(scale)</c> USAGE DISPLAY with the default operational sign — trailing, not
    /// separate, so the last digit carries the sign in the processor's overpunch convention — and the capacity is
    /// the PICTURE's digit count (<see cref="NumericTruncation.DigitCount"/>), as it was under BINARY.</para>
    /// <para>⛔ THE DIGIT COUNT IS THE PICTURE'S, NOT A CARRIER'S. The engine accumulates in an
    /// <c>Int128</c> (<c>SumCounters.SumEntry</c>), the carrier <see cref="Carrier"/> gives any 19–38-digit
    /// numeric item, so every counter a numeric or numeric-edited PICTURE can describe (≤ 31 digit positions,
    /// §2023:13.18.40.3 SR14) keeps its full GR1 digit count. It does not clamp at 18 (a <c>long</c> carrier's
    /// ceiling): a PIC 9(20) SUM entry would report a false size error past 9.2·10^18 and print spaces. The only
    /// counter still bounded is an alphanumeric or national PICTURE of more than 38 positions (one digit per
    /// character position, <c>ReportOperandBinder.SumCounterDigits</c>), capped at the 38 digits the carrier holds; at
    /// COBOL-85 the caller has already capped that one at 18 (§1985:XIII.3.19.4 GR1 c.).</para></summary>
    public static PicInfo SumCounterItem(int digits, int scale)
    {
        int d = System.Math.Clamp(digits, 1, 38);
        return new PicInfo(PicCategory.Numeric, Usage.Display, Length: d, Digits: d, Scale: scale, Signed: true)
            { SignKind = SignKindFor(Usage.Display, signed: true, sign: null) };
    }

    /// <summary>The §2023:15.4 temporary's description for a NUMERIC function-identifier value (a function-bearing
    /// subscript's temporary is a different item — <c>StatementSite.SegmentTempPic</c>, the saturated integer
    /// POSITION). §2023:15.4.1: "When native arithmetic is in effect, the
    /// characteristics and representation of the returned value are defined by the implementor."
    /// <para>21 integer digits × 9 fraction digits — 30 total, so the item takes the <c>Int128</c> wide tier
    /// (<see cref="IsWide"/>, &gt;18 digits) and no function value a program can consume overflows it; the
    /// fraction is carried because a scale-0 temp would TRUNCATE, turning a legal non-integer result into a
    /// different value. 9 is also the working scale an intrinsic renders at when no receiver widens it
    /// (<c>ReceiverContext</c>).</para>
    /// <para>⛔ IT IS THE NOMINAL RETURNED-VALUE ITEM (DOC-A.1-92: the extremes IN-ARITHMETIC-RANGE tests) AND NEITHER THE
    /// TEMPORARY <c>FUNCTION LENGTH</c> MEASURES NOR THE INTERMEDIATE THAT CARRIES A VALUE TO ITS RECEIVERS. The temporary
    /// whose size LENGTH answers is the one DISPLAY shows, <c>FunctionValueField</c>, whose description follows the function
    /// and its value, so no one item's extremes exist and the class condition reads this nominal one. The
    /// value carried to receivers has no item at all (<c>SendingValueTemp.Hold</c>), because a receiver of more than 9 fraction digits is owed the digits a
    /// single-receiver MOVE stores.</para>
    /// <para>⛔ ITS USAGE DISPLAY IS THE IMPLEMENTOR'S REPRESENTATION, NEVER A §2023:15.2 DESCRIPTION
    /// (docs/CONFORMANCE.md D-FNUSE). §2023:15.4.1 leaves "the characteristics and representation of the returned value" to
    /// the implementor and §2023:15.2 4), 5) and 6) state no usage for a numeric, integer or index function's item; the
    /// representation here only gives that nominal item its digit capacity (DOC-A.1-92). The question
    /// "described … as usage display or national" that §2023:8.8.4.2.5, §2023:14.9.43.3 SR1 and §2023:14.9.22.3 SR2 ask is asked of the
    /// operand AS WRITTEN, through <c>IntrinsicSig.ImplicitUsageOf</c> (<c>OperandUsage.FunctionIsNotDisplayOrNational</c>),
    /// and no admission rule reads this description.</para></summary>
    public static PicInfo FunctionValuePic { get; } =
        new(PicCategory.Numeric, Usage.Display, Length: ReturnedIntegerDigits + ReturnedFractionDigits,
            Digits: ReturnedIntegerDigits + ReturnedFractionDigits, Scale: ReturnedFractionDigits, Signed: true);

    /// <summary>The integer digits of <see cref="FunctionValuePic"/>.</summary>
    private const int ReturnedIntegerDigits = 21;

    /// <summary>The fraction digits of <see cref="FunctionValuePic"/>.</summary>
    private const int ReturnedFractionDigits = 9;

    /// <summary>The §2023:15.4 temporary's description for an INTEGER function's returned value (§2023:15.2 GR5 — "no
    /// digits to the right of the decimal point"): the same 30-digit wide tier as <see cref="FunctionValuePic"/>,
    /// at scale 0, so the temporary's literal-form text image (DOC-A.1-92) is the integer the function renders
    /// directly, with no fraction digits.</summary>
    public static PicInfo IntegerFunctionValuePic { get; } =
        new(PicCategory.Numeric, Usage.Display, Length: 30, Digits: 30, Scale: 0, Signed: true);

    /// <summary>⛔ THE CATEGORY HALF OF THE ONE CARRIER DECISION: true when an item of this PICTURE/USAGE is
    /// held in a C# <see cref="string"/> — alphanumeric, numeric-edited, national (one UTF-16 char per position, D-N1) and
    /// boolean (one '0'/'1' char per position, D-B1). <see cref="Carrier"/> answers <see cref="CarrierKind.String"/> exactly for these, by
    /// reading this predicate; the item half (a numeric leaf the binder stores as its character image) is
    /// <see cref="DataItem.IsStringCarrier"/>. Every consumer that asks "is this leaf string-carried" reads one of the two,
    /// never a category list of its own, so a change of carrier (a packed boolean, say) is made here and nowhere else
    /// (<c>StringCarrierDriftTests</c>).</summary>
    public bool IsStringCarrier => Category is PicCategory.Alphanumeric or PicCategory.NumericEdited
        or PicCategory.National or PicCategory.Boolean;

    /// <summary>The carrier this item's value is held in (kb/Work PB6849): the typed fact the printers spell and the type-identity
    /// key reads through <see cref="Model.Carrier.KeyText"/>.</summary>
    public Carrier Carrier => Category switch
    {
        // National (one UTF-16 char per national position, D-N1) and boolean (one '0'/'1' char per boolean
        // position, D-B1) ride the same fixed-width string substrate as alphanumeric: the ONE category list.
        _ when IsStringCarrier => Carrier.String,
        // A typed object reference is the class's emitted type (nullable — COBOL initial state is NULL,
        // §2023:13.18.63); universal → CobolObject? (D-U1: CobolObject IS the runtime universal type — every
        // emitted class derives from it (D2), GR2b defers non-COBOL interop, dispatch sites need no cast,
        // and a non-CobolObject can never leak in). The name mapping matches the ClassUnit emission convention
        // (Sanitize + uppercase — COBOL class names are case-insensitive, §2023:8.3.2.2).
        PicCategory.ObjectReference => Carrier.ObjectReference((ObjectRef ?? ObjectRefDescriptor.Universal).Class),
        // A data pointer is the runtime ManagedPointer carrier; its COBOL initial state is NULL (the Null
        // singleton), so the field is non-nullable and always at least Null.
        PicCategory.Pointer => Carrier.Pointer,
        // A program pointer is the runtime ProgramPointer carrier (§2023:13.18.60.4 GR24 — the address of an
        // outermost program; a readonly identity struct whose default IS the NULL program address).
        PicCategory.ProgramPointer => Carrier.ProgramPointer,
        // A function pointer is the runtime FunctionPointer carrier (§2023:13.18.60.4 GR26 — the address of a
        // function; the ProgramPointer twin, a SEPARATE readonly identity struct so the generated code cannot
        // make the two categories assignment-compatible behind the binder's screens).
        PicCategory.FunctionPointer => Carrier.FunctionPointer,
        // A message tag is the runtime MessageTag carrier (§2023:13.18.60.4 GR9 — a readonly struct whose default IS the
        // null content, §2023:8.4.3.10.4 GR4; DOC-A.1-212).
        PicCategory.MessageTag => Carrier.MessageTag,
        // Fixed-point numerics (DISPLAY/COMP/COMP-3/COMP-5) are stored as a native integer holding the UNSCALED
        // value (all digits; the decimal point is implied by Scale, compile-time metadata) — Int64 up to 18 digits,
        // Int128 for the 19–31-digit 2002+ tier. COMP-1/COMP-2 are hardware floats. (No decimal/BigInteger.)
        // ⛔ An UNSIGNED BinaryCapacity item owns its full container range (§2023:13.18.60.4 GR12 / DOC-A.1-208; owner decision), so its carrier is the container's own unsigned type wherever a signed
        // carrier cannot hold that range: an 8-byte container holds [0, 2^64) → UInt64 (Int64 tops out at 2^63−1 —
        // the F75 fold/storage disagreement), a 16-byte container holds [0, 2^128) → UInt128. Containers of
        // 4 bytes and below fit Int64 exactly and keep the common carrier.
        PicCategory.Numeric => Usage switch
        {
            _ when IsBinaryFloat => IsSingle ? Carrier.Single : Carrier.Double,   // binary32 / binary64 (IsBinaryFloat)
            // FLOAT-DECIMAL-16/34 are processor-dependent NON-support (rejected at ParseUsage, COBOL1564) — this
            // fallback map is unreached in a valid compile (never emit a non-conforming decimal for a pinned IEEE format).
            Usage.FloatDecimal16 or Usage.FloatDecimal34 => Carrier.Decimal,
            _ when IsUnsignedWideBinary => Carrier.UInt128,
            _ when IsUnsignedLongBinary => Carrier.UInt64,
            _ => Digits > 18 ? Carrier.Int128 : Carrier.Int64,
        },
        _ => Carrier.Unstored, // Group: never stored as a scalar (emitted as a record struct).
    };

    /// <summary>True for a floating-point usage (COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED and the 2014
    /// FLOAT-BINARY-*/FLOAT-DECIMAL-* family); its value is IEEE floating-point, not a scaled integer (D16).
    /// FLOAT-EXTENDED maps to double — no .NET quad (§2023:13.18.60.4 GR13 subset nesting).</summary>
    public bool IsFloat => Usage is Usage.Float or Usage.Double
        or Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
        or Usage.FloatBinary32 or Usage.FloatBinary64 or Usage.FloatBinary128
        or Usage.FloatDecimal16 or Usage.FloatDecimal34;

    /// <summary>A receiver of this description is floating-point: a floating-point usage (<see cref="IsFloat"/>) or a floating-point numeric-edited item
    /// (<see cref="IsFloatEdited"/>). It has no fraction scale to give the value it takes.</summary>
    public bool IsFloatingPointReceiver => IsFloat || IsFloatEdited;

    /// <summary>True for a SINGLE-precision float usage (COMP-1 / FLOAT-SHORT / FLOAT-BINARY-32 = IEEE binary32) —
    /// drives the <c>f</c> literal suffix and the <c>(float)</c> store cast; every other float usage is double.</summary>
    public bool IsSingle => Usage is Usage.Float or Usage.FloatShort or Usage.FloatBinary32;

    /// <summary>The digits a floating-point item has when a MOVE rule counts "the number of digits in the receiving operand" (§2002:14.8.24.3 GR4b.3.b): the
    /// longest decimal integer of which every value is held exactly, 7 digits in a binary32 item (its integers are exact to 2^24) and 15 in a binary64 one
    /// (to 2^53). The description gives none, so this is the implementation's determination (docs/conformance/3.10).</summary>
    public int FloatIntegerDigits => IsSingle ? 7 : 15;

    /// <summary>A numeric item held as an IEEE BINARY float: binary32 when <see cref="IsSingle"/> (COMP-1 / FLOAT-SHORT /
    /// FLOAT-BINARY-32), else binary64 (COMP-2 / FLOAT-LONG / FLOAT-BINARY-64, and FLOAT-EXTENDED, whose representation
    /// "is implementor-defined", §2023:13.18.60.4 GR21, and has no .NET quad). FLOAT-BINARY-128 is processor-dependent non-support (rejected at ParseUsage, COBOL1564)
    /// and maps to binary64 only so a doomed emit stays crash-free. The FLOAT-DECIMAL usages are not binary. The typed
    /// fact the binder asks, never the backend's carrier type name.</summary>
    public bool IsBinaryFloat => Category is PicCategory.Numeric && IsFloat && Usage is not (Usage.FloatDecimal16 or Usage.FloatDecimal34);

    /// <summary>The default C# initializer for an item with no VALUE clause (COBOL initial state, ISO §2023:13.18.63).</summary>
    public string DefaultInitializer => Category switch
    {
        // An object reference's COBOL initial state IS null (§2023:13.18.60.4 — the predefined NULL reference);
        // .NET reference-default null matches exactly, no init needed beyond the explicit form.
        PicCategory.ObjectReference => "null",
        PicCategory.Pointer => "ManagedPointer.Null",   // the predefined NULL data pointer (§2023:8.4.3.10)
        PicCategory.ProgramPointer => "ProgramPointer.Null",   // the NULL program address (§2023:8.4.3.10.4 GR3)
        PicCategory.FunctionPointer => "FunctionPointer.Null",   // the NULL function address (§2023:8.4.3.10.4 GR2)
        PicCategory.MessageTag => "MessageTag.Null",   // the null content (§2023:8.4.3.10.4 GR4; §2023:13.18.63.4 GR4)
        // Alphanumeric AND national default to spaces (the national space is U+0020 under the D-N4 Latin-1
        // repertoire); boolean to boolean zeros (§2023:13.18.63 — the category fill values); numeric to zero (unscaled).
        PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.National
            => $"new string(' ', {Length})",
        PicCategory.Boolean => $"new string('0', {Length})",
        PicCategory.Numeric => Usage switch
        {
            Usage.Float or Usage.FloatShort or Usage.FloatBinary32 => "0f",
            Usage.Double or Usage.FloatLong or Usage.FloatExtended or Usage.FloatBinary64 or Usage.FloatBinary128 => "0d",
            Usage.FloatDecimal16 or Usage.FloatDecimal34 => "0m",   // unreached (rejected at ParseUsage, COBOL1564)
            _ when IsUnsignedWideBinary => "(UInt128)0",
            _ when IsUnsignedLongBinary => "0UL",
            _ => Digits > 18 ? "(Int128)0" : "0L",
        },
        _ => "default",
    };

    /// <summary>
    /// The BYTE REPRESENTATION this item's storage takes (<see cref="NumericByteForm"/>, which carries the
    /// pinned form of each) — the one fact that decides what the item occupies at EVERY byte boundary: the
    /// record/group character image, a file record, a SORT key window and the REDEFINES backing
    /// (DESIGN §14.4). ISO §2023:13.18.60.4 GR4 (BINARY, "a radix of 2 is used") and GR11 (PACKED-DECIMAL,
    /// "a radix of 10 … the minimum possible configuration") leave the representation to the implementor and
    /// §2023:4.2.16 obliges us to document the choice; <see cref="StorageWidth"/> is the width that representation
    /// implies, and <c>DataItem.ByteWidth</c> / <c>DataItem.ImageWidth</c> are two views of it, never two answers.
    /// <para>The truncation discipline CANNOT stand in for this: USAGE DISPLAY and USAGE BINARY are both
    /// <see cref="NumericTruncation.DigitCount"/> yet occupy entirely different bytes.</para>
    /// <para>Consulted only where a <c>NumProfile</c> is emitted (every numeric item, floats included, and USAGE INDEX by the owner decision of kb/Work R40 — see
    /// <c>RecordStructEmitter.ProfiledItems</c>); <see cref="NumericByteForm.None"/> remains only for the
    /// usages that carry no profile at all. <c>NumericByteFormDriftTests</c> pins the whole table.</para>
    /// </summary>
    public NumericByteForm ByteForm => UsageFamilies.Representation(Usage) switch
    {
        // Radix 2 (GR4 BINARY / GR6 COMPUTATIONAL / GR12 the fixed-width binary usages) — two's complement,
        // big-endian, StorageWidth bytes. COMP-5 and BINARY-CHAR..DOUBLE share the form: their
        // BinaryCapacity discipline is a CAPACITY fact (values beyond the PICTURE digit count), never a
        // representation fact — which is exactly what lets them be admitted to the image on THIS
        // form (the width is StorageWidth; a full-container value rides FormatImage's Int128 bits
        // contract). Stating the form here makes admitting them a width question, and the width is
        // already pinned.
        Usage.Binary or Usage.Comp5 or Usage.BinaryChar or Usage.BinaryShort or Usage.BinaryLong
            or Usage.BinaryDouble => NumericByteForm.Binary,
        // Radix 10 BCD (GR11), with or without the trailing sign nibble the 2023 WITH NO SIGN phrase drops.
        Usage.Packed => PackedNoSign ? NumericByteForm.PackedNoSign : NumericByteForm.Packed,
        // The CHARACTER image — one character per digit position (GR7 for DISPLAY, GR8 for NATIONAL).
        // ⛔ NATIONAL SHARES THE ZONED FORM, and that is the whole of design D-N7: a
        // national-form numeric item's image is the SAME digit run its DISPLAY twin holds — §2023:13.18.40.4 GR1
        // makes each of those digits a NATIONAL character position rather than an alphanumeric one, and
        // §2023:13.18.60.4 GR8 pins what a national character position occupies (two bytes, D-N1). The doubling is
        // therefore a property of the CHARACTER→BYTE transform, applied once by the one national coding
        // (NationalWindow / NationalImage.Bytes) at every byte boundary, never a second numeric byte form: a
        // "NationalZoned" form would have to re-derive every digit, sign and de-edit rule Zoned already owns.
        // USAGE BIT and the carrier usages never reach this property.
        Usage.Display or Usage.National => NumericByteForm.Zoned,
        // IEEE 754 interchange, big-endian GR14/GR15 PIN the FLOAT-BINARY forms and
        // GR13 leaves COMP-1/COMP-2/FLOAT-* to the implementor — one encoding serves both. FLOAT-BINARY-128
        // and the decimal floats never reach here (rejected at ParseUsage).
        Usage.FloatShort or Usage.FloatBinary32 => NumericByteForm.Ieee32,
        Usage.FloatLong or Usage.FloatExtended or Usage.FloatBinary64 => NumericByteForm.Ieee64,
        // The owner decision of kb/Work R40 (the last leaf-kind exclusion): an index data
        // item's image is its occurrence number as an 8-byte BIG-ENDIAN two's-complement binary — the
        // documented 64-bit carrier's bytes, in the byte order every other pinned form uses (A.1 item 211,
        // §2023:4.2.16; the representation determination is §2023:13.18.60.4 GR10's implementor latitude). The
        // REFERENCE restriction is §2023:13.18.60.3 SR10 — SEARCH/SET, relation conditions, intrinsic and inline
        // method-invocation arguments, and the USING phrases of a PD header / CALL / INVOKE — a
        // statement-surface syntax rule that stands; this row opens the GROUP's byte crossing.
        Usage.Index => NumericByteForm.Binary,
        _ => NumericByteForm.None,
    };

    /// <summary>⛔ DO THE SAME STORED CHARACTERS READ AS THE SAME VALUE under both descriptions, their scales aside? The same usage
    /// and byte form, byte order (§2023:13.18.60.4 GR19 a), b)), digit count, and sign presence and placement. Two members of a
    /// REDEFINES class share one typed field, and a group MOVE copies two groups member by member, only where this holds:
    /// everywhere else the characters themselves are shared or copied (§2023:13.18.44.4 GR2, §2023:14.9.25.4 GR4), and each
    /// description reads them its own way.</summary>
    public static bool SameStoredForm(PicInfo a, PicInfo b) =>
        UsageFamilies.Representation(a.Usage) == UsageFamilies.Representation(b.Usage)
        && a.ByteForm == b.ByteForm && a.FloatLittleEndian == b.FloatLittleEndian && a.Digits == b.Digits
        && a.Signed == b.Signed && (!a.Signed || a.SignKind == b.SignKind);

    /// <summary>True when this picture is a numeric with a PINNED byte representation — a
    /// <see cref="ByteForm"/> other than <see cref="NumericByteForm.None"/> — i.e. it can occupy positions in
    /// a record/group image, cross CALL/MOVE as group bytes, and back a REDEFINES window. ⛔ THE ONE image
    /// predicate: it is DERIVED from the ByteForm table, never a hand-rolled usage union —
    /// four copies of the union had drifted to {Display, Binary, Packed} (wave 1 admitted COMP-5/
    /// BINARY-CHAR..DOUBLE; wave 2 the IEEE float forms, which retired the interim !IsFloat conjunct exactly
    /// as its doc promised; the R40 decision pinned USAGE INDEX's 8-byte binary occurrence-number image,
    /// closing the last leaf-kind exclusion). EVERY numeric usage that survives ParseUsage now answers true.
    /// A usage added to ByteForm widens every consumer HERE.</summary>
    public bool HasImageByteForm => Category is PicCategory.Numeric && ByteForm is not NumericByteForm.None;

    /// <summary>⛔ THE ONE "is this a fixed-point numeric item whose IMAGE is a run of digit CHARACTERS?"
    /// predicate — category numeric, not floating-point, and one of the two CHARACTER usages: DISPLAY (ISO
    /// §2023:13.18.60.4 GR7 — "an alphanumeric coded character set shall be used to represent a data item in the
    /// storage of the computer") or NATIONAL (GR8 — "a national coded character set shall be used",
    /// §2023:13.18.60.3 SR12's national-form numeric, LIVE). The two differ only in how one of
    /// those characters is SERIALIZED — design D-N7 pins two UTF-16BE bytes per national position — never in
    /// what the image IS, so a site asking about the IMAGE wants both.
    /// <para>⛔ IT IS THE IMAGE-FORM QUESTION, NOT THE CARRIAGE ONE, and the pair is easy to conflate because
    /// for usage DISPLAY the two answers coincide. Read it where the item is VIEWED through its characters and
    /// keeps its native carrier — a reference modification (§2023:8.4.3.3.4 GR3/GR5a), a RENAMES span's
    /// <c>NumericImagePlace</c> (§2023:13.18.45). (A STRING receiver is not such a site: it is a CHARACTER CHANNEL, so
    /// its numeric DISPLAY item is promoted to its image.) Do NOT read it where the
    /// question is whether the leaf's carrier may be REPLACED by that character string
    /// (<c>DataBindState.ImageForcedItems</c> / <c>StorageFormPass</c>'s promotion): promotion pins the carrier at
    /// <c>ImageWidth</c> CHARACTER positions, which for usage DISPLAY is the leaf's whole storage and for usage
    /// NATIONAL is half of it (D-N1), and promoting a national-form numeric leaf was MEASURED to corrupt a plain
    /// group-to-group MOVE between two of them. Each such site says so in its own comment. The carriage sites
    /// answer their own question: the whole-group promotion stays DISPLAY-only, while <c>MoveBinder</c>'s two
    /// single-leaf marks (a figurative fill, a reference-modified store) admit usage NATIONAL because the leaf
    /// has no other carrier for those characters.</para></summary>
    public bool IsCharacterFormNumeric =>
        Category is PicCategory.Numeric && !IsFloat && UsageFamilies.IsDisplayOrNational(Usage);

    /// <summary>The CAPACITY discipline that bounds this item's value — the SIZE ERROR boundary
    /// (<see cref="NumericTruncation"/>). Orthogonal to <see cref="ByteForm"/>, which is the byte
    /// representation: BINARY truncates by PICTURE digit count exactly as DISPLAY does, while COMP-5 and the
    /// fixed-width binary usages hold the native two's-complement range of their byte width (ISO §2023:13.18.60.4
    /// GR12), and PACKED-DECIMAL's capacity follows its BCD nibbles. An index data item has no PICTURE, so no digit count bounds it: its
    /// capacity is its 8-byte container's (§2023:13.18.60.4 GR10, DOC-A.1-211). By digit count its capacity was 10^0, which admits zero alone.</summary>
    public NumericTruncation Truncation => UsageFamilies.Representation(Usage) switch
    {
        Usage.Packed => NumericTruncation.PackedDecimal,
        Usage.Comp5 or Usage.BinaryChar or Usage.BinaryShort or Usage.BinaryLong or Usage.BinaryDouble or Usage.Index
            => NumericTruncation.BinaryCapacity,
        _ => NumericTruncation.DigitCount,
    };

    /// <summary>⛔ THE ONE UNIT READER (docs/DATA_MODEL_DESIGN.md D-N1): how many bytes one
    /// character position of this item occupies. It is a function of the USAGE alone — ISO §2023:13.18.60.4 GR8 ("The
    /// implicit or explicit USAGE NATIONAL clause specifies that a national coded character set shall be used to
    /// represent a data item in the storage of the computer") speaks of usage, and a usage-national item may be of
    /// category boolean, national, national-edited, numeric or numeric-edited — so a usage-national position is
    /// <c>NationalImage.BytesPerNational</c> bytes (D-N1: UTF-16) and every other character position one. A byte count
    /// keyed on <c>PicCategory.National</c> sent a boolean usage-national slice one byte per position
    /// (<c>BYTE-LENGTH(BN(1:2))</c> = 2); this is the only spelling. A usage-bit
    /// position is a BIT, not a byte fraction: <see cref="RefModPlace.PositionBits"/> owns that unit.</summary>
    public int BytesPerPosition => BytesPerPositionOf(Usage);

    /// <summary><see cref="BytesPerPosition"/> for a usage that is known without a picture — a national GROUP's
    /// as-if usage (§2023:13.18.29.4 GR2b), which <c>RecordLayout</c> asks before usage propagation has run.</summary>
    public static int BytesPerPositionOf(Usage usage) =>
        usage is Usage.National ? WiseOwl.Cobol.Runtime.NationalImage.BytesPerNational : 1;

    /// <summary>The item's storage width in BYTES for every usage that has one of its own — the width its
    /// <see cref="ByteForm"/> lays out, the width <c>FUNCTION BYTE-LENGTH</c> reports, and the width it
    /// occupies in a record image (0 for the usages whose bytes ARE their character positions).</summary>
    public int StorageWidth => UsageFamilies.Representation(Usage) switch
    {
        // WITH NO SIGN (§2023:13.18.60.4 GR11) drops the trailing sign nibble → exactly the digit nibbles.
        Usage.Packed => PackedNoSign ? (Digits + 1) / 2 : Digits / 2 + 1,
        // ⛔ The ladder must be SUFFICIENT, not merely conventional: §2023:13.18.60.4 GR4 closes with "Sufficient
        // computer storage shall be allocated by the implementor to contain the maximum range of values implied
        // by the associated decimal picture character-string." 1-2-4-8 covers 1..18 digits exactly (a signed
        // 18-digit max 10^18−1 fits 2^63−1; a signed 19-digit 10^19−1 does NOT), so a 19–38-digit picture — legal
        // at COBOL-2002+ and already stored as Int128 (IsWide/Carrier) — takes the 16-byte tier. Before this the
        // table answered 8 for every picture ≥ 10 digits, so PIC S9(31) COMP claimed a width that cannot hold it.
        // The ladder is SIGN-INDEPENDENT — an unsigned 19-digit value would fit 8 bytes, but GR12 pins SIGNED and
        // UNSIGNED to one width for the fixed-width binary usages and every surveyed compiler follows that, so
        // the boundary is set by the signed worst case rather than splitting one picture into two widths.
        Usage.Binary or Usage.Comp5 => Digits <= 2 ? 1 : Digits <= 4 ? 2 : Digits <= 9 ? 4 : Digits <= 18 ? 8 : 16,
        // The fixed-width binary usages own their byte width directly (independent of the implied Digits;
        // ISO §2023:13.18.60.4 GR21 — implementor-defined length, SIGNED and UNSIGNED the same width).
        Usage.BinaryChar => 1,
        Usage.BinaryShort => 2,
        Usage.BinaryLong => 4,
        Usage.BinaryDouble => 8,
        // The R40 pin: 8 bytes — the documented 64-bit occurrence-number carrier (A.1 item 211).
        Usage.Index => 8,
        // The IEEE interchange widths (§2023:13.18.60.4 GR13-GR15).
        Usage.FloatShort or Usage.FloatBinary32 => 4,
        Usage.FloatLong or Usage.FloatExtended or Usage.FloatBinary64 => 8,
        _ => 0,
    };

    /// <summary>⛔ THE ONE STATEMENT OF AN ITEM'S RUNTIME <c>NumProfile</c>, threaded into every numeric store so arithmetic obeys the receiver's PICTURE+USAGE. A METHOD, NOT A PROPERTY, because the profile
    /// carries a compile option: the over-punch convention (<c>--sign-encoding</c>, Annex A.1 items 177/178) is a property of the COMPILED PROGRAM, so a required parameter makes every emitted profile state it. Each member the
    /// profile states and its value (an <see cref="int"/>, a <see cref="bool"/> or one of the runtime's enums), in the
    /// order written. The C# back end builds them as <c>NumProfileTree.Of</c>'s node (printed <c>new NumProfile { … }</c>); a CIL back end calls each member's init setter
    /// with the value. A member is absent when the runtime's default is the value:
    /// HIGH-ORDER-RIGHT (§2023:13.18.60.4 GR19b via §2023:11.9.8 wave 2) is stated only when set, and the
    /// over-punch convention only when it is not <c>SignEncoding.Ibm</c>, the documented default (kb/Work PB803), so an
    /// ordinary compile's profiles are those from before either existed. <c>NumProfileStatementDriftTests</c> holds
    /// every init member of <c>NumProfile</c> to this list.</summary>
    public IEnumerable<(string Member, object Value)> ProfileValues(SignEncoding signEncoding)
    {
        var p = Profile(signEncoding);
        yield return (nameof(p.Digits), p.Digits);
        yield return (nameof(p.FractionDigits), p.FractionDigits);
        yield return (nameof(p.Signed), p.Signed);
        yield return (nameof(p.SignKind), p.SignKind);
        yield return (nameof(p.Truncation), p.Truncation);
        yield return (nameof(p.ByteForm), p.ByteForm);
        yield return (nameof(p.StorageLength), p.StorageLength);
        if (p.FloatLittleEndian) yield return (nameof(p.FloatLittleEndian), true);
        if (p.SignEncoding is not SignEncoding.Ibm) yield return (nameof(p.SignEncoding), p.SignEncoding);
    }

    /// <summary>The runtime profile itself, for the binder to ask at compile time what a typed field would hold
    /// (<see cref="GroupValueLeaves"/>). <see cref="ProfileValues"/> states this value member by member for the back ends, so the two
    /// cannot differ.</summary>
    public WiseOwl.Cobol.Runtime.NumProfile Profile(SignEncoding signEncoding) => new()
    {
        Digits = Digits, FractionDigits = Scale, Signed = Signed, SignKind = SignKind, Truncation = Truncation, ByteForm = ByteForm,
        StorageLength = StorageWidth, FloatLittleEndian = FloatLittleEndian, SignEncoding = signEncoding,
    };

    /// <summary>The runtime <see cref="NumericSign"/> of a numeric item (DESIGN §6.4): binary/packed
    /// usages use a leading minus; the CHARACTER-FORM usages use over-punch (trailing by default, leading under
    /// SIGN LEADING) or a separate <c>+</c>/<c>-</c> character under SIGN SEPARATE (ISO §2023:13.18.52.4 GR5/GR6). The ONE
    /// computation of SignKind — also called by the binder's group-SIGN inheritance pass with the nearest-ancestor
    /// clause.
    /// <para>⛔ BOTH CHARACTER-FORM USAGES, not display alone. §2023:13.18.52.3 SR2 names exactly the
    /// pair — "The usage of an elementary item for which the SIGN clause is specified shall be display or
    /// national" — and GR6a makes a SEPARATE sign "the leading (or, respectively, trailing) character position of
    /// the data item to which it applies; this character position is not a digit position", which under usage
    /// national is a NATIONAL character position (§2023:13.18.40.4 GR1). The display-only arm sent a national-form
    /// signed item to BinaryMinus, which dropped that position from every width the model derives from
    /// SignKind: <c>PIC S9(3) USAGE NATIONAL SIGN IS LEADING SEPARATE</c> measured FUNCTION LENGTH 3 and
    /// BYTE-LENGTH 6 where the item is 4 national positions and 8 bytes, while its DISPLAY twin measured 4.</para></summary>
    public static NumericSign SignKindFor(Usage usage, bool signed, SignSpec? sign)
    {
        if (!signed) return NumericSign.TrailingOverpunch;                        // unused for an unsigned item
        if (!UsageFamilies.IsDisplayOrNational(usage)) return NumericSign.BinaryMinus;   // COMP / COMP-3 / COMP-5
        if (sign is { Separate: true }) return sign.Leading ? NumericSign.LeadingSeparate : NumericSign.TrailingSeparate;
        return sign is { Leading: true } ? NumericSign.LeadingOverpunch : NumericSign.TrailingOverpunch;
    }

    /// <summary>The RECOVERY shape for an entry whose declaration has already FAILED to bind (an invalid
    /// PICTURE, an illegal picture-less USAGE NATIONAL/BIT elementary item, ...): elementary alphanumeric of the
    /// picture's width (1 when nothing usable). The compile has already errored -- this value only keeps the
    /// doomed emit pass crash-free (CompilerDriver reports bind diagnostics after Emit completes; the
    /// binary_usage crash, DEVLOG 597). A plain VALUE, never an identity-tested sentinel: the former
    /// reference-comparable RecoveryItem / NationalUsagePending / BitUsagePending singletons are replaced by the
    /// explicit <c>DataItem.Pending</c> adjudication mark (P5.11c).</summary>
    public static PicInfo Recovery(int length = 1) =>
        new(PicCategory.Alphanumeric, Usage.Display, Length: Math.Max(1, length), Digits: 0, Scale: 0, Signed: false)
        { IsRecovery = true, IsPlaceholder = true };

    /// <summary>The profile of a description its edition gate refuses (<see cref="RefusingGate"/>; kb/Work PB7430): the
    /// analysed profile <paramref name="analysed"/>, marked refused, so every later screen reads it as no category and no
    /// size (<see cref="IsRecovery"/>, <see cref="AnalyzedCategory"/>) while the statements that dispatch on its kind — a
    /// pointer, an object reference — still bind it as one. It names the construct <paramref name="construct"/> whose
    /// introduction gate (COBOL0900, <c>VersionConformancePass.GateDataItem</c>) is the description's one report.</summary>
    public static PicInfo RefusedByGate(PicInfo analysed, string construct) =>
        analysed with { IsRecovery = true, RefusingGate = construct };

    /// <summary>The profile of a description whose usage this implementation does not provide (<see cref="UsageFamilies.IsNotProvided"/>):
    /// marked refused, naming no gate, because COBOL1564 at the USAGE clause is its one report (kb/Work PB8596).</summary>
    public static PicInfo NotProvided(PicInfo analysed) => analysed with { IsRecovery = true };

    /// <summary>The <see cref="Recovery"/> shape for a description its edition gate refuses before any profile could be
    /// analysed (a floating-point edited PICTURE below COBOL-2002, whose shape is not checked).</summary>
    public static PicInfo RefusedByGate(int length, string construct) => Recovery(length) with { RefusingGate = construct };

    /// <summary>A USAGE MESSAGE-TAG item's representation (ISO §2023:13.18.60.4 GR9; PICTURE-less per §2023:13.16.3 SR8 — the
    /// <see cref="FunctionPointerItem"/> synthesis pattern). Occupies NO character positions of its own: the item is the
    /// managed <c>MessageTag</c> carrier of a slot (DOC-A.1-212, the slot rule D-SLOT), never storage bytes.</summary>
    public static PicInfo MessageTagItem() =>
        new(PicCategory.MessageTag, Usage.MessageTag, Length: 0, Digits: 0, Scale: 0, Signed: false);

    /// <summary>The synthesized profile of a PICTURE-less <c>USAGE INDEX</c> data item (ISO §2023:13.18.60): an
    /// elementary <c>long</c> holding an occurrence number. Digits/Scale are irrelevant — SET copies an index value
    /// UNCHANGED (§2023:14.9.39.4 GR2b), never through a PICTURE store. Its IMAGE is the R40 pin — the occurrence
    /// number as 8 big-endian TWO'S-COMPLEMENT bytes (<see cref="ByteForm"/> Binary, <see cref="StorageWidth"/>
    /// 8) — so an INDEX-leaf group crosses images/CALL/MOVE/DISPLAY; §2023:13.18.60.3 SR10 still restricts what may
    /// REFERENCE the item. ⛔ <c>Signed: true</c> IS the two's-complement pin (the R40 review fleet): the
    /// carrier is a signed <c>long</c>, and an UNSIGNED profile routes FormatBinaryImage through its
    /// absolute-value arm and ParseBinaryImage through zero-extension — magnitude out, unsigned in, NOT an
    /// involution, so a group MOVE of arbitrary bytes (HIGH-VALUES) silently rewrote the index window where
    /// §2023:14.9.25.4 GR4 requires a representation copy. Signed makes both lanes the documented form.</summary>
    public static PicInfo IndexItem { get; } = new(PicCategory.Numeric, Usage.Index, Length: 0, Digits: 0, Scale: 0, Signed: true);

    /// <summary>The synthesized profile of a PICTURE-less floating-point item — COMP-1/COMP-2/FLOAT-SHORT/-LONG/
    /// -EXTENDED (ISO §2023:13.18.60.2: floating-point usages are picture-less). Category Numeric, SIGNED (§2023:13.18.60.4
    /// GR13 — "signed numeric data items"); <c>Digits</c>/<c>Scale</c> are inert (no PICTURE truncation, and the
    /// §2023:14.7 composite-digit rule excludes float operands). The value lives in a native <c>float</c>/<c>double</c>
    /// field (D16), not the scaled-integer substrate; <c>IsWide</c> stays false (it already guards <c>!IsFloat</c>).
    /// <para><paramref name="floatBinaryEndianness"/> is the item's EFFECTIVE endianness — its own
    /// endianness-phrase (§2023:13.18.60.2) where it wrote one, else the unit's OPTIONS FLOAT-BINARY model (§2023:11.9.8),
    /// merged by <c>DataBinder</c> at the single call site per §2023:11.9.8.3 SR2/SR3 ("in which an endianness-phrase
    /// is not specified"). THIS is the one application of GR19a/b: HIGH-ORDER-RIGHT flips
    /// <see cref="FloatLittleEndian"/> for the STANDARD binary float usages only (§2023:13.18.60.4 GR19b/GR19c);
    /// <see cref="FloatEndianness.Unspecified"/>/HIGH-ORDER-LEFT and every non-standard float usage stay
    /// big-endian (§2023:11.9.8.3 SR1 — our documented default; GR13/GR21 — our implementor pin). FLOAT-BINARY-128 is
    /// in §2023:3.166's family and so ADMITS the phrase, but the usage itself is documented non-support
    /// (COBOL1564) and has no IEEE image lane, so it stays big-endian here too.</para></summary>
    public static PicInfo FloatItem(Usage usage, FloatEndianness floatBinaryEndianness = FloatEndianness.Unspecified) =>
        new(PicCategory.Numeric, usage, Length: 0, Digits: 0, Scale: 0, Signed: true)
        {
            FloatLittleEndian = usage is Usage.FloatBinary32 or Usage.FloatBinary64
                && floatBinaryEndianness is FloatEndianness.HighOrderRight,
        };
}
