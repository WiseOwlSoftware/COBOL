// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// The INITIALIZE bound nodes, made by Binding/Procedure/Verbs/InitializeBinder.cs and consumed by the emitter,
// BoundStores, UsageCollectionPass and the source-generated visitor.

/// <summary><c>INITIALIZE</c> (ISO §2023:14.9.20), expanded at bind time into the spec's series of implicit elementary
/// MOVEs (§2023:14.9.20.4 GR4), there is no runtime INITIALIZE: each action is one per-elementary store (the full MOVE
/// conversion/editing/padding/truncation rules apply at emit, through the one MOVE path) or a per-occurrence loop
/// over a table dimension (GR5b2, every occurrence of a table element is a possible receiving operand). Multiple
/// identifier-1 expand in source order as separate statements (GR3); elementary receivers within a group appear in
/// definition order (GR8).</summary>
public sealed record BoundInitialize(IReadOnlyList<InitializeAction> Actions) : BoundStatement, IBoundImplicitOperands
{
    /// <summary>identifier-1 as the statement wrote it, or null for the compiler's own ALLOCATE lowering. The one operand INITIALIZE
    /// explicitly references (X3.23-1985 USE FOR DEBUGGING general rule 5: "explicitly references"; rule 9: a group reference does not
    /// reference its subordinates); the elementary stores of <see cref="Actions"/> are what the statement means.</summary>
    public Place? Written { get; init; }

    /// <summary>True for the INITIALIZE that <c>ALLOCATE … INITIALIZED</c> performs (ISO §2023:14.9.3.4 GR7), which the program never wrote.</summary>
    public bool AllocateImplicit { get; init; }

    /// <summary>COBOL-85 only: the identification steps of identifier-1 and of the REPLACING phrase's identifier-2s (the statement pre-ops their
    /// subscripts registered), run again before each store. §1985:VI.6.17.4 GR2 performs "all operations ... as if a series of MOVE statements had been
    /// written, each of which has an elementary item as its receiving field", and §1985:VI.6.19.4 GR2 evaluates each one's subscripts immediately before
    /// its data is moved, as <see cref="BoundCorresponding.PairIdentification"/> does for a pair of MOVE CORRESPONDING (docs/conformance D-INIT85). Empty
    /// from COBOL-2002, whose identifier-1 is identified once, at the start of its implicit statement (§2023:14.6.4 GR7).</summary>
    public IReadOnlyList<BoundStatement> StoreIdentification { get; init; } = [];

    /// <summary>The places of the expansion that the program did not write: the receiving places below <see cref="Written"/> (a group's
    /// members and a table's occurrences), or every receiver of the ALLOCATE lowering. (The places each per-occurrence loop's count reads are
    /// no reference either: <c>BoundReferences</c> reads no <see cref="AllCount"/> as one.)</summary>
    public IEnumerable<object> ImplicitOperands
    {
        get
        {
            if (Written is null && !AllocateImplicit) yield break;
            foreach (var place in Receivers())
                if (!ReferenceEquals(place, Written)) yield return place;
        }
    }

    /// <summary>Every place the expansion stores into, in action order (<see cref="InitializeAction.Receivers"/>): the one answer
    /// to "which items does this INITIALIZE store into" that <c>BoundStores</c> and <see cref="ImplicitOperands"/> both read.</summary>
    public IEnumerable<Place> Receivers() => Actions.SelectMany(a => a.Receivers());

    /// <summary>Whether a store of the expansion runs whatever the counts and the occurrence are, and so identifies <see cref="Written"/>. An expansion that selected no item,
    /// or only the items of a loop that may run no times or of an occurrence that may have no value, does not (§2023:14.9.20.4 GR5, GR8).</summary>
    public bool StoresUnconditionally => Actions.Any(a => a is not (InitializeLoop or InitializeOccurrenceSelect));

    /// <summary>The REPLACING phrase as written, each category-name (a §2023:5.2.6.4 SET) with its identifier-2 /
    /// literal-1, for the rule that is asked of the phrase rather than of any receiver: §2023:14.9.20.3 SR4, "a MOVE
    /// statement with identifier-2 or literal-1 as the sending item and an item of the specified category as the
    /// receiving operand shall be valid". Its edition-gated half, §2023:14.9.25.3 SR5's figurative→numeric rows, is
    /// the <c>VersionConformancePass</c>'s, which is why the phrase rides the node.
    /// Every implicit INITIALIZE statement of §2023:14.9.20.4 GR3 carries the one phrase it was written with. Empty
    /// when no REPLACING phrase is specified.</summary>
    public IReadOnlyList<InitializeReplacingItem> Replacing { get; init; } = [];

