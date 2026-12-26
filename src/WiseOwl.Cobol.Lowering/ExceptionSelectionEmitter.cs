// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE ONE RENDERER OF THE §2023:14.9.49.4 GR3 PER-TIER MATCH TEST over the raised exception-name <c>__ec</c> and its file
/// key <c>__f</c> (null for a condition with no file). Two selectors use it: the USE Format-3 selector <c>__EcDispatch</c>
/// (<see cref="DeclarativeDispatchEmitter.EmitUseMachinery"/>) and the Format-3 PERFORM's WHEN matcher (<c>ControlFlowEmitter</c>), because
/// §2023:14.9.28.4 GR17 makes the WHEN match the USE rule: "The rules for determining a match are specified in General rules 3a
/// to 3g of the USE statement". Neither writes the tier tests itself: a second copy "mirroring" the first by a comment would
/// disagree on a name the catalog does not resolve. The TIER is the bound operand's
/// (<see cref="BoundExceptionSelector.Tier"/>, decided at bind from the catalog level); this type renders it. The Format-1
/// file-name and open-mode tiers of a USE declarative are the I-O hook's switch (<see cref="UseTierEmitter"/>), which runs
/// only for an I-O condition and so needs no exception-name test; its open-mode switch selects on
/// <see cref="OpenModeTest"/>, the same selection the WHEN open-mode arms test.
/// </summary>
internal static class ExceptionSelectionEmitter
{
    /// <summary>The test that selects <paramref name="s"/> (<c>__EcDispatch</c>; the PERFORM WHEN matcher): GR3 a) a bare file-name selects any EC-I-O condition of that
    /// file; c) and e) a level-3 name selects that name; d) and f) a level-2 name selects every level-3 name under it (the catalog's longest-family-prefix predicate, so the
    /// open EC-USER-* names select correctly); g) EC-ALL selects every condition; c) and d) also require the paired file. Over the hook's <paramref name="ec"/> and
    /// <paramref name="file"/> operands; <paramref name="self"/> is the unit type an object file's key is read through.</summary>
    public static EmitExpr Test(EmitBuilder b, BoundExceptionSelector s, Func<EmitExpr> ec, Func<EmitExpr> file, ModuleType? self)
    {
        var str = new PrimitiveType(Primitive.String);
        return Select(s,
            (left, right) => b.Logical(LogicalOp.AndAlso, left, right),
            () => b.Call(RuntimeRefs.ExceptionCatalog.IsIoName, null, ec()),
            () => UseTierEmitter.Equal(b, file(), UseTierEmitter.FileKey(b, s.File!, self)),
            () => UseTierEmitter.Equal(b, ec(), b.Constant(str, s.Ec!)),
            () => b.Call(RuntimeRefs.ExceptionCatalog.UnderLevel2, null, ec(), b.Constant(str, s.Ec!)),
            () => b.Constant(new PrimitiveType(Primitive.Boolean), true));
    }

    /// <summary>The ONE tier rule both forms render: which of the GR3 tests a tier conjoins, in which order. A switch over the
    /// <see cref="ExceptionSelectionTier"/> enum, a partial function on purpose: GR3 b)'s <see cref="ExceptionSelectionTier.OpenMode"/> has no
    /// exception-name test (it is <see cref="OpenModeTest"/>, an I-O hook switch), and an enum's unnamed values no switch can exclude.</summary>
    internal static T Select<T>(BoundExceptionSelector s, Func<T, T, T> and, Func<T> isIoName, Func<T> ofFile, Func<T> isName, Func<T> underLevel2, Func<T> always) => s.Tier switch
    {
        ExceptionSelectionTier.FileName => and(isIoName(), ofFile()),
        ExceptionSelectionTier.FileLevel3 => and(ofFile(), isName()),
        ExceptionSelectionTier.FileLevel2 => and(ofFile(), underLevel2()),
        ExceptionSelectionTier.Level3 => isName(),
        ExceptionSelectionTier.Level2 => underLevel2(),
        ExceptionSelectionTier.EcAll => always(),
        _ => throw new InvalidOperationException($"a {s.Tier} selector has no exception-name test (§2023:14.9.49.4 GR3)"),
    };

    /// <summary>The set of open modes <see cref="OpenModeTest"/> takes, as the bit mask <c>CobolFile.UseModeOf</c> reads.</summary>
    public static int DeclaredModes(IEnumerable<FileOpenMode> modes) => modes.Aggregate(0, (mask, mode) => mask | 1 << (int)mode);

    /// <summary>The test of a WHEN phrase's GR3 b) open-mode tier for <paramref name="mode"/>, among the PERFORM's open-mode phrases
    /// <paramref name="declaredModes"/>: an EC-I-O condition of a file whose selected mode is that mode. The ONE open mode the tier selects on for the file key is the mode the file
    /// IS open in when one is declared for it, else the mode the executing OPEN or CLOSE is scoped to (<c>CobolFile.UseModeOf</c>, <c>OpenModeMachine.UseModeView</c>). A file is in a
    /// mode's scope when it is "open in the input mode or in the process of being opened in the input mode" (§2023:14.9.49.4 GR6, b) to e) alike), so an OPEN refused '41' on a file open
    /// in another mode meets two modes; where both are declared the text names no order and the open mode's runs, as GnuCOBOL's does (docs/conformance/3/D-USE-OPEN-MODE-BOTH.md). Both
    /// selectors of the tier use this one selection, the USE Format-1 switch (<see cref="UseTierEmitter"/>) and a Format-3 PERFORM's WHEN EXCEPTION INPUT | OUTPUT | I-O | EXTEND arms,
    /// because §2023:14.9.28.4 GR17 makes the WHEN match the USE rule (a WHEN arm that tested the attempted OR the opened mode would run the first-written phrase). The file key is
    /// null for a non-I-O condition or a file-less EC-I-O RAISE.</summary>
    public static EmitExpr OpenModeTest(EmitBuilder b, FileOpenMode mode, int declaredModes, Func<EmitExpr> ec, Func<EmitExpr> file)
    {
        var @int = new PrimitiveType(Primitive.Int32);
        return b.Logical(LogicalOp.AndAlso, b.Call(RuntimeRefs.ExceptionCatalog.IsIoName, null, ec()), b.IsNull(file(), negated: true),
            b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.CobolFile.UseModeOf, null, file(), b.Constant(@int, declaredModes)), b.Constant(@int, (int)mode)));
    }

    /// <summary>The generated-source banner of a tier in <c>__EcDispatch</c>.</summary>
    public static string Banner(ExceptionSelectionTier tier) => tier switch
    {
        ExceptionSelectionTier.FileLevel3 => "// GR3c — file-scoped level-3 entries",
        ExceptionSelectionTier.FileLevel2 => "// GR3d — file-scoped level-2 entries",
        ExceptionSelectionTier.Level3 => "// GR3e — level-3 entries",
        ExceptionSelectionTier.Level2 => "// GR3f — level-2 entries",
        ExceptionSelectionTier.EcAll => "// GR3g — the level-1 EC-ALL entry",
        _ => throw new InvalidOperationException($"a USE Format-3 entry has no {tier} tier (§2023:14.9.49.2)"),
    };
}
