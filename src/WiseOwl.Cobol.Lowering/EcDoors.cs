// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE EXCEPTION-CONDITION MACHINERY'S DOORS (<see cref="EmitFamilies.Doors"/>; kb/Work PB7251): the raised object a
/// <c>RAISE identifier-1</c> reads as text, and the string-taking entry points the statement emitters of other families still call. Each adapter hands its text to the node path
/// (<c>EcRaiseSites.cs</c>) as a node through <see cref="EmitBuilder.Text"/>, and each dies at the switchover with the text it serves.
/// </summary>
internal sealed partial class EcEmitter
{
    /// <summary>The raised object an <c>RAISE identifier-1</c> reads, as the exception-object type the runtime takes (<c>RuntimeApi.AsExceptionObject</c>).</summary>
    private EmitExpr ObjectOperand(Binding.Model.Place source) => B.Text(RuntimeApi.AsExceptionObject(PlaceRenderer.Read(source)), RuntimeRefs.Types.CobolObject);

    // ── The string-taking entry points other families' emitters still call ───────────────────────────────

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
    /// <returns>The selection's statements; <paramref name="resultName"/> is the name of the local holding its result.</returns>
    public ImmutableArray<EmitStmt> EmitSelection(string ecNameExpr, string? terminate, out string resultName, string? fatalWhen = null)
    {
        var statements = Select(() => B.Text(ecNameExpr, StrT), terminate is null ? null : () => TextStatement(terminate), out var result,
            fatalWhen is null ? null : () => B.Text(fatalWhen, BoolT));
        resultName = result.Name;
        return statements;
    }

    /// <summary>The raise of a named condition with a text detail.</summary>
    public ImmutableArray<EmitStmt> EmitConditionRaise(string ecName, string why, string? detailExpr = null) =>
        RaiseCondition(ecName, why, detailExpr is null ? null : () => B.Text(detailExpr, StrT));

    /// <summary>The selection half of the raise of a named condition, with a text detail.</summary>
    /// <returns>The selection's statements; <paramref name="resultName"/> is the name of the local holding its result.</returns>
    public ImmutableArray<EmitStmt> EmitConditionSelection(string ecName, out string resultName, string? detailExpr = null)
    {
        var statements = SelectCondition(ecName, out var result, detailExpr is null ? null : () => B.Text(detailExpr, StrT));
        resultName = result.Name;
        return statements;
    }

    /// <summary>The overflow raise over a text flag.</summary>
    public ImmutableArray<EmitStmt> EmitOverflow(string ovfFlag, string ecName, bool hasPhrase) => EmitOverflow(B.Text(ovfFlag, BoolT), ecName, hasPhrase);

    /// <summary>A statement a text caller wrote (<see cref="FatalTermination(string,string)"/>'s), as the one block of its text.</summary>
    private EmitStmt TextStatement(string text) => B.Block(B.TextStatement(text));
}
