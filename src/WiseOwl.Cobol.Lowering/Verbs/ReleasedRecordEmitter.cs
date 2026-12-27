// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>
/// Emits the released record of a WRITE (ISO §2023:14.9.51.4 GR4), REWRITE (§2023:14.9.35.4 GR6) or RELEASE
/// (§2023:14.9.32.4 GR3): the image the statement sends, and the store that makes it also available in the SAME RECORD AREA
/// the file shares. One of the parts <see cref="SequentialIoEmitter"/> composes.
/// </summary>
internal sealed class ReleasedRecordEmitter(EmitContext ctx, PlaceTable places, SequentialIoEmitter io, EcState ecState)
{

    /// <summary>The image a WRITE / REWRITE sends (determination D-WRT1, docs/conformance/3.1):
    /// <see cref="RecordAreaImage.SendImageExpr"/> of record-name-1, except where the statement transfers more bytes
    /// than record-name-1 holds (<see cref="FileModel.TransfersPastRecord"/>): §2023:14.9.51.4 GR13 and §2023:14.9.35.4 GR15
    /// leave the content of those bytes undefined (Annex A.2 items 64 and 49), as §2002:14.8.47.3 GR12 and §2002:14.8.33.3 GR15 do at
    /// COBOL-2002 (the 2002 Annex B.2 items 68 and 48), and the compiler's determination is
    /// the record area's content at those positions, so the statement sends the image of the area
    /// (<c>PlaceTable.RecordArea</c>, the widest record's view over the one shared backing,
    /// §2023:13.18.33.4 GR3), whose leading positions are record-name-1. The runtime's <c>Stored</c> then cuts it to the
    /// transferred length or pads it past the backing with spaces, unchanged. The FROM phrase needs no case of its
    /// own: its implicit MOVE into record-name-1 has already run when this is asked (§2023:14.9.51.4 GR5a).</summary>
    internal EmitExpr SentRecordImage(FileModel file, Place record) =>
        file.TransfersPastRecord(record.Item) && RecordAreaSendImage(file) is { } area
            ? area
            : RecordAreaImage.SendImageExpr(Tree, record);

    /// <summary>The test of record-name-1's OCCURS DEPENDING count, for a statement that sends the record area (<see cref="FileModel.TransfersPastRecord"/>): the
    /// statement references the record, so data-name-1 "shall fall within the bounds" (§2023:13.18.38.4 GR7), and the image of the area reads no count. Null where
    /// the record's own image is sent, which makes the test as it reads the count, and where the statement does not check the condition.</summary>
    internal EmitStmt? AreaCountTest(FileModel file, Place record) =>
        record is OdoGroupPlace && ecState.Checks("EC-BOUND-ODO") && file.TransfersPastRecord(record.Item)
            ? ctx.RequiredTree("an input-output statement").Builder.Do(Tree.Places.BoundsTest(record)) : null;

    /// <summary>Is the record of this WRITE or REWRITE the FILE phrase's implicit-record-1 (§2023:14.9.51.4 GR8, §2023:14.9.35.4 GR9),
    /// identifier-1 or literal-1 under its own description, rather than a record description entry of the file? An identifier-1 that is
    /// one of the file's records (<c>WRITE FILE F FROM R</c>, <c>REWRITE FILE F FROM R</c>) is that record, sized as record-name-1 is:
    /// §2023:14.9.51.4 GR7 says so of WRITE, and REWRITE, whose rules have no such sentence, is read alike.</summary>
    internal static bool IsImplicitRecord(FileModel file, Place record) => !file.HoldsRecord(record.Item);

