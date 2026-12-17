// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE INTRINSIC FUNCTIONS (DESIGN-emit-tree.md section 7): the few values the intrinsic renderer reads from producers that are not converted yet (an operand's
/// characters from <see cref="OperandText"/>, a storage image from <see cref="StorageImage"/>, a unit's collation and classification fields, a file connector's key, a table(ALL)
/// argument's enumeration lambdas) enter its nodes here as text typed by what the value is. Each door is one line over its owner's text API and dies with it; the renderer's own
/// members name none of this file's text, so the family is Converted and each door is its owner's to close.
/// </summary>
internal static class IntrinsicDoors
{
    private static readonly PrimitiveType Str = new(Primitive.String);

    /// <summary><paramref name="text"/> as an expression of <paramref name="type"/>.</summary>
    public static EmitExpr Text(string text, EmitType type)
    {
        var b = NumXText.SharedBuilder;
        using (b.Family(EmitFamily.IntrinsicFunctions))
            return b.Text(text, type);
    }

    /// <summary>An operand's characters as a transfer reads them (<see cref="OperandText.AsTransferString"/>): a data item, group or reference-modified slice.</summary>
    public static EmitExpr TransferString(BoundOperand n, NumericRenderer num) => Text(OperandText.AsTransferString(n, num, "intrinsic function argument"), Str);

    /// <summary>An operand's characters as a transfer reads them, under the context the diagnostics name.</summary>
    public static EmitExpr TransferString(BoundOperand n, NumericRenderer num, string context) => Text(OperandText.AsTransferString(n, num, context), Str);

    /// <summary>A reference-modified function result's slice, for a unit with no place tree (<c>RuntimeApi.StrRefMod</c>).</summary>
    public static EmitExpr RefMod(EmitExpr value, RefModSpec rm) => Text(RuntimeApi.StrRefMod(EmitHole.Text(value), rm), Str);

    /// <summary>An operand's characters (<see cref="OperandText.AsString"/>): a figurative, an ALL literal, a numeric function's image, a counter register, a compound expression.</summary>
    public static EmitExpr String(BoundOperand n, NumericRenderer num) => Text(OperandText.AsString(n, num), Str);

    /// <summary>A boolean expression's '0'/'1' image (<see cref="BooleanRenderer.Render"/>).</summary>
    public static EmitExpr Boolean(BoundBoolExpr e, NumericRenderer num) => Text(BooleanRenderer.Render(e, num), Str);

    /// <summary>The raw storage image of a place (<see cref="StorageImage.Of"/>), the characters of its bytes.</summary>
    public static EmitExpr StorageOf(Place p) => Text(StorageImage.Of(p, transfer: true), Str);

    /// <summary>A report counter register's storage image (<see cref="StorageImage.OfCounterRegister"/>).</summary>
    public static EmitExpr StorageOfCounter(BoundComputedOperand c, NumericRenderer num) => Text(StorageImage.OfCounterRegister(c, num), Str);

    /// <summary>A variable-length group's current-extent image (<see cref="PlaceRenderer.VarGroupCurrentImage"/>).</summary>
    public static EmitExpr VarGroupCurrentImage(Place group, string context) => Text(PlaceRenderer.VarGroupCurrentImage(group, context, transfer: true), Str);

    /// <summary>The unit's program collating sequence field (<see cref="ObjectComputerEmit.ProgramCollation"/>, or the national one).</summary>
    public static EmitExpr Collation(bool national) =>
        Text(national ? ObjectComputerEmit.NationalProgramCollation : ObjectComputerEmit.ProgramCollation, RuntimeRefs.Types.CobolCollation);

    /// <summary>The unit's character classification selector (<see cref="ObjectComputerEmit.ClassificationExpr"/>), the <c>LocaleFacts</c> it answers.</summary>
    public static EmitExpr Classification(BoundOperand op) => Text(ObjectComputerEmit.ClassificationExpr(op), RuntimeRefs.Types.LocaleFacts);

    /// <summary>A file connector's key (<see cref="EmitText.FileKeyExpr"/>).</summary>
    public static EmitExpr FileKey(FileModel f) => Text(EmitText.FileKeyExpr(f), Str);

    /// <summary>⛔ A TABLE(ALL) ARGUMENT LIST OVER ONE ELEMENT EXPRESSION (<c>IntrinsicArguments.AllArgs&lt;T&gt;</c>, ISO §2023:15.3 AR13): the ranges of the enumerated levels, outermost
    /// first, each a lambda over the index vector (<c>v =&gt; (long)count</c>, so a nested dynamic-capacity table's capacity reads the outer occurrence's), the element lambda, and an
    /// optional lead lambda for the first. <paramref name="element"/> is <c>T</c>; <paramref name="elementValue"/> and <paramref name="lead"/> build each value over the index vector,
    /// which the place tree reads as the lambda's parameter while it is built (<see cref="PlaceTree.DeclareParameter"/>).</summary>
    public static EmitExpr TableAllArgs(EmitBuilder b, PlaceTree places, EmitType element, TableAllPlace all, Func<EmitExpr> elementValue, Func<EmitExpr>? lead)
    {
        var counts = all.Counts.Select(c => (EmitExpr)OverIndices(b, places, all, Long, () => places.LongOf(places.OccurrenceCount(c)))).ToImmutableArray();
        var range = new GenericInstance(RuntimeRefs.Types.Func_2, [IndexVector, Long]);
        ImmutableArray<EmitExpr> args = [b.ArrayInit(range, counts), OverIndices(b, places, all, element, elementValue)];
        args = args.Add(lead is null ? b.Constant(new GenericInstance(RuntimeRefs.Types.Func_2, [IndexVector, element]), null) : OverIndices(b, places, all, element, lead));
        return b.Call(new MethodInstance(RuntimeRefs.IntrinsicArguments.AllArgs, [element]), null, args);
    }

