// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE EXCEPTION-CONDITION MACHINERY'S DOORS (<see cref="EmitFamilies.Doors"/>; kb/Work PB7251): the text an object-oriented unit still needs, because its selectors and transfers are local
/// functions and labels written as text until the object-oriented emitter lowers a tree, and the string-taking entry points the statement emitters of other families still call. Each adapter
/// hands its text to the node path (<c>EcRaiseSites.cs</c>) as a node through <see cref="EmitBuilder.Text"/>, and each dies at the switchover with the text it serves.
/// </summary>
internal sealed partial class EcEmitter
{

    /// <summary>The call of the local-function selector an object-oriented method stands, as text over the nodes of its operands.</summary>
    private EmitExpr SelectorCallText(string selector, EmitExpr ecName, EmitExpr file) =>
        B.Text($"{selector}({EmitHole.Text(ecName)}, {EmitHole.Text(file)})", IntT);

    /// <summary>The call of the object selector of an object-oriented unit.</summary>
    private EmitExpr ObjectSelectorCallText(EmitExpr obj) => B.Text($"__EcObjDispatch({EmitHole.Text(obj)})", IntT);

    /// <summary>The raised object an <c>RAISE identifier-1</c> reads, as the exception-object type the runtime takes (<c>RuntimeApi.AsExceptionObject</c>).</summary>
    private EmitExpr ObjectOperand(Binding.Model.Place source) => B.Text(RuntimeApi.AsExceptionObject(PlaceRenderer.Read(source)), RuntimeRefs.Types.CobolObject);

    /// <summary>The RESUME landing of a selection result (§2023:14.9.33.4 GR3): nodes where a dispatch method stands, else the text transfer the object-oriented unit still writes.</summary>
    private ImmutableArray<EmitStmt> Landing(EmitExpr result, string resultText) =>
        dispatch.HasFrame
            ? [dispatch.ResumeLandingNode(result)]
            : StatementDoor.Capture(ctx.Writer, B, () => ctx.Writer.Line(dispatch.ResumeTransfer(resultText, "")));

    /// <summary>The statement guard's flag scope for a caller that writes its own <c>try</c> block as text (the report writer's presenting statements): the save and the flags are written here and the
    /// scope's disposal writes the <c>finally</c> that restores, after the caller's block (<see cref="OpenGateScope(IReadOnlyList{string})"/> is the node scope that wraps its own).</summary>
    internal CheckingScope OpenGateFlags(IReadOnlyList<string> flags) => OpenGateScope(flags, wrapsStatements: false);

    /// <summary>Open the statement run of a checking scope: nodes, or, inside a text capture (which cannot open a run), the text of its <c>try</c>.</summary>
    private CheckingScope OpenScope(Local saved, bool savedStanding)
    {
        var w = ctx.Writer;
        if (!w.IsCapturingText) return new CheckingScope(this, w.OpenStatements(), saved, savedStanding);
        w.Line("try");
        w.Line("{");
        w.Indent();
        return new CheckingScope(this, null, saved, savedStanding);
    }

    /// <summary>Close the text of a checking scope opened inside a text capture.</summary>
    private void CloseTextScope(Block restore, bool textBlock)
    {
        if (textBlock) ctx.Writer.CloseBrace();
        ctx.Writer.Line("finally");
        ctx.Writer.Node(restore);
    }

    /// <summary>The declaration modifier of a generated selection member: a class MEMBER for a program (and the class-level funnels of a COBOL class), a LOCAL FUNCTION inside an OO method whose own
    /// declaratives or Format-3 PERFORM give it method-scoped selection (design SSOT §9.10): a local function of the same name shadows the class member, so every raise site in the method's body
    /// reaches the method's OWN selection (§2023:14.9.49.4 GR3/GR4 a)) with no second spelling of the call.</summary>
    internal static string MemberMod(bool asLocal) => asLocal ? "" : "private ";

    /// <summary>A member an object-oriented unit declares as text behind <paramref name="header"/>, whose body is the nodes <paramref name="body"/>; no node declares it, so null.</summary>
    private static MethodDecl? TextMember(CodeWriter w, string header, Block body)
    {
        w.Line(header);
        w.Node(body);
        w.Line();
        return null;
    }

