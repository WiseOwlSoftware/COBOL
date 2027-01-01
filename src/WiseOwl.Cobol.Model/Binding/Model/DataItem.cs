// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// A bound DATA DIVISION item: a node in the record tree. Elementary items (<see cref="Pic"/> non-null) become
/// native C# fields; group items (children, no PIC) become nested <c>record struct</c> types. There is no byte
/// offset or storage length: the .NET type is the storage.
/// <para>A property that holds an operand or an effect of a data description clause is copied by that clause's copier
/// (<c>DescriptionCopier</c>), so that the subject of a TYPE or SAME AS clause, a subordinate that either reproduces and a compiler temporary
/// have it. No other property is copied: the copy has its own identity and its own place, and what a pass resolves or computes for an item
/// is resolved or computed for the copy where it stands.</para>
/// <para>This type holds what the entry says and what one of its own fields answers. A question that walks the tree is
/// <see cref="RecordTree"/>'s; an item's sizes (<see cref="DataItemLayout"/>), its character images
/// (<see cref="ImageCapability"/>) and its external side (<see cref="ExternalItem"/>) are extension members, so they read as
/// the item's own.</para>
/// </summary>
public sealed class DataItem
{
    /// <summary>The COBOL level number (01, 05, 66, 77, …). A level-66 entry is an item with <see cref="Renames"/> set; a level-88
    /// entry is no item but a condition on its conditional variable (<see cref="Own88s"/>).</summary>
    public required int Level { get; init; }

    /// <summary>The entry was written with a number that is no level-number (<c>LevelNumberCst.IsLevelNumber</c>; COBOL1746), so
    /// <see cref="Level"/> is the place <c>DataEntryBinder.BindEntries</c> gave it and not one the program stated: no rule about level-numbers, and no
    /// rule about the description the entry lacks, is asked of it.</summary>
    public bool LevelRefused { get; init; }

    /// <summary>A rule refused a description its clauses, or its place in the record, contradict: a PICTURE beside a usage that has none, a PICTURE
    /// and subordinate entries, a SIGN or JUSTIFIED clause its PICTURE has no use for. Which of the two the program meant is not known, so the
    /// item is described as little as one whose PICTURE was refused (<see cref="IsUndescribed"/>).</summary>
    public bool DescriptionRefused { get; set; }

    /// <summary>The one "does anything say what this item is?" question a reference and a clause that names the item ask: its description was refused, and
    /// the report at the entry is the one diagnostic of everything that follows from it.</summary>
    public bool IsUndescribed => DescriptionRefused || Pic is { IsPlaceholder: true };

    /// <summary>The OCCURS clause of this entry was refused, by its placement (§2023:13.18.38.3 SR1) or because its number of occurrences is none,
    /// so the item is bound as no table, and whether it is one is not known (<see cref="OccurrencesUndecidedBy"/>).</summary>
    public bool OccursRefused { get; set; }

    /// <summary>The refused entry, this one or one it is subordinate to, that leaves open how many subscripts a reference to this item has: an entry with
    /// a refused OCCURS clause, or an elementary entry whose refused level-number leaves open which group it belongs to. Null when the
    /// number is known. A rule about the subscripts of a reference asks this before it finds the reference wrong.</summary>
    public DataItem? OccurrencesUndecidedBy
    {
        get
        {
            for (DataItem? x = this; x is not null; x = x.Parent)
                if (x.OccursRefused || x is { LevelRefused: true, Pic: not null }) return x;
            return null;
        }
    }

    /// <summary>
    /// A globally-unique id assigned at bind time. It backs the collision-free names for an item's
    /// <c>record struct</c> type (<see cref="StructName"/>) and its numeric profile field (<see cref="ProfileName"/>):
    /// two distinct groups both named <c>REC</c>, or two leaves both named <c>NUM</c> in different groups, would
    /// otherwise collide. (The member/field name, <see cref="ClrName"/>, only needs to be unique within its struct.)
    /// </summary>
    public ItemUid Uid { get; set; }

    /// <summary>The original COBOL data-name, or <see langword="null"/> for <c>FILLER</c>.</summary>
    public string? CobolName { get; init; }

    /// <summary><see cref="CobolName"/> as the declaring token wrote it, which a listing prints (<see cref="CobolName"/> is the lexer's
    /// edition spelling, <c>CobolNames.EditionSpelling</c>, the one comparer's key); null when the word is written as it is spelled, and for
    /// an item no token declares. A compiler temporary carries the identifier it stands for, as the source writes it
    /// (<c>CompilerTemps.Create</c>).</summary>
    public string? WrittenName { get; init; }

    /// <summary>The name a diagnostic prints for this item: the declaring token's spelling (<see cref="WrittenName"/>), else <see cref="CobolName"/>, else <c>FILLER</c>.
    /// The one reader of an item's own name for message text; <see cref="CobolName"/> is the comparison spelling and, at 2002, may be a stand-in.</summary>
    public string DisplayName => WrittenName ?? CobolName ?? "FILLER";

    /// <summary>The CLR name of this item's member or field, the same for every backend: <see cref="CsNames.Allocate"/>d at bind time in the item's scope (its group's
    /// record struct, or the program class for a root), so it is unique there and never a C# keyword.
    /// <para>It is a name, never an access expression, for every item: a carrier-resident formal
    /// keeps its own name, and the carrier its storage is reached through is <see cref="ResidentCarrier"/>.</para></summary>
    public required string ClrName { get; set; }

    /// <summary>The analyzed PICTURE/USAGE for an elementary item; <see langword="null"/> for a group.</summary>
    public PicInfo? Pic { get; set; }

    /// <summary>The prototype a restricted program- or function-pointer's <see cref="PicInfo.RestrictedPrototypeName"/>
    /// resolves to through the unit's prototype tables (its namespace, externalized name and signature) set post-build by <c>DataBinder.ResolveRestrictedPrototypes</c>, for every forest of the group before any
    /// pointer is stamped with what it may contain (<see cref="PointerRestrictionIdentity"/>), because a signature's identity
    /// describes its pointer formals by the externalized names of the prototypes they name. Null for a name the tables do
    /// not hold, for an unrestricted pointer and for every other item.</summary>
    internal RestrictedPrototype? RestrictedPrototype { get; set; }

    /// <summary>What a restricted program- or function-pointer may contain: the identity of its
    /// <see cref="RestrictedPrototype"/>'s signature, set post-build by <c>PrototypeSignatures.StampContentRestrictions</c>
    /// once every forest's <see cref="RestrictedPrototype"/> is resolved. ISO §2023:13.18.60.4 GR25 / GR26 bound such a pointer's
    /// contents by signature
    /// ("shall contain only … the address of a program with the same signature as that identified by the specified
    /// program-prototype-name"), so two pointers restricted to two differently named prototypes of one signature hold the
    /// same set of values and a SET between them is valid (§2023:14.9.39.3 SR20 / SR22). It is not the pointer's type: §2023:14.8.2.3.2's
    /// "of the same type" and the clause identity of §2023:9.3.6 3) e) / §2023:14.8.3.3 compare the TO phrase by the prototype it
    /// names (<c>PointerRestrictions.NamedRestriction</c>).
    /// Read only through <c>PointerRestrictions.SignatureRestriction</c>. It lives here and not on <see cref="PicInfo"/>
    /// so that the PICTURE profile's record text (the §2023:8.5.3.1 same-type key) does not change with the stamping
    /// state. Null before resolution, for an unrestricted pointer and for every non-pointer item.</summary>
    public string? PointerRestrictionIdentity { get; set; }

    /// <summary>GROUP-USAGE (ISO §2023:13.18.29), <see cref="Model.GroupUsage.None"/>
    /// for an ordinary (alphanumeric) group (GR3); Bit / National for a declared bit / national group AND for every
    /// group subordinate to one (SR2/SR3 "explicitly or implicitly", propagated by <c>DescriptionInheritance.UsageInheritanceWalk</c>,
    /// the usage-inheritance walk). Never set on an elementary item.</summary>
    public GroupUsage GroupUsage { get; set; }

    /// <summary>The §2023:13.18.29.4 GR1b/GR2b as-if picture of a bit / national group, "treated as though it were an
    /// elementary data item of usage bit and class and category boolean described with PICTURE 1(m), where m is
    /// the bit length of the group" / "of usage national … PICTURE N(m), where m is the length of the group",
    /// null for every other item. m is the group's bit extent (the §2023:8.5.1.6.3 walk without the trailing filler,
    /// whose NOTE excludes "a record that is entirely a bit group") or its national positions (<see cref="DataItemLayout.extension(DataItem).ImageWidth"/>
    /// of a national group counts national positions, only an enclosing alphanumeric group doubles them to the
    /// storage characters they occupy). A pure function of the children, exactly as the width members are.</summary>
    public PicInfo? AsIfPic => Renames is { IsAlias: true, From: { } renamed } ? renamed.AsIfPic   // §2023:13.18.45.4 GR1: all of data-name-2's attributes
        : GroupUsage switch
    {
        GroupUsage.Bit => new PicInfo(PicCategory.Boolean, Usage.Bit, BitLayout.ExtentBits(this), Digits: 0, Scale: 0, Signed: false),
        GroupUsage.National => new PicInfo(PicCategory.National, Usage.National, this.ImageWidth, Digits: 0, Scale: 0, Signed: false),
        _ => null,
    };

    /// <summary>The one reader for an item's operand category: its own PICTURE for an elementary item, the
    /// as-if picture for a bit / national group, null for an alphanumeric group. Every site that decides class,
    /// category, a Table 16 row, LENGTH positions, ref-mod admissibility, comparison class or string-operand-ness
    /// reads this (never <see cref="Pic"/> guarded by <see cref="IsGroup"/>) so a GROUP-USAGE group is a boolean /
    /// national operand everywhere at once. The structural predicates (<see cref="IsGroup"/>, <see cref="IsElementary"/>,
    /// <see cref="Children"/>) keep their meaning: the group is still laid out, imaged, initialized and walked as
    /// a group.</summary>
    public PicInfo? OperandPic => Pic ?? AsIfPic;

    /// <summary>A group that operates as an elementary boolean / national item: GR1b/GR2b (a bit / national group);
    /// false for an alphanumeric group and for every elementary item. The MOVE classifier's, the emitter's and the
    /// comparison's "is this a group operation?" test is <c>IsGroup &amp;&amp; !IsAsIfElementary</c>.</summary>
    public bool IsAsIfElementary => Renames is { IsAlias: true, From: { } renamed } ? renamed.IsAsIfElementary   // GR1: the no-THROUGH alias of a bit / national group is one
        : Pic is null && GroupUsage is not GroupUsage.None;

    /// <summary>One answer to "is this a group operation?": a group that is not a bit / national group acting
    /// as an elementary item (<see cref="IsAsIfElementary"/>) - the receiver or sender of §2023:14.9.25.4 GR4's unconverted group
    /// move, and the formal a BY CONTENT value crosses into as that move (CALL, INVOKE and the binder that routes them).</summary>
    public bool IsPlainGroup => IsGroup && !IsAsIfElementary;

