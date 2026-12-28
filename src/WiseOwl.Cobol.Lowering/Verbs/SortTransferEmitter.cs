// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The implicit input-output of a SORT's or MERGE's USING and GIVING phrases (ISO §2023:14.9.40.4 GR12, GR15; §2023:14.9.24.4 GR7, GR12), as emit-tree nodes. Each OPEN, READ, WRITE
/// and CLOSE goes through the same runtime file verb as the statement a program writes (the rules' "as if") so FILE STATUS and the USE declaratives apply to it as to the explicit
/// one. What an unsuccessful status then does to the SORT or MERGE is one table (<see cref="RuleFor"/>), read after the applicable USE procedure has run.
/// </summary>
internal sealed class SortTransferEmitter(EmitContext ctx, PlaceTable places, SequentialIoEmitter seqIo, NumericStoreEmitter numericStore, EcState ecState)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    private EmitBuilder B => ctx.RequiredTree("an input-output statement").Builder;

    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("a SORT's or MERGE's implicit transfer is emitted where no unit tree is open");

    /// <summary>The connector key of <paramref name="file"/>, the store's name for a sort-merge file.</summary>
    private EmitExpr Key(FileModel file) => FileOperands.Key(ctx, B, file);

    private EmitExpr Status(FileModel file) => B.Call(RuntimeRefs.CobolFile.Status, null, Key(file));

    /// <summary>The implicit USING transfer for one input file (SORT GR12 / MERGE GR7): OPEN INPUT, READ-loop
    /// releasing each record, through the ordinary runtime file verbs so status and declaratives
    /// behave exactly as for explicit I/O; the closing CLOSE is <see cref="EmitInputClose"/>. The loop ends on AT END or any unsuccessful read (a missing
    /// file's failed OPEN makes the first READ unsuccessful, never a spin). Each of the three as-if statements
    /// stores its own status and offers it to its own USE hook; the file's FILE STATUS item then
    /// holds the final (CLOSE) status, the only value visible after the statement.</summary>
    public ImmutableArray<EmitStmt> EmitInputFile(FileModel input, FileModel sdFile, SortVaryingInfo? varying, Transfer tx)
    {
        var b = B;
        var transfer = ImmutableArray.CreateBuilder<EmitStmt>();
        int sdWidth = sdFile.RecordWidth;
        var tmp = b.NewLocal(ctx.Names.Next(NameStems.SortRecord), Str);
        var loopEnd = b.NewLabel(ctx.Names.Next(NameStems.SortInputEnd));
        bool leftEarly = false;
        // ISO §2023:14.9.40.4 GR12a / §2023:14.9.24.4 GR7a, the SHARING phrase of the as-if OPEN is conditional on the
        // file control entry: "If the file-control entry for the file has a SHARING clause with the ALL phrase,
        // the initiation is performed as if an OPEN statement with the INPUT phrase and the SHARING WITH READ
        // ONLY phrase had been executed; otherwise, the initiation is performed as if an OPEN statement with the
        // INPUT phrase and WITHOUT a SHARING phrase is executed." The condition is a compile-time fact, so it is
        // decided here and never re-derived in the runtime.
        transfer.AddRange(EmitImplicitOpen(sdFile, input, FileOpenMode.Input,
            input.Sharing == FileSharing.AllOther ? FileSharing.ReadOnly : null,
            "implicit OPEN INPUT (ISO §2023:14.9.40.4 GR12a / §2023:14.9.24.4 GR7a)", TransferIo.UsingOpen, tx));
        // §2023:14.9.40.4 GR12b / §2023:14.9.24.4 GR7b: "Each record is obtained as if a READ statement with the NEXT
        // phrase, the IGNORING LOCK phrase, and the AT END phrase had been executed." An IGNORING LOCK read is a
        // governed read (§2023:14.9.30.4 GR12 is what suppresses the GR9 conflict), so it renders the one governed
        // Format-1 entry with `ignoringLock: true`, never an ungoverned one, which would answer '51' against
        // another connector's lock and truncate the transfer, and which could not see the sharing mode the
        // implicit OPEN established anyway (§2023:9.1.15). §2023:14.9.30.4 GR11c still sets the AUTOMATIC lock
        // through it. The "false" is §2023:14.9.30.4 GR19's NEXT: this retrieval is the forward walk of §2023:14.9.43.4
        // ("the records … are transferred … in the order in which they are made available"), never a
        // statement-written direction, this loop renders no READ statement of the program's.
        var read = RuntimeRefs.CobolFile.ReadShared;
        var types = read.Definition.ParameterTypes;
        var retrieved = IoStatusClass.Successful(b, b.Call(read, null, Key(input), b.Constant(types[1], false), FileOperands.EnumArg(b, read, 2, FileRecordLock.None),
            b.Constant(types[3], false), b.Constant(types[4], true), FileOperands.EnumArg(b, read, 5, FileRetryKind.None), b.Constant(types[6], 0L),
            b.OutDeclaration(tmp)));
        var each = b.Block(Each());
        ImmutableArray<EmitStmt> Each()
        {
            var record = ImmutableArray.CreateBuilder<EmitStmt>();
            // §2023:9.1.13.6 item 4 b) applies to the as-if READ exactly as to a READ statement: a file
            // whose record is variable in length by OCCURS DEPENDING ON lands the record in its record area, which an
            // implicit READ is free to do (GR12's closing paragraph only forbids a USE procedure from touching it),
            // so the DEPENDING ON item has a value to judge, and a count that makes the record too long ends the
            // retrieval with '34'. The loop's exit then reads that status as the as-if READ's, and §2023:9.1.13.1's fatal
            // default (the one table, RuleFor) terminates the statement. A file with no such record pays nothing.
            record.AddRange(seqIo.Read.EmitRecordLanding(input, b.Load(b.LocalAt(tmp)), new ReadEmitter.ReadVerdict.EndTransfer(loopEnd), out leftEarly, onlyWhenJudged: true));
            // §2023:14.9.30.4 GR25: a sequential READ of a RELATIVE file MOVEs the relative record number of the record made
            // available into the RELATIVE KEY data item, and the as-if READ NEXT does the same (after the
            // statement the item is undefined, §2023:14.9.40.4 GR12c, so the per-record store is within the rule).
            record.AddRange(seqIo.Read.EmitRelativeKeyStore(input));
            // A successful as-if READ is a READ too. §2023:9.1.13.1 sets the I-O status "during the
            // execution of a CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE statement", §2023:12.4.5.8.4 GR1
            // carries it into the FILE STATUS item, and "Any I-O status associated with an unsuccessful completion or
            // a nonzero successful completion is associated with an exception condition", so a '04' / '06' retrieval
            // is EC-I-O-WARNING, which the explicit READ offers to its hook on its success arm.
            record.AddRange(EmitSuccessfulTransfer(input, () => Status(input), TransferIo.UsingRead, tx));
            // GR12 b) / MERGE GR7 b): a record READ larger than the SD's largest record, or, for a
            // variable-length SD, smaller than its smallest, is EC-SORT-MERGE-RELEASE, tested by the runtime
            // against the number of bytes in the record that is read (CobolFile.RecordReadLength), which the READ's own
            // truncation to the USING file's maximum (§2023:14.9.30.4 GR14) does not lower: SR5 / MERGE SR3 keep that maximum
            // within the SD's, so the truncated size could never fail the test (D-SMA). A fixed SD passes min 0. Fixed SD: the
            // short record (the CURRENT RECORD, not the image of the record area, which the READ has already filled by the area's own category,
            // §2023:14.9.30.4 GR15) space-fills right to the fixed length "beginning with the first character position after the last character in the
            // record", with the national space when the USING file's
            // own record description says so (§2023:14.9.40.4 GR7a / §2023:14.9.24.4 GR2a), else the alphanumeric one
            // (GR7 c) / GR2 c)); FileModel.ShortRecordFillNational is the one test; varying SD:
            // each record releases at the size it was READ (GR12b; Read pads the area). The varying arm releases
            // the CURRENT RECORD itself (RecordArea.CurrentRecord, the record as the as-if READ obtained it, truncated to
            // the USING file's maximum, and whole when a variable-length record reaches past
            // the character area, determination D-FRA). Either arm releases it with its division (TransferRecord, D-FRA (v)): the
            // extent table it was read with, the places the fixed form of a file of fixed-length records gives the items, or, from a file that keeps
            // neither, the places the take step of the READ finds them at (CobolSort.UsingRecord); the fill of the fixed arm stands past the last item. So a variable-length record crosses the sort exactly as it crossed the file.
            var (min, max) = ReleaseReturnEmitter.RecordRange(varying, sdWidth);
            var release = RuntimeRefs.CobolSort.Release;
            EmitExpr Current() => RecordLayouts(input) is { Length: > 0 } layouts
                ? b.Call(RuntimeRefs.CobolSort.UsingRecord, null, Key(input), b.ArrayInit(RuntimeRefs.Types.CobolContiguousLayout, layouts), b.Constant(Flag, input.FixedFormRecords))
                : b.Call(RuntimeRefs.CobolFile.CurrentRecord, null, Key(input));
            EmitExpr Sent() => varying is not null ? Current()
                : b.Call(RuntimeRefs.CobolSort.FillTo, null, Current(), b.Constant(Int, sdWidth), ShortRecordFillNational(input, Current()));
            // A SD record that holds pointer or message-tag leaves: the file record carried each leaf as its
            // 8-position token, so the transfer decodes the record into the SD record area (undefined during a USING transfer,
            // the SD record being the sort's own) and releases the managed slots beside the image, as RELEASE does.
            EmitExpr slots = b.Omitted(release, 5);
            if (places.RecordArea(sdFile) is { } sdArea && ReleaseReturnEmitter.HoldsSlots(sdArea.Item))
            {
                record.Add(b.Commented(Tree.Places.WriteRecordAreaImage(sdArea, RecordAreaImage.ImageOf(b, b.Call(RuntimeRefs.CobolSort.FillTo, null, Current(), b.Constant(Int, sdWidth), ShortRecordFillNational(input, Current())))), $"USING record of '{input.DisplayName}' into SD record"));
                slots = Tree.Places.GroupLeaves(sdArea);
            }
            var readSize = b.Call(RuntimeRefs.CobolFile.RecordReadLength, null, Key(input));
            record.Add(b.Do(b.Call(release, null, Key(sdFile), Sent(), readSize, b.Constant(Int, min), b.Constant(Int, max), slots)));
            return record.ToImmutable();
        }
        // The record the loop retrieves is the loop's own: the out variable its condition declares.
        transfer.Add(b.While(retrieved, each));
        if (leftEarly) transfer.Add(b.Label(loopEnd));
        // Two as-if statements, two statuses, two hooks. The loop above exits only on an
        // unsuccessful retrieval, so the connector's status here is that retrieval's (the as-if READ of
        // §2023:14.9.40.4 GR12b / §2023:14.9.24.4 GR7b) and it is offered to the USE procedure before GR12 c) / GR7 c)'s
        // CLOSE overwrites it: "These implicit functions are performed such that any applicable USE procedures are
        // executed" (GR12's closing paragraph), and §2023:14.9.49.4 GR6 runs the procedures "upon the unsuccessful
        // execution of an input-output operation unless an AT END or INVALID KEY phrase takes precedence". The
        // as-if READ carries the AT END phrase, so the at end condition ('10') is the one status its hook passes
        // over (atEndHandled): a '30', or the '47' GR2 of §2023:14.9.30.4 gives a READ on a connector whose implicit
        // OPEN failed, reaches the declarative exactly as it would from an explicit READ. A single hook
        // after the CLOSE would read the CLOSE's status for both, and a failed retrieval followed by a successful
        // CLOSE ('00') would run no declarative at all.
        if (seqIo.EmitStoreFileStatus(input) is { } statusStore) transfer.Add(statusStore);
        // '14', the at end condition of a relative record number the RELATIVE KEY item cannot hold (§2023:9.1.13.4 GR2), leaves records unread.
        if (places.RelativeKeyOf(input) is not null) transfer.Add(b.Do(b.Call(RuntimeRefs.CobolSort.UsingEnded, null, Key(sdFile), Key(input))));
        transfer.AddRange(EmitTransferHook(input, Status(input), TransferIo.UsingRead, tx, atEndHandled: true));
        return transfer.ToImmutable();
    }

    /// <summary>The layouts of the record descriptions of <paramref name="file"/> that hold items of varying length, in the order they are written: what divides one of its
    /// records where the medium keeps no extent table (determination D-FRA (vi)).</summary>
    private ImmutableArray<EmitExpr> RecordLayouts(FileModel file) =>
        [.. file.Records.Where(r => r.IsGroup && RecordLayout.IsVariableLengthRecord(r)).Select(places.Of).OfType<Place>().Select(Tree.Places.ContiguousLayout)];

    /// <summary>Whether the short-record fill of a SORT/MERGE transfer into <paramref name="file"/> is national (§2023:14.9.40.4 GR7, GR16; §2023:14.9.24.4 GR2, GR13): a constant
    /// where the file's one record description decides it (arm a; <c>FileModel.ShortRecordFillNational</c>), and the run-time answer where its several entries (arm b) carry
    /// SELECT WHEN clauses and "the rules of the SELECT WHEN clause are applied to the record to select its description" (<c>CobolFile.SelectedRecordIsNational</c>).</summary>
    private EmitExpr ShortRecordFillNational(FileModel file, EmitExpr record) =>
        file.SelectsRecordEntry && file.WrittenRecords.Count() > 1
            ? B.Call(RuntimeRefs.CobolFile.SelectedRecordIsNational, null, Key(file), record)
            : B.Constant(Flag, file.ShortRecordFillNational);

    /// <summary>The as-if CLOSE that ends one USING file's processing (SORT GR12 c) / MERGE GR7 c)): its own step so
    /// MERGE can place it after the output procedure, and offered to its own USE hook.</summary>
    public ImmutableArray<EmitStmt> EmitInputClose(FileModel input, Transfer tx) =>
        // The as-if CLOSE is the one CLOSE an explicit CLOSE is (OpenCloseEmitter.EmitCloseStatement), offered to the
        // transfer's own hook: no AT END phrase exists on a CLOSE, so nothing takes precedence over its declarative.
        seqIo.OpenClose.EmitCloseStatement(input, BoundCloseKind.Normal,
            useProcedures: () => EmitTransferHook(input, Status(input), TransferIo.UsingClose, tx));

    /// <summary>The implicit GIVING transfer for one output file (SORT GR15 / MERGE GR12): REWIND the return
    /// cursor (each file receives the full result), OPEN OUTPUT, RETURN→WRITE loop, CLOSE. A fixed-length GIVING
    /// file space-fills a shorter returned record to its record width (§2023:14.9.40.4 GR16 / §2023:14.9.24.4 GR13, national
    /// or alphanumeric space by <see cref="FileModel.ShortRecordFillNational"/>); a relative GIVING
    /// file's records are relative records 1..n (GR15 b) and an indexed one takes the same governed WRITE in the
    /// sort's order (SR9 makes that the prime-key order), every organization goes through the one runtime file
    /// facade.</summary>
    public ImmutableArray<EmitStmt> EmitGivingFile(FileModel output, FileModel sdFile, Transfer tx)
    {
        var b = B;
        var transfer = ImmutableArray.CreateBuilder<EmitStmt>();
        var tmp = b.NewLocal(ctx.Names.Next(NameStems.SortRecord), RuntimeRefs.Types.TransferRecord);
        transfer.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.Rewind, null, Key(sdFile))), "each GIVING file receives the FULL result (GR15 / MERGE GR12)"));
        // ISO §2023:14.9.40.4 GR15a / §2023:14.9.24.4 GR12a, unconditional, unlike the USING arm: "The initiation is
        // performed as if an OPEN statement with the OUTPUT and SHARING WITH NO OTHER phrases had been executed."
        // §2023:9.1.15 GR1 is what that buys: "The sharing with no other mode specifies exclusive access to a physical
        // file".
        // MERGE GR12 a)'s "processing for the file connector that caused the exception condition is bypassed"
        // skips this file's WRITE loop and CLOSE and goes on to the next file-name-4.
        tx.BypassLabel = b.NewLabel(ctx.Names.Next(NameStems.SortBypass));
        tx.Bypassed = false;
        transfer.AddRange(EmitImplicitOpen(sdFile, output, FileOpenMode.Output, FileSharing.NoOther,
            "implicit OPEN OUTPUT (ISO §2023:14.9.40.4 GR15a / §2023:14.9.24.4 GR12a)", TransferIo.GivingOpen, tx));
        // A relative GIVING file's key sequence is 1..n (§2023:14.9.40.4 GR15b / §2023:14.9.24.4 GR12b): "the relative key data
        // item for the first record returned has the value 1; for the second record returned, the value 2; etc." Under
        // sequential access the connector numbers the records itself (§2023:14.9.51.4 GR29a); under DYNAMIC access the
        // as-if WRITE names its slot through the RELATIVE KEY item (GR29 b)), so the running count is stored there and
        // handed to the connector. RANDOM is barred (§2023:12.4.5.5.2 SR1).
        Local? rn = output.Organization == FileOrganization.Relative && output.AccessMode != FileAccessMode.Sequential
            ? b.NewLocal(ctx.Names.Next(NameStems.SortRecordNumber), Long) : null;
        if (rn is not null) transfer.Add(b.LocalDecl(rn, b.Constant(Long, 0L)));
        var loopEnd = b.NewLabel(ctx.Names.Next(NameStems.SortOutputEnd));
        var returned = b.Call(RuntimeRefs.CobolSort.Return, null, Key(sdFile), b.OutDeclaration(tmp));
        var each = b.Block(Each());
        ImmutableArray<EmitStmt> Each()
        {
            var record = ImmutableArray.CreateBuilder<EmitStmt>();
            if (rn is not null)
            {
                record.Add(b.Commented(b.Do(b.PostIncrement(rn)), "GR15 b) — the n-th record returned is relative record n"));
                if (places.RelativeKeyOf(output) is { } rknPlace)
                    record.AddRange(numericStore.StoreArith(rknPlace, new NumX(b.Load(b.LocalAt(rn)), 0), CobolRounding.Truncation));
                record.Add(b.Do(b.Call(RuntimeRefs.CobolFile.SetRelativeKey, null, Key(output), b.Load(b.LocalAt(rn)))));
            }
            // "Each record is written as if a WRITE statement without any optional phrases had been executed"
            // (GR15 b) / MERGE GR12 b): through the one governed WRITE entry, like every other emitted WRITE.
            // GR15 a) opens the file SHARING WITH NO OTHER, under which §2023:9.1.15 GR1 ignores
            // record locks, so the governed body's release/acquire discipline is vacuous here, but the routing
            // decision is not the emitter's to make, and the runtime is where the open mode is known.
            var ws = b.NewLocal(ctx.Names.Next(NameStems.SortWorkRecord), Str);
            // §2023:14.9.40.4 GR16 / §2023:14.9.24.4 GR13: "If the file referenced by file-name-3 [file-name-4]
            // contains only fixed-length records, any record in the file referenced by file-name-1 containing fewer
            // character positions than that fixed-length is space filled on the right to that fixed length … when that
            // record is returned to the file", with the national space when the GIVING file's own record description
            // says so (a)) and the alphanumeric one otherwise (c)), decided by FileModel.ShortRecordFillNational and
            // not by the connector's per-record-area national flag, which is the READ's GR15 test. A variable-length
            // file has no fixed length to fill to; a LINE SEQUENTIAL file's records are written without trailing
            // spaces (§2023:14.9.51.4 GR21), so the connector's own fit-and-trim owns its shape. Neither file keeps an extent
            // table, so a record that holds items of varying length takes the form those files hold it in (D-FRA (vi), (x)).
            // The record goes to a file of variable-length records as it was released, with its extent table (D-FRA (v)), or with the one
            // the descriptions give a record released without (CobolSort.GivingForm).
            bool line = output.Organization == FileOrganization.LineSequential, filled = !output.RecordSizeVaries && !line;
            record.Add(b.Commented(b.Do(b.Store(b.LocalAt(tmp), b.Call(RuntimeRefs.CobolSort.GivingForm, null, b.Load(b.LocalAt(tmp)),
                b.ArrayInit(RuntimeRefs.Types.CobolContiguousLayout, RecordLayouts(output)), b.ArrayInit(RuntimeRefs.Types.CobolContiguousLayout, RecordLayouts(sdFile)),
                b.Constant(Int, line ? -1 : filled ? output.RecordWidth : 0),
                filled ? ShortRecordFillNational(output, b.Load(b.LocalAt(tmp))) : b.Constant(Flag, false)))),
                "GR16 / MERGE GR13 — the form of the GIVING file"));
            var write = RuntimeRefs.CobolFile.WriteShared;
            var types = write.Definition.ParameterTypes;
            record.Add(b.Commented(b.LocalDecl(ws, b.Call(write, null, Key(output), b.Load(b.LocalAt(tmp)), b.Constant(types[2], -1),
                    FileOperands.EnumArg(b, write, 3, FileRecordLock.None), FileOperands.EnumArg(b, write, 4, FileRetryKind.None), b.Constant(types[5], 0L),
                    seqIo.Registration.LinageArg(b, output), b.Omitted(write, 7),
                    output.RecordAreaIsNational ? b.Constant(types[8], true) : b.Omitted(write, 8),
                    seqIo.Registration.TransferRecordEntry(output) is { } entry ? b.Constant(types[9], entry) : b.Omitted(write, 9), b.Omitted(write, 10))),
                "implicit WRITE without optional phrases (GR15b); no record-name-1 exists, so the GIVING area's own category (§2023:14.9.30.4 GR15)"));
            // Each as-if WRITE owes its own status store and its own hook (the GIVING twin of the
            // USING retrieval): GR15's closing paragraph performs the implicit functions "such that any
            // associated USE AFTER EXCEPTION/ERROR procedures are executed", and the write has no phrase that could
            // take precedence (§2023:14.9.49.4 GR6). §2023:9.1.13.1 sets the I-O status during the WRITE and §2023:12.4.5.8.4 GR1
            // carries it into the FILE STATUS item whether or not the write succeeded, as the explicit WRITE's store
            // does (a file with no FILE STATUS clause emits nothing). A single hook after the CLOSE would read the CLOSE's
            // status for every failed write; a successful write with a status that is not '00' is EC-I-O-WARNING.
            if (seqIo.EmitStoreFileStatus(output) is { } statusStore) record.Add(statusStore);
            EmitExpr Written() => b.Load(b.LocalAt(ws));
            // GR15 b): "After execution of the SORT statement, the content of the relative key data item indicates the last
            // record returned to the file", so the record number the connector assigned (or accepted) lands in the item
            // after every successful write (§2023:14.9.51.4 GR29a).
            if (output.Organization == FileOrganization.Relative)
                record.Add(b.If(IoStatusClass.Successful(b, Written()), b.Block(seqIo.Read.EmitRelativeKeyStore(output))));
            var failed = b.Block(Failed());
            ImmutableArray<EmitStmt> Failed()
            {
                var arm = ImmutableArray.CreateBuilder<EmitStmt>();
                arm.AddRange(EmitTransferUse(output, TransferIo.GivingWrite, tx, out var hook));
                // The as-if CLOSE replaces this WRITE's status in the FILE STATUS item, so a WRITE no USE procedure was told of is told to the statement's
                // store, which reports the records the file did not get (docs/conformance/3/D-LOST-RECORDS.md).
                arm.Add(b.If(b.Unary(UnaryOp.Not, b.Load(b.LocalAt(hook.Used!))),
                    b.Block(b.Do(b.Call(RuntimeRefs.CobolSort.GivingRefused, null, Key(sdFile), Key(output), Written(), b.Constant(Flag, output.FileStatusOperand is not null))))));
                // "On the first attempt to write outside the externally defined boundaries of the file, any USE
                // AFTER EXCEPTION procedure … is executed; if that USE procedure completes normally or if no such
                // USE procedure is specified, the processing of the file is terminated as in General rule 15c"
                // (MERGE GR12's paragraph: "as in General rule 12c"), the CLOSE below. The boundary is the one
                // write failure whose rule is specific, so it is tested before the general disposition (a '34' is
                // fatal by §2023:9.1.13.1's class, and would otherwise terminate the whole statement, or, with nothing
                // covering it, the run unit: this is the one rule that continues past a status nothing covers).
                arm.Add(b.Commented(b.If(IoStatusClass.WriteBoundary(b, Written), b.Block(b.Goto(loopEnd))), "GR15 / MERGE GR12 — terminated as in GR15c"));
                arm.AddRange(EmitDisposition(output, Written(), hook, TransferIo.GivingWrite, tx));
                return arm.ToImmutable();
            }
            record.Add(b.If(IoStatusClass.Unsuccessful(b, Written()), failed, SuccessfulTransferHook(output, Written, TransferIo.GivingWrite, tx)));
            return record.ToImmutable();
        }
        // The record the loop returns is the loop's own: the out variable its condition declares.
        transfer.Add(b.While(returned, each));
        transfer.Add(b.Label(loopEnd));
        // The as-if CLOSE (GR15 c) / MERGE GR12 c)): the one CLOSE (OpenCloseEmitter.EmitCloseStatement), with the transfer's hook.
        transfer.AddRange(seqIo.OpenClose.EmitCloseStatement(output, BoundCloseKind.Normal,
            useProcedures: () => EmitTransferHook(output, Status(output), TransferIo.GivingClose, tx)));
        if (tx.Bypassed) transfer.Add(b.Commented(b.Label(tx.BypassLabel), "MERGE GR12 a) — the bypassed file's processing ends here"));
        tx.BypassLabel = null;
        return transfer.ToImmutable();
    }

    /// <summary>The one implicit OPEN of SORT and MERGE: every <i>"as if an OPEN statement …"</i> initiation
    /// the standard writes, rendered with the SHARING phrase that rule names.
    /// <para>There are exactly four such rules and all four reach this method: §2023:14.9.40.4 GR12a and
    /// §2023:14.9.24.4 GR7a for the USING transfer, §2023:14.9.40.4 GR15a and §2023:14.9.24.4 GR12a for the GIVING
    /// transfer. (SORT and MERGE share <see cref="EmitInputFile"/> / <see cref="EmitGivingFile"/>, so the verb
    /// axis needs no arm of its own; a search of the standard for <c>"as if an OPEN statement"</c> returns those
    /// four occurrences and nothing else, so a fifth one would have exactly one place to land.)</para>
    /// <para><paramref name="sharing"/> <c>null</c> is the USING rule's <i>"without a SHARING phrase"</i> arm and
    /// is not the same as handing the phrase-bearing entry an override it would ignore. GR12 a) spells the
    /// difference out, <i>"The absence of the SHARING phrase means that the sharing mode is completely determined
    /// by the SHARING clause, if any, in the file control entry"</i>, and the phrase-bearing runtime entry also
    /// registers an otherwise-unregistered connector's record-locking posture, which for a phrase-less open would
    /// contradict §2023:14.9.27.4 GR23. So the null arm renders the plain mode-specific entry, exactly
    /// as an unphrased explicit OPEN does, and the non-null arm renders the same shared entry the explicit
    /// <c>OPEN … SHARING</c> renders.</para>
    /// <para>The FILE STATUS store belongs to the as-if OPEN as much as the sharing phrase does: §2023:9.1.13.1 sets
    /// the I-O status <i>"during the execution of a CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE
    /// statement and prior to the execution of … any applicable exception processing statements"</i> and
    /// §2023:12.4.5.8.4 GR1 updates the FILE STATUS item whenever the connector's I-O status is, so the USE procedure
    /// GR12 a) / GR15 a) invoke on the next line observes the status this open produced, a '61' among them. The
    /// value visible after the whole statement is still the implicit CLOSE's, which overwrites it.</para>
    /// <para>No RETRY and no NO REWIND: none of the four rules names either phrase, and §2023:14.7.9.3 GR4a makes
    /// the absent RETRY phrase "no further attempt".</para></summary>
    private ImmutableArray<EmitStmt> EmitImplicitOpen(FileModel sdFile, FileModel file, FileOpenMode mode, FileSharing? sharing, string ruleComment, TransferIo io, Transfer tx)
    {
        var b = B;
        // §2023:12.4.5.3 GR3 names SORT and MERGE beside OPEN, so the implicit open associates with the file the
        // element executing the SORT/MERGE names: its own ASSIGN specification and LINAGE operands.
        var (assign, dynamic) = seqIo.Registration.ExecutingAssignment(b, file);
        // "In the process of being opened" for the whole as-if OPEN, its USE procedure included: the run below stands inside EmitOpenScope's scope.
        var run = b.Block(Run());
        return seqIo.OpenClose.EmitOpenScope(file, mode, run);

        ImmutableArray<EmitStmt> Run()
        {
            var opened = ImmutableArray.CreateBuilder<EmitStmt>();
            if (sharing is { } sm)
            {
                var open = RuntimeRefs.CobolFile.OpenShared;
                opened.Add(b.Commented(b.Do(b.Call(open, null, Key(file), FileOperands.EnumArg(b, open, 1, mode), b.Constant(Flag, true),
                    FileOperands.EnumArg(b, open, 3, sm), FileOperands.EnumArg(b, open, 4, FileRetryKind.None), b.Constant(open.Definition.ParameterTypes[5], 0L),
                    FileOperands.EnumArg(b, open, 6, OpenTapePhrase.None), assign, b.Constant(Flag, dynamic), seqIo.Registration.LinageArg(b, file))), ruleComment));
            }
            else
            {
                var open = mode == FileOpenMode.Output ? RuntimeRefs.CobolFile.OpenOutput : RuntimeRefs.CobolFile.OpenInput;
                opened.Add(b.Commented(b.Do(b.Call(open, null, Key(file), assign, b.Constant(Flag, dynamic), seqIo.Registration.LinageArg(b, file))), ruleComment));
            }
            if (seqIo.EmitStoreFileStatus(file) is { } statusStore) opened.Add(statusStore);   // §2023:9.1.13.1 / §2023:12.4.5.8.4 GR1, before the declarative, not after it
            // §2023:14.9.40.4 GR9 a), c): a USING or GIVING file "is not in an open mode" when its phase terminates, so the SORT ends by closing one a
            // terminated transfer left open (CobolSort.Close). The MERGE rules have no such sentence (docs/conformance/3/D-SORT-IMPLICIT-TRANSFERS.md (d)).
            if (!tx.Merge) opened.Add(b.Do(b.Call(RuntimeRefs.CobolSort.TransferOpened, null, Key(sdFile), Key(file))));
            // A failed implicit OPEN reaches a USE declarative (GR12a / GR15a); one that does not complete normally
            // terminates the SORT/MERGE (§2023:14.9.40.4 GR17). A fatal status nothing covers then ends the run unit exactly
            // as the explicit OPEN's does (DOC-A.1-103, a missing non-OPTIONAL USING file), and
            // otherwise the verb's own rule disposes of the status, GR15's "If a fatal exception condition exists for
            // file-name-3 as a result of the implicit OPEN during file initiation, the SORT is terminated" among them.
            opened.AddRange(EmitTransferHook(file, Status(file), io, tx));
            return opened.ToImmutable();
        }
    }

    /// <summary>One SORT/MERGE statement's implicit-transfer emission state: the statement's end label (the
    /// landing of "the SORT/MERGE statement is terminated"), the verb, whether anything jumped to the label, and
    /// the current GIVING file's bypass label (MERGE GR12 a)).</summary>
    internal sealed class Transfer(LabelRef endLabel, bool merge)
    {
        /// <summary>The end label: the label the input-output hook's RESUME arm jumps to (<see cref="SequentialIoEmitter.EmitUseHook"/>), placed at the statement's end.</summary>
        public LabelRef EndLabel { get; } = endLabel;
        public bool Merge { get; } = merge;
        public bool Terminable { get; set; }
        public LabelRef? BypassLabel { get; set; }
        public bool Bypassed { get; set; }
    }

    /// <summary>The as-if input-output statements of the implicit transfers: every statement GR12/GR15 (SORT) and
    /// GR7/GR12 (MERGE) perform "such that any applicable USE procedures are executed".</summary>
    internal enum TransferIo { UsingOpen, UsingRead, UsingClose, GivingOpen, GivingWrite, GivingClose }

    /// <summary>What an as-if statement's unsuccessful I-O status does to the statement, after its USE procedure.</summary>
    internal enum Disposition { Continue, Terminate, Bypass }

    /// <summary>A transfer rule: the disposition of a fatal and of a nonfatal unsuccessful status, each split on
    /// whether an applicable USE procedure ran and completed normally. <paramref name="NotOpenStatus"/> is the one fatal status
    /// that continues whatever the cell says: the status the as-if statement has because the implicit OPEN left the
    /// connector unopened and the verb's rules went on "as if the exception did not exist".</summary>
    internal readonly record struct TransferRule(Disposition FatalCompleted, Disposition FatalOtherwise,
        Disposition NonfatalCompleted, Disposition NonfatalOtherwise, string? NotOpenStatus = null)
    {
        public bool NeedsCompletion => FatalCompleted != FatalOtherwise || NonfatalCompleted != NonfatalOtherwise;
    }

    /// <summary>The one table of the SORT/MERGE implicit-transfer termination rules. Every as-if
    /// statement of every transfer reads its disposition here, so the verb axis (SORT/MERGE) and the statement
    /// axis (OPEN/READ/WRITE/CLOSE × USING/GIVING) are one lookup, never an arm per call site
    /// (<c>SortTransferRuleDriftTests</c> pins that every cell is answered).
    /// <para><b>The default is §2023:9.1.13.1's.</b> A fatal status (3x/4x/7x, and 9x, which this implementation
    /// defines as fatal) is disposed of "after the execution of any applicable exception processing statement, or
    /// if none applies, after completion of the normal input-output control system error processing", and this
    /// implementation continues the run unit whenever the program can see the failure (DOC-A.1-103: a FILE STATUS
    /// clause, an applicable USE procedure, or checking enabled for the condition, the uncovered case ends the run unit
    /// before this table is read, <see cref="EmitDisposition"/>): "control is transferred to the end
    /// of the statement that produced the fatal exception condition unless the rules for that statement define other
    /// behavior". This table is that continuation's statement half. The statement that
    /// produced it is the SORT/MERGE, the as-if statement is not a statement of the program (§2023:14.9.33.4 GR2a.1),
    /// so the default fatal disposition is TERMINATE. §2023:14.6.13.1.3 GR2) ("If the executed statement is a MERGE or
    /// SORT statement, then the rules for those statements apply") puts these rules ahead of the run-unit
    /// termination §2023:14.6.13.1.3 GR5/7) would impose under checking, so the hook passes <c>__verbRule</c>. A
    /// nonfatal status continues (§2023:14.6.13.1.4: "execution continues as if the exception did not occur unless there
    /// are one or more specific rules").</para>
    /// <para><b>The specific rules</b>, each overriding the default for its own cell:</para>
    /// <list type="bullet">
    /// <item>SORT GIVING OPEN, §2023:14.9.40.4 GR15: "If a fatal exception condition exists for file-name-3 as a result
    ///   of the implicit OPEN during file initiation, the SORT is terminated" (the default, stated); the nonfatal
    ///   half continues with or without a USE procedure.</item>
    /// <item>SORT USING OPEN, §2023:14.9.40.4 GR12a: a nonfatal status continues "if there is an applicable USE
    ///   procedure that completes normally or if there is no applicable USE procedure"; GR12 b)'s "If a fatal
    ///   exception condition exists for file-name-1, the SORT is terminated" is the fatal half (determination:
    ///   file-name-1 is the sort file, which has no I-O status, so the sentence can only mean the USING file whose
    ///   processing the rule describes, GR12 b)'s own "at end condition exists for file-name-1" has the same slip;
    ///   the reading agrees with the default either way).</item>
    /// <item>MERGE USING OPEN, §2023:14.9.24.4 GR7a: "If a nonfatal exception condition exists as a result of the
    ///   execution of the implicit OPEN statement, the MERGE statement is terminated unless there is an applicable
    ///   USE procedure that completes normally".</item>
    /// <item>MERGE USING CLOSE, GR7's closing paragraph: a nonfatal CLOSE continues with a USE that completes
    ///   normally and with none.</item>
    /// <item>MERGE GIVING OPEN, §2023:14.9.24.4 GR12a: "If a fatal exception condition exists as a result of this
    ///   implicit OPEN statement and there is an applicable USE procedure that completes normally, processing for the
    ///   file connector that caused the exception condition is bypassed"; without one, the default.</item>
    /// <item>MERGE GIVING WRITE, §2023:14.9.24.4 GR12b: "If an exception condition exists as a result of this implicit
    ///   WRITE statement and there is an applicable USE procedure that completes normally, the MERGE continues
    ///   execution, otherwise the MERGE statement is terminated", fatal and nonfatal alike.</item>
    /// <item>GIVING CLOSE of both verbs, SORT GIVING WRITE, the status of a connector that is not open ('42', '48') continues.
    ///   Only an implicit OPEN whose exception the rules set aside leaves the loop with an unopened connector: §2023:14.9.24.4 GR12a
    ///   has it "processed as if the exception did not exist", and §2023:14.9.40.4 GR15 has "the SORT statement continues". Ending the
    ///   statement on the '42' or '48' that same exception causes would give it the effect the rule denies it, and the
    ///   other GIVING files would lose the records GR12 / GR15 write "on each file". (MERGE GIVING WRITE needs no such
    ///   cell: GR12b names every exception of the WRITE.) Any other fatal status keeps the default. The USING half
    ///   has none: with a file unread there is no complete result to go on to (§2023:14.9.40.4 GR12b ends the SORT in those words).</item>
    /// <item>The WRITE boundary ('24'/'34'), both verbs close the file (GR15 / MERGE GR12 closing paragraphs); it
    ///   is tested at the WRITE site before this table, because it is specific to one status value.</item>
    /// </list>
    /// <para>determination, "an exception condition exists" means an unsuccessful status (first character not
    /// '0'). A successful '0x' (an OPTIONAL file's '05', say) runs no USE procedure (§2023:14.9.49.4 GR6: "upon the
    /// unsuccessful execution") and leaves the connector usable, so it never terminates a transfer.</para>
    /// <para><b>COBOL-85</b> (<paramref name="editionYear"/> 85) has neither MERGE sentence that terminates on a nonfatal
    /// status (<see cref="DialectBehavior.MergeTerminatesOnUnhandledNonfatalTransfer"/>): §1985:XI.4.1.4 GR11
    /// performs the implicit functions "such that any associated USE AFTER EXCEPTION/ERROR procedures are executed" and
    /// nothing more, and an invalid key leaves the as-if WRITE "unsuccessful and the file is not affected" (§1985:IX.1.3.5),
    /// so those two cells continue and GR11c's as-if CLOSE is performed. A critical status (§1985:IX.1.3.4: 3x, 4x, and the
    /// implementor's critical 9x) is the implementor's ("the implementor determines what action is taken"), and keeps the
    /// later editions' cells (D-SORT-IMPLICIT-TRANSFERS (e)).</para></summary>
    internal static TransferRule RuleFor(bool merge, TransferIo io, int editionYear)
    {
        // §2002:14.8.23.3 GR7a / GR12b: "otherwise the MERGE statement is terminated": no 1985 counterpart.
        var unhandledNonfatal = DialectBehaviors.IsActive(DialectBehavior.MergeTerminatesOnUnhandledNonfatalTransfer, editionYear)
            ? Disposition.Terminate : Disposition.Continue;
        return (merge, io) switch
        {
            (true, TransferIo.UsingOpen) => new(Disposition.Terminate, Disposition.Terminate, Disposition.Continue, unhandledNonfatal),
            (true, TransferIo.GivingOpen) => new(Disposition.Bypass, Disposition.Terminate, Disposition.Continue, Disposition.Continue),
            (true, TransferIo.GivingWrite) => new(Disposition.Continue, Disposition.Terminate, Disposition.Continue, unhandledNonfatal),
            (false, TransferIo.GivingWrite) => new(Disposition.Terminate, Disposition.Terminate, Disposition.Continue, Disposition.Continue, NotOpenStatus: "48"),
            (_, TransferIo.GivingClose) => new(Disposition.Terminate, Disposition.Terminate, Disposition.Continue, Disposition.Continue, NotOpenStatus: "42"),
            _ => new(Disposition.Terminate, Disposition.Terminate, Disposition.Continue, Disposition.Continue),
        };
    }

    /// <summary>The as-if statement's USE hook and its disposition, in that order (the USE procedure runs first,
    /// every rule above is stated "after" it). <paramref name="status"/> is the status the as-if statement produced.</summary>
    private ImmutableArray<EmitStmt> EmitTransferHook(FileModel file, EmitExpr status, TransferIo io, Transfer tx, bool atEndHandled = false)
    {
        var use = EmitTransferUse(file, io, tx, out var hook, atEndHandled);
        return [.. use, .. EmitDisposition(file, status, hook, io, tx)];
    }

    /// <summary>What an as-if statement's USE hook hands its disposition: <see cref="Used"/>, the "an applicable USE
    /// procedure completed normally" local (declared only where <see cref="RuleFor"/>'s cell turns on it, and for every GIVING WRITE), and
    /// <see cref="Uncovered"/>, DOC-A.1-103's "nothing covers this status" question (null when the file's FILE STATUS
    /// clause covers it), <see cref="SequentialIoEmitter.UseHookResult.Uncovered"/>.</summary>
    private readonly record struct TransferHook(Local? Used, SequentialIoEmitter.UncoveredFatal? Uncovered);

    /// <summary>The as-if statement as the abnormal-termination message names it (after the verb).</summary>
    private static string AsIfStatement(TransferIo io) => io switch
    {
        TransferIo.UsingOpen => "USING implicit OPEN",
        TransferIo.UsingRead => "USING implicit READ",
        TransferIo.UsingClose => "USING implicit CLOSE",
        TransferIo.GivingOpen => "GIVING implicit OPEN",
        TransferIo.GivingWrite => "GIVING implicit WRITE",
        TransferIo.GivingClose => "GIVING implicit CLOSE",
        _ => throw new ArgumentOutOfRangeException(nameof(io), io, null),
    };

    /// <summary>The as-if statement's USE hook: jumps to the end label when the procedure does not complete
    /// normally (§2023:14.9.40.4 GR17; §2023:14.9.33.4 GR2a.1), and, only where the rule turns on it or the as-if statement is a GIVING WRITE, declares the
    /// "an applicable USE procedure completed normally" local. Returns the hook's statements; <paramref name="transferHook"/> is what its disposition reads.</summary>
    private ImmutableArray<EmitStmt> EmitTransferUse(FileModel file, TransferIo io, Transfer tx, out TransferHook transferHook, bool atEndHandled = false, bool successArm = false)
    {
        // A successful statement's hook has no disposition to turn on its completion: nothing is disposed of.
        Local? used = !successArm && (io == TransferIo.GivingWrite || RuleFor(tx.Merge, io, ctx.Data.DialectLevel).NeedsCompletion)
            ? B.NewLocal(ctx.Names.Next(NameStems.SortUsed), Flag) : null;
        var use = seqIo.EmitUseHook(file, "SORT/MERGE", out var hook, atEndHandled: atEndHandled, notNormalLabel: tx.EndLabel,
            sortMergeTransfer: true, verbDisposes: EcCheckingEmitter.SortMergeDisposesFatalConditions(ctx.Data.DialectLevel), useCompleted: used, successArm: successArm);
        tx.Terminable |= hook.Terminable;
        transferHook = new TransferHook(used, hook.Uncovered);
        return use;
    }

    /// <summary>A successful as-if READ / WRITE's file status store and EC hook: the status the
    /// retrieval produced reaches the FILE STATUS item (§2023:9.1.13.1: "The value of the I-O status is set during the
    /// execution of a CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE statement"; §2023:12.4.5.8.4 GR1), and a
    /// status that is not '00' is EC-I-O-WARNING (§2023:9.1.13.1: "Any I-O status associated with an unsuccessful completion
    /// or a nonzero successful completion is associated with an exception condition"), offered to the hook the explicit
    /// verb offers on its success arm (<c>ReadEmitter.EmitRead</c>). The store is per record
    /// and only for a file with a FILE STATUS clause; the hook is emitted only where an EC-I-O name is enabled
    /// (<c>EmitUseHook</c>'s own <c>successArm</c> predicate, which this method asks first so the guard and the hook
    /// cannot disagree), behind one status test, so a clean transfer of a file with neither pays nothing.</summary>
    private ImmutableArray<EmitStmt> EmitSuccessfulTransfer(FileModel file, Func<EmitExpr> status, TransferIo io, Transfer tx)
    {
        var transfer = ImmutableArray.CreateBuilder<EmitStmt>();
        if (seqIo.EmitStoreFileStatus(file) is { } statusStore) transfer.Add(statusStore);
        if (SuccessfulTransferHook(file, status, io, tx) is { } hook) transfer.AddRange(hook.Statements);
        return transfer.ToImmutable();
    }

    /// <summary>The EC-I-O-WARNING hook of <see cref="EmitSuccessfulTransfer"/>: <c>if (warning) { hook }</c>, or null where no EC-I-O name is enabled for the file; the GIVING
    /// WRITE chains it as the <c>else</c> arm of its unsuccessful-status test.</summary>
    private Block? SuccessfulTransferHook(FileModel file, Func<EmitExpr> status, TransferIo io, Transfer tx)
    {
        if (!ecState.IoChecksFor(file).Any) return null;
        var b = B;
        return b.Block(b.If(IoStatusClass.Warning(b, status), b.Block(EmitTransferUse(file, io, tx, out _, successArm: true))));
    }

    /// <summary>The one disposition of an as-if statement's unsuccessful status, after its USE procedure. First the
    /// question every explicit I-O statement asks (DOC-A.1-103): a fatal status that nothing covered
    /// (no FILE STATUS clause, no USE procedure applied, no checking enabled for its condition) ends the run unit, because
    /// §2023:9.1.13.1 leaves the run unit's fate to the implementor ("The implementor may either continue or terminate the
    /// execution of the run unit") and the as-if statement is performed "as if" that statement "had been executed".
    /// Then <see cref="RuleFor"/>'s cell, which is what the continued run unit does with the SORT/MERGE: a fatal
    /// status, then any other unsuccessful one. A Continue cell emits nothing.</summary>
    private ImmutableArray<EmitStmt> EmitDisposition(FileModel file, EmitExpr status, TransferHook hook, TransferIo io, Transfer tx)
    {
        var b = B;
        var disposition = ImmutableArray.CreateBuilder<EmitStmt>();
        if (hook.Uncovered is { } uncovered)
            disposition.AddRange(seqIo.EmitUncoveredFatalTermination(file, $"{(tx.Merge ? "MERGE" : "SORT")} {AsIfStatement(io)}", uncovered.NoProcedure));
        var rule = RuleFor(tx.Merge, io, ctx.Data.DialectLevel);
        var fatal = Render(rule.FatalCompleted, rule.FatalOtherwise, hook.Used, tx);
        var nonfatal = Render(rule.NonfatalCompleted, rule.NonfatalOtherwise, hook.Used, tx);
        string tag = $"{(tx.Merge ? "MERGE" : "SORT")} {io} — the implicit-transfer rule";
        var otherwise = nonfatal is { } n ? b.Block(b.If(IoStatusClass.Unsuccessful(b, status), b.Block(n))) : null;
        if (fatal is { } f)
        {
            var ends = IoStatusClass.Fatal(b, status);
            if (rule.NotOpenStatus is { } notOpen)
                ends = b.Logical(LogicalOp.AndAlso, ends, b.Call(RuntimeRefs.String.op_Inequality, null, status, b.Constant(Str, notOpen)));
            disposition.Add(b.Commented(b.If(ends, b.Block(f), otherwise), tag));
        }
        else if (otherwise is not null) disposition.Add(b.Commented(otherwise.Statements[0], tag));
        return disposition.ToImmutable();
    }

    /// <summary>The disposition of one status class: the jump each cell names (<see cref="Disposition.Continue"/> none), split on <paramref name="used"/> where the two
    /// cells differ; null when nothing is done.</summary>
    private EmitStmt? Render(Disposition completed, Disposition otherwise, Local? used, Transfer tx)
    {
        var b = B;
        EmitStmt? Jump(Disposition d)
        {
            switch (d)
            {
                case Disposition.Terminate: tx.Terminable = true; return b.Goto(tx.EndLabel);
                case Disposition.Bypass: tx.Bypassed = true; return b.Goto(tx.BypassLabel ?? throw new InvalidOperationException("bypass outside a GIVING file"));
                default: return null;
            }
        }
        if (completed == otherwise) return Jump(completed);
        var (whenUsed, whenNot) = (Jump(completed), Jump(otherwise));
        EmitExpr Used() => b.Load(b.LocalAt(used ?? throw new InvalidOperationException("a transfer rule that turns on the USE procedure's completion has no completion local")));
        if (whenUsed is null) return b.If(b.Unary(UnaryOp.Not, Used()), b.Block(whenNot!));
        if (whenNot is null) return b.If(Used(), b.Block(whenUsed));
        return b.If(Used(), b.Block(whenUsed), b.Block(whenNot));
    }
}
