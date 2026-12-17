// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>The Format-3 (exception-checking) PERFORM emitter, still text: the exception-condition statements family's (<c>BoundExceptionPerform</c>), which converts with the
/// exception machinery it installs a frame in. Its EXIT PERFORM jumps are the control-flow family's nodes (<see cref="ControlFlowEmitter.EmitExitPerform"/>), which name the labels
/// it plants by their names (<see cref="DispatchState.LabelNamed"/>).</summary>
internal sealed class ExceptionPerformEmitter(EmitContext ctx, DispatchState dispatch, IStatementSink statements)
{
    /// <summary>Emit a Format-3 (exception-checking) PERFORM (ISO §2023:14.9.28 Format 3) via the pc-RANGE interceptor
    /// (design SSOT §9.3.3). imperative-statement-1 is emitted INLINE inside a try (under the bind-time GR14
    /// overlay); a raise site within it consults the installed <c>PerformFrame</c> (GR17). The frame's matcher does
    /// tier-ordered WHEN selection (§2023:14.9.49.4 GR3c-g) and runs the matching imp-2 (+ WHEN COMMON imp-4) as bounded
    /// pc-ranges via <c>__RunF3</c>/<c>__RunUse</c>. FINALLY (imp-5) is the INLINE trailing block, reached on every
    /// NON-fatal exit path (normal fall-off / imp-1 EXIT-PERFORM goto / a handler EXIT-PERFORM caught here); a fatal,
    /// unresumed EC throws PAST it (the chosen standard-defect default, §9.6 Q5). The frame pops in the finally
    /// BEFORE FINALLY so imp-5 behaves as if in a Format-2 PERFORM (GR21).</summary>
    public void EmitExceptionPerform(BoundExceptionPerform p)
    {
        var w = ctx.Writer;
        int n = p.PerformId;

        // Install the interceptor frame — the tier-ordered WHEN matcher closure (pure match arithmetic + __RunF3;
        // no goto/RESUME/EXIT inside it, so C#'s no-goto-out-of-a-lambda restriction never bites).
        w.Line($"{RuntimeApi.Access.ExceptionStatePushPerformFrame}(new PerformFrame {{ Matcher = (__ec, __f) =>");
        w.Line("{");
        w.Indent();
        EmitMatcherArms(p, w);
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
            // The handler EXIT-PERFORM catch (only when a handler contains EXIT PERFORM) sits in a NESTED try so it
            // is inside the finally that pops the frame; without it, imp-1 goes directly under the outer try.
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
            // §2023:14.9.28.4 GR14 covers imp-5 too: the implicit POP ALL sits "immediately preceding the END PERFORM
            // phrase", so FINALLY runs inside the TURN OFF ALL window just as the WHEN bodies do. The binder bound
            // imp-5 under that window, and the run-time half is the nested-list checking scope every statement list
            // opens (EcEmitter.EnterNestedStatements): its statements set only their own flags, and
            // a standing guard's flags are re-based to all-off around them. A `goto` out of that scope to __f3end is
            // legal C#, so EXIT PERFORM in imp-5 (§2023:14.9.28.4 GR16) still reaches the implicit CONTINUE.
            statements.EmitStatementList(fb);   // imp-5 inline; skipped on the fatal-throw path
            dispatch.RestoreF3Region(s);
        }
        w.Line($"__f3end{n}: ;   // end of PERFORM");
    }

    /// <summary>Emit the F3 matcher body: one <c>if (test) return __RunF3(...)</c> per WHEN operand, SORTED into the
    /// §2023:14.9.49.4 GR3 a-g tiers (bare file → open mode → file+L3 → file+L2 → L3 → L2 → L1/EC-ALL; source order only
    /// within a tier, §2023:14.9.28.4 GR17), then WHEN OTHER (imp-3, GR18) as the unconditional fallback, else <c>NoHandler</c>
    /// (fall to the USE declaratives). The tier is the bound operand's and the test is <see cref="ExceptionSelectionEmitter"/>'s,
    /// the one renderer the USE <c>__EcDispatch</c> selector shares. An EC-ALL operand is the catch-all (its
    /// <c>true</c> test makes a following OTHER/NoHandler unreachable, so it terminates the body). Every handler runs with its
    /// WHEN COMMON (imp-4) via <c>__RunF3</c>.</summary>
    private void EmitMatcherArms(BoundExceptionPerform p, CodeWriter w)
    {
        var arms = new List<(ExceptionSelectionTier Tier, int W, int O, string Test, int Imp2Pc)>();
        // The open-mode phrases select on ONE mode, chosen from the set this PERFORM's WHEN phrases name, as the USE switch
        // chooses from its declaratives' set (§2023:14.9.28.4 GR17).
        int declaredModes = ExceptionSelectionEmitter.DeclaredModes(p.Whens.Select(m => m.ModeIndex).OfType<int>());
        for (int wi = 0; wi < p.Whens.Count; wi++)
        {
            var m = p.Whens[wi];
            if (m.ModeIndex is { } mode)
            {
                arms.Add((ExceptionSelectionTier.OpenMode, wi, 0, ExceptionSelectionEmitter.OpenModeTest(mode, declaredModes), m.Imp2Pc));
                continue;
            }
            for (int oi = 0; oi < m.Operands.Count; oi++)
                arms.Add((m.Operands[oi].Tier, wi, oi, ExceptionSelectionEmitter.Test(m.Operands[oi]), m.Imp2Pc));
        }
        arms.Sort((a, b) => a.Tier != b.Tier ? a.Tier.CompareTo(b.Tier)
            : a.W != b.W ? a.W.CompareTo(b.W) : a.O.CompareTo(b.O));

        (int cu, int cpc) = p.CommonPc is int cp ? (HandlerUseId(cp), cp) : (-1, -1);
        foreach (var arm in arms)
        {
            string call = $"__RunF3({HandlerUseId(arm.Imp2Pc)}, {arm.Imp2Pc}, {cu}, {cpc})";
            if (arm.Tier == ExceptionSelectionTier.EcAll) { w.Line($"return {call};   // WHEN EC-ALL (§2023:14.9.49.4 GR3g)"); return; }
            w.Line($"if ({arm.Test}) return {call};");
        }
        // WHEN OTHER (imp-3) rides the SAME __RunF3 return path as a named WHEN. GR18 prints two sentences naming
        // different destinations after imp-3; GR20 ("the processing in General rules 17, 18, and 19") settles it - a
        // nonfatal condition resumes in place, a fatal one terminates - so there is one destination rule, not one per
        // arm (docs/CONFORMANCE.md §3, "where control goes after WHEN OTHER's imperative-statement-3").
        if (p.OtherPc is int opc)
            w.Line($"return __RunF3({HandlerUseId(opc)}, {opc}, {cu}, {cpc});   // WHEN OTHER (imp-3, §2023:14.9.28.4 GR18, then GR20)");
        else
            w.Line($"return {RuntimeApi.Access.DispatchResultNoHandler};   // no WHEN/OTHER selects → fall to __EcDispatch (USE), GR17 tail");
    }

    /// <summary>The <c>__useActive</c> re-entrancy-array id of an appended handler pc — its slot sits above the
    /// declarative slots (§2023:9.1): <c>DeclCount + (pc − F3HandlerBasePc)</c>.</summary>
    private int HandlerUseId(int pc) => ctx.Element.DeclCount + (pc - ctx.Element.F3HandlerBasePc!.Value);
}