    /// <summary>The deferred adjudication mark of a PICTURE-less <c>USAGE NATIONAL</c>/<c>BIT</c> entry
    /// (ISO §2023:13.18.60.4): whether it is a legal GROUP header (the usage sheds to subordinates, GR1) or an illegal
    /// picture-less elementary item (COBOL0881) is unknowable until the forest is complete,
    /// <c>DataEntryBinder.BindEntry</c> writes it, <c>DescriptionInheritance.UsageInheritanceWalk</c> adjudicates and clears it
    /// (<see cref="Pic"/> stays null meanwhile, never a sentinel shape).</summary>
    public PicPending Pending { get; set; }

    /// <summary>This entry's own SIGN clause (ISO §2023:13.18.52), or <see langword="null"/> when none, captured even on
    /// a group item: a group-level SIGN applies to every subordinate signed numeric DISPLAY item, nearest enclosing
    /// clause winning (GR1-3, applied by the binder's post-build inheritance pass). Settable (not init-only) for
    /// one additional writer: the <c>ExpandTypes</c> description copy (a TYPE / SAME AS subject assumes the
    /// template's / data-name-1's description, §2023:13.18.58.4 GR3 / §2023:13.18.49.4 GR1+GR5).</summary>
    public SignSpec? OwnSign { get; set; }

    /// <summary>This entry's own USAGE keyword (ISO §2023:13.18.60), or <see langword="null"/> when none, captured even
    /// on a group item: a group-level USAGE applies to every elementary item subordinate to it (GR1; NC107A's
    /// <c>01 U9 USAGE COMPUTATIONAL</c> makes the PICTURE-only U10 binary). Applied by the binder's post-build
    /// <c>UsageInheritancePass</c>. Settable for the <c>ExpandTypes</c> description copy (§2023:13.18.58.4 GR3 /
    /// §2023:13.18.49.4 GR1+GR3).</summary>
    public Usage? OwnUsage { get; set; }

    /// <summary>The usage word this entry writes is one no edition defines (<c>UNSIGNED-INT</c>, <c>COMP-X</c>, <c>PROCEDURE-POINTER</c>): an extension of every
    /// edition, not a construct of the edition that introduced the standard's word for the same usage.</summary>
    public bool OwnUsageIsNonstandard { get; set; }

    /// <summary><see cref="OwnUsageIsNonstandard"/> of the entry this item has its usage from: its own, else the nearest group's (§2023:13.18.60.4 GR1).</summary>
    public bool UsageIsNonstandard
    {
        get
        {
            for (var entry = this; entry is not null; entry = entry.Parent)
                if (entry.OwnUsage is not null) return entry.OwnUsageIsNonstandard;
            return false;
        }
    }

    /// <summary>This entry's own USAGE clause carried the <c>WITH NO SIGN</c> phrase (ISO §2023:13.18.60.2,
    /// <c>PACKED-DECIMAL [ WITH NO SIGN ]</c>), or <see langword="false"/> when it did not, captured even on a
    /// group item, for the same reason <see cref="OwnUsage"/> is: the phrase is part of the USAGE clause, and
    /// §2023:13.18.60.4 GR1 applies that clause "only to each elementary item in the group".
    /// <para>The field exists because the phrase cannot be adjudicated at entry bind. Read off the entry's own
    /// <c>usageClause</c> and adjudicated there, where a group header has no PICTURE, the phrase would be dropped: <c>01 GRP USAGE PACKED-DECIMAL WITH NO SIGN.
    /// 05 EG PIC 9(4).</c> would measure 3 bytes (the signed layout) against 2 for the elementary spelling, and
    /// <c>05 W1 PIC S9(4).</c> under the same header would compile clean where §2023:13.18.40.3 SR31 forbids the 'S'.
    /// Carrying the clause fact here lets the one §2023:13.18.60.4 GR1 walk adjudicate both
    /// spellings through one site (<c>DescriptionInheritance.ApplyEffectiveNoSign</c>).</para></summary>
    public bool OwnNoSign { get; set; }

    /// <summary>This entry's <see cref="Pic"/> was synthesized from its usage, not analyzed from a PICTURE
    /// character-string: the entry wrote one of the picture-less usages (<see cref="UsageFamilies.IsPictureless"/>
    /// / ISO §2023:13.16.3 SR8), whose representation the usage alone fixes.
    /// <para>The flag exists because §2023:13.18.60.4 GR1 gives that representation to the elementary items, "not to
    /// the group itself": entry bind cannot yet tell a picture-less elementary item from a group header (the
    /// subordinates are not parsed), so it synthesizes optimistically and <c>UsageInheritancePass</c>
    /// moves the profile DOWN to each picture-less leaf and sheds it from the header once the forest is complete.
    /// Testing for the synthesized shapes by reference identity and by
    /// category/usage patterns would take two hand-written lists that could disagree, so a group-level BINARY-SHORT or FLOAT-LONG
    /// would leave a zero-length leaf (or a group emitted as a scalar <c>float</c>). This flag is the fact itself, so no list
    /// can go stale against it.</para></summary>
    public bool PicIsUsageSynthesized { get; set; }

    /// <summary>True when <see cref="Pic"/> is the PICTURE clause ISO §2023:13.16.3 SR9 implies from the entry's VALUE
    /// literal (<c>SynthesizeImpliedPicturesPass</c>) rather than one the source wrote. The provenance
    /// matters to exactly one family of rules: the §2023:13.18.63.3 SR4/SR5/SR10 size sentences bound a VALUE literal
    /// by "the size indicated by an explicit PICTURE clause", so an implicit picture sets no such bound. It
    /// travels with the PICTURE through a TYPE copy (§2023:13.18.57.4 GR3: "that implicit PICTURE clause becomes part
    /// of the description of the subject of the entry", still implicit) so a TYPE subject's own VALUE over a
    /// VALUE-implied template is screened for its class but not for a size no explicit clause indicated.</summary>
    public bool PicIsValueImplied { get; set; }

    /// <summary>The PICTURE character-string as written (repetition factors already expanded from any integer
    /// constant-name, §2023:13.10.3 SR2), or <see langword="null"/> for an entry with no PICTURE clause. Kept because
    /// a rule about the picture can be violated later than entry bind: §2023:13.18.60.4 GR1 gives an elementary item
    /// the usage its group wrote, and the §2023:13.18.60.3 SR3/SR5/SR12/SR20 screen that then applies has to name the
    /// offending picture in its message exactly as the written-clause spelling does. Travels with a TYPE /
    /// SAME AS description copy, like <see cref="Pic"/> itself.</summary>
    public string? PictureText { get; set; }

    /// <summary>The raw VALUE operand text (e.g. <c>"ABC"</c> or <c>-12.5</c>), or <see langword="null"/> if none.
    /// Settable for the <c>ExpandTypes</c> description copy (a subject's own VALUE wins, §2023:13.18.57.4 GR3;
    /// otherwise the copied description's VALUE applies, §2023:13.18.49.4 GR1, VALUE is not in the exclusion list).</summary>
    public string? RawValue { get; set; }

    /// <summary>The Format 2 (table) VALUE phrases (ISO §2023:13.18.63.2, COBOL-2002): each keys a literal list to an
    /// occurrence range via FROM (subscript-1 …) [TO (subscript-2 …)]. Mutually exclusive with <see cref="RawValue"/>
    /// (the grammar's two arms cannot both match). Null unless the entry carries a table VALUE. Resolved to the
    /// per-occurrence emitter map after the forest is built (dimensions / dynamic expected capacity are known then).</summary>
    public IReadOnlyList<TableValueSpec>? TableValues { get; set; }

    /// <summary>The resolved Format 2 (table) VALUE: the §2023:13.18.63.4 GR12-GR15 subscript-tuple → literal map plus
    /// the OCCURS chain it is keyed by (§2023:13.18.63.3 SR20's order). Set by the <c>ResolveTableValuesPass</c>
    /// pass, which needs the complete forest: an entry's dimensions include every OCCURS clause superordinate to
    /// it (SR18/SR20), and <see cref="Parent"/> is still null while the entry itself binds. Null when the entry
    /// carries no table VALUE or its clause was rejected.</summary>
    public TableValuePlan? TableValuePlan { get; set; }

    /// <summary>True for this item or any item in its subtree carrying a resolved <see cref="TableValuePlan"/>:
    /// set by the same pass, on every ancestor of a plan-carrying entry. It is the emitters' fast path guard,
    /// not a semantic predicate: without a table VALUE below it, an OCCURS entry's occurrences are all identical,
    /// so one element initializer is composed once and repeated (what both lanes always did). With one, each
    /// occurrence is composed against its own subscript tuple.</summary>
    public bool ContainsTableValue { get; set; }

    /// <summary>§2023:13.18.63.4 GR16's INITIAL CAPACITY for this dynamic-capacity table, computed from every Format-2
    /// VALUE clause that applies to it ("If more than one VALUE clause applies, the maximum value thus calculated
    /// becomes the initial capacity", this property is that maximum, accumulated by the resolve pass). Null when
    /// no table VALUE applies, in which case §2023:8.5.1.9.1's FROM (minimum) opens the table.</summary>
    public int? TableValueInitialCapacity { get; set; }

    /// <summary>The one reader for "what literal initializes this item at this occurrence": the Format-1
    /// <see cref="RawValue"/>, which is the same for every occurrence (§2023:13.18.63.4 GR9), or the Format-2 literal
    /// keyed to <paramref name="subs"/> (GR12-GR15). It lives here because the two initializer paths of the lowering ask it
    /// and may not answer differently: <c>DataDivision.ValueInitializer.InitializerFor</c> (the record-struct
    /// fields) and <c>DataDivision.ImageInitializer.ImageInitOf</c> (the character-image backings).
    /// A group subject's answer is its group-level VALUE either way (§2023:13.18.63.3 SR16 carries SR13 onto format 2,
    /// and §2023:13.18.63.4 GR5 initializes the area) so <c>GroupArea.Of</c> reads this too.</summary>
    public string? ValueAt(Subscripts subs) => TableValuePlan is { } plan ? plan.LiteralAt(subs) : RawValue;