    /// <summary>Whether an implicit SET of the expansion sends a function-pointer's content (<see cref="InitializeSetFrom"/>), which only the REPLACING
    /// phrase does (§2023:14.9.20.4 GR4 and GR6b): §2023:14.9.39.4 GR14 screens the address, so the statement can raise.</summary>
    internal bool SetsFunctionPointer =>
        Replacing.Any(r => r.Sender is BoundFieldOperand { Place.Item.Pic.Category: PicCategory.FunctionPointer });
}

/// <summary>One REPLACING item: the category-name set, its sending operand (§2023:14.9.20.2) and that operand as the source writes it, for a
/// message. <paramref name="AddressOf"/> is the operand of the ADDRESS phrase, as written, when identifier-2 is a data-address-identifier: a
/// restriction of its item is then that operand's (§2023:8.4.3.11.4 GR2), and of no USAGE clause.</summary>
public sealed record InitializeReplacingItem(InitializeCategorySet Categories, BoundOperand Sender, string Written, string? AddressOf);

/// <summary>One step of an expanded INITIALIZE. A <c>[BoundNode]</c> container root: the generated
/// <c>IInitializeActionVisitor&lt;T&gt;</c> is the one dispatch over its leaves (the emitter's and <c>UsageCollectionPass</c>'s), so
/// a new action is a compile error in every consumer, and the generated value walk reads each leaf's operands through it.</summary>
[BoundNode]
public closed record InitializeAction
{
    /// <summary>The places this step stores into, its nested steps' included (§2023:14.9.20.4 GR4: each implicit statement has
    /// an elementary data item as its receiving operand). A method, not a property: a derived answer, which no walk reads.</summary>
    public abstract IEnumerable<Place> Receivers();
}

/// <summary>One implicit elementary MOVE (ISO §2023:14.9.20.4 GR4, "Otherwise, the implicit statement is: MOVE
/// sending-operand TO receiving-operand"): the <see cref="BoundMove"/> itself, stored under the MOVE rules (§2023:14.9.25,
/// conversion, editing, JUSTIFIED/padding, truncation).
/// <para>The MOVE is bound, not a pair the emitter turns into one. <c>MoveBinder.BindMoveOf</c> builds it with
/// <see cref="ImplicitMovePhrase.Initialize"/>, exactly as it builds every FROM / INTO phrase's. Binding is where
/// <c>MoveBinder.MarkFillImageStorage</c> collects which numeric receivers hold a character image (the
/// <c>StoreAsImage</c> fact <c>StorageFormPass</c> consumes); a move built at emit time comes after both, and a fill
/// stored into such a receiver would find no image backing and abort the run unit.</para></summary>
public sealed record InitializeStore(BoundMove Move) : InitializeAction
{
    /// <summary>The one receiving operand (GR4: "each of which has an elementary data item as its receiving operand").</summary>
    public Place Target => Move.Targets[0];

    /// <summary>The sending operand (§2023:14.9.20.4 GR6), after any §2023:14.9.25.4 GR1 freeze the bind applied.</summary>
    public BoundOperand Source => Move.Source;

    /// <inheritdoc/>
    public override IEnumerable<Place> Receivers() => Move.Targets;
}

