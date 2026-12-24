// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// Builds a bound boolean expression (<see cref="BoundBoolExpr"/>, ISO §2023:8.8.2) as a side-effect-free emit-tree
/// expression over the runtime <c>CobolBool</c> — a '0'/'1' bit-string value (D-B1).
/// Rule 4 (§2023:8.8.2 :9364) guarantees at most one <see cref="BoundBoolAll"/> operand of a binary op, so the
/// <c>…All</c> runtime forms take the concrete side ONCE (never double-built) and the positionless pattern
/// as a literal. This is the boolean-operator half of Phase-4 track (a) increment 2. A boolean SHIFT (§2023:8.8.2
/// rule 8, 2023) carries an integer count, so the build is parameterized by a <see cref="NumericRenderer"/>
/// (the count is a numeric operand, not a boolean one). The text callers that still compose C# take it through
/// <c>BooleanRenderer.Text.cs</c>.
/// </summary>
internal static partial class BooleanRenderer
{
    private static readonly PrimitiveType Str = new(Primitive.String);

    /// <param name="sending">The §2023:14.6.13.2 exempt context of the reads in this expression
    /// (<see cref="SendingRef"/>). Rule 1's checked boolean read is emitted unless the context is one of that
    /// rule's TWO exemptions — a class condition or VALIDATE.</param>
    public static EmitExpr Node(BoundBoolExpr e, NumericRenderer num, SendingRef sending = SendingRef.Normal)
    {
        using var scope = NumNodes.Shared.B.Family(EmitFamily.NationalAndBooleanData);
        using var unit = num.OpenUnit();
        return unit.Evaluated(e.Accept(new BuildVisitor(num, sending, sized: false)));
    }

    /// <summary>Build a boolean expression whose value is taken at ISO §2023:14.9.8.4 GR3's width — "the number of
    /// boolean positions in the largest boolean item referenced in the expression" — which is the rule of COMPUTE
    /// Format 2 alone. Everywhere else (an argument, a relation, an EVALUATE subject) the value has the length §2023:8.8.2 GR9 and GR10 give
    /// it, a literal's positions counted (<see cref="Node"/>). ⛔ THE WIDTH IS A RUN-TIME QUANTITY, so it is carried at run time: each ITEM
    /// leaf is wrapped <c>CobolBool.Item</c> (its own positions), each literal <c>CobolBool.Literal</c> (none),
    /// the operators' <c>CobolBoolSized</c> overloads keep the max, and <c>CobolBool.ToItemWidth</c> applies it
    /// once at the root. The bind-time width it replaces read a ref-mod length only when it was an integer
    /// literal and otherwise counted the WHOLE inner item — <c>B(1:N)</c> and <c>B(K:)</c> over-stated the width
    /// — and counted a BOOLEAN-OF-INTEGER whose length argument is a run-time value as NO item at all. Every
    /// operand's width is now the length of the value it actually produced, so no operand kind can be mis-sized
    /// by a width table that forgot it.</summary>
    public static EmitExpr NodeAtItemWidth(BoundBoolExpr e, NumericRenderer num, SendingRef sending = SendingRef.Normal)
    {
        var b = NumNodes.Shared.B;
        using var scope = b.Family(EmitFamily.NationalAndBooleanData);
        using var unit = num.OpenUnit();
        return unit.Evaluated(b.Call(RuntimeRefs.CobolBool.ToItemWidth, null, e.Accept(new BuildVisitor(num, sending, sized: true))));
    }

    // Dispatch through the generated exhaustive IBoundBoolExprVisitor (PHASE-07 Step 6): a new BoundBoolExpr leaf
    // is a COMPILE error here (the loud `_ =>` is gone). The visitor carries the NumericRenderer for shift counts.
    // `sized` selects the §2023:14.9.8.4 GR3 item-width-carrying form (NodeAtItemWidth): only the LEAVES differ —
    // the operators resolve to CobolBool's CobolBoolSized overloads by the operand type.
    private sealed class BuildVisitor(NumericRenderer num, SendingRef sending, bool sized) : IBoundBoolExprVisitor<EmitExpr>
    {
        private static EmitBuilder B => NumNodes.Shared.B;

        private EmitExpr Item(EmitExpr v) => sized ? B.Call(RuntimeRefs.CobolBool.Item, null, v) : v;
        private EmitExpr Lit(EmitExpr v) => sized ? B.Call(RuntimeRefs.CobolBool.Literal, null, v) : v;
        private static EmitExpr Bits(string bits) => B.Constant(Str, bits);

        public EmitExpr Visit(BoundBoolLiteral n) => Lit(Bits(n.Bits));
        // ⛔ THE BOOLEAN SENDING-READ CHOKEPOINT — the third of §2023:14.6.13.2's three, beside the fixed-point one in
        // NumericRenderer.ReadOf and the float one beside it. A category-boolean item IS a
        // '0'/'1' string (D-B1 — USAGE BIT takes the same character storage, §2023:13.18.40.4 GR14's representation
        // license), and a REDEFINES window over it can therefore deposit a character that is not a boolean value:
        // `MOVE "1Q01" TO <X(4) window>` then `COMPUTE R = B` propagated the Q straight into the boolean RESULT.
        // Rule 1 makes that EC-DATA-INCOMPATIBLE under checking; with checking off CobolBool's operators keep
        // treating a foreign position as boolean zero, which is what "the result of the reference is undefined"
        // licenses. BOTH arms are wrapped — the bit-GROUP arm derives its string from bits and so can only ever
        // pass the test, but arm-specific cleverness here is exactly the shape that left rule 2 unwired.
        public EmitExpr Visit(BoundBoolRef n)
        {
            return Item(num.ItemOperand(() =>
            {
                EmitExpr read = new OperandCharacters(num).BooleanItemRead(n.Place);
                return sending.BooleanChecked() ? B.Call(RuntimeRefs.CobolBool.Sending, null, read) : read;
            }));
        }

