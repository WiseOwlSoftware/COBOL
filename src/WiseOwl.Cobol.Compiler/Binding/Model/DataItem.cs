// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// A bound DATA DIVISION item: a node in the record tree. Elementary items (<see cref="Pic"/> non-null) become
/// native C# fields; group items (children, no PIC) become nested <c>record struct</c> types. There is no byte
/// offset or storage length — the .NET type IS the storage.
/// </summary>
public sealed class DataItem
{
    /// <summary>The COBOL level number (01, 05, 77, …). Levels 66/88 are not modeled in this slice.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "both GR-1 exclusion lists exclude the level-number (ISO §2023:13.18.57.4 GR1 / §2023:13.18.49.4 GR1); a cloned subordinate RENUMBERS relative to its new subject (§2023:13.18.49.4 GR2b/GR2c)")]
    public required int Level { get; init; }

    /// <summary>
    /// A globally-unique id assigned at bind time. It backs the collision-free names for an item's
    /// <c>record struct</c> type (<see cref="StructName"/>) and its numeric profile field (<see cref="ProfileName"/>)
    /// — two distinct groups both named <c>REC</c>, or two leaves both named <c>NUM</c> in different groups, would
    /// otherwise collide. (The member/field name, <see cref="ClrName"/>, only needs to be unique within its struct.)
    /// </summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "identity — every clone gets a FRESH Uid; StructName/ProfileName ride on it, so a shared one would collide the clone's emitted type with the template's")]
    public int Uid { get; set; }

    /// <summary>The original COBOL data-name, or <see langword="null"/> for <c>FILLER</c>.</summary>
    [DescriptionCopy(DescriptionCopyKind.MemberOnly,
        "both GR-1 exclusion lists exclude the NAME of a subject; a cloned SUBORDINATE keeps its own (ISO §2023:13.18.49.4 GR2a — 'the same names, descriptions, and hierarchy')")]
    public string? CobolName { get; init; }

    /// <summary><see cref="CobolName"/> AS THE DECLARING TOKEN WROTE IT, which a listing prints (<see cref="CobolName"/> is the lexer's
    /// edition spelling, <c>CobolNames.EditionSpelling</c>, the one comparer's key); null when the word is written as it is spelled, and for
    /// an item no token declares.</summary>
    [DescriptionCopy(DescriptionCopyKind.MemberOnly,
        "the name travels with the clone exactly as CobolName does: both GR-1 exclusion lists exclude the NAME of a subject, a cloned SUBORDINATE keeps its own")]
    public string? WrittenName { get; init; }

    /// <summary>The name a diagnostic prints for this item: the declaring token's spelling (<see cref="WrittenName"/>), else <see cref="CobolName"/>, else <c>FILLER</c>.
    /// The one reader of an item's own name for message text; <see cref="CobolName"/> is the comparison spelling and, at 2002, may be a stand-in.</summary>
    public string DisplayName => WrittenName ?? CobolName ?? "FILLER";

    /// <summary>The CLR name of this item's member or field — the same for every backend (DESIGN-backend-abstraction §1.2): <see cref="CsNames.Allocate"/>d at bind time in the item's scope (its group's
    /// record struct, or the program class for a root), so it is unique there and never a C# keyword.
    /// <para>⛔ It is a NAME, never an access expression, for every item: a carrier-resident formal
    /// keeps its own name, and the carrier its storage is reached through is <see cref="ResidentCarrier"/>.</para></summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "identity — re-uniquified among the clone's NEW siblings")]
    public required string ClrName { get; set; }

    /// <summary>The analyzed PICTURE/USAGE for an elementary item; <see langword="null"/> for a group.</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "PICTURE (ISO §2023:13.18.40) — in neither GR-1 exclusion list")]
    public PicInfo? Pic { get; set; }

    /// <summary>The prototype a restricted program- or function-pointer's <see cref="PicInfo.RestrictedPrototypeName"/>
    /// resolves to through the unit's prototype tables — its namespace, externalized name and signature — set post-build by <c>DataBinder.ResolveRestrictedPrototypes</c>, for EVERY forest of the group before any
    /// pointer is stamped with what it may contain (<see cref="PointerRestrictionIdentity"/>), because a signature's identity
    /// describes its pointer formals by the externalized names of the prototypes THEY name. Null for a name the tables do
    /// not hold, for an unrestricted pointer and for every other item.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "resolved post-build by DataBinder.ResolveRestrictedPrototypes in the copy's OWN scope (the prototype names resolve through the unit that declares the copy), after every clone exists")]
    internal RestrictedPrototype? RestrictedPrototype { get; set; }

    /// <summary>⛔ WHAT A RESTRICTED PROGRAM- OR FUNCTION-POINTER MAY CONTAIN: the identity of its
    /// <see cref="RestrictedPrototype"/>'s signature, set post-build by <c>PrototypeSignatures.StampContentRestrictions</c>
    /// once every forest's <see cref="RestrictedPrototype"/> is resolved. ISO §2023:13.18.60.4 GR25 / GR26 bound such a pointer's
    /// contents by SIGNATURE
    /// ("shall contain only … the address of a program with the same signature as that identified by the specified
    /// program-prototype-name"), so two pointers restricted to two differently NAMED prototypes of one signature hold the
    /// same set of values and a SET between them is valid (§2023:14.9.39.3 SR20 / SR22). It is not the pointer's type: §2023:14.8.2.3.2's
    /// "of the same type" and the clause identity of §2023:9.3.6 3 e) / §2023:14.8.3.3 compare the TO phrase by the prototype it
    /// names (<c>PrototypeSignatures.NamedRestriction</c>).
    /// Read ONLY through <c>PrototypeSignatures.SignatureRestriction</c>. It lives here and not on <see cref="PicInfo"/>
    /// so that the PICTURE profile's record text (the §2023:8.5.3.1 same-type key) does not change with the stamping
    /// state. Null before resolution, for an unrestricted pointer and for every non-pointer item.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "stamped post-build by PrototypeSignatures.StampContentRestrictions from the copy's OWN RestrictedPrototype (resolved in the copy's own scope), after every clone exists")]
    public string? PointerRestrictionIdentity { get; set; }

    /// <summary>GROUP-USAGE (ISO §2023:13.18.29; data-model design D20) — <see cref="Model.GroupUsage.None"/>
    /// for an ordinary (alphanumeric) group (GR3); Bit / National for a declared bit / national group AND for every
    /// group subordinate to one (SR2/SR3 "explicitly or implicitly" — propagated by <c>DescriptionInheritance.UsageInheritanceWalk</c>,
    /// the usage-inheritance walk). Never set on an elementary item.</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "GROUP-USAGE (ISO §2023:13.18.29) — in neither GR-1 exclusion list. ⛔ kb/Work PB522: the clause BOTH hand lists lost, so a TYPE / SAME AS copy of a bit or national group bound as an ordinary alphanumeric group")]
    public GroupUsage GroupUsage { get; set; }

    /// <summary>The §2023:13.18.29.4 GR1b/GR2b AS-IF picture of a bit / national group — "treated as though it were an
    /// elementary data item of usage bit and class and category boolean described with PICTURE 1(m), where m is
    /// the bit length of the group" / "of usage national … PICTURE N(m), where m is the length of the group" —
    /// null for every other item. m is the group's bit extent (the §2023:8.5.1.6.3 walk WITHOUT the trailing filler,
    /// whose NOTE excludes "a record that is entirely a bit group") or its national positions (<see cref="ImageWidth"/>
    /// of a national group counts national POSITIONS — only an enclosing ALPHANUMERIC group doubles them to the
    /// storage characters they occupy). A pure function of the children, exactly as the width members are.</summary>
    public PicInfo? AsIfPic => Renames is { IsAlias: true, From: { } renamed } ? renamed.AsIfPic   // §2023:13.18.45.4 GR1: ALL of data-name-2's attributes
        : GroupUsage switch
    {
        GroupUsage.Bit => new PicInfo(PicCategory.Boolean, Usage.Bit, BitLayout.ExtentBits(this), Digits: 0, Scale: 0, Signed: false),
        GroupUsage.National => new PicInfo(PicCategory.National, Usage.National, ImageWidth, Digits: 0, Scale: 0, Signed: false),
        _ => null,
    };

    /// <summary>⛔ THE ONE READER for an item's OPERAND category (D20): its own PICTURE for an elementary item, the
    /// as-if picture for a bit / national group, null for an alphanumeric group. Every site that decides class,
    /// category, a Table 16 row, LENGTH positions, ref-mod admissibility, comparison class or string-operand-ness
    /// reads THIS — never <see cref="Pic"/> guarded by <see cref="IsGroup"/> — so a GROUP-USAGE group is a boolean /
    /// national operand everywhere at once. The STRUCTURAL predicates (<see cref="IsGroup"/>, <see cref="IsElementary"/>,
    /// <see cref="Children"/>) keep their meaning: the group is still laid out, imaged, initialized and walked as
    /// a group.</summary>
    public PicInfo? OperandPic => Pic ?? AsIfPic;

    /// <summary>A group that OPERATES as an elementary boolean / national item — GR1b/GR2b (a bit / national group);
    /// false for an alphanumeric group and for every elementary item. The MOVE classifier's, the emitter's and the
    /// comparison's "is this a group operation?" test is <c>IsGroup &amp;&amp; !IsAsIfElementary</c>.</summary>
    public bool IsAsIfElementary => Renames is { IsAlias: true, From: { } renamed } ? renamed.IsAsIfElementary   // GR1: the no-THROUGH alias of a bit / national group is one
        : Pic is null && GroupUsage is not GroupUsage.None;

    /// <summary>ONE answer to "is this a group operation?": a group that is NOT a bit / national group acting
    /// as an elementary item (<see cref="IsAsIfElementary"/>) - the receiver or sender of §2023:14.9.25.4 GR4's unconverted group
    /// move, and the formal a BY CONTENT value crosses into as that move (CALL, INVOKE and the binder that routes them).</summary>
    public bool IsPlainGroup => IsGroup && !IsAsIfElementary;

    /// <summary>The DEFERRED adjudication mark of a PICTURE-less <c>USAGE NATIONAL</c>/<c>BIT</c> entry
    /// (ISO §2023:13.18.60.4): whether it is a legal GROUP header (the usage sheds to subordinates, GR1) or an illegal
    /// picture-less elementary item (COBOL0881) is unknowable until the forest is complete —
    /// <c>DataBinder.BindEntry</c> writes it, <c>DescriptionInheritance.UsageInheritanceWalk</c> adjudicates and CLEARS it
    /// (P5.11c; <see cref="Pic"/> stays null meanwhile, never a sentinel shape).</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "the deferred ISO §2023:13.18.60.4 GR1 adjudication of the copied USAGE clause — it travels with the clause it defers")]
    public PicPending Pending { get; set; }

    /// <summary>This entry's OWN SIGN clause (ISO §2023:13.18.52), or <see langword="null"/> when none — captured even on
    /// a group item: a group-level SIGN applies to every subordinate signed numeric DISPLAY item, nearest enclosing
    /// clause winning (GR1–3, applied by the binder's post-build inheritance pass). Settable (not init-only) for
    /// ONE additional writer: the <c>ExpandTypes</c> description copy (a TYPE / SAME AS subject assumes the
    /// template's / data-name-1's description, §2023:13.18.58.4 GR3 / §2023:13.18.49.4 GR1+GR5).</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "SIGN (ISO §2023:13.18.52) — in neither GR-1 exclusion list")]
    public SignSpec? OwnSign { get; set; }

    /// <summary>This entry's OWN USAGE keyword (ISO §2023:13.18.60), or <see langword="null"/> when none — captured even
    /// on a group item: a group-level USAGE applies to every elementary item subordinate to it (GR1; NC107A's
    /// <c>01 U9 USAGE COMPUTATIONAL</c> makes the PICTURE-only U10 binary). Applied by the binder's post-build
    /// <c>InheritUsageClauses</c> pass. Settable for the <c>ExpandTypes</c> description copy (§2023:13.18.58.4 GR3 /
    /// §2023:13.18.49.4 GR1+GR3).</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "USAGE (ISO §2023:13.18.60) — in neither GR-1 exclusion list")]
    public Usage? OwnUsage { get; set; }

    /// <summary>This entry's OWN USAGE clause carried the <c>WITH NO SIGN</c> phrase (ISO §2023:13.18.60.2 —
    /// <c>PACKED-DECIMAL [ WITH NO SIGN ]</c>), or <see langword="false"/> when it did not — captured even on a
    /// group item, for the same reason <see cref="OwnUsage"/> is: the phrase is PART OF the USAGE clause, and
    /// §2023:13.18.60.4 GR1 applies that clause "only to each elementary item in the group".
    /// <para>⛔ THE FIELD EXISTS BECAUSE THE PHRASE CANNOT BE ADJUDICATED AT ENTRY BIND. Read off the entry's own
    /// <c>usageClause</c> and adjudicated THERE, where a group header has no PICTURE, all three arms
    /// fall through and the phrase is dropped WHOLESALE: <c>01 GRP USAGE PACKED-DECIMAL WITH NO SIGN.
    /// 05 EG PIC 9(4).</c> would measure 3 bytes (the SIGNED layout) against 2 for the elementary spelling, and
    /// <c>05 W1 PIC S9(4).</c> under the same header would compile clean where §2023:13.18.40.3 SR31 forbids the 'S'.
    /// Carrying the clause fact here lets the ONE §2023:13.18.60.4 GR1 walk adjudicate BOTH
    /// spellings through one site (<c>DescriptionInheritance.ApplyEffectiveNoSign</c>).</para></summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "the WITH NO SIGN phrase of the USAGE clause (ISO §2023:13.18.60.2) — it travels with the clause it is part of")]
    public bool OwnNoSign { get; set; }

    /// <summary>This entry's <see cref="Pic"/> was SYNTHESIZED FROM ITS USAGE, not analyzed from a PICTURE
    /// character-string — the entry wrote one of the picture-less usages (<see cref="UsageFamilies.IsPictureless"/>
    /// / ISO §2023:13.16.3 SR8), whose representation the usage alone fixes.
    /// <para>⛔ The flag exists because §2023:13.18.60.4 GR1 gives that representation to the ELEMENTARY ITEMS, "not to
    /// the group itself": entry bind cannot yet tell a picture-less elementary item from a group header (the
    /// subordinates are not parsed), so it synthesizes optimistically and <c>UsageInheritancePass</c>
    /// moves the profile DOWN to each picture-less leaf and sheds it from the header once the forest is complete.
    /// Testing for the synthesized shapes by reference identity and by
    /// category/usage patterns would take two hand-written lists that could disagree, so a group-level BINARY-SHORT or FLOAT-LONG
    /// would leave a ZERO-LENGTH leaf (or a group emitted as a scalar <c>float</c>). This flag is the fact itself, so no list
    /// can go stale against it.</para></summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "the provenance of the copied PICTURE (ISO §2023:13.16.3 SR8) — travels with Pic")]
    public bool PicIsUsageSynthesized { get; set; }

    /// <summary>True when <see cref="Pic"/> is the PICTURE clause ISO §2023:13.16.3 SR9 IMPLIES from the entry's VALUE
    /// literal (<c>SynthesizeImpliedPicturesPass</c>) rather than one the source wrote. The provenance
    /// matters to exactly one family of rules: the §2023:13.18.63.3 SR4/SR5/SR10 size sentences bound a VALUE literal
    /// by "the size indicated by an EXPLICIT PICTURE clause", so an implicit picture sets no such bound. It
    /// travels with the PICTURE through a TYPE copy — §2023:13.18.57.4 GR3: "that implicit PICTURE clause becomes part
    /// of the description of the subject of the entry", still implicit — so a TYPE subject's own VALUE over a
    /// VALUE-implied template is screened for its CLASS but not for a size no explicit clause indicated.</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "the provenance of the copied PICTURE (ISO §2023:13.16.3 SR9; §2023:13.18.57.4 GR3 — the implicit PICTURE becomes part of the subject's description) — travels with Pic")]
    public bool PicIsValueImplied { get; set; }

    /// <summary>The PICTURE character-string as WRITTEN (repetition factors already expanded from any integer
    /// constant-name, §2023:13.10.3 SR2), or <see langword="null"/> for an entry with no PICTURE clause. Kept because
    /// a rule about the picture can be violated LATER than entry bind: §2023:13.18.60.4 GR1 gives an elementary item
    /// the usage its group wrote, and the §2023:13.18.60.3 SR3/SR5/SR12/SR20 screen that then applies has to name the
    /// offending picture in its message exactly as the written-clause spelling does. Travels with a TYPE /
    /// SAME AS description copy, like <see cref="Pic"/> itself.</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "the written PICTURE character-string — travels with Pic; the ISO §2023:13.18.60.3 screens name it")]
    public string? PictureText { get; set; }

    /// <summary>The raw VALUE operand text (e.g. <c>"ABC"</c> or <c>-12.5</c>), or <see langword="null"/> if none.
    /// Settable for the <c>ExpandTypes</c> description copy (a subject's OWN VALUE wins, §2023:13.18.57.4 GR3;
    /// otherwise the copied description's VALUE applies, §2023:13.18.49.4 GR1 — VALUE is not in the exclusion list).</summary>
    [DescriptionCopy(DescriptionCopyKind.EntryOnly,
        "VALUE format 1 (ISO §2023:13.18.63) — in neither GR-1 exclusion list; §2023:13.18.57.4 GR3 gives the SUBJECT's own VALUE precedence, hence the ??=; a compiler temporary is stored before it is read, so it takes none (kb/Work PB888)")]
    public string? RawValue { get; set; }

    /// <summary>The Format 2 (table) VALUE phrases (ISO §2023:13.18.63.2, COBOL-2002): each keys a literal list to an
    /// occurrence range via FROM (subscript-1 …) [TO (subscript-2 …)]. Mutually exclusive with <see cref="RawValue"/>
    /// (the grammar's two arms cannot both match). Null unless the entry carries a table VALUE. Resolved to the
    /// per-occurrence emitter map after the forest is built (dimensions / dynamic expected capacity are known then).</summary>
    [DescriptionCopy(DescriptionCopyKind.EntryOnly,
        "VALUE format 2 (ISO §2023:13.18.63.2) — the same clause in its other spelling (kb/Work PB505); its FROM subscripts address an OCCURS a compiler temporary's root never reproduces (kb/Work PB888)")]
    public IReadOnlyList<TableValueSpec>? TableValues { get; set; }

    /// <summary>The RESOLVED Format 2 (table) VALUE — the §2023:13.18.63.4 GR12–GR15 subscript-tuple → literal map plus
    /// the OCCURS chain it is keyed by (§2023:13.18.63.3 SR20's order). Set by the <c>ResolveTableValuesPass</c>
    /// pass, which needs the COMPLETE forest: an entry's dimensions include every OCCURS clause SUPERORDINATE to
    /// it (SR18/SR20), and <see cref="Parent"/> is still null while the entry itself binds. Null when the entry
    /// carries no table VALUE or its clause was rejected.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "resolved post-build by ResolveTableValuesPass, which needs the COMPLETE forest (ISO §2023:13.18.63.3 SR18/SR20 dimensions), in the copy's OWN scope")]
    public TableValuePlan? TableValuePlan { get; set; }

    /// <summary>True for this item OR ANY ITEM IN ITS SUBTREE carrying a resolved <see cref="TableValuePlan"/> —
    /// set by the same pass, on every ancestor of a plan-carrying entry. ⛔ It is the emitters' FAST PATH GUARD,
    /// not a semantic predicate: without a table VALUE below it, an OCCURS entry's occurrences are all identical,
    /// so one element initializer is composed ONCE and repeated (what both lanes always did). With one, each
    /// occurrence is composed against its own subscript tuple.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "the same pass's emitter fast-path guard, set on every ancestor of a plan-carrying entry in the copy's own scope")]
    public bool ContainsTableValue { get; set; }

    /// <summary>§2023:13.18.63.4 GR16's INITIAL CAPACITY for THIS dynamic-capacity table, computed from every Format-2
    /// VALUE clause that applies to it ("If more than one VALUE clause applies, the maximum value thus calculated
    /// becomes the initial capacity" — this property IS that maximum, accumulated by the resolve pass). Null when
    /// no table VALUE applies, in which case §2023:8.5.1.9.1's FROM (minimum) opens the table.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "the same pass's ISO §2023:13.18.63.4 GR16 maximum, computed in the copy's own scope")]
    public int? TableValueInitialCapacity { get; set; }

