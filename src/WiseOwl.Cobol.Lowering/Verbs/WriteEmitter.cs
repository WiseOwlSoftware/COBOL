// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>
/// Emits the sequential WRITE (ISO §2023:14.9.51), with its ADVANCING and LINAGE positioning, and REWRITE (§2023:14.9.35).
/// One of the parts <see cref="SequentialIoEmitter"/> composes (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class WriteEmitter(EmitContext ctx, NumericRenderer num, MoveEmitter move, IStatementSink statements, DebugTriggerEmitter debug, SequentialIoEmitter io)
{

    /// <summary>WRITE record [FROM x] (ISO §2023:14.9.51): a FROM operand first MOVEs into the record area,
    /// then the record's character image is written (plain, or with print-control advancing).</summary>
    public ImmutableArray<EmitStmt> EmitWrite(BoundWrite wr)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = ctx.RequiredTree("an input-output statement").Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        if (wr.Unsupported is { } u) { body.Add(LoudStmt(b, u)); body.AddRange(debug.LandBeforeIo()); return body.ToImmutable(); }
        if (wr.FromMove is { } fromMove) body.AddRange(io.FromMove(b, wr.File, move.Emit(fromMove)));   // §2023:14.9.51.4 GR5a — the BOUND implicit MOVE
        body.AddRange(debug.LandBeforeIo());   // X3.23-1985 USE FOR DEBUGGING general rule 5 a / 6 a: after the FROM move, before the I-O (docs/CONTROL_FLOW_DESIGN.md D20)
        var name = FileOperands.Key(ctx, b, wr.File);
        var image = io.Released.SentRecordImage(wr.File, wr.Record);   // THE ONE record-area channel (D-WRT1)
        // ⛔ ONE CALL FOR EVERY WRITE SHAPE. §2023:9.1.16/§2023:14.9.51.4 GR10-GR11 (P10 Step 8): the governed
        // WRITE — single locking releases the connector's prior lock, WITH LOCK locks the record written — and
        // both are ALL FILES rules, so the ADVANCING phrases are the statement's PRESENTATION shape and travel
        // as an argument, never as a choice of runtime entry. A dispatch by print-control shape would use
        // `WriteAdvancing`/`WriteBeforeAndAfter`, which have no lock or RETRY
        // parameter, so `WRITE R AFTER ADVANCING 1 LINE WITH LOCK RETRY 5 TIMES` — one legal statement of
        // §2023:14.9.51.2's Format 1, which prints the ADVANCING phrase, the retry-phrase and the WITH LOCK bracket
        // together — would silently drop both phrases. UNCONDITIONAL: the decision is made where the OPEN's own
        // SHARING phrase is visible (§2023:9.1.15), and the runtime body governs every connector.
        // Status lands on the connector either way.
        var (retryKind, retryAmount) = io.Retry(b, wr.Retry);
        EmitExpr Length() => io.VaryingLength(b, wr.File) ?? b.Constant(Int, -1);
        // §2023:14.9.51.4 GR4 — the released record is also available as a record of the other files of a SAME RECORD AREA
        // clause: held in a local so the statement and the store after it see the SAME record.
        body.AddRange(io.Released.BeginReleasedRecord(wr.File, wr.Record, ref image, out var released));
        // §2023:14.9.51.4 GR21 / GR22 key the line sequential strip, fill and character set on RECORD-NAME-1's category,
        // so the statement carries it. The image sent is record-name-1's own on a line sequential
        // file (FileModel.TransfersPastRecord is false for it), so the category is the Place's.
        // A file with no record description entry translates the record by the entry of this WRITE's FROM operand (§2002:13.16.22.3 GR2 c2).
        body.AddRange(io.Registration.NameOperandEntry(b, wr.File, wr.FormatEntry, writes: true));
        var write = RuntimeRefs.CobolFile.WriteShared;
        var types = write.Definition.ParameterTypes;
        var extents = io.Released.SentExtents(wr.Record);
        int entry = io.Registration.NamedRecordEntry(wr.File, wr.Record, wr.FilePhrase) ?? RecordFormat.BySelectWhen;
        body.Add(b.Do(b.Call(write, null, name, image, Length(),
            FileOperands.EnumArg(b, write, 3, FileOperands.Lock(wr.Lock)), FileOperands.EnumArg(b, write, 4, retryKind), retryAmount,
            io.Registration.LinageArg(b, wr.File), AdvanceArg(b, wr),
            extents ?? b.Constant(types[8], null),
            b.Constant(types[9], FileModel.IsNationalRecord(wr.Record.Item)), b.Constant(types[10], entry))));
        body.AddRange(io.Released.EndReleasedRecord(wr.File, wr.Record, released, Length()));
        // The §2023:9.1.14 status SNAPSHOT for a --permissive INVALID KEY phrase. Taken HERE, before
        // the FILE STATUS store and the USE hook, for the same reason the end-of-page flag is read in the `if`
        // header below: a declarative or a phrase body may operate on this same connector and move its status.
        // It reads the CONNECTOR rather than capturing the entry's return value — that is exactly what §2023:9.1.14
        // means by "the I-O status of the file connector associated with the statement", and it keeps the
        // snapshot independent of which runtime entry the write rendered. Emitted ONLY when the forbidden phrase
        // is present, so the legal Format-1 WRITE renders byte-for-byte as before.
        // ⛔ THE END-OF-PAGE PHRASES NEED THE SAME SNAPSHOT, AND FOR A STRONGER REASON: they are
        // guarded on SUCCESSFUL COMPLETION. §2023:14.9.51.4 GR27 — "When an end-of-page condition occurs, the WRITE
        // statement is successful and then the following actions take place" — and GR28 — "If, during the
        // SUCCESSFUL EXECUTION of a WRITE statement with the NOT END-OF-PAGE phrase, the end-of-page condition
        // does not occur, then ... control is transferred to imperative-statement-2" — so an UNSUCCESSFUL write
        // runs neither phrase. Without the guard the NOT arm runs on every unsuccessful write of a LINAGE file:
        // a '48' write to a closed file, a '71' bad line-sequential character, and — the case that made it
        // observable — the '90' LINAGE value-rule violation, on which the connector's per-write end-of-page flag
        // is not even the failed write's own.
        Local? wst = null;
        if (wr.InvalidKey is not null || wr.AtEop is not null || wr.NotAtEop is not null)
        {
            wst = b.NewLocal(ctx.Names.Next(NameStems.WriteStatus), new PrimitiveType(Primitive.String));
            body.Add(b.LocalDecl(wst, b.Call(RuntimeRefs.CobolFile.Status, null, name)));
        }
        if (io.EmitStoreFileStatus(wr.File) is { } statusStore) body.Add(statusStore);
        // invalidKeyHandled stays FALSE even with the phrase present: §2023:9.1.14 item 2 suppresses exception
        // processing only "if the invalid key condition exists", and on a sequential organization it never can
        // (§2023:9.1.13.5 items 1–4 all name a relative or indexed file), so every unsuccessful status here is a
        // §2023:9.1.14 final-rule item 1 completion that the declarative must still see.
        // The END-OF-PAGE phrase travels as the hook's condition-phrase flag: §2023:14.9.51.4 GR27 c)/d) run the
        // exception-checking PERFORM's WHEN or the USE declarative for GR27 a)'s EC-I-O-EOP / -OVERFLOW only
        // "If the END-OF-PAGE phrase is not specified". NOT END-OF-PAGE alone does not count —
        // it is GR28's arm for the ABSENCE of the condition.
        body.AddRange(io.EmitUseHook(wr.File, "WRITE", out var hook, atEndHandled: wr.AtEop is not null));
        // END-OF-PAGE branches (ISO §2023:14.9.51.4 GR27b/GR28): an end-of-page WRITE is SUCCESSFUL — the branch runs
        // after the status store and the hook (which sets GR27 a)'s condition and, with the phrase present,
        // dispatches nothing). The flag is read in the
        // `if` HEADER before either body runs: a branch body may WRITE the same file again (SQ208M's footing loop
        // inside the AT phrase), which clobbers the connector's per-write flag. The `__wst[0] == '0'` guard is
        // GR27/GR28's "successful" — see the snapshot above.
        if (wr.AtEop is not null || wr.NotAtEop is not null)
        {
            var success = IoStatusClass.Successful(b, b.Load(b.LocalAt(wst!)));
            var atEnd = b.Block(wr.AtEop is { } at ? statements.EmitStatementList(at).Statements : []);
            var notEnd = wr.NotAtEop is { } not
                ? b.Block(b.If(IoStatusClass.Successful(b, b.Load(b.LocalAt(wst!))), b.Block(ConditionalPhrase.Not(b, statements, not, new NotPhraseNodes(null, false, hook.NotPhraseGate)))))
                : null;
            body.Add(b.If(b.Logical(LogicalOp.AndAlso, success, b.Call(RuntimeRefs.CobolFile.EndOfPage, null, name)), atEnd, notEnd));
        }
        // The forbidden-but-tolerated INVALID KEY pair, through THE ONE §2023:9.1.14 renderer the keyed arm uses.
        // Last, after the END-OF-PAGE branches: both are end-of-statement phrase transfers, and GR27b's EOP
        // imperative belongs to the WRITE's own general rules while §2023:9.1.14 is the outer transfer contract.
        if (wst is not null) body.AddRange(io.InvalidPhrase(b, wst, wr.InvalidKey, hook));
        return body.ToImmutable();
    }

    /// <summary>The ADVANCING phrase of ONE WRITE statement as the runtime's <c>WriteAdvance</c> descriptor
    /// (ISO §2023:14.9.51.2 Format 1 — the print-control bracket). TWO shapes, one argument: no phrase; or the one
    /// phrase, whose <c>-1</c> line count is ADVANCING PAGE and whose kind is the §2023:14.9.51.4 GR25 e)/f)
    /// PLACEMENT the binder already decided. ⛔ There was a third arm for COBOL-2023's combined form carrying a
    /// SECOND amount; §2023:14.9.51.2 prints one operand and GR25 a) defines one advance, so the combination is a
    /// placement (present, then advance) and renders through the Before arm.</summary>
    private EmitExpr AdvanceArg(EmitBuilder b, BoundWrite wr) =>
        wr.Advancing is { } adv
            ? b.New(RuntimeRefs.WriteAdvance.New, b.Constant(RuntimeRefs.Types.WriteAdvanceKind, (int)(adv.Before ? WriteAdvanceKind.Before : WriteAdvanceKind.After)),
                adv.Page ? b.Constant(Int, -1) : LinesExpr(b, adv.Lines!))
            : b.Call(RuntimeRefs.WriteAdvance.get_None, null);

    /// <summary>The record-length argument of a sequential-organization REWRITE — §2023:13.18.43.4 GR13's number of
    /// bytes in the record, which §2023:14.9.35.4 GR16 (record sequential: '44' unless it EQUALS the replaced record's)
    /// and GR17 b)/c) (line sequential: '44' when greater, space-filled when less) compare. The DEPENDING item's
    /// content when the file has one (GR13 a)); on a FIXED-length file the byte size of record-name-1 itself
    /// (GR13 b)), a compile-time constant in the same byte basis that sizes the file's records
    /// (<see cref="FileModel.RecordWidth"/> is the widest of these) — the runtime's −1 on a fixed file means the
    /// WRITE's whole-record-area rule, which is exactly what a shorter record-name-1 must NOT get here, and an image's character count is not a byte count for every record shape (a pointer-class
    /// record sends no character image); and −1 on a variable-length file without DEPENDING, whose image is the
    /// record at its current length (GR13 b)/c)).
    /// <para>⛔ A VARIABLE-LENGTH record-name-1 in a FIXED-length file (D-FRA (vi), <see cref="FileModel.FixedFormRecords"/>)
    /// is the size it occupies in the fixed form — every member at its maximum, <see cref="RecordLayout.MaxRecordSize"/>
    /// (the sum §2023:13.18.43.4 GR8b states) — never <see cref="RecordLayout.PhysicalWidth"/>, which is only the record's FIXED run:
    /// a REWRITE of a record that exactly fills the file's integer-1 bytes would be refused '44' as "3 bytes".</para>
    /// <para>⛔ BEFORE 2002 A FIXED-LENGTH FILE'S RECORD IS integer-1 POSITIONS WHATEVER ITS DESCRIPTION (<see cref="DialectBehavior.FixedFileRewriteCountsFileRecordSize"/>, determination D-FIXED-REWRITE-SIZE): §1985:II.2.1.4.1
    /// lets the file process only its one record size, so §1985:VII.4.5.4 GR10's equality holds for a shorter description and the
    /// length is the runtime's −1, the file's fixed record width, which pads the image as WRITE does; from 2002 a record is its
    /// description's size (§2002:13.16.41.3 GR3) and the length is that size.</para>
    /// <para>⛔ THE FILE PHRASE'S IMPLICIT RECORD IS COUNTED BY ITS OWN BYTES, never as a record of the file
    /// (<paramref name="implicitRecord"/>, <see cref="IsImplicitRecord"/>). §2023:14.9.35.4 GR9 makes <c>REWRITE FILE file-name-1 FROM
    /// x</c> the REWRITE of implicit-record-1, which has the description of identifier-1, the class, category, usage and length of
    /// a function's returned value (GR9 a)) or literal-1's (GR9 c)); GR16 and GR17 b)/c) then compare "the number of bytes in the
    /// data item referenced by identifier-1" or "the runtime representation of literal-1" (§2002:14.8.33.3 GR8 and GR16 the same).
    /// That count is the image the statement sends, at the item's CURRENT length where it has one: a function's returned value
    /// (§2023:15.4), a reference-modified item (§2023:8.4.3.3.4 GR6), a dynamic-length item (§2023:8.5.1.10.4) and an OCCURS
    /// DEPENDING group (§2023:13.18.38.4 GR8) are held at run time, so the length is the sent image's own, read from the local
    /// the image is held in. The record-name arm's sizes above are a FILE RECORD's: the fixed form's maximum of a variable-length
    /// record is no size of a value held apart from the file, and sized so, a function's carrier counted its 32 767-position
    /// limit and every such REWRITE of a fixed-length file was refused '44' (kb/Work PB7272).</para></summary>
    private EmitExpr RewriteLengthArg(EmitBuilder b, BoundRewrite rw, Local? implicitRecord) =>
        io.VaryingLength(b, rw.File)
        ?? (implicitRecord is not null ? b.Call(RuntimeRefs.String.get_Length, b.Load(b.LocalAt(implicitRecord)))
        : b.Constant(Int, rw.File.RecordSizeVaries || !DialectBehaviors.IsActive(DialectBehavior.FixedFileRewriteCountsFileRecordSize, ctx.Data.DialectLevel) ? -1
            : RecordLayout.IsVariableLengthRecord(rw.Record.Item) ? RecordLayout.MaxRecordSize(rw.Record.Item)
            : RecordLayout.PhysicalWidth(rw.Record.Item)));

    /// <summary>Is the record of this REWRITE the FILE phrase's implicit-record-1 (§2023:14.9.35.4 GR9) — identifier-1 or literal-1
    /// under its own description — rather than a record description entry of the file? An identifier-1 that IS one of the file's
    /// records (<c>REWRITE FILE F FROM R</c>) is that record, sized as record-name-1 is.</summary>
    private static bool IsImplicitRecord(BoundRewrite rw) => rw.FilePhrase && !rw.File.HoldsRecord(rw.Record.Item);

    public ImmutableArray<EmitStmt> EmitRewrite(BoundRewrite rw)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = ctx.RequiredTree("an input-output statement").Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        if (rw.Unsupported is { } u) { body.Add(LoudStmt(b, u)); body.AddRange(debug.LandBeforeIo()); return body.ToImmutable(); }
        if (rw.FromMove is { } fromMove) body.AddRange(io.FromMove(b, rw.File, move.Emit(fromMove)));   // §2023:14.9.35.4 GR7a — the BOUND implicit MOVE
        body.AddRange(debug.LandBeforeIo());   // X3.23-1985 USE FOR DEBUGGING general rule 5 a / 6 a: after the FROM move, before the I-O (docs/CONTROL_FLOW_DESIGN.md D20)
        var image = io.Released.SentRecordImage(rw.File, rw.Record);   // THE ONE record-area channel (D-WRT1)
        // §2023:9.1.16/§2023:14.9.35.4 GR11-GR12 (P10 Step 8): EVERY sequential REWRITE routes through the governed
        // runtime entry — the pre-operation conflict check on the last-read record (51 leaves the record unrewritten)
        // and the GR12 lock discipline. Unconditional, and the runtime body governs every
        // connector, opted in or not. The status lands on the connector either way.
        var (retryKind, retryAmount) = io.Retry(b, rw.Retry);
        // §2023:14.9.35.4 GR6 — the released record is also available as a record of the other files of a SAME RECORD AREA
        // clause: held in a local so the statement and the store after it see the SAME record.
        body.AddRange(io.Released.BeginReleasedRecord(rw.File, rw.Record, ref image, out var released));
        // GR9 / GR16: the FILE phrase's implicit record is counted by the image sent, so the image is held once (the released
        // record's local when there is one) and its length read from it (RewriteLengthArg).
        Local? implicitRecord = null;
        if (IsImplicitRecord(rw))
        {
            if (released is null)
            {
                var held = b.NewLocal(ctx.Names.Next(NameStems.RewriteImplicitRecord), new PrimitiveType(Primitive.String));
                body.Add(b.LocalDecl(held, image));
                image = b.Load(b.LocalAt(held));
                implicitRecord = held;
            }
            else implicitRecord = released;
        }
        EmitExpr Length() => RewriteLengthArg(b, rw, implicitRecord);
        // §2023:14.9.35.4 GR17c's space fill keys on record-name-1's category, carried by the statement.
        // A file with no record description entry translates the record by the entry of this REWRITE's FROM operand (§2002:13.16.22.3 GR2 c2).
        body.AddRange(io.Registration.NameOperandEntry(b, rw.File, rw.FormatEntry, writes: true));
        var name = FileOperands.Key(ctx, b, rw.File);
        var rewrite = RuntimeRefs.CobolFile.RewriteShared;
        var types = rewrite.Definition.ParameterTypes;
        var extents = io.Released.SentExtents(rw.Record);
        int entry = io.Registration.NamedRecordEntry(rw.File, rw.Record, rw.FilePhrase) ?? RecordFormat.BySelectWhen;
        body.Add(b.Do(b.Call(rewrite, null, name, image, Length(),
            FileOperands.EnumArg(b, rewrite, 3, FileOperands.Lock(rw.Lock)), FileOperands.EnumArg(b, rewrite, 4, retryKind), retryAmount,
            extents ?? b.Constant(types[6], null),
            b.Constant(types[7], FileModel.IsNationalRecord(rw.Record.Item)), b.Constant(types[8], entry))));
        body.AddRange(io.Released.EndReleasedRecord(rw.File, rw.Record, released, Length()));
        // The §2023:9.1.14 status snapshot for a --permissive INVALID KEY phrase, taken before the status store and
        // the USE hook — the WRITE arm above carries the full reasoning.
        Local? rst = null;
        if (rw.InvalidKey is not null)
        {
            rst = b.NewLocal(ctx.Names.Next(NameStems.RewriteStatus), new PrimitiveType(Primitive.String));
            body.Add(b.LocalDecl(rst, b.Call(RuntimeRefs.CobolFile.Status, null, name)));
        }
        if (io.EmitStoreFileStatus(rw.File) is { } statusStore) body.Add(statusStore);
        body.AddRange(io.EmitUseHook(rw.File, "REWRITE", out var hook));   // invalidKeyHandled stays false: no '2x' status is reachable here (§2023:9.1.13.5)
        if (rst is not null) body.AddRange(io.InvalidPhrase(b, rst, rw.InvalidKey, hook));
        return body.ToImmutable();
    }

    /// <summary>The <c>int</c> of an ADVANCING line count (a literal or a numeric data-name), narrowed only through the saturating <c>CobolNum.Position32</c>, at compile time for
    /// a literal and at run time for an identifier (<see cref="NumericRenderer.HostInt32Node"/>): a cast wrapped
    /// a 10-digit count, and a literal past <c>int</c> was CS0221. A count past the carrier advances
    /// 2,147,483,647 lines — docs/CONFORMANCE.md §3 "Integer operands and host carriers".</summary>
    private EmitExpr LinesExpr(EmitBuilder b, BoundOperand lines) => lines switch
    {
        BoundNumericLiteral n => b.Constant(Int, CobolNum.Position32(CobolNum.IntegerLiteralValue(n.Text))),
        BoundOperandError e => new NumNodes(b).Loud(Int, e.Feature),
        // An integer identifier (§2023:14.9.51.3 SR14 — identifier-2 an integer data item) reads by VALUE through the ONE integer
        // landing (a raw read mis-counts a P-scaled item).
        _ => NumericRenderer.HostInt32Node(num.AsNum(lines, ReceiverContext.None)),
    };

    private static readonly PrimitiveType Int = new(Primitive.Int32);
}