/// <summary>The VALUE-PHRASE store of a receiver a MOVE would transform: ISO §2023:14.9.20.4 GR6a.3
/// asks for a sending-operand that, "when moved to the receiving-operand with a MOVE statement, produces the same
/// result as the initial value of the data item as produced by the application of the VALUE clause", and for a
/// receiver whose MOVE edits, justifies or blanks, the raw VALUE literal is not that operand, because the VALUE
/// clause does none of those things to it (§2023:13.18.63.4 GR7 "initialization is not affected by a JUSTIFIED clause
/// and no editing takes place", GR8 BLANK WHEN ZERO "has no effect on initialization" for an alphanumeric or
/// national literal; §2023:13.18.63.3 SR11 for the editing characters of an alphanumeric-edited or national-edited
/// item). Moving <c>"AB CD"</c> to <c>PIC XXBXX</c> edits it a second time to <c>AB  C</c>. For such a receiver
/// the rule's result is the initial value, so the store renders that value through the one §2023:13.18.63 VALUE recipe
/// (<c>DataEmitter.ValueOf</c>), the recipe the item's own declaration, a report field's format-4 VALUE and
/// <c>SET condition-name TO TRUE</c> (§2023:14.9.39.4 GR6) already share, rather than through a MOVE that re-derives
/// it and cannot always reach it (no literal moved to <c>PIC X/XX</c> yields <c>QQQQ</c>).
/// <para><see cref="Raw"/> is the VALUE literal of the occurrence being initialized (<c>DataItem.ValueAt</c>).</para></summary>
public sealed record InitializeStoreValue(Place Target, string Raw) : InitializeAction
{
    /// <inheritdoc/>
    public override IEnumerable<Place> Receivers() => [Target];
}

/// <summary>The per-occurrence expansion of one OCCURS dimension (ISO §2023:14.9.20.4 GR5b.2, "if the elementary data
/// item is a table element, each occurrence of the elementary data item is a possible receiving-operand"): the body
/// repeats for <paramref name="Var"/> = 1‥<paramref name="Count"/>; nested dimensions nest loops, outermost first
/// (the loop variable is spliced into each body place's subscript position).
/// <para><paramref name="Count"/> is the one <see cref="AllCount"/> occurrence-count model (the same one a
/// <c>table(ALL)</c> intrinsic argument carries, §2023:15.3), not an integer, because §2023:14.9.20.4 GR8 does not fix the
/// count at the maximum: "For a variable-occurrence data item, the number of occurrences initialized is determined
/// by the rules of the OCCURS clause for a receiving data item", and §2023:13.18.38.4 GR8 then splits on where
/// data-name-1 lives, GR8a (outside the group) uses "the value of the data item referenced by data-name-1 at the
/// start of the operation", GR8b (inside, receiving) "the maximum length of the group". A dynamic-capacity table's
/// count is its current capacity (GR10). Three counts, one model, one renderer
/// (<c>PlaceTree.OccurrenceCount</c>) (an ODO table initializes its current count, not the declared maximum, and a dynamic arm does not abort the run unit).</para></summary>
/// <param name="Var">The loop counter, by its identity (<see cref="MethodLocal"/>): the backend names it.</param>
/// <param name="Count">The number of occurrences to initialize, evaluated as the operation starts.</param>
/// <param name="Body">The actions of one occurrence, in the order they run; their places read <paramref name="Var"/> as this
/// dimension's subscript.</param>
public sealed record InitializeLoop(MethodLocal Var, AllCount Count, IReadOnlyList<InitializeAction> Body) : InitializeAction
{
    /// <inheritdoc/>
    public override IEnumerable<Place> Receivers() => Body.SelectMany(b => b.Receivers());
}

/// <summary>The per-occurrence arm selector, the one place a receiver's sending-operand is allowed to differ
/// between occurrences of the same table element (ISO §2023:14.9.20.4 GR5c.1.c: an item is a receiving-operand when "a
/// table format VALUE clause is specified in the data description entry of the elementary item and that VALUE
/// clause specifies a value for the particular occurrence of the elementary data item"; GR6a3: "if the data item
/// is a table element, the literal in the VALUE clause that corresponds to the occurrence being initialized
/// determines the sending-operand").
/// <para>A Format-2 (table) VALUE keys a different literal to each occurrence, so the single bind-time action an
/// <see cref="InitializeLoop"/> body carries cannot express it, and the occurrences it does not key are not
/// receiving-operands under the VALUE phrase at all, which is why <paramref name="Otherwise"/> exists and is
/// nullable: those occurrences fall through GR5c to the REPLACING/DEFAULT arms, or to nothing.
/// <paramref name="Occurrences"/> are the run-time occurrence numbers of the subject's OCCURS chain that the
/// expansion does not pin at bind time, each an enclosing <see cref="InitializeLoop"/> variable, or a subscript
/// identifier-1 itself wrote as an expression (a typed position), most inclusive first, exactly the order §2023:13.18.63.3 SR20 keys the plan's subscript tuples by, so an
/// arm's <see cref="InitializeOccurrenceArm.When"/> spans index straight into them. Arms are tested in order and the
/// first that holds wins: they are written phrase by phrase from the LAST phrase of the clause back (§2023:13.18.63.4
/// GR15, "the value defined by the last specified FROM phrase in the VALUE clause is assigned to the table
/// element"), one arm per distinct literal of a phrase, each a rank range over the phrase's run,
/// so the select is O(literals written), never O(occurrences): a phrase over a hundred million elements is one
/// arm.</para></summary>
public sealed record InitializeOccurrenceSelect(
    IReadOnlyList<Position> Occurrences,
    IReadOnlyList<InitializeOccurrenceArm> Arms,
    InitializeAction? Otherwise) : InitializeAction
{
    /// <summary>The receivers of every arm and of the tail: the arms differ only in which literal reaches the receiver
    /// (§2023:14.9.20.4 GR5c.1.c), so each is a store into it.</summary>
    public override IEnumerable<Place> Receivers() =>
        Arms.SelectMany(a => a.Do.Receivers()).Concat(Otherwise?.Receivers() ?? []);
}