    /// <summary>The entry this entry's VALUE clause (<see cref="RawValue"/> or <see cref="TableValues"/>) was
    /// transplanted from, or null when the entry wrote its own or has none: a TYPE template's VALUE assumed by its
    /// reference site (ISO §2023:13.18.57.4 GR1; GR3 gives the subject's own VALUE precedence, hence <c>??=</c>), a
    /// SAME AS target's assumed by its subject (§2023:13.18.49.4 GR1), or a cloned template subtree's member VALUE.
    /// Non-null is "this entry's VALUE is copied".
    ///
    /// <para>The provenance the syntax-rule screens need. A rule whose subject is "an entry that specifies a
    /// VALUE clause" (§2023:13.18.63.3 SR13/SR14) speaks about the entry the programmer wrote: the template is
    /// screened once where it is declared, and re-screening each composed copy reports the identical source
    /// entry once per reference site: `01 A VALUE "ABCD". 05 X PIC 9(4) COMP. 01 B SAME AS A.` would emit
    /// COBOL1702 twice, both anchored at X's one declaration. Without this fact it is unrecoverable at
    /// screen time: the merge has already happened and the text is indistinguishable.</para>
    ///
    /// <para>It is an entry, not a flag. "The source already answered for it" is a statement about
    /// one predicate, and only the source can say whether that predicate held there: §2023:13.18.63.3 SR1 ("shall not
    /// be a strongly-typed group item") is false of a TYPEDEF STRONG template's group, a template is not a typed
    /// item (§2023:8.5.3.1), and becomes true only when a TYPE reference composes it. A flag could only suppress the
    /// screen for every copy; the source lets the screen suppress exactly the copies whose source was already in
    /// violation (<c>CheckGroupValueDeclarationsPass</c>).</para></summary>
    public DataItem? ValueCopiedFrom { get; set; }

    /// <summary>True when this entry carries a TYPEDEF clause: it is a TYPE declaration (a named template; ISO
    /// §2023:13.18.58), allocating no storage. Declared through <c>TypeNames.DeclareType</c> into <c>ForestSlice.TypeDeclarations</c>, kept off
    /// <c>Roots</c>/<c>ByName</c>; its subordinate names are not globally referenceable (GR1).</summary>
    public bool IsTypedef { get; init; }

    /// <summary>True when the TYPEDEF carries STRONG (ISO §2023:13.18.58.2): the declared type is strongly typed, so its
    /// referencing items may interoperate only with the same type (the compile-time §2023:8.5.3.3 checks).</summary>
    public bool TypedefStrong { get; init; }

    /// <summary>The one answer to "is data defined using this TYPE DECLARATION strongly typed?".
    /// A declaration's own STRONG phrase, or, for a declaration whose own description is a TYPE clause
    /// (<c>01 S2 TYPEDEF TYPE S.</c>), the strength that clause composed into it (<see cref="StrongType"/>, set
    /// when the declaration is completed): ISO §2023:13.18.57.4 GR1 makes a TYPE clause's effect "as though the data
    /// description identified by type-name-1 had been coded in place", so data typed through S2 is described with
    /// <c>TYPE S</c>, and §2023:8.5.3.1 makes an item "described with a TYPE clause that references a type declaration
    /// specifying the STRONG phrase" strongly typed. False for an entry that is not a type declaration.</summary>
    public bool DeclaresStrongType => IsTypedef && (TypedefStrong || StrongType);

    /// <summary>"Subordinate to a TYPE DECLARATION that includes the STRONG phrase" - §2023:13.18.60.3 SR14's second arm, and
    /// §2023:13.16.3 SR24g)'s second arm, which are the same words and so are one predicate.
    /// The test is the DECLARATION-side <see cref="DeclaresStrongType"/> of an enclosing TYPEDEF template root, not the
    /// post-expansion <see cref="StrongType"/>: both rules say "subordinate to a type declaration that includes the STRONG
    /// phrase", and screening the template (which <c>DataForests.ConformanceForest</c> visits once and whose clones it
    /// prunes) is what makes this a once-per-source verdict anchored at the entry the programmer wrote. Reading the
    /// post-expansion flag instead would let a weak typedef's pointer member escape at the template and then fire once per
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

    /// <summary>A pointer in a group that is no strongly-typed one, which only a compatibility mode accepts (<c>RelaxedRules.PointerInGroup</c>, §2023:13.18.60.3 SR14):
    /// its eight positions are characters of the group like any other's, so its image is two-way in every statement that takes the group whole. The images of two
    /// pointers are one exactly when they reference one address (<c>PointerImage</c>), so a comparison of the characters compares the pointers.</summary>
    public bool IsPointerOfPlainGroup =>
        Parent is not null && Pic is { Usage: Usage.Pointer or Usage.ProgramPointer or Usage.FunctionPointer } && !IsUnderStrongTypeDeclaration
        && !StrongTypeModel.IsStronglyTyped(this);

    /// <summary>True once any TYPE clause in the source unit (on a storage item or on a member of another type
    /// declaration) references this TYPE declaration: the antecedent of ISO §2023:8.4.2.2.1 SR4's exemption ("Any
    /// other definition of the name is subordinate to a type declaration entry for which the type-name is not
    /// referenced in any TYPE clause in the source unit"). Written by <c>ExpandTypesPass.Run</c>
    /// of the element that declares it, from its own TYPE clauses and those of the programs it contains.</summary>
    public bool ReferencedByTypeClause { get; set; }

    /// <summary>The entry a TYPE / SAME AS copy reproduced this subordinate from (<c>TypeExpansion.CloneItem</c>, and
    /// <c>TypeExpansion.CloneRenamesOnto</c> for a level-66 entry of the type), or null for a written entry. Followed to its end it names the written definition the copy stands for: the
    /// identity ISO §2023:8.4.2.2.1 SR4 asks about ("any other definition of the name"), so a reference to the one
    /// copy of a type member is not made ambiguous by the member's own declaration.</summary>
    public DataItem? ClonedFrom { get; set; }

    /// <summary>The entry data-name-1 names, for the subject of a SAME AS clause whose description was copied
    /// (<c>TypeExpansion.ExpandSameAs</c>); null for every other entry. The subject is a written entry with a name, a level-number
    /// and a place of its own, and writes none of the description: "The effect of the SAME AS clause is as though the data
    /// description identified by data-name-1 had been coded in place of the SAME AS clause" (ISO §2023:13.18.49.4 GR1).</summary>
    public DataItem? SameAsSource { get; set; }

    /// <summary>The item whose description clauses this item reproduces, each written in another entry of the program: the one a TYPE
    /// or SAME AS clause copied this subordinate from (<see cref="ClonedFrom"/>), or the one a SAME AS clause names, for its subject
    /// (<see cref="SameAsSource"/>). Null for an item that writes its own clauses, the subject of a TYPE clause among them: it may write VALUE,
    /// BASED and PROPERTY beside the clause (§2023:13.16.3 SR14).</summary>
    public DataItem? CopySource => ClonedFrom ?? SameAsSource;

    /// <summary>One fault, one report, at the ENTRY that wrote it: is a rule this item breaks one the item its clauses were copied
    /// from breaks too (<paramref name="breaks"/>, the rule's own test)? The source answers for the fault then, and the copy says nothing.
    /// <para>The question is always the rule's, never whether the item is a copy. A description is "as though ... coded in place"
    /// (§2023:13.18.49.4 GR1), and the place counts: an elementary item that a GROUP-USAGE BIT group makes a bit item is none where a SAME AS
    /// clause copies it, because only a USAGE clause travels from the groups above it (GR3), so the ALIGNED clause it hands over conforms at
    /// the source and breaks §2023:13.18.1.3 SR1 at the copy, which is the only item that can report it.</para></summary>
    public bool FaultIsOfCopySource(Func<DataItem, bool> breaks) => CopySource is { } source && breaks(source);

    /// <summary>The written entry this item stands for: <see cref="ClonedFrom"/> followed to its end, or the item itself
    /// when it is no copy. Two TYPE / SAME AS expansions of one written entry share it: one definition reproduced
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

    /// <summary>The entry the programmer wrote that put this item where it is: the item itself when it is no copy,
    /// else the nearest enclosing entry that is no copy, the subject of the TYPE or SAME AS clause whose expansion
    /// (<c>TypeExpansion.CloneItem</c>) produced this subordinate (ISO §2023:13.18.57.4 GR1 and §2023:13.18.49.4 GR1: the clause's
    /// effect is "as though" the description "had been coded in place"). A copy's own <see cref="DeclaredAt"/> is its
    /// template member's, so a fault of placement (the section it lands in, the entries that follow it, the record it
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
    /// entry that wrote the clause, <see cref="ReferenceSite"/>). A fact about such a member that involves only members of
    /// that one copy is a fact of the copied declaration, which reports it where it is written, so the reference must not
    /// report it a second time at a legal entry. A fact that involves the site itself or anything outside
    /// the copy is a fact of the placement, and the site reports it.</summary>
    public bool IsCopiedUnder(DataItem site) => !ReferenceEquals(this, site) && ReferenceEquals(ReferenceSite, site);

    /// <summary>The clause that tells the user which entry to edit when a diagnostic's subject is a member the entry
    /// copied in: empty for an entry the programmer wrote, else the TYPE or SAME AS subject the
    /// diagnostic is positioned at (<see cref="ReferenceSite"/>).</summary>
    public string ViaReference =>
        ReferenceSite is var site && !ReferenceEquals(site, this)
            ? $" — part of the description '{site.DisplayName}' copies in through its TYPE or SAME AS clause"
            : "";

    /// <summary>True when this TYPEDEF entry also carries the EXTERNAL clause, written or brought in by its own TYPE clause, which
    /// codes the referenced declaration "in place" (§2023:13.18.57.4 GR1) (ISO §2023:13.18.22.3 SR1, a level-1
    /// type declaration may be external; §2023:13.18.58.3 SR3). The type declaration itself has no storage
    /// (§2023:13.18.58.4 GR2); the effect is on its REFERENCES: any record description containing that type is itself
    /// EXTERNAL (§2023:13.18.22.4 GR3) and must be level-1 (GR2), <c>ExpandType</c> marks the subject
    /// <see cref="ExternalFromType"/>, and <c>CallBindExternalAndGlobal</c> re-bases it onto the run-unit
    /// <c>ExternalTable</c> cell like any explicitly-EXTERNAL record.</summary>
    public bool IsExternalTypedef { get; internal set; }

    /// <summary>The clauses this item's own entry writes, or null for an item no data description entry of the program describes in its own
    /// words: a subordinate a TYPE or SAME AS clause reproduced (<see cref="ClonedFrom"/>), a compiler temporary, a register, an imported
    /// description.</summary>
    public WrittenEntry? Written { get; init; }

    /// <summary>The entry that describes the item as the source writes it: its own, or for a copy that of the item it copies.</summary>
    internal WrittenEntry? WrittenDescription => Written ?? ClonedFrom?.WrittenDescription;

    /// <summary>Whether this item's own entry writes a clause of <paramref name="kind"/> that its screens admitted
    /// (<see cref="WrittenEntry"/>): false of an item with no entry of its own.</summary>
    public bool Writes(DataClauseKind kind) => Written is { } entry && entry.Writes(kind);

    /// <summary>Whether the repository record this item is read from says its entry writes the EXTERNAL clause. An imported item has no
    /// <see cref="Written"/> entry in this compilation.</summary>
    public bool IsImportedExternal { get; init; }

