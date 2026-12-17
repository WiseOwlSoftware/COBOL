// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ TEMPORARY INTEROP, DELETED AT THE SWITCHOVER: THE TEXT THE CONTROL-FLOW FAMILIES TAKE FROM PRODUCERS THAT ARE NOT CONVERTED YET (kb/Work PB6838 package 2-7, DESIGN-emit-tree.md
/// section 5). It belongs to no family, so the families' members hold no raw text. <see cref="Condition"/> is the one door of every IF, EVALUATE, PERFORM and SEARCH condition
/// until the conditions family (<c>ConditionRenderer</c>, which returns the condition as text) builds nodes, and dies with it; <see cref="VaryingIndexInit"/> is the SET family's
/// index-name landing, text the SET emitter writes.
/// </summary>
internal static class ControlFlowDoors
{
    /// <summary>The condition <paramref name="text"/> (<c>ConditionRenderer.Render</c>'s, a <c>bool</c> expression) as a node of <paramref name="b"/>: the node itself when the text is
    /// one hole, else the hatch's expression.</summary>
    public static EmitExpr Condition(EmitBuilder b, string text)
    {
        using var conditions = b.Family(EmitFamily.Conditions);   // the text is the conditions family's, so a refusal names the family that still owes it
        return b.Text(text, new PrimitiveType(Primitive.Boolean));
    }

    /// <summary>PERFORM VARYING's initialization of an INDEX-NAME induction variable (§2023:14.9.28.4 GR13 a; §2023:13.18.38.4 GR2): the FROM value through the SET-family amount landing
    /// (<see cref="SetEmitter.LandAmount"/>, which declares the value's temporary), inside it GR3's EC-RANGE-PERFORM-VARYING raise when the FROM operand is an identifier and range checking
    /// is on, then the SET-target store, as the statements those emitters write.</summary>
    public static ImmutableArray<EmitStmt> VaryingIndexInit(EmitContext ctx, EmitBuilder b, SetEmitter set, PerformVarying v, VaryingLevel lv, NumX from)
    {
        var w = ctx.Writer;
        return StatementDoor.Capture(w, b, () =>
        {
            string guard = set.LandAmount(from, SetAmountRule.IndexTo, "PERFORM VARYING index-name FROM", out string tmp, "pv");
            using (w.Block($"if ({guard})"))
            {
                // ⛔ THE GUARD ASKS THE RULE'S QUESTION, NOT THE NODE'S C# TYPE. GR3's premise is "an identifier is specified in the associated FROM phrase", and
                // §2023:8.4.3.1.2 prints THREE identifier formats — a qualified-and-subscripted data-name, a function-identifier, and a reference-modified identifier. A test of
                // `lv.From is BoundNumRef` covers only the FIRST of those, so `FROM FUNCTION INTEGER(WS-Z)` over a zero would silently take the unchecked path. The binder decides
                // the kind once (VaryingOperandKind), so the next identifier shape is covered by being an identifier.
                if (v.CheckIndexRange && lv.FromKind is VaryingOperandKind.Identifier)
                    w.Line($"{RuntimeApi.Access.ExceptionStatePerformVaryingIndexError}({tmp}, "
                        + $"{EmitText.CsLiteral("PERFORM VARYING index-name initialized from a non-positive item (ISO 14.9.28.4 GR3)")});");
                set.StoreSetTarget(lv.Var, new NumX(tmp, 0));
            }
        });
    }
}
