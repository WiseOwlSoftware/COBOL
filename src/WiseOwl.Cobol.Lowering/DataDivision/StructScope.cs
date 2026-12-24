// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// ⛔ THE VOCABULARY OF THE MEMBERS A RECORD STRUCT DECLARES (kb/Work PB7251): the one builder, the struct's type, its fields, its <c>this</c>, its parameters and the shapes every codec method
/// shares (a loop over a table's occurrences, a call of a nested struct's member, an array converted by a lambda), so <see cref="GroupImageCodec"/> and <see cref="BitImageCodec"/> state what a member
/// holds and no more. A scope is made inside the family scope its caller opened (<c>EmitBuilder.Family</c>), which stamps every node.
/// </summary>
internal sealed class StructScope(EmitContext ctx, EmitBuilder b, DataItem group)
{
    private static readonly PrimitiveType Str = SeedNodes.StringType;
    private static readonly PrimitiveType Int = SeedNodes.IntType;
    private static readonly PrimitiveType Void = new(Primitive.Void);

    /// <summary>The unit's emit context (the profile a numeric leaf is encoded through is a field of the unit's class).</summary>
    public EmitContext Ctx => ctx;

    /// <summary>The builder every node of the struct's members is made with.</summary>
    public EmitBuilder B => b;

    /// <summary>The group the struct is of.</summary>
    public DataItem Group => group;

    /// <summary>The struct's type: a private record struct named by its simple name (<see cref="ModuleTypeKeys"/>).</summary>
    public ModuleType Self { get; } = new(group.StructName);

    // ── places and values ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>this</c>, read: the receiver of the struct's own members and the instance of its fields.</summary>
    public EmitExpr This => b.Load(b.ThisAt(Self));

    /// <summary>An int constant.</summary>
    public Constant I(int value) => b.Constant(Int, value);

    /// <summary>A string constant.</summary>
    public Constant S(string value) => b.Constant(Str, value);

    /// <summary>The type a field is declared with: an object reference's annotation stands on the declaration, so a reference to the field is of its class (rule D10).</summary>
    public static EmitType Declared(EmitType type) => type is NullableType { Inner: var reference } ? reference : type;

    /// <summary>The element type of the table field <paramref name="f"/>: its fixed array's element, or its dynamic-capacity table's type argument.</summary>
    public static EmitType ElementTypeOf(PhysicalModel.Physical f) => Declared(f.Type) switch
    {
        ArrayType a => a.Element,
        GenericInstance { Args: [var element] } => element,
        var other => throw new InvalidOperationException($"the table field '{f.Name}' is of {other}, no table"),
    };

    /// <summary>The place of the physical field <paramref name="f"/> of this struct.</summary>
    public FieldPlace Place(PhysicalModel.Physical f) => b.FieldAt(This, new FieldRef(Self, f.Name, Declared(f.Type), false));

    /// <summary>The place of the field named <paramref name="name"/> of type <paramref name="type"/> (a bit filler's, always a string).</summary>
    public FieldPlace Place(string name, EmitType type) => b.FieldAt(This, new FieldRef(Self, name, Declared(type), false));

    /// <summary>The place of the field a data item is stored in (its declared field type).</summary>
    public FieldPlace Place(DataItem item) => Place(item.ClrName, item.FieldTreeType());

    /// <summary>A string field of this struct: a stored implicit filler.</summary>
    public FieldPlace StringPlace(string name) => Place(name, Str);

    /// <summary>The place of the area of a REDEFINES class this struct holds, the field named <paramref name="name"/>.</summary>
    public FieldPlace AreaPlace(string name) => Place(name, RuntimeRefs.Types.CharacterArea);

    /// <summary>The value of <paramref name="place"/>: a REDEFINES class's area as its image, which a member that does not change the struct reads without keeping it.</summary>
    public EmitExpr Read(EmitPlace place) =>
        IsArea(place) ? b.Call(RuntimeRefs.CharacterArea.ToImage, b.AddressOf(place, EmitRefKind.In)) : b.Load(place);

    private static bool IsArea(EmitPlace place) => place.Type.Equals(RuntimeRefs.Types.CharacterArea);

    /// <summary>The first parameter of the method being built: a string, <c>__s</c> or <c>__b</c>.</summary>
    public ParamPlace Parameter(int index, string name, EmitType type) => b.ParamAt(index, name, type);

    /// <summary>The string concatenation of <paramref name="parts"/>: the empty string for none, the part itself for one.</summary>
    public EmitExpr Concat(IReadOnlyList<EmitExpr> parts) => SeedNodes.Concat(b, parts);

    /// <summary><c>s.Substring(start, length)</c>.</summary>
    public EmitExpr Substring(EmitExpr s, EmitExpr start, EmitExpr length) => b.Call(RuntimeRefs.String.Substring_Int32_Int32, s, start, length);

