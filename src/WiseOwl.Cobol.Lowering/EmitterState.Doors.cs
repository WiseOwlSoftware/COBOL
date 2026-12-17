// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE DISPATCH STATE (<c>EmitFamilies.Doors</c>; DESIGN-emit-tree.md section 5): the return to the activator, the USE call, the RESUME landing and a
/// transfer's debug cause as C# text, for the emitters that still write their statements as text (the method GOBACK of <c>StatementEmitter</c>, the text selection paths of
/// <c>EcEmitter</c> and <c>OoEmitter</c>, the input-output, SORT and MERGE emitters' landings). Each is the text of the node twin in <c>EmitterState.cs</c>, which states the rule;
/// the door belongs to no family and dies with its last text caller at the switchover.
/// </summary>
internal sealed partial class DispatchState
{
    /// <summary>The direct return value, as emitted C#.</summary>
    private const string Returned = $"{RuntimeApi.Access.ElementReturnReturned}";

    /// <summary>The source element's return signal: <c>MethodReturn</c> in a method (§2023:14.9.18.4 GR4), <c>ProgramReturn</c>
    /// in a program or a function (GR2, GR3, GR5).</summary>
    public static string ReturnSignal(bool inMethod) => inMethod ? "MethodReturn" : "ProgramReturn";

    /// <summary>Render the return of the element being emitted to its activator, from a statement of a dispatch frame: the
    /// direct return when the frame's <see cref="DirectParam"/> says every frame above it tests for it, the thrown
    /// <see cref="ReturnSignal"/> otherwise. <see cref="ReturnToActivatorNodes"/>'s text, for the text callers that write it. An operand-evaluation step may run inside a lambda, where no <c>return</c> leaves
    /// the frame, so it always throws (the rule <see cref="MarkTransfer"/> states for a <c>goto</c>).</summary>
    public string ReturnToActivator(bool inMethod) =>
        InOperandEvaluation
            ? $"throw new {ReturnSignal(inMethod)}();"
            : $"if ({DirectParam}) return {Returned}; throw new {ReturnSignal(inMethod)}();";

    /// <summary><see cref="RunUseNode(EmitBuilder, ModuleType, int, PcRange, bool)"/>'s text, for the selection paths still written as text.</summary>
    public string RunUseCall(int id, PcRange range) =>
        $"__RunUse({id}, {NonEmpty(id, range).Start}, {range.End})";

    /// <summary><see cref="TransferJumpNode"/>'s text, for the text callers' RESUME landings (<see cref="ExplicitTransferJump"/>).</summary>
    public string TransferJump()
    {
        MarkTransfer();
        return $"goto {TransferLabel};";
    }

    /// <summary><see cref="ExplicitTransferOutNodes"/>'s text, for the text callers' RESUME landings.</summary>
    public string ExplicitTransferOut(string pcExpr, string comment = "") => $"__pc = {pcExpr}; {ExplicitTransferJump()}{comment}";

    /// <summary><see cref="ExplicitTransferJumpNodes"/>'s text.</summary>
    public string ExplicitTransferJump() => $"__atExit = false; {TransferJump()}";

    /// <summary><see cref="ResumeLandingNode"/>'s text, for a raise site still written as text: when the dispatch result <paramref name="resultVar"/> is a transfer, the owed
    /// after-statement debugging sections, then the explicit transfer to that pc (§2023:14.9.33.4 GR3); inside an operand-evaluation step the landing unwinds
    /// (<see cref="OperandEvaluationResume"/>).
    /// <para>⛔ THE LANDING RUNS THE AFTER-STATEMENT DEBUGGING SECTIONS the statements around the raise site owe, before it leaves them
    /// (<see cref="OwedBeforeTransfer"/>; X3.23-1985 USE FOR DEBUGGING general rules 5 d and 6 c): a RESUME AT
    /// procedure-name is a GO TO (§2023:14.9.33.4 GR3), so control never reaches the code after the statements it abandons, exactly as for a
    /// nested GO TO (docs/CONTROL_FLOW_DESIGN.md D20). RESUME NEXT STATEMENT continues after the lowest statement, which reaches its enclosing
    /// statements' ordinary fires, so it owes none here.</para></summary>
    public string ResumeTransfer(string resultVar, string comment = "   // RESUME AT procedure-name (§2023:14.9.33.4 GR3)")
        => InOperandEvaluation
            ? OperandEvaluationResume(resultVar)
            : $"if ({RuntimeApi.Access.DispatchResultIsTransfer}({resultVar})) {{ {OwedBeforeTransferText()}{ExplicitTransferOut(resultVar)} }}{comment}";

