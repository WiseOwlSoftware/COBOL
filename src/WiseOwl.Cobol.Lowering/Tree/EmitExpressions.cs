// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>A storage location at .NET level. It is used only through <see cref="Load"/>, <see cref="Store"/> or <see cref="AddressOf"/>, so a chain of struct
/// fields is explicit (the IL printer emits <c>ldflda … ldfld</c>, the C# printer <c>a.b.c</c>). A property is never a place: its access is a <see cref="Call"/>.</summary>
[EmitNode]
public abstract record EmitPlace : EmitNode
{
    /// <summary>The type of the value the place holds.</summary>
    public abstract EmitType Type { get; }
}

/// <summary>A local variable.</summary>
public sealed record LocalPlace(Local Local) : EmitPlace
{
    /// <inheritdoc/>
    public override EmitType Type => Local.Type;
}

/// <summary>The enclosing method's parameter at <paramref name="Index"/> (counted from 0, <c>this</c> not counted), declared <paramref name="Name"/>: the IL printer reads the index,
/// the C# printer the name, and the checker holds both to the method's <see cref="ParameterDecl"/> (kb/Work PB6893).</summary>
public sealed record ParamPlace(int Index, string Name, EmitType ParameterType) : EmitPlace
{
    /// <inheritdoc/>
    public override EmitType Type => ParameterType;
}

/// <summary><c>this</c>.</summary>
public sealed record ThisPlace(EmitType SelfType) : EmitPlace
{
    /// <inheritdoc/>
    public override EmitType Type => SelfType;
}

/// <summary>A field of <paramref name="Instance"/> (null for a static field).</summary>
public sealed record FieldPlace(EmitExpr? Instance, FieldRef Field) : EmitPlace
{
    /// <inheritdoc/>
    public override EmitType Type => Field.Type;
}

/// <summary>An element of an array.</summary>
public sealed record ElementPlace(EmitExpr Array, EmitExpr Index) : EmitPlace
{
    /// <inheritdoc/>
    public override EmitType Type => Array.Type is ArrayType a ? a.Element : throw new InvalidOperationException("an element place of a value that is no array");
}

/// <summary>The location a by-reference value refers to.</summary>
public sealed record DerefPlace(EmitExpr ByRef) : EmitPlace
{
    /// <inheritdoc/>
    public override EmitType Type => ByRef.Type is ByRefType b ? b.Element : throw new InvalidOperationException("a dereference of a value that is no by-ref");
}

/// <summary>The variable that holds the value of <paramref name="Value"/> where an access needs its address (kb/Work PB6907): an instance member of a struct that is a call's
/// value, such as the indexer of the <c>ReadOnlySpan&lt;byte&gt;</c> a property returns, is called on the address of a temporary the value is stored into. C# makes that
/// temporary and names it nowhere (<c>__SegOf[__pc]</c>), and the IL printer declares one (<c>stloc</c>, <c>ldloca</c>). It is read only through an <c>in</c>
/// <see cref="AddressOf"/>, a receiver that is not written: rule B14 refuses a load of it, a store to it and any other address of it.</summary>
public sealed record ValuePlace(EmitExpr Value) : EmitPlace
{
    /// <inheritdoc/>
    public override EmitType Type => Value.Type;
}

/// <summary>A variable a <see cref="DisplayClassDecl"/> captured, reached through that environment's instance.</summary>
public sealed record CapturedPlace(int EnvironmentId, Local Variable) : EmitPlace
{
    /// <inheritdoc/>
    public override EmitType Type => Variable.Type;
}

/// <summary>An expression. Its <see cref="Type"/> is stated, never inferred by a printer. Children evaluate in the order they are listed: the order of the properties
/// of the record, which is the evaluation order.</summary>
[EmitNode]
public abstract record EmitExpr : EmitNode
{
    /// <summary>The expression's type.</summary>
    public abstract EmitType Type { get; }
}

/// <summary>A constant of <paramref name="ConstantType"/>: a boxed primitive, a string, an enum's underlying value, or null (a null reference of that type).</summary>
public sealed record Constant(EmitType ConstantType, object? Value) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => ConstantType;
}

/// <summary><c>default(T)</c>.</summary>
public sealed record DefaultValue(EmitType ValueType) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => ValueType;
}

/// <summary>The value at a place.</summary>
public sealed record Load(EmitPlace Place) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Place.Type;
}