/// <summary>One arm of an <see cref="InitializeOccurrenceSelect"/>: the occurrence spans that take
/// <paramref name="Do"/> (any one of them holding). Never empty: an arm with no span is dropped at bind time.</summary>
public sealed record InitializeOccurrenceArm(IReadOnlyList<OccurrenceSpan> When, InitializeAction Do);

/// <summary>One residue class of one Format-2 (table) VALUE phrase over the select's run-time occurrence numbers
/// (<see cref="InitializeOccurrenceSelect.Occurrences"/>, indexed by position in that list): the occurrence numbers in
/// <paramref name="Pinned"/> equal their values (the dimensions on which the phrase's FROM and TO agree), and the
/// rank <c><paramref name="Constant"/> + Σ (occurrence − 1) × weight</c> over <paramref name="Terms"/> lies in
/// <paramref name="Lo"/>..<paramref name="Hi"/> at the position (rank − Lo) ≡ <paramref name="Residue"/> modulo
/// <paramref name="Modulus"/>, the literal list's length, §2023:13.18.63.4 GR13's cyclic reuse
/// (<see cref="TableValuePlan.RankForm"/>). With no term the rank is a bind-time constant the binder has already
/// found inside the span, and only <paramref name="Pinned"/> is tested.</summary>
public sealed record OccurrenceSpan(
    IReadOnlyList<(int Occurrence, int Value)> Pinned,
    IReadOnlyList<(int Occurrence, long Weight)> Terms,
    long Constant, long Lo, long Hi, int Modulus, int Residue);

/// <summary>An implicit <c>SET</c> … <c>TO NULL</c> (ISO §2023:14.9.20.4 GR4/GR6c): a data-pointer, program-pointer, or
/// object-reference receiver is initialized to its predefined NULL value. This is a SET, not a MOVE: it does not
/// route through the <see cref="InitializeStore"/> conversion/editing path; the lowering stores the item's
/// <see cref="PicInfo.InitialState"/> (the null of its class) directly into the place.</summary>
public sealed record InitializeSetNull(Place Target) : InitializeAction
{
    /// <inheritdoc/>
    public override IEnumerable<Place> Receivers() => [Target];
}

/// <summary>An implicit <c>SET</c> <paramref name="Target"/> <c>TO</c> <paramref name="Source"/> (ISO §2023:14.9.20.4
/// GR4, "if the category of a receiving-operand is data-pointer, function-pointer, message-tag,
/// object-reference, or program-pointer, the implicit statement is SET receiving-operand TO sending-operand",
/// with GR6b supplying identifier-2 as that sending-operand: "the sending-operand is the literal-1 or identifier-2
/// associated with the category specified in the REPLACING phrase").
/// <para>GR6a1/GR6a2 and every pointer row of GR6c's fill table give the
/// predefined NULL, which <see cref="InitializeSetNull"/> renders; GR6b does not, and writing NULL there would be
/// a wrong answer. This arm is reachable because <c>initializeCategory</c> carries
/// the standard's thirteen category-names, DATA-POINTER / FUNCTION-POINTER / OBJECT-REFERENCE / PROGRAM-POINTER
/// among them.</para>
/// <para>The emitter renders exactly what the explicit SET statement renders for the same operand pair,
/// <c>SetEmitter.EmitSetPointer</c>'s straight handle copy for the pointer family, <c>ObjectReferenceEmitter</c>'s Format-5
/// cast-and-copy (§2023:14.9.39.4 GR9, "reference copy") for an object-reference receiver, because §2023:14.9.20.4 GR4 does
/// not describe a similar statement, it names the SET statement.</para></summary>
public sealed record InitializeSetFrom(Place Target, Place Source) : InitializeAction
{
    /// <summary>The target alone: identifier-2 is the sender (§2023:14.9.20.4 GR6b).</summary>
    public override IEnumerable<Place> Receivers() => [Target];
}

