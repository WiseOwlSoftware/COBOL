// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE LENGTH OF A RESULT ONLY PART OF WHICH CAN BE IN USE (ISO §2023:14.6.5, §2023:13.18.38.4 GR8 a): the activating element's question, declared before the activation and read after it, and
/// the activated element's answer. CALL, a function activation, INVOKE and the entry of a program or method state it here.
/// </summary>
internal sealed class ResultLengthNodes(EmitContext ctx, PlaceTable places)
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    private TreeEmission Tree => ctx.RequiredTree("an activation");

    private EmitBuilder B => Tree.Builder;

    /// <summary>⛔ THE ACTIVATING HALF OF A RESULT'S LENGTH: the question an activation passes when data-name-1 of its result's temporary is not in the content
    /// (<see cref="OdoModel.ArrivingCount"/>; ISO §2023:14.6.5, §2023:13.18.38.4 GR8 a), or null for any other RETURNING operand. The question is a local of this activation,
    /// so its answer is this activation's.</summary>
    public LengthQuestion? AskLength(Place? returning)
    {
        if (returning is null || OdoModel.ArrivingCount(returning.Item) is not { } count) return null;
        var asked = B.NewLocal(ctx.Names.Next(NameStems.ResultLength), RuntimeRefs.Types.ResultLength);
        return new(asked, B.LocalDecl(asked, B.New(RuntimeRefs.ResultLength.New)),
            Tree.Places.WriteCarrier(places.Of(count) ?? throw new InvalidOperationException($"the count item of the result '{returning.Item.DisplayName}' has no place"),
                NumValue.Widened(B, B.Call(RuntimeRefs.ResultLength.Occurrences, B.Load(B.LocalAt(asked)), TableBounds(OccursDepending(returning.Item))))!));
    }

    /// <summary>One activation's question how much of its result is in use (<see cref="AskLength"/>).</summary>
    /// <param name="Asked">The local that holds it, passed with the activation.</param>
    /// <param name="Declaration">Its declaration, before the activation.</param>
    /// <param name="Received">The store of the answer into data-name-1 of the result's temporary, after the activation.</param>
    public sealed record LengthQuestion(Local Asked, EmitStmt Declaration, EmitStmt Received);

    /// <summary>⛔ THE ACTIVATED HALF: the element that ends with <paramref name="returning"/> as its RETURNING item answers the question <paramref name="asked"/> it was
    /// handed, when one was. Every occurs-depending RETURNING item answers, wherever its data-name-1 is, because the activating element may see another description of it
    /// (§2023:9.3.8.2.3). The count is read only for an answer, and stated as it is: whether it lies within the table's bounds is asked where the result is
    /// referenced (§2023:13.18.38.4 GR7). An item that ends in a dynamic-capacity table answers with its capacity, the count of an occurs-depending table it corresponds to
    /// (§2023:8.5.1.12.3). Any other item has one length and answers nothing.</summary>
    public ImmutableArray<EmitStmt> AnswerLength(DataItem returning, Func<EmitExpr> asked)
    {
        var question = B.NewLocal("__asked", RuntimeRefs.Types.ResultLength);
        EmitExpr Question() => B.Load(B.LocalAt(question));
        Call? answer = null;
        if (RecordTree.OdoTableBeneath(returning) is not null)
        {
            var group = OccursDepending(returning);
            answer = B.Call(RuntimeRefs.ResultLength.Answer, Question(), [Tree.Places.CountOf(group), .. TableBounds(group)]);
        }
        else if (OdoModel.TrailingDynamicTable(returning) is { } dynamicTable)
            answer = B.Call(RuntimeRefs.ResultLength.AnswerCapacity, Question(), Tree.Places.Read(places.CapacityOf(dynamicTable)
                ?? throw new InvalidOperationException($"the dynamic-capacity table '{dynamicTable.DisplayName}' of a result has no place that reads its capacity")));
        return answer is null ? [] : [B.LocalDecl(question, asked()), B.If(B.IsNull(Question(), negated: true), B.Block(B.Do(answer)))];
    }

    private OdoGroupPlace OccursDepending(DataItem group) => places.Of(group) as OdoGroupPlace
        ?? throw new InvalidOperationException($"the result '{group.DisplayName}' has no place that reads its DEPENDING ON item");

    /// <summary>The table's bounds and the bits of one occurrence, as both halves state them.</summary>
    private ImmutableArray<EmitExpr> TableBounds(OdoGroupPlace group) =>
        [B.Constant(Int, group.MinOccurs), B.Constant(Int, group.MaxOccurs), B.Constant(Int, group.ElemUnits * (BitLayout.BitsPerCharacter / group.PositionsPerCharacter))];
}
