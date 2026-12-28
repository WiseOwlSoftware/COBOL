// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control.Signals;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The Format-3 (exception-checking) PERFORM emitter, as nodes: the exception-condition statements family's (<c>BoundExceptionPerform</c>), which installs a frame in the
/// exception machinery. Its EXIT PERFORM jumps are the control-flow family's nodes (<see cref="ControlFlowEmitter.EmitExitPerform"/>), which name the labels it plants by their names
/// (<see cref="DispatchState.LabelNamed"/>).</summary>
internal sealed class ExceptionPerformEmitter(EmitContext ctx, DispatchState dispatch, IStatementSink statements)
{
    /// <summary>A statement with its comment.</summary>
    private static EmitStmt Note(EmitBuilder b, EmitStmt statement, string text) => b.Commented(statement, text);

    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType IntT = new(Primitive.Int32);

    /// <summary>Emit a Format-3 (exception-checking) PERFORM (ISO §2023:14.9.28 Format 3) via the pc-RANGE interceptor
    /// (handlers run as ranges of the dispatcher's pc cases). imperative-statement-1 is emitted inline inside a try (under the bind-time GR14
    /// overlay); a raise site within it consults the installed <c>PerformFrame</c> (GR17). The frame's matcher does
    /// tier-ordered WHEN selection (§2023:14.9.49.4 GR3c-g) and runs the matching imp-2 (+ WHEN COMMON imp-4) as bounded
    /// pc-ranges via <c>__RunF3</c>/<c>__RunUse</c>. FINALLY (imp-5) is the inline trailing block, reached on every
    /// non-fatal exit path (normal fall-off / imp-1 EXIT-PERFORM goto / a handler EXIT-PERFORM caught here); a fatal,
    /// unresumed EC throws past it (the choice made for a defect in the standard, docs/conformance D-PERFORM-FINALLY-FATAL). The frame pops in the finally
    /// before FINALLY so imp-5 behaves as if in a Format-2 PERFORM (GR21).</summary>
    public ImmutableArray<EmitStmt> EmitExceptionPerform(BoundExceptionPerform p)
    {
        var tree = ctx.RequiredTree("ExceptionPerformEmitter: an exception-checking PERFORM");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.ExceptionStatements);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        int n = p.PerformId;

        // Install the interceptor frame: the tier-ordered WHEN matcher closure (pure match arithmetic + __RunF3;
        // no goto/RESUME/EXIT inside it, so C#'s no-goto-out-of-a-lambda restriction never bites).
        body.Add(b.Do(b.Call(RuntimeRefs.PerformFrameStack.PushPerformFrame, RunUnitNodes.PerformFrames(b),
            b.ObjectInit(b.New(RuntimeRefs.PerformFrame.New), b.PropertyInit(RuntimeRefs.PerformFrame.Matcher, Matcher(b, tree, p))))));

