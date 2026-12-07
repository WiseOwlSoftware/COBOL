// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE SET STATEMENT AS EMIT-TREE NODES (kb/Work PB6874; the plan's P1a-4; DESIGN-emit-tree.md section 4). The second family conversion of the PB6838 pilot, after
/// <see cref="AlphanumericMove"/>: each format is built from <see cref="PlaceTree"/> for every place and <c>RuntimeRefs</c> for every runtime call, with no hole and no text of its own.
/// <para><b>What it converts.</b> SET Format 1 and 2 (<c>TO value</c>, <c>UP BY</c>/<c>DOWN BY</c>) over index-name and native index-data-item receivers with an amount that is an
/// integer literal, an index-name or an index data item; Format 3 (external switches); Format 14 (a dynamic table's capacity) with the same amounts. The amount is evaluated ONCE through
/// the landing <c>CobolIndex.TryAmount</c> (§2023:14.9.39.4 GR2 a) 1, GR3, GR29: a value that "does not result in an integer", or lies outside the implementor range, is the unsuccessful
/// statement with every receiver unchanged), and every receiver is stored inside the landing's success leg.</para>
/// <para><b>What it refuses, and keeps as text.</b> An amount that is a numeric data item or an arithmetic expression (their value is <c>NumericRenderer</c>'s text, the arithmetic family's
/// to convert), a receiver that is a numeric data item (<c>ArithmeticEmitter.StoreArith</c>), an index data item stored through an image window, a receiver with object-property accessors
/// around its store or identified again at its store for a debugging section, a place <see cref="PlaceTree"/> has no tree for. A refusal builds nothing and allocates nothing, and the
/// statement keeps the text <see cref="SetEmitter"/> writes.</para>
/// </summary>
internal static class SetNodes
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly MethodRef LongToWide = new(Wide, "op_Implicit", [Long], Wide, true, 0);
    private static readonly EmitType RuleType = RuntimeRefs.Types.SetAmountRule;

    /// <summary>The longest unscaled digit string <see cref="EmitText.IntLiteral"/> renders as a <c>long</c> literal: a longer literal is the wide parse the text keeps.</summary>
    private const int LongLiteralDigits = 18;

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
        if (!targets.All(t => IsTarget(t, brackets, debug, tree.Places))) return false;
        if (Amount(b, tree.Places, value) is not { } amount) return false;
        string verb = down is { } d ? $"SET index-name {(d ? "DOWN" : "UP")} BY" : "SET index-name TO";
        var landing = Land(ctx, b, amount, down is null ? SetAmountRule.IndexTo : SetAmountRule.IndexBy, verb, "set");
        var stores = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var t in targets)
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

    private static EmitStmt Store(EmitBuilder b, PlaceTree places, BoundSetTarget t, EmitPlace? cell, EmitExpr value) =>
        cell is not null ? b.Do(b.Store(cell, value))
        : places.TryWrite(((SetPlaceTarget)t).Place, value, out var store) ? store
        : throw new InvalidOperationException("a place that built a read has no store (PlaceTree.Write)");

    /// <summary>A receiver this conversion stores: an index-name, or a native index data item (§2023:14.9.39.4 GR2a and GR2b) whose store has no accessors around it and no
    /// identification of its own, and whose read builds as a <c>long</c>.</summary>
    private static bool IsTarget(BoundSetTarget t, ReceiverBracketEmitter brackets, DebugTriggerEmitter debug, PlaceTree places) => t switch
    {
        SetIndexTarget => true,
        SetPlaceTarget { Place: var p } =>
            p.Item is { StoreAsImage: false, Pic.Usage: Usage.Index }
            && !brackets.HasBrackets(p) && ReferenceEquals(debug.IdentifiedAtStore(p), p)
            && places.TryRead(p, out var read) && EmitTypeText.Is(read.Type, Primitive.Int64),
        _ => false,
    };

    // ── Formats 7, 8, 9 and 17: a handle copy ───────────────────────────────────────────────────

    /// <summary>The kind of handle a pointer-format SET copies: it decides the family whose scope the nodes stand in, the runtime's NULL constant and the stem of the local a
    /// several-receiver statement evaluates the sender into (<c>EmitContext.SendOnce</c>'s).</summary>
    internal enum HandleKind { DataPointer, ProgramPointer, FunctionPointer, MessageTag }

    /// <summary><c>SET receiver… TO {NULL | sender}</c> over data pointers (Format 7, identifier-5 receivers only), program pointers (Format 9), function pointers (Format 8) and a message
    /// tag (Format 17): the sender's handle is evaluated once (§2023:14.9.39.4 GR12: "the address identified by identifier-6 is stored in each data item referenced by identifier-5 in the order specified"; GR14 and GR16 say the
    /// same of function and program pointers) and stored into each receiver in order. A receiver's "Item identification of the data item referenced by identifier-5 is done immediately before"
    /// its value is changed (GR12), so with ONE receiver that identifies
    /// at run time beside a sender that does, the sender is evaluated first into a local (<see cref="PlaceIdentification.SenderFirst"/>'s rule, kb/Work PB3261).</summary>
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
        string stem = kind switch { HandleKind.DataPointer => "setPtr", HandleKind.ProgramPointer => "setPp", _ => "setFp" };
        var result = ImmutableArray.CreateBuilder<EmitStmt>();
        if (!toNull && kind != HandleKind.MessageTag && receivers.Count > 1)
        {
            // The sender is ONE operand outside the printed repetition: evaluated once into a local ahead of every store (kb/Work PB394).
            var once = b.NewLocal(ctx.SendOnceName(stem), sender.Type);
            result.Add(b.LocalDecl(once, sender));
            foreach (var r in receivers) result.Add(tree.Places.Write(r, b.Load(b.LocalAt(once))));
        }
        else if (!toNull && kind != HandleKind.MessageTag && ItemIdentification.IdentifiesAtRunTime(source!) && ItemIdentification.IdentifiesAtRunTime(receivers[0]))
        {
            var sending = b.NewLocal("__sending", sender.Type);
            result.Add(b.Block(b.LocalDecl(sending, sender), tree.Places.Write(receivers[0], b.Load(b.LocalAt(sending)))));
        }
        else
            foreach (var r in receivers) result.Add(tree.Places.Write(r, sender));
        statements = result.ToImmutable();
        return true;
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
        if (Amount(b, tree.Places, s.Amount) is not { } amount) return false;
        EmitPlace table;
        try { table = tree.Places.PathPlace(s.Table, AccessDir.Sending); }
        catch (PlaceTree.UnbuiltPlaceException) { return false; }
        var landing = Land(ctx, b, amount, SetAmountRule.Capacity, $"SET capacity-register {SetCapacityKinds.Text(s.Kind)}", "cap");
        var receiver = b.Load(table);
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

    // ── the landing ────────────────────────────────────────────────────────────────────────────

    /// <summary>The landing of one amount: its two declared locals, the call that says whether it succeeded, and the integral occurrence number it leaves.</summary>
    private readonly record struct Landing(ImmutableArray<EmitStmt> Declarations, EmitExpr Succeeded, Local Value);

    /// <summary>⛔ THE LANDING OF A SET AMOUNT (<c>SetEmitter.LandAmount</c>'s scaled-Int128 lane): <c>Int128 __amtN = amount; … CobolIndex.TryAmount(__amtN, scale, rule, detail, out __setN)</c>.
    /// The names are the ones the text gives them, taken from the same counter, so a converted statement and a text one number their temporaries alike.</summary>
    private static Landing Land(EmitContext ctx, EmitBuilder b, (EmitExpr Value, int Scale) amount, SetAmountRule rule, string detail, string prefix)
    {
        var (rawName, valueName) = SetEmitter.LandingNames(ctx.Names.NextSet(), prefix);
        var raw = b.NewLocal(rawName, Wide);
        var value = b.NewLocal(valueName, Long);
        var succeeded = b.Call(RuntimeRefs.CobolIndex.TryAmount, null, b.Load(b.LocalAt(raw)), b.Constant(Int, amount.Scale), b.Constant(RuleType, (int)rule),
            b.Constant(Text, detail), b.AddressOf(b.LocalAt(value), EmitRefKind.Out));
        return new Landing([b.LocalDecl(raw, amount.Value), b.LocalDecl(value)], succeeded, value);
    }

    /// <summary>The amount as the scaled <c>Int128</c> the landing takes and its scale, or null when it is not an integer literal, an index-name or an index data item.
    /// A literal is <c>EmitText.UnscaledLit</c>'s: its digits at its own scale, as a <c>long</c> constant while they are eighteen or fewer.</summary>
    private static (EmitExpr Value, int Scale)? Amount(EmitBuilder b, PlaceTree places, BoundExpr e) => e switch
    {
        BoundNumLiteral { Text: var t } => Literal(b, t),
        BoundIndexRef ix => (Widen(b, b.Load(places.IndexCellPlace(ix.IndexField))), 0),
        BoundNumRef { Place: var p } => IndexItem(b, places, p),
        _ => null,
    };

    private static (EmitExpr Value, int Scale)? IndexItem(EmitBuilder b, PlaceTree places, Place p) =>
        p.Item is { StoreAsImage: false, Pic.Usage: Usage.Index } && places.TryRead(p, out var read) && EmitTypeText.Is(read.Type, Primitive.Int64)
            ? (Widen(b, read), 0)
            : null;

    private static (EmitExpr Value, int Scale)? Literal(EmitBuilder b, string text)
    {
        if (NumericLiteral.IsFloatingPointForm(text) || !NumericLiteral.TryUnscaledParts(text, out string digits, out int scale)) return null;
        if (digits.TrimStart('-', '+').Length > LongLiteralDigits || !long.TryParse(digits, out long unscaled)) return null;
        return (Widen(b, b.Constant(Long, unscaled)), scale);
    }

    private static EmitExpr Widen(EmitBuilder b, EmitExpr value) => b.Convert(value, Wide, ConversionKind.UserDefined, false, LongToWide);
}
