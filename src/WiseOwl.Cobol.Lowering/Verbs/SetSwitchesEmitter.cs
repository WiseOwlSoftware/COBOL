// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>SET Format 3 — external switches (ISO §2023:14.9.39 F3 GR5; §2023:12.3.7.4 GR3), the SET family's: the node form (<see cref="SetNodes.TrySwitches"/>) where the unit has a program class,
/// the text where it has none (an OO method).</summary>
internal sealed class SetSwitchesEmitter(EmitContext ctx)
{
    /// <summary>Each (switch, position) pair assigns the run-unit switch store in source order — the switch is modified so its associated condition-names evaluate per the ON/OFF phrase (GR5).</summary>
    public void EmitSetSwitches(BoundSetSwitches s)
    {
        if (SetNodes.TrySwitches(ctx, s, out var nodes))
        {
            foreach (var node in nodes) ctx.Writer.Node(node);
            return;
        }
        foreach (var (name, on) in s.Switches)
            ctx.Writer.Line($"{RuntimeApi.Access.ExternalSwitchesSet}({CsLiteral(name)}, {(on ? "true" : "false")});");
    }
}
