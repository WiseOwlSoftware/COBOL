// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Screens;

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
