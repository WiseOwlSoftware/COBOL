// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>
/// Emits the released record of a WRITE (ISO §2023:14.9.51.4 GR4), REWRITE (§2023:14.9.35.4 GR6) or RELEASE
/// (§2023:14.9.32.4 GR3): the image the statement sends, and the store that makes it also available in the SAME RECORD AREA
/// the file shares. One of the parts <see cref="SequentialIoEmitter"/> composes (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class ReleasedRecordEmitter(EmitContext ctx, PlaceTable places, SequentialIoEmitter io)
{

    /// <summary>⛔ THE IMAGE A WRITE / REWRITE SENDS (determination D-WRT1, docs/CONFORMANCE.md §3; kb/Work PB1907).
    /// <see cref="RecordAreaImage.SendImage"/> of record-name-1, except where the statement transfers more bytes
    /// than record-name-1 holds (<see cref="FileModel.TransfersPastRecord"/>): §2023:14.9.51.4 GR13 and §2023:14.9.35.4 GR15
    /// leave the content of those bytes undefined (Annex A.2 items 64 and 49), as §2002:14.8.47.3 GR12 and §2002:14.8.33.3 GR15 do at
    /// COBOL-2002 (the 2002 Annex B.2 items 68 and 48), and the compiler's determination is
    /// the record area's content at those positions — so the statement sends the image of the area
    /// (<c>PlaceTable.RecordArea</c>, the widest record's view over the one shared backing,
    /// §2023:13.18.33.4 GR3), whose leading positions ARE record-name-1. The runtime's <c>Stored</c> then cuts it to the
    /// transferred length or pads it past the backing with spaces, unchanged. The FROM phrase needs no case of its
    /// own: its implicit MOVE into record-name-1 has already run when this is asked (§2023:14.9.51.4 GR5a).</summary>
    internal string SentRecordImage(FileModel file, Place record) =>
        file.TransfersPastRecord(record.Item) && RecordAreaSendImage(file) is { } area
            ? area
            : RecordAreaImage.SendImage(ctx.Tree, record);

    /// <summary>⛔ THE IMAGE OF THE WHOLE RECORD AREA - what a WRITE or REWRITE sends for the bytes past a
    /// shorter record-name-1 (<see cref="SentRecordImage"/>) and what a keyed READ, DELETE or START reads its key out of. The
    /// area is the storage every level-1 entry of the file implicitly redefines (§2023:13.18.33.4 GR3), so it is read at its
    /// full width (<see cref="AreaUse.Whole"/>), never through its widest record's OCCURS DEPENDING view: that
    /// record's DEPENDING item describes that record's current size, not the area's or another record's, and cutting the
    /// image to it lost the rest of a shorter record and any key that lies past it. Null for a file whose record area could
    /// not be resolved.</summary>
    internal string? RecordAreaSendImage(FileModel file) =>
        places.RecordArea(file) is { } area ? RecordAreaImage.SendImage(ctx.Tree, area, AreaUse.Whole) : null;

    /// <summary>⛔ DOES THE RECORD A STATEMENT JUST RELEASED HAVE ANYWHERE TO BE "ALSO AVAILABLE"? (§2023:14.9.51.4 GR4
    /// for WRITE, §2023:14.9.35.4 GR6 for REWRITE, §2023:14.9.32.4 GR3 for RELEASE — one rule, three statements.)
    /// The rule is the SAME RECORD AREA clause's: <i>"The logical record is also available as a record of
    /// other file-names referenced in the same SAME RECORD AREA clause ... as well as the file associated with
    /// record-name-1"</i>. Character-window records share one backing, so among them it holds for free; it needs
    /// an emitted store exactly where an OUT-OF-LINE record (D-FRA, <see cref="RecordLayout.IsOutOfLineRecord"/>) is on
    /// either side — the released record is out of line (the shared character area must be told), or some other
    /// record of the area is (<see cref="FileModel.OutOfLineRecordsOfArea"/>). Decided at compile time, so a
    /// program with no such pair renders byte-for-byte as before.</summary>
    internal bool ReleasedRecordNeedsAlsoAvailable(FileModel file, Place released) =>
        file.SameRecordAreaPeers.Any()
        && (io.AreaCharacterViewFor(file, released.Item) is not null
            || file.OutOfLineRecordsOfArea(released.Item).Any());

    /// <summary>The first half of a released record's "also available" rule (see
    /// <see cref="ReleasedRecordNeedsAlsoAvailable"/>): when it applies, declares the local that holds the record
    /// image the statement sends and rewrites <paramref name="image"/> to that local, so the statement and the store
    /// after it (<see cref="EndReleasedRecord"/>) use one evaluation. Returns the local's name, or null when the rule
    /// has nowhere to store and the statement renders exactly as before.</summary>
    internal string? BeginReleasedRecord(FileModel file, Place record, ref string image)
    {
        if (!ReleasedRecordNeedsAlsoAvailable(file, record)) return null;
        var b = FileDoors.Builder(ctx);
        using var family = b.Family(EmitFamily.FileInputOutput);
        var local = b.NewLocal($"__rel{ctx.Names.NextKeyedSeq()}", new PrimitiveType(Primitive.String));
        ctx.Writer.Node(b.LocalDecl(local, FileDoors.Image(b, image)));
        image = local.Name;
        return local.Name;
    }

    /// <summary>The second half: after the statement, on a SUCCESSFUL completion only (§2023:14.9.35.4 GR6 "a successful
    /// execution"; the status is the connector's, read as the statement's own <paramref name="statusExpr"/>), store
    /// the released record — at the length GR13 gives it (<paramref name="lengthArg"/>) — into the other records of
    /// the area. A null <paramref name="released"/> (the rule has nothing to do) emits nothing.</summary>
    internal void EndReleasedRecord(FileModel file, Place record, string? released, string lengthArg)
    {
        if (released is null) return;
        var w = ctx.Writer;
        var b = FileDoors.Builder(ctx);
        using var family = b.Family(EmitFamily.FileInputOutput);
        var success = IoStatusClass.Successful(b, b.Call(RuntimeRefs.CobolFile.Status, null, FileDoors.Key(ctx, b, file)));
        w.Node(b.If(success, b.Block(StatementDoor.Capture(w, b, () =>
            EmitReleasedRecordAlsoAvailable(file, record, RuntimeApi.FileReleasedRecord(released, lengthArg), RecordAreaImage.SendExtents(record))))));
    }

    /// <summary>⛔ THE ONE "ALSO AVAILABLE" STORE of a released record — the WRITE / REWRITE / RELEASE twin of
    /// <see cref="EmitRecordAreaStore"/>, and built from the same two halves so a record released and a record read
    /// reach the same records of the area: the CHARACTER half (<see cref="AreaCharacterViewFor"/>) through
    /// <see cref="SequentialIoEmitter.ImageInto"/>, each OTHER out-of-line record of the area through <see cref="EmitOutOfLineInto"/>.
    /// Emitted only after a SUCCESSFUL statement (§2023:14.9.35.4 GR6 says "a successful execution"). The released
    /// record is the statement's own — <paramref name="releasedRecord"/> is a C# string expression of it at its
    /// released length (<see cref="RuntimeApi.FileReleasedRecord"/>) and <paramref name="extents"/> its extent table
    /// expression or null — never re-read from the record area after the statement.</summary>
    internal void EmitReleasedRecordAlsoAvailable(FileModel file, Place released, string releasedRecord, string? extents)
    {
        if (io.AreaCharacterViewFor(file, released.Item) is { } chars) ctx.Writer.Node(io.ImageInto(ctx.NodeBuilder, chars, FileDoors.Image(ctx.NodeBuilder, releasedRecord), storesIntoOwnItem: false));
        foreach (var record in file.OutOfLineRecordsOfArea(released.Item))
            if (places.Of(record) is { } place)
                io.Read.EmitOutOfLineInto(place, releasedRecord, extents ?? "null");
    }
}
