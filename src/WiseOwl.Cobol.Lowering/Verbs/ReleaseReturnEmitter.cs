// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The RELEASE (ISO §2023:14.9.32) and RETURN (§2023:14.9.34) statements over the in-memory image store of the sort-merge file (<c>WiseOwl.Cobol.Runtime.IO.CobolSort</c>), as
/// emit-tree nodes. The implicit RELEASE and RETURN of a USING or GIVING phrase ask the same two questions of the sort-merge record: <see cref="HoldsSlots"/> and
/// <see cref="RecordRange"/>.</summary>
internal sealed class ReleaseReturnEmitter(EmitContext ctx, SequentialIoEmitter seqIo, MoveEmitter move, NumericStoreEmitter numericStore, IStatementSink statements, DebugTriggerEmitter debug)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    private EmitBuilder B => ctx.RequiredTree("an input-output statement").Builder;

    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("a RELEASE or RETURN statement is emitted where no unit tree is open");

    /// <summary>The connector key of <paramref name="file"/>, the store's name for a sort-merge file.</summary>
    private EmitExpr Key(FileModel file) => FileOperands.Key(ctx, B, file);

    /// <summary>RELEASE (ISO §2023:14.9.32): FROM first MOVEs into the record (GR4, identical to the explicit MOVE),
    /// then the record's character image goes to the sort store (GR2). A varying SD releases the leading
    /// DEPENDING-ON characters (§2023:13.18.43.4 GR13, the current value of the data item names the released length);
    /// a fixed SD releases its one record size, the largest record description's (the implied Format 1,
    /// §2023:13.18.43.4 GR5a), so a shorter record description sends the record AREA's image
    /// (<see cref="ReleasedRecordEmitter.SentRecordImage"/>, D-WRT1): §2023:14.9.32.4 GR6 leaves the bytes past the end of
    /// record-name-1 undefined (Annex A.2 item 45), and the area's content is the determination.</summary>
    public ImmutableArray<EmitStmt> EmitRelease(BoundRelease rl)
    {
        var b = B;
        using var family = b.Family(EmitFamily.SortAndMerge);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        if (rl.FromMove is { } fromMove) body.AddRange(move.Emit(fromMove));   // GR4 a): the bound implicit MOVE
        if (seqIo.Released.AreaCountTest(rl.File, rl.Record) is { } test) body.Add(test);
        // a record holding managed slots (a message tag, object reference or pointer) has no character
        // image that reads back, so it is sent as its one-way transfer image (the positions the keys are windows over, the
        // slots' reserved placeholders in their places) beside its leaf vector, which carries the slots themselves.
        bool carriesSlots = HoldsSlots(rl.Record.Item);
        var image = carriesSlots
            ? Tree.Places.StorageImage(rl.Record, transfer: true)
            : seqIo.Released.SentRecordImage(rl.File, rl.Record);   // The one record-area channel (D-WRT1)
        var statement = RuntimeRefs.CobolSort.ReleaseStatement;
        var types = statement.Definition.ParameterTypes;
        var slots = carriesSlots ? Tree.Places.GroupLeaves(rl.Record) : b.Omitted(statement, 6);
        // §2023:13.18.43.4 GR14b / GR19 b): a size outside the record range is EC-SORT-MERGE-RELEASE and the RELEASE
        // is unsuccessful, the runtime's test, before the release; at COBOL-85 it is unsuccessful with
        // no checking to raise anything (§1985:VII.3.8.4 GR10, BoundRelease.RangeFailsStatement).
        var (min, max) = RecordRange(rl.Varying, rl.RecordWidth);
        // §2023:14.9.32.4 GR3: the released record is also available as a record of the other files of a SAME RECORD AREA
        // clause: held in a local so the statement and the store after it see the same record.
        body.AddRange(seqIo.Released.BeginReleasedRecord(rl.File, rl.Record, ref image, out var released));
        Func<EmitExpr> length;
        EmitExpr size, extents;
        if (rl.Varying is { Depending: { } dep })
        {
            // §2023:13.18.43.4 GR13a: the released record's length = the RECORD VARYING DEPENDING ON item's current value.
            // The runtime slices the area to it AFTER the range test: an emitted reference modification would
            // raise EC-BOUND-REF-MOD for a value past the area, a condition no RELEASE rule names.
            length = () => b.Convert(Tree.Places.LongOf(Tree.Places.CountRead(dep)), Int, ConversionKind.NumericNarrowUnchecked);
            size = b.New(RuntimeRefs.Nullable_1.New.On(Int), length());
            extents = b.Omitted(statement, 5);
        }
        else if (!carriesSlots && SequentialIoEmitter.FloorLength(Tree, rl.File, rl.Record) is not null)
        {
            // At --std 85 a format 3 SD's record is released no shorter than x of §1985:XI.4.4.3 SR4f (FileModel.ReleaseFloor),
            // so every sort key the rule admitted is inside it; the image is the record area's, cut to that length like the DEPENDING arm's,
            // and carries no extent table (the table describes record-name-1's own image, not the area cut to another length).
            length = () => SequentialIoEmitter.FloorLength(Tree, rl.File, rl.Record)!;
            size = b.New(RuntimeRefs.Nullable_1.New.On(Int), length());
            extents = b.Omitted(statement, 5);
        }
        else
        {
            // GR13b/c (no DEPENDING, incl. a varying m-TO-n SD): the named record's own size; the image renders at
            // exactly that width, so the release carries it, with the record's extent table when it is a
            // variable-length group (D-FRA (v); the DEPENDING arm above sends a record cut to another
            // length, which no table describes). The STATEMENT entry: §2023:14.9.32.4 GR1's phase test.
            length = () => b.Constant(Int, -1);
            size = b.Omitted(statement, 4);
            extents = seqIo.Released.SentExtents(rl.Record) ?? b.Omitted(statement, 5);
        }
        var call = b.Call(statement, null, Key(rl.File), image, b.Constant(Int, min), b.Constant(Int, max), size, extents, slots,
            rl.RangeFailsStatement ? b.Constant(types[7], true) : b.Omitted(statement, 7));
        if (released is null) { body.Add(b.Do(call)); return body.ToImmutable(); }
        // The statement's own success (it returns whether the record reached the sort file) gates the store.
        body.Add(b.If(call, b.Block(
            seqIo.Released.EmitReleasedRecordAlsoAvailable(rl.File, rl.Record, ReleasedRecordEmitter.ReleasedRecord(b, released, length()), seqIo.Released.SentExtents(rl.Record)))));
        return body.ToImmutable();
    }

    /// <summary>Does this SD record GROUP hold a managed-slot leaf (<see cref="SlotWindow.MembersOf"/>): the question that
    /// sends a record through the store as its transfer image beside its leaf vector? Asked of the slot
    /// leaves and never of <see cref="ImageCapability.extension(DataItem).IsImageCapable"/>, so a group whose image reads back (such as through a message-tag
    /// image) still carries its slots rather than lose them through a FromImage that skips
    /// their positions. An elementary pointer-class record is out of line and has no image at all (D-FRA), so it is no case.</summary>
    public static bool HoldsSlots(DataItem record) => record.IsGroup && SlotWindow.MembersOf(record).Any();

    /// <summary>The record range the EC-SORT-MERGE-RELEASE tests use: a variable-length
    /// sort-merge file's smallest and largest record (§2023:13.18.43.4 GR14 / GR19, integer-2..integer-3 or
    /// integer-4..integer-5, defaulted per GR9/GR10 by <c>FileModel.VaryMin</c>/<c>VaryMax</c>), else 0 and the
    /// fixed record width, §2023:14.9.40.4 GR12b's smaller-than-smallest test applies only "If file-name-1 is
    /// specified with variable-length records".</summary>
    public static (int Min, int Max) RecordRange(SortVaryingInfo? varying, int recordWidth) =>
        varying is { } v ? (v.Min, v.Max) : (0, recordWidth);

    /// <summary>RETURN (ISO §2023:14.9.34): pull the next record in key order into the SD record area (GR3); a varying
    /// SD restores the returned record's length into the DEPENDING item (§2023:13.18.43.4 GR15); INTO then MOVEs the
    /// record area to the receiver (GR5, skipped when at end); control goes to NOT AT END / AT END (GR3/GR4).
    /// At end the record area is undefined and a further RETURN in the same output procedure is
    /// EC-SORT-MERGE-RETURN (GR3); with that checking off the store deterministically reports at-end again.</summary>
    public ImmutableArray<EmitStmt> EmitReturn(BoundReturn rt)
    {
        var b = B;
        using var family = b.Family(EmitFamily.SortAndMerge);
        var tmp = b.NewLocal(ctx.Names.Next(NameStems.SortRecord), Str);
        var declaration = b.LocalDecl(tmp);
        // The STATEMENT entry: §2023:14.9.34.4 GR1's phase test and GR3's after-at-end test precede the retrieval;
        // the implicit GIVING loop renders the unchecked Return.
        var returned = b.Call(RuntimeRefs.CobolSort.ReturnStatement, null, Key(rt.File), b.AddressOf(b.LocalAt(tmp), EmitRefKind.Out));
        var record = b.Block(Record());
        ImmutableArray<EmitStmt> Record()
        {
            var arm = ImmutableArray.CreateBuilder<EmitStmt>();
            // GR3: made available in the record area: the returned record is the current record, at its own length.
            // A record holding managed slots has no character image to distribute: the leaf vector it was released with
            // (RELEASE above) is the record, the tmp image is its one-way placeholder and is not read.
            if (rt.RecordArea is { } area && HoldsSlots(area.Item))
                arm.Add(Tree.Places.WriteGroupLeaves(area, b.Call(RuntimeRefs.CobolSort.LastReturnedSlots, null, Key(rt.File))));
            else arm.AddRange(seqIo.EmitRecordAreaStore(rt.File, rt.RecordArea, b.Load(b.LocalAt(tmp)), b.Load(b.LocalAt(tmp)), b.Call(RuntimeRefs.CobolSort.LastReturnedExtents, null, Key(rt.File))));
            if (rt.Varying is { Depending: { } dep })   // §2023:13.18.43.4 GR15: the length restored into DEPENDING
                arm.AddRange(numericStore.StoreArith(dep, new NumX(b.Call(RuntimeRefs.CobolSort.LastReturnedLength, null, Key(rt.File)), 0), CobolRounding.Truncation));
            // GR5 b), RETURN then MOVE THE CURRENT RECORD → identifier-1, the move bound by
            // MoveBinder.BindIntoPhrase: its sender is the record area sliced to the
            // §2023:13.18.43.4 GR16 byte count through the SAME builder both READ arms use, and the
            // MOVE statement's own syntax rules have already been applied to it.
            // X3.23-1985 USE FOR DEBUGGING general rules 5 d / 6 c: the INTO phrase ran, so its receiver's section runs.
            if (rt.IntoMove is { } intoMove) arm.AddRange(move.Emit(intoMove));
            using (debug.OweAfterAction())
                if (rt.NotAtEnd is { } not)   // reached only on a record returned: the success arm itself
                    arm.AddRange(ConditionalPhrase.Not(b, statements, not, new NotPhraseNodes(null, ComplementsPhrase: false, Gate: null)));
            if (rt.IntoMove is not null) arm.AddRange(debug.LandAfterAction());   // §1985:XV.3.2.4 GR5 d: "immediately after execution of that statement": NOT AT END is inside it
            return arm.ToImmutable();
        }
        // §2023:14.9.34.4 GR3: the at end condition: control transfers to imperative-statement-1, and on return from
        // it to the end of the statement. The null guard is defensive only, and must not become an empty
        // else that reads as licensed: §2023:14.9.34.2 prints the AT END line unbracketed, so the phrase is required
        // and COBOL1850 (SortBinder.BindReturn → StatementPhraseRules.ScreenOmittedRequiredPhrase) rejects the
        // program before codegen. An empty arm here is exactly the wrong answer: control
        // falling through onto a record area the same rule leaves undefined.
        var atEnd = b.Block(rt.AtEnd is { } at ? statements.EmitStatementList(at).Statements : []);
        return [declaration, b.If(returned, record, atEnd)];
    }
}