/// <summary>The address of a place, as a by-reference value of <paramref name="Kind"/>.</summary>
public sealed record AddressOf(EmitPlace Place, EmitRefKind Kind) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new ByRefType(Place.Type, Kind);

    /// <summary>True when the address is an OUT VARIABLE DECLARATION, C#'s <c>out var x</c>: the argument declares the local it names (<see cref="EmitBuilder.OutDeclaration"/>),
    /// whose scope is the enclosing statement's (ECMA-334 §7.7.1: a <see cref="While"/>'s condition and body, else the enclosing block). Only an <c>out</c> address of a local
    /// declares. A while whose condition declares its loop variable is the loop C# lowers with the test at the top (the variable is the loop's own), which a local declared
    /// before the loop does not reproduce.</summary>
    public bool Declares { get; init; }
}

/// <summary>An assignment: stores the value and is itself the value stored, so it may serve as an assignment expression.</summary>
public sealed record Store(EmitPlace Place, EmitExpr Value) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Place.Type;
}

/// <summary>A call of one exact method. Arguments are positional against the exact signature, an omitted optional argument is filled in from metadata, and a
/// struct receiver is an <see cref="AddressOf"/>. The receiver is null for a static method.</summary>
public sealed record Call(MethodTarget Target, EmitExpr? Receiver, ImmutableArray<EmitExpr> Args) : EmitExpr
{
    /// <summary>⛔ A BASE CALL (C# <c>base.M(…)</c>; CLI <c>call</c>, never <c>callvirt</c>; kb/Work PB7251 wave D): the method a base class of the enclosing type declares, run on
    /// <c>this</c> exactly as declared and never dispatched to an override (the OO universal dispatch's <c>base.__CobolInvoke</c>, §2023:9.3.6 step 4, and a SUPER call the derivation
    /// reaches, §2023:8.4.3.8.4 GR3). Its receiver is <c>this</c>, and its method an instance method of a proper base class of the type (rule B17).</summary>
    public bool IsBaseCall { get; init; }

    /// <inheritdoc/>
    public override EmitType Type => EmitTypeText.Substitute(Target.Definition.ReturnType, EmitTypeText.ArgumentsOf(Target.Definition.DeclaringType), Target.TypeArguments);
}

/// <summary>A call of a local function (kb/Work PB6907) a <see cref="LocalFunctionDecl"/> of an enclosing block declares: every argument written, positional against its
/// parameters (a default the declaration states is for the text that still calls it, never filled in here). Every local its body reads, directly or through the local
/// functions it calls, is definitely assigned at the call (C# CS0165; rule B15).</summary>
public sealed record LocalFunctionCall(LocalFunction Function, ImmutableArray<EmitExpr> Args) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Function.Return;
}

/// <summary>A constructor call.</summary>
public sealed record New(CtorRef Ctor, ImmutableArray<EmitExpr> Args) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Ctor.DeclaringType;
}

/// <summary><c>new T[length]</c>.</summary>
public sealed record NewArray(EmitType Element, EmitExpr Length) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new ArrayType(Element);
}

/// <summary>An array of its elements.</summary>
public sealed record ArrayInit(EmitType Element, ImmutableArray<EmitExpr> Elements) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new ArrayType(Element);
}

/// <summary>⛔ A READ-ONLY SPAN OF CONSTANTS (C# 12's collection expression <c>[1, 2, 3]</c> as a <c>ReadOnlySpan&lt;T&gt;</c>; kb/Work PB6912: the published record's layout arguments of
/// <c>VarGroupRunCodec.RunOf</c>, <c>WindowOf</c> and the cell's variable-length group helpers): constant data, so no array is allocated where it is passed (the C# compiler keeps the
/// elements in the assembly's static data and reads a span over them, <c>RuntimeHelpers.CreateSpan</c>; an empty one is the default span). Each element is a <see cref="Constant"/>
/// of <see cref="Element"/>, a primitive integral type (rule B10).</summary>
public sealed record SpanInit(EmitType Element, ImmutableArray<EmitExpr> Elements) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "ReadOnlySpan`1", 1)), [Element]);
}

/// <summary>One member assignment of an <see cref="ObjectInit"/> or a <see cref="CloneWith"/>.</summary>
[EmitNode]
public abstract record MemberInit : EmitNode;

/// <summary>A property set by an initializer.</summary>
public sealed record PropertyInit(PropertyRef Property, EmitExpr Value) : MemberInit;