/// <summary>A receiver the binder could not materialize as a typed place: the backend emits a loud runtime
/// guard, never a silent skip.</summary>
public sealed record InitializeErrorAction(string Feature) : InitializeAction
{
    /// <summary>None: the step stores nothing, it fails loud at run time.</summary>
    public override IEnumerable<Place> Receivers() => [];
}

/// <summary>The INITIALIZE data categories (ISO §2023:14.9.20.2 category-name, per §2023:8.5.2 class/category): all
/// thirteen of the words the printed general format encloses in its choice-indicator brace, one member each
/// (the grammar spells each of them).
/// <para>NATIONAL-EDITED is its own member even though GR6c's fill table gives it the same "Figurative constant
/// national SPACES" as NATIONAL: GR5c matches a REPLACING/TO VALUE category-name against the receiving operand's
/// §2023:8.5.2 category, and those are two different categories (§2023:8.5.2.10 vs §2023:8.5.2.11), so folding them would make
/// `REPLACING NATIONAL DATA BY …` reach a national-edited item the rule does not name.</para>
/// <para><see cref="MessageTag"/> is spellable as a category-name (§2023:8.9 reserves MESSAGE-TAG from 2023) and classifies a
/// USAGE MESSAGE-TAG receiver (<see cref="PicCategory.MessageTag"/>).</para>
/// <para>The ordinals are load-bearing: <see cref="InitializeCategorySet"/> is a bitmask over them, so the member
/// count must stay under 32, and every member must be reachable
/// from a grammar category-name.</para></summary>
public enum InitializeCategory
{
    Alphabetic, Alphanumeric, AlphanumericEdited, Numeric, NumericEdited, Boolean, National, NationalEdited,
    DataPointer, ProgramPointer, FunctionPointer, ObjectReference, MessageTag,
}

/// <summary>One <c>category-name</c>: which is a SET, not a word (ISO §2023:14.9.20.2 + §2023:5.2.6.4). The printed
/// figure encloses the thirteen category names in a brace carrying choice indicators, and §2023:5.2.6.4 reads them
/// "one or more of the alternatives contained within the choice indicators shall be specified, but any single
/// alternative shall be specified only once", so `REPLACING NUMERIC ALPHANUMERIC DATA BY SPACE` names one
/// category-name of two categories, and every rule that consumes a category-name (§2023:14.9.20.4 GR5c.1's "one of the
/// categories specified or implied in the VALUE phrase", GR5c2's "one of the categories specified in the
/// REPLACING phrase", GR6b's "associated with the category specified in the REPLACING phrase") is a membership
/// test, so a scalar could not hold a multi-category spelling.
/// <para>A bitmask rather than a set object: the whole thing is one <c>int</c> on the bind path, membership is one
/// AND, and the union that §2023:14.9.20.3 SR6 ("the same category shall not be repeated in a REPLACING phrase") and
/// §2023:5.2.6.4's "only once" both test is one OR, so the fourteenth category-name is a new enum member and nothing
/// else.</para></summary>
public readonly record struct InitializeCategorySet(int Mask)
{
    /// <summary>No category named. In the VALUE phrase this is ALL's representation (§2023:14.9.20.4 GR2, "if ALL is
    /// specified in the VALUE phrase it is as if all of the categories listed in category-name were specified"),
    /// so the ALL case is the absence of a restriction rather than a thirteen-bit constant that would have to be
    /// widened by hand whenever the standard adds a word.</summary>
    public bool IsEmpty => Mask == 0;

    /// <summary>§2023:5.2.6.4 membership: is <paramref name="c"/> one of the alternatives this category-name names?</summary>
    public bool Contains(InitializeCategory c) => (Mask & (1 << (int)c)) != 0;

    /// <summary>This set plus <paramref name="c"/> (idempotent, the caller diagnoses the repetition).</summary>
    public InitializeCategorySet With(InitializeCategory c) => new(Mask | (1 << (int)c));
}

