// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>The order in which a compilation presents its diagnostics.</summary>
public static class DiagnosticOrder
{
    /// <summary>
    /// The diagnostics of each file in the order of their positions in it, those of one position in the order given.
    /// <para>The phases find faults in an order of their own (the parse, the screens of what it could not read, the binder's passes), and
    /// a reader goes through the file from its top. Positions of two files do not order, so each file keeps the places its diagnostics
    /// have in <paramref name="reported"/>, and a diagnostic with no position keeps its own. At one position the order given says which
    /// diagnostic explains the other (<see cref="DiagnosticBag.AddBeforeEffects"/>).</para>
    /// </summary>
    public static Diagnostic[] BySource(IEnumerable<Diagnostic> reported)
    {
        Diagnostic[] ordered = [.. reported];
        foreach (var file in Enumerable.Range(0, ordered.Length).Where(i => ordered[i].Location is not null)
                     .GroupBy(i => ordered[i].Location!.Value.FileName).ToList())
        {
            int[] places = [.. file];
            Diagnostic[] own = [.. places.Select(i => ordered[i])
                .OrderBy(d => d.Location!.Value.Line).ThenBy(d => d.Location!.Value.Column)];
            for (int k = 0; k < places.Length; k++) ordered[places[k]] = own[k];
        }
        return ordered;
    }
}