    /// <summary>⛔ THE ONE READER FOR "what literal initializes this item at this occurrence" — the Format-1
    /// <see cref="RawValue"/>, which is the same for every occurrence (§2023:13.18.63.4 GR9), or the Format-2 literal
    /// keyed to <paramref name="subs"/> (GR12–GR15). It lives HERE because the two emit lanes ask it and may not
    /// answer differently: <c>DataDivision.ValueInitializer.InitializerFor</c> (the C# back end) (the record-struct
    /// fields) and <c>DataDivision.ImageInitializer.ImageInitOf</c> (the C# back end) (the character-image backings).
    /// A GROUP subject's answer is its group-level VALUE either way — §2023:13.18.63.3 SR16 carries SR13 onto format 2,
    /// and §2023:13.18.63.4 GR5 initializes the AREA — so <c>GroupValueSlicer.AreaOf</c> reads this too.</summary>
    public string? ValueAt(Subscripts subs) => TableValuePlan is { } plan ? plan.LiteralAt(subs) : RawValue;

    /// <summary>The entry this entry's VALUE clause (<see cref="RawValue"/> or <see cref="TableValues"/>) was
    /// TRANSPLANTED from, or null when the entry wrote its own or has none — a TYPE template's VALUE assumed by its
    /// reference site (ISO §2023:13.18.57.4 GR1; GR3 gives the subject's OWN VALUE precedence, hence <c>??=</c>), a
    /// SAME AS target's assumed by its subject (§2023:13.18.49.4 GR1), or a cloned template subtree's member VALUE.
    /// Non-null IS "this entry's VALUE is copied".
    ///
    /// <para>⛔ THE PROVENANCE THE SYNTAX-RULE SCREENS NEED. A rule whose subject is "an entry that specifies a
    /// VALUE clause" (§2023:13.18.63.3 SR13/SR14) speaks about the entry the PROGRAMMER WROTE: the template is
    /// screened once where it is declared, and re-screening each composed copy reports the identical source
    /// entry once per reference site. Measured: `01 A VALUE "ABCD". 05 X PIC 9(4) COMP. 01 B SAME AS A.` emitted
    /// COBOL1702 TWICE, both anchored at X's one declaration. Without this fact it is unrecoverable at
    /// screen time — the merge has already happened and the text is indistinguishable.</para>
    ///
    /// <para>⛔ AN ENTRY, NOT A FLAG. "The source already answered for it" is a statement about
    /// one PREDICATE, and only the source can say whether that predicate held there: §2023:13.18.63.3 SR1 ("shall not
    /// be a strongly-typed group item") is false of a TYPEDEF STRONG template's group — a template is not a typed
    /// item (§2023:8.5.3.1) — and becomes true only when a TYPE reference composes it. A flag could only suppress the
    /// screen for every copy; the source lets the screen suppress exactly the copies whose source was already in
    /// violation (<c>CheckGroupValueDeclarationsPass</c>).</para></summary>
    [DescriptionCopy(DescriptionCopyKind.CopyWritten,
        "the copy itself WRITES it — the ISO §2023:13.18.63.3 SR13/SR14 screens' subject is the entry that WROTE the VALUE, never a composed copy")]
    public DataItem? ValueCopiedFrom { get; set; }

    /// <summary>True when this entry carries a TYPEDEF clause — it is a TYPE DECLARATION (a named template; ISO
    /// §2023:13.18.58, data-model D17), allocating NO storage. Declared through <c>TypeNames.DeclareType</c> into <c>ForestSlice.TypeDeclarations</c>, kept OFF
    /// <c>Roots</c>/<c>ByName</c>; its subordinate names are not globally referenceable (GR1).</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "ISO §2023:13.18.57.4 GR1 excludes the TYPEDEF clause by name, and §2023:13.18.58.3 SR1 confines it to level 1 so no subordinate carries it")]
    public bool IsTypedef { get; init; }

    /// <summary>True when the TYPEDEF carries STRONG (ISO §2023:13.18.58.2) — the declared type is strongly typed, so its
    /// referencing items may interoperate only with the same type (the compile-time §2023:8.5.3.3 checks).</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "the STRONG phrase OF the TYPEDEF clause (ISO §2023:13.18.58.2) — excluded with it; a subject's carried strength is StrongType")]
    public bool TypedefStrong { get; init; }

    /// <summary>⛔ THE ONE ANSWER TO "is data defined using this TYPE DECLARATION strongly typed?".
    /// A declaration's own STRONG phrase, or — for a declaration whose own description is a TYPE clause
    /// (<c>01 S2 TYPEDEF TYPE S.</c>) — the strength that clause composed into it (<see cref="StrongType"/>, set
    /// when the declaration is completed): ISO §2023:13.18.57.4 GR1 makes a TYPE clause's effect "as though the data
    /// description identified by type-name-1 had been coded in place", so data typed through S2 is described with
    /// <c>TYPE S</c>, and §2023:8.5.3.1 makes an item "described with a TYPE clause that references a type declaration
    /// specifying the STRONG phrase" strongly typed. False for an entry that is not a type declaration.</summary>
    public bool DeclaresStrongType => IsTypedef && (TypedefStrong || StrongType);

    /// <summary>"Subordinate to a TYPE DECLARATION that includes the STRONG phrase" — §2023:13.18.60.3 SR14's second arm, and
    /// §2023:13.16.3 SR24g)'s second arm, which are the same words and so are ONE predicate.
    /// ⛔ The test is the DECLARATION-side <see cref="DeclaresStrongType"/> of an enclosing TYPEDEF template root, NOT the
    /// post-expansion <see cref="StrongType"/>: both rules say "subordinate to a type declaration that includes the STRONG
    /// phrase", and screening the TEMPLATE — which <c>DataBinder.ConformanceForest</c> visits once and whose clones it
    /// prunes — is what makes this a once-per-source verdict anchored at the entry the programmer wrote. Reading the
    /// post-expansion flag instead would let a WEAK typedef's pointer member escape at the template and then fire once per
    /// TYPE reference site: wrong site, wrong count, and a diagnostic naming a line that is not the defect.</summary>
    public bool IsUnderStrongTypeDeclaration
    {
        get
        {
            for (var p = Parent; p is not null; p = p.Parent)
                if (p.DeclaresStrongType) return true;
            return false;
        }
    }

    /// <summary>True once any TYPE clause in the source unit — on a storage item or on a member of another type
    /// declaration — references this TYPE DECLARATION: the antecedent of ISO §2023:8.4.2.2.1 SR4's exemption ("Any
    /// other definition of the name is subordinate to a type declaration entry for which the type-name is not
    /// referenced in any TYPE clause in the source unit"). Written by <c>ExpandTypesPass.Run</c>
    /// of the element that declares it, from its own TYPE clauses and those of the programs it contains.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a fact about the type DECLARATION's references, never a clause of the entry")]
    public bool ReferencedByTypeClause { get; set; }

    /// <summary>The entry a TYPE / SAME AS copy reproduced this subordinate from (<c>TypeExpansion.CloneItem</c>, and
    /// <c>TypeExpansion.CloneRenamesOnto</c> for a level-66 entry of the type), or null for a written entry. Followed to its end it names the WRITTEN definition the copy stands for — the
    /// identity ISO §2023:8.4.2.2.1 SR4 asks about ("any other definition of the name"), so a reference to the one
    /// copy of a type member is not made ambiguous by the member's own declaration.</summary>
    [DescriptionCopy(DescriptionCopyKind.None, "the copy's provenance — identity, written by CloneItem itself")]
    public DataItem? ClonedFrom { get; set; }

    /// <summary>The WRITTEN entry this item stands for: <see cref="ClonedFrom"/> followed to its end, or the item itself
    /// when it is no copy. Two TYPE / SAME AS expansions of one written entry share it — one definition reproduced
    /// twice, never two definitions (ISO §2023:8.4.2.2.1 SR4).</summary>
    public DataItem WrittenDefinition
    {
        get
        {
            var item = this;
            while (item.ClonedFrom is { } from) item = from;
            return item;
        }
    }

    /// <summary>The entry the PROGRAMMER WROTE that put this item where it is: the item itself when it is no copy,
    /// else the nearest enclosing entry that is no copy — the subject of the TYPE or SAME AS clause whose expansion
    /// (<c>TypeExpansion.CloneItem</c>) produced this subordinate (ISO §2023:13.18.57.4 GR1 and §2023:13.18.49.4 GR1: the clause's
    /// effect is "as though" the description "had been coded in place"). A copy's own <see cref="DeclaredAt"/> is its
    /// template member's, so a fault of PLACEMENT (the section it lands in, the entries that follow it, the record it
    /// joins) born at the reference is positioned at this entry, where the user can edit it, and not at the type
    /// declaration, which is legal on its own.</summary>
    public DataItem ReferenceSite
    {
        get
        {
            var item = this;
            while (item.ClonedFrom is not null && item.Parent is { } parent) item = parent;
            return item;
        }
    }

    /// <summary>True when this item is a member a TYPE or SAME AS clause copied in under <paramref name="site"/> (the
    /// entry that wrote the clause, <see cref="ReferenceSite"/>). A fact about such a member that involves ONLY members of
    /// that one copy is a fact of the copied DECLARATION, which reports it where it is written, so the reference must not
    /// report it a second time at a legal entry. A fact that involves the site itself or anything outside
    /// the copy is a fact of the PLACEMENT, and the site reports it.</summary>
    public bool IsCopiedUnder(DataItem site) => !ReferenceEquals(this, site) && ReferenceEquals(ReferenceSite, site);

    /// <summary>The clause that tells the user which entry to edit when a diagnostic's subject is a member the entry
    /// copied in: empty for an entry the programmer wrote, else the TYPE or SAME AS subject the
    /// diagnostic is positioned at (<see cref="ReferenceSite"/>).</summary>
    public string ViaReference =>
        ReferenceSite is var site && !ReferenceEquals(site, this)
            ? $" — part of the description '{site.DisplayName}' copies in through its TYPE or SAME AS clause"
            : "";

    /// <summary>True when this TYPEDEF entry also carries the EXTERNAL clause, written or brought in by its own TYPE clause, which
    /// codes the referenced declaration "in place" (§2023:13.18.57.4 GR1) (ISO §2023:13.18.22.3 SR1 — a level-1
    /// type declaration may be external; §2023:13.18.58.3 SR3). The type declaration itself has no storage
    /// (§2023:13.18.58.4 GR2); the effect is on its REFERENCES: any record description containing that type is itself
    /// EXTERNAL (§2023:13.18.22.4 GR3) and must be level-1 (GR2) — <c>ExpandType</c> marks the subject
    /// <see cref="ExternalFromType"/>, and <c>CallBindExternalAndGlobal</c> re-bases it onto the run-unit
    /// <c>ExternalStore</c> cell like any explicitly-EXTERNAL record.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a fact of the type DECLARATION's own entry; TypeExpansion writes its effect on a referencing subject (ISO §2023:13.18.22.4 GR3): ExternalFromType on a record, this flag on a type declaration")]
    public bool IsExternalTypedef { get; internal set; }

    /// <summary>True when THIS entry carries an EXTERNAL clause (ISO §2023:13.18.22) that the clause-placement screen
    /// ADMITTED (<c>DataBinder.ScreenClausePlacement</c> — §2023:13.16.3 SR5/SR7, §2023:13.18.22.3 SR1). ⛔ It is the ONE
    /// input of the run-unit re-basing (<c>CallBindExternalAndGlobal</c> reads it, never the parse tree, whose scan would re-base an EXTERNAL REDEFINES entry's anchor onto the external cell), and it
    /// also backs the §2023:13.18.22.3 SR5 strong-external pairing check and the double-registration guard for
    /// <see cref="ExternalFromType"/>. A refused clause leaves it false, so an already-reported entry binds as
    /// ordinary storage.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "ISO §2023:13.18.49.4 GR1 excludes EXTERNAL by name; for a TYPE subject the carrier is §2023:13.18.22.4 GR3 (ExternalFromType), because the effect is on the RECORD rather than a copied clause")]
    public bool HasExternalClause { get; init; }

    /// <summary>True when THIS entry carries a GLOBAL clause (ISO §2023:13.18.27) that the clause-placement screen
    /// ADMITTED (§2023:13.16.3 SR6/SR7, §2023:13.18.27.3 SR1b) — level 1, data-name format, in the file, working-storage,
    /// local-storage or linkage section). The ONE input of the global-name registration
    /// (<c>CallBindExternalAndGlobal</c> → <c>LinkageBinder.GlobalRoots</c>) — not a parse-tree scan, which
    /// skips a misplaced clause with a <c>continue</c> and never reads the FILE SECTION at all.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "ISO §2023:13.18.49.4 GR1 and §2023:13.18.57.4 GR1 both exclude GLOBAL by name — a SAME AS / TYPE subject never inherits it")]
    public bool HasGlobalClause { get; init; }

    /// <summary>The value of the EXTERNAL clause's <c>AS literal-1</c>, when the entry writes one; null when it
    /// does not. ISO §2023:13.18.22.4 GR5: <i>"Literal-1, if specified, is the name of the file
    /// connector or record that is externalized to the operating environment. If literal-1 is not specified,
    /// the externalized name of the file connector or record is the name specified in the file description
    /// entry or the data-name format of the entry-name clause, respectively."</i> So this field IS the rule's
    /// first sentence and the null case IS its second — the default is applied by the ONE reading of GR5,
    /// <see cref="ExternalClauseName.Of"/>, which the file description entry asks too. The literal
    /// is NOT case-folded: a COBOL word is case-insensitive and is uppercased for the key, but a literal is
    /// its own character-string and §2023:8.3.2.2 2) leaves the operating-environment mapping to the implementor,
    /// which this compiler defines as the literal verbatim.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a fact of THIS entry's own EXTERNAL clause (ISO §2023:13.18.22.4 GR5), exactly as HasExternalClause is")]
    public string? ExternalizedAs { get; init; }

    /// <summary>True when this record became EXTERNAL by referencing an EXTERNAL type declaration
    /// (ISO §2023:13.18.22.4 GR3 — "the record descriptions in which it is specified are also external"). Set by
    /// <c>ExpandType</c>; consumed by <c>CallBindExternalAndGlobal</c> (which cannot see it in the parse tree —
    /// the record's own entry carries no EXTERNAL clause).</summary>
    [DescriptionCopy(DescriptionCopyKind.CopyWritten,
        "ExpandType / ExpandSameAs write it under ISO §2023:13.18.22.4 GR3 with the GR2 level-1 check — a derived effect, never a verbatim copy")]
    public bool ExternalFromType { get; set; }

    /// <summary>Whether this entry is described with an EXTERNAL clause, its own or the one its type declaration brings
    /// (§2023:13.18.22.4 GR3: such records "are also external and subject to the same rules"): the reading of every rule that speaks
    /// of an entry's EXTERNAL clause. The record of an EXTERNAL file has the attribute and no clause
    /// (<see cref="HasExternalAttribute"/>).</summary>
    public bool IsDescribedExternal => HasExternalClause || ExternalFromType;

    /// <summary>The file description entry this RECORD is a record description entry of (an FD's or an SD's), or null for a
    /// record of any other section and for every subordinate item. Set by <see cref="FileModel.AddRecord"/>, the one place a
    /// record joins a file, so the record answers the FD half of the external and global attributes itself
    /// (<see cref="HasExternalAttribute"/>, <see cref="IsGlobalName"/>) and no reader scans the files for it.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a fact of the record's PLACEMENT under a file description entry (ISO §2023:13.18.22.4 GR4b, §2023:13.18.27.4 GR1), never of a described entry a TYPE or SAME AS clause copies")]
    public FileModel? RecordOfFile { get; internal set; }

    /// <summary>Whether this item belongs to a FILE SECTION record (its root is an FD's or an SD's record description entry):
    /// the placement test of §2023:13.18.49.3 SR6, §2023:13.18.57.3 SR8 and §2023:13.18.60.3 SR15, and the section fact
    /// §2023:13.4.4 GR1 keys the initial state on. It is the one section fact, <see cref="Section"/> (the
    /// root's, so a subordinate answers its record's), which the I-O-CONTROL placement rules read too, never a second
    /// answer off <see cref="RecordOfFile"/>: a record of a repeated file description entry is in the file section though
    /// it joins no file.</summary>
    public bool IsInFileSectionRecord => Section is EntrySection.File;

    /// <summary>⛔ THE ONE TEST OF THE EXTERNAL ATTRIBUTE: whether the record this item belongs to is an
    /// external data item. ISO §2023:8.6.3: a working-storage record "is given the external attribute by the presence of the
    /// EXTERNAL clause in its data description entry", a record that references an external type is external too
    /// (§2023:13.18.22.4 GR3, <see cref="ExternalFromType"/>), and the records of an <c>FD … IS EXTERNAL</c> file are external
    /// though they write no clause (§2023:13.18.22.4 GR4b: "the data contained in all record description entries" is
    /// external). Every item subordinate to an external record attains the attribute too.</summary>
    public bool HasExternalAttribute =>
        Root is var root && (root.IsDescribedExternal || root.RecordOfFile is { IsExternal: true });

    /// <summary>⛔ THE ONE TEST OF A GLOBAL NAME: whether the record this item belongs to, and so this item, is a
    /// global name. ISO §2023:8.4.6.2.2: "A constant-name, file-name, record-name, report-name, screen-name, or type-name
    /// described with a GLOBAL clause is a global name. All data-names and screen-names subordinate to a global name are
    /// global names" — the record's own GLOBAL clause, or its file description's (§2023:13.18.27.4 GR1).</summary>
    public bool IsGlobalName => Root is var root && (root.HasGlobalClause || root.RecordOfFile is { IsGlobal: true });

    /// <summary>The externalized name of this EXTERNAL record, ISO §2023:13.18.22.4 GR5's two sentences: literal-1 verbatim when
    /// the entry's EXTERNAL clause writes <c>AS literal-1</c>, else the record's own data-name (case-folded, a COBOL word). The
    /// one spelling of the rule, read by the cell keying (<c>LinkageBinder</c>) and by
    /// <see cref="ExternalItemIdentity(IReadOnlyList{int})"/>, so the record two programs share is the record both ask about.</summary>
    public string ExternalizedRecordName() => ExternalClauseName.Of(ExternalizedAs, CobolName!);

    /// <summary>The name of the run-unit storage this EXTERNAL record lies in: for a record of an <c>FD … IS EXTERNAL</c> file the
    /// file's record-area cell (<see cref="FileModel.ExternalAreaName"/>), which every describer of the file shares whatever it
    /// names its records (§2023:13.18.22.4 GR4b, and GR5 externalizes the FILE name); otherwise the record's own externalized
    /// name (<see cref="ExternalizedRecordName"/>). Read by <see cref="ExternalItemIdentity(IReadOnlyList{int})"/>, so an item of
    /// an external file's record is the same corresponding external data item (§2023:14.8.4.2) in every program describing the
    /// file.</summary>
    public string ExternalStorageName() => RecordOfFile?.ExternalAreaName(this) ?? ExternalizedRecordName();