/// <summary>Facts about <see cref="InitializeCategory"/> that the binder and the pure syntax checks both read:
/// kept beside the enum so there is exactly one copy of each.</summary>
public static class InitializeCategories
{
    /// <summary>Every member, once. Cached because <c>Enum.GetValues</c> allocates on every call and these scans
    /// run per REPLACING item.</summary>
    public static readonly InitializeCategory[] All = Enum.GetValues<InitializeCategory>();

    /// <summary>The five categories whose implicit statement is a <c>SET</c>, not a MOVE, ISO §2023:14.9.20.4 GR4,
    /// "if the category of a receiving-operand is data-pointer, function-pointer, message-tag, object-reference,
    /// or program-pointer, the implicit statement is SET receiving-operand TO sending-operand", which is also
    /// exactly the list §2023:14.9.20.3 SR3 (identifier-2 shall be specified) and SR4 (the SET shall be valid) name.
    /// One definition, read by both syntax checks, by the sender choice and by the receiver arm, so a sixth
    /// pointer-ish category is one entry rather than four edits that can drift apart.</summary>
    public static bool IsSetForm(InitializeCategory cat) =>
        cat is InitializeCategory.DataPointer or InitializeCategory.FunctionPointer
            or InitializeCategory.MessageTag or InitializeCategory.ObjectReference
            or InitializeCategory.ProgramPointer;

    /// <summary>The INITIALIZE category of the unique data item a reference-modified identifier-1 denotes (ISO
    /// §2023:8.4.3.3.4 GR5-GR6), read from <see cref="Table16Operand.Of(Place)"/> so that a slice's category has one
    /// reader. A reference-modified group is an elementary alphanumeric item (§2023:8.4.3.3.3 SR1).</summary>
    public static InitializeCategory RefModInitializeCategory(Place slice) => Table16Operand.Of(slice) switch
    {
        { Category: PicCategory.Alphanumeric, IsAlphabetic: true } => InitializeCategory.Alphabetic,
        { Category: PicCategory.National } => InitializeCategory.National,
        { Category: PicCategory.Boolean } => InitializeCategory.Boolean,
        _ => InitializeCategory.Alphanumeric,
    };

    /// <summary>The INITIALIZE category of an elementary item (ISO §2023:8.5.2 via §2023:14.9.20.2 category-name), or null
    /// when the item is excluded (GR5a1, an index data item is not a valid MOVE receiver; only SET stores it,
    /// §2023:14.9.39.4 GR2b). Alphanumeric-edited = an X/A picture with insertion symbols; alphabetic = an all-A picture
    /// (the COBOL-85 alphabetic-edited category folds into alphanumeric-edited per the 2023 categorization).</summary>
    public static InitializeCategory? InitializeItemCategory(DataItem item) => item.Pic switch
    {
        { Usage: Usage.Index } => null,
        { Category: PicCategory.Numeric } => InitializeCategory.Numeric,
        { Category: PicCategory.NumericEdited } => InitializeCategory.NumericEdited,
        { Category: PicCategory.Alphanumeric, EditMask: not null } => InitializeCategory.AlphanumericEdited,
        { Category: PicCategory.Alphanumeric, IsAlphabetic: true } => InitializeCategory.Alphabetic,
        { Category: PicCategory.Alphanumeric } => InitializeCategory.Alphanumeric,
        { Category: PicCategory.Boolean } => InitializeCategory.Boolean,     // GR6c: boolean → ZEROES
        // §2023:8.5.2.11 national-edited is its own category, and the `EditMask: not null` pair is what the model
        // carries it as (the same shape alphanumeric-edited uses, one arm above). GR6c fills it with "Figurative
        // constant national SPACES" (the same fill as national) but GR5c's category-name match must tell the
        // two apart, which a folded arm could not.
        { Category: PicCategory.National, EditMask: not null } => InitializeCategory.NationalEdited,
        { Category: PicCategory.National } => InitializeCategory.National,   // GR6c: national → SPACES
        // GR4/GR6c: pointer & object-reference receivers are initialized by an implicit SET … TO the predefined
        // NULL (data-pointer/program-pointer → NULL address, object-reference → NULL reference), not a MOVE.
        { Category: PicCategory.Pointer } => InitializeCategory.DataPointer,
        { Category: PicCategory.ProgramPointer } => InitializeCategory.ProgramPointer,
        { Category: PicCategory.FunctionPointer } => InitializeCategory.FunctionPointer,
        { Category: PicCategory.ObjectReference } => InitializeCategory.ObjectReference,
        { Category: PicCategory.MessageTag } => InitializeCategory.MessageTag,   // GR4/GR6c: message-tag → NULL
        _ => null,
    };

