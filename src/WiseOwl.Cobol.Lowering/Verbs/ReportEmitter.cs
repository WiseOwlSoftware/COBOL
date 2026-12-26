// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>What every emitter of the report section builds its nodes with: the unit's tree and builder, and the shorthand of an integer, a local's value and a report's engine.</summary>
internal abstract class ReportEmitter(EmitContext ctx)
{
    protected static readonly PrimitiveType Int = new(Primitive.Int32);
    protected static readonly PrimitiveType Bool = new(Primitive.Boolean);
    protected static readonly PrimitiveType Str = new(Primitive.String);

    protected EmitContext Ctx => ctx;

    protected TreeEmission Tree => ctx.RequiredTree("the REPORT SECTION");

    protected EmitBuilder B => Tree.Builder;

    protected NumNodes K => new(B);

    /// <summary>The engine of <paramref name="r"/> in the program that declares it (depth 0): the compose methods, probes and construction stand there.</summary>
    protected EmitExpr Engine(ReportModel r) => Tree.Places.ReportEngine(r.CsIndex, 0);

    protected EmitExpr I(int value) => B.Constant(Int, value);

    protected EmitExpr Read(Local local) => B.Load(B.LocalAt(local));
}