    /// <summary>The "corresponding external data item" identity of this item (ISO §2023:14.8.4.2: the file status, linage and
    /// relative key data items "shall refer to the same corresponding storage in each runtime element"; §1985:VIII.2.4.4 GR8's
    /// "that same external data item"): the external storage it lies in (<see cref="ExternalStorageName"/>), and
    /// the storage it occupies in that record, its character offset (<see cref="RecordLayout.OffsetOf(DataItem, IReadOnlyList{int})"/>,
    /// the offset the RECORD KEY identity <c>FileEntryIdentity.KeyEntry</c> carries) and its width; null when the item is NOT an
    /// external data item (<see cref="HasExternalAttribute"/>: an item of an <c>FD … IS EXTERNAL</c> file's record IS one,
    /// §2023:13.18.22.4 GR4b). Two file-referencing items are the SAME corresponding external item iff their identities are equal,
    /// so a same-named item at other character positions of the record is another item (an external record is
    /// storage the run unit's programs share, and two programs that take the relative record number from different characters
    /// must not share a file connector undetected), and a differently named item at the same positions is the same item.
    /// <para>⛔ THE NAMES OF THE GROUPS BETWEEN THE RECORD AND THE ITEM ARE NO PART OF IT. Each program describes
    /// the subordinate entries of an external record its own way, so long as the record-name and the size agree
    /// (§1985:X.4.5.4 GR2; §2023:13.18.22.4 GR1 speaks only of a runtime element "that describes the same record as external"), so a group named GA in one program and GB in
    /// another is no difference in the item: while the whole dotted name path was the identity, <c>EXT-KEYS.GA.REL-KEY</c> and
    /// <c>EXT-KEYS.GB.REL-KEY</c> at the same characters were refused COBOL1575. NO NAME BELOW THE RECORD IS PART OF IT EITHER: the rule speaks of "that same external data item"
    /// (§1985:VIII.2.4.4 GR8) and "References to an external object from different programs using separate descriptions of the
    /// object are always to the same object" (§1985:II.6.2.2.2), so the item is the storage (record, offset, width), and a program that
    /// names the same characters <c>RRN</c>, or reaches them through a REDEFINES of the record, names the same item. The usage and
    /// class are no part of it: the descriptions may differ (§1985:X.4.5.4 GR2), and the width alone says the storage is the same.</para>
    /// Read by the external file connector rules (<c>ExternalFileConnectorRules</c>), the entry identity
    /// (<c>FileEntryIdentity</c>) and the emitted external descriptor (<c>OoEmitter</c>), so the compile-time and
    /// the run-time agreement ask one identity. It is a VALUE whose parts stay apart (<see cref="ExternalDataItemIdentity"/>): an <c>AS literal-1</c> record name may hold any character, so no joined string is one.</summary>
    public ExternalDataItemIdentity? ExternalItemIdentity() => ExternalItemIdentity([]);

    /// <summary>⛔ THE EXTERNAL RECORD WHOSE STORAGE THIS ITEM OCCUPIES: this item's own record when that record has the
    /// external attribute (<see cref="HasExternalAttribute"/>), else, for a record described by a written REDEFINES of an external
    /// record, the external record at the end of the REDEFINES chain; null when the storage is not external. A program may describe
    /// the complete external record again by a REDEFINES (§1985:X.4.5.4 GR2), and "a data item … is external if the storage associated
    /// with that object is associated with the run unit" (§1985:X.1.3.4), so an item of the redefining record is an external data item
    /// of the storage it shares (§1985:VIII.2.4.4 GR8; §2023:14.8.4.2 "the same corresponding storage"). The redefining record gains no
    /// external attribute of its own (§2023:13.16.3 SR5 refuses the EXTERNAL clause beside REDEFINES), so only the identity asks this.</summary>
    private DataItem? ExternalStorageRecord
    {
        get
        {
            var record = Root;
            for (var hops = 0; hops < 64; hops++)
            {
                if (record.HasExternalAttribute) return record;
                if (record.RedefinesKind is not RedefinitionKind.Clause || record.RedefinesTarget is not { } target) return null;
                record = target.Root;
            }
            return null;   // a REDEFINES cycle is refused elsewhere; never loop on one
        }
    }

    /// <summary>The identity of ONE OCCURRENCE of this item, for a COBOL-2002 clause operand written with integer-literal
    /// subscripts (<c>RELATIVE KEY IS RK(2)</c>, §2002:5.1.3): the record and that occurrence's storage (the
    /// offset the subscripts select, so two occurrences of one external table are two items; no occurrence is a part of its own). No subscripts
    /// is the item's own identity (<see cref="ExternalItemIdentity()"/>).</summary>
    public ExternalDataItemIdentity? ExternalItemIdentity(IReadOnlyList<int> occurrence)
    {
        var storage = ExternalStorageRecord;
        if (storage is null) return null;   // not an external data item
        return new ExternalDataItemIdentity(storage.ExternalStorageName(),
            RecordLayout.OffsetOf(this, occurrence), ByteWidth);
    }

    /// <summary>The identity of this item at the occurrence a clause operand names (<see cref="ClauseOccurrence"/>): the literal
    /// occurrence's, as <see cref="ExternalItemIdentity(IReadOnlyList{int})"/> gives it; for an occurrence a subscript selects at run
    /// time, the external storage and width with no offset, since the character positions are known only when an input-output statement
    /// evaluates the subscript. Null when the item is not an external data item.</summary>
    public ExternalDataItemIdentity? ExternalItemIdentity(ClauseOccurrence occurrence) =>
        occurrence.Constants is { } constants ? ExternalItemIdentity(constants)
        : ExternalStorageRecord is { } storage ? new ExternalDataItemIdentity(storage.ExternalStorageName(), null, ByteWidth) : null;

    /// <summary>True when this level-01 entry carries a CONSTANT RECORD clause (ISO §2023:13.18.15) — a STRUCTURED
    /// CONSTANT: its content is that of an INITIALIZE … WITH FILLER ALL TO VALUE THEN TO DEFAULT (§2023:13.18.15.4 GR1),
    /// which is NOT the ordinary initial state — a VALUE-less numeric-edited item holds its edited zero, no OPTIONS
    /// INITIALIZE background reaches it and a group-level VALUE sends nothing (§2023:14.9.20.4 GR5c, GR6) — so the
    /// emitters seed a constant record by <c>SeedRecipe.Initialize</c> (<c>ValueInitializer.RecipeFor</c>), and neither it nor any subordinate may be a receiving operand
    /// (§2023:13.18.15.3 SR2 → COBOL1548 at the receiving chokepoints; <see cref="IsWithinConstantRecord"/>
    /// walks ancestors). Set only on the root; subordinates are covered by the ancestor walk.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "ISO §2023:13.18.49.4 GR1 excludes CONSTANT RECORD by name (§2023:13.18.49.3 SR10 also forbids it on data-name-1), and §2023:13.18.15.3 SR1 confines it to level 1 so no subordinate carries it")]
    public bool IsConstantRecord { get; init; }

    /// <summary>Whether this item is, or is subordinate to, a CONSTANT RECORD (ISO §2023:13.18.15.3 SR2 — "neither the data
    /// item described by the subject of the entry nor any data item subordinate to [it] shall be specified as a receiving
    /// data item"). The flag lives on the level-01 root (<see cref="IsConstantRecord"/>); this walk covers the subtree.</summary>
    public bool IsWithinConstantRecord
    {
        get
        {
            for (DataItem? n = this; n is not null; n = n.Parent)
                if (n.IsConstantRecord) return true;
            return false;
        }
    }

    /// <summary>The type-name of a <c>TYPE IS type-name</c> reference (ISO §2023:13.18.57), or null. The referencing entry
    /// is CLONED from that type declaration's subtree by the post-build <c>ExpandTypesPass</c> pass (D17), which
    /// clears this once expanded.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a reference is expanded in its OWN declaration before anything copies it (TypeExpansion.ExpandTemplate / ExpandSameAs complete the source first, kb/Work PB1302), so no copy carries a pending one")]
    public string? TypeRefName { get; set; }

    /// <summary>The type-name the entry's OWN TYPE clause wrote (ISO §2023:13.18.57), or null — the source fact, which
    /// expansion never clears (<see cref="TypeRefName"/> is the pending-expansion mark it clears). §2023:8.4.2.2.1 SR4's
    /// "type declaration … not referenced in any TYPE clause" asks it, so the answer does not depend on whether a
    /// constant's length phrase expanded the entry ahead of the pipeline (<c>DescriptionDemand.CompleteDescriptionAhead</c>).</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a fact about the entry the programmer wrote — a copy writes no TYPE clause of its own, and the carried type identity is TypeName")]
    public string? WrittenTypeName { get; init; }

    /// <summary>The <c>SAME AS data-name-1</c> operand as written, its OF/IN qualifiers innermost first (ISO §2023:13.18.49), or
    /// null. Structurally the TYPE reference with a DATA-NAME source: <c>TypeExpansion.ExpandSameAs</c> (inside the ONE
    /// <c>ExpandTypes</c> pass) has the symbol table resolve the target entry (<c>SymbolTable.IdentifyEntryClauseOperand</c>,
    /// docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, remainder slice 3") and clones its description in via the
    /// SAME <c>CloneItem</c> machinery (GR1/GR2), then clears this.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a reference is expanded in its OWN declaration before anything copies it (TypeExpansion.ExpandTemplate / ExpandSameAs complete the source first, kb/Work PB1302), so no copy carries a pending one")]
    public WrittenDataName? SameAs { get; set; }

    /// <summary>After <c>ExpandTypes</c>: the type-name this item (or its containing subtree root) was cloned from —
    /// backs the §2023:8.5.3.3 STRONG same-type check. Null for a non-typed item.</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "the carried type identity the ISO §2023:8.5.3 same-type test reads — a subject declared with TYPE keeps it through a further copy")]
    public string? TypeName { get; set; }

    /// <summary>After <c>ExpandTypes</c>: the type declaration <see cref="TypeName"/> names, as the binder's ONE type-name
    /// lookup resolved it where the TYPE clause was written (<c>TypeNames.TypeDeclarationOf</c>: a method's own declaration
    /// first, ISO §2023:11.7.4 GR5; a containing program's GLOBAL one, §2023:13.18.58.4 GR3). A consumer that needs the declaration
    /// itself — the repository record's "type declarations required for the description of parameters and returning items"
    /// (ISO §2023:8.13; <c>RepositoryCodec</c>) — reads this resolution, never a second lookup by name in a scope it may not
    /// have (a prototype's formal, described by the unit whose pointer names it). Null exactly when
    /// <see cref="TypeName"/> is.</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "the declaration TypeName names, which travels with it — a subject declared with TYPE keeps both through a further copy")]
    public DataItem? TypeDeclaration { get; set; }

    /// <summary>After <c>ExpandTypes</c>: true when this item is the subject of a TYPE clause referencing a STRONG
    /// type declaration (an item is strongly typed if it or any ancestor has this set). Drives the §2023:8.8.4 gates.</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "the same carried identity's strength; ISO §2023:13.18.57.3 SR6 re-checks placement at the new site")]
    public bool StrongType { get; set; }

    // The strong-typing overlay (StrongRoot / IsStrongGroup / IsStronglyTyped / TypeAnchor / SameType /
    // EquivalentTypeDeclarations) lives in Model/StrongTypeModel.cs (P5.11b, DESIGN-data-model §2.4) — DataItem keeps
    // only the stored facts (StrongType, TypeName) that ExpandTypes writes.

    /// <summary>The ALLOCATED occurrence count — the table's physical capacity — or <see langword="null"/> if the
    /// item is not a table. For a fixed (Format 1) table this is the OCCURS count; for an occurs-depending (Format 2)
    /// table it is the MAXIMUM, integer-2 (ISO §2023:8.5.1.8 — "the physical capacity is fixed at compile time; the
    /// logical capacity may vary"). The variable current count lives in <see cref="OccursSpec"/>. A data description
    /// entry's table gets it once its item exists (<see cref="DataBinder.BindTableBounds"/>).</summary>
    [DescriptionCopy(DescriptionCopyKind.MemberOnly,
        "ISO §2023:13.18.49.3 SR5 forbids OCCURS on data-name-1 and §2023:13.16.3 SR12/SR14 make a SUBJECT's own OCCURS the array-of-description form; a cloned SUBORDINATE's OCCURS is part of the type (§2023:13.18.58.4 GR1)")]
    public int? Occurs { get => _occurs; init => _occurs = value; }
    private int? _occurs;

    /// <summary>The structured OCCURS DEPENDING ON / KEY description (ISO §2023:13.18.38 Format 2 + GR3), or
    /// <see langword="null"/> for a non-table or a plain keyless fixed table (which <see cref="Occurs"/> alone
    /// describes). Carries the integer-1..integer-2 bounds, the resolved DEPENDING ON data-name-1, and the
    /// ASCENDING/DESCENDING KEY data-names.</summary>
    [DescriptionCopy(DescriptionCopyKind.MemberOnly,
        "the same clause's structured form — CLONED, never shared: Depending / CapacityRegister resolve per-clone")]
    public OccursSpec? OccursSpec { get => _occursSpec; init => _occursSpec = value; }
    private OccursSpec? _occursSpec;

    /// <summary>The dynamic-capacity table whose CAPACITY register this item is (§2023:13.18.38.3 SR30), or <see langword="null"/> for
    /// every item a data description entry describes. A register has no storage: its place is a view over the table
    /// (<see cref="CapacityRegisterPlace"/>).</summary>
    [DescriptionCopy(DescriptionCopyKind.None, "a register is minted per placed table, never copied")]
    public DataItem? CapacityOf { get; init; }

    /// <summary>True while this item's OCCURS clause is written but its bounds are not yet evaluated: the item of a
    /// data description entry exists, linked into its record, BEFORE its table bounds are, because a bound may be a
    /// constant-name whose LENGTH OF operand is subordinate to this very entry (ISO §2023:13.10.3 SR4 —
    /// "The length of data-name-1 or data-name-2 shall not be dependent, directly or indirectly, upon the value of
    /// constant-name-1" — is not violated, since an element's length does not depend on the occurrence count). The
    /// operand bound ahead then sees this item as the table it is (<see cref="IsTable"/>), so its subscripts are
    /// screened against the real dimensions. Only the binder sets it, and <see cref="DataBinder.BindTableBounds"/> clears it, so
    /// it is false on every item after binding.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "binder-transient: false once the entry's bounds are bound, before any copy is made")]
    public bool TableBoundsPending { get; private set; }

    /// <summary>The OCCURS clause of this item's own entry, written but not yet evaluated (<see cref="TableBoundsPending"/>).</summary>
    public void DeferTableBounds() => TableBoundsPending = true;

    /// <summary>The bounds of the table <see cref="DeferTableBounds"/> left pending, evaluated: the allocated count and
    /// the structured description together. Every other item gets both from its initializer.</summary>
    public void BindTableBounds(int? occurs, OccursSpec? spec)
    {
        _occurs = occurs;
        _occursSpec = spec;
        TableBoundsPending = false;
    }

    /// <summary>True for a Format-4 DYNAMIC-capacity table (ISO §2023:13.18.38, data-model D9): capacity varies at run
    /// time; storage is the out-of-line <c>CobolDynTable&lt;T&gt;</c>, and <see cref="Occurs"/> (the fixed physical
    /// capacity) is null.</summary>
    public bool IsDynamicTable => OccursSpec is { IsDynamic: true };

    /// <summary>True for ANY table — fixed (<see cref="Occurs"/>) OR dynamic (D9). Use at table-RECOGNITION sites
    /// (subscript arity, SEARCH detection); keep <c>Occurs is not null</c> at fixed-capacity-ARITHMETIC sites
    /// (static image width, fixed-array init) where a dynamic table must NOT be treated as a fixed run.</summary>
    public bool IsTable => Occurs is not null || IsDynamicTable || TableBoundsPending;

    /// <summary>⛔ §2023:8.4.2.3.3 SR2'S ADMISSION TEST, AND NOT <see cref="IsTable"/>. SR2: "If a
    /// subscript is specified, the data description entry describing qualified-data-name-1 or the conditional
    /// variable associated with qualified-condition-name-1 shall contain an OCCURS clause <b>or shall be
    /// subordinate to a data description entry that contains an OCCURS clause</b>." <see cref="IsTable"/> answers
    /// the FIRST half only — "does THIS entry carry an OCCURS clause" — so it is the right question at a
    /// table-RECOGNITION site (is this the table SEARCH iterates) and the wrong one at every
    /// REFERENCE-SHAPE site, where the subject is a reference to a table ELEMENT and every level of the
    /// element's hierarchy counts.
    /// <para>The half that was missing had a measurable cost: the subscript splitter's (now <c>WrittenListReader.SegmentsOf</c>)
    /// declaration-informed <c>'('</c> rule asked <c>IsTable</c>, so <c>X</c> — <c>PIC 9</c> under
    /// <c>02 G2 OCCURS 3</c> — answered "cannot be subscripted", its own <c>'('</c> opened a NEW subscript, and
    /// <c>Y (X(1))</c> was read as TWO subscripts on a one-dimensional reference. §2023:8.4.2.3.2's <c>subscript</c>
    /// diagram admits <c>arithmetic-expression-1</c>, §2023:8.8.1.1 admits "an identifier referencing a numeric data
    /// item" as one, and §2023:8.4.3.1.2 Format 2 makes that identifier a qualified-data-name-WITH-SUBSCRIPTS — so
    /// the shape is legal, and it was rejected on the receiving side (COBOL0899) and aborted at run time on
    /// the sending side.</para></summary>
    public bool IsTableElement => SubscriptArity > 0;

    /// <summary>§2023:8.4.2.3.3 SR3's COUNT — "when a reference is made to a table element, the number of subscripts
    /// shall equal the number of OCCURS clauses in the description of the table element being referenced". THE
    /// one arity answer: every site that compares a written subscript list's length to the item's dimensions
    /// reads this rather than re-walking the ancestor chain. Counts ANY table level, fixed or dynamic
    /// (<see cref="IsTable"/>) — a dynamic-capacity table IS a dimension though its <see cref="Occurs"/> is
    /// null (D9).
    /// <para>⚠ Deliberately a COUNT and not <see cref="SubscriptLevels"/>: the arity comparison is on the
    /// reference-resolution hot path and allocates nothing. Callers that need the levels THEMSELVES — the
    /// §2023:8.4.2.3.3 SR3 "order of successively less inclusive dimensions" half — take the list instead.</para></summary>
    public int SubscriptArity
    {
        get
        {
            int n = 0;
            for (DataItem? x = this; x is not null; x = x.Parent) if (x.IsTable) n++;
            return n;
        }
    }

    /// <summary>§2023:8.4.2.3.3 SR3's ORDER — the table levels in this item's description, OUTERMOST FIRST: "the
    /// subscripts are written in the order of successively less inclusive dimensions of the table", so element
    /// <i>k</i> of this list is the level the <i>k</i>-th written subscript selects. The list form of
    /// <see cref="SubscriptArity"/>: the same walk over the same predicate, so
    /// <c>SubscriptLevels().Count == SubscriptArity</c> holds by construction — and it keeps holding because
    /// <c>SubscriptAdmissionDriftTests.TheSr3ArityWalk_IsWrittenExactlyOnce</c> fails if the walk is written
    /// anywhere but this file.</summary>
    public List<DataItem> SubscriptLevels()
    {
        var levels = new List<DataItem>();
        for (DataItem? x = this; x is not null; x = x.Parent) if (x.IsTable) levels.Add(x);
        levels.Reverse();   // outermost first — the order a subscript list is written in
        return levels;
    }

    /// <summary>The INDEXED BY index-names declared on this item's OCCURS clause (empty if none).</summary>
    [DescriptionCopy(DescriptionCopyKind.MemberOnly,
        "the INDEXED BY phrase of that OCCURS clause (ISO §2023:13.18.38), riding it")]
    public List<string> IndexNames { get; } = [];

    /// <summary>Each <see cref="IndexNames"/> name as the declaring token wrote it, in the same order, which a listing prints; shorter
    /// than <see cref="IndexNames"/> (or empty) where no token wrote the name, and then the name stands.</summary>
    [DescriptionCopy(DescriptionCopyKind.MemberOnly,
        "rides the INDEXED BY phrase beside IndexNames")]
    public List<string> IndexNamesWritten { get; } = [];

    /// <summary>The index-name DECLARATIONS this item's INDEXED BY phrase makes — one per <see cref="IndexNames"/>
    /// entry, each with its own cell, minted when the item is registered in its scope
    /// (<c>DataBinder.RegisterIndexes</c>). Empty for an unregistered TYPEDEF template.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "identity: each copy's INDEXED BY names are re-declared with their OWN cells when the copy is registered")]
    public List<IndexDeclaration> Indexes { get; } = [];

