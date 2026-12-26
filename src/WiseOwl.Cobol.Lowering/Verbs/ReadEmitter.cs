// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>
/// Emits the sequential READ (ISO §2023:14.9.30): the runtime read, the length a variable-length record stores, the INTO
/// transfer and the landing of an out-of-line record. One of the parts <see cref="SequentialIoEmitter"/> composes
/// (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class ReadEmitter(EmitContext ctx, PlaceTable places, NumericStoreEmitter numericStore, MoveEmitter move, IStatementSink statements, DebugTriggerEmitter debug, SequentialIoEmitter io)
{

    /// <summary>How a READ arm holds §2023:9.1.13.6 GR4b's '34' verdict in its own control state, the one part of
    /// the record-landing protocol (<see cref="EmitRecordLanding(FileModel, EmitExpr, ReadVerdict, bool)"/>) that differs
    /// by arm: the runtime records the status on the connector in every arm, and the arm then makes its success-only
    /// steps follow it.</summary>
    internal closed record ReadVerdict
    {
        /// <summary>The keyed READ: the statement's I-O status local takes the '34', and every later phrase test reads it.</summary>
        internal sealed record StatusLocal(Local Status) : ReadVerdict;

        /// <summary>The sequential READ: the bool local that holds the READ's success flips false.</summary>
        internal sealed record SuccessFlag(Local Flag) : ReadVerdict;

        /// <summary>The as-if READ of a SORT/MERGE USING transfer: the transfer loop ends at <paramref name="LoopEnd"/>, and its exit reads the
        /// connector's status as the as-if READ's.</summary>
        internal sealed record EndTransfer(LabelRef LoopEnd) : ReadVerdict;
    }

    /// <summary>⛔ THE READ RECORD-LANDING PROTOCOL, the steps that follow a successful physical retrieval, for the
    /// sequential READ, the keyed READ and the as-if READ of a SORT/MERGE USING transfer alike. The record lands in the
    /// WHOLE record area (<see cref="SequentialIoEmitter.EmitRecordAreaStore"/> through the LARGEST record's view,
    /// PlaceTable.RecordArea, §2023:13.18.33.4 GR3; a shorter Records[0] window would truncate the splice, ST111A), and
    /// then §2023:9.1.13.6 GR4b judges it: an OCCURS DEPENDING ON item that makes the landed record exceed the
    /// file's maximum makes the READ unsuccessful, '34', recorded the way <paramref name="verdict"/> says. The
    /// success-only steps are <see cref="EmitSuccessfulLanding"/>'s, placed by the caller where its verdict lets them
    /// run. Returns the landing's statements; <paramref name="judged"/> is whether the verdict can fail the READ (the file's record is judged by its own
    /// content); with <paramref name="onlyWhenJudged"/> a file whose record is not judged lands nothing (the as-if READ, whose record
    /// area is reached only to be judged).</summary>
    internal ImmutableArray<EmitStmt> EmitRecordLanding(FileModel file, EmitExpr areaImage, ReadVerdict verdict, out bool judged, bool onlyWhenJudged = false)
    {
        judged = false;
        var tooLong = OdoRecordExceedsMaximum(file);
        if (tooLong is null && onlyWhenJudged) return [];
        var stored = StoreLandedRecord(file, areaImage);
        if (tooLong is null) return stored;
        judged = true;
        return [.. stored, JudgeLandedRecord(file, tooLong, verdict)];
    }

    /// <summary>The landing's first step: the record the connector holds stored in the record area (<see cref="SequentialIoEmitter.EmitRecordAreaStore"/>).</summary>
    private ImmutableArray<EmitStmt> StoreLandedRecord(FileModel file, EmitExpr areaImage)
    {
        var b = ctx.RequiredTree("an input-output statement").Builder;
        return io.EmitRecordAreaStore(file, places.RecordArea(file), areaImage, b.Call(RuntimeRefs.CobolFile.CurrentRecord, null, FileOperands.Key(ctx, b, file)),
            b.Call(RuntimeRefs.CobolFile.CurrentRecordExtents, null, FileOperands.Key(ctx, b, file)));
    }

    /// <summary>The landing's verdict (§2023:9.1.13.6 GR4b) over the condition <see cref="OdoRecordExceedsMaximum"/> states, recorded the way <paramref name="verdict"/> says.</summary>
    private EmitStmt JudgeLandedRecord(FileModel file, EmitExpr tooLong, ReadVerdict verdict)
    {
        var b = ctx.RequiredTree("an input-output statement").Builder;
        var exceeds = b.Call(RuntimeRefs.CobolFile.ReadExceedsRecordMaximum, null, FileOperands.Key(ctx, b, file));
        // A switch expression over the closed verdict, so a new verdict that states no statements is CS8509.
        ImmutableArray<EmitStmt> unsuccessful = verdict switch
        {
            ReadVerdict.StatusLocal(var st) => [b.Commented(b.Do(b.Store(b.LocalAt(st), exceeds)), "§2023:9.1.13.6 GR4b — the READ is unsuccessful")],
            ReadVerdict.SuccessFlag(var flag) => [b.Commented(b.Do(exceeds), "§2023:9.1.13.6 GR4b — the READ is unsuccessful"), b.Do(b.Store(b.LocalAt(flag), b.Constant(Flag, false)))],
            ReadVerdict.EndTransfer(var end) => [b.Commented(b.Do(exceeds), "§2023:9.1.13.6 GR4b — the as-if READ is unsuccessful"), b.Goto(end)],
        };
        return b.If(tooLong, b.Block(unsuccessful));
    }

    /// <summary>The success-only steps of the record-landing protocol, after the verdict: the just-read record's
    /// length into the DEPENDING item (<see cref="EmitReadLengthStore"/>), and the relative record number of the record
    /// made available into the RELATIVE KEY item of a relative file (§2023:14.9.30.4 GR25, <see cref="EmitRelativeKeyStore"/>)
    /// for a READ that retrieves sequentially (<paramref name="sequentialRetrieval"/>): a random READ named its record by
    /// that item's own content.</summary>
    internal ImmutableArray<EmitStmt> EmitSuccessfulLanding(FileModel file, bool sequentialRetrieval)
    {
        var length = EmitReadLengthStore(file);
        return sequentialRetrieval ? [.. length, .. EmitRelativeKeyStore(file)] : length;
    }

    /// <summary>After a SUCCESSFUL read of a RECORD VARYING … DEPENDING file, store the just-read record's length
    /// into the DEPENDING item (ISO §2023:13.18.43.4 GR15; GR12 — an unsuccessful READ leaves it unchanged, so the call
    /// site sits inside the success branch).</summary>
    public ImmutableArray<EmitStmt> EmitReadLengthStore(FileModel file)
    {
        if (io.VaryingDepending(file) is not { } dep) return [];
        var b = ctx.RequiredTree("an input-output statement").Builder;
        return numericStore.StoreArith(dep, new NumX(b.Call(RuntimeRefs.CobolFile.LastReadLength, null, FileOperands.Key(ctx, b, file)), 0), CobolRounding.Truncation);
    }

    /// <summary>Whether <paramref name="file"/> has a RELATIVE KEY item <see cref="EmitRelativeKeyStore"/> stores into.</summary>
    internal bool StoresRelativeKey(FileModel file) =>
        file.Organization == FileOrganization.Relative && places.RelativeKeyOf(file) is not null;

    /// <summary>The RELATIVE KEY data item receives the relative record number the connector just read or wrote, through
    /// the MOVE rules (the canonical numeric store): a sequential READ (§2023:14.9.30.4 GR25) and a sequential-access WRITE
    /// (§2023:14.9.51.4 GR29a) of a relative file, and the as-if READ NEXT / WRITE of a USING / GIVING relative file.
    /// Nothing for any other organization or a relative file with no RELATIVE KEY clause (optional for sequential
    /// access).</summary>
    internal ImmutableArray<EmitStmt> EmitRelativeKeyStore(FileModel file)
    {
        if (file.Organization != FileOrganization.Relative || places.RelativeKeyOf(file) is not { } rkPlace) return [];
        var b = ctx.RequiredTree("an input-output statement").Builder;
        return numericStore.StoreArith(rkPlace, new NumX(b.Call(RuntimeRefs.CobolFile.RelativeSlot, null, FileOperands.Key(ctx, b, file)), 0), CobolRounding.Truncation);
    }

    /// <summary>READ file [INTO x] [AT END …][NOT AT END …] (ISO §2023:14.9.30): on success the record image is
    /// distributed into the FD record area (and, with INTO, MOVEd to the target); the AT END / NOT AT END imperative
    /// branches on the at-end condition. After an UNSUCCESSFUL read the record area's content is spec-UNDEFINED
    /// (§2023:14.9.30.4 GR18 "unless otherwise specified…"); WiseOwl COBOL's documented refinement is that the area is
    /// UNCHANGED — the store sits in the success branch only — extending the spec's own rule for every other
    /// unsuccessful I-O verb (REWRITE GR14 / WRITE GR15 / DELETE GR8 / START GR2 all say "unaffected"). The
    /// legacy's LOW-VALUE fill there was a byte-engine artifact (ST146A's golden is re-baselined over it,
    /// DEVLOG 570).
    /// <para>⚠ THE ONE EXCEPTION is §2023:9.1.13.6 GR4b's '34': the READ is unsuccessful BECAUSE of what
    /// the landed record's OCCURS DEPENDING ON item says, so the verdict is known only after the record has landed in
    /// the area (<see cref="OdoRecordExceedsMaximum"/>) and the area then HOLDS that record. Its content after an
    /// unsuccessful READ is undefined anyway (§2023:14.9.30.4 GR18), so this is within the standard, not a divergence; the
    /// success-only steps — the DEPENDING length store, INTO, NOT AT END — still follow the verdict. The keyed READ
    /// (<c>KeyedIoEmitter.EmitRead</c>) and the SORT/MERGE USING transfer land through the same protocol,
    /// <see cref="EmitRecordLanding(FileModel, EmitExpr, ReadVerdict, bool)"/>.</para></summary>
    public ImmutableArray<EmitStmt> EmitRead(BoundRead rd)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = ctx.RequiredTree("an input-output statement").Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        if (rd.Unsupported is { } u) { body.Add(LoudStmt(b, u)); body.AddRange(debug.LandAfterAction()); return body.ToImmutable(); }
        var key = FileOperands.Key(ctx, b, rd.File);
        var image = b.NewLocal(ctx.Names.Next(NameStems.ReadImage), Str);
        // A file with no record description entry translates the record by the entry of this READ's INTO operand (§2002:13.16.22.3 GR2 c1).
        body.AddRange(io.Registration.NameOperandEntry(b, rd.File, rd.FormatEntry, writes: false));
        // §2023:9.1.16 record locking on the sequential organization (P10 Step 8): EVERY READ routes through the
        // governed runtime entry — the next ordinal's pre-read conflict check (§2023:14.9.30.4 GR9, FPI unchanged on a
        // 51 per GR10a), the GR11 lock discipline, and the GR22 ADVANCING ON LOCK skip-scan. Unconditional:
        // only the runtime can see an OPEN statement's own SHARING phrase (§2023:9.1.15), and it
        // governs the retrieval for EVERY connector — §2023:9.1.16 makes a locked record inaccessible to another file
        // connector whatever that connector's own LOCK MODE clause says.
        // §2023:14.9.30.4 GR19's read kind rides INSIDE that one call as the direction of the retrieval; GR21's
        // sequential-file rules b)/c) then select the record NUMBER from it. With one call shape
        // there is no second place to drop it (a dropped kind would turn `READ … PREVIOUS` into a forward read).
        var read = RuntimeRefs.CobolFile.ReadShared;
        var types = read.Definition.ParameterTypes;
        var (retryKind, retryAmount) = io.Retry(b, rd.Locks.Retry);
        EmitExpr ReadOk() => IoStatusClass.Successful(b, b.Call(read, null, key, b.Constant(types[1], rd.Kind == ReadKind.Previous),
            FileOperands.EnumArg(b, read, 2, FileOperands.Lock(rd.Locks.Lock)), b.Constant(types[3], rd.Locks.AdvancingOnLock), b.Constant(types[4], rd.Locks.IgnoringLock),
            FileOperands.EnumArg(b, read, 5, retryKind), retryAmount, b.AddressOf(b.LocalAt(image), EmitRefKind.Out)));
        // §2023:9.1.13.6 GR4b: a record that LANDS with an OCCURS DEPENDING ON item making it too long
        // makes the READ unsuccessful — '34' — so the verdict on the READ is known only after the area store, and
        // every success-only step (length store, INTO, NOT AT END) follows the verdict, not the physical retrieval.
        // The landing is the ONE protocol (EmitRecordLanding); this arm holds the verdict in a bool local.
        EmitExpr cond = ReadOk();
        var tooLong = OdoRecordExceedsMaximum(rd.File);
        if (tooLong is not null)
        {
            // `bool __rok = Read(..., out var image)`: Roslyn lays the declared local out before the expression variable of its initializer
            var verdict = b.NewLocal(ctx.Names.Next(NameStems.ReadVerdict), Flag);
            body.Add(b.LocalDecl(verdict));
            body.Add(b.LocalDecl(image));
            body.Add(b.Do(b.Store(b.LocalAt(verdict), cond)));
            var landed = StoreLandedRecord(rd.File, b.Load(b.LocalAt(image)));
            body.Add(b.If(b.Load(b.LocalAt(verdict)), b.Block([.. landed, JudgeLandedRecord(rd.File, tooLong, new ReadVerdict.SuccessFlag(verdict))])));
            cond = b.Load(b.LocalAt(verdict));
        }
        if (tooLong is null) body.Add(b.LocalDecl(image));
        var success = b.Block(Success());
        var failure = b.Block(Failure());
        body.Add(b.If(cond, success, failure));
        return body.ToImmutable();

        ImmutableArray<EmitStmt> Success()
        {
            var arm = ImmutableArray.CreateBuilder<EmitStmt>();
            if (tooLong is null) arm.AddRange(StoreLandedRecord(rd.File, b.Load(b.LocalAt(image))));
            arm.AddRange(EmitSuccessfulLanding(rd.File, sequentialRetrieval: true));
            if (io.EmitStoreFileStatus(rd.File) is { } statusStore) arm.Add(statusStore);
            // ⛔ A SUCCESSFUL READ RUNS THE EC HOOK TOO: a '0x' status (04, 06, 09 …) is
            // EC-I-O-WARNING (§2023:9.1.13.1) and, with it enabled (§2023:7.3.25.4 GR4), a WHEN / USE handles it and the NOT
            // phrase below is not executed (§2023:14.6.13.1.4 2)/3). OPEN and the keyed verbs already did.
            arm.AddRange(io.EmitUseHook(rd.File, "READ", out var hook, atEndHandled: rd.AtEnd is not null, successArm: true));
            // READ … INTO is READ then MOVE THE CURRENT RECORD to the target (ISO §2023:14.9.30.4 GR4b) — the
            // move is BOUND, its sender the record sliced to the §2023:13.18.43.4 GR16 byte count
            // through the ONE builder the keyed READ and the sort RETURN also use.
            // X3.23-1985 USE FOR DEBUGGING general rules 5 d / 6 c: the INTO phrase ran, so its receiver's section runs; rule 2 b: a READ that
            // delivered a record runs its file-name section, with the record read in DEBUG-CONTENTS (D20).
            if (rd.IntoMove is { } intoMove) arm.AddRange(move.Emit(intoMove));
            using (debug.OweAfterAction())
            {
                if (rd.NotAtEnd is { } not) arm.AddRange(io.EmitNotPhrase(not));
                // §2023:14.9.30.4 GR13c — on a successful READ "control is transferred to the end of the READ statement,
                // or, if the NOT AT END phrase or NOT INVALID KEY phrase is specified, to imperative-statement-2".
                // The phrase is never conforming source on this arm (Format 1 has no INVALID KEY bracket — the
                // binder reports COBOL1720), so this renders only under --permissive, where the bind stands and
                // the block has to MEAN something rather than vanish. There is deliberately NO invalid-key arm: a
                // sequential-organization READ raises no '2x' status (§2023:9.1.13.5), so the condition cannot exist.
                if (rd.InvalidKey?.NotInvalid is { } notInvalid) arm.AddRange(io.EmitNotPhrase(notInvalid));
            }
            arm.AddRange(debug.LandAfterActionKeeping());   // after the NOT phrases, which are inside the READ; kept for the arm below: a READ that delivered none runs the section too unless its AT END statement ran
            return arm.ToImmutable();
        }

        ImmutableArray<EmitStmt> Failure()
        {
            var arm = ImmutableArray.CreateBuilder<EmitStmt>();
            if (io.EmitStoreFileStatus(rd.File) is { } statusStore) arm.Add(statusStore);
            arm.AddRange(io.EmitUseHook(rd.File, "READ", out _, atEndHandled: rd.AtEnd is not null));
            // The AT END imperative runs ONLY for the at end status class (§2023:14.9.30.4 GR24c) — "If, during the
            // execution of the READ statement, the at end condition exists"); every other unsuccessful status,
            // GR21's '46' included (a LOGIC ERROR, §2023:9.1.13.7 GR6), is §2023:14.9.30.4 GR13's "neither an at end nor an invalid
            // key condition" and reaches a USE declarative through §2023:9.1.12 instead. The determination is on
            // IoStatusClass (kb/Work PB810).
            // X3.23-1985 USE FOR DEBUGGING general rule 2 b: the file-name section runs "after the execution of any READ statement (after any
            // other specified USE procedure) not resulting in the execution of an associated AT END or INVALID KEY imperative statement" —
            // so after the USE hook above, on every unsuccessful READ whose AT END statement did not run (D20).
            if (rd.AtEnd is { } at)
            {
                var atEnd = b.Block(statements.EmitStatementList(at).Statements);
                var otherwise = debug.HasFileNameAfterAction ? b.Block(debug.LandFileNameAfterFailure()) : null;
                arm.Add(b.If(IoStatusClass.AtEnd(b, b.Call(RuntimeRefs.CobolFile.Status, null, key)), atEnd, otherwise));
            }
            else arm.AddRange(debug.LandFileNameAfterFailure());
            debug.DiscardAfterAction();
            return arm.ToImmutable();
        }
    }

    /// <summary>Make the current record available in ONE out-of-line record (D-FRA) — the
    /// receiving inverse of <see cref="RecordAreaImage.SendImage"/>'s out-of-line arms, arm for arm: a
    /// variable-length group decomposes the contiguous record (§2023:8.5.1.11.2) through its generated
    /// <c>FromContiguousImage</c>; a dynamic-length record takes the record as its new content (§2023:8.5.1.10.4 —
    /// "the new value becomes the content of the item", truncated on the right at its maximum; a NATIONAL one
    /// decodes the record's byte pairs first, the inverse of its NatBytes image); a pointer or message-tag record decodes the 8-position token the file carried;
    /// an object-reference record has no character image, so the record does not reach it and its value is unchanged (no statement).</summary>
    internal ImmutableArray<EmitStmt> OutOfLineInto(Place record, EmitExpr currentRecord, EmitExpr? currentExtents, bool fixedForm = false)
    {
        var tree = ctx.Tree!;
        var b = tree.Builder;
        var item = record.Item;
        if (item.IsGroup)
            return [tree.Places.WriteVarGroupContiguous(record, currentRecord, currentExtents ?? b.Constant(RuntimeRefs.Types.RecordExtents, null),
                $"record area '{item.CobolName}' read", fixedForm)];
        if (item.IsDynamicLength)
        {
            // §2023:12.3.7.4 GR18 / GR19: a record that names a DYNAMIC LENGTH STRUCTURE holds its data between its length field and its delimiter, and the structure itself
            // says where the data ends — the exact inverse of RecordAreaImage.SendImage's elementary arm. The data is then the item's image.
            var structure = RecordLayout.StructureOf(item);
            var statements = ImmutableArray.CreateBuilder<EmitStmt>();
            EmitExpr data = currentRecord;
            if (structure is not null)
            {
                var framed = b.NewLocal(ctx.Names.Next(NameStems.ReadFramed), Str);
                statements.Add(b.LocalDecl(framed, b.Call(RuntimeRefs.CobolDynStructure.UnframeWith, null, b.Constant(Int, structure.Code), currentRecord)));
                data = b.Load(b.LocalAt(framed));
            }
            var content = item.OperandPic is { Usage: Usage.National } ? b.Call(RuntimeRefs.NationalImage.FromStorage, null, data) : data;
            // D-FRA (vi): the fixed form of a dynamic-length record fills its whole field with the content and spaces; the spaces are padding, never data (the group arm drops
            // them member by member, in Decompose). A STRUCTURED record's data is already exact — its length field or delimiter ended it — so a trailing space of the data is
            // data, never padding.
            if (fixedForm && structure is null) content = b.Call(RuntimeRefs.String.TrimEnd_Char, content, b.Constant(new PrimitiveType(Primitive.Char), ' '));
            statements.Add(tree.Places.Write(record, ReceivingStore.DynamicCharacters(b, item, content)));   // the ONE dynamic-length character store
            return statements.ToImmutable();
        }
        // A pointer or message-tag record decodes the 8-position token the file carried (the exact inverse of RecordAreaImage's elementary slot arm); an object-reference
        // record has no character image, so nothing of the record lands in it (A.1 items 210/216, D-FRA).
        if (SlotWindow.CarriesTokenImage(item))
            return [tree.Places.Write(record, DataDivision.GroupImageCodec.SlotFromImage(b, item,
                b.Call(RuntimeRefs.CobolString.Store, null, currentRecord, b.Constant(Int, item.ByteWidth), b.Constant(new PrimitiveType(Primitive.Boolean), false),
                    b.Constant(new PrimitiveType(Primitive.Char), ' '))))];
        return [];
    }

    /// <summary>⛔ THE C# CONDITION "the record the READ just landed is made too long by its OCCURS DEPENDING ON item",
    /// or null when the rule has nothing to ask. §2023:9.1.13.6 GR4b: <i>"A READ statement is
    /// unsuccessfully executed because the records are variable in length because of an OCCURS DEPENDING ON clause
    /// in the record in the associated record description entry and the associated DEPENDING ON item contains a
    /// value that makes the number of bytes in the record exceed the value specified or implied by the file
    /// description entry"</i> — '34'. The record's byte size at a count <c>n</c> is §2023:13.18.43.4 GR13c's: the fixed
    /// portion plus the table at <c>n</c> occurrences (the very arithmetic <see cref="OdoModel.WrapGroup"/> sizes a
    /// group operand by, bit-granular when the subtree holds a USAGE BIT leaf), and "the value specified or
    /// implied by the file description entry" is the file's maximum record size (<see cref="FileModel.VaryMax"/>
    /// for a variable-length file, else <see cref="FileModel.RecordWidth"/> — which an explicit
    /// <c>RECORD CONTAINS</c> raises above the largest description). The test is therefore a compile-time constant
    /// LIMIT on the count, the largest <c>n</c> whose size still fits, so the emitted code is one comparison of the
    /// DEPENDING ON item against a literal.
    /// <para>⚠ DETERMINATION (docs/CONFORMANCE.md D-ODO2): the rule speaks of "THE record in the associated record
    /// description entry" — one description. A file description with several record descriptions (implicit
    /// redefinitions of one area, §2023:13.18.33.4 GR3) has no one description the READ is associated with, and
    /// evaluating a description's count over bytes that belong to another record type would reject every legal
    /// record of the other types, so the rule is asked of a file with exactly ONE record description. The
    /// DEPENDING ON item may lie in the record or outside it; it is read AFTER the record has landed, which is the
    /// only moment a count carried in the record has a value.</para></summary>
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    private EmitExpr? OdoRecordExceedsMaximum(FileModel file)
    {
        // ⛔ EDITION: the rule is 2023's alone — the 1985, 2002 and 2014 permanent-error lists have no such
        // condition (cite.py --find over each edition: the text is only in §2023:9.1.13.6 GR4b), and §1985:IX.4.5.4 GR18 makes a
        // READ of a record longer than the file's maximum successful. An older edition's READ is plain success.
        if (!DialectBehaviors.IsActive(DialectBehavior.OdoRecordPastMaximumIsUnsuccessful, ctx.Data.DialectLevel)) return null;
        if (file.Records.Count != 1) return null;
        var record = file.Records[0];
        if (RecordTree.OdoTableBeneath(record) is not { OccursSpec: { } spec } table || spec.Depending is not { } depItem
            || places.OccurrenceOf(depItem, spec.DependingOccurrence) is not { } dep)
            return null;
        int max = table.Occurs ?? spec.Max;
        bool bits = record.HasBitDescendant && BitLayout.StartBitOf(record, table) >= 0;
        int elem = bits ? BitLayout.StrideBits(table) : RecordLayout.PhysicalOccurrenceWidth(table);
        long fixedUnits = bits ? BitLayout.StartBitOf(record, table) : RecordLayout.PhysicalWidth(record) - RecordLayout.Product(elem, max);
        // The record's size in BYTES at n occurrences (GR13 c) — bits round up to the byte the last one ends in (GR4). ⛔ n is a
        // HYPOTHETICAL count, past the table's maximum while the search runs, so the size is no item's: it stays in 64 bits and is
        // never narrowed (a bit + OCCURS DEPENDING record under RECORD VARYING TO 500000000 would otherwise crash).
        long BytesAt(long n) => bits
            ? BitLayout.Characters(RecordLayout.Plus(fixedUnits, BitLayout.TableBitsAtCount(table, n)))
            : RecordLayout.Plus(fixedUnits, RecordLayout.Product(n, elem));
        long fdMax = file.RecordSizeVaries ? file.VaryMax : file.RecordWidth;
        long limit = max;
        for (int guard = 0; BytesAt(limit + 1) <= fdMax && guard < (1 << 22); guard++) limit++;
        while (limit >= 0 && BytesAt(limit) > fdMax) limit--;
        var b = ctx.RequiredTree("an input-output statement").Builder;
        var tree = ctx.Tree ?? throw new InvalidOperationException($"the record of '{file.CobolName}' is judged where no unit tree is open");
        return b.Binary(BinaryOp.Greater, tree.Places.LongOf(tree.Places.CountRead(dep)), b.Constant(new PrimitiveType(Primitive.Int64), limit));
    }
}