    /// <summary>Whether this is the record of an FD with no record description entry (ISO §2023:14.9.30.4 GR6: "as though there were
    /// one record description entry describing an alphanumeric group item"), which <c>FileSectionBinder.MaterializeImpliedRecord</c>
    /// builds. It is real storage in <see cref="FileModel.Records"/> and no entry the program wrote: a syntax rule about the
    /// record description entries of a file asks <see cref="FileModel.WrittenRecords"/>, and a rule about the type of a
    /// sending record does not reach it (<c>MoveTable16.Validity</c>, §2023:14.9.30.3 SR2).</summary>
    public bool IsImpliedRecord { get; init; }

    /// <summary>The value of the EXTERNAL clause's <c>AS literal-1</c>, when the entry writes one; null when it
    /// does not. ISO §2023:13.18.22.4 GR5: <i>"Literal-1, if specified, is the name of the file
    /// connector or record that is externalized to the operating environment. If literal-1 is not specified,
    /// the externalized name of the file connector or record is the name specified in the file description
    /// entry or the data-name format of the entry-name clause, respectively."</i> So this field is the rule's
    /// first sentence and the null case is its second, the default is applied by the one reading of GR5,
    /// <see cref="ExternalClauseName.Of"/>, which the file description entry asks too. The literal
    /// is not case-folded: a COBOL word is case-insensitive and is uppercased for the key, but a literal is
    /// its own character-string and §2023:8.3.2.2 2) leaves the operating-environment mapping to the implementor,
    /// which this compiler defines as the literal verbatim.</summary>
    public string? ExternalizedAs { get; init; }

    /// <summary>True when this record became EXTERNAL by referencing an EXTERNAL type declaration
    /// (ISO §2023:13.18.22.4 GR3, "the record descriptions in which it is specified are also external"). Set by
    /// <c>ExpandType</c>; consumed by <c>CallBindExternalAndGlobal</c> (which cannot see it in the parse tree,
    /// the record's own entry carries no EXTERNAL clause).</summary>
    public bool ExternalFromType { get; set; }

    /// <summary>Whether this entry is described with an EXTERNAL clause, its own or the one its type declaration brings
    /// (§2023:13.18.22.4 GR3: such records "are also external and subject to the same rules"): the reading of every rule that speaks
    /// of an entry's EXTERNAL clause. The record of an EXTERNAL file has the attribute and no clause
    /// (<see cref="ExternalItem.extension(DataItem).HasExternalAttribute"/>).</summary>
    public bool IsDescribedExternal => Writes(DataClauseKind.External) || ExternalFromType || IsImportedExternal;

    /// <summary>The file description entry this record is a record description entry of (an FD's or an SD's), or null for a
    /// record of any other section and for every subordinate item. Set by <see cref="FileModel.AddRecord"/>, the one place a
    /// record joins a file (and by <see cref="FileModel.RecordOfRepeatedEntry"/> for a record of a refused second description), so the record answers the FD half of the external and global attributes itself
    /// (<see cref="ExternalItem.extension(DataItem).HasExternalAttribute"/>, <see cref="IsGlobalName"/>) and no reader scans the files for it.</summary>
    public FileModel? RecordOfFile { get; internal set; }

    /// <summary>The SUM entry this item is the counter of (<see cref="Bound.Reports.ReportSumFamily.Register"/>), or null for every other item.</summary>
    public Bound.Reports.ReportSumFamily? SumCounterOf { get; internal set; }

    /// <summary>Whether this item belongs to a FILE SECTION record (its root is an FD's or an SD's record description entry):
    /// the placement test of §2023:13.18.49.3 SR6, §2023:13.18.57.3 SR8 and §2023:13.18.60.3 SR15, and the section fact
    /// §2023:13.4.4 GR1 keys the initial state on. It is the one section fact, <see cref="Section"/> (the
    /// root's, so a subordinate answers its record's), which the I-O-CONTROL placement rules read too, never a second
    /// answer off <see cref="RecordOfFile"/>.</summary>
    public bool IsInFileSectionRecord => Section is EntrySection.File;

    /// <summary>The one test of a GLOBAL NAME: whether the record this item belongs to, and so this item, is a
    /// global name. ISO §2023:8.4.6.2.2: "A constant-name, file-name, record-name, report-name, screen-name, or type-name
    /// described with a GLOBAL clause is a global name. All data-names and screen-names subordinate to a global name are
    /// global names": the record's own GLOBAL clause, or its file description's (§2023:13.18.27.4 GR1).</summary>
    public bool IsGlobalName => Root is var root && (root.Writes(DataClauseKind.Global) || root.RecordOfFile is { IsGlobal: true });

    /// <summary>True when this level-01 entry carries a CONSTANT RECORD clause (ISO §2023:13.18.15), a structured
    /// constant: its content is that of an INITIALIZE … WITH FILLER ALL TO VALUE THEN TO DEFAULT (§2023:13.18.15.4 GR1),
    /// which is not the ordinary initial state, a VALUE-less numeric-edited item holds its edited zero, no OPTIONS
    /// INITIALIZE background reaches it and a group-level VALUE sends nothing (§2023:14.9.20.4 GR5c, GR6), so the
    /// emitters seed a constant record by <c>SeedRecipe.Initialize</c> (<c>ValueInitializer.RecipeFor</c>), and neither it nor any subordinate may be a receiving operand
    /// (§2023:13.18.15.3 SR2 → COBOL1548 at the receiving chokepoints; <see cref="IsWithinConstantRecord"/>
    /// walks ancestors). Set only on the root; subordinates are covered by the ancestor walk.</summary>
    public bool IsConstantRecord { get; init; }

    /// <summary>Whether this item is, or is subordinate to, a CONSTANT RECORD (ISO §2023:13.18.15.3 SR2, "neither the data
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
    /// is cloned from that type declaration's subtree by the post-build <c>ExpandTypesPass</c> pass, which
    /// clears this once expanded.</summary>
    public string? TypeRefName { get; set; }

    /// <summary>The <c>SAME AS data-name-1</c> operand as written, its OF/IN qualifiers innermost first (ISO §2023:13.18.49), or
    /// null. Structurally the TYPE reference with a data-name source: <c>TypeExpansion.ExpandSameAs</c> (inside the one
    /// <c>ExpandTypes</c> pass) has the symbol table resolve the target entry (<c>SymbolTable.IdentifyEntryClauseOperand</c>)
    /// and clones its description in via the
    /// same <c>CloneItem</c> machinery (GR1/GR2), then clears this.</summary>
    public WrittenDataName? SameAs { get; set; }

    /// <summary>After <c>ExpandTypes</c>: the type-name this item (or its containing subtree root) was cloned from,
    /// backs the §2023:8.5.3.3 STRONG same-type check. Null for a non-typed item.</summary>
    public string? TypeName { get; set; }

    /// <summary>After <c>ExpandTypes</c>: the type declaration <see cref="TypeName"/> names, as the binder's one type-name
    /// lookup resolved it where the TYPE clause was written (<c>TypeNames.TypeDeclarationOf</c>: a method's own declaration
    /// first, ISO §2023:11.7.4 GR5; a containing program's GLOBAL one, §2023:13.18.58.4 GR3). A consumer that needs the declaration
    /// itself, the repository record's "type declarations required for the description of parameters and returning items"
    /// (ISO §2023:8.13; <c>RepositoryCodec</c>), reads this resolution, never a second lookup by name in a scope it may not
    /// have (a prototype's formal, described by the unit whose pointer names it). Null exactly when
    /// <see cref="TypeName"/> is.</summary>
    public DataItem? TypeDeclaration { get; set; }

    /// <summary>After <c>ExpandTypes</c>: true when this item is the subject of a TYPE clause referencing a STRONG
    /// type declaration (an item is strongly typed if it or any ancestor has this set). Drives the §2023:8.8.4 gates.</summary>
    public bool StrongType { get; set; }

    // The strong-typing overlay (StrongRoot / IsStrongGroup / IsStronglyTyped / TypeAnchor / SameType /
    // EquivalentTypeDeclarations) lives in Model/StrongTypeModel.cs: DataItem keeps
    // only the stored facts (StrongType, TypeName) that ExpandTypes writes.

    /// <summary>The allocated occurrence count (the table's physical capacity) or <see langword="null"/> if the
    /// item is not a table. For a fixed (Format 1) table this is the OCCURS count; for an occurs-depending (Format 2)
    /// table it is the maximum, integer-2 (ISO §2023:8.5.1.8, "the physical capacity is fixed at compile time; the
    /// logical capacity may vary"). The variable current count lives in <see cref="OccursSpec"/>. A data description
    /// entry's table gets it once its item exists (<c>EntryRunWalk.BindTableBounds</c>).</summary>
    public int? Occurs { get => _occurs; init => _occurs = value; }
    private int? _occurs;

    /// <summary>The structured OCCURS DEPENDING ON / KEY description (ISO §2023:13.18.38 Format 2 + GR3), or
    /// <see langword="null"/> for a non-table or a plain keyless fixed table (which <see cref="Occurs"/> alone
    /// describes). Carries the integer-1..integer-2 bounds, the resolved DEPENDING ON data-name-1, and the
    /// ASCENDING/DESCENDING KEY data-names.</summary>
    public OccursSpec? OccursSpec { get => _occursSpec; init => _occursSpec = value; }
    private OccursSpec? _occursSpec;

    /// <summary>The dynamic-capacity table whose CAPACITY register this item is (§2023:13.18.38.3 SR30), or <see langword="null"/> for
    /// every item a data description entry describes. A register has no storage: its place is a view over the table
    /// (<see cref="CapacityRegisterPlace"/>).</summary>
    public DataItem? CapacityOf { get; init; }

    /// <summary>True while this item's OCCURS clause is written but its bounds are not yet evaluated: the item of a
    /// data description entry exists, linked into its record, before its table bounds are, because a bound may be a
    /// constant-name whose LENGTH OF operand is subordinate to this very entry (ISO §2023:13.10.3 SR4,
    /// "The length of data-name-1 or data-name-2 shall not be dependent, directly or indirectly, upon the value of
    /// constant-name-1", is not violated, since an element's length does not depend on the occurrence count). The
    /// operand bound ahead then sees this item as the table it is (<see cref="IsTable"/>), so its subscripts are
    /// screened against the real dimensions. Only the binder sets it, and <c>EntryRunWalk.BindTableBounds</c> clears it, so
    /// it is false on every item after binding.</summary>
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

    /// <summary>The OCCURS clause <see cref="DeferTableBounds"/> left pending was refused (<see cref="OccursRefused"/>).</summary>
    public void RefuseTable()
    {
        BindTableBounds(null, null);
        OccursRefused = true;
    }

    /// <summary>True for a Format-4 DYNAMIC-capacity table (ISO §2023:13.18.38): capacity varies at run
    /// time; storage is the out-of-line <c>CobolDynTable&lt;T&gt;</c>, and <see cref="Occurs"/> (the fixed physical
    /// capacity) is null.</summary>
    public bool IsDynamicTable => OccursSpec is { IsDynamic: true };

