// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The SET-family emitter (a real collaborator over the per-unit
/// <see cref="EmitContext"/>): SET … TO / UP-DOWN BY / pointer F4 senders / OCCURS-DYNAMIC capacity /
/// condition-names TO TRUE, plus the initialization and the augment of what PERFORM VARYING and SEARCH vary.</summary>
internal sealed class SetEmitter(EmitContext ctx, NumericRenderer num, NumericStoreEmitter numericStore, PtrEmitter ptr, MoveEmitter move,
    ReceiverBracketEmitter brackets, DebugTriggerEmitter debug)
{
    /// <summary>The DATA DIVISION emitter of this unit, which the SET lane reaches for exactly one thing:
    /// <see cref="DataEmitter.ValueOf"/>, the one §2023:13.18.63 VALUE recipe §2023:14.9.39.4 GR6 places a level-88 literal by.</summary>
    private DataEmitter Data => ctx.DataDivision;

    /// <summary><c>SET … TO value</c> (ISO §2023:14.9.39 Format 1): the sender is evaluated once through the one SET
    /// amount landing (GR2, "the value of the sending operand is determined once"), then each receiver takes it
    /// by kind: an index-name or index data item receives it unchanged (GR2a/GR2b, in the §2023:3.5 model an index is
    /// its 1-based occurrence number, so cross-table conversion is the identity); a numeric data item receives the
    /// occurrence number through its own PICTURE store (GR2c).
    /// <para>The landing is the guard. GR2 a) 1. a, "If the value of arithmetic-expression-1
    /// does not result in an integer", and GR2 a) 1. b, "outside the limit specified in General rule 2 of
    /// 13.18.38", each state the same three consequents (the condition set to exist · the SET unsuccessful · the
    /// receiving operand unchanged), and a bare <c>long</c> cast could satisfy neither:
    /// it truncates the fraction the first tests for and wraps the magnitude the second rejects. The whole
    /// receiver loop sits inside the landing's success leg, so "unsuccessful" leaves every receiver unchanged,
    /// the rule is stated over the statement, not over the receiver that happened to be reached first.</para>
    /// <para>The guard rides every receiver kind and that is exactly right: §2023:14.9.39.3 SR3 forbids
    /// arithmetic-expression-1 with an index-data-item receiver and SR4 requires index-name-2 with a numeric
    /// receiver, so an arithmetic-expression sender implies every receiver is an index-name-1, GR2 a)'s own
    /// population. With an index / index-data-item sender the value is a <c>long</c> occurrence number, integral
    /// and inside the implementor range by construction, so the landing is a no-op on the GR2 b) / GR2 c) arms
    /// rather than a rule applied where the standard states none.</para></summary>
    public ImmutableArray<EmitStmt> EmitSetTo(BoundSetTo s) =>
        SetNodes.Indexes(ctx, num, brackets, debug, StoreSetTarget, s.Targets, s.Value, null, s.ValueIsArithmeticExpression && SetIndexTableRange);

    /// <summary>Whether this edition's SET of an index-name tests the table range: where checking for EC-BOUND-SUBSCRIPT can be
    /// enabled at all (the TURN directive, so from COBOL-2002, <see cref="EditionInfo.HasCompilerDirectives"/>) and before
    /// <see cref="DialectBehavior.SetIndexOutsideTableStored"/>. COBOL-85 has no exception checking, so its
    /// emitted code is untouched.</summary>
    private bool SetIndexTableRange =>
        EditionInfo.Of(ctx.Data.DialectLevel).HasCompilerDirectives
        && !DialectBehaviors.IsActive(DialectBehavior.SetIndexOutsideTableStored, ctx.Data.DialectLevel);

    /// <summary><c>SET { ADDRESS OF data-name-1 | identifier-5 } … TO identifier-6</c> (ISO §2023:14.9.39 Format 7):
    /// one loop over the printed receiving list, each operand taking its own general rule.
    /// <para>GR12 and GR13 are one loop, because the standard writes them as one. GR12, "the
    /// address identified by identifier-6 is stored in each data item referenced by identifier-5 in the order
    /// specified", and GR13, the same sentence for the based data-name-1 spelling, differ only in what a
    /// receiver IS, which is why <see cref="BoundPointerReceiver"/> carries the kind per operand and the two
    /// spellings may be mixed in one statement. A separate node and a separate emitter for the GR13
    /// half at arity one could not express a mixed statement.</para></summary>
    public ImmutableArray<EmitStmt> EmitSetPointer(BoundSetPointer s) =>
        ptr.EmitHandleCopy(PtrEmitter.HandleKind.DataPointer, [.. s.Receivers.Select(r => new PtrEmitter.HandleReceiver(r.Pointer, r.Based))],
            s.ToNull ? null : s.Address is { } a ? new BoundAddressOperand(a, null) : new BoundFieldOperand(s.Source!));   // §2023:8.4.3.11 data-address-identifier sender

    /// <summary><c>SET LOCALE … TO …</c> (ISO §2023:14.9.39 Format 11): one call on the run unit's one
    /// <c>LocaleState</c> per (first operand, source) pair, GR22 (the user default), GR23a/b/c (the categories from a
    /// locale-name / a saved locale / the defaults); GR24 / GR21 are the runtime's EC-LOCALE-MISSING / -INVALID-PTR.</summary>
    public ImmutableArray<EmitStmt> EmitSetLocale(BoundSetLocale s) => [SetNodes.SetLocale(ctx, s)];

    /// <summary><c>SET identifier TO LOCALE {LC_ALL | USER-DEFAULT}</c> (ISO §2023:14.9.39 Format 12; GR26/GR27): a saved-locale
    /// handle into the data-pointer.</summary>
    public ImmutableArray<EmitStmt> EmitSaveLocale(BoundSaveLocale s) => [SetNodes.SaveLocale(ctx, s)];

    /// <summary><c>SET program-pointer… TO {NULL | program-pointer}</c> (ISO §2023:14.9.39 Format 9):
    /// a straight carrier copy, the Format-4 data-pointer twin over <c>ProgramPointer</c>.</summary>
    public ImmutableArray<EmitStmt> EmitSetProgramPointer(BoundSetProgramPointer s) =>
        ptr.EmitHandleCopy(PtrEmitter.HandleKind.ProgramPointer, [.. s.Targets.Select(t => new PtrEmitter.HandleReceiver(t, null))], s.ToNull ? null : new BoundFieldOperand(s.Source!));

    /// <summary><c>SET function-pointer… TO {NULL | function-pointer}</c> (ISO §2023:14.9.39.2 Format 8; GR14, the
    /// address is stored in each receiver in the order specified): the Format-9 twin, with GR14's
    /// EC-FUNCTION-PTR-INVALID screen over the sender's address (<see cref="PtrEmitter.EmitFunctionPointerCopy"/>).
    /// NULL, and the copy the compiler makes for itself, need none.</summary>
    public ImmutableArray<EmitStmt> EmitSetFunctionPointer(BoundSetFunctionPointer s) => s.IsScreened
        ? ptr.EmitFunctionPointerCopy(s.Targets, s.Source!)
        : ptr.EmitHandleCopy(PtrEmitter.HandleKind.FunctionPointer, [.. s.Targets.Select(t => new PtrEmitter.HandleReceiver(t, null))], s.ToNull ? null : new BoundFieldOperand(s.Source!));

    /// <summary><c>SET message-tag TO {NULL | message-tag}</c> (ISO §2023:14.9.39.2 Format 17; GR40, GR41 read as D-SET17
    /// has it, data-name-4 is the receiver): a carrier copy, the Format-9 twin. The general rules' "Item
    /// identification ... immediately before the value is changed" clause belongs to the pointer formats; a message tag
    /// is a plain value, so the store is in place.</summary>
    public ImmutableArray<EmitStmt> EmitSetMessageTag(BoundSetMessageTag s) =>
        ptr.EmitHandleCopy(PtrEmitter.HandleKind.MessageTag, [new PtrEmitter.HandleReceiver(s.Target, null)], s.ToNull ? null : new BoundFieldOperand(s.Source!));

    /// <summary><c>SET index-name… {UP|DOWN} BY amount</c> (ISO §2023:14.9.39 Format 2): the amount is evaluated once
    /// through the one landing (GR3, "If arithmetic-expression-2 does not evaluate to an integer" ⇒
    /// EC-BOUND-SUBSCRIPT, the SET unsuccessful, the receiving operand unchanged), then each index is adjusted by
    /// it through the guarded augment (GR4 a), a result outside the §2023:13.18.38.4 GR2 implementor range is
    /// EC-RANGE-INDEX with the index unchanged); without both guards `SET IX UP BY 1.5`
    /// would move IX by 1 and `UP BY 9223372036854775800` twice would leave IX holding a negative occurrence number.</summary>
    public ImmutableArray<EmitStmt> EmitSetUpDown(BoundSetUpDown s) => SetNodes.Indexes(ctx, num, brackets, debug, StoreSetTarget, s.Targets, s.Amount, s.Down, SetIndexTableRange);

    /// <summary>SET Format 14 (ISO §2023:14.9.39.4 GR29; OCCURS DYNAMIC): the amount is evaluated once,
    /// then the owning table's current capacity is set / raised / lowered through the runtime, new occurrences
    /// seeded (§2023:8.5.1.9.5), clamped to the minimum, and EC-FLOW-SEARCH raised if a SEARCH of the same table is
    /// active (GR31). The register carries no storage; the operation is on the <c>CobolDynTable&lt;T&gt;</c> itself.</summary>
    public ImmutableArray<EmitStmt> EmitSetCapacity(BoundSetCapacity s) => SetNodes.Capacity(ctx, num, s);

    /// <summary>SET [SIZE OF] data-name TO n (ISO §2023:14.9.39 Format 16, COBOL-2023): evaluate the amount once, then
    /// resize the dynamic-length item, in its cell (<c>CobolDynString.NewSize</c>) or as a string (<c>CobolDynString.SetSize</c>): space-fills grown
    /// positions (GR39), drops trailing ones on shrink, clamps above the LIMIT and floors a negative to 0
    /// (GR37/GR38); the item takes the result, and then the nonfatal EC-STORAGE-NOT-AVAIL of those legs is raised through
    /// the engine's one raise (<c>RaiseIfEnabled</c>), under the condition this statement's EC wrapper set,
    /// so the raise also runs the §2023:14.6.13.1.4 #3 declarative selection.</summary>
    public ImmutableArray<EmitStmt> EmitSetSize(BoundSetSize s) => SetNodes.Size(ctx, num, s);

    /// <summary>SET CONTENT OF identifier-14 … TO … (ISO §2023:14.9.39.2 Format 15, numeric-content):
    /// one store per receiver, each with the content the binder computed for that receiver's data description.
    /// <list type="bullet">
    /// <item>GR32/GR36 (FARTHEST-FROM-ZERO / NEAREST-TO-ZERO): the extreme is a numeric literal, stored through
    /// the one MOVE path, so conversion, truncation and an unsigned receiver's sign drop are the ordinary store
    /// rules and not a second copy of them. The <see cref="BoundMove"/> was built by the binder;
    /// this only renders it.</item>
    /// <item>GR33/GR34/GR35 (FLOAT-INFINITY / FLOAT-NOT-A-NUMBER[-signaling]): a bit-exact write of the carrier.
    /// No numeric store path can carry an infinity or a NaN (FixedPointStore's rules are stated over algebraic
    /// values) and §2023:14.9.39.3 SR32 has already confined the receiver to a STANDARD floating-point usage, so the
    /// carrier is the ISO/IEC 60559:2020 basic interchange format GR33-GR35 name. A windowed receiver (Tier-B /
    /// image-stored) takes its IEEE window bytes, the same shape MoveEmitter's and InitializeEmitter's
    /// float-receiver arms use, so all three deposit identical bytes into the same window.</item></list></summary>
    public ImmutableArray<EmitStmt> EmitSetContent(BoundSetContent s)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var st in s.Stores)
        {
            if (st.IeeeBits is not null) body.Add(SetNodes.IeeeStore(ctx, st));
            else body.AddRange(move.Emit(st.Store!));
        }
        return body.ToImmutable();
    }

    /// <summary>The one store of an occurrence number into a SET receiver (Formats 1 and 2, through <see cref="SetNodes.Indexes"/>): an index-name field or index data
    /// item takes the integer value unchanged (§2023:14.9.39.4 GR2a/2b, an index is its occurrence number, <see cref="SetNodes.Occurrence"/>); a numeric data item "is
    /// set to the occurrence number" (GR2c), which asks for no store but its PICTURE's, so it is the arithmetic store with truncation
    /// (<see cref="NumericStoreEmitter.StoreArith"/>). A PERFORM VARYING FROM operand is no occurrence number: <see cref="Initialize"/>.
    /// <para>Precondition, <paramref name="value"/> shall already have come through the landing (<see cref="SetNodes"/>)
    /// when the target is an index: the integrality (§2023:14.9.39.4 GR2a.1.a) and implementor-range
    /// (GR2 a) 1. b / §2023:13.18.38.4 GR2) guards are stated over the value before it reaches the <c>long</c> carrier,
    /// so they cannot be applied here, by the time this renders, a fraction and a 64-bit overflow are already
    /// gone. <see cref="EmitSetTo"/> and <see cref="EmitSetUpDown"/> land first; a new caller has to do the same. The landing hands back a range-checked <c>long</c>, so an index target stores it AS IS, no
    /// narrowing, and never a C# cast (a cast here would wrap anything that bypassed the
    /// landing; without one, a caller that did bypass it fails to compile instead).</para></summary>
    public ImmutableArray<EmitStmt> StoreSetTarget(BoundSetTarget t, NumX value)
    {
        if (t is SetPlaceTarget { Place: var p } && p.Item.Pic is not { Usage: Usage.Index })
            return numericStore.StoreArith(p, value, CobolRounding.Truncation);
        var tree = ctx.RequiredTree("the store into a SET-style index");
        using var family = tree.Builder.Family(EmitFamily.Set);
        return [SetNodes.Occurrence(tree.Builder, tree.Places, t, NumericRenderer.AlignNode(value, 0))];
    }

    /// <summary>A numeric induction variable of PERFORM VARYING set to its FROM operand. §2023:14.9.28.4 GR12 makes the initialization value of an identifier "the content of the
    /// data item referenced by that identifier" and GR13 a sets the variable to it (§1985:VI.6.21.4 GR10d: "is set to literal-1 or the current value of the data item"): one item takes the content of
    /// another and nothing is computed, so it is the elementary MOVE (<see cref="VaryingLevel.InitialMove"/>) at every edition and in every arithmetic mode. A FLOAT-LONG variable takes the binary64
    /// nearest to 0.1, as <c>MOVE 0.1 TO F</c> stores it, not the truncation of an arithmetic statement's transfer. The caller places the receiver's accessors.</summary>
    /// <param name="variable">The induction variable.</param>
    /// <param name="level">The level whose FROM operand it takes.</param>
    public ImmutableArray<EmitStmt> Initialize(Place variable, VaryingLevel level)
    {
        using var arithmetic = ctx.NativeArithmeticOperation.Push(false);   // no operation of the PERFORM's
        return move.EmitReceiver(level.InitialMove(variable), 0);
    }

    /// <summary>The augment of the item PERFORM VARYING or SEARCH VARYING varies (§2023:14.9.28.4 GR13, §2023:14.9.37.4 GR3 b and c): index-name / index data item → the
    /// guarded occurrence-number augment; a numeric data item → the addition of <paramref name="amount"/> to it (<see cref="NumericStoreEmitter.StoreSum(Place, BoundExpr)"/>).
    /// <para>The index arms are guarded. §2023:14.9.39.4 GR4a and §2023:13.18.38.4 GR2 (which names
    /// PERFORM VARYING and SEARCH beside SET as the three statements that may modify an index) make a result
    /// "outside the range of the values allowed by the implementor" the EC-RANGE-INDEX case with the receiving
    /// operand unchanged. A sum formed in the <c>long</c> carrier would wrap silently at that boundary
    /// (<c>SET IDX UP BY 9223372036854775800</c> then <c>UP BY 100</c> would leave IDX holding a
    /// negative occurrence number), so <see cref="CobolIndex.Augment"/> forms it in
    /// <c>Int128</c>, where the boundary is a value the runtime can see.</para>
    /// <para>The amount stays <c>Int128</c> into the runtime for the same reason: a PERFORM VARYING BY operand is
    /// an integer data item (§2023:14.9.28.3 SR4 a/c, so no integrality test belongs here) but may be up to 31 digits,
    /// which a <c>long</c> narrowing would wrap before the guard could see it.</para>
    /// <para>The numeric-data-item arm is deliberately not guarded: §2023:14.9.28.4 GR13's induction variable is a
    /// PICTURE store with its own §2023:14.7 size rules, and no index exists to be out of range.</para></summary>
    /// <param name="t">The index-name or data item to augment.</param>
    /// <param name="amount">The value written after BY, or SEARCH's 1.</param>
    /// <param name="detail">The statement this augment belongs to, for the EC-RANGE-INDEX detail, every caller
    /// names its own verb so the diagnostic reads as the user's statement, not as "SET".</param>
    public ImmutableArray<EmitStmt> AugmentSetTarget(BoundSetTarget t, BoundExpr amount, string detail)
    {
        if (t is SetPlaceTarget { Place: var p } && p.Item.Pic is not { Usage: Usage.Index })
            return numericStore.StoreSum(p, amount);
        return [SetNodes.Augment(ctx, t, down: false, num.RenderOperandLike(amount), detail)];
    }

    /// <summary>The only difference between the two arms, asked by <see cref="SetNodes.Conditions"/>. §2023:14.9.39.4 GR6 stores
    /// "the literal in the VALUE clause … If more than one literal is specified in the VALUE clause, the conditional variable is set to the value of the first literal that
    /// appears in the VALUE clause"; GR7 stores "the literal in the FALSE phrase of the VALUE clause" (§2023:13.18.63.4 GR20's literal-4). Everything after it is the one store
    /// both rules describe in the same words, so the FALSE arm inherits the figurative fill, the group-image splice and the category funnel without a second copy. The binder
    /// has already refused a FALSE arm with no phrase (§2023:14.9.39.3 SR7, COBOL2049). The arm is the group's, not the statement's: §2023:14.9.39.2
    /// Format 4's outer <c>…</c> repeats the whole <c>{ condition-name-1 } … TO { TRUE | FALSE }</c> unit, so one statement may store TRUE into one group and FALSE into the
    /// next.</summary>
    internal static string ConditionLiteral(Condition88 cond, bool toTrue) => toTrue ? cond.Values[0].Low : cond.FalseValue!;

    /// <summary>Whether the conditional variable <paramref name="variable"/> is an ordinary (alphanumeric) group, which takes its value through the one group-image store: it
    /// has neither a PICTURE nor an as-if one (<see cref="DataItem.OperandPic"/>, the one category reader, is null for exactly that shape). A bit or national group is not one:
    /// its as-if value is boolean or national positions, which the store routes to <c>FromBits</c> or <c>FromNat</c>.</summary>
    internal static bool TakesGroupImage(DataItem variable) => variable.OperandPic is null && variable.IsGroup;

    /// <summary><c>SET condition-name… TO {TRUE | FALSE}</c> (§2023:14.9.39 Format 4): GR6 does not describe a store of its own; it says the literal "is placed in the conditional
    /// variable according to the rules for the VALUE clause", so the one §2023:13.18.63 VALUE recipe (<see cref="DataEmitter.ValueOf"/>, the method that renders the variable's own
    /// VALUE clause) is the value, stored by <see cref="SetNodes.Conditions"/>.</summary>
    public ImmutableArray<EmitStmt> EmitSet(BoundSetConditions set) => SetNodes.Conditions(ctx, Data, brackets, debug, set);

}
