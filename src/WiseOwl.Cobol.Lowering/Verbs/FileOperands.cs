// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// THE OPERANDS EVERY INPUT-OUTPUT STATEMENT HANDS THE RUNTIME, written once for the OPEN, CLOSE, READ, WRITE, REWRITE, DELETE, START, SORT and MERGE emitters: the file connector's key,
/// and the bound phrases (SHARING, the lock-retention bracket, the RETRY kind, the tape phrase) mapped to the runtime enumeration each entry takes, stated as the constant of the
/// entry's own parameter type.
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

    /// <summary>⛔ THE ONE MAPPING of a bound open mode to the runtime's <c>FileOpenMode</c>: the plain, sharing and tape-phrase OPEN entries, the OPEN scope's constant and the SORT
    /// and MERGE implicit opens share it, so a new mode cannot reach one caller and miss another.</summary>
    public static FileOpenMode OpenMode(BoundOpenMode mode) => mode switch
    {
        BoundOpenMode.Output => FileOpenMode.Output,
        BoundOpenMode.Extend => FileOpenMode.Extend,
        BoundOpenMode.IO => FileOpenMode.IO,
        _ => FileOpenMode.Input,
    };

    /// <summary>⛔ THE ONE MAPPING of a bound SHARING mode to the runtime's <c>FileSharing</c>: the OPEN statement's phrase, the file-control registration (once it has
    /// rendered <see cref="SharingMode.None"/> itself as the undetermined implementor default) and the SORT and MERGE implicit opens, which render "as if an OPEN statement with
    /// the … SHARING WITH READ ONLY / NO OTHER phrase" (§2023:14.9.40.4 GR12a and GR15 a), §2023:14.9.24.4 GR7a and GR12 a)), so a new <see cref="SharingMode"/> member has one
    /// place to be mapped. <see cref="SharingMode.None"/> names no mode to open a file in, so it reaches this switch only through a caller's bug, which fails loudly here instead of
    /// opening the file ALL OTHER (kb/Work PB6343).</summary>
    public static FileSharing Sharing(SharingMode m) => m switch
    {
        SharingMode.AllOther => FileSharing.AllOther,
        SharingMode.NoOther => FileSharing.NoOther,
        SharingMode.ReadOnly => FileSharing.ReadOnly,
        _ => throw new InvalidOperationException($"SharingMode.{m} names no sharing mode to open a file in (kb/Work PB6343)"),
    };

    /// <summary>A bound lock-RETENTION phrase (§2023:14.9.30.2 bracket 2) as the runtime's <c>FileRecordLock</c>. IGNORING LOCK is not here: it is bracket 1 and travels as its own
    /// bool argument, because §2023:5.2.6.1 lets a READ select from both brackets at once.</summary>
    public static FileRecordLock Lock(BoundRecordLock l) => l switch
    {
        BoundRecordLock.WithLock => FileRecordLock.WithLock,
        BoundRecordLock.WithNoLock => FileRecordLock.WithNoLock,
        _ => FileRecordLock.None,
    };

    /// <summary>The tape phrase of an OPEN as the runtime's <c>OpenTapePhrase</c>.</summary>
    public static OpenTapePhrase Tape(BoundOpenTapePhrase tape) => tape switch
    {
        BoundOpenTapePhrase.NoRewind => OpenTapePhrase.NoRewind,
        BoundOpenTapePhrase.Reversed => OpenTapePhrase.Reversed,
        _ => OpenTapePhrase.None,
    };
}