    /// <summary><c>left + right</c>.</summary>
    public EmitExpr Add(EmitExpr left, EmitExpr right) => b.Binary(BinaryOp.Add, left, right);

    /// <summary><c>left * right</c>.</summary>
    public EmitExpr Times(EmitExpr left, EmitExpr right) => b.Binary(BinaryOp.Multiply, left, right);

    /// <summary><c>place = value;</c>: a REDEFINES class's area takes the image <paramref name="value"/> as a new area.</summary>
    public EmitStmt Assign(EmitPlace place, EmitExpr value) => b.Do(b.Store(place, IsArea(place) ? SeedNodes.Area(b, value) : value));

    // ── calls of a struct's members ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>The type of the nested record struct of <paramref name="member"/> (a group item).</summary>
    public static ModuleType StructOf(DataItem member) => new(member.StructName);

    /// <summary>A call of the instance method <paramref name="method"/> of the struct a place holds: the receiver is the place's address.</summary>
    public EmitExpr CallOn(MethodRef method, EmitPlace receiver, params ImmutableArray<EmitExpr> arguments) => b.Call(method, b.AddressOf(receiver), arguments);

    // ── loops ────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>for (int __i = 0; __i &lt; count; __i++) body</c>: a loop over the occurrences of a fixed table, <paramref name="body"/> given the loop variable.</summary>
    public EmitStmt ForEach(int count, Func<Local, IEnumerable<EmitStmt>> body) => ForEach(I(count), body);

    /// <summary>The loop of <see cref="ForEach(int, Func{Local, IEnumerable{EmitStmt}})"/> over a bound that is an expression.</summary>
    public EmitStmt ForEach(EmitExpr bound, Func<Local, IEnumerable<EmitStmt>> body)
    {
        var i = b.NewLocal("__i", Int);
        return b.For([b.LocalDecl(i, I(0))], b.Binary(BinaryOp.Less, b.Load(b.LocalAt(i)), bound),
            b.Store(b.LocalAt(i), Add(b.Load(b.LocalAt(i)), I(1))), b.Block([.. body(i)]));
    }

    /// <summary>The value of the loop variable <paramref name="i"/>.</summary>
    public EmitExpr Load(Local i) => b.Load(b.LocalAt(i));

    /// <summary><c>offset + i * stride</c>: where occurrence <c>i</c> of a table starts.</summary>
    public EmitExpr At(int offset, Local i, int stride) => Add(I(offset), Times(Load(i), I(stride)));

    // ── lambdas over an array's elements ─────────────────────────────────────────────────────────────────────────────

    /// <summary><c>Array.ConvertAll(array, __e =&gt; body)</c>: an array of <paramref name="element"/> converted to an array of <paramref name="result"/>, the lambda given the element read.
    /// It captures nothing, so it is static.</summary>
    public EmitExpr ConvertAll(EmitExpr array, EmitType element, EmitType result, Func<EmitExpr, EmitExpr> body)
    {
        var parameter = ElementParam("__e", element);
        var lambda = b.Lambda(null, [parameter], b.Block(b.Return(body(b.Load(b.ParamAt(0, "__e", Declared(element)))))),
            new GenericInstance(RuntimeRefs.Types.Converter_2, [element, result]), isStatic: true);
        return b.Call(new MethodInstance(RuntimeRefs.Array.ConvertAll, [element, result]), null, array, lambda);
    }

    // ── members ──────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A public readonly instance method that returns <paramref name="value"/>: <c>public readonly string AsImage() =&gt; value;</c>.</summary>
    public MethodDecl Returning(string name, EmitType returns, EmitExpr value, ImmutableArray<ParameterDecl> parameters = default) =>
        b.Stamp(new MethodDecl(name, parameters.IsDefault ? [] : parameters, returns, Nullability.Oblivious, false, Visibility.Public, b.Block(b.Return(value)), []) { IsReadOnly = true });

    /// <summary>A public instance method of no value that changes the struct: <c>public void FromImage(string __s) { … }</c>.</summary>
    public MethodDecl Mutating(string name, ImmutableArray<ParameterDecl> parameters, IEnumerable<EmitStmt> body) =>
        b.Stamp(new MethodDecl(name, parameters, Void, Nullability.Oblivious, false, Visibility.Public, b.Block([.. body]), []));

    /// <summary>A parameter of type <paramref name="type"/>.</summary>
    public ParameterDecl Param(string name, EmitType type) => b.Stamp(new ParameterDecl(name, type, Nullability.Oblivious, null));

    /// <summary>The parameter of a lambda over a table's element: an object reference held as possibly null is a nullable annotation on the parameter, never on its type (rule D10); every other element is
    /// its own type.</summary>
    public ParameterDecl ElementParam(string name, EmitType element) =>
        b.Stamp(new ParameterDecl(name, Declared(element), element is NullableType ? Nullability.Nullable : Nullability.Oblivious, null));
}
