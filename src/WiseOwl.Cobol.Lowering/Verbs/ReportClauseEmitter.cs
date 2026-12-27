// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The evaluation of a REPORT clause's operand, one rule for every clause of the REPORT SECTION that has one (SOURCE, VARYING, PRESENT WHEN, SUM, CODE, CONTROL): its operand-evaluation
/// steps (<see cref="Steps"/>), what the report does without a value (<see cref="WithoutValue"/>), and the presenting statement's size checking
/// (<see cref="UnderPresentingChecking(EmitExpr, Func{EmitExpr})"/>).</summary>
internal sealed class ReportClauseEmitter(EmitContext ctx, ConditionRenderer cond, EcState ecState) : ReportEmitter(ctx)
{
    public static readonly EmitType ReadImage = new GenericInstance(RuntimeRefs.Types.Func_1, [Str]);

    /// <summary>A REPORT clause operand's steps run at each evaluation. The binder drains each clause
    /// operand's operand-evaluation steps (a function activation, a §2023:15.4 subscript temporary store) into the operand
    /// itself (<c>ReportWriterBinder.BindReportGroupClauses</c>): a condition as a <see cref="BoundPerEvaluation"/>, which
    /// is its own per-evaluation window; an expression as a <see cref="BoundPerEvaluationExpr"/> (<see cref="StepsOf"/> /
    /// <see cref="InnerOf"/>); a SOURCE operand and a CODE place beside the value. Every site that evaluates one places
    /// its steps immediately before, through the one statement emitter (<see cref="ConditionRenderer.Steps"/>).</summary>
    public ImmutableArray<EmitStmt> Steps(IReadOnlyList<BoundStatement>? steps) => steps is null ? [] : cond.Steps(steps);

