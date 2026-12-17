// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE COLLATING ARGUMENT OF A CHARACTER COMPARISON AS DATA (ISO §2023:8.8.4.2.7 to §2023:8.8.4.2.10): the padding character a shorter operand is extended with (a space for
/// alphanumeric and national operands, boolean zero <c>'0'</c> for boolean ones, §2023:8.8.4.2.8) or the <c>CobolCollation</c> carrier a non-native sequence names. The two never
/// coexist (a boolean comparison is never collated), so the choice of the runtime's overload is a fact of this value, not of a text fragment.
/// </summary>
internal readonly record struct Weights(EmitExpr? Collation = null, char Pad = ' ')
{
    /// <summary>The native sequence: the two-argument comparison, a shorter operand extended with spaces.</summary>
    public static Weights Native => new(null, ' ');

    /// <summary>A boolean comparison: value comparison with boolean zero as the extension (§2023:8.8.4.2.8).</summary>
    public static Weights Boolean => new(null, '0');
}

/// <summary>
/// ⛔ THE CONDITION KERNELS AS EMIT-TREE NODES (DESIGN-emit-tree.md section 4, the Conditions and ConditionNames families): every runtime member the condition renderers call,
/// one method each, taking the operands as nodes and returning the call, so no condition rule is written twice (a node of this file is the one spelling of the member it names).
/// The caller holds the <see cref="EmitBuilder.Family"/> scope the nodes are stamped with.
/// </summary>
internal readonly struct ConditionNodes(EmitBuilder b)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Chr = new(Primitive.Char);
    private static readonly PrimitiveType Obj = new(Primitive.Object);

    /// <summary>The delegate type <c>Func&lt;bool&gt;</c> a per-evaluation window and the size-error guard are lambdas of.</summary>
    internal static readonly EmitType FuncBool = new GenericInstance(RuntimeRefs.Types.Func_1, [Bool]);

    /// <summary>The kernels over the builder every condition node is made by (nodes are builder-independent: a builder only allocates identities and stamps the family).</summary>
    public static ConditionNodes Shared => new(NumNodes.Shared.B);

    /// <summary>The builder the nodes are made by.</summary>
    public EmitBuilder B => b;

    // ── constants ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The constants and the loud value are <see cref="NumNodes"/>' own, the one spelling of each.</summary>
    private NumNodes K => new(b);

    /// <summary>A <c>bool</c> constant (<see cref="NumNodes.Flag"/>).</summary>
    public EmitExpr Flag(bool value) => K.Flag(value);
    /// <summary>An <c>int</c> constant (<see cref="NumNodes.I"/>).</summary>
    public EmitExpr I(int value) => K.I(value);
    /// <summary>A string constant (<see cref="NumNodes.S"/>).</summary>
    public EmitExpr S(string value) => K.S(value);
    /// <summary>A <c>char</c> constant.</summary>
    public EmitExpr C(char value) => b.Constant(Chr, value);
    /// <summary>The value of a construct the compiler does not give a number, which fails loud when it is reached (<see cref="NumNodes.Loud"/>, §1.4).</summary>
    public EmitExpr Loud(EmitType type, string feature) => K.Loud(type, feature);

    // ── boolean composition ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The operator the bound logical operation names, over two <c>bool</c>s: the short-circuit AND and OR, and the exclusive OR (a non-short-circuit <c>^</c>).</summary>
    public EmitExpr Combine(LogicalOperator op, EmitExpr left, EmitExpr right) => op switch
    {
        LogicalOperator.And => b.Logical(LogicalOp.AndAlso, left, right),
        LogicalOperator.Or => b.Logical(LogicalOp.OrElse, left, right),
        LogicalOperator.Xor => b.Binary(BinaryOp.Xor, left, right),
        _ => throw new ArgumentOutOfRangeException(nameof(op), op, "not a logical operator"),
    };

    /// <summary><c>!operand</c>.</summary>
    public EmitExpr Not(EmitExpr operand) => b.Unary(UnaryOp.Not, operand);

    /// <summary><paramref name="operand"/> or its negation, as the condition's <c>NOT</c> says.</summary>
    public EmitExpr Negated(EmitExpr operand, bool negated) => negated ? Not(operand) : operand;

    /// <summary>The comparison operator of a bound relation.</summary>
    public static BinaryOp Operator(RelationalOperator op) => op switch
    {
        RelationalOperator.Equal => BinaryOp.Equal,
        RelationalOperator.NotEqual => BinaryOp.NotEqual,
        RelationalOperator.Less => BinaryOp.Less,
        RelationalOperator.LessOrEqual => BinaryOp.LessOrEqual,
        RelationalOperator.Greater => BinaryOp.Greater,
        RelationalOperator.GreaterOrEqual => BinaryOp.GreaterOrEqual,
        _ => throw new ArgumentOutOfRangeException(nameof(op), op, "not a relational operator"),
    };

    /// <summary>A three-way comparison's result (<c>int</c>) against zero: <c>compare op 0</c>.</summary>
    public EmitExpr Against0(RelationalOperator op, EmitExpr threeWay) => b.Binary(Operator(op), threeWay, I(0));

    /// <summary>The negation of <paramref name="core"/> when the relation is not an equality (<c>!(core)</c>), else <paramref name="core"/>: the identity relations' <c>==</c> and <c>!=</c>.</summary>
    public EmitExpr Identity(RelationalOperator op, EmitExpr core) => op == RelationalOperator.Equal ? core : Not(core);

    // ── the algebraic comparison of two scaled values ────────────────────────────────────────────────────────────────────────────────────────

    private static readonly MethodRef[] Int128Ops =
    [
        RuntimeRefs.Int128.op_Equality, RuntimeRefs.Int128.op_Inequality, RuntimeRefs.Int128.op_LessThan, RuntimeRefs.Int128.op_LessThanOrEqual,
        RuntimeRefs.Int128.op_GreaterThan, RuntimeRefs.Int128.op_GreaterThanOrEqual,
    ];

    /// <summary>The comparison of two values of one numeric type: C#'s operator on a CLI numeric, <c>Int128</c>'s operator method otherwise (both sides widened through <c>Int128</c>'s implicit
    /// operators, as C# does it for a <c>long</c> beside an <c>Int128</c>).</summary>
    public EmitExpr CompareValues(RelationalOperator op, EmitExpr left, EmitExpr right)
    {
        if (left.Type is PrimitiveType l && right.Type is PrimitiveType r && l.Kind == r.Kind && l.Kind != Primitive.Int128 && l.Kind != Primitive.UInt128)
            return b.Binary(Operator(op), left, right);
        var nodes = NumNodes.Shared;
        var method = Int128Ops[op switch
        {
            RelationalOperator.Equal => 0, RelationalOperator.NotEqual => 1, RelationalOperator.Less => 2,
            RelationalOperator.LessOrEqual => 3, RelationalOperator.Greater => 4, RelationalOperator.GreaterOrEqual => 5,
            _ => throw new ArgumentOutOfRangeException(nameof(op), op, "not a relational operator"),
        }];
        return b.Call(method, null, nodes.W(left), nodes.W(right));
    }

    /// <summary><c>Int128.Sign(value)</c> of an <c>Int128</c> significand against zero: <c>sign op 0</c> (the SDIDI's sign test).</summary>
    public EmitExpr SignOf(EmitExpr significand) => b.Call(RuntimeRefs.Int128.Sign, null, significand);

    /// <summary><c>CobolDec.Sig</c>: the significand of an SDIDI value.</summary>
    public EmitExpr Significand(EmitExpr dec) => b.Call(RuntimeRefs.CobolDec.get_Sig, dec);

    // ── character comparison ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>CobolString.Compare(a, b[, collation | pad])</c>: the three-way comparison of two character values (§2023:8.8.4.2).</summary>
    public EmitExpr Compare(EmitExpr a, EmitExpr c, Weights w) => w.Collation is { } collation
        ? b.Call(RuntimeRefs.CobolString.Compare_String_String_CobolCollation, null, a, c, collation)
        : b.Call(RuntimeRefs.CobolString.Compare_String_String_Char, null, a, c, C(w.Pad));

    /// <summary><c>CobolString.CompareFig</c>: the comparison of a relation whose <paramref name="figIsLeft"/> side is a figurative seed the run time sizes to the other operand (§2023:8.3.3.6.4 GR2).</summary>
    public EmitExpr CompareFig(EmitExpr a, EmitExpr c, bool figIsLeft, Weights w) => w.Collation is { } collation
        ? b.Call(RuntimeRefs.CobolString.CompareFig_String_String_Boolean_CobolCollation, null, a, c, Flag(figIsLeft), collation)
        : b.Call(RuntimeRefs.CobolString.CompareFig_String_String_Boolean_Char, null, a, c, Flag(figIsLeft), C(w.Pad));

    /// <summary><c>CobolString.ThruMember</c>: the through-range test that sets EC-RANGE-INVALID for an inverted range (§2023:14.7.8 GR2).</summary>
    public EmitExpr ThruMember(EmitExpr read, EmitExpr lo, EmitExpr hi, Weights w) => w.Collation is { } collation
        ? b.Call(RuntimeRefs.CobolString.ThruMember_String_String_String_CobolCollation, null, read, lo, hi, collation)
        : b.Call(RuntimeRefs.CobolString.ThruMember_String_String_String_Char, null, read, lo, hi, C(w.Pad));

    /// <summary><c>CobolString.ThruMemberFig</c>: <see cref="ThruMember"/> with one or both ends a figurative seed.</summary>
    public EmitExpr ThruMemberFig(EmitExpr read, EmitExpr lo, EmitExpr hi, bool loFig, bool hiFig, Weights w) => w.Collation is { } collation
        ? b.Call(RuntimeRefs.CobolString.ThruMemberFig_String_String_String_Boolean_Boolean_CobolCollation, null, read, lo, hi, Flag(loFig), Flag(hiFig), collation)
        : b.Call(RuntimeRefs.CobolString.ThruMemberFig_String_String_String_Boolean_Boolean_Char, null, read, lo, hi, Flag(loFig), Flag(hiFig), C(w.Pad));

    // ── references, pointers and tags ─────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>object.ReferenceEquals(a, b)</c>: object references are equal when they are the same reference (§2023:8.8.4.2.15).</summary>
    public EmitExpr ReferenceEquals(EmitExpr a, EmitExpr c) => b.Call(RuntimeRefs.Object.ReferenceEquals_, null, AsObject(a), AsObject(c));

    /// <summary><paramref name="reference"/> as <c>object</c> (a reference conversion: the argument of <c>ReferenceEquals</c> is the universal type, and an argument converts only explicitly).</summary>
    private EmitExpr AsObject(EmitExpr reference) => reference.Type == Obj ? reference : b.Convert(reference, Obj, ConversionKind.Reference, isImplicit: false);

    /// <summary><c>ManagedPointer.SameTarget</c> (§2023:8.8.4.2.16).</summary>
    public EmitExpr SameDataTarget(EmitExpr a, EmitExpr c) => b.Call(RuntimeRefs.ManagedPointer.SameTarget, null, a, c);

    /// <summary><c>ProgramPointer.SameTarget</c> (§2023:8.8.4.2.16).</summary>
    public EmitExpr SameProgramTarget(EmitExpr a, EmitExpr c) => b.Call(RuntimeRefs.ProgramPointer.SameTarget, null, a, c);

    /// <summary><c>FunctionPointer.SameTarget</c> (§2023:8.8.4.2.16).</summary>
    public EmitExpr SameFunctionTarget(EmitExpr a, EmitExpr c) => b.Call(RuntimeRefs.FunctionPointer.SameTarget, null, a, c);

    /// <summary><c>MessageTag.SameParty</c> (§2023:8.8.4.2.14).</summary>
    public EmitExpr SameParty(EmitExpr a, EmitExpr c) => b.Call(RuntimeRefs.MessageTag.SameParty, null, a, c);

    /// <summary>The predefined NULL of the program-pointer category.</summary>
    public EmitExpr ProgramPointerNull() => b.Load(b.FieldAt(null, RuntimeRefs.ProgramPointer.Null));

    /// <summary>The predefined NULL of the function-pointer category.</summary>
    public EmitExpr FunctionPointerNull() => b.Load(b.FieldAt(null, RuntimeRefs.FunctionPointer.Null));

    /// <summary>The predefined NULL of the message-tag category.</summary>
    public EmitExpr MessageTagNull() => b.Load(b.FieldAt(null, RuntimeRefs.MessageTag.Null));

    /// <summary>The null data pointer carrier is a C# null, which a relation against a data pointer reads as the absent target.</summary>
    public EmitExpr DataPointerNull() => b.Constant(RuntimeRefs.Types.ManagedPointer, null);

    // ── switches, size errors, booleans ──────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>ExternalSwitches.Get(name)</c>: the switch-status condition's position (§2023:8.8.4.6.3 GR1).</summary>
    public EmitExpr SwitchOn(string implementorName) => b.Call(RuntimeRefs.ExternalSwitches.Get, null, S(implementorName));

    /// <summary><c>CobolSizeError.FalseWhenRaised(() =&gt; condition)</c>: a COBOL-85 condition whose arithmetic raises a size error is false (§1985:B.2.2 item 45).</summary>
    public EmitExpr FalseWhenRaised(EmitExpr condition) =>
        b.Call(RuntimeRefs.CobolSizeError.FalseWhenRaised, null, Window(b.Block(b.Return(condition))));

    /// <summary>A per-evaluation window: the lambda whose body runs <paramref name="body"/> each time the condition that holds it evaluates, called at once (<c>new Func&lt;bool&gt;(() =&gt; { … })()</c>;
    /// §2023:8.4.3.2.4 GR1 and GR6a, §2023:8.8.4.13 GR2).</summary>
    public EmitExpr Evaluated(Block body) => b.Call(RuntimeRefs.Func_1.Invoke.On(Bool), Window(body));

    private EmitExpr Window(Block body) => b.Lambda(null, [], body, FuncBool, isStatic: false);

    /// <summary><c>CobolBool.IsTrue(value)</c>: a simple boolean condition is true iff the boolean value is 1 (§2023:8.8.4.3.4 GR1).</summary>
    public EmitExpr IsTrue(EmitExpr value) => b.Call(RuntimeRefs.CobolBool.IsTrue, null, value);

    /// <summary><c>CobolBool.Equal(a, b)</c>: the value comparison of two boolean values with right zero-extension (§2023:8.8.4.2.8).</summary>
    public EmitExpr BoolEqual(EmitExpr a, EmitExpr c) => b.Call(RuntimeRefs.CobolBool.Equal, null, a, c);

    // ── class conditions ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>CobolClass.IsNumeric(operand)</c>: the content consists entirely of digits (§2023:8.8.4.4.4 GR3 n.2).</summary>
    public EmitExpr ClassIsNumeric(EmitExpr operand) => b.Call(RuntimeRefs.CobolClass.IsNumeric, null, operand);

    /// <summary><c>CobolClass.IsBoolean(operand)</c> (§2023:8.8.4.4.4 GR3e).</summary>
    public EmitExpr ClassIsBoolean(EmitExpr operand) => b.Call(RuntimeRefs.CobolClass.IsBoolean, null, operand);

    /// <summary>ALPHABETIC, ALPHABETIC-UPPER or ALPHABETIC-LOWER over <paramref name="operand"/>, under <paramref name="classification"/> (<c>__CLASSIFY.For(national)</c>) when the program names a
    /// character classification (§2023:8.8.4.4.4 GR3 b1, c1, d1), else under the coded character set's rule (b2, c2, d2).</summary>
    public EmitExpr ClassIsAlphabetic(char kind, EmitExpr operand, EmitExpr? classification) => (kind, classification) switch
    {
        ('A', null) => b.Call(RuntimeRefs.CobolClass.IsAlphabetic_String, null, operand),
        ('A', { } c) => b.Call(RuntimeRefs.CobolClass.IsAlphabetic_String_LocaleFacts, null, operand, c),
        ('U', null) => b.Call(RuntimeRefs.CobolClass.IsAlphabeticUpper_String, null, operand),
        ('U', { } c) => b.Call(RuntimeRefs.CobolClass.IsAlphabeticUpper_String_LocaleFacts, null, operand, c),
        ('L', null) => b.Call(RuntimeRefs.CobolClass.IsAlphabeticLower_String, null, operand),
        ('L', { } c) => b.Call(RuntimeRefs.CobolClass.IsAlphabeticLower_String_LocaleFacts, null, operand, c),
        _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "not an alphabetic class"),
    };

    /// <summary><c>CobolClass.IsInClass(operand, members)</c>: a user-defined class (§2023:8.8.4.4).</summary>
    public EmitExpr InClass(EmitExpr operand, string members) => b.Call(RuntimeRefs.CobolClass.IsInClass, null, operand, S(members));

    /// <summary><c>CobolClass.IsInCodedSet(operand, kind)</c>: membership of an alphabet's coded character set (§2023:8.8.4.4.4 GR3 a).</summary>
    public EmitExpr InCodedSet(EmitExpr operand, int kind) =>
        b.Call(RuntimeRefs.CobolClass.IsInCodedSet, null, operand, b.Constant(RuntimeRefs.Types.CobolClass_CodedSetKind, kind));

    /// <summary><c>CobolFloatClass.Is(carrier, test)</c> over a binary32 or binary64 carrier, never a widened value.</summary>
    public EmitExpr FloatClass(EmitExpr carrier, WiseOwl.Cobol.Runtime.FloatClassTest test) =>
        b.Call(carrier.Type is PrimitiveType { Kind: Primitive.Single } ? RuntimeRefs.CobolFloatClass.Is_Single_FloatClassTest : RuntimeRefs.CobolFloatClass.Is_Double_FloatClassTest,
            null, carrier, b.Constant(RuntimeRefs.Types.FloatClassTest, (int)test));

    /// <summary><c>CobolFloatClass.IsImage(image, profile, test)</c>: a float stored as its IEEE window image.</summary>
    public EmitExpr FloatClassImage(EmitExpr image, EmitExpr profile, WiseOwl.Cobol.Runtime.FloatClassTest test) =>
        b.Call(RuntimeRefs.CobolFloatClass.IsImage, null, image, profile, b.Constant(RuntimeRefs.Types.FloatClassTest, (int)test));

    /// <summary><c>CobolNum.IsNumericImage(image, profile)</c>: the one NUMERIC class predicate over a numeric item's stored image (§2023:8.8.4.4.4 GR3 n.1).</summary>
    public EmitExpr NumericImage(EmitExpr image, EmitExpr profile) => b.Call(RuntimeRefs.CobolNum.IsNumericImage, null, image, profile);

    /// <summary><c>CobolValueClass.IsNumeric(dec)</c>.</summary>
    public EmitExpr ValueIsNumeric(EmitExpr dec) => b.Call(RuntimeRefs.CobolValueClass.IsNumeric, null, dec);

    /// <summary><c>CobolValueClass.IsExtreme(dec, positive, negative)</c>.</summary>
    public EmitExpr ValueIsExtreme(EmitExpr dec, EmitExpr positive, EmitExpr? negative) =>
        b.Call(RuntimeRefs.CobolValueClass.IsExtreme, null, dec, positive,
            negative is null ? b.Default(NullableDec) : b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.CobolDec), negative));

    /// <summary><c>CobolValueClass.IsInArithmeticRange(dec, farthest, nearest)</c>.</summary>
    public EmitExpr ValueIsInArithmeticRange(EmitExpr dec, EmitExpr farthest, EmitExpr nearest) =>
        b.Call(RuntimeRefs.CobolValueClass.IsInArithmeticRange, null, dec, farthest, nearest);

    private static readonly EmitType NullableDec = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.CobolDec]);

    /// <summary><c>CobolEdit.IsBlanked(image)</c>: the image is all spaces (§2023:13.18.8.4 GR3).</summary>
    public EmitExpr IsBlanked(EmitExpr image) => b.Call(RuntimeRefs.CobolEdit.IsBlanked, null, image);

    /// <summary><c>VarGroupComparison.Compare</c>: two compatible groups, each its §2023:8.5.1.12 carrier in its own shape (§2023:8.8.4.2.17).</summary>
    public EmitExpr VarGroupCompare(EmitExpr left, EmitExpr leftShape, EmitExpr right, EmitExpr rightShape, EmitExpr? collation) =>
        b.Call(RuntimeRefs.VarGroupComparison.Compare, null, left, leftShape, right, rightShape, collation ?? b.Constant(RuntimeRefs.Types.CobolCollation, null));

    /// <summary>The type <c>object</c>.</summary>
    internal static EmitType ObjectType => Obj;

    /// <summary>The type <c>long</c>.</summary>
    internal static EmitType LongType => Long;
}
