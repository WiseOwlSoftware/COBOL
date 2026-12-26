// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>
/// The edition gate of one grammar fragment: the checks of the constructs whose rules that fragment defines. A gate belongs to one
/// <see cref="ConformanceWalk"/>, which owns the order, the cursor and the once-per-statement rule; a gate holds only what its own
/// checks carry from node to node.
/// <para>A construct the grammar identifies is gated here, on its own tokens, never on a bound member assigned from them: every path
/// that leaves the bind early would drop the edition (<c>EditionGateArmDriftTests</c>). A construct only a resolved fact identifies is
/// the bound arm's (<see cref="VersionConformancePass"/>). The windows of names a catalog lists (the intrinsic functions, the
/// exception-names, the picture symbols, the digit limits) are asked where the catalog is read.</para>
/// </summary>
internal closed class ConstructGate(ConformanceWalk walk)
{
    /// <summary>The walk this gate answers.</summary>
    protected ConformanceWalk Walk { get; } = walk;

    /// <summary>The targeted edition.</summary>
    protected EditionInfo Edition { get; } = walk.Edition;

    /// <summary>The walk's sink, whose cursor is at the node being checked.</summary>
    protected IDiagnosticSink Sink { get; } = walk.Sink;

    /// <summary>Put each context this gate checks into <paramref name="map"/>.</summary>
    public abstract void Register(ConstructGateMap map);

    /// <inheritdoc cref="ConformanceWalk.Check"/>
    protected void Check(string constructId, string where) => Walk.Check(constructId, where);
}