/// <summary>A field set by an initializer.</summary>
public sealed record FieldInit(FieldRef Field, EmitExpr Value) : MemberInit;

/// <summary>A construction followed by member assignments (<c>new T(…) { A = x }</c>).</summary>
public sealed record ObjectInit(New New, ImmutableArray<MemberInit> Inits) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => New.Type;
}

/// <summary>"Copy through <c>&lt;Clone&gt;$</c>, then call the init setters": the C# printer prints <c>record with { … }</c>.</summary>
public sealed record CloneWith(EmitExpr Record, ImmutableArray<PropertyInit> Inits) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Record.Type;
}

/// <summary>How a <see cref="Conversion"/> changes a value.</summary>
public enum ConversionKind
{
    /// <summary>The same type.</summary>
    Identity,
    /// <summary>A numeric conversion that cannot lose a value.</summary>
    NumericWiden,
    /// <summary>A numeric conversion that may lose a value and throws when it does (<c>checked</c>).</summary>
    NumericNarrowChecked,
    /// <summary>A numeric conversion that may lose a value and wraps (<c>unchecked</c>).</summary>
    NumericNarrowUnchecked,
    /// <summary>A user-defined operator (<see cref="Conversion.UserMethod"/>): <c>Occurrence ↔ long</c>, <c>long → Int128</c>.</summary>
    UserDefined,
    /// <summary>A value to <c>object</c>.</summary>
    Box,
    /// <summary>An <c>object</c> to a value type.</summary>
    Unbox,
    /// <summary>A reference to another reference type of its hierarchy.</summary>
    Reference,
    /// <summary>A reference to another reference type of its hierarchy, or null when the object is no instance of it (C# <c>x as T</c>; the CLI's <c>isinst</c>,
    /// ECMA-335 III.4.6). Never implicit: it is the conversion that cannot fail.</summary>
    TryReference,
}

/// <summary>An explicit conversion; the lowering inserts every one, from one fixed table. <paramref name="Implicit"/> is semantic: it is the conversion C# applies with
/// no cast, which the C# printer prints as nothing.</summary>
public sealed record Conversion(EmitExpr Operand, EmitType To, ConversionKind Kind, bool Implicit, MethodRef? UserMethod) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => To;
}

/// <summary>A unary operator on a primitive.</summary>
public enum UnaryOp
{
    /// <summary>Arithmetic negation.</summary>
    Negate,
    /// <summary>Logical not.</summary>
    Not,
    /// <summary>Bitwise complement.</summary>
    BitwiseNot,
}

/// <summary>A binary operator on primitives.</summary>
public enum BinaryOp
{
    /// <summary><c>+</c>.</summary>
    Add,
    /// <summary><c>-</c>.</summary>
    Subtract,
    /// <summary><c>*</c>.</summary>
    Multiply,
    /// <summary><c>/</c>.</summary>
    Divide,
    /// <summary><c>%</c>.</summary>
    Remainder,
    /// <summary><c>&amp;</c>.</summary>
    And,
    /// <summary><c>|</c>.</summary>
    Or,
    /// <summary><c>^</c>.</summary>
    Xor,
    /// <summary><c>&lt;&lt;</c> (the right operand is <c>int</c>).</summary>
    ShiftLeft,
    /// <summary><c>&gt;&gt;</c> (the right operand is <c>int</c>).</summary>
    ShiftRight,
    /// <summary><c>==</c>.</summary>
    Equal,
    /// <summary><c>!=</c>.</summary>
    NotEqual,
    /// <summary><c>&lt;</c>.</summary>
    Less,
    /// <summary><c>&lt;=</c>.</summary>
    LessOrEqual,
    /// <summary><c>&gt;</c>.</summary>
    Greater,
    /// <summary><c>&gt;=</c>.</summary>
    GreaterOrEqual,
}

/// <summary>Whether an operator yields a <c>bool</c>.</summary>
public static class BinaryOps
{
    /// <summary>True for the six comparisons.</summary>
    public static bool IsComparison(this BinaryOp op) => op >= BinaryOp.Equal;
    /// <summary>True for a shift.</summary>
    public static bool IsShift(this BinaryOp op) => op is BinaryOp.ShiftLeft or BinaryOp.ShiftRight;
}

