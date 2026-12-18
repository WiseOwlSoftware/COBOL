// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>⛔ THE RECORD §2023:14.2.3 GR9 FILLS BY A MOVE AT THE ACTIVATION BOUNDARY: the builder of the
/// C# value of a non-numeric formal parameter's record, which exists only as a value. <see cref="RecordValue"/> builds it when the
/// activating element sees the formal (a CALL or a typed INVOKE), <see cref="MovedRecord"/> when the activated element registers it
/// for a sending operand known only at run time. Its callers are the activation boundary's (<c>CallEmitter</c>, <c>OoEmitter</c>),
/// never the MOVE statement; it reaches the MOVE's one elementary conversion through <c>converter</c>
/// (<see cref="ElementaryMoveConverter.ConvertSource"/> and its receiving half <see cref="ElementaryMoveConverter.CharacterStore"/>), so the record a
/// boundary fills and the item a MOVE statement fills cannot be taught different rules.</summary>
internal sealed class MovedRecordBuilder(EmitContext ctx, ElementaryMoveConverter converter)
{
    /// <summary>⛔ THE VALUE OF A RECORD THAT EXISTS ONLY AS A VALUE, FILLED BY A MOVE — the C# expression
    /// of a FIXED- or DYNAMIC-length elementary record of <paramref name="record"/>'s description after a MOVE from
    /// <paramref name="source"/>. ISO §2023:14.2.3 GR9's second regime allocates, for a non-numeric formal, "a data item with
    /// the same description and the same number of bytes as the formal parameter" and fills it by "otherwise, a MOVE
    /// statement": the activating element performs that MOVE and the activated element reads the record "as if it were
    /// the argument and it were passed by reference", so the record never has a place of its own.
    /// <para>The two arms a MOVE into an elementary receiver takes, chosen by the ONE GR4 sender test
    /// (<see cref="MoveClassifier.IsGroupSender"/>): a GROUP sender is §2023:14.9.25.4 GR4's move "as if it were an
    /// alphanumeric to alphanumeric elementary move, except that there is no conversion" — the sender's storage through
    /// the one representation codec, fitted to the record's bytes and decoded into its characters exactly as
    /// <c>MoveEmitter.EmitGroupToElementaryMove</c> decodes a receiving place — and every other sender is the elementary
    /// conversion <see cref="ElementaryMoveConverter.Convert"/>, editing and alignment included (GR6). Both are the MOVE's own nodes
    /// (<see cref="ElementaryMoveConverter.GroupSenderImage"/> for the group sender).</para></summary>
    public EmitExpr RecordValue(BoundOperand source, DataItem record) =>
        MoveClassifier.IsGroupSender(source) ? converter.GroupSenderImage(source, record) : converter.Convert(source, record);