    /// <summary>What a REPORT does without a value one of its clauses asks for. An exception condition in an argument activates no function (§2023:8.4.3.2.4 GR6a), and "execution resumes
    /// at the next report item, line, or report group, whichever follows in logical order" (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5; §2014:14.9.15.3 GR8; §2002:14.8.15.3 GR8). The run
    /// time answers such a condition <c>DispatchResult.NoValue</c> wherever it arises, and the clause's evaluation, <paramref name="evaluation"/>, is left here and nowhere else:
    /// <list type="bullet">
    /// <item>a printable item's placement (SOURCE, its VARYING clause): the item is not placed (<see cref="ReportLineEmitter.FieldPlacements"/>);</item>
    /// <item>a PRESENT WHEN condition: the entry is absent, and the group's other conditions are evaluated (<see cref="ReportPresenceEmitter.PresenceProbe"/>);</item>
    /// <item>a VARYING counter that a PRESENT WHEN condition or a SUM addend may name: those that name it have no value, and the others have theirs
    /// (<see cref="ReportVaryingEmitter.VaryingCounters"/>, <see cref="ReportVaryingEmitter.WhereValued"/>);</item>
    /// <item>a SUM addend: it adds nothing, and the other addends are added (<see cref="ReportSumEmitter.Addend"/>);</item>
    /// <item>the CODE identifier: the value in force stays (<see cref="ReportSectionEmitter.Code"/>), which <paramref name="otherwise"/> answers.</item>
    /// </list>
    /// An evaluation with no argument in it comes back as it is; <paramref name="evaluated"/> is <see cref="EcState.ArgumentEvaluations"/> before it was lowered.</summary>
    public List<EmitStmt> WithoutValue(int evaluated, List<EmitStmt> evaluation, string comment, params ImmutableArray<EmitStmt> otherwise)
    {
        if (!ecState.Active || ecState.ArgumentEvaluations == evaluated) return evaluation;
        var b = B;
        var signal = b.NewLocal(Ctx.Names.Next(NameStems.ActivationResume), RuntimeRefs.Types.RaiseResumeSignal);
        var noValue = b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.RaiseResumeSignal.get_TargetPc, Read(signal)), I(DispatchResult.NoValue));
        return [b.Commented(b.Try(b.Block([.. evaluation]), [b.Catch(RuntimeRefs.Types.RaiseResumeSignal, signal, noValue, b.Block(otherwise))]), comment)];
    }

    /// <summary>The steps an expression carrier holds (<see cref="Steps"/>), or null.</summary>
    public static IReadOnlyList<BoundStatement>? StepsOf(BoundExpr? e) => (e as BoundPerEvaluationExpr)?.Steps;

    /// <summary>The value an expression carrier holds, without its steps (<see cref="Steps"/>).</summary>
    [return: System.Diagnostics.CodeAnalysis.NotNullIfNotNull(nameof(e))]
    public static BoundExpr? InnerOf(BoundExpr? e) => e is BoundPerEvaluationExpr u ? u.Inner : e;

    /// <summary>The presenting statement's EC-SIZE checking governs the REPORT compose. §2023:7.3.25.4 GR6
    /// enables checking "for the procedure division statements and procedure division headers that follow in the
    /// compilation group", so a TURN written at the REPORT SECTION entry enables nothing there, and §2023:14.7.5 names GENERATE
    /// among the statements whose execution the size error condition "may occur as a result of": the implicit COMPUTE
    /// (§2023:13.18.53.4 GR2, "executed implicitly whenever the associated item is printed"; §2023:13.18.54.4 GR4 for a SUM
    /// counter's ROUNDED face), the PRESENT WHEN conditions and the VARYING expressions run as part of the GENERATE or
    /// TERMINATE that presents the group, and that statement's state decides them. One compose serves every such
    /// statement, so the state arrives at run time (<c>ReportWriterEmitter.EmitPresenting</c> sets it) and the compose is rendered
    /// both ways: <paramref name="plain"/>, as no statement's checking, and <paramref name="render"/> again under
    /// <see cref="EcState.ComposeSizeChecking"/>, where every receiver-less numeric render takes the checked kernels
    /// exactly as it does inside a statement with EC-SIZE checking (<c>NumericRenderer.RangeChecks</c>), so an
    /// intermediate past its range raises EC-SIZE-OVERFLOW (§2023:14.7.5 no-phrase rule 3) for the presenting statement's
    /// guard. Two equal renders (nothing arithmetic in them) emit once; a compilation group with no exception checking
    /// emits the plain render alone (<see cref="EcState.Active"/>).</summary>
    public EmitExpr UnderPresentingChecking(EmitExpr plain, Func<EmitExpr> render)
    {
        if (!ecState.Active) return plain;
        var chk = RenderChecked(render);
        return string.Equals(EmitTreeDump.Dump(chk), EmitTreeDump.Dump(plain), StringComparison.Ordinal)
            ? plain
            : B.Conditional(B.Binary(BinaryOp.NotEqual, K.RuntimeChecks(), K.Checks(SizeChecks.None)), chk, plain);
    }

    /// <inheritdoc cref="UnderPresentingChecking(EmitExpr, Func{EmitExpr})"/>
    public EmitExpr UnderPresentingChecking(Func<EmitExpr> render) => UnderPresentingChecking(render(), render);

    /// <summary><paramref name="render"/> under <see cref="EcState.ComposeSizeChecking"/>: the one writer of that
    /// scope, which its end restores (see <see cref="UnderPresentingChecking(EmitExpr, Func{EmitExpr})"/>).</summary>
    public T RenderChecked<T>(Func<T> render)
    {
        using (ecState.ComposeSizeChecking.Push(true))
            return render();
    }

    /// <summary>A delegate of no parameter returning <paramref name="value"/> after <paramref name="steps"/>.</summary>
    public EmitExpr Getter(ImmutableArray<EmitStmt> steps, EmitExpr value, bool isStatic = false) =>
        B.Lambda(null, [], B.Block([.. steps, B.Return(value)]), ReadImage, isStatic);
}