    /// <summary>True for any table: fixed (<see cref="Occurs"/>) OR dynamic. Use at table-recognition sites
    /// (subscript arity, SEARCH detection); keep <c>Occurs is not null</c> at fixed-capacity-ARITHMETIC sites
    /// (static image width, fixed-array init) where a dynamic table must not be treated as a fixed run.</summary>
    public bool IsTable => Occurs is not null || IsDynamicTable || TableBoundsPending;

    /// <summary>§2023:8.4.2.3.3 SR2's admission test, and not <see cref="IsTable"/>. SR2: "If a
    /// subscript is specified, the data description entry describing qualified-data-name-1 or the conditional
    /// variable associated with qualified-condition-name-1 shall contain an OCCURS clause <b>or shall be
    /// subordinate to a data description entry that contains an OCCURS clause</b>." <see cref="IsTable"/> answers
    /// the first half only ("does this entry carry an OCCURS clause") so it is the right question at a
    /// table-recognition site (is this the table SEARCH iterates) and the wrong one at every
    /// reference-shape site, where the subject is a reference to a table element and every level of the
    /// element's hierarchy counts.
    /// <para>The second half matters in the subscript splitter's (<c>WrittenListReader.SegmentsOf</c>)
    /// declaration-informed <c>'('</c> rule: <c>X</c>, <c>PIC 9</c> under <c>02 G2 OCCURS 3</c>, can be subscripted, so
    /// its own <c>'('</c> does not open a new subscript and <c>Y (X(1))</c> is one subscript on a one-dimensional
    /// reference. §2023:8.4.2.3.2's <c>subscript</c> diagram admits <c>arithmetic-expression-1</c>, §2023:8.8.1.1 admits
    /// "an identifier referencing a numeric data item" as one, and §2023:8.4.3.1.2 Format 2 makes that identifier a
    /// qualified-data-name-with-subscripts, so the shape is legal.</para></summary>
    public bool IsTableElement => SubscriptArity > 0;

    /// <summary>§2023:8.4.2.3.3 SR3's count: "when a reference is made to a table element, the number of subscripts
    /// shall equal the number of OCCURS clauses in the description of the table element being referenced". The
    /// one arity answer: every site that compares a written subscript list's length to the item's dimensions
    /// reads this rather than re-walking the ancestor chain. Counts any table level, fixed or dynamic
    /// (<see cref="IsTable"/>): a dynamic-capacity table is a dimension though its <see cref="Occurs"/> is
    /// null.
    /// <para>Deliberately a count and not <see cref="SubscriptLevels"/>: the arity comparison is on the
    /// reference-resolution hot path and allocates nothing. Callers that need the levels themselves (the
    /// §2023:8.4.2.3.3 SR3 "order of successively less inclusive dimensions" half) take the list instead.</para></summary>
    public int SubscriptArity
    {
        get
        {
            int n = 0;
            for (DataItem? x = this; x is not null; x = x.Parent) if (x.IsTable) n++;
            return n;
        }
    }

    /// <summary>§2023:8.4.2.3.3 SR3's order: the table levels in this item's description, outermost first: "the
    /// subscripts are written in the order of successively less inclusive dimensions of the table", so element
    /// <i>k</i> of this list is the level the <i>k</i>-th written subscript selects. The list form of
    /// <see cref="SubscriptArity"/>: the same walk over the same predicate, so
    /// <c>SubscriptLevels().Count == SubscriptArity</c> holds by construction.</summary>
    public List<DataItem> SubscriptLevels()
    {
        var levels = new List<DataItem>();
        for (DataItem? x = this; x is not null; x = x.Parent) if (x.IsTable) levels.Add(x);
        levels.Reverse();   // outermost first: the order a subscript list is written in
        return levels;
    }

    /// <summary>The INDEXED BY index-names declared on this item's OCCURS clause (empty if none).</summary>
    public List<string> IndexNames { get; } = [];

    /// <summary>Each <see cref="IndexNames"/> name as the declaring token wrote it, in the same order, which a listing prints; shorter
    /// than <see cref="IndexNames"/> (or empty) where no token wrote the name, and then the name stands.</summary>
    public List<string> IndexNamesWritten { get; } = [];

    /// <summary>The index-name declarations this item's INDEXED BY phrase makes: one per <see cref="IndexNames"/>
    /// entry, each with its own cell, minted when the item is registered in its scope
    /// (<c>DataBinder.RegisterIndexes</c>). Empty for an unregistered TYPEDEF template.</summary>
    public List<IndexDeclaration> Indexes { get; } = [];

    /// <summary>
    /// True when this numeric fixed-point elementary item is stored as its character image (a C# <see cref="string"/>
    /// of zoned digits) rather than a native <see cref="long"/>: a numeric-DISPLAY leaf under a group used as a
    /// whole operand (ISO/IEC 1989:2023 §2023:14.9.25.4 MOVE GR4 fills such a group "without consideration for the individual
    /// elementary items", so the leaf may receive non-numeric characters a native <c>long</c> cannot represent), a
    /// Tier-B REDEFINES window, a figurative-fill / ref-mod-store receiver, or a file-record or report print face. Numeric <i>use</i> then goes through <c>ZonedImage.ParseDisplay</c> (read) /
    /// <c>ZonedImage.FormatDisplay</c> (write); the common case stays a native <c>long</c> (locked invariant #2).
    /// <para>It is a read-only projection of <see cref="Storage"/>, which <c>StorageFormPass</c> computes once from the
    /// collected facts. Before that pass <see cref="Storage"/> is null and this answers <c>false</c>; a consumer that asks
    /// earlier in binding uses <c>DataBinder.IsImageBackedEarly</c>, which reads the facts recorded so far
    /// (<c>DataBindState.ImageForcedItems</c>).</para>
    /// <para>A per-occurrence question, like <see cref="Carrier"/>: for an OCCURS
    /// DYNAMIC elementary item it asks the element's form inside <see cref="Model.StorageForm.DynamicTable"/>, the
    /// same answer a fixed-OCCURS item gives for each of its occurrences, every reader of it (the numeric
    /// pipeline over a <c>DynTablePlace</c>, the table codec's element decode) holds one occurrence.</para>
    /// </summary>
    public bool StoreAsImage =>
        (Storage is Model.StorageForm.DynamicTable dt ? dt.Element : Storage)
            is Model.StorageForm.CharImage { Category: PicCategory.Numeric };

    /// <summary>JUSTIFIED [RIGHT] (ISO §2023:13.18.32): alphanumeric/alphabetic receives right-justify, space-fill on
    /// the left when the sender is shorter, truncate from the left when longer (§2023:14.9.25.4 GR6c). Settable for
    /// the <c>ExpandTypes</c> description copy (§2023:13.18.58.4 GR3 / §2023:13.18.49.4 GR1).</summary>
    public bool Justified { get; set; }

    /// <summary>BLANK [WHEN] ZERO (ISO §2023:13.18.8): storing a zero value fills the item with spaces, applied at
    /// every numeric-edited store (MOVE editing and arithmetic resultants alike). Settable for the
    /// <c>ExpandTypes</c> description copy (§2023:13.18.58.4 GR3 / §2023:13.18.49.4 GR1).</summary>
    public bool BlankWhenZero { get; set; }

    /// <summary>Whether one of the validation-clauses (§2023:13.16.2: CLASS, DEFAULT, DESTINATION, INVALID, PRESENT WHEN, VARYING,
    /// VALIDATE-STATUS) describes the item: what a rule about the composed entry asks (§2023:13.16.3 SR13 of an
    /// entry subordinate to a CONSTANT RECORD). The clauses as written are the binder's
    /// (<c>ClauseSyntax.ValidationOf</c>), which writes this with them.</summary>
    public bool HasValidationClauses { get; internal set; }

    /// <summary>The form of the SYNCHRONIZED clause that describes the item (ISO §2023:13.18.55), or null when none does.
    /// Changes no offset and no width (the one-byte natural boundary, docs/conformance DOC-A.1-195/197), so it is
    /// not emitted; it is read by the rules that ask about the clause: the COBOL-2023 group-item edition gate
    /// (§2023:E.3.2 item 6), §2023:13.16.3 SR24d, §2023:13.18.63.3 SR14, §2023:13.16.3 SR13 (CONSTANT RECORD) and the §2023:8.5.3.1
    /// type-equivalence comparison, which compares the phrase (<see cref="SynchronizedPhrase"/>).
    /// <para>An elementary item carries the clause its own entry wrote, else the one an enclosing group wrote: a
    /// group's clause "is treated as though it had instead been separately specified for each of the subordinate
    /// elementary items for which this clause is permitted" (§2023:13.18.55.4 GR1; <c>DataBinder.InheritSynchronized</c>). A group carries only the clause its own entry wrote, which the edition gate reads.</para>
    /// Settable for the <c>ExpandTypes</c> description copy (§2023:13.18.49.4 GR1, SYNCHRONIZED is not in the exclusion
    /// list).</summary>
    public SynchronizedPhrase? Synchronized { get; set; }

    /// <summary>Subordinate items (group members), in source order. Empty for an elementary item. Appended only by
    /// <see cref="AddMember"/>.</summary>
    public IReadOnlyList<DataItem> Children => _children;
    private readonly List<DataItem> _children = [];

    /// <summary>The subordinates that occupy storage of their own: <see cref="Children"/> in source order, without
    /// an entry that REDEFINES, which overlays its target and adds no storage ("Storage association for the subject of the entry starts at
    /// the first bit of the data item referenced by data-name-2", §2023:13.18.44.4 GR1). Decided on <see cref="RedefinesTargetName"/>, the
    /// written clause, so it answers the same before the REDEFINES pass links <see cref="RedefinesTarget"/> as after it; an unresolved
    /// REDEFINES is demoted by clearing that name, so it occupies storage here as everywhere. Every walk over a group's
    /// storage reads this, never its own copy of the filter.</summary>
    public IEnumerable<DataItem> StorageChildren
    {
        get
        {
            foreach (var c in _children)
                if (c.RedefinesTargetName is null) yield return c;
        }
    }

    /// <summary>The C# names this group's record struct holds: its members' and the struct's own reserved members
    /// (<see cref="CsNames.RecordStructMembers"/>). Created with the first member.</summary>
    private CsNameScope? _memberNames;

    /// <summary>Append <paramref name="member"/> as this group's next subordinate, allocating its
    /// <see cref="ClrName"/> in this group's record-struct scope (<see cref="CsNames.Allocate"/>): a
    /// member spelled like a sibling, or like a member the struct itself carries (<c>AsImage</c>, <c>Equals</c>),
    /// takes the smallest free <c>_n</c>. The one way a member joins a group, so no path can bypass the scope.</summary>
    public void AddMember(DataItem member)
    {
        member.ClrName = CsNames.Allocate(member.ClrName, _memberNames ??= CsNameScope.RecordStruct());
        _children.Add(member);
        for (var group = this; group is not null; group = group.Parent) group.MembersAdded++;
    }

    /// <summary>How many times a member has been added to this group or to one under it: while the number stands, the group's subordinates are the same.</summary>
    public int MembersAdded { get; private set; }