    /// <summary><paramref name="value"/> as the <paramref name="result"/> a lambda returns: C#'s implicit conversion of a native integer to the <c>Int128</c> an exact element is
    /// (<see cref="NumValue.Widened"/>) or of an <c>int</c> to a <c>long</c>; any other pair is a defect of the element's renderer.</summary>
    private static EmitExpr Returned(EmitBuilder b, EmitExpr value, EmitType result) => value.Type == result ? value
        : EmitTypeText.Is(result, Primitive.Int128) && NumValue.Widened(b, value) is { } wide ? wide
        : EmitTypeText.Is(result, Primitive.Int64) && EmitTypeText.Is(value.Type, Primitive.Int32) ? b.Convert(value, result, ConversionKind.NumericWiden, isImplicit: true)
        : throw new InvalidOperationException($"a table(ALL) element of {EmitTypeText.Format(value.Type)} where the enumeration takes {EmitTypeText.Format(result)}");

    private static readonly EmitType Long = new PrimitiveType(Primitive.Int64);
    private static readonly EmitType IndexVector = new ArrayType(Long);

    /// <summary>The lambda <c>v =&gt; value</c> of <c>Func&lt;long[], T&gt;</c> over <paramref name="all"/>'s index vector <c>v</c>, its parameter declared to the place tree while
    /// <paramref name="value"/> is built. It is no static lambda: an element of a program's table reads the program's fields.</summary>
    private static Lambda OverIndices(EmitBuilder b, PlaceTree places, TableAllPlace all, EmitType result, Func<EmitExpr> value)
    {
        var parameter = b.Stamp(new ParameterDecl(LocalNames.Of(all.Indices.Local), IndexVector, Nullability.Oblivious, null));
        EmitExpr body;
        using (places.DeclareParameter(all.Indices.Local, 0, parameter.Name, IndexVector)) body = Returned(b, value(), result);
        return b.Lambda(null, [parameter], b.Block(b.Return(body)), new GenericInstance(RuntimeRefs.Types.Func_2, [IndexVector, result]), isStatic: false);
    }

    /// <summary>A list of table(ALL) enumerations and written elements in source order (<c>IntrinsicArguments.ArgConcat</c>).</summary>
    public static EmitExpr ArgConcat(EmitType element, IEnumerable<EmitExpr> parts, EmitType result) =>
        Text(RuntimeApi.TableArgConcat(CsName(element), parts.Select(EmitHole.Text)), result);

    /// <summary>The written elements of an argument run as the array they form (<c>new T[] { … }</c>), one part of an <see cref="ArgConcat"/>.</summary>
    public static EmitExpr ArrayOf(EmitType element, IEnumerable<EmitExpr> items, EmitType result) =>
        Text($"new {CsName(element)}[] {{ {string.Join(", ", items.Select(EmitHole.Text))} }}", result);

    /// <summary>A leading positional argument and a table(ALL) tail (<c>IntrinsicArguments.With</c>): <paramref name="method"/> over <paramref name="prefix"/>, the list's first element
    /// and the rest of it as a span, <paramref name="mid"/> between; the list is evaluated once.</summary>
    public static EmitExpr WithLeadTail(EmitExpr list, string variable, string typeName, string method, IEnumerable<EmitExpr> prefix, IEnumerable<EmitExpr> mid, EmitType result) =>
        Text(RuntimeApi.With(EmitHole.Text(list), variable,
            $"{typeName}.{method}({string.Concat(prefix.Select(p => EmitHole.Text(p) + ", "))}{variable}[0], {string.Concat(mid.Select(p => EmitHole.Text(p) + ", "))}{variable}.AsSpan(1))"), result);

    /// <summary>The C# spelling of an element type of the door text (the names the text twin of the argument helpers took: <c>Int128</c>, <c>double</c>, <c>int</c>, <c>string</c>, a runtime type's own name).</summary>
    private static string CsName(EmitType type) => type switch
    {
        PrimitiveType { Kind: Primitive.Int128 } => "Int128",
        PrimitiveType { Kind: Primitive.Int32 } => "int",
        PrimitiveType { Kind: Primitive.Int64 } => "long",
        PrimitiveType { Kind: Primitive.Double } => "double",
        PrimitiveType { Kind: Primitive.String } => "string",
        RuntimeType r => r.Type.Name,
        _ => throw new InvalidOperationException($"no door spelling of {EmitTypeText.Format(type)}"),
    };
}
