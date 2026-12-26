// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>What an item with no VALUE clause holds in its initial state (<see cref="InitialState"/>).</summary>
public enum InitialStateKind
{
    /// <summary>The description has none: no elementary item is stored for it.</summary>
    None,
    /// <summary>The null of its class: an object reference (§2023:13.18.60.4), a data, program or function pointer (§2023:8.4.3.10) or a message tag
    /// (§2023:8.4.3.10.4 GR4; §2023:13.18.63.4 GR4).</summary>
    Null,
    /// <summary>A run of spaces: alphanumeric, edited and national items (the national space is U+0020 under the D-N4 Latin-1 repertoire).</summary>
    Spaces,
    /// <summary>A run of boolean zeros.</summary>
    BooleanZeros,
    /// <summary>The number zero, unscaled, in the item's carrier.</summary>
    Zero,
}

/// <summary>⛔ THE INITIAL STATE OF AN ITEM WITH NO VALUE CLAUSE, AS A FACT (ISO §2023:13.18.63; §2023:11.9.10.4 GR6 leaves it to the implementor with no OPTIONS INITIALIZE
/// clause): <see cref="PicInfo.InitialState"/> decides it once, and the lowering's <c>SeedNodes.DefaultOf</c> is the one builder of its value.</summary>
/// <param name="Kind">What the item holds.</param>
/// <param name="Length">The positions of a run of characters.</param>
/// <param name="Carrier">The storage type the value is held in: whose null it is, and which type the zero is of.</param>
public readonly record struct InitialState(InitialStateKind Kind, int Length, Carrier Carrier)
{
    /// <summary>⛔ THE TYPE-IDENTITY KEY TEXT, frozen as <see cref="Carrier.KeyText"/> is: the key is compared across separately compiled programs
    /// (§2023:14.8.2.2) and spells the state in these words. No back end reads it.</summary>
    public string KeyText => Kind switch
    {
        InitialStateKind.Null => Carrier.Kind is CarrierKind.ObjectReference ? "null" : $"{Carrier.KeyText}.Null",
        InitialStateKind.Spaces => $"new string(' ', {Length})",
        InitialStateKind.BooleanZeros => $"new string('0', {Length})",
        InitialStateKind.Zero => Carrier.Kind switch
        {
            CarrierKind.Single => "0f",
            CarrierKind.Double => "0d",
            CarrierKind.Decimal => "0m",
            CarrierKind.UInt64 => "0UL",
            CarrierKind.Int64 => "0L",
            _ => $"({Carrier.KeyText})0",
        },
        _ => "default",
    };

    public override string ToString() => KeyText;
}
