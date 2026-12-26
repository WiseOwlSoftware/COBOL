// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// THE OPERANDS EVERY INPUT-OUTPUT STATEMENT HANDS THE RUNTIME, written once for the OPEN, CLOSE, READ, WRITE, REWRITE, DELETE, START, SORT and MERGE emitters: the file connector's key,
/// and the phrase values (open mode, access mode, SHARING, LOCK MODE, the lock-retention bracket, the RETRY kind, the tape phrase), each the constant of the entry's own parameter
/// type. The bound tree carries the runtime's own enumerations, so no phrase is mapped on the way.
/// </summary>
internal static class FileOperands
{
    private static readonly PrimitiveType Str = new(Primitive.String);

    /// <summary>The connector key of <paramref name="file"/> as a node: the qualified-name literal, or the minted-key field of an object's file (<see cref="UseTierEmitter.FileKey"/>).</summary>
    public static EmitExpr Key(EmitContext ctx, EmitBuilder b, FileModel file) =>
        !file.ConnectorKey.IsPerObject ? b.Constant(Str, file.ConnectorKey.Text) : UseTierEmitter.FileKey(b, file, ctx.RequiredTree("an object's file key").Self);

    /// <summary>A value of a run-time enumeration as the constant of <paramref name="target"/>'s parameter <paramref name="parameter"/>.</summary>
    public static EmitExpr EnumArg<T>(EmitBuilder b, MethodTarget target, int parameter, T value) where T : struct, Enum =>
        b.Constant(target.Definition.ParameterTypes[parameter], Convert.ToInt32(value, System.Globalization.CultureInfo.InvariantCulture));
}
