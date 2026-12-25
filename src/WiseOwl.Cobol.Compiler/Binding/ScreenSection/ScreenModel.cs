// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.ScreenSection;

/// <summary>One screen record: a level-1 screen description entry and its subordinates (§2023:13.17). It is a description, not storage
/// (docs/rearchitecture/DESIGN-screen-facility.md section 3): the only data it owns are the compiler temporaries of its transfers.</summary>
public sealed class ScreenModel
{
    /// <summary>The record's screen-name, or null for FILLER.</summary>
    public string? Name { get; init; }

    /// <summary>The record's number in its source element, which names its generated members.</summary>
    public required int Ordinal { get; init; }

    /// <summary>GLOBAL (§2023:13.18.27).</summary>
    public bool IsGlobal { get; init; }

    /// <summary>Every entry of the record in declaration order, groups included; an entry's place here is its item number in the
    /// runtime's layout.</summary>
    public List<ScreenItemModel> Items { get; } = [];

    /// <summary>The identifier operands of LINE, COLUMN and the color clauses, by the index that <see cref="ScreenOperand.Operand"/>
    /// holds. Each is an unsigned integer item, read when the engine asks.</summary>
    public List<BoundOperand> Operands { get; } = [];
}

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

/// <summary>The transfer into a screen item: the statements of the MOVE rules (§2023:14.9.1.4 GR13, §2023:14.9.11.4 GR13), run in order,
/// and the item whose characters are then the device form (row I4).</summary>
/// <param name="Steps">The MOVE into the conceptual item and, for a numeric or numeric-edited item, the MOVE to the device item.</param>
/// <param name="DeviceForm">The item that holds the device form afterwards.</param>
public sealed record ScreenLoad(IReadOnlyList<BoundStatement> Steps, Place DeviceForm)
{
    /// <summary>For a numeric-edited item, the item that holds the numeric form of the value after <see cref="Steps"/>: the
    /// characters that stand for a field the operator did not change (row I4), since the edited characters of
    /// <see cref="DeviceForm"/> need not be an argument of NUMVAL-C. Null for every other item.</summary>
    public Place? NumericForm { get; init; }
}

/// <summary>The transfer out of a screen item (§2023:14.9.1.4 GR22).</summary>
/// <param name="Text">The temporary that receives the field's characters.</param>
/// <param name="Steps">COMPUTE of NUMVAL or NUMVAL-C, or the MOVE, over <paramref name="Text"/>.</param>
public sealed record ScreenStore(Place Text, IReadOnlyList<BoundStatement> Steps)
{
    /// <summary>The transfer as a statement with EC-SIZE-TRUNCATION checking runs it, for the COMPUTE of a numeric or numeric-edited
    /// item; null for a MOVE, which has no size error condition.</summary>
    public ScreenSizeChecked? Checked { get; init; }
}

/// <summary>The COMPUTE of a transfer under EC-SIZE-TRUNCATION checking (§2023:14.7.5): a value the receiving item cannot hold
/// leaves that item unchanged and is recorded, and the ACCEPT raises the condition when its transfers are done.</summary>
/// <param name="Steps">The statements of <see cref="ScreenStore.Steps"/> with the size error of the COMPUTE taken by its own ON SIZE
/// ERROR phrase, so they raise no size error condition. The first sets <paramref name="SizeError"/> to 0.</param>
/// <param name="SizeError">The temporary that is 0 after <paramref name="Steps"/> when the value was stored, and 1 after a size error.</param>
public sealed record ScreenSizeChecked(IReadOnlyList<BoundStatement> Steps, Place SizeError);
