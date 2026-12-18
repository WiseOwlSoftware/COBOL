// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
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
/// <para><b>What it builds.</b> Every SET format but the pointer formats 7, 8, 9, 10 and 17 and the address-identifiers, which are <see cref="PtrEmitter"/>'s: Format 1 and 2
/// (<c>TO value</c>, <c>UP BY</c>/<c>DOWN BY</c>) over index-name, index-data-item and fixed-point numeric receivers (GR2a to GR2c), a receiver with object-property accessors
/// stored inside them; Format 3 (external switches); Format 4 (condition-names TO TRUE or FALSE, the VALUE recipe's node stored into the conditional variable); Format 13
/// (<c>SET LAST EXCEPTION TO OFF</c>); Format 14 (a dynamic table's capacity); Formats 11 and 12 (the run unit's locale state); Format 15's canonical floating-point values (its
/// numeric-content arm is the MOVE the binder built, <c>NumericMove</c>'s); Format 16 (a dynamic-length item's size). The amount of Formats 1, 2 and 14 is evaluated ONCE through
/// the landing <c>CobolIndex.TryAmount</c> (§2023:14.9.39.4 GR2a.1, GR3, GR29: a value that "does not result in an integer", or lies outside the implementor range, is the
/// unsuccessful statement with every receiver unchanged), and every receiver is stored inside the landing's success leg; PERFORM VARYING's index-name initialization takes the
/// same landing (<see cref="Landed"/>, §2023:13.18.38.4 GR2). The augment of an index (<see cref="Augment"/>) is the one PERFORM VARYING and SEARCH ride too.</para>
/// <para>A place <see cref="PlaceTree"/> states no tree for is a defect it reports by name (<see cref="PlaceTree.UnbuiltPlaceException"/>); a receiver no SET general rule
/// describes (a floating-point item) is refused by name.</para>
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
    public static ImmutableArray<EmitStmt> Switches(EmitContext ctx, BoundSetSwitches s)
    {
        var b = ctx.RequiredTree("SET mnemonic-name").Builder;
        using var family = b.Family(EmitFamily.Set);
        return [.. s.Switches.Select(sw => (EmitStmt)b.Do(b.Call(RuntimeRefs.ExternalSwitches.Set, null, b.Constant(Text, sw.Name), b.Constant(Bool, sw.On))))];
    }

    // ── Format 4 ───────────────────────────────────────────────────────────────────────────────

    /// <summary><c>SET condition-name… TO {TRUE | FALSE}</c> (§2023:14.9.39 Format 4): one store per (conditional variable, condition-name) pair, in source order, of the
    /// literal <see cref="SetEmitter.ConditionLiteral"/> chooses (GR6 the first VALUE literal, GR7 the FALSE literal), "placed in the conditional variable according to the rules for
    /// the VALUE clause": the one §2023:13.18.63 VALUE recipe's node (<see cref="DataEmitter.ValueOf"/>), stored into an ordinary group through its image
    /// (<see cref="PlaceTree.WriteGroupImage"/>, §2023:14.9.25.4 GR4) and into any other variable through <see cref="PlaceTree.Write"/> (a bit or national group by its
    /// value, §2023:13.18.29.4 GR1b and GR2b; a variable stored as its image takes the recipe's image, which its access path types as the string it is, kb/Work PB6890).</summary>
    public static ImmutableArray<EmitStmt> Conditions(EmitContext ctx, DataEmitter data, BoundSetConditions set)
    {
        var tree = ctx.RequiredTree("SET condition-name");
        using var family = tree.Builder.Family(EmitFamily.Set);
        var stores = ImmutableArray.CreateBuilder<EmitStmt>(set.Sets.Count);
        foreach (var (variable, condition, toTrue) in set.Sets)
        {
            var value = data.ValueOf(variable.Item, SetEmitter.ConditionLiteral(condition, toTrue));
            stores.Add(SetEmitter.TakesGroupImage(variable.Item) ? tree.Places.WriteGroupImage(variable, value) : tree.Places.Write(variable, value));
        }
        return stores.ToImmutable();
    }

    // ── Formats 1 and 2 ────────────────────────────────────────────────────────────────────────

    /// <summary>The statements of <c>SET receivers TO value</c> (Format 1) or of <c>SET index-names UP/DOWN BY amount</c> (Format 2; <paramref name="down"/> says which, and
    /// <paramref name="value"/> is then the amount). <paramref name="tableRange"/> is the edition's table-range test (<c>SetEmitter.SetIndexTableRange</c>, §2002:14.8.35.3 GR2a.1
    /// and GR3b), which Format 1 applies only to an arithmetic-expression sender. GR2: each receiver is identified as it is changed, so an object-property receiver's accessors go
    /// around ITS store (<see cref="ReceiverBracketEmitter"/>), and a debugging section that describes it reads the identification its store made (§1985:VI.6.23.4 GR3d: "Any
    /// subscripting associated with identifier-1 is evaluated immediately before the value of the respective data item is changed").</summary>
    public static ImmutableArray<EmitStmt> Indexes(EmitContext ctx, NumericRenderer num, ReceiverBracketEmitter brackets, DebugTriggerEmitter debug,
        IReadOnlyList<BoundSetTarget> targets, BoundExpr value, bool? down, bool tableRange)
    {
        var tree = ctx.RequiredTree("SET index-name");
        var b = tree.Builder;
        var places = tree.Places;
        using var family = b.Family(EmitFamily.Set);
        string verb = down is { } d ? $"SET index-name {(d ? "DOWN" : "UP")} BY" : "SET index-name TO";
        var landing = Land(ctx, b, LandedAmount(ctx, b, places, num, value), down is null ? SetAmountRule.IndexTo : SetAmountRule.IndexBy, verb, "set");
        var stores = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var written in targets)
        {
            long? highest = written is SetIndexTarget { Highest: { } h } && tableRange ? h : null;
            EmitExpr Landed() => b.Load(b.LocalAt(landing.Value));
            if (down is { } dir)
            {
                var by = Widen(b, Landed());
                if (highest is { } top && written is SetIndexTarget ix)
                {
                    // §2002:14.8.35.3 GR3b: a result outside the table is unsuccessful for THAT receiver.
                    var cell = places.IndexCellPlace(ix.IndexField);
                    stores.Add(b.Do(b.Store(cell, b.Call(RuntimeRefs.SetIndexTableRange.AugmentWithinTable, null, b.Load(cell), by, b.Constant(Bool, dir), b.Constant(Long, top),
                        b.Constant(Text, verb)))));
                }
                else stores.Add(Augmented(b, places, written, dir, by, verb));
            }
            else if (highest is { } limit)
            {
                // §2002:14.8.35.3 GR2a.1: a value outside its table is unsuccessful for THAT receiver (an index-name receiver under the edition's table-range rule).
                stores.Add(b.If(b.Call(RuntimeRefs.SetIndexTableRange.WithinTable, null, Landed(), b.Constant(Long, limit), b.Constant(Text, verb)),
                    b.Block(Occurrence(b, places, written, Landed()))));
            }
            else
            {
                var receiver = written is SetPlaceTarget sp ? sp with { Place = debug.IdentifiedAtStore(sp.Place) } : written;
                if (written is SetPlaceTarget { Place: var bracketed } && brackets.HasBrackets(bracketed))
                    stores.AddRange(StatementNodes.Written(ctx, b, () => brackets.Receive(written, () => ctx.Writer.Node(Occurrence(b, places, receiver, Landed())))));
                else stores.Add(Occurrence(b, places, receiver, Landed()));
            }
        }
        return [.. landing.Declarations, b.If(landing.Succeeded, b.Block(stores.ToImmutable()))];
    }

    /// <summary>⛔ THE STORE OF AN OCCURRENCE NUMBER INTO A SET-STYLE TARGET (§2023:14.9.39.4 GR2a to GR2c; PERFORM VARYING's index-name initialization, §2023:14.9.28.4 GR13):
    /// an index-name's cell or an index data item takes the integer <paramref name="value"/> unchanged (GR2a, GR2b: an index IS its occurrence number, through the one carrier
    /// store, <see cref="PlaceTree.WriteCarrier"/>, which encodes the eight bytes of an index item that holds its image); a fixed-point numeric data item "is set to the
    /// occurrence number of the table element referenced by index-name-2" (GR2c), the integer stored through its PICTURE as the MOVE's truncating store
    /// (<see cref="NumericMove.Truncated"/>), its image encoded for an item that holds one. <paramref name="value"/> SHALL have come through the landing
    /// (<see cref="Land"/>): the integrality and range guards are stated over the value before it reaches the <c>long</c> carrier.</summary>
    public static EmitStmt Occurrence(EmitBuilder b, PlaceTree places, BoundSetTarget t, EmitExpr value)
    {
        if (t is SetIndexTarget ix) return b.Do(b.Store(places.IndexCellPlace(ix.IndexField), value));
        var place = ((SetPlaceTarget)t).Place;
        return place.Item switch
        {
            { IsGroup: false, Pic.Usage: Usage.Index } => places.WriteCarrier(place, value),
            { IsGroup: false, Pic: { Category: PicCategory.Numeric, IsFloat: false } } =>
                places.WriteCarrier(place, NumericMove.Truncated(b, new NumValue(value, 0), places.Profile(place.Item))),
            var item => throw new InvalidOperationException(
                $"SET: the receiver '{item.CobolName}' is neither an index data item nor a fixed-point numeric item (ISO §2023:14.9.39.4 GR2)"),
        };
    }

    /// <summary>⛔ THE AUGMENT OF A SET-STYLE INDEX BY ±<paramref name="amount"/> (§2023:14.9.39.4 GR4a; SET UP/DOWN BY, and PERFORM VARYING's and SEARCH's varied index,
    /// §2023:14.9.37.4 GR3 b and c): <paramref name="amount"/> aligned to scale 0 and widened to the <c>Int128</c> the guard takes, so a 31-digit BY operand reaches it unwrapped.
    /// A numeric data item varied by PERFORM is its PICTURE's store, <c>SetEmitter.AugmentSetTarget</c>'s.</summary>
    public static EmitStmt Augment(EmitContext ctx, BoundSetTarget t, bool down, NumX amount, string detail)
    {
        var tree = ctx.RequiredTree("the augment of an index");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        var aligned = NumericRenderer.AlignNode(amount, 0);
        var by = NumValue.Widened(b, aligned)
            ?? throw new InvalidOperationException($"{detail}: an augment amount of type {EmitTypeText.Format(aligned.Type)} has no Int128 widening");
        return Augmented(b, tree.Places, t, down, by, detail);
    }

    /// <summary>The guarded augment of one index, <c>CobolIndex.Augment(index, amount, down, detail)</c>, which raises EC-RANGE-INDEX and leaves the index unchanged for a result
    /// outside the implementor range (§2023:14.9.39.4 GR4a; §2023:13.18.38.4 GR2) where a sum formed in the carrier would wrap: an index-name's cell; a native index data
    /// item's <c>long</c>; an index data item that holds its image decoded through its profile (<c>CobolNum.ParseImage</c>: an index data item's class and category are INDEX, not
    /// numeric, §2023:13.18.60.4 GR10, so §2023:14.6.13.2 GR2's sending check is not about it) and the result re-encoded by the carrier store.</summary>
    private static EmitStmt Augmented(EmitBuilder b, PlaceTree places, BoundSetTarget t, bool down, EmitExpr by, string detail)
    {
        EmitExpr Guarded(EmitExpr index) => b.Call(RuntimeRefs.CobolIndex.Augment, null, index, by, b.Constant(Bool, down), b.Constant(Text, detail));
        switch (t)
        {
            case SetIndexTarget ix:
                var cell = places.IndexCellPlace(ix.IndexField);
                return b.Do(b.Store(cell, Guarded(b.Load(cell))));
            case SetPlaceTarget { Place: var p } when p.Item is { IsGroup: false, StoreAsImage: false, Pic.Usage: Usage.Index }:
                return places.WriteCarrier(p, Guarded(places.Read(p)));
            case SetPlaceTarget { Place: var p } when p.Item is { IsGroup: false, Pic.Usage: Usage.Index }:
                var decoded = b.Convert(b.Call(RuntimeRefs.CobolNum.ParseImage, null, places.Read(p), places.Profile(p.Item)), Long, ConversionKind.UserDefined, false,
                    RuntimeRefs.Int128.op_Explicit_Int128_Returns_Int64);
                return places.WriteCarrier(p, Guarded(decoded));
            default:
                throw new InvalidOperationException($"{detail}: the augment of a {t.GetType().Name} that is no index (a numeric item is its PICTURE's store)");
        }
    }

    // ── Format 13 ──────────────────────────────────────────────────────────────────────────────

    /// <summary><c>SET LAST EXCEPTION TO OFF</c> (§2023:14.9.39 Format 13): the one runtime call that clears the last-exception status.</summary>
    public static EmitStmt ClearException(EmitContext ctx)
    {
        var b = ctx.RequiredTree("SET LAST EXCEPTION TO OFF").Builder;
        using var family = b.Family(EmitFamily.Set);
        return b.Do(b.Call(RuntimeRefs.ExceptionState.Clear, null));
    }

    // ── Formats 11 and 12: the locale ──────────────────────────────────────────────────────────

    /// <summary>The run unit's one <c>LocaleState</c>: <c>RunUnit.Current.Locale</c>.</summary>
    private static EmitExpr LocaleStateOf(EmitBuilder b) =>
        b.Call(RuntimeRefs.RunUnit.get_Locale, b.Call(RuntimeRefs.RunUnit.get_Current, null));

    /// <summary><c>SET LOCALE … TO …</c> (§2023:14.9.39 Format 11): one call on the run unit's locale state per (first operand, source) pair — GR22 sets the user default, GR23 the
    /// categories named from a locale-name, a saved locale or the defaults.</summary>
    public static EmitStmt SetLocale(EmitContext ctx, BoundSetLocale s)
    {
        var tree = ctx.RequiredTree("SET LOCALE");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Locale);
        EmitExpr? saved = s.SavedPointer is { } pointer ? tree.Places.Read(pointer) : null;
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
        return b.Do(call);
    }

    /// <summary><c>SET identifier TO LOCALE {LC_ALL | USER-DEFAULT}</c> (§2023:14.9.39 Format 12, GR26 and GR27): the saved-locale handle stored into the data-pointer.</summary>
    public static EmitStmt SaveLocale(EmitContext ctx, BoundSaveLocale s)
    {
        var tree = ctx.RequiredTree("SET ... TO LOCALE");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Locale);
        // The handle is a SavedLocalePointer, stored into the data-pointer's ManagedPointer: a reference conversion to the base.
        var saved = b.Convert(b.Call(RuntimeRefs.LocaleState.Save, LocaleStateOf(b), b.Constant(Bool, s.UserDefault)), RuntimeRefs.Types.ManagedPointer, ConversionKind.Reference, true);
        return tree.Places.Write(s.Target, saved);
    }

    // ── Format 15: the canonical floating-point values ─────────────────────────────────────────

    /// <summary>One receiver of <c>SET CONTENT OF … TO {FLOAT-INFINITY | FLOAT-NOT-A-NUMBER | FLOAT-NOT-A-NUMBER-SIGNALING}</c> (§2023:14.9.39 Format 15, GR33 to GR35): the receiver's
    /// carrier written bit for bit from the encoding the binder recorded (<see cref="SetContentStore.IeeeBits"/>), through the runtime's one opaque from-bits call (a JIT floating
    /// constant would quiet a signaling NaN). No numeric store path carries an infinity or a NaN, and SR32 has confined the receiver to a standard floating-point usage, so the
    /// carrier IS the ISO/IEC 60559:2020 interchange format the rules name; a receiver that holds its image takes its IEEE window bytes through the one carrier store
    /// (<see cref="PlaceTree.WriteCarrier"/>).</summary>
    public static EmitStmt IeeeStore(EmitContext ctx, SetContentStore st)
    {
        var tree = ctx.RequiredTree("SET CONTENT OF");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        ulong bits = st.IeeeBits ?? throw new InvalidOperationException("SET CONTENT OF: a numeric-content store is the MOVE the binder built, never an IEEE store");
        var value = st.Target.Item.Pic!.IsSingle
            ? b.Call(RuntimeRefs.CobolFloat.FromBinary32Bits, null, b.Constant(new PrimitiveType(Primitive.UInt32), (uint)bits))
            : b.Call(RuntimeRefs.CobolFloat.FromBinary64Bits, null, b.Constant(new PrimitiveType(Primitive.UInt64), bits));
        return tree.Places.WriteCarrier(st.Target, value);
    }

    // ── Format 14 ──────────────────────────────────────────────────────────────────────────────

    /// <summary><c>SET capacity-register {TO | UP BY | DOWN BY} amount</c> (§2023:14.9.39 Format 14, GR29): the amount landed once (it must be a nonnegative integer; GR30's minimum
    /// clamp cannot stand in for the test, which rejects the operand before any new capacity is formed), then the owning dynamic table's capacity set, raised or lowered through the
    /// runtime, which seeds new occurrences (§2023:8.5.1.9.5) and raises EC-FLOW-SEARCH when a SEARCH of the table is active (GR31).</summary>
    public static ImmutableArray<EmitStmt> Capacity(EmitContext ctx, NumericRenderer num, BoundSetCapacity s)
    {
        var tree = ctx.RequiredTree("SET capacity-register");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        var landing = Land(ctx, b, LandedAmount(ctx, b, tree.Places, num, s.Amount), SetAmountRule.Capacity, $"SET capacity-register {SetCapacityKinds.Text(s.Kind)}", "cap");
        var receiver = tree.Places.PathValue(s.Table, AccessDir.Sending);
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
        return [.. landing.Declarations, b.If(landing.Succeeded, b.Block(call))];
    }

    // ── Format 16 ──────────────────────────────────────────────────────────────────────────────

    /// <summary><c>SET SIZE OF data-name TO amount</c> (§2023:14.9.39 Format 16): the dynamic-length item takes <c>CobolDynString.SetSize</c> of its current content and the amount
    /// evaluated once on its own lane, the runtime holding GR37 to GR39 (the sign and toward-zero truncation of the exact value, the clamp to the LIMIT, the space fill of grown
    /// positions, and the nonfatal EC-STORAGE-NOT-AVAIL of the clamp): an exact amount as its scaled <c>Int128</c> (an unsigned 16-byte value's <c>UInt128</c> through that
    /// overload) and scale, a binary64 value and a standard decimal value on their own overloads, never lifted or narrowed (a fraction in (−1, 0) still raises, and
    /// 2.99999999999999999 truncates to 2 where a binary64 image is 3.0).</summary>
    public static EmitStmt Size(EmitContext ctx, NumericRenderer num, BoundSetSize s)
    {
        var tree = ctx.RequiredTree("SET SIZE OF");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        var amount = AmountOf(ctx, b, tree.Places, s.Amount, landed: false) ?? Rendered(b, num.Render(s.Amount, ReceiverContext.None));
        var current = tree.Places.Read(s.Target);
        var limit = b.Constant(Int, s.MaxSize);
        var resized = amount.Lane switch
        {
            AmountLane.Binary64 => b.Call(RuntimeRefs.CobolDynString.SetSize_String_Double_Int32, null, current, amount.Value, limit),
            AmountLane.Decimal => b.Call(RuntimeRefs.CobolDynString.SetSize_String_CobolDec_Int32, null, current, amount.Value, limit),
            _ => b.Call(NumValue.IsUnsignedWide(amount.Value) ? RuntimeRefs.CobolDynString.SetSize_String_UInt128_Int32_Int32 : RuntimeRefs.CobolDynString.SetSize_String_Int128_Int32_Int32,
                null, current, amount.Value, b.Constant(Int, amount.Scale), limit),
        };
        return tree.Places.Write(s.Target, resized);
    }

    // ── the landing ────────────────────────────────────────────────────────────────────────────

    /// <summary>The landing of one amount: its two declared locals, the call that says whether it succeeded, and the integral occurrence number it leaves.</summary>
    private readonly record struct Landing(ImmutableArray<EmitStmt> Declarations, EmitExpr Succeeded, Local Value);

    /// <summary>⛔ PERFORM VARYING'S INDEX-NAME INITIALIZATION THROUGH THE SET LANDING (§2023:14.9.28.4 GR13 a; §2023:13.18.38.4 GR2 names PERFORM VARYING beside SET and SEARCH as a
    /// statement that creates a value for an index, and makes a value outside the implementor range the EC-RANGE-INDEX case): the FROM value <paramref name="from"/> landed once,
    /// and the statements <paramref name="body"/> builds over the landed occurrence number inside the landing's success leg.</summary>
    public static ImmutableArray<EmitStmt> Landed(EmitContext ctx, NumericRenderer num, NumX from, string detail, Func<EmitBuilder, PlaceTree, EmitExpr, ImmutableArray<EmitStmt>> body)
    {
        var tree = ctx.RequiredTree(detail);
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Set);
        var landing = Land(ctx, b, Rendered(b, num.LandedAmount(from)), SetAmountRule.IndexTo, detail, "pv");
        return [.. landing.Declarations, b.If(landing.Succeeded, b.Block(body(b, tree.Places, b.Load(b.LocalAt(landing.Value)))))];
    }

    /// <summary>The names of the two locals one landing declares, from the statement's number <paramref name="id"/> (<see cref="NameAllocator.NextSet"/>): the raw amount and the
    /// landed occurrence number.</summary>
    private static (string Raw, string Value) LandingNames(int id, string prefix) => ($"__amt{id}", $"__{prefix}{id}");

    /// <summary>⛔ THE LANDING OF A SET AMOUNT, one arm per lane: <c>Int128 __amtN = amount; … CobolIndex.TryAmount(__amtN, scale, rule, detail,
    /// out __setN)</c> for an exact scaled amount, <c>TryAmountReal</c> over a binary64 one and <c>TryAmountDec</c> over a standard decimal one, so the integrality and range
    /// tests of §2023:14.9.39.4 GR2a.1, GR3 and GR29 run on the value in its own domain (a binary64 amount keeps its <c>double</c>, so the integrality test runs on it rather than
    /// on a truncation that would bypass the raise; a magnitude past the 64-bit index carrier is a value the runtime sees rather than a wrap).</summary>
    private static Landing Land(EmitContext ctx, EmitBuilder b, Amount amount, SetAmountRule rule, string detail, string prefix)
    {
        var (rawName, valueName) = LandingNames(ctx.Names.NextSet(), prefix);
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
    /// approximation by its shortest round-trip decimal), where SET SIZE takes the binary64 value as it is. Any other amount (an arithmetic expression, a function) is
    /// <see cref="Rendered"/>'s.</summary>
    private static Amount? AmountOf(EmitContext ctx, EmitBuilder b, PlaceTree places, BoundExpr e, bool landed) => e switch
    {
        BoundNumLiteral { Text: var t } => NumericMove.Literal(b, t) is { } fixedPoint
            ? NumValue.Widened(b, fixedPoint.Unscaled) is { } wide ? new Amount(wide, fixedPoint.Scale, AmountLane.Scaled) : null
            : NumericMove.FloatingLiteral(ctx, b, t) is { } exact ? new Amount(exact, 0, AmountLane.Decimal) : null,
        BoundIndexRef ix => new Amount(Widen(b, b.Load(places.IndexCellPlace(ix.IndexField))), 0, AmountLane.Scaled),
        BoundNumRef { Place: var p } => IndexItem(b, places, p) ?? NumericItem(b, places, p) ?? FloatItem(ctx, b, places, p, landed),
        _ => null,
    };

    /// <summary>The amount of a landing (<paramref name="value"/>, Formats 1, 2 and 14): <see cref="AmountOf"/>'s, else the renderer's value on the carrier the integrality and
    /// range rules need (<see cref="NumericRenderer.LandedAmount"/>).</summary>
    private static Amount LandedAmount(EmitContext ctx, EmitBuilder b, PlaceTree places, NumericRenderer num, BoundExpr value) =>
        AmountOf(ctx, b, places, value, landed: true) ?? Rendered(b, num.LandedAmount(num.Render(value, ReceiverContext.None)));

    /// <summary>A rendered amount on its lane, total over the carriers a value can have (<see cref="NumX.Carrier"/>; an exact intermediate is settled by the renderer before it
    /// leaves): a binary64 value and a standard decimal value as they are, an unsigned 16-byte value's <c>UInt128</c> at its scale, and every other scaled value widened to the
    /// <c>Int128</c> the landing and SET SIZE take.</summary>
    private static Amount Rendered(EmitBuilder b, NumX x) => x.Carrier switch
    {
        NumXCarrier.Binary64 => new Amount(x.Node, 0, AmountLane.Binary64),
        NumXCarrier.Sdidi => new Amount(x.Node, 0, AmountLane.Decimal),
        NumXCarrier.UnsignedWide => new Amount(NumValue.IsUnsignedWide(x.Node) ? x.Node
            : throw new InvalidOperationException($"an unsigned-wide amount of type {EmitTypeText.Format(x.Node.Type)}"), x.Scale, AmountLane.Scaled),
        NumXCarrier.Scaled => new Amount(NumValue.Widened(b, x.Node)
            ?? throw new InvalidOperationException($"a scaled amount of type {EmitTypeText.Format(x.Node.Type)} has no Int128 widening"), x.Scale, AmountLane.Scaled),
        var carrier => throw new InvalidOperationException($"a SET amount on the carrier {carrier}"),
    };

    /// <summary>An index data item's occurrence number: its <c>long</c> read widened, or, for an item stored as its image, its eight bytes decoded through its own profile
    /// by the tree's one windowed reader (<see cref="NumValue.OfImage"/>, <c>NumericRenderer.WindowedNode</c>'s signed lane).</summary>
    private static Amount? IndexItem(EmitBuilder b, PlaceTree places, Place p)
    {
        if (p.Item is not { IsGroup: false, Pic.Usage: Usage.Index }) return null;
        if (p.Item.StoreAsImage)
            return NumValue.OfImage(b, places, p, SendingRef.Normal) is { } decoded ? new Amount(decoded.Unscaled, decoded.Scale, AmountLane.Scaled) : null;
        return places.TryRead(p, out var read) && EmitTypeText.Is(read.Type, Primitive.Int64) ? new Amount(Widen(b, read), 0, AmountLane.Scaled) : null;
    }

    /// <summary>A fixed-point numeric data item's value at its picture's scale (<c>NumericRenderer.FieldNumCore</c>'s native arm, which the landing takes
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