    /// <summary>The level-88 condition-names whose conditional variable is this item (ISO §2023:13.16.3 SR24). Normally these
    /// also live in the symbol table's condition-names (the by-name index), but a TYPEDEF template keeps them only
    /// here: its condition-names are not globally referenceable (§2023:13.18.58.4 GR1) until a <c>TYPE</c> reference
    /// clones the item, at which point the clone's copies are registered globally.</summary>
    public List<Condition88> Own88s { get; } = [];

    /// <summary>Every level-88 entry of this item: its condition-names (<see cref="Own88s"/>), then the content-validation
    /// entries that write no condition-name (§2023:13.16.4 GR4). A rule of the VALUE clause of a level-88 entry is asked of
    /// each of these.</summary>
    internal IEnumerable<Condition88> Level88Entries =>
        ContentEntryValues.Count > 0
            ? Own88s.Concat(ContentEntryValues.Where(static v => v.Name.Length == 0))
            : Own88s;

    /// <summary>The value set of each content-validation entry of this item (§2023:13.18.63.2 format 5), in the order written.</summary>
    internal List<Condition88> ContentEntryValues { get; } = [];

    /// <summary>Where this item's data description entry begins, the diagnostic cursor captured when it was bound,
    /// so a post-build pass (REDEFINES / RENAMES resolution, ODO, ANY LENGTH, TYPE expansion, …)
    /// can position its diagnostics at the entry: <c>using var _ = Edition.At(item);</c>. Default (unset) for a
    /// synthetic item (a debug register, a subscript-segment temp); a TYPE / SAME AS clone carries its template's.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor DeclaredAt { get; init; }

    /// <summary>The raw REDEFINES target data-name as written (ISO §2023:13.18.44), resolved post-build; null if none.
    /// Settable so an unresolved redefiner (diagnosed COBOL1654) is demoted to an ordinary entry:
    /// the layout consumers key on this name, and a name without a target is the half-state.</summary>
    public string? RedefinesTargetName { get; set; }

    /// <summary><see cref="RedefinesTargetName"/> as the declaring token wrote it; null when the word is written as it is spelled
    /// (<see cref="WrittenName"/>'s rule). Read through <see cref="RedefinesTargetDisplayName"/>.</summary>
    public string? RedefinesTargetWritten { get; set; }

    /// <summary>The REDEFINES target a diagnostic prints: <see cref="RedefinesTargetWritten"/>, else <see cref="RedefinesTargetName"/>.</summary>
    public string? RedefinesTargetDisplayName => RedefinesTargetWritten ?? RedefinesTargetName;

    /// <summary>The resolved REDEFINES target item (the immediately-redefined entry, which may itself be a
    /// redefiner, SR11). Set by the post-build pass; null for a non-redefining entry.</summary>
    public DataItem? RedefinesTarget { get; private set; }

    /// <summary>Which construct makes this item share <see cref="RedefinesTarget"/>'s storage: a written REDEFINES
    /// clause or one of the two implicit redefinitions of the file section. A rule about the
    /// REDEFINES clause screens only <see cref="RedefinitionKind.Clause"/>; the storage layout reads the target
    /// whatever the kind. Written only through <see cref="SetRedefinition"/>, together with the target, so the two
    /// facts cannot disagree.</summary>
    public RedefinitionKind RedefinesKind { get; private set; }

    /// <summary>Record that this item shares <paramref name="target"/>'s storage area because of
    /// <paramref name="kind"/>: the one writer of <see cref="RedefinesTarget"/> and <see cref="RedefinesKind"/>.
    /// A null target clears both (an unresolved REDEFINES clause).</summary>
    public void SetRedefinition(DataItem? target, RedefinitionKind kind)
    {
        RedefinesTarget = target;
        RedefinesKind = target is null ? RedefinitionKind.None : kind;
    }

    /// <summary>The entry a REDEFINES clause's data-name-2 names among the same-named entries that precede its subject at its
    /// own level, in declaration order (ISO §2023:13.18.44.3 SR7: "Multiple redefinitions of the same storage area shall each
    /// specify as data-name-2 the data-name of the entry that originally defined the area"; NOTE 1: "If data-name-2 is not
    /// unique, no ambiguity of reference exists because of the required placement of the REDEFINES clause"): the nearest one
    /// that is not itself a redefinition; when every candidate is a redefinition (SR7's own violation, COBOL1656: an error
    /// strict, a warning under --permissive with the chain semantics), the nearest candidate; null only when there is none.
    /// The one statement of the placement rule, both halves, asked by the binder and by the repository decoder, so a record
    /// the renderer writes for any program the compiler accepts decodes to the entry the binder linked.</summary>
    public static DataItem? RedefinedEntry(IReadOnlyList<DataItem> precedingSameNamed) =>
        precedingSameNamed.LastOrDefault(s => s.RedefinesTargetName is null) ?? precedingSameNamed.LastOrDefault();

    /// <summary>True when the item shares its storage area by an IMPLICIT redefinition (§2023:13.18.33.4 GR3 / §2023:12.4.6.4.4 GR2 / ISO/IEC 1989:2002
    /// A.1.2.2 SR5) rather than by a written REDEFINES clause.</summary>
    public bool RedefinesImplicitly => RedefinesKind is RedefinitionKind.ImplicitFileRecord or RedefinitionKind.SameRecordArea or RedefinitionKind.ImplicitCommunicationRecord;

    /// <summary>The level-66 RENAMES descriptor (ISO §2023:13.18.45), or null unless this is a level-66 entry.</summary>
    public RenamesInfo? Renames { get; set; }

    /// <summary>The item whose attributes and storage are this item's: the item itself, or (for a no-THROUGH
    /// level-66 alias) the item it renames (§2023:13.18.45.4 GR1: "all of the data attributes of data-name-2 become the data
    /// attributes of data-name-1 and the storage area occupied by data-name-2 becomes the storage area occupied by data-name-1";
    /// §1985:VI.5.11.4 GR2). The model-layer reading of <see cref="Renames"/> a reference-resolution reader asks instead of
    /// reading the descriptor itself.</summary>
    public DataItem AttributeItem => Renames is { IsAlias: true, From: { } renamed } ? renamed : this;

    /// <summary>True for a level-66 entry: it owns no field of its own name, so a reader that names a field cannot name it and
    /// the entry's place is composed by the one item-to-place builder.</summary>
    public bool OwnsNoField => Renames is not null;

    /// <summary>The redefines class (shared-storage equivalence class) this item belongs to, or null if it stands
    /// alone. Every member of a class (the original + every redefiner) points to the same instance.</summary>
    public RedefinesClass? Class { get; set; }

    /// <summary>True for the one stored member of a redefines class (the non-redefining anchor, SR7); every other
    /// member is a computed view. Defaults true so a standalone item emits normally.</summary>
    public bool IsCanonical { get; set; } = true;

    /// <summary>The Tier-A (alias) view rule, written once: the canonical member this item forwards to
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

    /// <summary>The reference-time *-ARG-OMITTED fact when this item is a formal parameter of its source element
    /// and the compilation group can enable the kind's condition (ISO §2023:14.9.4.4 GR12, §2023:8.4.3.2.4
    /// GR8, §2023:14.9.23.4 GR10). Every access path rooted here carries it; null otherwise.</summary>
    public OmittedFormalGuard? OmittedGuard { get; set; }

    /// <summary>The <c>ManagedPointer&lt;T&gt;</c> carrier through which a carrier-resident formal parameter's storage, or a function result's
    /// (<see cref="FormalCarrier.Result"/>) or an ANY LENGTH RETURNING item's (<see cref="FormalCarrier.Own"/>), is reached on every access, the program class's carrier member (<see cref="FormalCarrier.Member"/>,
    /// <c>LinkageFormal.CarrierField</c>) or the method's carrier local (<see cref="FormalCarrier.Local"/>,
    /// <c>OoFormal.Carrier</c>), and null for every other item. ISO §2023:14.2.3 GR8: "the activated runtime element operates
    /// as if the formal parameter occupies the same storage area as the argument", so the item has no storage member of
    /// its own. Every access path rooted here starts at the carrier's root and steps through
    /// <see cref="CarrierValueSegment"/> (<c>PlaceBuilder.AddRoot</c>), so the access is structure,
    /// <see cref="ClrName"/> stays a name and no C# local's name sits on the model. Set by <c>LinkageBinder.CallBindLinkage</c>,
    /// <c>OoDataBinder.BindMethodData</c>, <c>CompilerTemps.ForFunction</c> and <c>PtrBindBasedAndAddressablesPass</c>.</summary>
    public FormalCarrier? ResidentCarrier { get; set; }

    /// <summary>The local of the generated METHOD that holds a METHOD's level-1 data root's own storage
    /// (<see cref="MethodDataLocal"/>), and null for every item that is not a method's root or a temporary of the code of a method or a clause operand. A method's
    /// LOCAL-STORAGE and LINKAGE roots live per activation (ISO §2023:8.6.4: "Their storage is allocated and set to initial state
    /// each time the runtime element containing them is activated"), so they are locals, never members of the class: every
    /// access path to the root's own storage starts at a <see cref="LocalRootSegment"/> over this identity
    /// (<c>PlaceBuilder.AddRoot</c>), and each backend names it where it declares it. A root whose storage is elsewhere never roots a path here: a carrier-resident formal's is its carrier's
    /// (<see cref="ResidentCarrier"/>, asked first), a Tier-B REDEFINES member's is its class's backing
    /// (<see cref="RedefinesClass.BackingLocal"/>) or cell, and a Tier-A view's is its canonical's. Set by
    /// <c>OoDataBinder.BindMethodData</c> for a method's data and by <c>CompilerTemps.Create</c> for a temporary, which belongs to the activation that executes its
    /// statement: the object's own members are shared by every activation of its methods (ISO §2023:9.3.4).</summary>
    public MethodLocal? ActivationLocal { get; set; }

    /// <summary>True for a BASED 01/77 entry (ISO §2023:13.18.5, a storage template with an implicit data-address
    /// pointer, initially NULL; no storage of its own until SET ADDRESS OF / ALLOCATE gives it one). The
    /// post-build pass routes every reference through the pointer. Written by
    /// <c>BindEntry</c> for a written clause and by the one description copy for a TYPE / SAME AS subject whose
    /// type-name-1 / data-name-1 is based; a composed BASED is placement-screened by
    /// <c>TypeExpansion.ScreenComposedBased</c> (§2023:13.16.3 SR5/SR13/SR16).</summary>
    public bool IsBased { get; set; }

