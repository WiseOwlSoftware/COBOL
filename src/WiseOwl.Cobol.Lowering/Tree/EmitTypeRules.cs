// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>What the tree's checkers (<see cref="EmitBodyChecker"/>, <see cref="EmitTreeChecker"/>) ask of a type or a constant alone, with no body's state: what a constant of a type may
/// hold, whether an expression folds to a constant, a params parameter's element, and which primitives are integral or operands of an operator.</summary>
internal static class EmitTypeRules
{
    /// <summary>What is wrong with a constant's value for its declared type, or null. A constant holds a boxed primitive of exactly its primitive type, a string, an
    /// integer as the underlying value of a runtime enum type, or null for a reference. Nothing else is a constant: a struct, a record or an
    /// object of any other type would leave each printer to spell it, a boxed value is a <see cref="Conversion"/> of kind Box, and a value type's null is
    /// <c>default(T)</c>, a <see cref="DefaultValue"/>.</summary>
    public static string? ConstantProblem(Constant n, IReadOnlyDictionary<string, TypeDecl> types)
    {
        var type = n.Type;
        if (type is PrimitiveType { Kind: Primitive.Void }) return "a constant of type void";
        if (n.Value is null)
        {
            bool valueType = type switch
            {
                PrimitiveType p => p.Kind is not (Primitive.String or Primitive.Object),
                ModuleType m => types.TryGetValue(m.QualifiedName, out var decl) && decl.Kind == TypeDeclKind.RecordStruct,
                ByRefType => true,
                _ => false,
            };
            return valueType ? $"a null constant of {EmitTypeText.Format(type)}, a value type (its default is a DefaultValue)" : null;
        }
        bool fits = type switch
        {
            PrimitiveType p => PrimitiveHolds(p.Kind, n.Value),
            RuntimeType => IsEnumUnderlying(n.Value),
            _ => false,
        };
        return fits ? null : $"a constant of type {EmitTypeText.Format(type)} holds a {n.Value.GetType().Name}";
    }

    /// <summary>An integer that can be an enum's underlying value.</summary>
    private static bool IsEnumUnderlying(object value) => value is sbyte or byte or short or ushort or int or uint or long or ulong;

    /// <summary>Whether <paramref name="value"/> is exactly the CLR type of primitive <paramref name="kind"/>; a constant of type object holds no value (null only).</summary>
    private static bool PrimitiveHolds(Primitive kind, object value) => kind switch
    {
        Primitive.Boolean => value is bool,
        Primitive.Char => value is char,
        Primitive.String => value is string,
        Primitive.SByte => value is sbyte,
        Primitive.Byte => value is byte,
        Primitive.Int16 => value is short,
        Primitive.UInt16 => value is ushort,
        Primitive.Int32 => value is int,
        Primitive.UInt32 => value is uint,
        Primitive.Int64 => value is long,
        Primitive.UInt64 => value is ulong,
        Primitive.Int128 => value is Int128,
        Primitive.UInt128 => value is UInt128,
        Primitive.Single => value is float,
        Primitive.Double => value is double,
        Primitive.Decimal => value is decimal,
        _ => false,
    };

    /// <summary>Whether C# evaluates <paramref name="e"/> at compile time (ECMA-334 clause 12.23, constant expressions), as far as the tree can state one: a constant; a
    /// unary, binary, logical or conditional operator over constant operands; a conversion of one to a primitive type other than object; a concatenation of constant strings; and <c>string</c>'s <c>==</c> and
    /// <c>!=</c> over constant strings, which the C# printer prints as the operators.</summary>
    public static bool FoldsToConstant(EmitExpr e) => e switch
    {
        Constant => true,
        Unary u => FoldsToConstant(u.Operand),
        Binary bin => FoldsToConstant(bin.Left) && FoldsToConstant(bin.Right),
        Logical l => l.Operands.All(FoldsToConstant),
        Conditional c => FoldsToConstant(c.Condition) && FoldsToConstant(c.WhenTrue) && FoldsToConstant(c.WhenFalse),
        Conversion { UserMethod: null, To: PrimitiveType { Kind: not Primitive.Object } } c => FoldsToConstant(c.Operand),   // a boxing is no constant
        StringConcat sc => sc.Parts.All(FoldsToConstant),
        Call { Target: MethodRef { Role: MethodRole.Operator, DeclaringType: PrimitiveType { Kind: Primitive.String } }, Receiver: null } call => call.Args.All(FoldsToConstant),
        _ => false,
    };

    /// <summary>The element type of a params parameter: <c>T</c> of <c>T[]</c>, <c>ReadOnlySpan&lt;T&gt;</c> and <c>Span&lt;T&gt;</c>.</summary>
    public static EmitType? ParamsElement(EmitType parameter) => parameter switch
    {
        ArrayType a => a.Element,
        GenericInstance { Definition: RuntimeType { Type: { Namespace: "System", Name: "ReadOnlySpan`1" or "Span`1" } }, Args: [var element] } => element,
        _ => null,
    };

    /// <summary>The integral primitives, <c>char</c> among them.</summary>
    public static bool IsIntegral(Primitive p) =>
        p is Primitive.SByte or Primitive.Byte or Primitive.Int16 or Primitive.UInt16 or Primitive.Int32 or Primitive.UInt32 or Primitive.Int64 or Primitive.UInt64
            or Primitive.Int128 or Primitive.UInt128 or Primitive.Char;

    /// <summary>The primitives an operator node may take (<see cref="EmitOperators"/>): <c>bool</c> and the promotable numerics; not Int128, UInt128 or decimal (their
    /// operators are methods), not string or object.</summary>
    public static bool IsOperand(Primitive p) => p == Primitive.Boolean || EmitOperators.Promoted(p) is not null;

    /// <summary>A runtime enum, by the runtime's metadata: its <c>==</c> and <c>!=</c> compare the underlying integers in C# (ECMA-334 clause 12.12.6, the enumeration comparison
    /// operators) and are <c>ceq</c> of them in the CLI (ECMA-335 III.1.5: an enum is its underlying type on the stack), so the two back ends agree (kb/Work PB6906: the debug
    /// runner's <c>__dbgCause == DebugCause.StartProgram</c>).</summary>
    public static bool IsRuntimeEnum(EmitType type) => type is RuntimeType r && RuntimeInterfaceMembers.IsEnum(r.Type);

    /// <summary>The <c>T</c> of a <c>Nullable&lt;T&gt;</c> value type, or null for any other type.</summary>
    internal static EmitType? NullableValue(EmitType type) =>
        type is GenericInstance { Definition: RuntimeType { Type: { Namespace: "System", Name: "Nullable`1" } }, Args: [var inner] } ? inner : null;
}
