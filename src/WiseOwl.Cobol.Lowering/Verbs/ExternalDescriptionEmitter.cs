// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// What a source element states of the external items it describes (ISO §2023:14.8.4; §2023:13.18.22.4 GR6): the registration of a program class or of a class half, and the call
/// by which a method's activation runs its half's.
/// </summary>
internal static class ExternalDescriptionEmitter
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Void = new(Primitive.Void);

    /// <summary>True when this unit must emit a <c>DescribeExternals()</c> activation-entry registration
    /// (ISO §2023:14.8.4): the unit describes any external record or external file connector. Never whether checking is
    /// enabled in the compilation group: §2023:13.18.22.4 GR6 binds every source element of the run unit that describes the record, and the element
    /// that checks, compiled apart, compares its description with this one. The activation boundary registers once per run unit where nothing is
    /// checked, so an element that enables no checking pays for one registration.</summary>
    public static bool WantsExternalDescribes(DataBindResult data) =>
        data.Linkage.ExternalBackings.Count > 0 || data.Files.Declared.Any(f => f.IsExternal);

    /// <summary>The <c>DescribeExternals()</c> ABI method as a member node: one <c>ExternalTable.Describe</c> per external
    /// record (§2023:14.8.4.3 / §2023:13.18.22.4 GR6 facts: byte count, record-name VALUE clause spec, strong TYPE name,
    /// CONSTANT RECORD presence) and per external file connector (§2023:14.8.4.2 file-referencing control-item
    /// identities + the §2023:12.4.5.3 GR1 a-m entry fingerprint), each carrying the unit's before-Environment-
    /// division mask (§2023:14.8.4.1). It is an <see cref="ICobolProgram"/> member, not a private callee-body step:
    /// the §2023:14.9.4.4 GR3e check is part of the activation attempt and precedes GR3g's transfer of control, so
    /// the boundary (<c>ProgramTable.CallProgram</c>) calls it before <c>Call</c>, which is what makes
    /// "escaped from <c>Call</c>" an exact test for GR3i's "the program was successfully called".
    /// The main-program entry (<c>Activate</c>) calls it itself. A complete-record REDEFINES
    /// contributes nothing (GR6's explicit exemption: the descriptor is built from the base record only).
    /// The file connector's §2023:12.4.5.3 GR1 identity is the bound <see cref="FileModel.SelectFingerprint"/> and, for item c),
    /// whose agreement is not an equality, the written <see cref="FileModel.RecordDelimiter"/>.</summary>
    /// <param name="b">The builder of the type's members.</param>
    /// <param name="data">The describing element's data.</param>
    /// <param name="unitPath">The describer's run-unit identity (the program's path, or the class half's
    /// <see cref="OoClassSymbol.HalfKey"/>, both rooted at the externalized name).</param>
    /// <param name="classHalf">False for the program ABI's <c>public void DescribeExternals()</c>, whose mask is the unit's own
    /// (<see cref="UnitChecking.ExternalCheckMask"/>); true for a class half's <c>private static void __DescribeExternals(int __self)</c>, which each method's
    /// prologue passes to <c>ExternalTable.DescribeAtMethodActivation</c> with the method's own mask as <c>__self</c>.</param>
    public static MethodDecl ExternalDescribes(EmitBuilder b, DataBindResult data, string unitPath, bool classHalf)
    {
        using var family = b.Family(EmitFamily.ExternalAndGlobalData);
        var int32 = new PrimitiveType(Primitive.Int32);
        var flag = new PrimitiveType(Primitive.Boolean);
        var nullableInt = new GenericInstance(RuntimeRefs.Types.Nullable_1, [int32]);
        EmitExpr Mask() => classHalf ? b.Load(b.ParamAt(0, "__self", int32)) : b.Constant(int32, data.UnitChecking.ExternalCheckMask);
        EmitExpr Text(string? value) => b.Constant(Str, value);
        EmitStmt Describe(string name, EmitExpr descriptor, string note) => b.Commented(b.Do(b.Call(RuntimeRefs.ExternalTable.Describe, RunUnitNodes.External(b), Text(unitPath), Text(name),
            b.Convert(descriptor, RuntimeRefs.Types.ExternalDescriptor, ConversionKind.Reference), Mask())), note);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var ext in ExternalRecordDescription.DescribedBy(data))
        {
            // §2023:13.18.22.4 GR6: the one description of the record, the one the compile-time agreement compares too, each record of
            // an external file under its own name (GR5); its VALUE identity is the RECORD NAME's own VALUE clause
            // specification, not the subordinate items' clauses.
            var d = ext.Descriptor;
            EmitExpr byteCount = d.ByteCount is { } bc ? b.New(RuntimeRefs.Nullable_1.New.On(int32), b.Constant(int32, bc)) : b.Constant(nullableInt, null);
            body.Add(Describe(ext.Name, b.New(RuntimeRefs.ExternalRecordDescriptor.New, byteCount, Text(d.ValueImage), Text(d.StrongTypeKey), b.Constant(flag, d.ConstantRecord)),
                "§2023:14.8.4.3 / §2023:13.18.22.4 GR6"));
        }
        foreach (var f in data.Files.Declared.Where(f => f.IsExternal))
        {
            // §2023:14.8.4.2: each reference is the item's identity key, compared at run time for equality only; a present item
            // that is not external is marked in the descriptor's own NonExternalItem field, never by a token a reader would have to
            // find in the text, since an AS literal-1 record name inside a key may hold any character.
            string? status = FileEntryIdentity.FileStatusRef(f), relativeKey = FileEntryIdentity.RelativeKeyRef(f);
            bool nonExternal = status == ExternalFileDescriptor.NotExternal || relativeKey == ExternalFileDescriptor.NotExternal
                || (f.Linage?.Operands.Any(op => op.DataName is not null && op.Item?.ExternalItemIdentity(op.Occurrence) is null) ?? false);
            // Each LINAGE operand's token is written with its length before it, so the joined text is injective whatever a key holds.
            string? linage = f.Linage is null ? null
                : string.Concat(f.Linage.Operands.Select(op => op.DataName is null
                    ? $"={op.Literal}"
                    : op.Item?.ExternalItemIdentity(op.Occurrence)?.Key ?? ExternalFileDescriptor.NotExternal).Select(tok => $"{tok.Length}:{tok};"));
            string fingerprint = f.SelectFingerprint
                ?? throw new InvalidOperationException($"ExternalDescriptionEmitter: the EXTERNAL file '{f.ExternalName}' has no bound entry identity (BackendAnswers writes one for every EXTERNAL file)");
            body.Add(Describe(f.ExternalName!, b.New(RuntimeRefs.ExternalFileDescriptor.New, Text(status),
                    Text(relativeKey), Text(linage), Text(fingerprint), Text(f.RecordDelimiter), b.Constant(flag, nonExternal)),
                "§2023:14.8.4.2 / §2023:14.8.4.4 / §2023:12.4.5.3 GR1"));
        }
        return classHalf
            ? b.Stamp(new MethodDecl("__DescribeExternals", [b.Stamp(new ParameterDecl("__self", int32, Nullability.Oblivious, null))], new PrimitiveType(Primitive.Void),
                Nullability.Oblivious, IsStatic: true, Visibility.Private, b.Block(body.ToImmutable()), []))
            : b.Stamp(new MethodDecl("DescribeExternals", [], new PrimitiveType(Primitive.Void), Nullability.Oblivious, IsStatic: false, Visibility.Public,
                b.Block(body.ToImmutable()), []));
    }

    /// <summary>The method activation's §2023:14.8.4 external-item check (§2023:14.9.23.4 GR7d): the containing
    /// half's registrations (<c>__DescribeExternals</c>, emitted by <see cref="ClassUnitEmitter.EmitTypeHalf"/> under the same
    /// <see cref="WantsExternalDescribes"/> test) run by the activation boundary with this method's §2023:14.8.4.1 mask. Null
    /// when the half has no external items. The call is a node built with
    /// <paramref name="b"/>; the half (<see cref="EmitContext.UnitType"/>) declares <c>__DescribeExternals</c>.</summary>
    public static Call? MethodExternalCheck(EmitContext ctx, EmitBuilder b, OoMethodSymbol m)
    {
        if (!WantsExternalDescribes(ctx.Data)) return null;
        var half = new ModuleType(ctx.UnitType
            ?? throw new InvalidOperationException($"ExternalDescriptionEmitter: the method '{m.SourceName}' is emitted where no class half is open"));
        var describe = RuntimeRefs.ExternalTable.DescribeAtMethodActivation;
        return b.Call(describe, RunUnitNodes.External(b), b.Constant(Str, ctx.Element.HalfDescriber
                ?? throw new InvalidOperationException($"ExternalDescriptionEmitter: the method '{m.SourceName}' is emitted where no class half names its describer")),
            b.MethodGroup(new MethodRef(half, "__DescribeExternals", [Int], Void, isStatic: true, genericArity: 0), describe.ParameterTypes[1]),
            b.Constant(Int, m.Checking.ExternalCheckMask));
    }
}