    /// <summary>ALIGNED (ISO §2023:13.18.1): §2023:13.18.1.4 GR1: "An ALIGNED clause causes the subject of
    /// the entry to be aligned on the first bit of the first available byte boundary. Implicit filler bits may be
    /// generated to complete the assignment of bits as described in 8.5.1.6.3". Set by <c>DataEntryBinder.BindEntry</c>
    /// only after §2023:13.18.1.3 SR1 passes (a bit group item or an elementary bit data item, COBOL1942), and
    /// cleared on a violation so the item lays out by the default §2023:8.5.1.6.3 rules under an already-failed
    /// compile (the <see cref="IsBased"/> discipline).
    /// <para>Read at exactly one site: <see cref="BitLayout.SharesByteWith"/>, the placement predicate both the
    /// extent walk and the offset walk call. GR2 ("applies to each occurrence") is honoured there too, by
    /// rounding the per-occurrence stride up to a byte.</para></summary>
    public bool IsAligned { get; set; }

    /// <summary>The SELECT WHEN clause (ISO §2023:13.18.51; ISO/IEC 1989:2002 §13.16.49) of a 01-level record description entry, or null:
    /// the condition under which the entry is selected for a record of its file (§2023:13.18.51.4 GR3). Set by
    /// <c>DataEntryBinder.BindEntry</c> where SR1 admits it (level 01); read by <c>ResolveRecordFormatPass</c>, which resolves the condition-name
    /// and screens SR2 - SR6, and by the file's record plans (<c>RecordPlans</c>).</summary>
    public SelectWhenSpec? SelectWhen { get; set; }

    /// <summary>The subject of a TYPE clause whose type-name describes a GROUP item, ISO §2023:13.18.57.4 GR2d: "the
    /// subject of the entry is aligned as though it were a level 1 item". Set by
    /// <c>TypeExpansion.ExpandType</c>, the one place the TYPE clause takes effect.
    /// <para>The only placement the standard gives a level-1 item that a subordinate does not have is bit alignment:
    /// §2023:8.5.1.6.3, "a level 1 bit group are at the first bit of a byte", where a same-level successor of a bit item
    /// would otherwise go "at the next bit position in storage". Every other item already starts on a byte, and
    /// Wise Owl COBOL inserts no word-boundary slack for any level (§2023:8.5.1.6.4 leaves that to the runtime module), so
    /// the flag is read at exactly one site: <see cref="BitLayout.SharesByteWith"/>, the placement predicate the
    /// extent walk, the offset walk, the REDEFINES class walk and the image runs all derive from. It aligns the
    /// subject's first bit, not each occurrence: ALIGNED's own rule for a multiple-occurrence item (§2023:13.18.1.4
    /// GR2) has no counterpart in §2023:13.18.57.4 GR2d, so an array-of-type keeps §2023:8.5.1.6.3's successive-bit
    /// stride.</para>
    /// <para>It travels as ALIGNED does (<c>DescriptionRuleSet</c>): it is the effect of the TYPE clause in
    /// data-name-1's description, so a SAME AS copy (§2023:13.18.49.4 GR1, "as though the data description identified
    /// by data-name-1 had been coded in place") and a reproduced TYPEDEF member carry it; a TYPE subject does not
    /// inherit its template's (GR1 excludes alignment) and is given its own by GR2 d) instead.</para></summary>
    public bool AlignedAsLevelOne { get; set; }

    /// <summary>The PROPERTY clause as written on this entry (ISO §2023:13.18.42), or null. Set by
    /// <c>DataEntryBinder.BindEntry</c>, which also asks §2023:13.18.42.3 SR1's placement; the clause's other syntax rules are
    /// asked of this item (never of a name lookup) by the clause-placement table (SR3's elementary half, §2023:13.16.3
    /// SR21) and <c>OoDataBinder.BindPropertyClauses</c> (SR2, SR3's qualification half, SR4, SR5, SR6), which then
    /// synthesizes the accessors (§2023:13.18.42.4 GR1/GR2).</summary>
    public PropertyClauseSpec? Property { get; set; }

    /// <summary>True for an ANY LENGTH elementary level-1 LINKAGE entry (ISO §2023:13.18.2, the item's length varies
    /// at runtime and is the length of the corresponding argument of the activating element, GR1; PICTURE is
    /// exactly one 'X', 'N', or '1', SR1). Set by <c>DataEntryBinder.BindEntry</c> after the SR1/§2023:13.16.3-SR17 shape
    /// checks; cleared by the placement sweeps (<c>CallBindLinkage</c> / <c>OoDataBinder.BindMethodData</c>) on an SR2/SR3/SR4
    /// violation so the item binds as ordinary storage under an already-failed compile (the IsBased pattern).
    /// Emit-side: every width-sensitive render of the item uses the carrier's runtime length, never Pic.Length.</summary>
    public bool IsAnyLength { get; set; }

    /// <summary>The ANY LENGTH or DYNAMIC LENGTH clause of the entry was refused, so the item binds as ordinary storage of its PICTURE's size,
    /// which is not the length its program gave it: a rule that compares it with the length of another item stands down
    /// (<c>ItemDescriptions.EitherRefused</c>).</summary>
    public bool LengthClauseRefused { get; private set; }

    /// <summary>Drop the entry's ANY LENGTH or DYNAMIC LENGTH clause, which the caller has refused.</summary>
    internal void RefuseLengthClause()
    {
        IsAnyLength = false;
        IsDynamicLength = false;
        LengthClauseRefused = true;
    }

    /// <summary>The item is subject to an APPLY COMMIT clause of a source element bound so far: an identifier-1, or an item SR9 makes "automatically subject"
    /// (ISO §2023:12.4.6.3.3). A contained program's clause asks it of a container's GLOBAL item (SR8's "another APPLY COMMIT clause").</summary>
    public bool SubjectToApplyCommit { get; internal set; }

    /// <summary>DYNAMIC LENGTH (ISO §2023:8.5.1.10 / §2023:13.18.19; COBOL-2014): a variable-length, minimum-length-zero
    /// <c>PIC X</c> or <c>PIC N</c> string whose current length varies at runtime (never a fixed-width image). Set by
    /// <c>DataEntryBinder.BindEntry</c> after the §2023:13.18.19.3 SR1 (PICTURE exactly one N or X) and §2023:13.16.3 SR18
    /// (permitted-co-clause) shape checks pass; cleared on any violation so the item binds as ordinary storage under
    /// an already-failed compile (the IsBased pattern). The item's field is a native <c>string</c> (init "" or VALUE);
    /// a receiving MOVE stores through <c>CobolDynString.Store</c> (truncate-to-<see cref="DynMaxSize"/>, no pad).</summary>
    public bool IsDynamicLength { get; set; }

    /// <summary>The item is a compiler temporary that holds the characters of a sending operand where they stand (<c>SendingValueTemp</c>): a dynamic-length item of the operand's
    /// class whose store takes the operand's place in its storage and copies no character. Set only where nothing stores into that storage while the temporary is read.</summary>
    public bool HeldInPlace { get; set; }

    /// <summary>The maximum size of this dynamic-length item in characters (ISO §2023:8.5.1.10.1, it "is smallest of"
    /// the LIMIT phrase value, the largest integer storable in the PREFIXED usage, and the maximum permitted by the
    /// implementor). Always a real bound in <c>[0, CobolDynString.MaxLength]</c>, computed by the one producer
    /// <see cref="WiseOwl.Cobol.Runtime.Values.Text.CobolDynString.MaxSizeOf"/>; an absent LIMIT phrase (§2023:13.18.19.4 GR2) yields the
    /// implementor maximum, not "no maximum". Meaningful only when <see cref="IsDynamicLength"/> is set.
    /// <para>It is never the raw LIMIT phrase with <c>-1</c> meaning "no phrase": the receiving/resize helpers would
    /// special-case that sentinel by skipping their clamp, so an unbounded item's SET SIZE request of 2³²+k would wrap
    /// to k and one past <see cref="int.MaxValue"/> would throw out of generated code. "No LIMIT clause" and
    /// "no maximum" are different facts; one field never holds both.</para></summary>
    public int DynMaxSize { get; set; } = WiseOwl.Cobol.Runtime.Values.Text.CobolDynString.MaxLength;

    /// <summary>The SPECIAL-NAMES dynamic-length structure this item's DYNAMIC LENGTH clause names (ISO §2023:13.18.19.3
    /// SR2, dynamic-length-structure-name-1), or null when the clause names none and the structure is the
    /// implementor's (SR3). Its PREFIXED length field is one of <see cref="DynMaxSize"/>'s §2023:8.5.1.10.1 candidates, and
    /// two corresponding items describe the same DYNAMIC LENGTH clause only when they name the same structure
    /// (§2023:8.5.3.1). Meaningful only when <see cref="IsDynamicLength"/> is set.</summary>
    public DynamicLengthStructure? DynStructure { get; set; }

    /// <summary>The start of this view's window within its class's concatenated image (0 for a whole-area redefiner;
    /// &gt;0 for a partial-overlap view or a RENAMES sub-span). Meaningful only when <see cref="Class"/> is set.
    /// One writer: <c>RedefinesClassLayout.AssignClassOffsets</c>, the classifier's offset walk, shared by the cell forcer
    /// (the walk runs after construction, so the property cannot be init-only).</summary>
    public int ClassOffset { get; internal set; }

    /// <summary>In a cell-backed class: this item's component ordinal in its scope (<see cref="CellComponents"/>), for a dynamic-length item or a dynamic-capacity table the slot it rides in its
    /// occurrence 1 (<see cref="DynSlotWindow"/>, <c>StorageCell.DynTableAt</c>), for any other item the ordinal of its
    /// first component. -1 outside a cell-backed class. One writer: <c>DataBinder.AssignCellComponents</c>, reached
    /// from the cell forcer.</summary>
    public int ClassDynOrdinal { get; internal set; } = -1;

    /// <summary>The start of this view's window within its class's shared area expressed in bits: the unit
    /// §2023:13.18.44.4 GR1 itself uses ("Storage association … starts at the first bit of the data item referenced by
    /// data-name-2 and continues over an area sufficient to contain the number of bits required"). For every
    /// byte-aligned item it is simply <c>8 × <see cref="ClassOffset"/></c>; it differs only for a
    /// <c>USAGE BIT</c> member that §2023:8.5.1.6.3 places at a bit position inside a shared byte.
    /// Same single writer and same meaningfulness condition as <see cref="ClassOffset"/>.</summary>
    public int ClassBitOffset { get; internal set; }

    /// <summary>The canonical storage representation of this elementary item (null for a group, a group emits as a
    /// record struct and answers its image facts recursively over children). Computed once by
    /// <c>StorageFormPass</c> after all facts are known; that pass is the sole writer, which the internal setter
    /// reflects. Reading before the pass has run answers null, and the <see cref="StoreAsImage"/> projection then
    /// answers false.</summary>
    public Model.StorageForm? Storage { get; internal set; }

    /// <summary>The level-66 RENAMES entries attached to this record (a 01/FD/SD owner). They are not storage
    /// children (they add no storage, ISO §2023:13.18.45): kept here so layout / struct emission ignores them while
    /// reference resolution can still find them.</summary>
    public List<DataItem> Renames66 { get; } = [];

    /// <summary>The containing group, or <see langword="null"/> for a top-level (01/77) item.</summary>
    public DataItem? Parent { get; set; }

