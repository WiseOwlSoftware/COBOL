// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE FORMAT-3 PERFORM'S TEXT DOOR (<see cref="EmitFamilies.Doors"/>; kb/Work PB7251): an object-oriented method has no tree, so its exception-checking PERFORM is written as text,
/// the matcher a closure over the method's own <c>__RunF3</c> local function. It dies with the text at the switchover.
/// </summary>
internal sealed partial class ExceptionPerformEmitter
{
    /// <summary>The Format-3 PERFORM as text (<see cref="EmitExceptionPerform"/>'s statement, written line by line).</summary>
    private void EmitTextExceptionPerform(BoundExceptionPerform p)
    {
        var w = ctx.Writer;
        int n = p.PerformId;
        w.Line($"{RuntimeApi.Access.ExceptionStatePushPerformFrame}(new PerformFrame {{ Matcher = (__ec, __f) =>");
        w.Line("{");
        w.Indent();
        EmitTextMatcherArms(p, w);
        w.Outdent();
        w.Line("}});");

        void EmitImp1()
        {
            var s = dispatch.SetF3Region(F3Region.Imp1, n);
            statements.EmitStatementList(p.Imp1);   // inline, bound under the GR14 overlay
            dispatch.RestoreF3Region(s);
        }
        using (w.Block("try"))
        {
            if (p.HandlerHasExit)
            {
                using (w.Block("try")) EmitImp1();
                w.Line($"catch (ExitPerformSignal __eps{n}) when (__eps{n}.Id == {n}) {{ }}   // handler EXIT PERFORM → §2023:14.9.14.4 GR4");
            }
            else EmitImp1();
        }
        w.Line($"finally {{ {RuntimeApi.Access.ExceptionStatePopPerformFrame}(); }}");
        w.Line($"__f3fin{n}: ;   // implicit CONTINUE preceding FINALLY (§2023:14.9.14.4 GR4 / §2023:14.9.28.4 GR16)");
        if (p.FinallyBody is { } fb)
        {
            var s = dispatch.SetF3Region(F3Region.Finally, n);
            statements.EmitStatementList(fb);   // imp-5 inline; skipped on the fatal-throw path
            dispatch.RestoreF3Region(s);
        }
        w.Line($"__f3end{n}: ;   // end of PERFORM");
    }

    private void EmitTextMatcherArms(BoundExceptionPerform p, CodeWriter w)
    {
        var arms = new List<(ExceptionSelectionTier Tier, int W, int O, string Test, int Imp2Pc)>();
        int declaredModes = ExceptionSelectionEmitter.DeclaredModes(p.Whens.Select(m => m.ModeIndex).OfType<int>());
        for (int wi = 0; wi < p.Whens.Count; wi++)
        {
            var m = p.Whens[wi];
            if (m.ModeIndex is { } mode)
            {
                arms.Add((ExceptionSelectionTier.OpenMode, wi, 0, ExceptionSelectionEmitter.OpenModeTestText(mode, declaredModes), m.Imp2Pc));
                continue;
            }
            for (int oi = 0; oi < m.Operands.Count; oi++)
                arms.Add((m.Operands[oi].Tier, wi, oi, ExceptionSelectionEmitter.TestText(m.Operands[oi]), m.Imp2Pc));
        }
        arms.Sort((a, c) => a.Tier != c.Tier ? a.Tier.CompareTo(c.Tier)
            : a.W != c.W ? a.W.CompareTo(c.W) : a.O.CompareTo(c.O));

        (int cu, int cpc) = p.CommonPc is int cp ? (HandlerUseId(cp), cp) : (-1, -1);
        foreach (var arm in arms)
        {
            string call = $"__RunF3({HandlerUseId(arm.Imp2Pc)}, {arm.Imp2Pc}, {cu}, {cpc})";
            if (arm.Tier == ExceptionSelectionTier.EcAll) { w.Line($"return {call};   // WHEN EC-ALL (§2023:14.9.49.4 GR3g)"); return; }
            w.Line($"if ({arm.Test}) return {call};");
        }
        if (p.OtherPc is int opc)
            w.Line($"return __RunF3({HandlerUseId(opc)}, {opc}, {cu}, {cpc});   // WHEN OTHER (imp-3, §2023:14.9.28.4 GR18, then GR20)");
        else
            w.Line($"return {RuntimeApi.Access.DispatchResultNoHandler};   // no WHEN/OTHER selects → fall to __EcDispatch (USE), GR17 tail");
    }
}