    /// <summary>The MOVE a FROM phrase stands for, then the test of the record's OCCURS DEPENDING count (<see cref="AreaCountTest"/>) and the image the WRITE or REWRITE sends: the MOVE to record-name-1 the binder bound (<paramref name="recordMove"/>,
    /// §2023:14.9.51.4 GR5, §2023:14.9.35.4 GR7), or the FILE phrase's, or nothing where the statement has no such phrase.
    /// <para>What is left of the FILE phrase's implicit MOVE: "MOVE identifier-1 TO implicit-record-1", whose receiver has "the same description as identifier-1"
    /// (§2023:14.9.51.4 GR8, §2023:14.9.35.4 GR9), copies identifier-1's characters to themselves, so the statement sends identifier-1's own image and nothing is moved. The
    /// MOVE still REFERENCES the content of its sending operand, which is checked (§2023:14.6.13.2 rules 1 and 2) as the record-name form's MOVE checks it: the checked
    /// read of an elementary numeric or boolean item that can hold content no typed field can, evaluated for its condition alone. Rule 3 exempts a MOVE between items of
    /// one standard floating-point usage. A group's MOVE references no numeric or boolean item. Empty where the record is one of the file's own (the statement then names a
    /// record, and moves nothing) and where the statement does not check the condition. The WRITE or REWRITE begins after it (<see cref="SequentialIoEmitter.FromMove"/>).</para></summary>
    /// <param name="b">The builder.</param>
    /// <param name="file">The write file or the rewrite file.</param>
    /// <param name="record">The record of the statement.</param>
    /// <param name="recordMove">The statements of the MOVE to record-name-1; null where the binder bound none.</param>
    /// <param name="image">The image the statement sends (<see cref="SentRecordImage"/>). An identifier-1 that is identified when the program runs is read into a local here: a
    /// condition of its identification is the MOVE's, which leaves the I-O status as it was (docs/conformance D-IO-EVALUATED-CONDITION).</param>
    internal ImmutableArray<EmitStmt> FromPhrase(EmitBuilder b, FileModel file, Place record, ImmutableArray<EmitStmt>? recordMove, out EmitExpr image)
    {
        image = SentRecordImage(file, record);
        if (recordMove is { } moved) return [.. io.FromMove(b, file, moved), .. Test()];
        if (!IsImplicitRecord(file, record)) return Test();
        var move = ImmutableArray.CreateBuilder<EmitStmt>();
        if (!record.Item.IsGroup && ecState.Checks("EC-DATA-INCOMPATIBLE")
            && (record.Item.Pic?.Category is PicCategory.Boolean || record.Item.Pic?.Category is PicCategory.Numeric && PlaceFacts.HoldsNumericImage(record)))
            move.Add(b.Do(new FieldCharacters(Tree).Of(record, deSign: false, SendingRef.SameUsageMove, deviceComma: null)));
        if (ItemIdentification.IdentifiesAtRunTime(record))
        {
            var local = b.NewLocal(ctx.Names.Next(NameStems.ReleasedRecord), new PrimitiveType(Primitive.String));
            move.Add(b.LocalDecl(local, image));
            image = b.Load(b.LocalAt(local));
        }
        return io.FromMove(b, file, move.ToImmutable());

        ImmutableArray<EmitStmt> Test() => AreaCountTest(file, record) is { } test ? [test] : [];
    }

    /// <summary>The <c>implicitRecord</c> argument, parameter <paramref name="position"/> of <paramref name="statement"/>: that the image sent
    /// is the FILE phrase's operand itself (<see cref="IsImplicitRecord"/>), so the runtime tests the operand's own size beside the number of
    /// bytes the statement writes (§2023:14.9.51.4 GR14; §2023:14.9.35.4 GR16, GR17 b), GR20). Left out of a statement that names a record.</summary>
    internal static EmitExpr ImplicitRecordArg(EmitBuilder b, MethodRef statement, int position, FileModel file, Place record) =>
        IsImplicitRecord(file, record) ? b.Constant(statement.Definition.ParameterTypes[position], true) : b.Omitted(statement, position);

    /// <summary>The image of the whole record area - what a WRITE or REWRITE sends for the bytes past a
    /// shorter record-name-1 (<see cref="SentRecordImage"/>) and what a keyed READ, DELETE or START reads its key out of. The
    /// area is the storage every level-1 entry of the file implicitly redefines (§2023:13.18.33.4 GR3), so it is read at its
    /// full width (<see cref="AreaUse.Whole"/>), never through its widest record's OCCURS DEPENDING view: that
    /// record's DEPENDING item describes that record's current size, not the area's or another record's, and cutting the
    /// image to it would lose the rest of a shorter record and any key that lies past it. Null for a file whose record area could
    /// not be resolved.</summary>
    internal EmitExpr? RecordAreaSendImage(FileModel file) =>
        places.RecordArea(file) is { } area ? RecordAreaImage.SendImageExpr(Tree, area, AreaUse.Whole) : null;

    /// <summary>The extent table that travels beside a released record's image (<see cref="RecordAreaImage.SendExtentsExpr"/>), or null when it has none.</summary>
    internal EmitExpr? SentExtents(Place record) => RecordAreaImage.SendExtentsExpr(Tree, record);

    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("a released record's image is built where no unit tree is open");