        ImmutableArray<EmitStmt> Imp1()
        {
            var s = dispatch.SetF3Region(F3Region.Imp1, n);
            var imp1 = statements.EmitStatementList(p.Imp1).Statements;   // inline, bound under the GR14 overlay
            dispatch.RestoreF3Region(s);
            return imp1;
        }
        // The catches of the statements that leave a WHEN, WHEN OTHER or WHEN COMMON phrase (one for each kind the phrases contain)
        // sit in a nested try so they are inside the finally that pops the frame; without one, imp-1 goes directly under the outer try.
        ImmutableArray<EmitStmt> protectedBody = Imp1();
        if (p.HandlerExits.Count > 0)
            protectedBody = [b.Try(b.Block(protectedBody), [.. p.HandlerExits.Select(Landing)])];
        CatchClause Landing(BoundStatement exit)
        {
            var kind = exit switch
            {
                BoundExitPerform => HandlerExit.Perform,
                BoundExitParagraph => HandlerExit.Paragraph,
                BoundExitSection => HandlerExit.Section,
                _ => throw new InvalidOperationException($"internal: {exit.GetType().Name} is no statement that leaves a WHEN phrase by a signal"),
            };
            var signal = b.NewLocal(ctx.Names.Next(NameStems.HandlerExitSignal), RuntimeRefs.Types.HandlerExitSignal);
            EmitExpr Signal() => b.Load(b.LocalAt(signal));
            var filter = b.Logical(LogicalOp.AndAlso, b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.HandlerExitSignal.get_Id, Signal()), b.Constant(IntT, n)),
                b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.HandlerExitSignal.get_Exit, Signal()), b.Constant(RuntimeRefs.Types.HandlerExit, (int)kind)));
            // EXIT PERFORM lands behind this try, on the implicit CONTINUE before FINALLY (§2023:14.9.14.4 GR4). Every other one leaves the PERFORM without FINALLY: the statement is lowered
            // here, where the PERFORM is written, as if it stood in imperative-statement-1 (§2023:14.9.14.4 GR6, GR7).
            return b.Catch(RuntimeRefs.Types.HandlerExitSignal, signal, filter, kind == HandlerExit.Perform ? b.Block() : b.Block(statements.EmitStatement(exit).Statements));
        }
        body.Add(b.Try(b.Block(protectedBody), [], b.Block(b.Do(b.Call(RuntimeRefs.PerformFrameStack.PopPerformFrame, RunUnitNodes.PerformFrames(b))))));
        body.Add(Note(b, b.Label(dispatch.LabelNamed(NameStems.ExceptionPerformFinally.At(n))), "implicit CONTINUE preceding FINALLY (§2023:14.9.14.4 GR4 / §2023:14.9.28.4 GR16)"));
        if (p.FinallyBody is { } fb)
        {
            var s = dispatch.SetF3Region(F3Region.Finally, n);
            // §2023:14.9.28.4 GR14 covers imp-5 too: the implicit POP ALL sits "immediately preceding the END PERFORM
            // phrase", so FINALLY runs inside the TURN OFF ALL window just as the WHEN bodies do. The binder bound
            // imp-5 under that window, and the run-time half is the nested-list checking scope every statement list
            // opens (CheckingScopeEmitter.NestedStatements): its statements set only their own flags, and
            // a standing guard's flags are re-based to all-off around them. A `goto` out of that scope to __f3end is
            // legal C#, so EXIT PERFORM in imp-5 (§2023:14.9.28.4 GR16) still reaches the implicit CONTINUE.
            body.AddRange(statements.EmitStatementList(fb).Statements);   // imp-5 inline; skipped on the fatal-throw path
            dispatch.RestoreF3Region(s);
        }
        body.Add(Note(b, b.Label(dispatch.LabelNamed(NameStems.ExceptionPerformEnd.At(n))), "end of PERFORM"));
        return body.ToImmutable();
    }

    /// <summary>The F3 matcher closure: one <c>if (test) return __RunF3(...)</c> per WHEN operand, sorted into the
    /// §2023:14.9.49.4 GR3 a-g tiers (bare file → open mode → file+L3 → file+L2 → L3 → L2 → L1/EC-ALL; source order only
    /// within a tier, §2023:14.9.28.4 GR17), then WHEN OTHER (imp-3, GR18) as the unconditional fallback, else <c>NoHandler</c>
    /// (fall to the USE declaratives). The tier is the bound operand's and the test is <see cref="ExceptionSelectionEmitter"/>'s,
    /// the one renderer the USE <c>__EcDispatch</c> selector shares. An EC-ALL operand is the catch-all (its
    /// <c>true</c> test makes a following OTHER/NoHandler unreachable, so it terminates the body). Every handler runs with its
    /// WHEN COMMON (imp-4) via <c>__RunF3</c>. An exception object, whose exception-name is null, goes past the operands, an EC-ALL one included: no exception-name is
    /// associated with it (§2023:14.6.13.1.1), and WHEN OTHER takes it (GR18).</summary>
    private Lambda Matcher(EmitBuilder b, TreeEmission tree, BoundExceptionPerform p)
    {
        var self = tree.Self;
        EmitExpr Ec() => b.Load(b.ParamAt(0, "__ec", Str));
        EmitExpr File() => b.Load(b.ParamAt(1, "__f", Str));
        var arms = new List<(ExceptionSelectionTier Tier, int W, int O, Func<EmitExpr> Test, int Imp2Pc)>();
        // The open-mode phrases select on one mode, chosen from the set this PERFORM's WHEN phrases name, as the USE switch
        // chooses from its declaratives' set (§2023:14.9.28.4 GR17).
        int declaredModes = ExceptionSelectionEmitter.DeclaredModes(p.Whens.Select(m => m.Mode).OfType<FileOpenMode>());
        for (int wi = 0; wi < p.Whens.Count; wi++)
        {
            var m = p.Whens[wi];
            if (m.Mode is { } mode)
            {
                arms.Add((ExceptionSelectionTier.OpenMode, wi, 0, (Func<EmitExpr>)(() => ExceptionSelectionEmitter.OpenModeTest(b, mode, declaredModes, Ec, File)), m.Imp2Pc));
                continue;
            }
            for (int oi = 0; oi < m.Operands.Count; oi++)
            {
                var operand = m.Operands[oi];
                arms.Add((operand.Tier, wi, oi, (Func<EmitExpr>)(() => ExceptionSelectionEmitter.Test(b, operand, Ec, File, self)), m.Imp2Pc));
            }
        }
        arms.Sort((a, c) => a.Tier != c.Tier ? a.Tier.CompareTo(c.Tier)
            : a.W != c.W ? a.W.CompareTo(c.W) : a.O.CompareTo(c.O));

        (int cu, int cpc) = p.CommonPc is int cp ? (HandlerUseId(cp), cp) : (-1, -1);
        // the unit's __RunF3, or an object-oriented method's own local function (§2023:14.9.28.4 GR19)
        EmitExpr RunF3(int pc) => dispatch.UseMachineryCall(b, self, "__RunF3", [IntT, IntT, IntT, IntT], IntT,
            b.Constant(IntT, HandlerUseId(pc)), b.Constant(IntT, pc), b.Constant(IntT, cu), b.Constant(IntT, cpc));
        // WHEN OTHER (imp-3) rides the same __RunF3 return path as a named WHEN. GR18 prints two sentences naming
        // different destinations after imp-3; GR20 ("the processing in General rules 17, 18, and 19") settles it - a
        // nonfatal condition resumes in place, a fatal one terminates - so there is one destination rule, not one per
        // arm (docs/conformance D-PERFORM-WHEN-OTHER). No WHEN and no OTHER selects: fall to __EcDispatch (USE), GR17's tail.
        EmitStmt Other() => b.Return(p.OtherPc is int opc ? RunF3(opc) : b.Constant(IntT, DispatchResult.NoHandler));
        var body = new List<EmitStmt>();
        if (arms.Count > 0) body.Add(b.If(b.IsNull(Ec()), b.Block(Other())));   // an exception object (docs/conformance D-PERFORM-WHEN-OTHER-OBJECT)
        foreach (var arm in arms)
        {
            if (arm.Tier == ExceptionSelectionTier.EcAll)
            {
                body.Add(b.Return(RunF3(arm.Imp2Pc)));   // WHEN EC-ALL (§2023:14.9.49.4 GR3g); a lambda body is one line per statement, so it carries no node comment
                return MatcherLambda(b, body);
            }
            body.Add(b.If(arm.Test(), b.Block(b.Return(RunF3(arm.Imp2Pc)))));
        }
        body.Add(Other());
        return MatcherLambda(b, body);
    }

    /// <summary>The matcher's lambda over its two delegate parameters, <c>Func&lt;string, string?, int&gt;</c>; it binds <c>this</c>, whose <c>__RunF3</c> (or the method's) it calls.</summary>
    private static Lambda MatcherLambda(EmitBuilder b, List<EmitStmt> body) =>
        b.Lambda(null, [b.Stamp(new ParameterDecl("__ec", Str, Nullability.Nullable, null)), b.Stamp(new ParameterDecl("__f", Str, Nullability.Nullable, null))], b.Block([.. body]),
            new GenericInstance(RuntimeRefs.Types.Func_3, [Str, Str, IntT]), isStatic: false);

    /// <summary>The <c>__useActive</c> re-entrancy-array id of an appended handler pc, its slot sits above the
    /// declarative slots (§2023:9.1): <c>DeclCount + (pc − F3HandlerBasePc)</c>.</summary>
    private int HandlerUseId(int pc) => ctx.Element.DeclCount + (pc - ctx.Element.F3HandlerBasePc!.Value);
}