        // A boolean FUNCTION's returned value lives in a fresh temporary (§2023:15.4), not a stored item a window could
        // have corrupted, so it carries no rule-1 wrap, as a numeric intrinsic's value carries none.
        // It is an ITEM for GR3: a function-identifier "references a temporary data item" (§2023:8.4.3.2.4 GR1), and
        // BOOLEAN-OF-INTEGER "returns a boolean item" argument-2 positions long (§2023:15.13).
        public EmitExpr Visit(BoundBoolCall n) => Item(num.BooleanFunctionOperand(() => new OperandCharacters(num).AsString(new BoundComputedOperand(n.Call), sending: sending)));   // the boolean function's '0'/'1' image
        public EmitExpr Visit(BoundBoolAll n) => Lit(Bits(n.Bits));     // materialized at the combine site (…All forms)
        public EmitExpr Visit(BoundBoolNot n) => Not(n.Operand);
        public EmitExpr Visit(BoundBoolBinary n) => Binary(n);
        public EmitExpr Visit(BoundBoolShift n) => Shift(n);
        public EmitExpr Visit(BoundBoolError n) => Lit(ConditionNodes.Shared.Loud(Str, n.Feature));

        private EmitExpr Not(BoundBoolExpr op) =>
            // A B-NOT ALL … already constant-folded at bind (BoundBoolAll); any other operand flips at runtime.
            op is BoundBoolAll a ? Lit(Bits(a.Bits))
                : B.Call(sized ? RuntimeRefs.CobolBool.Not_CobolBoolSized : RuntimeRefs.CobolBool.Not_String, null, op.Accept(this));

        private EmitExpr Binary(BoundBoolBinary b)
        {
            // Rule 4: at most one side is ALL. When one side is the positionless pattern, use the …All form so the
            // concrete side evaluates exactly once (an intrinsic/UDF operand must not double-build — future-proof).
            if (b.Left is BoundBoolAll la)
                return B.Call(Combine(b.Op, all: true), null, b.Right.Accept(this), Bits(la.Bits));
            if (b.Right is BoundBoolAll ra)
                return B.Call(Combine(b.Op, all: true), null, b.Left.Accept(this), Bits(ra.Bits));
            return B.Call(Combine(b.Op, all: false), null, b.Left.Accept(this), b.Right.Accept(this));
        }

        /// <summary>The dyadic runtime member of the operator character the binder selects ('|' OR, '^' XOR, '&amp;' and the unreachable default AND), in the plain or the item-width-carrying form.</summary>
        private MethodRef Combine(char op, bool all) => (op, all, sized) switch
        {
            ('|', false, false) => RuntimeRefs.CobolBool.Or_String_String,
            ('|', false, true) => RuntimeRefs.CobolBool.Or_CobolBoolSized_CobolBoolSized,
            ('|', true, false) => RuntimeRefs.CobolBool.OrAll_String_String,
            ('|', true, true) => RuntimeRefs.CobolBool.OrAll_CobolBoolSized_String,
            ('^', false, false) => RuntimeRefs.CobolBool.Xor_String_String,
            ('^', false, true) => RuntimeRefs.CobolBool.Xor_CobolBoolSized_CobolBoolSized,
            ('^', true, false) => RuntimeRefs.CobolBool.XorAll_String_String,
            ('^', true, true) => RuntimeRefs.CobolBool.XorAll_CobolBoolSized_String,
            (_, false, false) => RuntimeRefs.CobolBool.And_String_String,
            (_, false, true) => RuntimeRefs.CobolBool.And_CobolBoolSized_CobolBoolSized,
            (_, true, false) => RuntimeRefs.CobolBool.AndAll_String_String,
            (_, true, true) => RuntimeRefs.CobolBool.AndAll_CobolBoolSized_String,
        };

        private EmitExpr Shift(BoundBoolShift s)
        {
            // The count is a numeric operand built as an integer (m=0 implementor choice — a fractional count
            // truncates, ISO §2023:8.8.2 GR8 "repeat until iterations == K"); the runtime kernel guards k ≤ 0 / k ≥ N.
            EmitExpr operand = s.Operand.Accept(this);   // written before the count
            EmitExpr count = NumNodes.Shared.HostInt64(NumericRenderer.AlignNode(num.Render(s.Count, ReceiverContext.None, sending), 0));
            MethodRef method = (s.Kind, sized) switch
            {
                (BoolShiftKind.Left, false) => RuntimeRefs.CobolBool.ShiftLeft_String_Int64,
                (BoolShiftKind.Left, true) => RuntimeRefs.CobolBool.ShiftLeft_CobolBoolSized_Int64,
                (BoolShiftKind.Right, false) => RuntimeRefs.CobolBool.ShiftRight_String_Int64,
                (BoolShiftKind.Right, true) => RuntimeRefs.CobolBool.ShiftRight_CobolBoolSized_Int64,
                (BoolShiftKind.LeftCircular, false) => RuntimeRefs.CobolBool.ShiftLeftCircular_String_Int64,
                (BoolShiftKind.LeftCircular, true) => RuntimeRefs.CobolBool.ShiftLeftCircular_CobolBoolSized_Int64,
                (_, false) => RuntimeRefs.CobolBool.ShiftRightCircular_String_Int64,
                (_, true) => RuntimeRefs.CobolBool.ShiftRightCircular_CobolBoolSized_Int64,
            };
            return num.Operator(B.Call(method, null, operand, count));
        }
    }
}