    /// <summary>The category-name's position in ISO §2023:14.9.25.3 TABLE 16, as a receiving operand, what
    /// §2023:14.9.20.3 SR4's second paragraph asks about: "For each of the other categories specified in the REPLACING
    /// phrase, a MOVE statement with identifier-2 or literal-1 as the sending item and <b>an item of the specified
    /// category</b> as the receiving operand shall be valid." The receiving operand of that hypothetical MOVE is
    /// the category, not any actual receiver, so the whole rule is a bind-time screen over the REPLACING phrase
    /// and needs no receiver walk.
    /// <para>The five SET-form categories return <see langword="null"/>: SR4's FIRST paragraph governs them and
    /// asks about a SET statement, which <c>InitializeRules.CheckInitializeReplacingSetCategoryAgrees</c>
    /// answers. Table 16 has no row or column for them at all (§2023:14.9.25.3 SR1 bars class index, message-tag,
    /// object and pointer from a MOVE outright) so returning a position for one would be inventing a cell.</para>
    /// <para>Table 16's receiving COLUMNS pair the edited forms with their plain ones ("Alphanumeric-edited,
    /// Alphanumeric"; "National, National-edited"; "Numeric, Numeric-edited"), which is why
    /// <see cref="Table16Operand.IsEdited"/> is set here for fidelity and read only by the table's row arms; the
    /// ALPHABETIC column is its own, carried by <see cref="Table16Operand.IsAlphabetic"/> over the storage model's
    /// PIC A fold.</para></summary>
    public static Table16Operand? Table16Receiver(InitializeCategory cat) => cat switch
    {
        InitializeCategory.Alphabetic => new Table16Operand(PicCategory.Alphanumeric, IsAlphabetic: true),
        InitializeCategory.Alphanumeric => new Table16Operand(PicCategory.Alphanumeric),
        InitializeCategory.AlphanumericEdited => new Table16Operand(PicCategory.Alphanumeric, IsEdited: true),
        InitializeCategory.Boolean => new Table16Operand(PicCategory.Boolean),
        InitializeCategory.National => new Table16Operand(PicCategory.National),
        InitializeCategory.NationalEdited => new Table16Operand(PicCategory.National, IsEdited: true),
        InitializeCategory.Numeric => new Table16Operand(PicCategory.Numeric),
        InitializeCategory.NumericEdited => new Table16Operand(PicCategory.NumericEdited),
        _ => null,   // the five §2023:14.9.20.4 GR4 SET-form categories: SR4's first paragraph, not Table 16
    };

    /// <summary>The category's printed category-name (ISO §2023:14.9.20.2), for diagnostics: a message about COBOL
    /// source names the COBOL word the programmer wrote, never the C# member spelling.</summary>
    public static string Spelling(InitializeCategory cat) => cat switch
    {
        InitializeCategory.Alphabetic => "ALPHABETIC",
        InitializeCategory.Alphanumeric => "ALPHANUMERIC",
        InitializeCategory.AlphanumericEdited => "ALPHANUMERIC-EDITED",
        InitializeCategory.Boolean => "BOOLEAN",
        InitializeCategory.DataPointer => "DATA-POINTER",
        InitializeCategory.FunctionPointer => "FUNCTION-POINTER",
        InitializeCategory.MessageTag => "MESSAGE-TAG",
        InitializeCategory.National => "NATIONAL",
        InitializeCategory.NationalEdited => "NATIONAL-EDITED",
        InitializeCategory.Numeric => "NUMERIC",
        InitializeCategory.NumericEdited => "NUMERIC-EDITED",
        InitializeCategory.ObjectReference => "OBJECT-REFERENCE",
        _ => "PROGRAM-POINTER",
    };
}
