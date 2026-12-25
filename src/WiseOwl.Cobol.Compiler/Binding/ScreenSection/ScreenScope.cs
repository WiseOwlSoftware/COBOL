// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.ScreenSection;

/// <summary>The screen records one source element can name (docs/rearchitecture/DESIGN-screen-facility.md section 3.2): those its
/// SCREEN SECTION declares, and the GLOBAL ones of its containing programs (§2023:13.18.27.4 GR1, GR2). The binder of the section
/// writes it; the lowering reads it. A GLOBAL record is one engine, a member of the program that declares it, so a contained program
/// holds the container's own <see cref="ScreenModel"/> and reaches the engine <see cref="Depth"/> programs out.</summary>
public sealed class ScreenScope
{
    private readonly List<ScreenModel> _declared = [];
    private readonly Dictionary<ScreenModel, int> _inherited = new(ReferenceEqualityComparer.Instance);

    /// <summary>The screen records this element declares, in source order: the ones whose engines it constructs.
    /// <see cref="ScreenModel.Ordinal"/> names each record's generated members.</summary>
    public IReadOnlyList<ScreenModel> Declared => _declared;

    /// <summary>How many containment levels out <paramref name="record"/> is declared: 0 for a record of this element, n for a GLOBAL
    /// record of its n-th containing program.</summary>
    public int Depth(ScreenModel record) => _inherited.TryGetValue(record, out int depth) ? depth : 0;

    /// <summary>A record this element's SCREEN SECTION declares.</summary>
    internal void Declare(ScreenModel record) => _declared.Add(record);

    /// <summary>A GLOBAL record of the containing program <paramref name="depth"/> levels out, which this element can name.</summary>
    internal void Inherit(ScreenModel record, int depth) => _inherited[record] = depth;
}