    /// <summary>
    /// True when this numeric fixed-point elementary item is stored as its CHARACTER IMAGE (a C# <see cref="string"/>
    /// of zoned digits) rather than a native <see cref="long"/> — a numeric-DISPLAY leaf under a group used as a
    /// whole operand (ISO/IEC 1989:2023 §2023:14.9.25.4 MOVE GR4 fills such a group "without consideration for the individual
    /// elementary items", so the leaf may receive non-numeric characters a native <c>long</c> cannot represent), a
    /// Tier-B REDEFINES window, a figurative-fill / ref-mod-store receiver, a FILE-record or report print face, or
    /// an OO crossing-form flip. Numeric <i>use</i> then goes through <c>CobolNum.ParseDisplay</c> (read) /
    /// <c>CobolNum.FormatDisplay</c> (write); the common case stays a native <c>long</c> (locked invariant #2).
    /// <para>P5.7: a READ-ONLY projection of <see cref="Storage"/> — the mutable flag and its 9 cross-layer write
    /// sites are deleted; <c>StorageFormPass</c> computes the decision ONCE from the collected facts. NULL-Storage
    /// (i.e. pre-group-tail) reads answer <c>false</c>, exactly the flag's early value for every legal read (the
    /// bind-time early consumers use <see cref="IReadsEarly{T}.RecordedSoFar"/> of <see cref="DataBindState.ImageForcedItems"/> instead).</para>
    /// <para>⛔ A PER-OCCURRENCE QUESTION, like <see cref="Carrier"/>: for an OCCURS
    /// DYNAMIC elementary item it asks the ELEMENT's form inside <see cref="Model.StorageForm.DynamicTable"/>, the
    /// same answer a fixed-OCCURS item gives for each of its occurrences — every reader of it (the numeric
    /// pipeline over a <c>DynTablePlace</c>, the table codec's element decode) holds one occurrence.</para>
    /// </summary>
    public bool StoreAsImage =>
        (Storage is Model.StorageForm.DynamicTable dt ? dt.Element : Storage)
            is Model.StorageForm.CharImage { Category: PicCategory.Numeric };

    /// <summary>JUSTIFIED [RIGHT] (ISO §2023:13.18.32): alphanumeric/alphabetic receives right-justify — space-fill on
    /// the LEFT when the sender is shorter, truncate from the LEFT when longer (§2023:14.9.25.4 GR6c). Settable for
    /// the <c>ExpandTypes</c> description copy (§2023:13.18.58.4 GR3 / §2023:13.18.49.4 GR1).</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "JUSTIFIED (ISO §2023:13.18.32) — in neither GR-1 exclusion list")]
    public bool Justified { get; set; }

    /// <summary>BLANK [WHEN] ZERO (ISO §2023:13.18.8): storing a ZERO value fills the item with spaces — applied at
    /// every numeric-edited store (MOVE editing and arithmetic resultants alike). Settable for the
    /// <c>ExpandTypes</c> description copy (§2023:13.18.58.4 GR3 / §2023:13.18.49.4 GR1).</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "BLANK WHEN ZERO (ISO §2023:13.18.8) — in neither GR-1 exclusion list")]
    public bool BlankWhenZero { get; set; }

    /// <summary>The validation-clauses that describe the item (§2023:13.16.2: CLASS, DEFAULT, DESTINATION, INVALID, PRESENT WHEN, VARYING,
    /// VALIDATE-STATUS) and the content-validation entries that follow its entry, or null when there are none. A field of the description like
    /// every other clause, so the one description copy carries it.</summary>
    [DescriptionCopy(DescriptionCopyKind.EntryOnly,
        "the validation-clauses (ISO §2023:13.16.2) — in neither GR-1 exclusion list; a temporary is the operand of no VALIDATE statement")]
    internal ValidationClauses? Validation { get; set; }

    /// <summary>Whether one of the validation-clauses describes the item: what a rule about the COMPOSED entry asks (§2023:13.16.3 SR13 of an
    /// entry subordinate to a CONSTANT RECORD, kb/Work PB7705).</summary>
    public bool HasValidationClauses => Validation is { Written.Count: > 0 };

    /// <summary>The form of the SYNCHRONIZED clause that describes the item (ISO §2023:13.18.55), or null when none does.
    /// Changes no offset and no width (the one-byte natural boundary, docs/CONFORMANCE.md DOC-A.1-195/197), so it is
    /// not emitted; it is read by the rules that ask about the clause: the COBOL-2023 group-item edition gate
    /// (§2023:E.3.2 item 6), §2023:13.16.3 SR24d, §2023:13.18.63.3 SR14, §2023:13.16.3 SR13 (CONSTANT RECORD) and the §2023:8.5.3.1
    /// type-equivalence comparison, which compares the PHRASE (<see cref="SynchronizedPhrase"/>).
    /// <para>An elementary item carries the clause its own entry wrote, else the one an enclosing group wrote: a
    /// group's clause "is treated as though it had instead been separately specified for each of the subordinate
    /// elementary items for which this clause is permitted" (§2023:13.18.55.4 GR1; <c>DataBinder.InheritSynchronized</c>). A group carries only the clause its own entry wrote, which the edition gate reads.</para>
    /// Settable for the <c>ExpandTypes</c> description copy (§2023:13.18.49.4 GR1 — SYNCHRONIZED is not in the exclusion
    /// list).</summary>
    [DescriptionCopy(DescriptionCopyKind.Alignment,
        "SYNCHRONIZED (ISO §2023:13.18.55) IS 'alignment': §2023:13.18.57.4 GR1 excludes it from a TYPE subject (GR2d re-aligns that subject 'as though it were a level 1 item'); §2023:13.18.49.4 GR1 does not exclude it")]
    public SynchronizedPhrase? Synchronized { get; set; }

    /// <summary>Subordinate items (group members), in source order. Empty for an elementary item. Appended only by
    /// <see cref="AddMember"/>.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "the hierarchy a copier REBUILDS itself by cloning each child (ISO §2023:13.18.49.4 GR2a)")]
    public IReadOnlyList<DataItem> Children => _children;
    private readonly List<DataItem> _children = [];

    /// <summary>⛔ THE SUBORDINATES THAT OCCUPY STORAGE OF THEIR OWN: <see cref="Children"/> in source order, without
    /// an entry that REDEFINES, which overlays its target and adds no storage ("Storage association for the subject of the entry starts at
    /// the first bit of the data item referenced by data-name-2", §2023:13.18.44.4 GR1). Decided on <see cref="RedefinesTargetName"/>, the
    /// written clause, so it answers the same before the REDEFINES pass links <see cref="RedefinesTarget"/> as after it; an unresolved
    /// REDEFINES is demoted by clearing that name, so it occupies storage here as everywhere. Every walk over a group's
    /// storage reads this, never its own copy of the filter.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a view of Children, the hierarchy a copier REBUILDS itself by cloning each child (ISO §2023:13.18.49.4 GR2a); nothing of its own to copy")]
    public IEnumerable<DataItem> StorageChildren
    {
        get
        {
            foreach (var c in _children)
                if (c.RedefinesTargetName is null) yield return c;
        }
    }

    /// <summary>The C# names this group's record struct holds — its members' and the struct's own reserved members
    /// (<see cref="CsNames.RecordStructMembers"/>). Created with the first member.</summary>
    private CsNameScope? _memberNames;

    /// <summary>Append <paramref name="member"/> as this group's next subordinate, ALLOCATING its
    /// <see cref="ClrName"/> in this group's record-struct scope (<see cref="CsNames.Allocate"/>): a
    /// member spelled like a sibling, or like a member the struct itself carries (<c>AsImage</c>, <c>Equals</c>),
    /// takes the smallest free <c>_n</c>. The ONE way a member joins a group, so no path can bypass the scope.</summary>
    public void AddMember(DataItem member)
    {
        member.ClrName = CsNames.Allocate(member.ClrName, _memberNames ??= CsNameScope.RecordStruct());
        _children.Add(member);
    }

    /// <summary>The level-88 condition-names whose conditional variable is THIS item (ISO §2023:13.16.3 SR24). Normally these
    /// also live in the symbol table's condition-names (the by-name index), but a TYPEDEF template keeps them ONLY
    /// here — its condition-names are not globally referenceable (§2023:13.18.58.4 GR1) until a <c>TYPE</c> reference
    /// clones the item, at which point the clone's copies ARE registered globally (data-model D17 inc 3).</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "rebuilt by CloneConditionOnto — a clone's condition-names ARE globally registered where a template's are not (ISO §2023:13.18.58.4 GR1)")]
    public List<Condition88> Own88s { get; } = [];

    /// <summary>Where this item's data description entry begins — the diagnostic cursor captured when it was bound,
    /// so a POST-BUILD pass (REDEFINES / RENAMES resolution, ODO, ANY LENGTH, TYPE expansion, …)
    /// can position its diagnostics at the entry: <c>using var _ = Edition.At(item);</c>. Default (unset) for a
    /// synthetic item (a debug register, a subscript-segment temp); a TYPE / SAME AS clone carries its template's.</summary>
    [DescriptionCopy(DescriptionCopyKind.MemberOnly,
        "the diagnostic cursor: a SUBJECT keeps its own entry's, a cloned subordinate carries its template member's")]
    public WiseOwl.Cobol.Editions.DiagnosticCursor DeclaredAt { get; init; }

    /// <summary>The raw REDEFINES target data-name as written (ISO §2023:13.18.44), resolved post-build; null if none.
    /// Settable so an UNRESOLVED redefiner (diagnosed COBOL1654) is demoted to an ordinary entry:
    /// the layout consumers key on this name, and a name without a target is the half-state.</summary>
    [DescriptionCopy(DescriptionCopyKind.MemberOnly,
        "ISO §2023:13.18.49.4 GR1 excludes REDEFINES from a subject; a cloned subordinate's REDEFINES is part of the type (§2023:13.18.58.4 GR1)")]
    public string? RedefinesTargetName { get; set; }

    /// <summary><see cref="RedefinesTargetName"/> as the declaring token wrote it; null when the word is written as it is spelled
    /// (<see cref="WrittenName"/>'s rule). Read through <see cref="RedefinesTargetDisplayName"/>.</summary>
    [DescriptionCopy(DescriptionCopyKind.MemberOnly,
        "it travels with RedefinesTargetName: a cloned subordinate's REDEFINES is part of the type (§2023:13.18.58.4 GR1)")]
    public string? RedefinesTargetWritten { get; set; }

    /// <summary>The REDEFINES target a diagnostic prints: <see cref="RedefinesTargetWritten"/>, else <see cref="RedefinesTargetName"/>.</summary>
    public string? RedefinesTargetDisplayName => RedefinesTargetWritten ?? RedefinesTargetName;

    /// <summary>The resolved REDEFINES target item (the immediately-redefined entry, which may itself be a
    /// redefiner — SR11). Set by the post-build pass; null for a non-redefining entry.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "resolved post-build by the REDEFINES pass, in the clone's OWN scope")]
    public DataItem? RedefinesTarget { get; private set; }

    /// <summary>Which construct makes this item share <see cref="RedefinesTarget"/>'s storage — a written REDEFINES
    /// clause or one of the two implicit redefinitions of the file section. A rule about the
    /// REDEFINES CLAUSE screens only <see cref="RedefinitionKind.Clause"/>; the storage layout reads the target
    /// whatever the kind. Written ONLY through <see cref="SetRedefinition"/>, together with the target, so the two
    /// facts cannot disagree.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "set with RedefinesTarget by the REDEFINES pass / the file-section binder, in the item's OWN scope")]
    public RedefinitionKind RedefinesKind { get; private set; }

    /// <summary>Record that this item shares <paramref name="target"/>'s storage area because of
    /// <paramref name="kind"/> — the ONE writer of <see cref="RedefinesTarget"/> and <see cref="RedefinesKind"/>.
    /// A null target clears both (an unresolved REDEFINES clause).</summary>
    public void SetRedefinition(DataItem? target, RedefinitionKind kind)
    {
        RedefinesTarget = target;
        RedefinesKind = target is null ? RedefinitionKind.None : kind;
    }

    /// <summary>The entry a REDEFINES clause's data-name-2 names among the same-named entries that precede its subject at its
    /// own level, in declaration order (ISO §2023:13.18.44.3 SR7: "Multiple redefinitions of the same storage area shall each
    /// specify as data-name-2 the data-name of the entry that originally defined the area"; NOTE 1: "If data-name-2 is not
    /// unique, no ambiguity of reference exists because of the required placement of the REDEFINES clause"): the NEAREST one
    /// that is not itself a redefinition; when every candidate is a redefinition (SR7's own violation, COBOL1656: an error
    /// strict, a warning under --permissive with the chain semantics), the nearest candidate; null only when there is none.
    /// The ONE statement of the placement rule, BOTH halves, asked by the binder and by the repository decoder, so a record
    /// the renderer writes for any program the compiler accepts decodes to the entry the binder linked.</summary>
    public static DataItem? RedefinedEntry(IReadOnlyList<DataItem> precedingSameNamed) =>
        precedingSameNamed.LastOrDefault(s => s.RedefinesTargetName is null) ?? precedingSameNamed.LastOrDefault();

    /// <summary>True when the item shares its storage area by an IMPLICIT redefinition (§2023:13.18.33.4 GR3 / §2023:12.4.6.4.4 GR2 / ISO/IEC 1989:2002
    /// A.1.2.2 SR5) rather than by a written REDEFINES clause.</summary>
    public bool RedefinesImplicitly => RedefinesKind is RedefinitionKind.ImplicitFileRecord or RedefinitionKind.SameRecordArea or RedefinitionKind.ImplicitCommunicationRecord;

    /// <summary>The level-66 RENAMES descriptor (ISO §2023:13.18.45), or null unless this is a level-66 entry.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a level-66 entry is not a subordinate (it rides Renames66) and is part of no entry description")]
    public RenamesInfo? Renames { get; set; }

    /// <summary>The item whose attributes and storage are this item's: the item itself, or — for a no-THROUGH
    /// level-66 alias — the item it renames (§2023:13.18.45.4 GR1: "all of the data attributes of data-name-2 become the data
    /// attributes of data-name-1 and the storage area occupied by data-name-2 becomes the storage area occupied by data-name-1";
    /// §1985:VI.5.11.4 GR2). The model-layer reading of <see cref="Renames"/> a reference-resolution reader asks instead of
    /// reading the descriptor itself (<c>RenamesPlaceBuilderDriftTests</c>).</summary>
    public DataItem AttributeItem => Renames is { IsAlias: true, From: { } renamed } ? renamed : this;

    /// <summary>True for a level-66 entry: it owns no field of its own name, so a reader that names a field cannot name it and
    /// the entry's place is composed by the one item-to-place builder.</summary>
    public bool OwnsNoField => Renames is not null;

    /// <summary>The redefines class (shared-storage equivalence class) this item belongs to, or null if it stands
    /// alone. Every member of a class — the original + every redefiner — points to the SAME instance.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "the redefines equivalence class, computed post-build by RedefinesClassifier")]
    public RedefinesClass? Class { get; set; }

    /// <summary>True for the ONE stored member of a redefines class (the non-redefining anchor — SR7); every other
    /// member is a computed view. Defaults true so a standalone item (the whole existing corpus) emits normally.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "the same classifier's stored-member verdict")]
    public bool IsCanonical { get; set; } = true;

    /// <summary>⛔ THE TIER-A (ALIAS) VIEW RULE, written once: the canonical member this item forwards to
    /// when it is a non-canonical member of a <see cref="RedefinesTier.Alias"/> class, else null. A Tier-A view owns no
    /// field, local or physical slot; every reference to it renders its canonical's typed field, which is the one storage
    /// area (§2023:13.18.44.4 GR1). Every non-canonical item of an Alias class is a member, because the classifier admits
    /// the tier only when every member is elementary (<c>ClassifyRedefinesClassesPass.ComputeTier</c>), so no subordinate
    /// carries the class. No other file spells the tier test.</summary>
    public DataItem? AliasCanonical => Class is { Tier: RedefinesTier.Alias } cls && !IsCanonical ? cls.Canonical : null;

    /// <summary>True for a Tier-A (Alias) REDEFINES view, which owns no storage of its own (<see cref="AliasCanonical"/>).</summary>
    public bool IsAliasView => AliasCanonical is not null;

    /// <summary>True when the item is reached as a plain typed member of its parent's storage, named by its own
    /// <see cref="ClrName"/>: it belongs to no REDEFINES class, or it is the stored canonical of a Tier-A class (the alias
    /// tier keeps the canonical's typed field). A Tier-A view (<see cref="IsAliasView"/>) and every member and subordinate
    /// of a Tier-B or rejected class are not.</summary>
    public bool IsPlainMember => Class is null || (Class.Tier == RedefinesTier.Alias && IsCanonical);

    /// <summary>The reference-time *-ARG-OMITTED fact when this item is a FORMAL PARAMETER of its source element
    /// and the compilation group can enable the kind's condition (ISO §2023:14.9.4.4 GR12, §2023:8.4.3.2.4
    /// GR8, §2023:14.9.23.4 GR10). Every access path rooted here carries it; null otherwise.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a fact of the formal-parameter ROLE (the PROCEDURE DIVISION USING operand), not of the data description")]
    public OmittedFormalGuard? OmittedGuard { get; set; }

    /// <summary>⛔ The <c>ManagedPointer&lt;T&gt;</c> CARRIER through which a CARRIER-RESIDENT formal parameter's storage
    /// is reached on every access — the program class's carrier member (<see cref="FormalCarrier.Member"/>,
    /// <c>LinkageFormal.CarrierField</c>) or the method's carrier local (<see cref="FormalCarrier.Local"/>,
    /// <c>OoFormal.Carrier</c>) — and null for every other item. ISO §2023:14.2.3 GR8: "the activated runtime element operates
    /// as if the formal parameter occupies the same storage area as the argument", so the item has no storage member of
    /// its own. Every access path rooted here starts at the carrier's root and steps through
    /// <see cref="CarrierValueSegment"/> (<c>PlaceBuilder.AddRoot</c>), so the access is structure,
    /// <see cref="ClrName"/> stays a name and no C# local's name sits on the model (DESIGN-backend-abstraction §1.3 L7, L8). Set by <c>LinkageBinder.CallBindLinkage</c> and
    /// <c>OoDataBinder.BindMethodData</c>.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a fact of the formal-parameter ROLE (the PROCEDURE DIVISION USING operand), not of the data description")]
    public FormalCarrier? ResidentCarrier { get; set; }

    /// <summary>⛔ The LOCAL OF THE GENERATED METHOD that holds a METHOD's level-1 data root's own storage
    /// (<see cref="MethodDataLocal"/>), and null for every item that is not a method's root. A method's
    /// LOCAL-STORAGE and LINKAGE roots live per activation (ISO §2023:8.6.4: "Their storage is allocated and set to initial state
    /// each time the runtime element containing them is activated"), so they are locals, never members of the class: every
    /// access path to the root's own storage starts at a <see cref="LocalRootSegment"/> over this identity
    /// (<c>PlaceBuilder.AddRoot</c>), and each backend names it where it declares it (DESIGN-backend-abstraction §1.2,
    /// §1.3 L8). A root whose storage is elsewhere never roots a path here: a carrier-resident formal's is its carrier's
    /// (<see cref="ResidentCarrier"/>, asked first), a Tier-B REDEFINES member's is its class's backing
    /// (<see cref="RedefinesClass.BackingLocal"/>) or cell, and a Tier-A view's is its canonical's. Set by
    /// <c>OoDataBinder.BindMethodData</c>.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a fact of the method that declares the root (where its storage lives), not of the data description")]
    public MethodLocal? ActivationLocal { get; set; }

    /// <summary>True for a BASED 01/77 entry (ISO §2023:13.18.5 — a storage TEMPLATE with an implicit data-address
    /// pointer, initially NULL; no storage of its own until SET ADDRESS OF / ALLOCATE gives it one). The
    /// post-build pass routes every reference through the pointer (Phase-4b increment 2). Written by
    /// <c>BindEntry</c> for a written clause and by the one description copy for a TYPE / SAME AS subject whose
    /// type-name-1 / data-name-1 is based; a composed BASED is placement-screened by
    /// <c>TypeExpansion.ScreenComposedBased</c> (§2023:13.16.3 SR5/SR13/SR16).</summary>
    [DescriptionCopy(DescriptionCopyKind.EntryOnly,
        "BASED (§2023:13.18.5) is in NEITHER GR-1 exclusion list (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1; §2023:13.18.58.4 GR3 'All other data description clauses … are assumed by data defined using the type-name'), so a TYPE / SAME AS subject becomes based; §2023:13.18.57.4 GR4 only settles WHICH clause applies when the subject writes its own, and both mean 'based' (kb/Work PB1300). Not onto a compiler temporary: it is storage the pre-op creates and stores, never a template awaiting an address")]
    public bool IsBased { get; set; }

