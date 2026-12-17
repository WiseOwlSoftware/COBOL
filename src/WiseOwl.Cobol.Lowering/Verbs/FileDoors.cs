// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE INPUT-OUTPUT STATEMENTS (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): the operands of a file statement that only an unconverted
/// renderer writes (the record-area images of <see cref="RecordAreaImage"/>, the LINAGE and ADVANCING arguments, the RETRY amount, the status locals the hooks declare), taken as
/// typed expressions the statement's nodes hold. It belongs to no family and dies with those renderers at the switchover.
/// </summary>
internal static class FileDoors
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    /// <summary>The builder of the unit being emitted: its tree (a program class, or an object-oriented class half and its methods).</summary>
    public static EmitBuilder Builder(EmitContext ctx) =>
        ctx.Tree?.Builder ?? throw new InvalidOperationException("an input-output statement is emitted where no builder is open");

    /// <summary>The connector key of <paramref name="file"/> (<c>EmitText.FileKeyExpr</c>) as a node: the literal, or the minted-key field of an object's file.</summary>
    public static EmitExpr Key(EmitContext ctx, EmitBuilder b, FileModel file) =>
        file.InstanceKeyField is null || ctx.Tree is not { } tree ? (file.InstanceKeyField is { } field ? b.Text($"this.{field}", Str) : b.Constant(Str, file.CobolName))
            : UseTierEmitter.FileKey(b, file, tree.Self);

    /// <summary>An operand an unconverted renderer wrote as C# text, of the type the runtime member takes.</summary>
    public static EmitExpr Expr(EmitBuilder b, string text, EmitType type) => b.Text(text, type);

    /// <summary>A string operand written as text (a record-area image).</summary>
    public static EmitExpr Image(EmitBuilder b, string text) => b.Text(text, Str);

    /// <summary>An <c>int</c> operand written as text.</summary>
    public static EmitExpr Number(EmitBuilder b, string text) => b.Text(text, Int);

    /// <summary>A <c>long</c> operand written as text.</summary>
    public static EmitExpr Amount(EmitBuilder b, string text) => b.Text(text, Long);

    /// <summary>The statements an unconverted renderer wrote as the one line <paramref name="text"/>, as nodes (or their hatch).</summary>
    public static System.Collections.Immutable.ImmutableArray<EmitStmt> Statements(CodeWriter w, EmitBuilder b, string text) =>
        StatementDoor.Capture(w, b, () => w.Line(text));

    /// <summary>The store of <paramref name="value"/> into a place <see cref="PlaceTree"/> states no write for yet (a level-66 RENAMES alias: <c>PlaceRenderer.Write</c>'s
    /// distribution into the leaves it spans), as the statements its text records.</summary>
    public static System.Collections.Immutable.ImmutableArray<EmitStmt> RefusedStore(CodeWriter w, EmitBuilder b, Place place, EmitExpr value) =>
        Statements(w, b, Roslyn.PlaceRenderer.Write(place, EmitHole.Text(value)));

    /// <summary>The gate of a statement's NOT phrase (<see cref="SequentialIoEmitter.UseHookResult.NotPhraseGate"/>) as a node, or null when no hook can interrupt a success.</summary>
    public static EmitExpr? Gate(EmitBuilder b, SequentialIoEmitter.UseHookResult hook) => hook.NotPhraseGate is { } gate ? b.Text(gate, Flag) : null;

    /// <summary>A condition written as text.</summary>
    public static EmitExpr Condition(EmitBuilder b, string text) => b.Text(text, Flag);

    /// <summary>A value of a run-time enumeration as the constant of <paramref name="target"/>'s parameter <paramref name="parameter"/>.</summary>
    public static EmitExpr EnumArg<T>(EmitBuilder b, MethodTarget target, int parameter, T value) where T : struct, System.Enum =>
        b.Constant(target.Definition.ParameterTypes[parameter], Convert.ToInt32(value, System.Globalization.CultureInfo.InvariantCulture));

    /// <summary>The lock-retention phrase as the runtime's <c>FileRecordLock</c> (<see cref="SequentialIoEmitter.RuntimeRecordLock"/>).</summary>
    public static FileRecordLock Lock(BoundRecordLock l) => l switch
    {
        BoundRecordLock.WithLock => FileRecordLock.WithLock,
        BoundRecordLock.WithNoLock => FileRecordLock.WithNoLock,
        _ => FileRecordLock.None,
    };

    /// <summary>The RETRY phrase's kind as the runtime's <c>FileRetryKind</c> (<see cref="SequentialIoEmitter.RenderRetry"/>).</summary>
    public static FileRetryKind RetryKindOf(RetrySpec? retry) => retry switch
    {
        null => FileRetryKind.None,
        { Kind: RetryKind.Forever } => FileRetryKind.Forever,
        { Kind: RetryKind.Seconds } => FileRetryKind.Seconds,
        _ => FileRetryKind.Times,
    };

    /// <summary>The sharing mode of an OPEN as the runtime's <c>FileSharing</c> (<see cref="SequentialIoEmitter.RuntimeSharing"/>). <see cref="SharingMode.None"/> names no mode to open a file in (kb/Work PB6343).</summary>
    public static FileSharing SharingOf(SharingMode m) => m switch
    {
        SharingMode.AllOther => FileSharing.AllOther,
        SharingMode.NoOther => FileSharing.NoOther,
        SharingMode.ReadOnly => FileSharing.ReadOnly,
        _ => throw new InvalidOperationException($"SharingMode.{m} names no sharing mode to open a file in (kb/Work PB6343)"),
    };

    /// <summary>The tape phrase of an OPEN as the runtime's <c>OpenTapePhrase</c> (<see cref="RuntimeApi.OpenTapePhraseExpr"/>).</summary>
    public static OpenTapePhrase TapeOf(BoundOpenTapePhrase tape) => tape switch
    {
        BoundOpenTapePhrase.NoRewind => OpenTapePhrase.NoRewind,
        BoundOpenTapePhrase.Reversed => OpenTapePhrase.Reversed,
        _ => OpenTapePhrase.None,
    };
}
