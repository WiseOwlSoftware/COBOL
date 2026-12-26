// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Screens;

/// <summary>One screen description entry.</summary>
public sealed class ScreenItemModel
{
    /// <summary>The record.</summary>
    public required ScreenModel Record { get; init; }

    /// <summary>The place in <see cref="ScreenModel.Items"/>.</summary>
    public required int Index { get; init; }

    /// <summary>The screen-name, or null for FILLER.</summary>
    public string? Name { get; init; }

    /// <summary>What the runtime's layout says of the entry.</summary>
    public required ScreenFieldSpec Spec { get; init; }

    /// <summary>The transfer into the item, for an output item; null for an item without a source, whose initial value is the fill of
    /// its category (§2023:14.9.1.4 GR13).</summary>
    public ScreenLoad? Load { get; internal set; }

    /// <summary>The transfer out of the item, for an input item.</summary>
    public ScreenStore? Store { get; internal set; }

    /// <summary>The temporaries that hold the occurrence numbers of the item's dimensions, outermost first, which subscript the operands
    /// of <see cref="Load"/> and <see cref="Store"/>; empty for an item in no table.</summary>
    public IReadOnlyList<Place> Occurrences { get; internal set; } = [];
}