    /// <summary>⛔ THE SAME RECORD, FILLED AT THE ACTIVATION BOUNDARY — the C# expression of
    /// <see cref="RecordValue"/>'s record over a sending operand known only at run time, <paramref name="sending"/> (a C#
    /// expression of a <see cref="MoveSending"/>, which the activating element renders from its argument: see
    /// <c>CallEmitter.MoveSendingText</c>). It is what an activated unit registers for each non-numeric elementary formal
    /// (<see cref="MoveLanding"/>), so a CALL that could not see the formal — a CALL by data-name or through a
    /// program-pointer, or a prototype whose details §2023:12.3.8.4 GR10c takes from the external repository — fills the
    /// record exactly as one that could.
    /// <para>The receiving half is the MOVE statement's, arm for arm: GR4's group move (<see cref="GroupRecord"/>), a figurative
    /// constant repeated to the record's size (§2023:8.3.3.6.4 GR2, edited by an edited receiver exactly as
    /// <see cref="ElementaryMoveConverter.ConvertSource"/> edits one), a value edited into a numeric-edited receiver at its own scale, and every
    /// other sender's characters through <see cref="ElementaryMoveConverter.CharacterStore"/>.</para></summary>
    public string MovedRecord(DataItem record, string sending)
    {
        var pic = record.OperandPic!;
        string chars = RuntimeApi.MoveSendingCharacters(sending);
        string fill = RuntimeApi.MoveSendingFill(sending);
        string wN = $"{pic.Length}";
        // §2023:8.3.3.6.4 GR2: the fill repeated to the record's character positions — never for a dynamic-length record, which
        // has no fixed size, so a figurative's one character is its whole content (§2023:8.3.3.6.4 GR3b).
        string repeated = RuntimeApi.StrStore(RuntimeApi.StrRepeat(chars, wN), wN);
        string elementary =
            record.IsDynamicLength ? converter.CharacterStore(record, chars, "")
            // A numeric-edited record EDITS a value (ZERO included) and takes a fill's characters unedited, as
            // ConvertSource's figurative and ALL-literal arms store them.
            : pic.Category is PicCategory.NumericEdited && !pic.IsCharacterEdited
                ? $"({RuntimeApi.MoveSendingNumeric(sending)} ? {EditedValue(record, sending)} "
                  + $": {fill} ? {repeated} : {converter.CharacterStore(record, chars, wN)})"
            : converter.CharacterStore(record, $"({fill} ? {repeated} : {chars})", wN);
        return $"({RuntimeApi.MoveSendingGroup(sending)} ? {GroupRecord(record, chars)} : {elementary})";
    }

    /// <summary>A run-time VALUE <paramref name="sending"/> edited into the numeric-edited <paramref name="record"/>
    /// (§2023:14.9.25.4 GR6 — "any editing specified for … the receiving data item"): aligned at the record's own scale
    /// (<see cref="MoveSending.AtScale"/>, §2023:14.6.8.2's truncation) for a fixed-point mask or a LOCALE picture, and handed
    /// over as its exact decimal (<see cref="MoveSending.ExactValue"/>, never binary64) to a floating-point one —the forms <see cref="RuntimeApi.EditFormatFor"/> takes from
    /// <see cref="ElementaryMoveConverter.ConvertSource"/>'s numeric arm.</summary>
    private string EditedValue(DataItem record, string sending)
    {
        var pic = record.OperandPic!;
        string cfg = ArithmeticEmitter.BwzFlag(record) + ctx.EditCfg(pic);
        if (pic.IsFloatEdited)
            return RuntimeApi.EditFormatFor(pic, new NumX(NumericDoors.Text(RuntimeApi.MoveSendingExactValue(sending), RuntimeRefs.Types.CobolDec), 0, Dec: true), "", "", cfg);
        int scale = pic.ReceiverScale();
        string aligned = RuntimeApi.MoveSendingAtScale(sending, scale);
        return RuntimeApi.EditFormatFor(pic, new NumX(NumericDoors.Text(aligned, new PrimitiveType(Primitive.Int64)), scale), aligned, $"{scale}", cfg);
    }

    /// <summary>§2023:14.9.25.4 GR4's GROUP MOVE into an elementary RECORD: the sending group's storage image
    /// <paramref name="sent"/>, fitted "as if it were an alphanumeric to alphanumeric elementary move" (the receiver's
    /// JUSTIFIED included) to the record's bytes and decoded into its characters by the one storage decode — with no
    /// conversion and no editing. A dynamic-length record takes the image whole (§2023:8.5.1.10.4), as
    /// <c>MoveEmitter.EmitGroupToElementaryMove</c> stores a dynamic-length place.</summary>
    private static string GroupRecord(DataItem record, string sent) =>
        record.IsDynamicLength
            ? ReceivingStore.Characters(record, sent, "")
            : ReceivingStore.StorageCharacters(record, ReceivingStore.Characters(record, sent, $"{record.ByteWidth}"),
                $"{ReceivingStore.StoragePositions(record)}");
}
