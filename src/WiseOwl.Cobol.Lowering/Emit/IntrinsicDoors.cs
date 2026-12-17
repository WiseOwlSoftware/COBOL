// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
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

    /// <summary>A table(ALL) argument list over one element expression (<c>IntrinsicArguments.AllArgs</c>): the enumeration of every occurrence, the element lambda over the index vector,
    /// and an optional lead lambda for the first. <paramref name="type"/> is the element type <c>T</c> as the array <c>T[]</c> it yields; <paramref name="element"/> and
    /// <paramref name="lead"/> are the element nodes over the table's index local.</summary>
    public static EmitExpr TableAllArgs(EmitType element, TableAllPlace all, EmitExpr elementValue, EmitExpr? lead, EmitType result)
    {
        string v = LocalNames.Of(all.Indices.Local);
        return Text(RuntimeApi.TableAllArgs(CsName(element), PlaceRenderer.AllCountLambdas(all), $"{v} => {EmitHole.Text(elementValue)}",
            lead is null ? null : $"{v} => {EmitHole.Text(lead)}"), result);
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
