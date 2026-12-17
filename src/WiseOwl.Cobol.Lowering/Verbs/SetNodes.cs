// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE SET STATEMENT AS EMIT-TREE NODES (kb/Work PB6874; the plan's P1a-4; DESIGN-emit-tree.md section 4). The second family conversion of the PB6838 pilot, after
/// <see cref="AlphanumericMove"/>: each format is built from <see cref="PlaceTree"/> for every place and <c>RuntimeRefs</c> for every runtime call, with no hole and no text of its own.
/// <para><b>What it converts.</b> SET Format 1 and 2 (<c>TO value</c>, <c>UP BY</c>/<c>DOWN BY</c>) over index-name and index-data-item receivers (native, or holding their image), and a Format 1 fixed-point numeric receiver held in its native carrier or its storage image (GR2c, the MOVE's store), with an amount that is an
/// integer or floating-point literal, an index-name, an index data item, or a fixed-point or floating-point numeric data item, held in its native carrier or stored as its image (<see cref="AmountOf"/>, three lanes); Format 3 (external switches); Format 4 (condition-names TO TRUE or FALSE, the VALUE recipe's node stored into the
/// conditional variable); Format 10 (a pointer moved by the same amounts); Format 13 (<c>SET LAST EXCEPTION TO OFF</c>); Format 14 (a
/// dynamic table's capacity) with the same amounts; Formats 7 (identifier receivers, no <c>ADDRESS OF</c> sender), 8, 9 and 17 (a handle copy); Formats 11 and 12 (the run unit's locale state);
/// the canonical floating-point values of Format 15; and Formats 9 and 8 with the address-identifiers <c>ENTRY</c> and <c>ADDRESS OF FUNCTION</c> whose not-found condition is not
/// checked (the numeric-content arm of Format 15 is the MOVE the binder built, <c>NumericMove</c>'s). The amount is evaluated ONCE through the landing <c>CobolIndex.TryAmount</c> (§2023:14.9.39.4 GR2a.1, GR3, GR29: a value that "does not
/// result in an integer", or lies outside the implementor range, is the unsuccessful statement with every receiver unchanged), and every receiver is stored inside the landing's success leg.</para>
/// <para><b>What it refuses, and keeps as text.</b> An amount that is an arithmetic expression or a function (its value is <c>NumericRenderer</c>'s text, the arithmetic family's
/// to convert), a floating-point numeric receiver, a receiver with object-property accessors
/// around its store, a place <see cref="PlaceTree"/> has no tree for (among them a receiver identified again at its store into a local its statement declared as text). A refusal builds nothing and allocates nothing, and the
/// statement keeps the text <see cref="SetEmitter"/> writes. Not built here, each with its owner in DESIGN-emit-tree.md: a conditional variable that is a REDEFINES view, an occurs-depending group or a group with no image, Format 5, ENTRY and ADDRESS OF FUNCTION with a checked
/// not-found condition (its raise is <c>EcEmitter</c>'s text), and every SET of an object-oriented unit (it has no tree).</para>
/// </summary>
internal static class SetNodes
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly EmitType RuleType = RuntimeRefs.Types.SetAmountRule;

    // ── Format 3 ───────────────────────────────────────────────────────────────────────────────

    /// <summary><c>SET mnemonic-name… TO {ON | OFF}</c> (§2023:14.9.39 Format 3, GR5): one assignment of the run unit's switch store per (switch, position) pair, in source order.</summary>
    public static bool TrySwitches(EmitContext ctx, BoundSetSwitches s, [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        statements = [.. s.Switches.Select(sw => (EmitStmt)b.Do(b.Call(RuntimeRefs.ExternalSwitches.Set, null, b.Constant(Text, sw.Name), b.Constant(Bool, sw.On))))];
        return true;
    }

    // ── Format 4 ───────────────────────────────────────────────────────────────────────────────

    /// <summary><c>SET condition-name… TO {TRUE | FALSE}</c> (§2023:14.9.39 Format 4): one store per (conditional variable, condition-name) pair, in source order, of the
    /// literal <see cref="SetEmitter.ConditionLiteral"/> chooses (GR6 the first VALUE literal, GR7 the FALSE literal), "placed in the conditional variable according to the rules for
    /// the VALUE clause": the one §2023:13.18.63 VALUE recipe's node (<see cref="DataEmitter.ValueOf"/>), stored into an ordinary group through its image
    /// (<see cref="PlaceTree.WriteGroupImage"/>, §2023:14.9.25.4 GR4) and into any other variable through <see cref="PlaceTree.Write"/> (a bit or national group by its
    /// value, §2023:13.18.29.4 GR1b and GR2b; a variable stored as its image takes the recipe's image, which its access path types as the string it is, kb/Work PB6890).
    /// False, and nothing is written, when any variable is a place <see cref="PlaceTree"/> builds no store for (a coded REDEFINES view, an occurs-depending group, a group
    /// with no image): the statement keeps <see cref="SetEmitter.EmitSet"/>'s text.</summary>
    public static bool TryConditions(EmitContext ctx, DataEmitter data, BoundSetConditions set, [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        var stores = ImmutableArray.CreateBuilder<EmitStmt>(set.Sets.Count);
        foreach (var (variable, condition, toTrue) in set.Sets)
        {
            var value = data.ValueOf(variable.Item, SetEmitter.ConditionLiteral(condition, toTrue));
            bool image = SetEmitter.TakesGroupImage(variable.Item);
            if (!PlaceTree.TryBuild(() => image ? tree.Places.WriteGroupImage(variable, value) : tree.Places.Write(variable, value), out var store)) return false;
            stores.Add(store);
        }
        statements = stores.ToImmutable();
        return true;
    }

    // ── Formats 1 and 2 ────────────────────────────────────────────────────────────────────────

    /// <summary>The statements of <c>SET receivers TO value</c> (Format 1) or of <c>SET index-names UP/DOWN BY amount</c> (Format 2; <paramref name="down"/> says which, and
    /// <paramref name="value"/> is then the amount), or false when any operand is refused. <paramref name="tableRange"/> is the edition's table-range test
    /// (<c>SetEmitter.SetIndexTableRange</c>, §2002:14.8.35.3 GR2a.1 and GR3b), which Format 1 applies only to an arithmetic-expression sender.</summary>
    public static bool TryIndexes(EmitContext ctx, ReceiverBracketEmitter brackets, DebugTriggerEmitter debug, IReadOnlyList<BoundSetTarget> targets, BoundExpr value,
        bool? down, bool tableRange, [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        // A Format 1 receiver is identified immediately before its value is changed, into the locals a debugging section of the statement reads (SetEmitter.IdentifiedAtStore);
        // Format 2's text augments the receiver as written, and so does its node.
        IReadOnlyList<BoundSetTarget> receivers = down is null
            ? [.. targets.Select(t => t is SetPlaceTarget sp ? sp with { Place = debug.IdentifiedAtStore(sp.Place) } : t)]
            : targets;
        for (int k = 0; k < targets.Count; k++)
            if (!IsTarget(targets[k], receivers[k], down is null, brackets, tree.Places)) return false;
        if (AmountOf(ctx, b, tree.Places, value, landed: true) is not { } amount) return false;
        string verb = down is { } d ? $"SET index-name {(d ? "DOWN" : "UP")} BY" : "SET index-name TO";
        var landing = Land(ctx, b, amount, down is null ? SetAmountRule.IndexTo : SetAmountRule.IndexBy, verb, "set");
        var stores = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var t in receivers)
        {
            var cell = t is SetIndexTarget ix ? tree.Places.IndexCellPlace(ix.IndexField) : null;
            long? highest = t is SetIndexTarget { Highest: { } h } && tableRange ? h : null;
            var current = cell is not null ? (EmitExpr)b.Load(cell) : tree.Places.Read(((SetPlaceTarget)t).Place);
            var landed = (EmitExpr)b.Load(b.LocalAt(landing.Value));
            EmitStmt store;
            if (down is { } dir)
            {
                var by = Widen(b, landed);
                var result = highest is { } top
                    ? b.Call(RuntimeRefs.SetIndexTableRange.AugmentWithinTable, null, current, by, b.Constant(Bool, dir), b.Constant(Long, top), b.Constant(Text, verb))
                    : b.Call(RuntimeRefs.CobolIndex.Augment, null, current, by, b.Constant(Bool, dir), b.Constant(Text, verb));
                store = Store(b, tree.Places, t, cell, result);
            }
            else
            {
                store = Store(b, tree.Places, t, cell, landed);
                // §2002:14.8.35.3 GR2a.1: a value outside its table is unsuccessful for THAT receiver (an index-name receiver under the edition's table-range rule).
                if (highest is { } limit)
                    store = b.If(b.Call(RuntimeRefs.SetIndexTableRange.WithinTable, null, landed, b.Constant(Long, limit), b.Constant(Text, verb)), b.Block(store));
            }
            stores.Add(store);
        }
        statements = [.. landing.Declarations, b.If(landing.Succeeded, b.Block(stores.ToImmutable()))];
        return true;
    }

    /// <summary>⛔ THE AUGMENT OF A SET-STYLE TARGET BY ±<paramref name="amount"/> AS NODES (§2023:14.9.39.4 GR4a; <c>SetEmitter.AugmentSetTarget</c>'s index arms, which PERFORM VARYING and SEARCH
    /// ride too): an index-name's cell, or a native index data item, becomes <c>CobolIndex.Augment(index, (Int128)amount, down, detail)</c>, the guarded augment that raises EC-RANGE-INDEX
    /// rather than wrap. False for a receiver whose shape this does not build (a numeric data item's PICTURE store, a windowed index item), which the caller writes.</summary>
    public static bool TryAugment(EmitContext ctx, BoundSetTarget t, bool down, NumX amount, string detail, [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        EmitPlace? cell = null;
        EmitExpr current;
        switch (t)
        {
            case SetIndexTarget ix:
                cell = tree.Places.IndexCellPlace(ix.IndexField);
                current = b.Load(cell);
                break;
            case SetPlaceTarget { Place: var p } when p.Item is { StoreAsImage: false, Pic.Usage: Usage.Index } && tree.Places.TryRead(p, out var read) && EmitTypeText.Is(read.Type, Primitive.Int64):
                current = read;
                break;
            default:
                return false;
        }
        using var family = b.Family(EmitFamily.Set);
        var aligned = NumericRenderer.AlignNode(amount, 0);
        // Int128, not long: a 31-digit BY operand must reach the guard unwrapped.
        var by = aligned.Type switch
        {
            PrimitiveType { Kind: Primitive.Int128 } => aligned,
            PrimitiveType { Kind: Primitive.Int32 } => b.Convert(aligned, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int32),
            PrimitiveType { Kind: Primitive.Int64 } => Widen(b, aligned),
            _ => null,
        };
        if (by is null) return false;
        var result = b.Call(RuntimeRefs.CobolIndex.Augment, null, current, by, b.Constant(Bool, down), b.Constant(Text, detail));
        statements = [Store(b, tree.Places, t, cell, result)];
        return true;
    }

    /// <summary>The store of one receiver: an index-name's cell or an index data item takes the occurrence number unchanged (§2023:14.9.39.4 GR2a, GR2b); a numeric data
    /// item "is set to the occurrence number of the table element referenced by index-name-2" (GR2c), the integer stored through its PICTURE as the MOVE's store
    /// (<see cref="NumericMove.Stored"/>, <c>ArithmeticEmitter.StoreArith</c>'s truncating store as nodes), encoded as the item's image when the item holds one
    /// (<see cref="NumericMove.StoredImage"/>, <c>PlaceRenderer.WriteCarrier</c>'s image arm).</summary>
    private static EmitStmt Store(EmitBuilder b, PlaceTree places, BoundSetTarget t, EmitPlace? cell, EmitExpr value)
    {
        if (cell is not null) return b.Do(b.Store(cell, value));
        var place = ((SetPlaceTarget)t).Place;
        if (IsImageIndexItem(place))
            value = b.Call(RuntimeRefs.CobolNum.FormatImage_Int128_RefNumProfile, null, Widen(b, value), places.Profile(place.Item));
        else if (IsImageReceiver(place))
            value = NumericMove.StoredImage(b, new NumValue(value, 0), places.Profile(place.Item));
        else if (NumericReceiver(place.Item) is { } carrier)
            value = NumericMove.Stored(b, new NumValue(value, 0), places.Profile(place.Item), carrier);
        return places.TryWrite(place, value, out var store) ? store
            : throw new InvalidOperationException("a place that built a read has no store (PlaceTree.Write)");
    }

    /// <summary>A receiver this conversion stores (<paramref name="t"/> as written, <paramref name="receiver"/> as its store identifies it), whose store has no accessors
    /// around it: an index-name; a native index data item
    /// (§2023:14.9.39.4 GR2a and GR2b) whose read builds as a <c>long</c>; or, in Format 1 only (<paramref name="format1"/>, Format 2's receiving operand being index-name-3), a
    /// numeric data item held in its native carrier (GR2c, <see cref="NumericReceiver"/>) or in its storage image (<see cref="IsImageReceiver"/>) whose profile the unit
    /// can name.</summary>
    private static bool IsTarget(BoundSetTarget t, BoundSetTarget receiver, bool format1, ReceiverBracketEmitter brackets, PlaceTree places) => receiver switch
    {
        SetIndexTarget => true,
        SetPlaceTarget when t is SetPlaceTarget { Place: var written } && brackets.HasBrackets(written) => false,
        SetPlaceTarget { Place: var p } when p.Item is { StoreAsImage: false, Pic.Usage: Usage.Index } =>
            places.TryRead(p, out var read) && EmitTypeText.Is(read.Type, Primitive.Int64),
        SetPlaceTarget { Place: var p } when IsImageIndexItem(p) =>
            places.TryProfile(p.Item, out _) && places.TryRead(p, out var image) && EmitTypeText.Is(image.Type, Primitive.String),
        SetPlaceTarget { Place: var p } when format1 && p is MemberPlace or DynTablePlace && NumericReceiver(p.Item) is not null =>
            places.TryProfile(p.Item, out _) && places.TryRead(p, out _),
        SetPlaceTarget { Place: var p } when format1 && IsImageReceiver(p) =>
            places.TryProfile(p.Item, out _) && places.TryRead(p, out var numericImage) && EmitTypeText.Is(numericImage.Type, Primitive.String),
        _ => false,
    };

    /// <summary>A fixed-point numeric data item a SET stores the occurrence number into (§2023:14.9.39.4 GR2c) as its storage image: an elementary item stored as its image
    /// (<see cref="DataItem.StoreAsImage"/>) or the byte window of a REDEFINES view, the two places of <see cref="PlaceFacts.HoldsNumericImage"/> a SET receiver names; an
    /// index data item and a floating-point item are not.</summary>
    private static bool IsImageReceiver(Place p) =>
        HoldsImage(p) && p.Item is { IsGroup: false, Pic: { Category: PicCategory.Numeric, IsFloat: false, Usage: not Usage.Index } };

    /// <summary>An index data item that holds its storage image (a windowed item, a cell window: <see cref="HoldsImage"/>), whose eight occurrence-number bytes a SET receiver
    /// stores unchanged (§2023:14.9.39.4 GR2a and GR2b: <c>CobolNum.FormatImage</c> of the occurrence number through the item's profile, <c>SetEmitter.StoreSetTarget</c>'s
    /// windowed index arm, <c>PlaceRenderer.WriteCarrier</c>) and an amount decodes (<see cref="NumValue.OfImage"/>).</summary>
    private static bool IsImageIndexItem(Place p) => HoldsImage(p) && p.Item is { IsGroup: false, Pic.Usage: Usage.Index };

    /// <summary>A place of an elementary item whose storage is its image that SET reads and writes as that image: <see cref="NumValue.IsImagePlace"/>'s places
    /// that <see cref="PlaceFacts.HoldsNumericImage"/> answers for.</summary>
    private static bool HoldsImage(Place p) => NumValue.IsImagePlace(p) && PlaceFacts.HoldsNumericImage(p);

    /// <summary>The native carrier of a numeric data item a SET stores the occurrence number into (§2023:14.9.39.4 GR2c), <see cref="NumericMove.NativeCarrier"/>'s rule;
    /// null for an index data item and for every item the MOVE's store refuses.</summary>
    private static PrimitiveType? NumericReceiver(DataItem item) =>
        item.Pic is { Usage: Usage.Index } ? null : NumericMove.NativeCarrier(item);

    // ── Formats 7, 8, 9 and 17: a handle copy ───────────────────────────────────────────────────

    /// <summary>The kind of handle a pointer-format SET copies: it decides the family whose scope the nodes stand in, the runtime's NULL constant and the stem of the local a
    /// several-receiver statement evaluates the sender into (<c>EmitContext.SendOnce</c>'s).</summary>
    internal enum HandleKind { DataPointer, ProgramPointer, FunctionPointer, MessageTag }

    /// <summary><c>SET receiver… TO {NULL | sender}</c> over data pointers (Format 7, identifier-5 receivers only), program pointers (Format 9), function pointers (Format 8) and a message
    /// tag (Format 17): the sender's handle is evaluated once (§2023:14.9.39.4 GR12: "the address identified by identifier-6 is stored in each data item referenced by identifier-5 in the order specified"; GR14 and GR16 say the
    /// same of function and program pointers) and stored into each receiver in order. A receiver's "Item identification of the data item referenced by identifier-5 is done immediately before"
    /// its value is changed (GR12), so with ONE receiver that identifies
    /// at run time beside a sender that does, the sender is evaluated first into a local (<see cref="PlaceIdentification.SenderFirst"/>'s rule).</summary>
    public static bool TryHandleCopy(EmitContext ctx, HandleKind kind, IReadOnlyList<Place> receivers, Place? source, bool toNull, [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(kind switch { HandleKind.MessageTag => EmitFamily.MessagingAndTransactions, _ => EmitFamily.PointersAndAllocation });
        var nullRef = kind switch
        {
            HandleKind.DataPointer => RuntimeRefs.ManagedPointer.Null,
            HandleKind.ProgramPointer => RuntimeRefs.ProgramPointer.Null,
            HandleKind.FunctionPointer => RuntimeRefs.FunctionPointer.Null,
            _ => RuntimeRefs.MessageTag.Null,
        };
        var nothing = b.Load(b.FieldAt(null, nullRef));
        EmitExpr? sent = null;
        if (!toNull && !tree.Places.TryRead(source!, out sent)) return false;
        var sender = toNull ? nothing : sent!;
        // Every receiver's store builds before a local is allocated: a refusal leaves nothing behind.
        if (receivers.Any(r => !tree.Places.TryWrite(r, sender, out _))) return false;
        string stem = kind switch { HandleKind.DataPointer => SetEmitter.PointerStem, HandleKind.ProgramPointer => SetEmitter.ProgramPointerStem, _ => SetEmitter.FunctionPointerStem };
        var result = ImmutableArray.CreateBuilder<EmitStmt>();
        if (!toNull && kind != HandleKind.MessageTag && receivers.Count > 1)
        {
            // The sender is ONE operand outside the printed repetition: evaluated once into a local ahead of every store.
            var once = b.NewLocal(ctx.SendOnceName(stem), sender.Type);
            result.Add(b.LocalDecl(once, sender));
            foreach (var r in receivers) result.Add(tree.Places.Write(r, b.Load(b.LocalAt(once))));
        }
        else if (!toNull && kind != HandleKind.MessageTag && PlaceIdentification.SenderFirstApplies(new BoundFieldOperand(source!), receivers[0]))
            result.Add(PlaceIdentification.SenderFirst(b, true, new BoundFieldOperand(source!), receivers[0], sender, sender.Type, v => tree.Places.Write(receivers[0], v))!);
        else
            foreach (var r in receivers) result.Add(tree.Places.Write(r, sender));
        statements = result.ToImmutable();
        return true;
    }

    // ── Formats 8 and 9: a pointer to a unit located by name ───────────────────────────────────

    /// <summary><c>SET program-pointer… TO ENTRY {literal | identifier}</c> (Format 9 with the address-identifier of §2023:8.4.3.13): the named program is located ONCE through
    /// <c>ProgramRegistry.EntryOf</c> (GR1: the content of identifier-1, or the literal), and the result is stored into each receiver in order (§2023:14.9.39.4 GR16). A
    /// program not located leaves the NULL address, which is stored (§2023:8.4.3.13.4 GR4); with EC-PROGRAM-NOT-FOUND checked (<paramref name="checkNotFound"/>) the raise is
    /// <c>EcEmitter</c>'s text, so the statement keeps <c>PtrEmitter.EmitSetEntry</c>'s.</summary>
    public static bool TryEntry(EmitContext ctx, BoundSetEntry s, bool checkNotFound, [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (checkNotFound || ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        if (UnitName(ctx, b, tree.Places, s.NameLiteral, s.NamePlace) is not { } name) return false;
        var probe = b.Load(b.FieldAt(null, RuntimeRefs.ProgramPointer.Null));
        if (s.Targets.Any(t => !tree.Places.TryWrite(t, probe, out _))) return false;
        int id = ctx.Names.NextPtr();
        var nameLocal = b.NewLocal($"__ppNm{id}", Text);
        var notFound = b.NewLocal($"__ppNf{id}", Bool);
        var located = b.NewLocal($"__ppE{id}", RuntimeRefs.Types.ProgramPointer);
        var result = ImmutableArray.CreateBuilder<EmitStmt>();
        result.Add(b.LocalDecl(nameLocal, name));
        result.Add(b.LocalDecl(notFound));
        result.Add(b.LocalDecl(located, b.Call(RuntimeRefs.ProgramRegistry.EntryOf, null, b.Load(b.LocalAt(nameLocal)), b.AddressOf(b.LocalAt(notFound), EmitRefKind.Out))));
        foreach (var t in s.Targets) result.Add(tree.Places.Write(t, b.Load(b.LocalAt(located))));
        statements = result.ToImmutable();
        return true;
    }

    /// <summary><c>SET function-pointer… TO ADDRESS OF FUNCTION {function-prototype-name-1 | identifier-1}</c> (Format 8 with the address-identifier of §2023:8.4.3.12): the
    /// function is located ONCE through <c>ProgramRegistry.FunctionAddressOf</c> (§2023:8.4.3.12.4 GR1 and GR2, the externalized function-name), and when the receivers' prototype
    /// has a compile-time signature (<see cref="BoundSetFunctionAddress.ExpectedFormals"/> nonnegative) the located function is screened by
    /// <c>ProgramRegistry.FunctionSignatureMatches</c>: one of a different signature changes no receiver (§2023:14.9.39.4 GR14), and otherwise the address is stored into each
    /// receiver in order. A function not located leaves the NULL address, which is stored (§2023:8.4.3.12.4 GR4). With EC-FUNCTION-NOT-FOUND checked, or EC-FUNCTION-PTR-INVALID
    /// checked under a screen, the raise is <c>EcEmitter</c>'s text, so the statement keeps <c>PtrEmitter.EmitSetFunctionAddress</c>'s.</summary>
    public static bool TryFunctionAddress(EmitContext ctx, BoundSetFunctionAddress s, bool checkNotFound, bool checkInvalid,
        [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        bool screen = s.ExpectedFormals >= 0;
        if (checkNotFound || (screen && checkInvalid) || ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        if (UnitName(ctx, b, tree.Places, s.NameLiteral, s.NamePlace) is not { } name) return false;
        var probe = b.Load(b.FieldAt(null, RuntimeRefs.FunctionPointer.Null));
        if (s.Targets.Any(t => !tree.Places.TryWrite(t, probe, out _))) return false;
        int id = ctx.Names.NextPtr();
        var nameLocal = b.NewLocal($"__fpNm{id}", Text);
        var notFound = b.NewLocal($"__fpNf{id}", Bool);
        var located = b.NewLocal($"__fpA{id}", RuntimeRefs.Types.FunctionPointer);
        var result = ImmutableArray.CreateBuilder<EmitStmt>();
        result.Add(b.LocalDecl(nameLocal, name));
        result.Add(b.LocalDecl(notFound));
        result.Add(b.LocalDecl(located, b.Call(RuntimeRefs.ProgramRegistry.FunctionAddressOf, null, b.Load(b.LocalAt(nameLocal)), b.AddressOf(b.LocalAt(notFound), EmitRefKind.Out))));
        var stores = s.Targets.Select(t => tree.Places.Write(t, b.Load(b.LocalAt(located)))).ToImmutableArray();
        if (screen)
        {
            var bad = b.NewLocal($"__fpBad{id}", Bool);
            var matches = b.Call(RuntimeRefs.ProgramRegistry.FunctionSignatureMatches, null, b.Load(b.LocalAt(located)), b.Constant(Int, s.ExpectedFormals));
            result.Add(b.LocalDecl(bad, b.Unary(UnaryOp.Not, matches)));
            result.Add(b.If(b.Unary(UnaryOp.Not, b.Load(b.LocalAt(bad))), b.Block(stores)));
        }
        else
            result.AddRange(stores);
        statements = result.ToImmutable();
        return true;
    }

    /// <summary>The name an address-identifier locates a unit by (§2023:8.4.3.12.4 GR1 and §2023:8.4.3.13.4 GR1): the literal, or the content of identifier-1 formed in the
    /// compiled program's edition spelling (<c>ExternalizedNames.FormInEdition</c>, <c>RuntimeApi.ExternalizedNameInEdition</c>'s rule; at 2023 the content as it is). The
    /// content is the item's characters (<c>PtrEmitter.NameImage</c>, <c>OperandText.FieldImage</c>'s arms): an elementary alphanumeric or national item held in its own
    /// string field (<see cref="AlphanumericMove.HoldsItsCharacters"/>), a reference-modified item's slice (its read, §2023:8.4.3.3.4 GR6), and an alphanumeric or national
    /// group's value (<see cref="PlaceTree.SendingGroupValue"/>, §2023:13.18.29.4 GR2b and GR3); an item stored as its image keeps the text.</summary>
    private static EmitExpr? UnitName(EmitContext ctx, EmitBuilder b, PlaceTree places, string? literal, Place? place)
    {
        if (literal is not null) return b.Constant(Text, literal);
        if (place is null || NameCharacters(places, place) is not { Type: PrimitiveType { Kind: Primitive.String } } characters) return null;
        int level = ctx.Data.DialectLevel;
        return CobolNames.HasEditionSpelling(level) ? b.Call(RuntimeRefs.ExternalizedNames.FormInEdition, null, characters, b.Constant(Int, level)) : characters;
    }

    /// <summary>The characters of identifier-1 that name a unit (<see cref="UnitName"/>'s three places), or null for a place whose characters have no tree.</summary>
    private static EmitExpr? NameCharacters(PlaceTree places, Place place) => place switch
    {
        RefModPlace slice => places.TryRead(slice, out var read) ? read : null,
        { Item.IsGroup: true } group => PlaceTree.TryBuild(() => places.SendingGroupValue(group), out var value) ? value : null,
        _ => AlphanumericMove.HoldsItsCharacters(place) && places.TryRead(place, out var read) ? read : null,
    };

    // ── Format 10: a pointer moved by an amount ─────────────────────────────────────────────────

    /// <summary><c>SET pointer… {UP | DOWN} BY amount</c> (§2023:14.9.39 Format 10): the amount evaluates ONCE on its lane (<see cref="AmountOf"/>'s), and each pointer takes <c>CobolPtr.UpByAmount</c> of an
    /// exact scaled <c>Int128</c>, <c>UpByAmountReal</c> of a binary64 value or <c>UpByAmountDec</c> of a standard decimal one (<c>PtrEmitter.EmitSetPointerUpDown</c>'s three arms), each of which holds every rule over the statement: GR18's NULL trap, GR19's integrality test on the amount and
    /// GR20's range test on the resulting address. DOWN is a flag, never a negated amount, which at the carrier's boundary would be the overflow the guard exists to catch.</summary>
    public static bool TryPointerUpDown(EmitContext ctx, BoundSetPointerUpDown s, [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        if (AmountOf(ctx, b, tree.Places, s.Amount, landed: true) is not { } amount) return false;
        var moved = new List<(Place Target, EmitExpr Current)>();
        foreach (var t in s.Targets)
        {
            if (!tree.Places.TryRead(t, out var current) || !tree.Places.TryWrite(t, current, out _)) return false;
            moved.Add((t, current));
        }
        var by = b.NewLocal(SetEmitter.PointerAmountName(ctx.Names.NextPtr()), amount.LocalType);
        var result = ImmutableArray.CreateBuilder<EmitStmt>();
        result.Add(b.LocalDecl(by, amount.Lane == AmountLane.Scaled ? Exact(b, amount.Value) : amount.Value));
        foreach (var (target, current) in moved)
        {
            var amountBy = b.Load(b.LocalAt(by));
            var down = b.Constant(Bool, s.Down);
            var moveBy = amount.Lane switch
            {
                AmountLane.Binary64 => b.Call(RuntimeRefs.CobolPtr.UpByAmountReal, null, current, amountBy, down),
                AmountLane.Decimal => b.Call(RuntimeRefs.CobolPtr.UpByAmountDec, null, current, amountBy, down),
                _ => b.Call(RuntimeRefs.CobolPtr.UpByAmount, null, current, amountBy, b.Constant(Int, amount.Scale), down),
            };
            result.Add(tree.Places.Write(target, moveBy));
        }
        statements = result.ToImmutable();
        return true;
    }

    // ── Format 13 ──────────────────────────────────────────────────────────────────────────────

    /// <summary><c>SET LAST EXCEPTION TO OFF</c> (§2023:14.9.39 Format 13): the one runtime call that clears the last-exception status.</summary>
    public static bool TryClearException(EmitContext ctx, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        statement = b.Do(b.Call(RuntimeRefs.ExceptionState.Clear, null));
        return true;
    }

    // ── Formats 11 and 12: the locale ──────────────────────────────────────────────────────────

    /// <summary>The run unit's one <c>LocaleState</c>: <c>RunUnit.Current.Locale</c>.</summary>
    private static EmitExpr LocaleStateOf(EmitBuilder b) =>
        b.Call(RuntimeRefs.RunUnit.get_Locale, b.Call(RuntimeRefs.RunUnit.get_Current, null));

    /// <summary><c>SET LOCALE … TO …</c> (§2023:14.9.39 Format 11): one call on the run unit's locale state per (first operand, source) pair — GR22 sets the user default, GR23 the
    /// categories named from a locale-name, a saved locale or the defaults.</summary>
    public static bool TrySetLocale(EmitContext ctx, BoundSetLocale s, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Locale);
        EmitExpr? saved = null;
        if (s.SavedPointer is { } pointer && !tree.Places.TryRead(pointer, out saved)) return false;
        var state = LocaleStateOf(b);
        var categories = b.Constant(RuntimeRefs.Types.LocaleCategorySet, (int)s.Categories);
        EmitExpr Name() => b.Constant(Text, s.Locale!.External);
        var call = (s.SetsUserDefault, s.Source) switch
        {
            (true, LocaleSetSource.LocaleName) => b.Call(RuntimeRefs.LocaleState.SetUserDefaultFromLocale, state, Name()),
            (true, _) => b.Call(RuntimeRefs.LocaleState.SetUserDefaultFromSaved, state, saved!),
            (false, LocaleSetSource.LocaleName) => b.Call(RuntimeRefs.LocaleState.SetFromLocale, state, categories, Name()),
            (false, LocaleSetSource.SavedPointer) => b.Call(RuntimeRefs.LocaleState.SetFromSaved, state, categories, saved!),
            (false, LocaleSetSource.UserDefault) => b.Call(RuntimeRefs.LocaleState.SetFromUserDefault, state, categories),
            _ => b.Call(RuntimeRefs.LocaleState.SetFromSystemDefault, state, categories),
        };
        statement = b.Do(call);
        return true;
    }

    /// <summary><c>SET identifier TO LOCALE {LC_ALL | USER-DEFAULT}</c> (§2023:14.9.39 Format 12, GR26 and GR27): the saved-locale handle stored into the data-pointer.</summary>
    public static bool TrySaveLocale(EmitContext ctx, BoundSaveLocale s, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Locale);
        // The handle is a SavedLocalePointer, stored into the data-pointer's ManagedPointer: a reference conversion to the base.
        var saved = b.Convert(b.Call(RuntimeRefs.LocaleState.Save, LocaleStateOf(b), b.Constant(Bool, s.UserDefault)), RuntimeRefs.Types.ManagedPointer, ConversionKind.Reference, true);
        return tree.Places.TryWrite(s.Target, saved, out statement);
    }

    // ── Format 15: the canonical floating-point values ─────────────────────────────────────────

    /// <summary>One receiver of <c>SET CONTENT OF … TO {FLOAT-INFINITY | FLOAT-NOT-A-NUMBER | FLOAT-NOT-A-NUMBER-SIGNALING}</c> (§2023:14.9.39 Format 15, GR33 to GR35): the receiver's
    /// carrier written bit for bit from the encoding the binder recorded (<see cref="SetContentStore.IeeeBits"/>), through the runtime's one opaque from-bits call (a JIT floating
    /// constant would quiet a signaling NaN). A receiver stored through an image window keeps the text.</summary>
    public static bool TryIeeeStore(EmitContext ctx, SetContentStore st, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree || st.IeeeBits is not { } bits || st.Target.Item.StoreAsImage) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        var value = st.Target.Item.Pic!.IsSingle
            ? b.Call(RuntimeRefs.CobolFloat.FromBinary32Bits, null, b.Constant(new PrimitiveType(Primitive.UInt32), (uint)bits))
            : b.Call(RuntimeRefs.CobolFloat.FromBinary64Bits, null, b.Constant(new PrimitiveType(Primitive.UInt64), bits));
        return tree.Places.TryWrite(st.Target, value, out statement);
    }

    // ── Format 14 ──────────────────────────────────────────────────────────────────────────────

    /// <summary><c>SET capacity-register {TO | UP BY | DOWN BY} amount</c> (§2023:14.9.39 Format 14, GR29): the amount landed once (it must be a nonnegative integer), then the
    /// owning dynamic table's capacity set, raised or lowered through the runtime.</summary>
    public static bool TryCapacity(EmitContext ctx, BoundSetCapacity s, [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        if (AmountOf(ctx, b, tree.Places, s.Amount, landed: true) is not { } amount) return false;
        if (!PlaceTree.TryBuild(() => tree.Places.PathValue(s.Table, AccessDir.Sending), out var receiver)) return false;
        var landing = Land(ctx, b, amount, SetAmountRule.Capacity, $"SET capacity-register {SetCapacityKinds.Text(s.Kind)}", "cap");
        var method = s.Kind switch
        {
            SetCapacityKind.To => RuntimeRefs.CobolDynTable_1.SetCapacity,
            SetCapacityKind.UpBy => RuntimeRefs.CobolDynTable_1.CapacityUpBy,
            _ => RuntimeRefs.CobolDynTable_1.CapacityDownBy,
        };
        // SetCapacity takes the Int128 the runtime's amount rule is stated in; the by-forms take the landed long.
        EmitExpr landed = b.Load(b.LocalAt(landing.Value));
        if (s.Kind == SetCapacityKind.To) landed = Widen(b, landed);
        var call = b.Do(b.Call(PlaceTree.Instance(method, (GenericInstance)receiver.Type), receiver, landed));
        statements = [.. landing.Declarations, b.If(landing.Succeeded, b.Block(call))];
        return true;
    }

    // ── Format 16 ──────────────────────────────────────────────────────────────────────────────

    /// <summary><c>SET SIZE OF data-name TO amount</c> (§2023:14.9.39 Format 16): the dynamic-length item takes <c>CobolDynString.SetSize</c> of its current content and the amount
    /// evaluated once on its own lane, the runtime holding GR37 to GR39 (the sign and toward-zero truncation of the exact value, the clamp to the LIMIT, the space fill of grown
    /// positions): an exact amount as its scaled <c>Int128</c> (an unsigned 16-byte item's <c>UInt128</c> through that overload) and scale, a floating-point item's binary64
    /// value and a floating-point literal's decimal value on their own overloads, never lifted; <see cref="SetEmitter.SetSizeCall"/>'s arms, as nodes. The amount is
    /// <see cref="AmountOf"/>'s; an arithmetic expression and a place with no tree (a dynamic-length LINKAGE item, whose read is the runtime's agreement) keep the text.</summary>
    public static bool TrySize(EmitContext ctx, BoundSetSize s, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        if (AmountOf(ctx, b, tree.Places, s.Amount, landed: false) is not { } amount || !tree.Places.TryRead(s.Target, out var current)) return false;
        var limit = b.Constant(Int, s.MaxSize);
        var resized = amount.Lane switch
        {
            AmountLane.Binary64 => b.Call(RuntimeRefs.CobolDynString.SetSize_String_Double_Int32, null, current, amount.Value, limit),
            AmountLane.Decimal => b.Call(RuntimeRefs.CobolDynString.SetSize_String_CobolDec_Int32, null, current, amount.Value, limit),
            _ => b.Call(NumValue.IsUnsignedWide(amount.Value) ? RuntimeRefs.CobolDynString.SetSize_String_UInt128_Int32_Int32 : RuntimeRefs.CobolDynString.SetSize_String_Int128_Int32_Int32,
                null, current, amount.Value, b.Constant(Int, amount.Scale), limit),
        };
        return tree.Places.TryWrite(s.Target, resized, out statement);
    }

    // ── the landing ────────────────────────────────────────────────────────────────────────────

    /// <summary>The landing of one amount: its two declared locals, the call that says whether it succeeded, and the integral occurrence number it leaves.</summary>
    private readonly record struct Landing(ImmutableArray<EmitStmt> Declarations, EmitExpr Succeeded, Local Value);

    /// <summary>⛔ THE LANDING OF A SET AMOUNT (<c>SetEmitter.LandAmount</c>, one arm per lane): <c>Int128 __amtN = amount; … CobolIndex.TryAmount(__amtN, scale, rule, detail,
    /// out __setN)</c> for an exact scaled amount, <c>TryAmountReal</c> over a binary64 one and <c>TryAmountDec</c> over a standard decimal one, so the integrality and range
    /// tests of §2023:14.9.39.4 GR2a.1, GR3 and GR29 run on the value in its own domain. The names are the ones the text gives them, taken from the same counter, so a
    /// converted statement and a text one number their temporaries alike.</summary>
    private static Landing Land(EmitContext ctx, EmitBuilder b, Amount amount, SetAmountRule rule, string detail, string prefix)
    {
        var (rawName, valueName) = SetEmitter.LandingNames(ctx.Names.NextSet(), prefix);
        var raw = b.NewLocal(rawName, amount.LocalType);
        var value = b.NewLocal(valueName, Long);
        var rawValue = b.Load(b.LocalAt(raw));
        var ruleValue = b.Constant(RuleType, (int)rule);
        var detailText = b.Constant(Text, detail);
        var landed = b.AddressOf(b.LocalAt(value), EmitRefKind.Out);
        var succeeded = amount.Lane switch
        {
            AmountLane.Binary64 => b.Call(RuntimeRefs.CobolIndex.TryAmountReal, null, rawValue, ruleValue, detailText, landed),
            AmountLane.Decimal => b.Call(RuntimeRefs.CobolIndex.TryAmountDec, null, rawValue, ruleValue, detailText, landed),
            _ => b.Call(RuntimeRefs.CobolIndex.TryAmount, null, rawValue, b.Constant(Int, amount.Scale), ruleValue, detailText, landed),
        };
        var initial = amount.Lane == AmountLane.Scaled ? Exact(b, amount.Value) : amount.Value;
        return new Landing([b.LocalDecl(raw, initial), b.LocalDecl(value)], succeeded, value);
    }

    /// <summary>The lane a SET amount's value travels on to its consumer, <c>NumericRenderer</c>'s carriers of an amount (<see cref="NumXCarrier"/>): an exact scaled
    /// <c>Int128</c> (or an unsigned 16-byte item's <c>UInt128</c>), a binary64 <c>double</c>, or a standard decimal item's <c>CobolDec</c>.</summary>
    private enum AmountLane { Scaled, Binary64, Decimal }

    /// <summary>A SET amount's value, its scale (on <see cref="AmountLane.Scaled"/>; zero on the others, which carry their own exponent) and its lane.</summary>
    private readonly record struct Amount(EmitExpr Value, int Scale, AmountLane Lane)
    {
        /// <summary>The type of the local the amount is evaluated once into: the landing's <c>Int128</c> on the scaled lane, else the value's own type.</summary>
        public EmitType LocalType => Lane == AmountLane.Scaled ? Wide : Value.Type;
    }

    /// <summary>The amount of a SET (<c>NumericRenderer.Render</c> of it with no receiving context, as nodes, where a literal is <c>LiteralNum</c>'s whatever carrier it denotes), or null when it is none of these: an integer literal (its digits at its own scale,
    /// <see cref="NumericMove.Literal"/>: a <c>long</c> constant, or <c>Int128.Parse</c> past 18 digits); a floating-point literal (its exact value on the decimal lane,
    /// §2023:8.3.3.3.3 GR5, <see cref="NumericMove.FloatingLiteral"/>); an index-name or an index data item; a fixed-point numeric data item held in its native carrier or
    /// stored as its image; or a floating-point numeric data item, its binary64 read (<see cref="NumericMove.FloatRead"/>, or <see cref="NumValue.RealOfImage"/> for one
    /// stored as its image). <paramref name="landed"/> is <c>NumericRenderer.LandedAmount</c>'s question: an amount the landing or a pointer takes is lifted into the
    /// standard decimal item under the decimal engine (<c>NumericRenderer.DecOperand</c>: a data item's exact binary value rounded once by the engine's mode, a function's
    /// approximation by its shortest round-trip decimal), where SET SIZE takes the binary64 value as it is. An arithmetic expression is refused: its value is
    /// <c>NumericRenderer</c>'s expression text, which has no tree until the arithmetic family's expressions convert.</summary>
    private static Amount? AmountOf(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundExpr e, bool landed) => e switch
    {
        BoundNumLiteral { Text: var t } => NumericMove.Literal(b, t) is { } fixedPoint
            ? NumValue.Widened(b, fixedPoint.Unscaled) is { } wide ? new Amount(wide, fixedPoint.Scale, AmountLane.Scaled) : null
            : NumericMove.FloatingLiteral(ctx, b, t) is { } exact ? new Amount(exact, 0, AmountLane.Decimal) : null,
        BoundIndexRef ix => new Amount(Widen(b, b.Load(places.IndexCellPlace(ix.IndexField))), 0, AmountLane.Scaled),
        BoundNumRef { Place: var p } => IndexItem(b, places, p) ?? NumericItem(b, places, p) ?? FloatItem(ctx, b, places, p, landed),
        _ => null,
    };

    /// <summary>An index data item's occurrence number: its <c>long</c> read widened, or, for an item stored as its image, its eight bytes decoded through its own profile
    /// by the tree's one windowed reader (<see cref="NumValue.OfImage"/>, <c>NumericRenderer.WindowedNum</c>'s signed lane).</summary>
    private static Amount? IndexItem(EmitBuilder b, PlaceTree places, Place p)
    {
        if (p.Item is not { IsGroup: false, Pic.Usage: Usage.Index }) return null;
        if (p.Item.StoreAsImage)
            return NumValue.OfImage(b, places, p, SendingRef.Normal) is { } decoded ? new Amount(decoded.Unscaled, decoded.Scale, AmountLane.Scaled) : null;
        return places.TryRead(p, out var read) && EmitTypeText.Is(read.Type, Primitive.Int64) ? new Amount(Widen(b, read), 0, AmountLane.Scaled) : null;
    }

    /// <summary>A fixed-point numeric data item's value at its picture's scale (<c>NumericRenderer.FieldNumCore</c>'s native arm, which <c>SetEmitter.LandAmount</c> lands
    /// unchanged): its <c>long</c> or <c>ulong</c> carrier widened to <c>Int128</c> through <c>Int128</c>'s implicit operator, an <c>Int128</c> carrier as it is, and an
    /// unsigned 16-byte binary item's <c>UInt128</c> as it is, which each consumer takes on its own lane (<see cref="Exact"/> for the landing and the pointer, the
    /// <c>UInt128</c> overload for SIZE). An item stored as its image is its decoded value on the same two lanes (<see cref="NumValue.OfImage"/>, an ordinary sending
    /// reference). The landing then applies §2023:14.9.39.4 GR2a.1's and GR3's integrality and range rules to the scaled value (kb/Work PB6874). A floating-point item
    /// is <see cref="FloatItem"/>'s.</summary>
    private static Amount? NumericItem(EmitBuilder b, PlaceTree places, Place p)
    {
        if (p.Item is { StoreAsImage: true, Pic.IsFloat: false })
            return NumValue.OfImage(b, places, p, SendingRef.Normal) is { } decoded ? new Amount(decoded.Unscaled, decoded.Scale, AmountLane.Scaled) : null;
        if (p is not (MemberPlace or DynTablePlace)
            || p.Item is not { IsGroup: false, StoreAsImage: false, Pic: { Category: PicCategory.Numeric, IsFloat: false } pic }
            || !places.TryRead(p, out var read)) return null;
        if (NumValue.IsUnsignedWide(read)) return new Amount(read, pic.Scale, AmountLane.Scaled);
        return NumValue.Widened(b, read) is { } value ? new Amount(value, pic.Scale, AmountLane.Scaled) : null;
    }

    /// <summary>A floating-point numeric data item's value: its binary64 read as an ordinary sending operand (§2023:14.6.13.2 GR3's check for a standard floating-point
    /// usage), held in its native carrier (<see cref="NumericMove.FloatRead"/>) or stored as its image (<see cref="NumValue.RealOfImage"/>). An amount the landing or a
    /// pointer takes (<paramref name="landed"/>) under the decimal engine is lifted into the standard decimal item (<c>NumericRenderer.DecOperand</c>'s floating-point arms:
    /// <c>CobolDec.FromBinary64</c> of a data item's exact value at the engine's mode, <c>CobolDec.FromApproximation</c> of a function's frozen approximation).</summary>
    private static Amount? FloatItem(EmitContext ctx, EmitBuilder b, PlaceTree places, Place p, bool landed)
    {
        if ((NumericMove.FloatRead(b, places, p, SendingRef.Normal) ?? NumValue.RealOfImage(b, places, p, SendingRef.Normal)) is not var (real, approximate)) return null;
        if (!landed || !ArithmeticModes.IsDecimalEngine(ctx.CurrentOptions.Arithmetic)) return new Amount(real, 0, AmountLane.Binary64);
        var exact = approximate
            ? b.Call(RuntimeRefs.CobolDec.FromApproximation, null, real)
            : b.Call(RuntimeRefs.CobolDec.FromBinary64, null, real, b.Constant(RuntimeRefs.Types.CobolRounding, (int)NumericRenderer.IntermediateRoundingOf(ctx.CurrentOptions)));
        return new Amount(exact, 0, AmountLane.Decimal);
    }

    /// <summary>The amount as the exact scaled <c>Int128</c> the landing (<c>CobolIndex.TryAmount</c>) and the pointer's <c>CobolPtr.UpByAmount</c> take: an unsigned 16-byte
    /// item's <c>UInt128</c> through <c>CobolNum.Widen</c>, the unsigned-wide lane's one funnel into <c>Int128</c> (<c>NumericRenderer.LandedAmount</c>'s <c>DeU</c>), which
    /// raises the size-error condition for a value past <c>Int128</c> rather than wrapping it; every other amount is already the <c>Int128</c>.</summary>
    private static EmitExpr Exact(EmitBuilder b, EmitExpr amount) =>
        NumValue.IsUnsignedWide(amount) ? b.Call(RuntimeRefs.CobolNum.Widen, null, amount) : amount;

    /// <summary>A <c>long</c> occurrence number or index widened to the <c>Int128</c> a landing or a runtime parameter takes, through <c>Int128</c>'s implicit operator
    /// (<see cref="NumValue.Widened"/>'s <c>long</c> arm: the runtime catalogue's one reference to it, an operator).</summary>
    private static EmitExpr Widen(EmitBuilder b, EmitExpr value) => b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64);
}