    /// <summary>ALIGNED (ISO §2023:13.18.1) — §2023:13.18.1.4 GR1: "An ALIGNED clause causes the subject of
    /// the entry to be aligned on the first bit of the first available byte boundary. Implicit filler bits may be
    /// generated to complete the assignment of bits as described in 8.5.1.6.3". Set by <c>DataBinder.BindEntry</c>
    /// only after §2023:13.18.1.3 SR1 passes (a bit group item or an elementary bit data item — COBOL1942), and
    /// CLEARED on a violation so the item lays out by the default §2023:8.5.1.6.3 rules under an already-failed
    /// compile (the <see cref="IsBased"/> discipline).
    /// <para>Read at exactly ONE site — <see cref="BitLayout.SharesByteWith"/>, the placement predicate both the
    /// extent walk and the offset walk call. GR2 ("applies to each occurrence") is honoured there too, by
    /// rounding the per-occurrence stride up to a byte.</para></summary>
    [DescriptionCopy(DescriptionCopyKind.Alignment,
        "ALIGNED (ISO §2023:13.18.1) is the OTHER alignment clause — the same §2023:13.18.57.4 GR1 'alignment' exclusion as SYNCHRONIZED, and §2023:13.18.49.4 GR1 excludes neither. §2023:13.18.1.3 SR1 admits it on a bit group or an elementary bit item, so a TYPEDEF member can carry it")]
    public bool IsAligned { get; set; }

    /// <summary>The SELECT WHEN clause (ISO §2023:13.18.51; ISO/IEC 1989:2002 §13.16.49) of a 01-level record description entry, or null:
    /// the condition under which the entry is selected for a record of its file (§2023:13.18.51.4 GR3). Set by
    /// <c>DataBinder.BindEntry</c> where SR1 admits it (level 01); read by <c>ResolveRecordFormatPass</c>, which resolves the condition-name
    /// and screens SR2 - SR6, and by the file's record plans (<c>RecordPlans</c>).</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "SELECT WHEN is named in BOTH GR-1 exclusion lists (ISO §2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1): the record description entry it selects is the one that WRITES it, never a copy of its description")]
    public SelectWhenSpec? SelectWhen { get; set; }

    /// <summary>The subject of a TYPE clause whose type-name describes a GROUP item — ISO §2023:13.18.57.4 GR2d: "the
    /// subject of the entry is aligned as though it were a level 1 item". Set by
    /// <c>TypeExpansion.ExpandType</c>, the one place the TYPE clause takes effect.
    /// <para>The only placement the standard gives a level-1 item that a subordinate does not have is bit alignment:
    /// §2023:8.5.1.6.3 — "a level 1 bit group are at the first bit of a byte", where a same-level successor of a bit item
    /// would otherwise go "at the next bit position in storage". Every other item already starts on a byte, and
    /// WiseOwl COBOL inserts no word-boundary slack for any level (§2023:8.5.1.6.4 leaves that to the runtime module), so
    /// the flag is read at exactly ONE site — <see cref="BitLayout.SharesByteWith"/>, the placement predicate the
    /// extent walk, the offset walk, the REDEFINES class walk and the image RUNS all derive from. It aligns the
    /// SUBJECT's first bit, not each occurrence: ALIGNED's own rule for a multiple-occurrence item (§2023:13.18.1.4
    /// GR2) has no counterpart in §2023:13.18.57.4 GR2d, so an array-of-type keeps §2023:8.5.1.6.3's successive-bit
    /// stride.</para>
    /// <para>Classified <see cref="DescriptionCopyKind.Alignment"/>: it is the effect of the TYPE clause in
    /// data-name-1's description, so a SAME AS copy (§2023:13.18.49.4 GR1 — "as though the data description identified
    /// by data-name-1 had been coded in place") and a reproduced TYPEDEF member carry it; a TYPE subject does not
    /// inherit its template's (GR1 excludes alignment) and is given its own by GR2 d) instead.</para></summary>
    [DescriptionCopy(DescriptionCopyKind.Alignment,
        "ISO §2023:13.18.57.4 GR2d — the TYPE clause's level-1 alignment of a group-typed subject; SAME AS (§2023:13.18.49.4 GR1) copies data-name-1's description, TYPE clause included, and GR1 of the TYPE clause excludes the template's alignment")]
    public bool AlignedAsLevelOne { get; set; }

    /// <summary>The PROPERTY clause as written on this entry (ISO §2023:13.18.42), or null. Set by
    /// <c>DataBinder.BindEntry</c>, which also asks §2023:13.18.42.3 SR1's placement; the clause's other syntax rules are
    /// asked of THIS item — never of a name lookup — by the clause-placement table (SR3's elementary half, §2023:13.16.3
    /// SR21) and <c>OoDataBinder.BindPropertyClauses</c> (SR2, SR3's qualification half, SR4, SR5, SR6), which then
    /// synthesizes the accessors (§2023:13.18.42.4 GR1/GR2).</summary>
    [DescriptionCopy(DescriptionCopyKind.EntryOnly,
        "PROPERTY (ISO §2023:13.18.42) is in neither GR-1 exclusion list (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1), so a TYPE / SAME AS subject or a reproduced TYPEDEF member written in an object's working storage defines the property its own entry would; §2023:13.18.42.3 then judges the copy at its own site. Not onto a compiler temporary: a temporary is never object data and defines no accessor method")]
    public PropertyClauseSpec? Property { get; set; }

    /// <summary>True for an ANY LENGTH elementary level-1 LINKAGE entry (ISO §2023:13.18.2 — the item's length varies
    /// at runtime and is the length of the corresponding argument of the activating element, GR1; PICTURE is
    /// exactly one 'X', 'N', or '1', SR1). Set by <c>DataBinder.BindEntry</c> after the SR1/§2023:13.16.3-SR17 shape
    /// checks; CLEARED by the placement sweeps (<c>CallBindLinkage</c> / <c>OoDataBinder.BindMethodData</c>) on an SR2/SR3/SR4
    /// violation so the item binds as ordinary storage under an already-failed compile (the IsBased pattern).
    /// Emit-side: every width-sensitive render of the item uses the CARRIER's runtime length, never Pic.Length.</summary>
    [DescriptionCopy(DescriptionCopyKind.EntryOnly,
        "ANY LENGTH (ISO §2023:13.18.2) — in neither GR-1 exclusion list; §2023:13.18.2.3 SR2/SR3/SR4 are re-screened at the copy's own site by the placement sweeps, which CLEAR it on a violation; a compiler temporary is working storage, never the §2023:13.18.2.3 SR2 linkage parameter (kb/Work PB888)")]
    public bool IsAnyLength { get; set; }

    /// <summary>The item is subject to an APPLY COMMIT clause of a source element bound so far: an identifier-1, or an item SR9 makes "automatically subject"
    /// (ISO §2023:12.4.6.3.3). A contained program's clause asks it of a container's GLOBAL item (SR8's "another APPLY COMMIT clause").</summary>
    public bool SubjectToApplyCommit { get; internal set; }

    /// <summary>DYNAMIC LENGTH (ISO §2023:8.5.1.10 / §2023:13.18.19; COBOL-2014) — a variable-length, minimum-length-zero
    /// <c>PIC X</c> or <c>PIC N</c> string whose current length varies at runtime (never a fixed-width image). Set by
    /// <c>DataBinder.BindEntry</c> after the §2023:13.18.19.3 SR1 (PICTURE exactly one N or X) and §2023:13.16.3 SR18
    /// (permitted-co-clause) shape checks pass; CLEARED on any violation so the item binds as ordinary storage under
    /// an already-failed compile (the IsBased pattern). The item's field is a native <c>string</c> (init "" or VALUE);
    /// a receiving MOVE stores through <c>CobolDynString.Store</c> (truncate-to-<see cref="DynMaxSize"/>, no pad).</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "DYNAMIC LENGTH (ISO §2023:13.18.19) — in neither GR-1 exclusion list")]
    public bool IsDynamicLength { get; set; }

    /// <summary>THE MAXIMUM SIZE of this dynamic-length item in characters (ISO §2023:8.5.1.10.1 — it "is smallest of"
    /// the LIMIT phrase value, the largest integer storable in the PREFIXED usage, and the maximum permitted by the
    /// implementor). ALWAYS a real bound in <c>[0, CobolDynString.MaxLength]</c>, computed by the ONE producer
    /// <see cref="WiseOwl.Cobol.Runtime.CobolDynString.MaxSizeOf"/>; an absent LIMIT phrase (§2023:13.18.19.4 GR2) yields the
    /// implementor maximum, NOT "no maximum". Meaningful only when <see cref="IsDynamicLength"/> is set.
    /// <para>⛔ It is never the raw LIMIT phrase with <c>-1</c> meaning "no phrase": the receiving/resize helpers would
    /// special-case that sentinel by skipping their clamp, so an unbounded item's SET SIZE request of 2³²+k would wrap
    /// to k and one past <see cref="int.MaxValue"/> would throw out of generated code. "No LIMIT clause" and
    /// "no maximum" are different facts; one field never holds both.</para></summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "the LIMIT phrase of the DYNAMIC LENGTH clause (ISO §2023:13.18.19.4 GR2), riding it")]
    public int DynMaxSize { get; set; } = WiseOwl.Cobol.Runtime.CobolDynString.MaxLength;

    /// <summary>⛔ THE MAXIMUM SIZE OF A VARIABLE-LENGTH COMPONENT (<c>CellComponents.IsComponent</c>), in the unit a
    /// layout counts it in — the ONE reader every layout asks (the cell group window, an element shape, a declared
    /// group's contiguous layout): a dynamic-capacity table's maximum capacity in occurrences
    /// (<see cref="OccursSpec.MaxCapacity"/>, §2023:8.5.1.9.1 GR2), a dynamic-length item's maximum size in characters
    /// (<see cref="DynMaxSize"/>, §2023:8.5.1.10.1). Two copies of this choice, one per layout, are how the table arm came
    /// to read the OCCURS maximum a dynamic table does not have.</summary>
    public int VariableComponentMax => OccursSpec is { IsDynamic: true } dynamic ? dynamic.MaxCapacity : DynMaxSize;

    /// <summary>⛔ THE IMAGE UNIT OF AN ITEM'S DATA: how many image characters one of its character
    /// positions occupies in the image of the group that holds it - a variable-length group's current-extent image (what
    /// DISPLAY shows and LENGTH counts), its carrier components, a record image and a cell's component slots. One for an
    /// alphanumeric item (and group), <see cref="PicInfo.BytesPerPosition"/> (two, UTF-16BE, D-N1) for a national item and
    /// two for a GROUP-USAGE NATIONAL group: the image of a group IS its storage, so a national member contributes the
    /// bytes it occupies whether it is fixed or dynamic-length (CONFORMANCE.md A.1 items 57 and 63). The ONE reader of the
    /// unit: the group composer, the contiguous layout of a declared and of a cell-backed group, the dynamic-length
    /// structure (<see cref="RecordLayout.StructureOf"/>) and the space a table element is filled with all ask it.</summary>
    public int ImageUnit => Pic?.BytesPerPosition
        ?? PicInfo.BytesPerPositionOf(GroupUsage is GroupUsage.National ? Usage.National : Usage.Display);

    /// <summary>The maximum size of a variable-length component in the unit a cell's component SLOT holds it in:
    /// <see cref="VariableComponentMax"/> for a dynamic-capacity table (occurrences), and for a
    /// dynamic-length item its maximum size in IMAGE CHARACTERS (<see cref="DynMaxSize"/> positions of
    /// <see cref="ImageUnit"/> each), because the slot of a national item holds its UTF-16BE image and a store into
    /// it truncates the image on the right at the item's maximum size (§2023:8.5.1.10.4). A layout of the same group divides it
    /// back by the unit (<c>CobolContiguousLayout.Of</c>, the one layout builder of a declared and of a cell-backed group).</summary>
    public int SlotMaxSize => OccursSpec is { IsDynamic: true } ? VariableComponentMax : DynMaxSize * ImageUnit;

    /// <summary>The SPECIAL-NAMES dynamic-length structure this item's DYNAMIC LENGTH clause names (ISO §2023:13.18.19.3
    /// SR2 — dynamic-length-structure-name-1), or null when the clause names none and the structure is the
    /// implementor's (SR3). Its PREFIXED length field is one of <see cref="DynMaxSize"/>'s §2023:8.5.1.10.1 candidates, and
    /// two corresponding items describe the same DYNAMIC LENGTH clause only when they name the same structure
    /// (§2023:8.5.3.1). Meaningful only when <see cref="IsDynamicLength"/> is set.</summary>
    [DescriptionCopy(DescriptionCopyKind.Clause,
        "dynamic-length-structure-name-1 of the DYNAMIC LENGTH clause (ISO §2023:13.18.19.2), riding it")]
    public DynamicLengthStructure? DynStructure { get; set; }

    /// <summary>The start of this view's window within its class's concatenated image (0 for a whole-area redefiner;
    /// &gt;0 for a partial-overlap view or a RENAMES sub-span). Meaningful only when <see cref="Class"/> is set.
    /// ONE writer: <c>DataBinder.AssignClassOffsets</c> — the classifier's offset walk, shared by the cell forcer
    /// (P5.11d; init-only inexpressible, the walk runs after construction — the P5.10 <c>Storage</c> pattern).</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "computed post-build by DataBinder.AssignClassOffsets over the clone's OWN redefines class")]
    public int ClassOffset { get; internal set; }

    /// <summary>In a CELL-BACKED class: this item's component ordinal in its scope (<see cref="CellComponents"/>) — for a dynamic-length item or a dynamic-capacity table the slot it rides in its
    /// occurrence 1 (<see cref="DynSlotWindow"/>, <c>StorageCell.DynTableAt</c>), for any other item the ordinal of its
    /// first component. -1 outside a cell-backed class. ONE writer: <c>DataBinder.AssignCellComponents</c>, reached
    /// from the cell forcer.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "computed post-build by DataBinder.ForceStringCanonical over the clone's OWN cell-backed class")]
    public int ClassDynOrdinal { get; internal set; } = -1;

    /// <summary>Every item under <paramref name="group"/>, depth first in declaration (storage) order.</summary>
    public static IEnumerable<DataItem> DescendantsOf(DataItem group)
    {
        // An explicit stack, never a recursive iterator: that hands every item up through one MoveNext per level above it
        // and allocates an iterator per group (the parse-tree twin is ParseTreeWalk).
        var pending = new Stack<DataItem>();
        PushChildren(pending, group);
        while (pending.Count > 0)
        {
            var next = pending.Pop();
            yield return next;
            PushChildren(pending, next);
        }
    }

    /// <summary>⛔ THE ITEMS A GROUP ITEM IS COMPOSED OF, as a rule worded over a group's subordinate or elementary items reads
    /// them — a level-66 alias included, which <see cref="DescendantsOf"/> cannot answer because the alias rides
    /// <see cref="Renames66"/> and has no <see cref="Children"/>. A no-THROUGH alias has all of data-name-2's attributes
    /// (§1985:VI.5.11.4 GR2, §2023:13.18.45.4 GR1), so its items are data-name-2's; a THROUGH alias "is a group item which
    /// includes all elementary items starting with data-name-2 … and concluding with data-name-3" (§1985:VI.5.11.4 GR1,
    /// §2023:13.18.45.4 GR2), so its items are <see cref="RenamesInfo.IncludedElementaryItems"/>; any other item's are its
    /// descendants. Asked of the identity half (<c>Place.DenotedItem</c>) or the attributes half (<c>Place.Item</c>) alike,
    /// it gives one answer, so a rule over group members cannot let an alias through (a no-THROUGH
    /// alias of a signed group cannot escape the 1985 NUMERIC bar).</summary>
    public static IEnumerable<DataItem> SubordinatesOf(DataItem group) => group.Renames switch
    {
        { IsAlias: true, From: { } renamed } => DescendantsOf(renamed),
        { IsAlias: false } span => span.IncludedElementaryItems,
        _ => DescendantsOf(group),
    };

    /// <summary>The elementary leaves of <paramref name="item"/> (itself when elementary), in source order: an elementary
    /// item ends the walk down its branch. A static of the item, not of a binder, so a pass reads it
    /// without a DataBinder.</summary>
    public static IEnumerable<DataItem> LeavesOf(DataItem item)
    {
        // An explicit stack, never a recursive iterator, as in DescendantsOf.
        var pending = new Stack<DataItem>();
        pending.Push(item);
        while (pending.Count > 0)
        {
            var next = pending.Pop();
            if (next.IsElementary) yield return next;
            else PushChildren(pending, next);
        }
    }

    /// <summary><paramref name="item"/> itself, then every item under it (<see cref="DescendantsOf"/>) — the pre-order of its tree.</summary>
    public static IEnumerable<DataItem> SelfAndDescendantsOf(DataItem item)
    {
        yield return item;
        foreach (var d in DescendantsOf(item)) yield return d;
    }

    /// <summary>⛔ EVERY DATA ITEM OF <paramref name="item"/>'S TREE A DATA-NAME CAN REFERENCE: <see cref="SelfAndDescendantsOf"/>
    /// with each item's level-66 entries after it. A level-66 entry is a data item of its own — "all of the
    /// data attributes of data-name-2 become the data attributes for data-name-1" (§1985:VI.5.11.4 GR2; §2002:13.16.43.3 GR1 and
    /// §2023:13.18.45.4 GR1 add its storage) — so a clause that may name a data item may name it, but it rides <see cref="Renames66"/>, not
    /// <see cref="Children"/>, and a walk of the storage tree never meets it. A set of items a reference can resolve to is
    /// this walk, never the storage walk.</summary>
    public static IEnumerable<DataItem> SelfDescendantsAndAliasesOf(DataItem item)
    {
        foreach (var d in SelfAndDescendantsOf(item))
        {
            yield return d;
            foreach (var alias in d.Renames66) yield return alias;
        }
    }

    private static void PushChildren(Stack<DataItem> pending, DataItem item)
    {
        for (int i = item.Children.Count - 1; i >= 0; i--) pending.Push(item.Children[i]);
    }

    /// <summary>The start of this view's window within its class's shared area expressed in BITS — the unit
    /// §2023:13.18.44.4 GR1 itself uses ("Storage association … starts at the first BIT of the data item referenced by
    /// data-name-2 and continues over an area sufficient to contain the number of BITS required"). For every
    /// byte-aligned item it is simply <c>8 × <see cref="ClassOffset"/></c>; it DIFFERS only for a
    /// <c>USAGE BIT</c> member that §2023:8.5.1.6.3 places at a bit position inside a shared byte.
    /// Same single writer and same meaningfulness condition as <see cref="ClassOffset"/>.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "the same walk's bit-unit twin (ISO §2023:13.18.44.4 GR1)")]
    public int ClassBitOffset { get; internal set; }

    /// <summary>The canonical storage representation of this ELEMENTARY item (null for a group — a group emits as a
    /// record struct and answers its image facts recursively over children). Computed ONCE by
    /// <see cref="Passes.StorageFormPass"/> after all facts are known (rearchitecture PHASE 05; DESIGN-data-model
    /// §2.1); the pass (classification + the crossing-form harmonize) is the SOLE writer — the internal setter
    /// documents the single-writer discipline. (The design's init-only shape is not expressible with the
    /// pass-assignment pattern; recorded as a P5.10 deviation. Reading before the group tail answers null — the
    /// <see cref="StoreAsImage"/> projection then answers false, the flag's early value.)</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "computed ONCE by StorageFormPass, the LAST data-model pass, over the complete forest")]
    public Model.StorageForm? Storage { get; internal set; }

    /// <summary>The level-66 RENAMES entries attached to this record (a 01/FD/SD owner). They are NOT storage
    /// children (they add no storage, ISO §2023:13.18.45) — kept here so layout / struct emission ignores them while
    /// reference resolution can still find them.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "level-66 entries add no storage (ISO §2023:13.18.45) and are part of no copied description")]
    public List<DataItem> Renames66 { get; } = [];

    /// <summary>The containing group, or <see langword="null"/> for a top-level (01/77) item.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "structure — the copier sets it to the NEW parent")]
    public DataItem? Parent { get; set; }

