## PB6999: the input-output store primitives return statement nodes

**Mechanism.** Four emit-tree conversions (PB6975, PB6977, PB6978, PB6979) stopped at the same wall: the store primitives every
input-output emitter shares wrote their text through `ctx.Writer` themselves, so a member that called one could not become nodes.
`SequentialIoEmitter.EmitImageInto` (a READ, RETURN, communication, messaging or APPLY COMMIT restore distributing an image into a
record area, §2023:14.9.30.4 GR13c, §2023:14.9.34.4 GR3) and `SequentialIoEmitter.EmitStoreFileStatus` (the I-O status stored into
the FILE STATUS item, §2023:12.4.5.8.4 GR1) were the two.

**Re-probe.** On this tree (`dotnet build` 0 warnings 0 errors) both primitives were `void` members of the hatch ratchet, writing
`w.Line(PlaceRenderer.WriteRecordAreaImage(...))`, `ReceivingStore.StorageArea(...)` and `PlaceRenderer.Write(place, status)`; the
four notes' members reached them through 29 call sites.

**Fix shape (the decision is in kb/Work PB6999).** A primitive cannot be nodes only while `PlaceTree` refuses some places (a
REDEFINES view's window, a level-66 alias, a group with no image, a native numeric record, a unit with no program class), and a raw-text
member renamed or re-typed is a new ratchet member. So each keeps its name and parameters and RETURNS the statement: the nodes of the
new `Verbs/RecordAreaStore.cs` (file input-output family) where `PlaceTree` builds the place, else its old text recorded as one run
(`CodeWriter.OpenStatements`). `PlaceTree` gains `WriteRecordAreaImage` and `WriteFullGroupImage`, the twins of `PlaceRenderer`'s;
the storage-area decode node (`IsCharacterArea`, `StorageCharacters`) moves from `GroupMove` to `ReceivingStore`, beside its text,
and serves both the group MOVE into an elementary item and the READ into an elementary record area. Every caller places the
statement with `CodeWriter.Node`. `EmitStoreFileStatus` returns null for a file with no FILE STATUS clause.

**Half.** The sending channel `RecordAreaImage.Of` (APPLY COMMIT's save, a WRITE's image) has no node twin yet, and PB6978/PB6979
call other `PlaceRenderer` writes; PB6999 stays `half` and keeps PB6977, PB6978, PB6979 blocked; PB6975 is released.

**Goldens.** None: a behaviour-neutral conversion. `RecordAreaStoreTests` holds the shape (ten file input-output statement nodes for
six FILE STATUS stores and four character record areas, the printed stores, a native numeric record kept as one recorded run).

**Rows.** None (`closes_rows: []`, a conversion that moves no conformance row).
