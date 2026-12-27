// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The RECORD §2023:14.2.3 GR9 fills by a MOVE at the activation boundary: the builder of the
/// C# value of a non-numeric formal parameter's record, which exists only as a value. <see cref="RecordValue"/> builds it when the
/// activating element sees the formal (a CALL or a typed INVOKE), <see cref="MovedRecord"/> when the activated element registers it
/// for a sending operand known only at run time. Its callers are the activation boundary's (<c>BoundaryItemNodes</c>, <c>InvokeArgumentEmitter</c>),
/// never the MOVE statement; it reaches the MOVE's one elementary conversion through <c>converter</c>
/// (<see cref="ElementaryMoveConverter.Convert"/>, <see cref="ElementaryMoveConverter.GroupSenderImage"/> and the receiving half
/// <see cref="ElementaryMoveConverter.CharacterStore"/>), so the record a
/// boundary fills and the item a MOVE statement fills cannot be taught different rules.</summary>
internal sealed class MovedRecordBuilder(ElementaryMoveConverter converter)
{
    /// <summary>The VALUE of a record that exists only as a VALUE, filled BY A MOVE: the C# expression
    /// of a FIXED- or DYNAMIC-length elementary record of <paramref name="record"/>'s description after a MOVE from
    /// <paramref name="source"/>. ISO §2023:14.2.3 GR9's second regime allocates, for a non-numeric formal, "a data item with
    /// the same description and the same number of bytes as the formal parameter" and fills it by "otherwise, a MOVE
    /// statement": the activating element performs that MOVE and the activated element reads the record "as if it were
    /// the argument and it were passed by reference", so the record never has a place of its own.
    /// <para>The two arms a MOVE into an elementary receiver takes, chosen by the one GR4 sender test
    /// (<see cref="MoveClassifier.IsGroupSender"/>): a GROUP sender is §2023:14.9.25.4 GR4's move "as if it were an
    /// alphanumeric to alphanumeric elementary move, except that there is no conversion" (the sender's storage through
    /// the one representation codec, fitted to the record's bytes and decoded into its characters exactly as
    /// <c>GroupMove.BuildToElementary</c> decodes a receiving place) and every other sender is the elementary
    /// conversion <see cref="ElementaryMoveConverter.Convert"/>, editing and alignment included (GR6). Both are the MOVE's own nodes
    /// (<see cref="ElementaryMoveConverter.GroupSenderImage"/> for the group sender).</para></summary>
    public EmitExpr RecordValue(BoundOperand source, DataItem record) =>
        MoveClassifier.IsGroupSender(source) ? converter.GroupSenderImage(source, record) : converter.Convert(source, record);

    /// <summary>The SAME RECORD, filled at the activation boundary: <see cref="RecordValue"/>'s record over a sending operand known only at run time, the
    /// <see cref="MoveSending"/> whose read-only address <paramref name="sending"/> builds (the struct receiver of its members, a fresh node each time it is asked), which the activating element states for its argument
    /// (<c>MoveSendingNodes.NewSending</c>). It is the body of what an activated unit registers for each non-numeric elementary formal (<see cref="MoveLanding"/>), so a CALL
    /// that could not see the formal (a CALL by data-name or through a program-pointer, or a prototype whose details §2023:12.3.8.4 GR10c takes from the external
    /// repository) fills the record exactly as one that could.
    /// <para>The receiving half is the MOVE statement's, arm for arm: GR4's group move (<see cref="ReceivingStore.GroupMoveCharacters"/>, the one rule a group sender's
    /// characters take into an elementary receiver), a figurative constant repeated to the record's size (§2023:8.3.3.6.4 GR2, edited by an edited receiver exactly as
    /// <see cref="ElementaryMoveConverter.Convert"/> edits one), a value edited into a numeric-edited receiver at its own scale (§2023:14.9.25.4 GR6), and every other
    /// sender's characters through <see cref="ElementaryMoveConverter.CharacterStore(DataItem, EmitExpr, Func{EmitExpr})"/>. A dynamic-length record has no fixed size, so a
    /// figurative's one character is its whole content (§2023:8.3.3.6.4 GR3b).</para>
    /// <para>The record is built with the conversion's own builder (<see cref="ElementaryMoveConverter.Builder"/>), whichever builder states the lambda around it.</para></summary>
    public EmitExpr MovedRecord(DataItem record, Func<EmitExpr> sending)
    {
        var b = converter.Builder;
        using var family = b.Family(EmitFamily.Move);
        var pic = record.OperandPic!;
        EmitExpr Characters() => b.Call(RuntimeRefs.MoveSending.get_Characters, sending());
        EmitExpr Is(MethodRef flag) => b.Call(flag, sending());
        EmitExpr Width() => b.Constant(IntType, pic.Length);
        // §2023:8.3.3.6.4 GR2: the fill repeated to the record's character positions
        EmitExpr Repeated() => AlphanumericMove.Fit(b, b.Call(RuntimeRefs.CobolString.Repeat, null, Characters(), Width()), pic.Length, justified: false);
        var elementary =
            record.IsDynamicLength ? converter.CharacterStore(record, Characters(), () => b.Constant(IntType, 0))
            // A numeric-edited record edits a value (ZERO included) and takes a fill's characters unedited, as Convert's figurative and ALL-literal arms store them.
            : pic.Category is PicCategory.NumericEdited && !pic.IsCharacterEdited
                ? b.Conditional(Is(RuntimeRefs.MoveSending.get_Numeric), EditedValue(b, record, sending),
                    b.Conditional(Is(RuntimeRefs.MoveSending.get_Fill), Repeated(), converter.CharacterStore(record, Characters(), Width)))
            : converter.CharacterStore(record, b.Conditional(Is(RuntimeRefs.MoveSending.get_Fill), Repeated(), Characters()), Width);
        if (pic.IsCharacterEdited)   // §2023:14.9.25.4 GR6: a national group's characters are not edited
            elementary = b.Conditional(Is(RuntimeRefs.MoveSending.get_NationalGroup), AlphanumericMove.Fit(b, Characters(), Width(), record.Justified), elementary);
        return b.Conditional(Is(RuntimeRefs.MoveSending.get_Group), ReceivingStore.GroupMoveCharacters(b, record, Characters()), elementary);
    }

    /// <summary>A run-time VALUE edited into the numeric-edited <paramref name="record"/> (§2023:14.9.25.4 GR6, "any editing specified for … the receiving data item"):
    /// aligned at the record's own scale (<see cref="MoveSending.AtScale"/>, §2023:14.6.8.2's truncation) for a fixed-point mask or a LOCALE picture, and handed over as its
    /// exact decimal (<see cref="MoveSending.ExactValue"/>, never binary64) to a floating-point one, the edit of <see cref="ElementaryMoveConverter.Convert"/>'s numeric arm.</summary>
    private EmitExpr EditedValue(EmitBuilder b, DataItem record, Func<EmitExpr> sending)
    {
        var pic = record.OperandPic!;
        if (pic.IsFloatEdited)
            return converter.Edited(record, new NumX(b.Call(RuntimeRefs.MoveSending.get_ExactValue, sending()), new SdidiCarrier()), CobolRounding.Truncation, raiseOnSizeError: false);
        int scale = pic.ReceiverScale();
        return converter.Edited(record, new NumX(b.Call(RuntimeRefs.MoveSending.AtScale, sending(), b.Constant(IntType, scale)), scale), CobolRounding.Truncation, raiseOnSizeError: false);
    }

    private static readonly PrimitiveType IntType = new(Primitive.Int32);
}
