// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>SET Format 3 — external switches (ISO §2023:14.9.39 F3 GR5; §2023:12.3.7.4 GR3), the SET family's: <see cref="SetNodes.Switches"/>.</summary>
internal sealed class SetSwitchesEmitter(EmitContext ctx)
{
    /// <summary>Each (switch, position) pair assigns the run-unit switch store in source order — the switch is modified so its associated condition-names evaluate per the ON/OFF phrase (GR5).</summary>
    public ImmutableArray<EmitStmt> EmitSetSwitches(BoundSetSwitches s) => [.. SetNodes.Switches(ctx, s)];
}
