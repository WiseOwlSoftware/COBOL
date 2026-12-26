// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>Which of ISO §2023:14.2.2 SR10's source elements a unit of the compilation group is (<see cref="SourceElementKind"/>).</summary>
internal static class SourceElementKinds
{
    /// <summary>Classify a bound unit as one of ISO §2023:14.2.2 SR10's source elements. The two unit
    /// facts the classification needs — FUNCTION-ID vs PROGRAM-ID, and the <c>IS PROTOTYPE</c> tail — are already
    /// carried by <see cref="BoundUnit"/>; a method definition is NOT classified here, because a method's
    /// statements bind on its CLASS unit's binder under an entered method scope (<c>BinderContext.SourceElement</c>).
    /// <para>A FUNCTION prototype's procedure division is BOUND by this compiler — the §2023:10.1 general format
    /// admits one and the parser accepts its paragraphs, measured: a prototype carrying <c>EXIT PROGRAM</c>
    /// reaches <c>BindExit</c> (and is refused there by §2023:10.6.2 SR4f) — COBOL2272 — before any placement
    /// rule matters). A PROGRAM prototype classifies the same way, because §2023:11.10.2 Format 2
    /// is writable and <c>ProgramIdParagraphBinder.Bind</c> reads <c>IsPrototype</c> off the shared <c>prototypePhrase</c>.</para></summary>
    internal static SourceElementKind Of(BoundUnit unit) => unit.IsFunction
        ? (unit.IsPrototype ? SourceElementKind.FunctionPrototype : SourceElementKind.FunctionDefinition)
        : (unit.IsPrototype ? SourceElementKind.ProgramPrototype : SourceElementKind.Program);
}