/// <summary>A unary operator on a primitive. Its operand is promoted and its type is the one <see cref="EmitOperators.UnaryResult"/> gives (<c>-b</c> of a <c>byte</c> is an
/// <c>int</c>). Int128 and UInt128 arithmetic is a <see cref="Call"/> of <c>op_UnaryNegation</c> and the like, never this.</summary>
public sealed record Unary(UnaryOp Op, EmitExpr Operand) : EmitExpr
{
    /// <inheritdoc/>
    /// <remarks>Defined only on a node <see cref="EmitTreeChecker"/> passes; the checker computes its own operand types and reports, and never reads this.</remarks>
    public override EmitType Type => Operand.Type is PrimitiveType p && EmitOperators.UnaryResult(Op, p.Kind) is { } result
        ? new PrimitiveType(result)
        : throw new InvalidOperationException($"{Op} of {EmitTypeText.Format(Operand.Type)} is no operator of the tree (EmitOperators)");
}

/// <summary>A binary operator on two primitives that promote to one type (<see cref="EmitOperators.BinaryResult"/>: <c>byte + byte</c> is an <c>int</c>; a shift's count
/// promotes to <c>int</c>), or <c>==</c> and <c>!=</c> of two references of one type; <paramref name="Checked"/> makes integer <c>+</c>, <c>-</c> and <c>*</c> throw on overflow.</summary>
public sealed record Binary(BinaryOp Op, EmitExpr Left, EmitExpr Right, bool Checked) : EmitExpr
{
    /// <inheritdoc/>
    /// <remarks>Defined only on a node <see cref="EmitTreeChecker"/> passes; the checker computes its own operand types and reports, and never reads this.</remarks>
    public override EmitType Type => Op.IsComparison() ? new PrimitiveType(Primitive.Boolean)
        : Left.Type is PrimitiveType l && Right.Type is PrimitiveType r && EmitOperators.BinaryResult(Op, l.Kind, r.Kind) is { } result ? new PrimitiveType(result)
        : throw new InvalidOperationException($"{Op} of {EmitTypeText.Format(Left.Type)} and {EmitTypeText.Format(Right.Type)} is no operator of the tree (EmitOperators)");
}

/// <summary>Which short-circuit operator.</summary>
public enum LogicalOp
{
    /// <summary><c>&amp;&amp;</c>.</summary>
    AndAlso,
    /// <summary><c>||</c>.</summary>
    OrElse,
}

/// <summary>A short-circuit logical operator over two or more <c>bool</c>s, evaluated left to right until one decides: <c>a || b || c</c>. One node holds a whole chain of
/// one operator (<see cref="EmitBuilder.Logical(LogicalOp, EmitExpr, EmitExpr)"/> flattens a chain as it builds it), so a condition of many terms (a condition-name of
/// hundreds of values, ISO §2023:8.8.4.1.4) is a flat list and never a tree as deep as it has terms, which every walk of the tree would recurse through.</summary>
public sealed record Logical(LogicalOp Op, ImmutableArray<EmitExpr> Operands) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new PrimitiveType(Primitive.Boolean);
}

/// <summary><c>c ? a : b</c>; both arms have one type.</summary>
public sealed record Conditional(EmitExpr Condition, EmitExpr WhenTrue, EmitExpr WhenFalse) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => WhenTrue.Type;
}

/// <summary>The length of a one-dimensional array, <c>a.Length</c> (kb/Work PB6912 step 3: the published record's walk over a table's occurrences): the CLI's <c>ldlen</c> and
/// <c>conv.i4</c> (ECMA-335 III.4.12), never a call of <c>Array.Length</c>'s getter.</summary>
public sealed record ArrayLength(EmitExpr Array) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new PrimitiveType(Primitive.Int32);
}

/// <summary><c>a ?? b</c> (kb/Work PB6912 step 3: the published record's <c>__image ?? blank</c>): <paramref name="Left"/>, a value of a reference type, when it is not null, else
/// <paramref name="Right"/>, of the same type or a <see cref="ThrowExpr"/>, evaluated only then. The IL is C#'s: the left once, <c>dup</c>, <c>brtrue</c> past the right.</summary>
public sealed record Coalesce(EmitExpr Left, EmitExpr Right) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Left.Type;
}

/// <summary>A <c>throw</c> as an expression (kb/Work PB6912 step 3: the published record's <c>__bad is null ? __r : throw __bad</c>): it stands only as an arm of a
/// <see cref="Conditional"/> or the right of a <see cref="Coalesce"/> (C# CS8115), where its value type is the other operand's, <paramref name="ValueType"/>; control never
/// leaves it but by the exception.</summary>
public sealed record ThrowExpr(EmitExpr Exception, EmitType ValueType) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => ValueType;
}