    /// <summary>The C# that runs the after-statement debugging sections the statements being emitted owe when control leaves them
    /// (<c>DebugTriggerEmitter.OwedBeforeTransferText</c>), wired by <c>UnitEmitters</c>; null when no debug target exists. The dispatch state
    /// owns every transfer's spelling, the debug emitter owns what the statements owe, and this is the one edge between them.</summary>
    public Func<string>? OwedBeforeTransfer { get; set; }

    /// <summary>The statements that run the owed sections, each followed by a space, or "" when none is owed.</summary>
    public string OwedBeforeTransferText() => OwedBeforeTransfer?.Invoke() is { Length: > 0 } text ? text + " " : "";

    /// <summary>The landing of <see cref="ResumeTransfer"/> inside an operand-evaluation step: RESUME unwinds to the carrying statement (§2023:14.9.33.4 GR2a.2), as
    /// <see cref="ResumeLandingNode"/> states it.</summary>
    private static string OperandEvaluationResume(string resultVar) =>
        $"if ({RuntimeApi.Access.DispatchResultSuppressesFatal}({resultVar})) throw new RaiseResumeSignal({resultVar});"
        + "   // RESUME leaves the statement the activation was specified in (§2023:14.9.33.4 GR2a.2)";

    /// <summary><see cref="DebugCauseNodes"/>'s text, for the text callers. Emit a DEBUG-CONTENTS cause + DEBUG-LINE assignment at a transfer of control, but ONLY when the
    /// debug facility is active (else nothing — the zero-scaffolding gate). <paramref name="cause"/> is a
    /// <c>DebugCause</c> enumerand name (the emitted file has <c>using WiseOwl.Cobol.Runtime;</c>);
    /// <paramref name="causingLine"/> is the source line of the CAUSING (transferring) statement — the X3.23-1985
    /// DEBUG-LINE (VCR 7.17). A non-positive line is omitted (e.g. START PROGRAM, whose DEBUG-LINE is the subject's
    /// own first statement, applied in __RunDebug).</summary>
    public void EmitDebugCause(ElementEmissionScope element, CodeWriter w, string cause, int causingLine = 0, PcRange? performed = null)
    {
        if (!element.DebugActive) return;
        // §1985:XV.3.2.4 GR1: "Automatic execution of a debugging section is not caused by a statement appearing in a debugging section." The
        // causing statement's place is known here, so the transfer says whether a debugging section wrote it (START PROGRAM is no statement's): the one fact
        // __RunDebug reads, in place of a run-time flag that suppressed every trigger while any debugging section ran.
        w.Line(DebugCauseAssignments(element, cause, causingLine, performed));
    }

    /// <summary>The statements that record a transfer's cause for the next debug trigger: <see cref="EmitDebugCause"/>'s text, for a transfer written inside another construct's
    /// own arm (GO TO ... DEPENDING's in-range case), where every transfer arm gives <c>__dbgInSection</c> its value with the cause.</summary>
    public string DebugCauseAssignments(ElementEmissionScope element, string cause, int causingLine = 0, PcRange? performed = null)
    {
        string inSection = $"__dbgInSection = {(cause != "StartProgram" && InDebugSection(element) ? "true" : "false")};";
        string from = $"__dbgFrom = {DebugEntryFrom(element, cause, performed)};";
        return causingLine > 0
            ? $"__dbgCause = DebugCause.{cause}; __dbgLine = {causingLine}; {from} {inSection}"
            : $"__dbgCause = DebugCause.{cause}; {from} {inSection}";
    }
}