    /// <summary>The run of statements <paramref name="line"/> is, written as text where an object-oriented unit stands its selection members.</summary>
    private static EmitStmt TextRun(CodeWriter w, string line)
    {
        var run = w.OpenStatements();
        w.Line(line);
        return run.Close();
    }

    /// <summary>The call of the method-local <c>__RunUse</c> an object-oriented unit stands, over a handler's unit and single pc.</summary>
    private EmitExpr RunUseText(EmitExpr unit, EmitExpr pc) =>
        B.Text($"__RunUse({EmitHole.Text(unit)}, {EmitHole.Text(pc)}, {EmitHole.Text(pc)})", IntT);

    // ── The string-taking entry points other families' emitters still call ───────────────────────────────

    /// <summary>The raise-site dispatch expression as text (<see cref="OoEmitter"/>'s <c>NonfatalSelectorFn</c>).</summary>
    public string EcDispatchExpr(string ecNameExpr, string fileExpr) =>
        Selector is { } selector ? $"{selector}({ecNameExpr}, {fileExpr})" : $"{RuntimeApi.Access.DispatchResultNoHandler}";

    /// <summary>The object selector call as text (<c>CallEmitter</c>).</summary>
    public string ObjDispatchExpr(string objExpr) =>
        ctx.Element.UnitHasF4 ? $"__EcObjDispatch({objExpr})" : $"{RuntimeApi.Access.DispatchResultNoHandler}";

    /// <summary>The terminating statement as text.</summary>
    public static string FatalTermination(string ecNameExpr, string reasonExpr) =>
        $"throw new CobolFatalException({ecNameExpr}, {reasonExpr}) {{ Dispatched = true }};";

    /// <summary>The object-applicability test as text (<c>CallEmitter</c>).</summary>
    public string ObjectApplicableTest(string objExpr) =>
        ctx.Element.PdRaisingObjectCsTypes.Count == 0
            ? "false" : $"{objExpr} is {string.Join(" or ", ctx.Element.PdRaisingObjectCsTypes)}";

    /// <summary>The object propagation as text (<c>CallEmitter</c>): the statement the node path builds, printed into the text.</summary>
    public string? ObjectPropagationReturn(string objExpr) =>
        ObjectPropagation(() => B.Text(objExpr, ObjectT)) is { } statement ? EmitHole.Text(statement) : null;

    /// <summary>The selection with its operands as text: the nodes of <see cref="Select"/> over each text as a node.</summary>
    /// <returns>The name of the local holding the selection's result.</returns>
    public string EmitSelection(string ecNameExpr, string? terminate, string? fatalWhen = null) =>
        Select(() => B.Text(ecNameExpr, StrT), terminate is null ? null : () => TextStatement(terminate), fatalWhen is null ? null : () => B.Text(fatalWhen, BoolT)).Name;

    /// <summary>The raise of a named condition with a text detail.</summary>
    public void EmitConditionRaise(string ecName, string why, string? detailExpr = null) =>
        RaiseCondition(ecName, why, detailExpr is null ? null : () => B.Text(detailExpr, StrT));

    /// <summary>The selection half of the raise of a named condition, with a text detail.</summary>
    /// <returns>The name of the local holding the selection's result.</returns>
    public string EmitConditionSelection(string ecName, string? detailExpr = null) =>
        SelectCondition(ecName, detailExpr is null ? null : () => B.Text(detailExpr, StrT)).Name;

    /// <summary>The size handling over the names of a latched flag and size-error name.</summary>
    public void EmitSizeHandling(string flag, string ecnVar, IReadOnlyList<string> enabled, bool hasPhrase) =>
        EmitSizeHandling(() => B.Text(flag, BoolT), () => B.Text(ecnVar, StrT), enabled, hasPhrase);

    /// <summary>The overflow raise over a text flag.</summary>
    public void EmitOverflow(string ovfFlag, string ecName, bool hasPhrase) => EmitOverflow(B.Text(ovfFlag, BoolT), ecName, hasPhrase);

    /// <summary>A statement a text caller wrote (<see cref="FatalTermination(string,string)"/>'s), as the one block of its text.</summary>
    private EmitStmt TextStatement(string text) =>
        B.Block(StatementDoor.Capture(ctx.Writer, B, () => ctx.Writer.Line(text)));
}