    /// <summary>The DATA DIVISION section this item is DESCRIBED in — the fact the section-worded syntax rules
    /// read (ISO §2023:12.4.5.8.3 SR2: the FILE STATUS item "defined in the working-storage, local-storage, or linkage
    /// section"; §2023:13.18.43.3 SR6 states the same set for RECORD … DEPENDING ON): its ROOT's
    /// <see cref="RootSection"/>, because an entry subordinate to an 01 is described in the 01's section. Null for an
    /// item no section describes (a compiler temporary). ⚠ A rule that asks whether a root sits in THIS unit's section lists misses a GLOBAL item made visible from a
    /// containing program, which never does. Stored on the item, the fact travels with it.</summary>
    public EntrySection? Section => Root.RootSection;

    /// <summary>The level-1/77 record this item belongs to — itself for a top-level entry. ONE answer for every
    /// "which record is this part of" question (a level-66 alias answers its owning record, as <see cref="Parent"/>
    /// makes it a sibling of the record's items).</summary>
    public DataItem Root
    {
        get
        {
            var root = this;
            while (root.Parent is { } p) root = p;
            return root;
        }
    }

    /// <summary>The section a level-1/77 ROOT is written in — written by <c>DataBinder.BindEntries</c> (and on the
    /// synthesized implied FD record); null on every subordinate, which reads its root's through
    /// <see cref="Section"/>.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "where the SUBJECT entry is written, never where the type or model entry was: a TYPE / SAME AS subject in "
        + "LINKAGE is described in LINKAGE whatever section declared its TYPEDEF")]
    public EntrySection? RootSection { get; set; }

    /// <summary>True for a SYNTHESIZED compiler temp (a user-function result temp or an object-property temp —
    /// <c>CompilerTemps.Create</c>, THE ONE constructor, sets it). A temp wears the same bound shapes
    /// as declared data, so a rule whose text admits "a data item" and excludes functions (§2023:15.43.3 AR1's shape —
    /// §2023:8.5.2.12 items 6/7 make FUNCTIONS category numeric too, which is why the exclusion must be written)
    /// needs this positive is-a-declared-item discrimination (kb/Work R26).</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a synthesized-temp discrimination (kb/Work R26), not a data description clause")]
    public bool IsCompilerTemp { get; internal set; }

    /// <summary>True for an item the REPOSITORY DECODER built from an assembly's record (<c>RepositoryCodec</c>'s one
    /// <c>Item</c> constructor), and for the compiler temporary cloned from one (<c>CompilerTemps.Create</c> reads its
    /// model's): no DATA DIVISION entry of THIS compilation describes it, so no entry-level check of this compilation (an
    /// edition introduction gate, COBOL0900) fires on it. An item of the compilation's own sources, a same-file
    /// function's RETURNING item or a same-file class's property included, is not imported: its entry is walked by
    /// the gate. The one fact a statement binder asks to know whether the gate has already refused a compile that names
    /// the item.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "where the model item was read from, a fact of the model's own source and not a description clause; "
        + "CompilerTemps.Create carries it to a temporary explicitly")]
    public bool IsImported { get; init; }

    /// <summary>True for the §2023:15.4 TEMPORARY holding a NUMERIC function's returned value ("The evaluation of a function
    /// produces a returned value in a temporary elementary data item") when a statement materializes it once
    /// (<c>SendingValueTemp.Materialize</c> — the MOVE multi-receiver hoist, an EVALUATE subject, an INVOKE argument).
    /// The flag carries DOC-A.1-92's determination onto the item: a numeric function's returned value used as TEXT
    /// is the LITERAL form of its value (§2023:15.4.1 leaves the representation to the implementor), so the temporary's
    /// character image is that literal form — never the zero-padded digits of the implementor's wide description,
    /// which made <c>MOVE FUNCTION INTEGER(N) TO A B</c> store <c>0000</c> where <c>MOVE FUNCTION INTEGER(N) TO A</c>
    /// stores <c>3</c>. Read by the field image of <c>OperandCharacters</c>, the ONE character reader.
    /// <para>The value is the DECIMAL SEPARATOR that literal form is written with — the materializing unit's, the
    /// comma under DECIMAL-POINT IS COMMA (§2023:12.3.7.4 GR14 a: "the character written in numeric literals to represent
    /// the decimal separator shall be the comma"), else the period — and <see langword="null"/> for every item that
    /// is not such a temporary. One field, not a flag plus a mode, so the temporary cannot say
    /// "function value" without saying how to spell it.</para></summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a synthesized-temp discrimination (kb/Work PB1007, PB2507), set on the materialized temp, not a data description clause")]
    public char? FunctionValueSeparator { get; internal set; }

    /// <summary>The FIXED DIGITS of the returned value's item when this <see cref="FunctionValueSeparator"/> temporary holds a function
    /// whose item has them whatever its value (DATE-OF-INTEGER's eight, DAY-OF-INTEGER's seven: <c>FunctionDeviceForm.FixedDigits</c>),
    /// <see langword="null"/> for every other temporary. A function argument held for ISO 8.4.3.2.4 GR2's order is
    /// described by this, as the unheld call is, never by the intermediate's own digits.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a synthesized-temp discrimination (kb/Work PB4124), set on the materialized temp, not a data description clause")]
    public int? FunctionDeviceDigits { get; internal set; }

    /// <summary>⛔ THIS FLOATING-POINT TEMPORARY HOLDS AN IMPLEMENTOR-DEFINED APPROXIMATION, NOT A FLOATING-POINT DATA
    /// ITEM'S CONTENT: the binary64 intermediate result item a statement freezes a float-family
    /// function's returned value into (<c>SendingValueTemp</c>, §2023:14.9.25.4 GR1's "temp"). A binary64 cell cannot say
    /// which of the two it holds, and the two read differently: a float data item by its exact value, an approximation by
    /// its shortest round-trip decimal (<c>NumX.Approximate</c>, docs/CONFORMANCE.md). GR1 makes `MOVE a TO temp / MOVE
    /// temp TO b` the single-receiver MOVE, so every read of the temporary reads the returned value: `MOVE FUNCTION PI TO
    /// W1 W2` (PIC +9.9(20)E+99) stored +3.14159265358979311599E+00 in each where `MOVE FUNCTION PI TO W3` stores
    /// +3.14159265358979300000E+00. Read by <c>NumericRenderer</c>'s float field read and <c>FunctionValueLane</c>'s
    /// carrier of a place, the two readers of a float item as a value.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a synthesized-temp discrimination (kb/Work PB1606), set on the materialized temp, not a data description clause")]
    public bool HoldsApproximation { get; internal set; }

    /// <summary>⛔ THIS TEMPORARY HOLDS A VALUE THAT NATIVE ARITHMETIC PRODUCED UNDER ARITHMETIC IS STANDARD: the intermediate an
    /// EVALUATE subject is held in for its later WHEN phrases (<c>SendingValueTemp</c>). It stands for the subject written, so a
    /// comparison with it "proceeds by the rules of native arithmetic" (§2002:8.8.4.1.1.3, §2014:8.8.4.1.1.3), which its own
    /// implementor-chosen description cannot say. Read by <c>NativeArithmeticOperations.IsNativeOperand</c>.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a synthesized-temp discrimination (kb/Work PB7740), set on the materialized temp, not a data description clause")]
    public bool HoldsNativeArithmeticValue { get; internal set; }

    /// <summary>⛔ THIS TEMPORARY HOLDS ITS NUMERIC VALUE WITH EVERY DIGIT, AT THE SCALE THE VALUE HAS, on the run-time-scaled exact carrier
    /// (<see cref="CarrierKind.ExactValue"/>): the intermediate an EVALUATE subject or a frozen function argument is held in
    /// (<c>SendingValueTemp</c>) when no 38-digit scaled item is known to hold the value. Its <see cref="Pic"/> says only that the
    /// value is numeric and whether it is an integer (scale 0); no store edits or cuts it to those digits, and no read scales it by
    /// them. A comparison with it is the comparison with the subject written (§2023:14.9.13.4 GR3c, GR4). Read by
    /// <see cref="Carrier"/>, the lane walk (<c>NumericLanes.LaneOf</c>), <c>NumericRenderer</c>'s field read and the MOVE that stores it.</summary>
    [DescriptionCopy(DescriptionCopyKind.None,
        "a synthesized-temp discrimination (kb/Work PB8143), set on the materialized temp, not a data description clause")]
    public bool HoldsExactValue { get; internal set; }

    /// <summary>True for a group item (has children, no PICTURE).
    /// <para>⛔ THIS IS THE COMPLETED FORM. Entry bind synthesizes a picture-less usage's profile onto an entry before its
    /// subordinates are parsed (<see cref="PicIsUsageSynthesized"/>), so `01 G USAGE BINARY-LONG. 05 A.` holds a PICTURE
    /// profile on its header until <c>UsageInheritancePass</c> sheds it (§2023:13.18.60.4 GR1, "and not to the
    /// group itself") — and a pass that runs BEFORE it and asks "is this a group?" gets false. The description copies
    /// (TYPE, SAME AS) run first and ask <see cref="HasSubordinates"/>, which is true of the entry whatever header it
    /// still carries.</para></summary>
    public bool IsGroup => Pic is null && Children.Count > 0;

    /// <summary>True when the entry has subordinate entries — a group ENTRY, whatever profile its header still holds
    /// (<see cref="IsGroup"/>'s remarks): the question a pass that precedes the usage walk asks of a description it copies.
    /// <para>⛔ Its negation is §2023:8.5.1.3.1'S OWN TEST of an elementary item, and the ONE place either direction of the
    /// picture-placement rule asks it (<c>CheckPictureRequiredPass</c>, and <c>CheckClauseSubjectsPass</c> for the clauses
    /// §2023:13.16.3 SR11 confines to an elementary item): "The most basic subdivisions of a record, that is, those not further
    /// subdivided, are called elementary items." An entry is elementary IN THE SOURCE'S SENSE exactly when nothing is
    /// subordinate to it — a property of the written hierarchy, never of <see cref="IsElementary"/>, which is DEFINED as
    /// <c>Pic is not null</c> and would make both guards circular.</para></summary>
    public bool HasSubordinates => Children.Count > 0;

    /// <summary>An entry that is NEITHER a group NOR elementary: no PICTURE and no subordinate entries — the population of
    /// §2023:13.16.3 SR8's closing guard ("For any other entry describing an elementary item, a PICTURE clause shall be
    /// specified except as indicated in Syntax rule 9"; <c>CheckPictureRequiredPass</c>) and of SR9's VALUE-implied PICTURE
    /// (<c>SynthesizeImpliedPicturesPass</c>).
    /// <para>⛔ The test cannot be <see cref="IsElementary"/>, which is DEFINED as <c>Pic is not null</c> — asking it about a
    /// picture-less item is vacuously false and the guard would never fire. "Elementary" in SR8's sense is a property of the
    /// SOURCE (<see cref="HasSubordinates"/>), so the predicate is the CHILD COUNT.</para>
    /// <para>Levels 66 (RENAMES) and 88 (condition-name) are not data description entries in Format 1's sense
    /// (§2023:13.16.2 Formats 2–4) and never carry a PICTURE, so they are excluded by level.</para>
    /// <para>An UNEXPANDED <c>TYPE</c> or <c>SAME AS</c> reference is excluded too, and by the rule's own words: SR8 governs
    /// "any other entry DESCRIBING an elementary item", and such an entry describes nothing — §2023:13.18.57.4 GR1 and
    /// §2023:13.18.49.4 GR1/GR2 give it the REFERENCED entry's description. The exclusion bites for the SR9 synthesis, which
    /// runs BEFORE <c>ExpandTypesPass</c>, so a TYPE subject's own VALUE never implies a PICTURE of its own
    /// (<c>01 W TYPE U VALUE "QRSTUV".</c> takes U's size). By the time the SR8 guard runs, every reference — a TYPEDEF
    /// template member's included, since each declaration is completed as a declaration — is expanded, or
    /// refused and given a recovery profile.</para></summary>
    public bool IsPictureLessLeaf =>
        Pic is null && !HasSubordinates && Level is not (66 or 88) && TypeRefName is null && SameAs is null;

    /// <summary>A GROUP entry carrying a VALUE clause — format 1 (<see cref="RawValue"/>) or, per §2023:13.18.63.3 SR16,
    /// format 2 (<see cref="TableValues"/>) — WRITTEN or ASSUMED: the subject of the group-level VALUE screen
    /// (<c>CheckGroupValueDeclarationsPass</c>, ISO §2023:13.18.63.3 SR13/SR14).</summary>
    public bool HasGroupValue => IsGroup && (RawValue is not null || TableValues is not null);

    /// <summary>⛔ THE GROUP-ITEM QUESTION IN THE ENTRY'S OWN FORM: the entry has subordinates and no PICTURE the program
    /// wrote (<see cref="Pic"/> absent, or the profile entry bind synthesized for a picture-less usage,
    /// <see cref="PicIsUsageSynthesized"/>, which the usage walk sheds). Equal to <see cref="IsGroup"/> once that walk has
    /// run; before it, true of `01 G USAGE BINARY-LONG. 05 E.` where <see cref="IsGroup"/> is false. The group-kind
    /// classifier (<c>ItemCategory.GroupKindsOf</c>) asks this, so a pass that precedes the walk — the SAME AS expansion's
    /// §2023:13.18.49.4 GR3 / GR5 ancestor transfer — sees the enclosing group as the group it is.</summary>
    public bool IsGroupEntry => Children.Count > 0 && (Pic is null || PicIsUsageSynthesized);

    /// <summary>True for an elementary item (has a PICTURE).</summary>
    public bool IsElementary => Pic is not null;

    /// <summary>The generated <c>record struct</c> type name for a group item (unique via <see cref="Uid"/>).</summary>
    public string StructName => "_T_" + Uid;

    /// <summary>The generated runtime <c>NumProfile</c> field name for a numeric item (unique via <see cref="Uid"/>).</summary>
    public string ProfileName => "_P_" + Uid;

    /// <summary>
    /// True if this item's storage is a pure character image (a C# <see cref="string"/> at every leaf) — so the group
    /// has a clean <c>AsImage()</c>/<c>FromImage()</c> (DESIGN §14.4 / Tier-B §2023:4.2). A leaf qualifies when it
    /// is alphanumeric / numeric-edited (string-stored), OR a numeric-DISPLAY leaf flagged <see cref="StoreAsImage"/>
    /// (also string-stored, its zoned image). An OCCURS table of a character-image element qualifies too — its image
    /// is every occurrence's image concatenated (ISO §2023:14.9 group move includes every OCCURS position; the count is the
    /// fixed/max occurrence count, the only OCCURS form the data model tracks today). A group with a
    /// COMP/COMP-3/COMP-5/float leaf (native non-character storage) is the genuine mixed-usage byte-island (Tier-C),
    /// deferred.
    /// </summary>
    public bool IsCharacterImage =>
        // A DYNAMIC-capacity table is out-of-line (non-contiguous, variable size — §2023:8.5.1.9.1) so it has no static
        // character image; a DYNAMIC LENGTH elementary item is a variable-length string (§2023:8.5.1.10) with no fixed
        // width. Either makes a group CONTAINING it a variable-length group — it drops out via Children.All below.
        !IsDynamicTable && !IsDynamicLength && (
        IsElementary
            // A leaf is a character image exactly when it is string-carried (the ONE carrier decision). An elementary item's ImageWidth is its CARRIER positions (a national item's Length); the group
            // that holds it counts a national position as the storage characters it occupies (RecordLayout.ImageWidth).
            ? IsStringCarrier
            : IsGroup && Children.All(c => c.IsCharacterImage));

    /// <summary>
    /// True if this item participates in the generated record-image codec (<c>AsImage()</c>/<c>FromImage()</c>,
    /// DESIGN §14.4): every <see cref="IsCharacterImage"/> item, PLUS any fixed-point numeric leaf —
    /// DISPLAY (native <c>long</c>/<c>Int128</c>, its image is its zoned digit form) and BINARY/PACKED, whose
    /// image is its TRUE BYTES: radix-2 two's complement or BCD of exactly <see cref="Model.PicInfo.StorageWidth"/>
    /// (ISO/IEC 1989:2023 §2023:13.18.60.4 GR4/GR11 leave the representation, including the sign, to the implementor —
    /// see <see cref="NumericByteForm"/>; V59). COMP-5 and BINARY-CHAR..DOUBLE are IN (their Binary byte form and StorageWidth are pinned by V59),
    /// the FLOAT family is IN (the <see cref="NumericByteForm.Ieee32"/>/<c>Ieee64</c> big-endian
    /// interchange pin, §2023:13.18.60.4 GR13–GR15), and USAGE INDEX is IN (the R40 owner decision — the 8-byte
    /// big-endian occurrence-number image; §2023:13.18.60.3 SR10 still restricts what may REFERENCE the item).
    /// Still excluded: a POINTER/PROGRAM-POINTER/FUNCTION-POINTER/OBJECT-REFERENCE leaf (class
    /// pointer/object — no character image; <see cref="ElementImageCapable"/>'s category list) and the
    /// DYNAMIC axis above (a variable-length group has no fixed record window; DISPLAY alone renders its
    /// documented current-extent format, A.1 item 57). A group is
    /// image-capable when every child is. Width-wise the codec uses <see cref="ImageWidth"/>, which IS
    /// <see cref="ByteWidth"/> for every item that reaches an image — the ONE-WIDTH invariant
    /// (<c>ImageWidthIsStorageWidthTests</c>).
    /// </summary>
    public bool IsImageCapable =>
        !IsDynamicTable && !IsDynamicLength   // out-of-line dynamic table / variable-length string — not in the static record codec (D9 / §2023:8.5.1.10)
        && ElementImageCapable;

    /// <summary>The image capability of this item's SHAPE, ignoring the dynamic axis — i.e. of ONE occurrence /
    /// the content at any one length. Split out of <see cref="IsImageCapable"/> (the
    /// variable-length DISPLAY half) so the current-extent composer can ask whether a DYNAMIC table's element
    /// has a well-defined image without duplicating the predicate: a dynamic table of image-capable elements
    /// concatenates their images at current capacity (§2023:14.9.11.4 GR7's documented format), while a
    /// pointer/object-class leaf keeps its group imageless under EITHER axis (an INDEX leaf images since
    /// R40).</summary>
    public bool ElementImageCapable =>
        IsElementary
            // P5.7: the leaf arm is defined DIRECTLY on Pic (a pure declared-shape fact, phase-stable at every
            // point of the pipeline — resolve, procedure bind, emit). The character arm is the carrier decision's
            // category half (PicInfo.IsStringCarrier), the numeric arm PicInfo's ONE derived image
            // predicate (HasImageByteForm); never a hand-rolled category or usage union.
            ? Pic is { IsStringCarrier: true } or { HasImageByteForm: true }
            : IsGroup && Children.All(c => c.IsImageCapable);

    /// <summary>⛔ THE ONE-WAY TRANSFER IMAGE capability: true when this item's STORAGE can be
    /// rendered as characters for a consumer that sends them OUT and never reads them back into the group nor
    /// compares them — the DISPLAY transfer (ISO §2023:14.9.11.4 GR1/GR4/GR6) and a MOVE's sending group (§2023:14.9.25.4
    /// GR4). It is <see cref="IsImageCapable"/> widened by exactly ONE leaf kind: a class pointer/object leaf
    /// (<see cref="SlotWindow.CarriedBySlot"/>), which contributes its <see cref="ByteWidth"/> (8)
    /// positions (a pointer's storage image; an object's reserved placeholder) — the same positions it occupies in a byte-addressed storage area under D-SLOT
    /// (DATA_MODEL_DESIGN; the managed reference itself has no byte form, so it is not rendered).
    /// <para>⛔ WHY A SEPARATE CAPABILITY AND NOT A WIDER <see cref="IsImageCapable"/>: the placeholder image is
    /// NOT INJECTIVE (two groups differing only in a pointer render alike) and has no inverse (a pointer cannot
    /// be decoded from placeholder characters). So every consumer that COMPARES an image (§2023:8.8.4.2.12 equality
    /// of two strongly-typed groups — image-equal ⟺ element-equal holds only for the two-way codec) or reads one
    /// BACK (FromImage — CALL/INVOKE copy-back, a record READ, a group MOVE receiver) keeps asking
    /// <see cref="IsImageCapable"/>, and would give a silent wrong answer if this were folded into it.</para>
    /// <para>On conforming source such a group is always inside a STRONG type declaration (§2023:13.18.60.3 SR14),
    /// and it is a legal DISPLAY operand: §2023:14.9.11.3 SR1 excludes only an identifier that references a data
    /// item "of class message-tag, object, or pointer", and a strongly-typed group's class is its type-name
    /// (§2023:8.5.2.1).</para></summary>
    public bool TransferImageCapable =>
        IsImageCapable || (!IsDynamicTable && !IsDynamicLength && ElementTransferImageCapable);

    /// <summary>The element-shape half of <see cref="TransferImageCapable"/> — the twin of
    /// <see cref="ElementImageCapable"/>, and the gate on which the record struct emits its one-way
    /// <c>AsImage()</c> (<c>GroupImageCodec.EmitImageMethods</c>).</summary>
    public bool ElementTransferImageCapable =>
        ElementImageCapable
        || (IsElementary ? SlotWindow.CarriedBySlot(this) : IsGroup && Children.All(c => c.TransferImageCapable));

    /// <summary>⛔ THE FILE RECORD IMAGE capability: <see cref="IsImageCapable"/> widened by exactly the leaf kinds
    /// whose positions hold a TOKEN that decodes back (<see cref="SlotWindow.CarriesTokenImage"/>: a pointer of the three
    /// categories and a message tag) - the capability of a record a FILE carries. By owner decision a file
    /// holds a pointer or message-tag leaf as its 8-position token and READ, RETURN and SORT GIVING restore the reference it
    /// names within the run unit, so the record's image is two-way for these leaves and its struct emits <c>FromImage</c>.
    /// <para>⛔ WHY NOT A WIDER <see cref="IsImageCapable"/>: the consumers that ask that one COMPARE an image (§2023:8.8.4.2.12 equality of
    /// two strongly-typed groups holds image-equal iff element-equal only where the image is injective in the comparison's own
    /// terms: two message tags of one party and different serials are EQUAL, §2023:8.8.4.2.14, and their tokens differ) or copy
    /// one back through a call boundary, and none of them was designed over a token. The record codec is the one consumer
    /// of this capability, so the layering is image-capable, then record-image-capable, then <see cref="TransferImageCapable"/>
    /// (which adds the object reference's placeholder, a leaf no file record holds).</para></summary>
    public bool RecordImageCapable =>
        IsImageCapable || (!IsDynamicTable && !IsDynamicLength && ElementRecordImageCapable);

    /// <summary>The element-shape half of <see cref="RecordImageCapable"/> - the twin of <see cref="ElementTransferImageCapable"/>, and
    /// the gate on which the record struct emits its two-way <c>FromImage</c> over a token leaf (<c>GroupImageCodec.EmitImageMethods</c>).</summary>
    public bool ElementRecordImageCapable =>
        ElementImageCapable
        || (IsElementary ? SlotWindow.CarriesTokenImage(this) : IsGroup && Children.All(c => c.RecordImageCapable));

    /// <summary>True when this item is a VARIABLE-LENGTH GROUP (ISO §2023:8.5.1.12.1) whose CURRENT-EXTENT image is
    /// well defined: every member satisfies <see cref="CurrentExtentComposes"/> (a fixed image, with or without
    /// the group's OCCURS DEPENDING table as its trailing storage; a dynamic-length leaf; a dynamic-capacity table;
    /// a nested scalar variable-length group; a fixed-OCCURS table of variable-length group elements; an OCCURS
    /// DEPENDING table of them). This is the §2023:14.9.11.4 GR7 documented DISPLAY format's gate (A.1
    /// item 57), FUNCTION LENGTH's (§2023:15.50.4 RV7) AND the gate of every statement that carries the group whole as a
    /// COMPONENT CARRIER: the §2023:14.8.2.2 / §2023:14.8.3.2 activation-boundary crossing, the §2023:14.9.25.4 GR9
    /// MOVE and the §2023:8.8.4.2.17 comparison. ONE capability, because they need exactly the same thing — every
    /// component's extent known to the group's own struct (the OCCURS DEPENDING count arrives as the <c>__odo</c>
    /// parameter of its methods).
    /// <para>⛔ A DYNAMIC-CAPACITY TABLE OF VARIABLE-LENGTH ELEMENTS IS IN. It is not an image-only
    /// shape (a second capability admitting it to DISPLAY and LENGTH alone would be needed if the
    /// carrier's component for a dynamic table were its occurrences' concatenated images, which cannot be split back into
    /// elements that each hold components of their own, leaving MOVE, comparison and CALL a run-time loud on source
    /// §2023:14.6.9.2 and §2023:14.6.9.3 define). The carrier holds such a table as ONE nested component whose occurrences ride
    /// as their own carriers (<c>VarComponent.Elements</c>), so the one-way image and the carrier admit exactly the same
    /// groups and are one capability. (No LEAF KIND excludes a group — only the shapes here
    /// do.)</para>
    /// <para>⛔ A RECORD IS THE SAME CAPABILITY. A file or sort record — WRITE, REWRITE, RELEASE, READ,
    /// RETURN, a sort or indexed key — does not ask a narrower one that would refuse an OCCURS DEPENDING table of
    /// variable-length elements, although a record read back is decomposed by a component layout and its length cannot
    /// say how many occurrences it holds. The record's extent table states the count (the number of components it
    /// describes), the fixed form states the maximum, and with neither the READ / RETURN supplies data-name-1's value
    /// (<c>PlaceTree.WriteVarGroupContiguous</c>; determination D-FRA (viii)), so every group whose current extent
    /// composes is a record type too.</para>
    /// <para>⛔ IT LIVES HERE, NOT IN <c>GroupImageCodec</c> (a CODEGEN class): a
    /// BIND-time screen has to ask it (§2023:14.8.2.2's compatibility sentence admits the crossing, so the binder
    /// must know whether this compiler can carry it); a bind phase consulting a codegen class is the layering
    /// inversion, and copying the predicate would be the second copy this repo's two-arm-dispatch rule
    /// forbids. It is a pure declared-shape fact, so the data model is where it belongs.</para></summary>
    public bool CurrentExtentImageCapable => ComposesCurrentExtent(transfer: false);

    /// <summary>⛔ THE ONE-WAY CURRENT-EXTENT IMAGE capability: <see cref="CurrentExtentImageCapable"/> widened
    /// by exactly the leaf kind <see cref="TransferImageCapable"/> widens <see cref="IsImageCapable"/> by - a class
    /// pointer/object leaf, which contributes its <see cref="ByteWidth"/> positions (a pointer's storage image, an object's
    /// reserved placeholder; CONFORMANCE.md A.1 items 56 and 214, D-SLOT) - so a STRONG variable-length group holding one has
    /// the documented §2023:14.9.11.4 GR7 DISPLAY format (CONFORMANCE.md A.1 item 57) that every other variable-length group has.
    /// <para>⛔ WHY A SECOND CAPABILITY AND NOT A WIDER <see cref="CurrentExtentImageCapable"/>: that one is also the
    /// gate of the §2023:8.5.1.12 component CARRIER (a CALL / INVOKE crossing, a MOVE or a comparison), whose receiving side
    /// stores the carried components back, and a placeholder has no inverse. The two differ in ONE predicate, the member
    /// law's fixed-image test (<see cref="CurrentExtentComposes"/>), exactly as <see cref="TransferImageCapable"/> and
    /// <see cref="IsImageCapable"/> differ in one leaf kind; the consumers that only SEND characters out - DISPLAY and
    /// FUNCTION LENGTH - ask this, every consumer that reads the image back asks <see cref="CurrentExtentImageCapable"/>.</para>
    /// <para>⛔ ONE LAW FOR THE CELL AREA TOO: the cell area holds a reference in a managed slot
    /// beside the group's variable-length components (<c>StorageCell</c>'s component slots), so the host entry's area
    /// (<c>PublishedRecordEmitter</c>, <c>HostEntryEmitter</c>) carries a group exactly when its members compose with the
    /// references set aside - the same member law, so there is one
    /// and never a second. For a group holding no reference this and <see cref="CurrentExtentImageCapable"/> are one.</para></summary>
    public bool CurrentExtentTransferImageCapable => ComposesCurrentExtent(transfer: true);

    /// <summary>⛔ THE ONE QUESTION "is this group a message area that holds message tags?": the group holds at least one managed slot and every
    /// slot it holds is a message tag. A pointer or object-reference slot is no case - SEND SR3 and RECEIVE SR2 refuse them in a message area, and their groups keep the
    /// one-way image alone. Asked by <see cref="CurrentExtentMessageImageCapable"/>, the gate of a variable-length group's carrier methods (<c>RecordStructEmitter</c>:
    /// a variable-length message area decomposes through <c>FromContiguousImage</c>, whose tags decode their token positions).</summary>
    public bool HoldsOnlyMessageTagSlots =>
        SlotWindow.MembersOf(this) is var slots && slots.Any() && slots.All(ItemCategory.IsMessageTag);

    /// <summary>A variable-length group whose current extent composes with its message tags set aside: the message area a SEND sends as its one-way
    /// <c>CurrentImage()</c> and a RECEIVE stores by <c>FromContiguousImage</c>, whose <c>FromVarImage</c> decodes a tag's token positions; the tags travel as slots beside
    /// the image, and the RECEIVE resolves each token of the sending run unit against them. It stands beside <see cref="CurrentExtentImageCapable"/> (a tag has no inverse in the image, so that capability stays false) - the gate of the
    /// carrier methods <c>RecordStructEmitter</c> emits and of <c>PlaceTree.WriteVarGroupContiguous</c>.</summary>
    public bool CurrentExtentMessageImageCapable => HoldsOnlyMessageTagSlots && CurrentExtentTransferImageCapable;

    /// <summary>An OCCURS DEPENDING table whose elements are variable-length groups, at any depth beneath
    /// <paramref name="g"/> (the one walk, <see cref="OdoTableBeneath"/>): a record of this shape needs a count source to be read back
    /// when it does not state its own (<c>PlaceTree.WriteVarGroupContiguous</c>).</summary>
    internal static bool HasOdoTableOfVariableLengthElements(DataItem g) =>
        OdoTableBeneath(g) is { IsGroup: true } table && HasVariableLengthSubordinate(table);

    private bool ComposesCurrentExtent(bool transfer) =>
        IsGroup && DataItem.HasVariableLengthSubordinate(this)
        && StorageChildren.Where(c => c.IsGroup || c.IsElementary)
            .All(c => CurrentExtentComposes(c, transfer));

    /// <summary>⛔ THE ONE MEMBER LAW of <see cref="CurrentExtentImageCapable"/> and, with <paramref name="transfer"/>, of
    /// <see cref="CurrentExtentTransferImageCapable"/>: can the
    /// group's own struct compose <paramref name="c"/>'s CURRENT extent, as an image and as the components of its
    /// carrier? The arms are the member kinds <c>GroupImageCodec.VarParts</c> classifies, so the gate and the composer
    /// cannot disagree about a member.
    /// <list type="number">
    /// <item>A member with a fixed image (<see cref="IsImageCapable"/>), including one that holds the group's
    /// OCCURS DEPENDING table as its trailing storage (<see cref="OdoTableOnOrBeneath"/>): the composer takes the
    /// table's CURRENT count as a parameter of its methods (<c>__odo</c>), supplied from the operand's access path
    /// by <c>PlaceTree</c> — the composing method is a struct
    /// instance method, and data-name-1 may live outside the group, which is why the count is a parameter.</item>
    /// <item>A dynamic-length elementary item (its current content IS its image).</item>
    /// <item>A dynamic-capacity table of image-capable elements, or of elements that are themselves variable-length
    /// groups the law admits: the carrier holds such a table as one NESTED component, its occurrences'
    /// own carriers (§2023:14.6.9.2 moves "Correspondingly numbered elements … according to the rules of the MOVE
    /// statement"), and its image is each occurrence's own current image up to the current capacity (§2023:8.5.1.9.1).</item>
    /// <item>A nested SCALAR variable-length group. ⛔ Discriminated by <c>!IsDynamicTable</c>, NOT by
    /// <c>Occurs is null</c> alone — a Format-4 dynamic-capacity table also carries <c>Occurs == null</c> (that
    /// test alone would re-admit through this arm the dynamic-table-with-runtime-length-
    /// element shape arm 3 rejects, and the emission would be uncompilable C# on legal source).</item>
    /// <item>A FIXED-OCCURS table of variable-length group elements (§2023:8.5.1.12.1 "has at least one dynamic-length
    /// elementary item … as a subordinate item" does not exempt a table element): every occurrence is its own
    /// variable-length group and carries its own components, so the table contributes <c>Occurs</c> times the
    /// element's components — a count known at compile time.</item>
    /// </list>
    /// An OCCURS DEPENDING table of such elements is the same flattening at a count that is a PARAMETER: the SR22
    /// trailing table contributes the first <c>__odo</c> occurrences' components at a statement (§2023:13.18.38.4 GR8),
    /// all of them at an activation boundary ("the maximum length is used", §2023:14.8.2.2), and a receiver takes every
    /// occurrence it has from whatever the carrier holds - the ones past the carried components are the
    /// §2023:14.9.25.4 GR9b excess part.
    /// A member holding USAGE BIT items composes on the first arm too: its OCCURS DEPENDING table is
    /// counted in BITS (§2023:8.5.1.6.3), and its current image is the ceiling of those bits in characters
    /// (<c>OdoModel.GeometryOf</c>, the unit the composer reads). A member that CONTINUES a same-level bit run (an
    /// OCCURS DEPENDING bit table directly after a bit item) composes there too: its characters are the run's, so the
    /// composer classifies it at the run's leading field and measures the table from the run's first bit
    /// (<c>OdoModel.FixedImageTail</c>).</summary>
    private static bool CurrentExtentComposes(DataItem c, bool transfer) =>
        (transfer ? c.TransferImageCapable : c.IsImageCapable)
        || (c.IsDynamicLength && c.IsElementary)
          || (c.IsDynamicTable && !HasOdoOnOrBeneath(c)
              && ((transfer ? c.ElementTransferImageCapable : c.ElementImageCapable) || c.ComposesCurrentExtent(transfer)))
          || (c.IsGroup && !c.IsDynamicTable && c.Occurs is null && c.ComposesCurrentExtent(transfer))
          || (c.IsGroup && !c.IsDynamicTable && c.Occurs is not null && c.OccursSpec?.DependingOperand is null
              && !HasOdoOnOrBeneath(c) && c.ComposesCurrentExtent(transfer))
          || (c.IsGroup && !c.IsDynamicTable && c.OccursSpec?.DependingOperand is not null
              && !HasOdoBeneath(c) && c.ComposesCurrentExtent(transfer));

    /// <summary>The OCCURS DEPENDING table that is <paramref name="c"/> itself or lies beneath it (<see cref="OdoTableBeneath"/>),
    /// or null.</summary>
    internal static DataItem? OdoTableOnOrBeneath(DataItem c) =>
        c.OccursSpec?.DependingOperand is not null ? c : OdoTableBeneath(c);

    /// <summary>⛔ THE ONE WALK TO THE OCCURS DEPENDING TABLE BENEATH A GROUP: the first occurs-depending table
    /// among <paramref name="g"/>'s STRICT subordinates in the order written, REDEFINES subtrees aside, or null; every other
    /// question about it (<see cref="OdoTableOnOrBeneath"/>, <see cref="HasOdoBeneath"/>, <see cref="HasOdoOnOrBeneath"/>) is
    /// this walk. A first match is exact: §2023:13.18.38.3 SR22 lets an occurs-depending subject be followed within its record only
    /// by entries subordinate to it, so at most one such table lies on any group's chain and it is the TRAILING storage of every
    /// group that contains it — the fact the current-extent composer's character-prefix law and <c>OdoModel.GeometryOf</c> rest on.
    /// A redefinition is skipped because §2023:13.18.44.3 SR5 refuses an occurs-depending table in either the original definition
    /// or the redefinition (COBOL0855), so on a program that compiles no table lies there. Three more walks once answered this —
    /// two of them stepped into a redefinition and this one did not, so one record had two answers.</summary>
    internal static DataItem? OdoTableBeneath(DataItem g)
    {
        if (!g.IsGroup) return null;
        foreach (var m in g.StorageChildren)
            if (OdoTableOnOrBeneath(m) is { } table) return table;
        return null;
    }

    /// <summary>⛔ THE ONE "can this item cross an activation boundary as an image?" predicate:
    /// a fixed-length group through its <c>AsImage</c>/<c>FromImage</c> record codec, a variable-length group
    /// through its <c>AsVarImage</c>/<c>FromVarImage</c> current-extent codec. §2023:14.8.2.2 / §2023:14.8.3.2 admit BOTH
    /// (the second subject to §2023:8.5.1.12 compatibility — <see cref="VariableLengthCompatibility"/>), so a screen
    /// that asks only <see cref="IsImageCapable"/> rejects legal source; every CALL / INVOKE / RETURNING screen
    /// and emit guard asks THIS.</summary>
    public bool BoundaryImageCapable => IsImageCapable || CurrentExtentImageCapable;

    /// <summary>§2023:8.5.1.12 — a variable-length group has a dynamic-length elementary item or a dynamic-capacity table
    /// as a subordinate (at any depth). THE one walk (it lives here, not in the reference resolver, so the
    /// model-layer readers — this class, <see cref="FileModel"/>, <see cref="RecordLayout"/> — never ask a binder type).</summary>
    internal static bool HasVariableLengthSubordinate(DataItem group)
    {
        foreach (var c in group.Children)
            if (c.IsDynamicLength || c.IsDynamicTable || (c.IsGroup && HasVariableLengthSubordinate(c))) return true;
        return false;
    }

    /// <summary>⛔ THE ONE "was a description in this item refused?" walk: <paramref name="item"/> or an entry subordinate to it
    /// (at any depth) is bound as the recovery profile a refused PICTURE or USAGE leaves (<see cref="PicInfo.IsRecovery"/>).
    /// Such an item has no size the program declared — the profile's length is a storage placeholder, one position when the
    /// PICTURE gave nothing usable (<c>PIC X(0)</c>, a PICTURE past the implementor's limit) — and a group that contains one
    /// has none either, so every rule that measures a size (a reference modification's range, a VALUE literal against its
    /// group, a REDEFINES storage area, a STRING pointer's capacity, the sizes of an external record) stands down for it: the
    /// refusal at the entry is the one diagnostic (kb/Work PB7383).</summary>
    internal static bool HasRefusedDescription(DataItem item)
    {
        if (item.Pic is { IsRecovery: true }) return true;
        foreach (var c in item.Children)
            if (HasRefusedDescription(c)) return true;
        return false;
    }

    /// <summary>An OCCURS DEPENDING clause on <paramref name="c"/> itself or any subordinate — the shape the
    /// current-extent composer must classify (see <see cref="CurrentExtentImageCapable"/>). The composer screens
    /// MEMBERS, where the clause may sit on the member itself; <see cref="HasOdoBeneath"/> is the question about a
    /// group's own subordinates.</summary>
    internal static bool HasOdoOnOrBeneath(DataItem c) => OdoTableOnOrBeneath(c) is not null;

    /// <summary>An OCCURS DEPENDING clause on a SUBORDINATE of <paramref name="g"/> at any depth, REDEFINES subtrees
    /// aside - NOT on <paramref name="g"/> itself. Its extent varies at run time (§2023:8.5.1.8), so a group struct whose
    /// subordinates hold one takes the table's current count (<c>__odo</c>) in its current-extent methods; a group
    /// that is itself the table (a struct of one OCCURRENCE) does not. THE one definition (the intrinsic binder's
    /// LENGTH builder asks it too), over the one walk <see cref="OdoTableBeneath"/>.</summary>
    internal static bool HasOdoBeneath(DataItem g) => OdoTableBeneath(g) is not null;

    /// <summary>The character width of this item's image — meaningful for an <see cref="IsCharacterImage"/> item. For a
    /// group it is the sum of each child's TOTAL image contribution, i.e. the child's per-occurrence image width × its
    /// fixed-OCCURS count (every OCCURS position is part of the group image, ISO §2023:14.9). A numeric-DISPLAY leaf's image
    /// is its digit count plus a separate-sign character when SIGN IS SEPARATE (ISO §2023:13.18.52); an over-punched sign
    /// occupies no extra position. (This is the per-occurrence width of THIS item; a parent multiplies by THIS item's
    /// own OCCURS count.)
    /// <para>⛔ A group's unit is its class's: an ALPHANUMERIC group counts a national position as the
    /// <c>NationalImage.BytesPerNational</c> storage characters it occupies, a <c>GROUP-USAGE NATIONAL</c> group counts
    /// national positions (§2023:13.18.29.4 GR2b). The rule — redefining children, the bit walk, the national unit — is
    /// written ONCE, in <see cref="RecordLayout.ImageWidth"/>; this member is that answer.</para></summary>
    public int ImageWidth => RecordLayout.ImageWidth(this);

    /// <summary>⛔ <b>ISO §2023:8.5.4's STEM, AS A STRUCTURE</b> — "A zero-length item is a data item or a literal
    /// whose minimum length is zero and whose length at runtime is zero." This is the FIRST half, the only half
    /// a description can answer; the second is a run-time test the emitter writes.
    /// <para>The clause then enumerates nine shapes, four of which are GROUPS — item 1 "a group data item
    /// containing only an occurs-depending table in which the number of occurrences is zero", item 2 "a group
    /// data item containing only a subordinate zero-length item", item 5 a zero-character-position
    /// variable-length record, item 7 "a variable-length group containing only dynamic-capacity tables each of
    /// whose current capacity is zero". They are not four cases: they are the ONE sum below reaching zero, which
    /// is why this is written as the recurrence and not as four predicates (CLAUDE.md rule 5 — the shape that
    /// makes the next case automatic). <c>ZeroLengthItemDriftTests</c> pins each of the enumerated shapes
    /// against it.</para>
    /// <para>It mirrors <see cref="ImageWidth"/> exactly — the same non-redefining children (§2023:13.18.44: a
    /// redefining child occupies no new storage), the same per-child occurrence multiplier — except that the
    /// multiplier is the MINIMUM occurrence count: integer-1 of an <c>OCCURS … DEPENDING</c> (§2023:13.18.38.3 SR16
    /// allows 0) and zero for a DYNAMIC-capacity table (§2023:8.5.1.9 — its current capacity starts at zero).</para></summary>
    public bool MinimumLengthIsZero =>
        // §2023:8.5.4 items 3 and 4 — an ANY LENGTH or DYNAMIC LENGTH item has no minimum length of its own
        // (§2023:8.5.1.10; §2023:13.18.2.4 GR1 makes an ANY LENGTH item the activating argument's length).
        IsDynamicLength || IsAnyLength
        || (IsElementary ? ElementaryImageWidth == 0
            : StorageChildren
                      .All(c => c.MinimumOccurrences == 0 || c.MinimumLengthIsZero));

    /// <summary>⛔ THE ONE "fewest occurrences this entry can have at run time" — integer-1 of a Format-2
    /// <c>OCCURS … DEPENDING ON</c> (ISO §2023:13.18.38.3 SR16 permits zero), the MINIMUM CAPACITY of a Format-4
    /// DYNAMIC-capacity table (§2023:13.18.38.4 GR16: "Integer-4 is the minimum capacity of the table. If integer-4
    /// is absent, a value of zero is assumed for it" — the binder stores it as <see cref="OccursSpec.Min"/>), and
    /// the fixed count otherwise. Read by <see cref="MinimumLengthIsZero"/> and by the §2023:13.18.43.4 GR8a
    /// minimum record size (<c>RecordLayout.MinRecordSize</c>): <see cref="ImageWidth"/> deliberately uses the
    /// MAXIMUM, because §2023:8.5.1.8 fixes the allocated physical capacity at compile time.</summary>
    internal int MinimumOccurrences =>
        OccursSpec is { DependingOperand: not null } or { IsDynamic: true } ? OccursSpec.Min
        : RecordLayout.Occurrences(this);

    /// <summary>True when this subtree contains a <c>USAGE BIT</c> leaf — the gate that sends a group's width
    /// through the §2023:8.5.1.6.3 bit walk (design D19) instead of the plain character sum. It is the
    /// PROOF that the change is inert for bit-free programs, not an optimization.</summary>
    public bool HasBitDescendant =>
        IsElementary ? BitLayout.IsBitLeaf(this) : Children.Any(c => c.HasBitDescendant);

    /// <summary>The character-image width of an elementary item (digit count + a separate-sign position when present
    /// for a signed numeric; otherwise the PICTURE's character length). A pure DECLARED-shape fact (reads only
    /// <see cref="Pic"/>) — internal so <see cref="Model.RecordLayout"/>'s leaf arm is PHASE-FREE (P5 Step 8:
    /// callable at bind time, before <see cref="Storage"/> exists; the Storage width was built FROM this value and
    /// identity #3 proved them equal corpus-wide).</summary>
    internal int ElementaryImageWidth
    {
        get
        {
            // A DYNAMIC LENGTH item has no fixed character-image width — it contributes no static positions to an
            // enclosing group (§2023:8.5.1.10; its current byte/char length is a runtime value, read via FUNCTION
            // LENGTH/BYTE-LENGTH). Zero keeps the fixed-layout math sound for the standalone-item case.
            if (IsDynamicLength) return 0;
            if (Pic is not { } pic) return 0;
            // D19 — a USAGE BIT leaf OCCUPIES ceil(n/8) character positions, not n. §2023:13.18.60.4 GR5 makes
            // its representation bits; §2023:8.1.2 leaves bits-per-character to the implementor and WiseOwl COBOL pins 8.
            // ⚠ This is its OCCUPANCY, deliberately NOT what FUNCTION LENGTH returns for it: §2023:15.50.4 RV1 gives an
            // elementary bit item its length in BOOLEAN positions (n). The two coincided while USAGE BIT was
            // stored char-per-bit, which is precisely how the defect stayed invisible — they are read from
            // different members now (IntrinsicBinder's r1 arm reads Pic.Length).
            if (pic is { Category: PicCategory.Boolean, Usage: Usage.Bit })
                return BitLayout.Characters(pic.Length);
            if (pic.Category is PicCategory.Numeric)
                // ⛔ ONE WIDTH (V59). An item with a byte form of its own occupies THOSE bytes in the image —
                // BINARY 1-2-4-8-16, PACKED its BCD nibbles — never a byte per decimal digit. Before this, a
                // PIC 9(4) COMP claimed 4 image positions while FUNCTION BYTE-LENGTH reported 2, and §2023:15.14.4
                // GR1 (bytes) and §2023:15.50.4 RV3 (alphanumeric character positions) cannot disagree in a
                // single-byte-character model. The zoned form's digit run IS its byte form, so it stays digits
                // plus a SIGN SEPARATE position (§2023:13.18.52; a binary item never carries a separate sign).
                return pic.ByteForm is NumericByteForm.Binary or NumericByteForm.Packed
                        or NumericByteForm.PackedNoSign or NumericByteForm.Ieee32 or NumericByteForm.Ieee64
                    ? pic.StorageWidth
                    : pic.ZonedWidth;
            return pic.Length;
        }
    }

    /// <summary>The number of CHARACTER positions this item's DISPLAY-STATEMENT / DEVICE text occupies — digits
    /// plus a SIGN SEPARATE position for a numeric item, else the PICTURE length. DISTINCT from
    /// <see cref="ImageWidth"/> for exactly the items V59 separated: a <c>PIC 9(4) COMP</c> occupies TWO bytes in
    /// a record and prints FOUR digits, because §2023:14.9.13 DISPLAY transfers the operand's VALUE (a numeric operand
    /// is treated as though moved to an alphanumeric item, §2023:14.9.25.4 GR6) while §2023:15.50.4 RV3 counts the
    /// character positions it OCCUPIES. Read by the text-facing surfaces only — ACCEPT's device window, DISPLAY's
    /// fit, and the Report Writer's print columns (§2023:13.18.14.4 GR9); every storage/record surface uses
    /// <see cref="ImageWidth"/>.</summary>
    public int DisplayTextWidth =>
        IsElementary && Pic is { } pic
            ? DisplayTextWidthOf(pic)
            : ImageWidth;   // a group prints its image (its leaves' storage): §2023:8.5.2.1 gives an
                            // alphanumeric group class and category alphanumeric and a usage of display, so its
                            // character positions ARE its leaves' stored representations

    /// <summary>The ELEMENTARY half of <see cref="DisplayTextWidth"/>, as a function of the PICTURE alone — so a
    /// caller holding a <see cref="PicInfo"/> with no item yet (the report-writer §2023:13.18.38.3 SR26 overlap test,
    /// which measures a repeating entry's width before the synthetic print item exists) asks the ONE rule rather
    /// than restating it.</summary>
    public static int DisplayTextWidthOf(PicInfo pic)
        => pic.Category is PicCategory.Numeric ? pic.ZonedWidth : pic.Length;

    /// <summary>The item's size in BYTES — the FUNCTION BYTE-LENGTH (§2023:15.14) authority (the D7 byte-vs-position
    /// distinction). A group sums each non-redefining child's byte contribution × its own fixed-OCCURS count
    /// (mirroring <see cref="ImageWidth"/>; a REDEFINING child overlays its target and adds no storage,
    /// §2023:13.18.44). Per-usage byte widths are IMPLEMENTOR-DEFINED (§2023:13.18.60.4 GR4/6/7/8/11/12; §2023:8.1.2 even makes
    /// bits-per-byte implementor-specified) — these are WiseOwl COBOL's PINNED, DOCUMENTED widths
    /// (INTRINSICS_DESIGN §BYTE-LENGTH): DISPLAY = 1 byte per character position; a boolean item of
    /// usage DISPLAY (implied by §2023:13.18.60.3 SR13(b) when no USAGE clause is written) = 1 byte per boolean
    /// position, per §2023:13.18.60.4 GR7's "alphanumeric coded character set"; a boolean item of **USAGE BIT** =
    /// <c>ceil(n / 8)</c>, because §2023:13.18.60.4 GR5 says bits SHALL be used and §2023:8.1.2 leaves bits-per-character to
    /// the implementor (WiseOwl COBOL pins 8) — design D19; NATIONAL = 2 bytes per position (UTF-16,
    /// D-N1/D-N3); BINARY/COMP-5/PACKED/BINARY-CHAR..DOUBLE =
    /// their <see cref="Model.PicInfo.StorageWidth"/>; COMP-1/FLOAT-SHORT = 4, COMP-2/FLOAT-LONG/-EXTENDED = 8
    /// (the .NET Single/Double carriers); INDEX / POINTER / PROGRAM-POINTER / FUNCTION-POINTER / OBJECT REFERENCE
    /// = 8 (the 64-bit managed carrier). WiseOwl COBOL has no SYNCHRONIZED physical padding, so a group carries no
    /// implicit-filler bytes (§2023:15.14.4 RV3 is satisfied vacuously).</summary>
    /// <remarks>The rule is <see cref="RecordLayout.ExactByteWidth"/>, the one size computation, in 64 bits, narrowed by
    /// <see cref="RecordLayout.ItemSize"/>: a no-THROUGH level-66 alias of a GROUP item is as wide as the group it
    /// renames (§2023:13.18.45.4 GR1), a bit-bearing subtree is LAID OUT, not summed (D19), and any other group sums its storage
    /// children's bytes times their occurrences.</remarks>
    public int ByteWidth => RecordLayout.ItemSize(RecordLayout.ExactByteWidth(this));

    /// <summary>The byte width this implementation gives every pointer-class and object-reference item — USAGE
    /// POINTER, PROGRAM-POINTER, FUNCTION-POINTER, OBJECT REFERENCE (§2023:13.18.60.4 GR23, GR24 and GR26 leave each
    /// pointer's "alignment, size, and representation" to the implementor) — and so the width of the unique pointer
    /// item an address-identifier creates
    /// (§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1), which the LENGTH / BYTE-LENGTH folds read.</summary>
    internal const int PointerByteWidth = 8;

    /// <summary>An elementary item's byte width — the per-usage pinned widths documented on <see cref="ByteWidth"/>.</summary>
    internal int ElementaryByteWidth
    {
        get
        {
            if (Pic is not { } pic) return 0;
            return pic.Usage switch
            {
                // One width authority: PicInfo.StorageWidth carries every pinned representation's width —
                // radix-2/BCD (V59) and the IEEE interchange forms alike.
                Usage.Binary or Usage.Computational or Usage.Comp5 or Usage.Packed or Usage.BinaryChar or Usage.BinaryShort
                    or Usage.BinaryLong or Usage.BinaryDouble
                    or Usage.Float or Usage.FloatShort or Usage.FloatBinary32
                    or Usage.Double or Usage.FloatLong or Usage.FloatExtended or Usage.FloatBinary64
                    or Usage.Index   // R40: the 8-byte occurrence-number image — one width authority
                    => pic.StorageWidth,
                // The processor-dependent non-support formats (rejected at ParseUsage, COBOL1564) — their pinned
                // ISO/IEC 60559 byte widths, so a BYTE-LENGTH fold under an already-errored compile is not off by 1x.
                Usage.FloatBinary128 or Usage.FloatDecimal34 => 16,   // binary128 / decimal128 = 16 bytes
                Usage.FloatDecimal16 => 8,                            // decimal64 = 8 bytes
                Usage.Pointer or Usage.ProgramPointer or Usage.FunctionPointer
                    or Usage.ObjectReference or Usage.MessageTag => PointerByteWidth,   // DOC-A.1-212: the slot rule, 8
                Usage.National => RecordLayout.ItemSize(RecordLayout.Product(pic.BytesPerPosition, ElementaryImageWidth)),   // UTF-16, D-N1/D-N3 — the ONE unit reader
                _ => ElementaryImageWidth,                       // DISPLAY / BIT: 1 byte per character/boolean position
            };
        }
    }

    /// <summary>⛔ THE ONE CARRIER DECISION'S ITEM HALF: true when this ELEMENTARY item (one occurrence of
    /// it) is held in a C# <see cref="string"/> — its PICTURE/USAGE is a string carrier (<see cref="PicInfo.IsStringCarrier"/>:
    /// alphanumeric, numeric-edited, national, boolean) or it is a numeric leaf the binder stores as its character image
    /// (<see cref="StoreAsImage"/>). <see cref="Carrier"/> answers <see cref="CarrierKind.String"/> for an elementary item exactly when
    /// this is true, and every "is this leaf string-carried" consumer (the character-image codec, the activation-boundary
    /// crossing form, the CALL marshaling, the group VALUE distribution) reads it, keeping only its own extra arms (a group,
    /// a REDEFINES view, a character-form numeric). A group answers false: it is carried as its record struct.</summary>
    public bool IsStringCarrier => IsElementary && (StoreAsImage || Pic is { IsStringCarrier: true });

    /// <summary>The carrier of a single occurrence of this ELEMENTARY item (kb/Work PB6849): <see cref="CarrierKind.String"/> for an
    /// <see cref="IsStringCarrier"/> leaf, <see cref="CarrierKind.ExactValue"/> for an intermediate that <see cref="HoldsExactValue"/>, else its picture's carrier, and <see cref="CarrierKind.Unstored"/> for a group (carried as
    /// its record struct, <see cref="StructName"/>) and for a description with no picture.</summary>
    public Carrier Carrier => IsGroup ? Carrier.Unstored : HoldsExactValue ? Carrier.ExactValue : IsStringCarrier ? Carrier.String : Pic?.Carrier ?? Carrier.Unstored;

    /// <summary>The type the listing's data map names for this item's field: the type of one occurrence (a group's record-struct
    /// name, else <see cref="Carrier"/>'s <see cref="Model.Carrier.KeyText"/>), as an array for a fixed OCCURS table, and for a table
    /// of dynamic capacity the COBOL fact, a dynamic table of that type, never the runtime's generic class that holds it (the map's OCCURS DYNAMIC phrases say the rest).</summary>
    public string ListedFieldType
    {
        get
        {
            string element = IsGroup ? StructName : Carrier.KeyText;
            return IsDynamicTable ? $"dynamic table of {element}" : Occurs is not null ? element + "[]" : element;
        }
    }

    /// <summary>
    /// Convert a COBOL word (or another name, such as an assembly simple name) to the BASE of a CLR name, the same for
    /// every backend: <see cref="IdentifierCharacters"/>, then a leading character an identifier cannot start with (a
    /// digit) gets an underscore prefix. The result may spell a C# keyword (<c>int</c>): a name a module declares is
    /// <see cref="CsNames.Allocate"/>d from it in a scope that refuses one, and the base is a valid
    /// identifier part, so a prefix or suffix joined to it (<c>_redef_</c>, <c>_Record</c>) never breaks it — no
    /// <c>@</c> escape is appended, which would make <c>_redef_@int</c>.
    /// </summary>
    public static string Sanitize(string cobolName)
    {
        string s = IdentifierCharacters(cobolName);
        return s.Length == 0 || !CsNames.IsIdentifierStartCharacter(s[0]) ? "_" + s : s;
    }

    /// <summary>The C# identifier of a COBOL word whose IDENTITY is the word — a class, interface, method, property,
    /// program or formal, where two spellings of one word name one thing (§2023:8.1.3.2 GR3 and GR4 b), the Annex C fold):
    /// <see cref="Sanitize"/> of the word's one upper-case spelling, <see cref="CobolNames.UpperFold"/>. The host's <c>ToUpperInvariant</c> would give an extended letter's lowercase spelling a second
    /// identifier, and at COBOL 2023 would give two different words (dotless i, final sigma) one.</summary>
    public static string WordIdentifier(string cobolWord) => Sanitize(CobolNames.UpperFold(cobolWord));

    /// <summary>The characters of a COBOL word as C# identifier characters, by an INJECTIVE mapping: two
    /// different words never give one identifier, so <c>METHOD-ID. A-B</c> and <c>METHOD-ID. A_B</c> (two COBOL words
    /// since the underscore joined the word characters; ISO §2023:8.3.2.1) are two C# members, and modules <c>PAY-ROLL</c> and
    /// <c>PAY_ROLL</c> two namespaces. The mapping, character by character:
    /// <list type="bullet">
    ///   <item>a hyphen is an underscore, the common case, so the generated program reads like its source — except a
    ///     hyphen that is the FIRST character or is followed by a lowercase <c>u</c>, which is escaped like the next
    ///     item (a COBOL word never begins with a hyphen, §2023:8.3.2.1, and an upper-folded word has no lowercase <c>u</c>;
    ///     a name kept as written, such as a lowercase data or paragraph name, does: <c>ws-user</c> is
    ///     <c>ws_u002D_user</c>, and so are the non-word strings <see cref="Sanitize"/> also maps, such as an assembly
    ///     name);</item>
    ///   <item>an underscore, and any character a C# identifier cannot hold, is written <c>_uXXXX_</c> by its code point
    ///     (upper-case hex): an extended letter of Annex B that C# does not accept (KATAKANA MIDDLE DOT U+30FB, a
    ///     supplementary-plane letter, whose surrogates Roslyn refuses in an identifier);</item>
    ///   <item>every other character is kept as written.</item>
    /// </list>
    /// So an underscore in the output is either a hyphen (never followed by <c>u</c>) or opens an escape (always followed
    /// by <c>u</c>, whose upper-case hex ends at the next underscore), and the input can be read back: the mapping is
    /// injective, which <c>IdentifierInjectivityTests</c> pins.</summary>
    public static string IdentifierCharacters(string cobolName)
    {
        System.Text.StringBuilder? sb = null;
        for (int i = 0; i < cobolName.Length; i++)
        {
            char c = cobolName[i];
            bool plainHyphen = c == '-' && i > 0 && (i + 1 == cobolName.Length || cobolName[i + 1] != 'u');
            if (plainHyphen || c == '_' || c == '-' || !CsNames.IsIdentifierPartCharacter(c))
            {
                sb ??= new System.Text.StringBuilder(cobolName.Length + 8).Append(cobolName, 0, i);
                if (plainHyphen) { sb.Append('_'); continue; }
                bool pair = char.IsHighSurrogate(c) && i + 1 < cobolName.Length && char.IsLowSurrogate(cobolName[i + 1]);
                int cp = pair ? char.ConvertToUtf32(c, cobolName[++i]) : c;
                sb.Append("_u").Append(cp.ToString("X4")).Append('_');
            }
            else sb?.Append(c);
        }
        return sb?.ToString() ?? cobolName;
    }
}