    /// <summary>The DATA DIVISION section this item is described in, the fact the section-worded syntax rules
    /// read (ISO §2023:12.4.5.8.3 SR2: the FILE STATUS item "defined in the working-storage, local-storage, or linkage
    /// section"; §2023:13.18.43.3 SR6 states the same set for RECORD … DEPENDING ON): its root's
    /// <see cref="RootSection"/>, because an entry subordinate to an 01 is described in the 01's section. Null for an
    /// item no section describes (a compiler temporary). A rule that asks whether a root sits in this unit's section lists misses a GLOBAL item made visible from a
    /// containing program, which never does. Stored on the item, the fact travels with it.</summary>
    public EntrySection? Section => Root.RootSection;

    /// <summary>The level-1/77 record this item belongs to: itself for a top-level entry. One answer for every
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

    /// <summary>The section a level-1/77 root is written in: written by <c>DataEntryBinder.BindEntries</c> (and on the
    /// synthesized implied FD record); null on every subordinate, which reads its root's through
    /// <see cref="Section"/>.</summary>
    public EntrySection? RootSection { get; set; }

    /// <summary>True for a synthesized compiler temp (a user-function result temp or an object-property temp,
    /// <c>CompilerTemps.Create</c>, the one constructor, sets it). A temp wears the same bound shapes
    /// as declared data, so a rule whose text admits "a data item" and excludes functions (§2023:15.43.3 AR1's shape,
    /// §2023:8.5.2.12 items 6/7 make functions category numeric too, which is why the exclusion must be written)
    /// needs this positive is-a-declared-item discrimination.</summary>
    public bool IsCompilerTemp { get; internal set; }

    /// <summary>True for an item the repository decoder built from an assembly's record (<c>RepositoryCodec</c>'s one
    /// <c>Item</c> constructor), and for the compiler temporary cloned from one (<c>CompilerTemps.Create</c> reads its
    /// model's): no DATA DIVISION entry of this compilation describes it, so no entry-level check of this compilation (an
    /// edition introduction gate, COBOL0900) fires on it. An item of the compilation's own sources, a same-file
    /// function's RETURNING item or a same-file class's property included, is not imported: its entry is walked by
    /// the gate. The one fact a statement binder asks to know whether the gate has already refused a compile that names
    /// the item.</summary>
    public bool IsImported { get; init; }

    /// <summary>True for a group item (has children, no PICTURE).
    /// <para>This is the completed form. Entry bind synthesizes a picture-less usage's profile onto an entry before its
    /// subordinates are parsed (<see cref="PicIsUsageSynthesized"/>), so `01 G USAGE BINARY-LONG. 05 A.` holds a PICTURE
    /// profile on its header until <c>UsageInheritancePass</c> sheds it (§2023:13.18.60.4 GR1, "and not to the
    /// group itself"), and a pass that runs before it and asks "is this a group?" gets false. The description copies
    /// (TYPE, SAME AS) run first and ask <see cref="HasSubordinates"/>, which is true of the entry whatever header it
    /// still carries.</para></summary>
    public bool IsGroup => Pic is null && Children.Count > 0;

    /// <summary>True when the entry has subordinate entries, a group ENTRY, whatever profile its header still holds
    /// (<see cref="IsGroup"/>'s remarks): the question a pass that precedes the usage walk asks of a description it copies.
    /// <para>Its negation is §2023:8.5.1.3.1's own test of an elementary item, and the one place either direction of the
    /// picture-placement rule asks it (<c>CheckPictureRequiredPass</c>, and <c>CheckClauseSubjectsPass</c> for the clauses
    /// §2023:13.16.3 SR11 confines to an elementary item): "The most basic subdivisions of a record, that is, those not further
    /// subdivided, are called elementary items." An entry is elementary in the source's sense exactly when nothing is
    /// subordinate to it, a property of the written hierarchy, never of <see cref="IsElementary"/>, which is defined as
    /// <c>Pic is not null</c> and would make both guards circular.</para></summary>
    public bool HasSubordinates => Children.Count > 0;

    /// <summary>An entry that is neither a group nor elementary: no PICTURE and no subordinate entries, the population of
    /// §2023:13.16.3 SR8's closing guard ("For any other entry describing an elementary item, a PICTURE clause shall be
    /// specified except as indicated in Syntax rule 9"; <c>CheckPictureRequiredPass</c>) and of SR9's VALUE-implied PICTURE
    /// (<c>SynthesizeImpliedPicturesPass</c>).
    /// <para>The test cannot be <see cref="IsElementary"/>, which is defined as <c>Pic is not null</c>: asking it about a
    /// picture-less item is vacuously false and the guard would never fire. "Elementary" in SR8's sense is a property of the
    /// SOURCE (<see cref="HasSubordinates"/>), so the predicate is the child count.</para>
    /// <para>Levels 66 (RENAMES) and 88 (condition-name) are not data description entries in Format 1's sense
    /// (§2023:13.16.2 Formats 2-4) and never carry a PICTURE, so they are excluded by level.</para>
    /// <para>An unexpanded <c>TYPE</c> or <c>SAME AS</c> reference is excluded too, and by the rule's own words: SR8 governs
    /// "any other entry describing an elementary item", and such an entry describes nothing, §2023:13.18.57.4 GR1 and
    /// §2023:13.18.49.4 GR1/GR2 give it the referenced entry's description. The exclusion bites for the SR9 synthesis, which
    /// runs before <c>ExpandTypesPass</c>, so a TYPE subject's own VALUE never implies a PICTURE of its own
    /// (<c>01 W TYPE U VALUE "QRSTUV".</c> takes U's size). By the time the SR8 guard runs, every reference (a TYPEDEF
    /// template member's included, since each declaration is completed as a declaration) is expanded, or
    /// refused and given a recovery profile.</para></summary>
    public bool IsPictureLessLeaf =>
        Pic is null && !HasSubordinates && Level is not (66 or 88) && TypeRefName is null && SameAs is null;

    /// <summary>A group entry carrying a VALUE clause, format 1 (<see cref="RawValue"/>) or, per §2023:13.18.63.3 SR16,
    /// format 2 (<see cref="TableValues"/>), written or assumed: the subject of the group-level VALUE screen
    /// (<c>CheckGroupValueDeclarationsPass</c>, ISO §2023:13.18.63.3 SR13/SR14).</summary>
    public bool HasGroupValue => IsGroup && HasInitialValue;

    /// <summary>The entry has a format 1 or format 2 VALUE clause (§2023:13.18.63.2), written or assumed.</summary>
    internal bool HasInitialValue => RawValue is not null || TableValues is not null;

    /// <summary>The group-item question in the entry's own form: the entry has subordinates and no PICTURE the program
    /// wrote (<see cref="Pic"/> absent, or the profile entry bind synthesized for a picture-less usage,
    /// <see cref="PicIsUsageSynthesized"/>, which the usage walk sheds). Equal to <see cref="IsGroup"/> once that walk has
    /// run; before it, true of `01 G USAGE BINARY-LONG. 05 E.` where <see cref="IsGroup"/> is false. The group-kind
    /// classifier (<c>ItemCategory.GroupKindsOf</c>) asks this, so a pass that precedes the walk (the SAME AS expansion's
    /// §2023:13.18.49.4 GR3 / GR5 ancestor transfer) sees the enclosing group as the group it is.</summary>
    public bool IsGroupEntry => Children.Count > 0 && (Pic is null || PicIsUsageSynthesized);

    /// <summary>True for an elementary item (has a PICTURE).</summary>
    public bool IsElementary => Pic is not null;

    /// <summary>The generated <c>record struct</c> type name for a group item (unique via <see cref="Uid"/>).</summary>
    public string StructName => "_T_" + Uid;

    /// <summary>The name a type or a body refers to the item's <see cref="StructName"/> by: with the class that declares it when other classes of the module name it too (<see cref="ItemUid.SharedBy"/>).</summary>
    public string StructTypeName => Uid.SharedBy is { } home ? home + "." + StructName : StructName;

    /// <summary>The generated runtime <c>NumProfile</c> field name for a numeric item (unique via <see cref="Uid"/>).</summary>
    public string ProfileName => "_P_" + Uid;

    /// <summary>The one carrier decision's item half: true when this elementary item (one occurrence of
    /// it) is held in a C# <see cref="string"/>, its PICTURE/USAGE is a string carrier (<see cref="PicInfo.IsStringCarrier"/>:
    /// alphanumeric, numeric-edited, national, boolean) or it is a numeric leaf the binder stores as its character image
    /// (<see cref="StoreAsImage"/>). <see cref="Carrier"/> answers <see cref="CarrierKind.String"/> for an elementary item exactly when
    /// this is true, and every "is this leaf string-carried" consumer (the character-image codec, the activation-boundary
    /// crossing form, the CALL marshaling, the group VALUE distribution) reads it, keeping only its own extra arms (a group,
    /// a REDEFINES view, a character-form numeric). A group answers false: it is carried as its record struct.</summary>
    public bool IsStringCarrier => IsElementary && (StoreAsImage || Pic is { IsStringCarrier: true });

    /// <summary>The carrier of a single occurrence of this elementary item: <see cref="CarrierKind.String"/> for an
    /// <see cref="IsStringCarrier"/> leaf, else its picture's carrier, and <see cref="CarrierKind.Unstored"/> for a group (carried as
    /// its record struct, <see cref="StructName"/>) and for a description with no picture.</summary>
    public Carrier Carrier => IsGroup ? Carrier.Unstored : HeldInPlace ? Carrier.CharactersInPlace : IsStringCarrier ? Carrier.String : Pic?.Carrier ?? Carrier.Unstored;

    /// <summary>The type the listing's data map names for this item's field: the type of one occurrence (a group's record-struct
    /// name, an object reference's class, else <see cref="Carrier"/>'s <see cref="Model.Carrier.KeyText"/>), as an array for a fixed OCCURS table, and for a table
    /// of dynamic capacity the COBOL fact, a dynamic table of that type, never the runtime's generic class that holds it (the map's OCCURS DYNAMIC phrases say the rest).</summary>
    public string ListedFieldType
    {
        get
        {
            string element = IsGroup ? StructName : Carrier.Kind is CarrierKind.ObjectReference ? ListedClassName(Carrier.Class) + "?" : Carrier.KeyText;
            return IsDynamicTable ? $"dynamic table of {element}" : Occurs is not null ? element + "[]" : element;
        }
    }

    /// <summary>The class a reference is typed by, as the data map shows it: a type of another module or of the runtime by <c>global::</c> and its full name, which tells it from a type of this
    /// module of the same name. A name with a lower-case letter (<c>CobolObject</c>) is of no module's type, whose name is an upper-case fold (<see cref="CsNames.WordIdentifier"/>), so it is shown alone.</summary>
    private static string ListedClassName(ClrTypeName cls) => cls.Module is null || cls.Name.Any(char.IsLower) ? cls.Name : $"global::{cls.FullName}";
}