/// <summary><c>x is T</c>.</summary>
public sealed record IsType(EmitExpr Operand, EmitType Tested) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new PrimitiveType(Primitive.Boolean);
}

/// <summary><c>x is null</c>, or with <paramref name="Negated"/> <c>x is not null</c> (kb/Work PB6908): a test of a reference for null that binds no operator (a
/// <c>string</c>'s <c>==</c> is its <c>op_Equality</c>), the <c>brfalse</c>/<c>brtrue</c> of the CLI. Rule B9: the operand is of a reference type.</summary>
public sealed record IsNull(EmitExpr Operand, bool Negated) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new PrimitiveType(Primitive.Boolean);
}

/// <summary><c>x as T</c>: the value as <paramref name="Target"/>, or null.</summary>
public sealed record AsType(EmitExpr Operand, EmitType Target) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Target;
}

/// <summary>"Concatenate these strings, in order." The IL printer chooses the <c>string.Concat</c> overload.</summary>
public sealed record StringConcat(ImmutableArray<EmitExpr> Parts) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new PrimitiveType(Primitive.String);
}

/// <summary>A pattern a <see cref="SwitchExpr"/> arm or an <see cref="IsPattern"/> tests its subject against (C# 9 patterns): a constant, a relational bound and the conjunction of
/// two (the forms an occurrence-run table needs), a property pattern (the published record's, kb/Work PB6912), and a type pattern and the disjunction of two (the exception-object
/// selector's, kb/Work PB6909), and a var pattern (an <see cref="IsPattern"/>'s capture of its subject, kb/Work PB7244).</summary>
[EmitNode]
public abstract record EmitPattern : EmitNode;

/// <summary>The subject equals <paramref name="Value"/> (<c>0 =&gt;</c>).</summary>
public sealed record ConstantPattern(Constant Value) : EmitPattern;

/// <summary>The subject compares to <paramref name="Bound"/> by <paramref name="Op"/>, one of <see cref="BinaryOp.Less"/>, <see cref="BinaryOp.LessOrEqual"/>, <see cref="BinaryOp.Greater"/> or <see cref="BinaryOp.GreaterOrEqual"/> (<c>&lt;= 5 =&gt;</c>).</summary>
public sealed record RelationalPattern(BinaryOp Op, Constant Bound) : EmitPattern;

/// <summary>Both patterns hold (<c>&gt;= 3 and &lt;= 5 =&gt;</c>).</summary>
public sealed record AndPattern(EmitPattern Left, EmitPattern Right) : EmitPattern;

/// <summary><c>T</c> (kb/Work PB6909: the exception-object selector's <c>__obj is A or __FACTORY_A</c>): the subject, a reference, is a non-null instance of <paramref name="Tested"/>,
/// a reference type, or of a type derived from it or implementing it; the CLI's <c>isinst</c>. Rule B13.</summary>
public sealed record TypePattern(EmitType Tested) : EmitPattern;

/// <summary>Either pattern holds (<c>A or B</c>), tried left to right. C# binds <c>and</c> tighter than <c>or</c>, so the C# printer parenthesizes one that stands as an operand of an
/// <see cref="AndPattern"/>.</summary>
public sealed record OrPattern(EmitPattern Left, EmitPattern Right) : EmitPattern;

/// <summary><c>{ P: pattern, … }</c> (kb/Work PB6912 step 3: the published record's <c>{ Length: n }</c>): the subject is not null and each property of it, read through its
/// getter, matches its pattern; with no subpattern, <c>{ }</c>, it tests only that the subject is not null. The subject is a reference.</summary>
public sealed record PropertyPattern(ImmutableArray<PropertySubpattern> Subpatterns) : EmitPattern;

/// <summary>One <c>P: pattern</c> of a <see cref="PropertyPattern"/>: a property of the subject's type (an array's <c>Length</c> is <c>System.Array</c>'s) and the pattern its value
/// matches.</summary>
public sealed record PropertySubpattern(PropertyRef Property, EmitPattern Pattern) : EmitNode;

/// <summary><c>var</c> (kb/Work PB7244: the 1985 and 2002 sign holder's store, <c>sender is var __sg0 ? store : default!</c>): the subject, read once, matches always and is
/// assigned to the <see cref="IsPattern"/>'s designation, so the store reads the sender's value and its sign from one read (§1985:VI.6.19.4 GR2). It stands only as the whole
/// pattern of an <see cref="IsPattern"/> that has a designation (rule B16).</summary>
public sealed record VarPattern : EmitPattern;