    /// <summary>Does the record a statement just released have anywhere to be "ALSO AVAILABLE"? (§2023:14.9.51.4 GR4
    /// for WRITE, §2023:14.9.35.4 GR6 for REWRITE, §2023:14.9.32.4 GR3 for RELEASE, one rule, three statements.)
    /// The rule is the SAME RECORD AREA clause's: <i>"The logical record is also available as a record of
    /// other file-names referenced in the same SAME RECORD AREA clause ... as well as the file associated with
    /// record-name-1"</i>. Character-window records share one backing, so among them it holds for free; it needs
    /// an emitted store exactly where an out-of-line record (D-FRA, <see cref="RecordLayout.IsOutOfLineRecord"/>) is on
    /// either side: the released record is out of line (the shared character area must be told), or some other
    /// record of the area is (<see cref="FileModel.OutOfLineRecordsOfArea"/>). Decided at compile time, so a
    /// program with no such pair emits no store.</summary>
    internal bool ReleasedRecordNeedsAlsoAvailable(FileModel file, Place released) =>
        file.SameRecordAreaPeers.Any()
        && (io.AreaCharacterViewFor(file, released.Item) is not null
            || file.OutOfLineRecordsOfArea(released.Item).Any());

    /// <summary>The first half of a released record's "also available" rule (see
    /// <see cref="ReleasedRecordNeedsAlsoAvailable"/>): when it applies, declares the local that holds the record
    /// image the statement sends and rewrites <paramref name="image"/> to that local, so the statement and the store
    /// after it (<see cref="EndReleasedRecord"/>) use one evaluation. Returns the local's declaration; <paramref name="released"/> is the local, or null when
    /// the rule has nowhere to store (no declaration, and <paramref name="image"/> unchanged).</summary>
    internal ImmutableArray<EmitStmt> BeginReleasedRecord(FileModel file, Place record, ref EmitExpr image, out Local? released)
    {
        released = null;
        if (!ReleasedRecordNeedsAlsoAvailable(file, record)) return [];
        var b = ctx.RequiredTree("an input-output statement").Builder;
        var local = b.NewLocal(ctx.Names.Next(NameStems.ReleasedRecord), new PrimitiveType(Primitive.String));
        EmitStmt declaration = b.LocalDecl(local, image);
        image = b.Load(b.LocalAt(local));
        released = local;
        return [declaration];
    }

    /// <summary>The second half: after the statement, on a successful completion only (§2023:14.9.35.4 GR6 "a successful
    /// execution"; the status is the connector's), store the released record, at the length GR13 gives it (<paramref name="length"/>, -1 for the image's
    /// own), into the other records of the area. A null <paramref name="released"/> (the rule has nothing to do) emits nothing.</summary>
    internal ImmutableArray<EmitStmt> EndReleasedRecord(FileModel file, Place record, Local? released, EmitExpr length)
    {
        if (released is null) return [];
        var b = ctx.RequiredTree("an input-output statement").Builder;
        var success = IoStatusClass.Successful(b, b.Call(RuntimeRefs.CobolFile.Status, null, FileOperands.Key(ctx, b, file)));
        return [b.If(success, b.Block(EmitReleasedRecordAlsoAvailable(file, record, ReleasedRecord(b, released, length), SentExtents(record))))];
    }

    /// <summary>The record a statement released, at its released length: <c>CobolFile.ReleasedRecord(image, length)</c> over the local <see cref="BeginReleasedRecord"/> held it in.</summary>
    internal static EmitExpr ReleasedRecord(EmitBuilder b, Local released, EmitExpr length) =>
        b.Call(RuntimeRefs.CobolFile.ReleasedRecord, null, b.Load(b.LocalAt(released)), length);

    /// <summary>The one "ALSO AVAILABLE" store of a released record, the WRITE / REWRITE / RELEASE twin of
    /// <see cref="SequentialIoEmitter.EmitRecordAreaStore"/>, and built from the same two halves so a record released and a record read
    /// reach the same records of the area: the CHARACTER half (<see cref="SequentialIoEmitter.AreaCharacterViewFor"/>) through
    /// <see cref="SequentialIoEmitter.ImageInto"/>, each OTHER out-of-line record of the area through <see cref="ReadEmitter.OutOfLineInto"/>.
    /// Emitted only after a successful statement (§2023:14.9.35.4 GR6 says "a successful execution"). The released
    /// record is the statement's own, <paramref name="releasedRecord"/> is it at its released length (<see cref="ReleasedRecord"/>) and
    /// <paramref name="extents"/> its extent table or null, never re-read from the record area after the statement.</summary>
    internal ImmutableArray<EmitStmt> EmitReleasedRecordAlsoAvailable(FileModel file, Place released, EmitExpr releasedRecord, EmitExpr? extents)
    {
        var b = ctx.RequiredTree("an input-output statement").Builder;
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        if (io.AreaCharacterViewFor(file, released.Item) is { } chars) statements.Add(io.ImageInto(b, chars, releasedRecord, storesIntoOwnItem: false));
        foreach (var record in file.OutOfLineRecordsOfArea(released.Item))
            if (places.Of(record) is { } place)
                statements.AddRange(io.Read.OutOfLineInto(place, releasedRecord, extents));
        return statements.ToImmutable();
    }
}
