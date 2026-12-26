// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE STORAGE CELLS OF A DATA FOREST'S CELL-BACKED RECORDS AS MEMBERS OF THE TYPE THAT DECLARES THEM: an EXTERNAL record area's run-unit cell (ISO §2023:13.18.22.4 GR4b), an
/// ADDRESS-OF-taken record's cell (§2023:8.4.3.11), a BASED item's implicit data-address pointer and its dereferencing cell (§2023:13.18.5), and the values an activation starts
/// the per-activation ones from (§2023:8.6.4). One renderer for a program class, an object and a factory: what each declares is the same, so what reads a cell never asks which
/// kind of type holds it.
/// </summary>
internal static class ObjectCellEmitter
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly EmitType CellType = RuntimeRefs.Types.StorageCell;

    /// <summary>The EXTERNAL record-area backings of a data forest as member nodes of the type <paramref name="self"/> (ISO §2023:13.18.22.4 GR4b / §2023:8.6.7):
    /// each <c>FD … IS EXTERNAL</c> record 01 re-bases onto a run-unit <c>ExternalStore</c> cell keyed by the FD name, so every describer (a program AND an
    /// object/factory) sees ONE shared record area. Shared by the program class (<c>ProgramClassEmitter.EmitProgramClass</c>) and the OO type-half (M2-OO-1i inc 5): a class
    /// EXTERNAL FD needs the same backing property, and <c>LinkageBinder.CallBindExternalAndGlobal</c> populates <c>Linkage.ExternalBackings</c> on the class binder too (it runs
    /// in <c>BindResolve</c>).</summary>
    public static ImmutableArray<EmitMember> ExternalBackings(EmitContext ctx, EmitBuilder b, DataBindResult data, ModuleType self)
    {
        using var family = b.Family(EmitFamily.ExternalAndGlobalData);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var ext in data.Linkage.ExternalBackings)
        {
            // §2023:13.18.63.4 GR4a: a PLAIN external item's VALUE takes effect only during INITIALIZE, so its cell seeds
            // with the category-DEFAULT initial image. §2023:11.9.10.4 GR7: a CONSTANT RECORD is the ONE external item
            // initialized at initial state, so its cell seeds with the VALUE-composed image. ⛔ ONE SEEDER, ONE FLAG
            // (ImageInitializer.ImageInitOf, what RecordStructEmitter uses for every other character area): two seeders
            // composing different bytes for one cell is how a COMP-5, float or INDEX leaf once seeded with ASCII '0'
            // characters where its own codec writes the zero ENCODING. ISO mandates no initial value for a plain EXTERNAL
            // item (§2023:14.6.2.3.3 leaves it undefined), so this is consistency, not a corrected answer.
            // The byte image and the area's MANAGED SLOTS are two halves of ONE StorageCell, which every view of the area reads and stores through.
            members.Add(b.Stamp(new PropertyDecl(ext.CellClrName, CellType, Nullability.Oblivious, false, Visibility.Private,
                b.Block(b.Return(b.Call(RuntimeRefs.ExternalStore.Cell, null, b.Constant(Str, ext.ExternalName),
                    b.Constant(new PrimitiveType(Primitive.Int32), ext.Width), new DataEmitter(ctx).ExternalCellFactory(ext)))))) with
            { Comments = [OwnLine(b, "EXTERNAL — ONE storage copy per run unit (ISO §2023:8.6.7); survives CANCEL (§2023:14.9.5.4 GR8)")] });
        }
        return members.ToImmutable();
    }

    /// <summary>The data-pointer members of a data forest as member nodes of the type <paramref name="self"/> (ISO §2023:13.18.5 BASED / §2023:8.4.3.11 ADDRESS OF):
    /// each ADDRESS-OF-taken record's <c>StorageCell</c>, and each BASED root's implicit data-address pointer and its deref cell.
    /// ⛔ THE ONE RENDERER for the program class AND the OO type-halves: a class whose emitter declared only the data fields had to REFUSE every BASED item and
    /// ADDRESS OF target, since the members the bound places name did not exist.
    /// <para>Storage duration follows the owning section. The cell and the data-address pointer of a RECURSIVE unit's static WS are fields of the unit's static storage
    /// (<see cref="StaticBackings"/>; §2023:13.5.4 GR1); a method LOCAL-STORAGE / LINKAGE root's member is per ACTIVATION, so it is not <c>readonly</c>: <see cref="MethodEmitter.EmitMethod"/>
    /// re-seeds it on entry (<see cref="ActivationPointerSeeds"/>) and restores the activator's on exit.</para></summary>
    public static ImmutableArray<EmitMember> PointerBackings(EmitContext ctx, EmitBuilder b, DataBindResult data, ModuleType self)
    {
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var (cellField, canonical, cellWidth) in data.StorageTier.AddressableBackings)
        {
            // The storage duration (§2023:8.6.4) is classified ONCE, when the result is made (DataBindResult.LifetimeOfCell): the same answer decides who ENDS the
            // cell's life. A method's LOCAL-STORAGE / LINKAGE cell and a program's LOCAL-STORAGE cell are re-seeded at each activation
            // (ActivationPointerSeeds), so neither is readonly.
            var lifetime = data.LifetimeOfCell(cellField);
            if (lifetime == CellLifetime.Static) continue;
            members.Add(CellField(ctx, b, cellField, canonical, cellWidth, isReadOnly: lifetime != CellLifetime.Activation, Visibility.Private));
        }
        foreach (var (cellProp, addrField, positions) in data.StorageTier.BasedBridges)
        {
            bool isStatic = data.StorageTier.IsStaticMember(addrField);
            var pointer = RuntimeRefs.Types.ManagedPointer;
            if (!isStatic) members.Add(AddressField(b, addrField, Visibility.Private));
            // The byte image and the addressed area's MANAGED SLOTS are two halves of ONE StorageCell, and the GR3/GR4 loud deref is on the cell, so both halves see
            // the same null and bounds verdict.
            var deref = b.Call(RuntimeRefs.CobolPtr.Deref, null,
                b.Load(isStatic ? StaticStorage.Member(b, self, addrField, pointer) : b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, addrField, pointer, false))),
                b.Constant(new PrimitiveType(Primitive.Int64), (long)positions));
            members.Add(b.Stamp(new PropertyDecl(cellProp, CellType, Nullability.Oblivious, false, Visibility.Private, b.Block(b.Return(deref)))) with
            { Comments = [OwnLine(b, "BASED deref bridge (GR3/GR4 loud)")] });
        }
        return members.ToImmutable();
    }

    /// <summary>The cells and data-address pointers of <paramref name="data"/>'s static items, as fields of the unit's static storage (<see cref="StaticStorage"/>;
    /// §2023:13.5.4 GR1): those <see cref="PointerBackings"/> leaves out of the unit's own class. The storage's <c>__Reset</c> re-seeds a cell in place and returns a pointer to
    /// NULL (§2023:14.6.2.3.2 actions 2 and 5).</summary>
    public static IEnumerable<EmitMember> StaticBackings(EmitContext ctx, EmitBuilder b, DataBindResult data)
    {
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        foreach (var (cellField, canonical, cellWidth) in data.StorageTier.AddressableBackings)
            if (data.LifetimeOfCell(cellField) == CellLifetime.Static)
                yield return CellField(ctx, b, cellField, canonical, cellWidth, isReadOnly: true, Visibility.Internal);
        foreach (var (_, addrField, _) in data.StorageTier.BasedBridges)
            if (data.StorageTier.IsStaticMember(addrField))
                yield return AddressField(b, addrField, Visibility.Internal);
    }

    /// <summary>The cell of an ADDRESS-OF-taken record, a field that holds the record's storage.</summary>
    private static FieldDecl CellField(EmitContext ctx, EmitBuilder b, string cell, DataItem canonical, int width, bool isReadOnly, Visibility visibility) =>
        b.Stamp(new FieldDecl(cell, CellType, Nullability.Oblivious, false, isReadOnly, visibility, [], new DataEmitter(ctx).NewCellNode(canonical, width))) with
        { Comments = [Note(b, "ADDRESS-OF-taken record — cell storage (ISO §2023:8.4.3.11; Phase-4b inc 2)")] };

    /// <summary>The implicit data-address pointer of a BASED item.</summary>
    private static FieldDecl AddressField(EmitBuilder b, string field, Visibility visibility) =>
        b.Stamp(new FieldDecl(field, RuntimeRefs.Types.ManagedPointer, Nullability.Oblivious, false, false, visibility, [], b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)))) with
        { Comments = [Note(b, "implicit data-address pointer (ISO §2023:13.18.5.4 GR2 — initially NULL)")] };

    /// <summary>⛔ THE CELLS OF A DATA FOREST'S CELL-BACKED CLASSES THAT ARE PROPERTIES of the unit's class: an EXTERNAL area's cell (a getter over the
    /// run unit's one cell, §2023:8.6.7) and a BASED item's dereferencing cell. <see cref="ExternalBackings"/> and
    /// <see cref="PointerBackings"/> declare each so, and <c>PlaceTree</c> reads a cell named here through its getter, as a value and never as a field. An ADDRESS-OF-taken
    /// record's cell is a field.</summary>
    public static IEnumerable<string> CellProperties(DataBindResult data) =>
        data.Linkage.ExternalBackings.Select(static ext => ext.CellClrName).Concat(data.StorageTier.BasedBridges.Select(static bridge => bridge.CellProp));

    /// <summary>The implicit data-address pointer of each BASED item of the data forest (<see cref="PointerBackings"/> or <see cref="StaticBackings"/> declares each): the
    /// members a <c>PositionPointerOffset</c> reads.</summary>
    public static IReadOnlySet<string> PointerFields(DataBindResult data) =>
        data.StorageTier.BasedBridges.Select(static bridge => bridge.AddrField).ToHashSet(StringComparer.Ordinal);

    /// <summary>⛔ THE MEMBER FORM THE TWO BACKING RENDERERS DECLARE A CELL IN: whether the cell of the cell-backed class <paramref name="cls"/> of a program whose data is <paramref name="data"/> is a PROPERTY. An
    /// ADDRESS-OF-taken record's cell is a field that holds its storage (<see cref="StorageTierSlice.AddressableCellOf"/>); an EXTERNAL record's cell and a BASED root's deref
    /// cell are computed on every read.</summary>
    public static bool CellIsProperty(DataBindResult data, RedefinesClass cls) => !data.StorageTier.AddressableCellOf.ContainsKey(cls);

    /// <summary>⛔ THE PER-ACTIVATION DATA-POINTER SEEDS — ONE function for the method arm AND the
    /// cached-singleton program arm (<c>ActivatedFormalEmitter.EmitCallMethod</c>): for each cell-backed root of
    /// <paramref name="roots"/> — the activation's LOCAL-STORAGE roots, its non-formal LINKAGE roots and the temporaries of its statements — the member and
    /// the fresh value an activation starts from. A BASED root's implicit pointer starts NULL (§2023:13.18.5.4 GR2 "The implicit
    /// data-address pointer has an initial value of NULL"; §2023:14.6.2.3.2 action 5 for local storage, and §2023:8.6.5 ends a
    /// linkage-section association "at the end of the execution of the runtime element"); an ADDRESS-OF-taken record
    /// starts a fresh cell holding its initial image (§2023:8.6.4 — local storage is "allocated and set to initial state each
    /// time the runtime element containing them is activated"). These are exactly the storage channels the root-field
    /// re-initialization loops skip (a cell-backed root has no root field), so every loop that re-initializes automatic
    /// data for an activation also emits these. Each is the member of the type <paramref name="self"/> (a root of an activation has no static storage), the
    /// fresh value — the cell seeded with the SAME VALUE-honoring image the member's declaration takes (<c>DataEmitter.NewCellNode</c>; a default image loses VALUE) — and
    /// the statement that ends this activation's life of a cell at its exit (§2023:8.6.4: LOCAL-STORAGE "persists while that instance of the runtime element is in active
    /// state"); a BASED pointer owns no storage, so it has none.</summary>
    public static IEnumerable<ActivationPointerSeed> ActivationPointerSeeds(EmitContext ctx, EmitBuilder b, ModuleType self, DataBindResult data, IEnumerable<DataItem> roots)
    {
        foreach (var root in roots)
        {
            if (root.Class is not { IsCellBacked: true } cls || !ReferenceEquals(cls.Canonical, root)) continue;
            if (cls.BasedPointerField is { } addr)
                yield return new(new FieldRef(self, addr, RuntimeRefs.Types.ManagedPointer, false),
                    b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)), null);
            else if (data.StorageTier.AddressableCellOf.TryGetValue(cls, out var cell))
            {
                var member = new FieldRef(self, cell, CellType, false);
                yield return new(member, new DataEmitter(ctx).NewCellNode(root, cls.Width),
                    b.Do(b.Call(RuntimeRefs.StorageCell.End, b.Load(ActivationPointerSeed.At(b, member)), b.Constant(RuntimeRefs.Types.StorageEnd, (int)StorageEnd.ActivationEnded))));
            }
        }
    }

    private static Comment Note(EmitBuilder b, string text) => b.Stamp(new Comment(text, CommentPlacement.EndOfLine));

    /// <summary>A comment on its own line before a member that prints on more than one line (a property, whose printer allows no end-of-line comment).</summary>
    private static Comment OwnLine(EmitBuilder b, string text) => b.Stamp(new Comment(text, CommentPlacement.OwnLine));
}