/// <summary><c>x is pattern d</c> (kb/Work PB6912 step 3: the published record's <c>__r.M is { } __t</c>): whether the subject
/// matches. <paramref name="Designation"/>, when present, is a local the test declares in the enclosing scope (C#'s scope of a pattern variable in a condition, an expression
/// statement or a declaration) and assigns the subject when it matches: it is definitely assigned only where the test is true (an if's then branch, a conditional's true arm).</summary>
public sealed record IsPattern(EmitExpr Operand, EmitPattern Pattern, Local? Designation) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => new PrimitiveType(Primitive.Boolean);
}

/// <summary><c>x?.P</c> (kb/Work PB6912 step 3; no lowering produces it, the carrier's one component list reading <c>CobolVarGroup.ValueComponents</c>): the property read through <paramref name="Getter"/> when the receiver, a reference,
/// is not null, else null. The property is of a reference type: C# lifts a value type's into <c>Nullable&lt;T&gt;</c>, which the node does not state.</summary>
public sealed record NullConditionalGet(EmitExpr Receiver, MethodRef Getter) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Getter.ReturnType;
}

/// <summary>One arm of a <see cref="SwitchExpr"/>: the value when the subject matches the pattern.</summary>
public sealed record SwitchArm(EmitPattern Pattern, EmitExpr Value) : EmitNode;

/// <summary>⛔ A SWITCH EXPRESSION: <c>subject switch { pattern =&gt; value, …, _ =&gt; default }</c>. Arms are tried in order; <paramref name="Default"/> is the discard arm, so the switch is
/// total. Every arm value has the type of <paramref name="Default"/>. A chain of <see cref="Conditional"/> is another IL, so a dispatch the source states as a switch is stated as one here.</summary>
public sealed record SwitchExpr(EmitExpr Subject, ImmutableArray<SwitchArm> Arms, EmitExpr Default) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Default.Type;
}

/// <summary>A lambda of <paramref name="DelegateType"/>. <paramref name="EnvironmentId"/> is the <see cref="DisplayClassDecl"/> it captures through (null: it captures
/// nothing, and <paramref name="IsStatic"/> says whether it may be cached as a static delegate).</summary>
public sealed record Lambda(int? EnvironmentId, ImmutableArray<ParameterDecl> Parameters, Block Body, EmitType DelegateType, bool IsStatic) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => DelegateType;
}

/// <summary>⛔ A METHOD GROUP CONVERTED TO A DELEGATE (kb/Work PB6902, PB6977): <paramref name="Method"/> as a <paramref name="DelegateType"/>. A static method has no
/// <paramref name="Receiver"/> (C# <c>Register</c> passed to an <c>Action</c>; ECMA-335 III.4.21 <c>ldnull; ldftn method; newobj</c> the delegate's constructor); a non-virtual
/// instance method of a module type binds the object <paramref name="Receiver"/> evaluates to (C# <c>__CommitSave</c> passed from the class that declares it: the receiver,
/// then <c>ldftn method; newobj</c>, II.14.6). No lambda stands between: the delegate binds the method itself. The method's parameters and return are its delegate's Invoke
/// signature, by the runtime's metadata (rule B5).</summary>
public sealed record MethodGroup(MethodRef Method, EmitType DelegateType, EmitExpr? Receiver = null) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => DelegateType;
}

/// <summary>
/// ⛔ THE MIGRATION HATCH, expression form (kb/Work PB6838 decision 7): the text an unconverted producer renders as an expression (<see cref="EmitBuilder.Text"/>), recorded as
/// one line operation (<see cref="RecordedOperation"/>), with the type its caller declared for it. The C# printer replays it; the IL printer has no arm for it, and admission
/// (<c>Admission.Decide</c>) guarantees it is never reached. Analyzer WOCA0006 refuses one in a Converted family's members.
/// </summary>
/// <param name="Recording">The operations, in the order they were made.</param>
/// <param name="Site">The emitter member that recorded it, <c>file#member</c>.</param>
/// <param name="DeclaredType">The expression's type, as the caller declared it.</param>
public sealed record UnconvertedExpr(ImmutableArray<RecordedOperation> Recording, string Site, EmitType DeclaredType) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => DeclaredType;
}
