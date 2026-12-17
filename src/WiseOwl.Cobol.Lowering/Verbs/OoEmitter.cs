// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Lowering.Tree;

/// <summary>The OO EMIT half (P7 Step 9m, BATCH-3b; direct-wired at 9n — the BIND half stays on the
/// CSharpEmitter bind-host facade behind the P6→P9 <c>IOoBindHost</c> seam): class/factory/interface unit
/// emission, INVOKE (typed · instance · D10 universal), SET object-ref, and the per-method LOCAL dispatcher.
/// RUN-UNIT scope — reads the per-unit collaborators through the LIVE <see cref="ProgramEmitter.Current"/>
/// root: class-unit emission RE-CREATES the whole per-unit set mid-run (<see cref="ProgramEmitter.BeginUnit"/>),
/// so captured copies would go stale (the coupling-census hazard). The interface-data forests, the adapters and the
/// imported types arrive from the immutable <c>BoundCompilation</c> (never the bind host's session state), and no OO
/// answer is asked of the class table: the binder wrote each into the bound data.
/// <para>Every class and interface carries its <c>[CobolUnit]</c>, and under <c>--repository-update on</c> its whole record
/// (DESIGN-external-repository §7.1, §9.1) — the class's or interface's facts, each method's on the CLR method that implements
/// it, each property's on the type of its accessors (§2023:6.2). The record is the one the binder wrote (<see cref="OoClassUnit.Record"/>,
/// <paramref name="ifaceRecords"/>): this emitter transcribes it and never encodes one.</para></summary>
internal sealed partial class OoEmitter(DispatchState dispatch, EcState ecState,
    ProgramEmitter program,
    IReadOnlyDictionary<OoInterfaceSymbol, DataBindResult> ifaceData,
    IReadOnlyDictionary<OoInterfaceSymbol, RepositoryRecord> ifaceRecords,
    IReadOnlyList<AdapterPair> adapters,
    ImportedTypes imported,
    ExpansionPlacements expansions)
{
    /// <summary>A <see cref="Place"/> over a METHOD BOUNDARY ROOT — the ONE thing that lets the OO boundary join
    /// the group-image channel every other operand path already uses.
    /// <para>A method's LINKAGE / LOCAL-STORAGE roots are C# LOCALS, not fields (§2023:8.6.4 — re-initialized each
    /// activation), so there was no <see cref="Place"/> to hand <see cref="PlaceRenderer"/> and the three
    /// boundary sites spelled <c>.AsImage()</c> / <c>.FromImage(</c> themselves, with no capability guard and no
    /// window arm. A root local is structurally an <see cref="AccessPath"/> of exactly one
    /// <see cref="LocalRootSegment"/> over the root's identity (<see cref="DataItem.ActivationLocal"/>), so
    /// building it here costs nothing and buys the ONE reader's whole arm list, including any arm added to it later.</para>
    /// <para>⛔ NEVER used for a Tier-B REDEFINES canonical: that root's storage IS its string backing local
    /// (<c>MethodRedefinesBackingDecl</c>), whose width is the CLASS width — a wider level-01 redefiner needs
    /// the full backing (§2023:13.18.44.3 SR8) — not the canonical VIEW's width. Every caller tests
    /// <c>MethodRedefinesBackingDecl</c> first and takes that arm, so the place built here is always a plain
    /// struct root: never a <c>RedefViewPlace</c>, never an <c>OdoGroupPlace</c> (a method boundary carries the
    /// FULL allocation, §2023:14.2.3 GR8, exactly as <c>CallEmitter.CallStringRead</c> derives for CALL).</para></summary>
    private static Place MethodRootPlace(DataItem root) =>
        new MemberPlace(new AccessPath([LocalRootSegment.ForField(ActivationLocalOf(root), root)]), root);

    /// <summary>The declaration of the local a method activation holds one of its roots in (<see cref="PlaceTree.DeclareRoot"/>), so the places of the method's body that start
    /// at it build: <paramref name="init"/> is its initializer as the boundary code spells it.</summary>
    private void RootLocal(CodeWriter w, LocalRootSegment root, string init, string comment)
    {
        var tree = Ctx.Tree!;
        var b = tree.Builder;
        var local = tree.Places.DeclareRoot(root);
        var declaration = b.LocalDecl(local, b.Text(init, local.Type));
        w.Node(w.IsCapturingText ? declaration : b.Commented(declaration, comment));
    }

    /// <summary>The local that holds a METHOD root's own storage, the identity <c>OoDataBinder.BindMethodData</c> gave it
    /// (ISO §2023:8.6.4). Its declaration and every read spell it through <see cref="LocalNames.Of"/>, so they
    /// cannot name two locals.</summary>
    private static MethodLocal ActivationLocalOf(DataItem root) =>
        root.ActivationLocal ?? throw new InvalidOperationException(
            $"OO method: the data root '{root.CobolName}' carries no activation local (OoDataBinder.BindMethodData sets one on every method root)");

    /// <summary>The declaration of a METHOD Tier-B REDEFINES canonical's string backing local, or null when
    /// <paramref name="root"/> is no such canonical (<see cref="DataEmitter.MethodRedefinesBackingDecl"/>): its initializer,
    /// and its name spelled from the class's local identity (<see cref="RedefinesClass.BackingLocal"/>), the
    /// identity every access path to the backing starts at.</summary>
    private static (string Name, MethodLocal Local, string Init)? MethodBackingDecl(DataEmitter fields, DataItem root) =>
        fields.MethodRedefinesBackingDecl(root) is { } decl
            ? root.Class?.BackingLocal is { } backing ? (LocalNames.Of(backing), backing, decl.Init)
                : throw new InvalidOperationException($"OO method: the Tier-B canonical '{root.CobolName}' declares a backing local its class has no identity for")
            : null;

    /// <summary>⛔ THE ONE VALUE A METHOD LINKAGE ROOT HANDS BACK ACROSS THE ACTIVATION BOUNDARY — the BY REFERENCE
    /// copy-out (§2023:14.2.3 GR8) and the RETURNING delivery (§2023:14.9.23.4 GR8) both read it, so the storage arms
    /// cannot drift between them: a Tier-B REDEFINES canonical's string backing local; an ADDRESS-OF-taken
    /// root's addressable cell (<see cref="MethodCellFormalLoad"/>); a variable-length or fixed
    /// group's image; else the root's own local.</summary>
    private string MethodBoundaryValue(DataEmitter fields, DataItem root, string what) =>
        MethodBackingDecl(fields, root) is { } bk ? bk.Name
        : root.Class is { Tier: RedefinesTier.StringCanonical, IsCellBacked: true } ? MethodCellFormalLoad(root)
        : OoVarGroupCarried(root) ? PlaceRenderer.VarGroupBoundaryImage(MethodRootPlace(root), what + " of")
        // A bit / national group hands back its ELEMENTARY value, an alphanumeric group its image — the CALL
        // boundary's ONE read, so the method ABI and the program ABI cannot speak two alphabets.
        : root.IsAsIfElementary ? CallEmitter.CallStringRead(MethodRootPlace(root))
        // A strong group with no character image hands back its leaf vector.
        : ActivationCrossing.LeafCarried(root) ? PlaceRenderer.GroupLeaves(MethodRootPlace(root))
        : root.IsGroup ? PlaceRenderer.GroupImage(MethodRootPlace(root), what)
        : LocalNames.Of(ActivationLocalOf(root));

    /// <summary>An ADDRESS-OF-taken method LINKAGE root (method arm) lives in its per-activation
    /// <c>StorageCell</c> (<see cref="ActivationPointerSeeds"/>), so its crossing value is read from that storage: a
    /// root that crosses as characters (<see cref="OoCrossingType"/> <c>string</c> — a group, or an elementary item
    /// stored as its image) is the cell's whole backing image; a typed crossing reads the item through its
    /// place (the window over the cell).</summary>
    private string MethodCellFormalLoad(DataItem root) =>
        // A character crossing through the CALL boundary's ONE reader: a group's image, a bit / national
        // group's ELEMENTARY value — never the cell's raw backing, whose packed bits are not the crossing's alphabet
        // (a bit-group area formal over an argument with no cell would read `0011` for B"1010").
        OoCrossingType(root) == "string" ? CallEmitter.CallStringRead(MethodCellPlace(root))
        // A variable-length group crosses as its §2023:8.5.1.12 component carrier (its area is a cell).
        : OoVarGroupCarried(root) ? PlaceRenderer.VarGroupBoundaryImage(MethodCellPlace(root), "OO method boundary value of")
        // A strong group with no character image crosses as its leaf vector — the cell's managed slots.
        : ActivationCrossing.LeafCarried(root) ? PlaceRenderer.GroupLeaves(MethodCellPlace(root))
        : PlaceRenderer.Read(MethodCellPlace(root));

    /// <summary>The inverse of <see cref="MethodCellFormalLoad"/>: store the argument into the root's cell — a formal's
    /// copy-in, so a boundary copy that records no receiving reference (<see cref="CallEmitter.BoundaryCopyWrite"/>).</summary>
    private string MethodCellFormalStore(DataItem root, string value) =>
        OoCrossingType(root) == "string" ? CallEmitter.BoundaryCopyWrite(MethodCellPlace(root), value)
        : OoVarGroupCarried(root) ? PlaceRenderer.WriteVarGroupImage(MethodCellPlace(root), value, "OO method formal copy-in of",
            formalStorage: true)
        : ActivationCrossing.LeafCarried(root) ? PlaceRenderer.WriteGroupLeaves(MethodCellPlace(root), value)
        : PlaceRenderer.Write(MethodCellPlace(root), value);

    private Place MethodCellPlace(DataItem root) =>
        Places.Of(root) ?? throw new InvalidOperationException(
            $"OO method: the ADDRESS-OF-taken LINKAGE root '{root.CobolName}' resolved to no place");

    private UnitEmitters U => program.Current;
    private EmitContext Ctx => U.Ctx;

    /// <summary>The module's static field holding a §2023:8.5.1.12 atom array (<see cref="GroupAtomTable"/>).</summary>
    private string Atoms(GroupAtom[] shape) => Ctx.Atoms.Ref(shape);
    private NumericRenderer Num => U.Num;
    private PlaceTable Places => U.Places;

    /// <summary>The EXTERNAL record-area backings of a data forest as member nodes of the type <paramref name="self"/> (ISO §2023:13.18.22.4 GR4b / §2023:8.6.7):
    /// each <c>FD … IS EXTERNAL</c> record 01 re-bases onto a run-unit <c>ExternalStore</c> cell keyed by the FD name, so every describer (a program AND an
    /// object/factory) sees ONE shared record area. Shared by the program class (<c>ProgramClassEmitter.EmitProgramClass</c>) and the OO type-half (M2-OO-1i inc 5): a class
    /// EXTERNAL FD needs the same backing property, and <c>LinkageBinder.CallBindExternalAndGlobal</c> populates <c>Linkage.ExternalBackings</c> on the class binder too (it runs
    /// in <c>BindResolve</c>).</summary>
    public ImmutableArray<EmitMember> ExternalBackings(EmitBuilder b, DataBindResult data, ModuleType self)
    {
        using var family = b.Family(EmitFamily.ExternalAndGlobalData);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        var bridges = CellBackingBridges(data);
        foreach (var ext in data.Linkage.ExternalBackings)
        {
            // §2023:13.18.63.4 GR4a: a PLAIN external item's VALUE takes effect only during INITIALIZE, so its cell seeds
            // with the category-DEFAULT initial image. §2023:11.9.10.4 GR7: a CONSTANT RECORD is the ONE external item
            // initialized at initial state, so its cell seeds with the VALUE-composed image. ⛔ ONE SEEDER, ONE FLAG
            // (ImageInitializer.ImageInitOf, what RecordStructEmitter uses for every other string backing): two seeders
            // composing different bytes for one cell is how a COMP-5, float or INDEX leaf once seeded with ASCII '0'
            // characters where its own codec writes the zero ENCODING. ISO mandates no initial value for a plain EXTERNAL
            // item (§2023:14.6.2.3.3 leaves it undefined), so this is consistency, not a corrected answer.
            // The seed is the record's image, or the factory of the cell when a dynamic-length VALUE seeds its dynamic half.
            EmitExpr seed = new DataEmitter(Ctx).ExternalCellSeed(ext);
            MethodRef cellOf = seed.Type is PrimitiveType { Kind: Primitive.String } ? RuntimeRefs.ExternalStore.Cell_String_String : RuntimeRefs.ExternalStore.Cell_String_Func_StorageCell;
            // ⛔ THE CELL FIRST, THE BACKING OVER IT: the byte image and the area's MANAGED SLOTS are two halves of ONE StorageCell, so naming
            // the cell once and defining the backing as `ref {cell}.Ref` makes that an identity rather than two expressions that happen to agree.
            members.Add(b.Stamp(new PropertyDecl(ext.CellClrName, CellType, Nullability.Oblivious, false, Visibility.Private,
                b.Block(b.Return(b.Call(cellOf, null, b.Constant(Str, ext.ExternalName), seed))))) with
            { Comments = [OwnLine(b, "EXTERNAL — ONE storage copy per run unit (ISO §2023:8.6.7); survives CANCEL (§2023:14.9.5.4 GR8)")] });
            members.Add(RefBacking(b, ext.BackingClrName, isStatic: bridges[ext.BackingClrName], b.Call(Getter(self, ext.CellClrName, isStatic: false), b.Load(b.ThisAt(self)))));
        }
        return members.ToImmutable();
    }

    /// <summary>The data-pointer members of a data forest as member nodes of the type <paramref name="self"/> (ISO §2023:13.18.5 BASED / §2023:8.4.3.11 ADDRESS OF):
    /// each ADDRESS-OF-taken record's <c>StorageCell</c> and its backing bridge, and each BASED root's implicit data-address pointer, its deref cell and its backing.
    /// ⛔ THE ONE RENDERER for the program class AND the OO type-halves: a class whose emitter declared only the data fields had to REFUSE every BASED item and
    /// ADDRESS OF target, since the members the bound places name did not exist.
    /// <para>Storage duration follows the owning section. A RECURSIVE unit's static-WS based root and a method WORKING-STORAGE root emit STATIC members (§2023:13.5.4 GR1 /
    /// §2023:8.6.4 static items, one copy on the class); a method LOCAL-STORAGE / LINKAGE root's member is per ACTIVATION, so it is not <c>readonly</c>: <see cref="EmitMethod"/>
    /// re-seeds it on entry (<see cref="ActivationPointerSeeds"/>) and restores the activator's on exit.</para></summary>
    public ImmutableArray<EmitMember> PointerBackings(EmitBuilder b, DataBindResult data, ModuleType self)
    {
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        var bridges = CellBackingBridges(data);
        EmitExpr? Receiver(bool isStatic) => isStatic ? null : b.Load(b.ThisAt(self));
        foreach (var (backing, cellField, canonical, cellWidth) in data.StorageTier.AddressableBackings)
        {
            // The storage duration (§2023:8.6.4) is classified ONCE, when the result is made (DataBindResult.LifetimeOfCell): the same answer decides who ENDS the
            // cell's life. A method's LOCAL-STORAGE / LINKAGE cell and a program's LOCAL-STORAGE cell are re-seeded at each activation
            // (ActivationPointerSeeds), so neither is readonly.
            var lifetime = data.LifetimeOfCell(cellField);
            bool isStatic = bridges[backing];
            members.Add(b.Stamp(new FieldDecl(cellField, CellType, Nullability.Oblivious, isStatic, IsReadOnly: lifetime != CellLifetime.Activation, Visibility.Private, [],
                new DataEmitter(Ctx).NewCellNode(canonical, cellWidth))) with
            { Comments = [Note(b, "ADDRESS-OF-taken record — cell storage (ISO §2023:8.4.3.11; Phase-4b inc 2)")] });
            members.Add(RefBacking(b, backing, isStatic, b.Load(b.FieldAt(Receiver(isStatic), new FieldRef(self, cellField, CellType, isStatic)))));
        }
        foreach (var (backing, cellProp, addrField, width) in data.StorageTier.BasedBridges)
        {
            // A RECURSIVE unit's static-WS based root, and a method WORKING-STORAGE based root, emits its bridge STATIC (§2023:13.5.4 GR1 / §2023:8.6.4 static
            // items, one copy on the class); the RECURSIVE one is reset to NULL by __ResetStatics (§2023:14.6.2.3.2 action 5).
            bool isStatic = bridges[backing];
            var pointer = RuntimeRefs.Types.ManagedPointer;
            members.Add(b.Stamp(new FieldDecl(addrField, pointer, Nullability.Oblivious, isStatic, IsReadOnly: false, Visibility.Private, [],
                b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)))) with
            { Comments = [Note(b, "implicit data-address pointer (ISO §2023:13.18.5.4 GR2 — initially NULL)")] });
            // ⛔ THE CELL FIRST, THE BACKING OVER IT: the byte image and the addressed area's MANAGED SLOTS are two halves of ONE StorageCell, and
            // the GR3/GR4 loud deref happens once, on the cell, so both halves see the same null and bounds verdict.
            var deref = b.Call(RuntimeRefs.CobolPtr.Deref, null, b.Load(b.FieldAt(Receiver(isStatic), new FieldRef(self, addrField, pointer, isStatic))),
                b.Constant(new PrimitiveType(Primitive.Int64), (long)width));
            members.Add(b.Stamp(new PropertyDecl(cellProp, CellType, Nullability.Oblivious, isStatic, Visibility.Private, b.Block(b.Return(deref)))) with
            { Comments = [OwnLine(b, "BASED deref bridge (GR3/GR4 loud)")] });
            members.Add(RefBacking(b, backing, isStatic, b.Call(Getter(self, cellProp, isStatic), Receiver(isStatic))));
        }
        return members.ToImmutable();
    }

    /// <summary>⛔ THE CELLS OF A DATA FOREST'S CELL-BACKED CLASSES THAT ARE PROPERTIES, each name to whether it is static: an EXTERNAL area's cell (an instance getter over the
    /// run unit's one cell, §2023:8.6.7) and a BASED item's dereferencing cell (static where its data-address pointer is). <see cref="ExternalBackings"/> and
    /// <see cref="PointerBackings"/> declare each so, and <c>PlaceTree</c> reads a cell named here through its getter, as a value and never as a field. An ADDRESS-OF-taken
    /// record's cell is a field.</summary>
    public static IReadOnlyDictionary<string, bool> CellProperties(DataBindResult data)
    {
        var cells = new Dictionary<string, bool>(StringComparer.Ordinal);
        foreach (var ext in data.Linkage.ExternalBackings) cells[ext.CellClrName] = false;
        foreach (var (_, cellProp, addrField, _) in data.StorageTier.BasedBridges) cells[cellProp] = data.StorageTier.StaticBasedBridgeAddrs.Contains(addrField);
        return cells;
    }

    /// <summary>⛔ THE BACKING BRIDGES OF A DATA FOREST'S CELL-BACKED CLASSES, each name to whether its member is static: an EXTERNAL record area's (an instance member over
    /// the run unit's one cell, §2023:8.6.7), an ADDRESS-OF-taken record's (static where its cell's storage duration is, <see cref="DataBindResult.LifetimeOfCell"/>) and a
    /// BASED root's (static where its data-address pointer is). The one answer: <see cref="ExternalBackings"/> and <see cref="PointerBackings"/> declare each bridge so, and
    /// <c>PlaceTree</c> reads a backing named here through the bridge's getter, never as a field.</summary>
    public static IReadOnlyDictionary<string, bool> CellBackingBridges(DataBindResult data)
    {
        var bridges = new Dictionary<string, bool>(StringComparer.Ordinal);
        foreach (var ext in data.Linkage.ExternalBackings) bridges[ext.BackingClrName] = false;
        foreach (var (backing, cellField, _, _) in data.StorageTier.AddressableBackings) bridges[backing] = data.LifetimeOfCell(cellField) == CellLifetime.Static;
        foreach (var (backing, _, addrField, _) in data.StorageTier.BasedBridges) bridges[backing] = data.StorageTier.StaticBasedBridgeAddrs.Contains(addrField);
        return bridges;
    }

    /// <summary>The implicit data-address pointer of each BASED item of the data forest (<see cref="PointerBackings"/> declares each), to whether it is static: the member a
    /// <c>PositionPointerOffset</c> reads, which <c>PlaceTree</c> names through its declaring class.</summary>
    public static IReadOnlyDictionary<string, bool> PointerFieldStatics(DataBindResult data) =>
        data.StorageTier.BasedBridges.ToDictionary(static bridge => bridge.AddrField, bridge => data.StorageTier.StaticBasedBridgeAddrs.Contains(bridge.AddrField), StringComparer.Ordinal);

    /// <summary>A cell-backed class's backing, <c>private ref string B =&gt; ref cell.Ref;</c>: the by-reference property over the record image of the cell
    /// <paramref name="cell"/> reads.</summary>
    private static PropertyDecl RefBacking(EmitBuilder b, string name, bool isStatic, EmitExpr cell) =>
        b.Stamp(new PropertyDecl(name, new ByRefType(Str, EmitRefKind.Ref), Nullability.Oblivious, isStatic, Visibility.Private,
            b.Block(b.Return(b.AddressOf(b.FieldAt(cell, RuntimeRefs.StorageCell.Ref))))));

    /// <summary>The getter of the <c>StorageCell</c> property <paramref name="name"/> of <paramref name="self"/>.</summary>
    private static MethodRef Getter(ModuleType self, string name, bool isStatic) =>
        new(self, "get_" + name, [], CellType, isStatic, 0, MethodRole.Getter, [], false);

    private static readonly EmitType CellType = RuntimeRefs.Types.StorageCell;
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Void = new(Primitive.Void);

    private static Comment Note(EmitBuilder b, string text) => b.Stamp(new Comment(text, CommentPlacement.EndOfLine));

    /// <summary>A comment on its own line before a member that prints on more than one line (a property, whose printer allows no end-of-line comment).</summary>
    private static Comment OwnLine(EmitBuilder b, string text) => b.Stamp(new Comment(text, CommentPlacement.OwnLine));

    /// <summary>⛔ THE MEMBER FORMS THE TWO BACKING RENDERERS DECLARE, the first of two: whether the Tier-B class <paramref name="cls"/>'s backing is a PROPERTY.
    /// A cell-backed class's backing (an EXTERNAL record's, <see cref="ExternalBackings"/>; an ADDRESS-OF-taken record's or a BASED root's, <see cref="PointerBackings"/>)
    /// is a by-reference property over its cell's <c>Ref</c>; any other class's backing is the string field the data emitter declares. A contained program's GLOBAL bridge reads
    /// the declaring program's member through this answer, so it names a field as a field and a property as its getter.</summary>
    internal static bool BackingIsProperty(RedefinesClass cls) => cls.IsCellBacked;

    /// <summary>The second: whether the cell of the cell-backed class <paramref name="cls"/> of a program whose data is <paramref name="data"/> is a PROPERTY. An
    /// ADDRESS-OF-taken record's cell is a field that holds its storage (<see cref="StorageTierSlice.AddressableCellOf"/>); an EXTERNAL record's cell and a BASED root's deref
    /// cell are computed on every read.</summary>
    internal static bool CellIsProperty(DataBindResult data, RedefinesClass cls) => !data.StorageTier.AddressableCellOf.ContainsKey(cls);

    /// <summary>⛔ THE PER-ACTIVATION DATA-POINTER SEEDS — ONE function for the method arm AND the
    /// cached-singleton program arm (<c>ActivatedFormalEmitter.EmitCallMethod</c>): for each cell-backed root of
    /// <paramref name="roots"/> — the activation's LOCAL-STORAGE roots and its non-formal LINKAGE roots — the member and
    /// the fresh value an activation starts from. A BASED root's implicit pointer starts NULL (§2023:13.18.5.4 GR2 "The implicit
    /// data-address pointer has an initial value of NULL"; §2023:14.6.2.3.2 action 5 for local storage, and §2023:8.6.5 ends a
    /// linkage-section association "at the end of the execution of the runtime element"); an ADDRESS-OF-taken record
    /// starts a fresh cell holding its initial image (§2023:8.6.4 — local storage is "allocated and set to initial state each
    /// time the runtime element containing them is activated"). These are exactly the storage channels the root-field
    /// re-initialization loops skip (a cell-backed root has no root field), so every loop that re-initializes automatic
    /// data for an activation also emits these. Each is the member of the type <paramref name="self"/> (static where <see cref="PointerBackings"/> declares it so), the
    /// fresh value — the cell seeded with the SAME VALUE-honoring image the member's declaration takes (<c>DataEmitter.NewCellNode</c>; a default image loses VALUE) — and
    /// the statement that ends this activation's life of a cell at its exit (§2023:8.6.4: LOCAL-STORAGE "persists while that instance of the runtime element is in active
    /// state"); a BASED pointer owns no storage, so it has none.</summary>
    internal IEnumerable<ActivationPointerSeed> ActivationPointerSeeds(EmitBuilder b, ModuleType self, DataBindResult data, IEnumerable<DataItem> roots)
    {
        foreach (var root in roots)
        {
            if (root.Class is not { IsCellBacked: true } cls || !ReferenceEquals(cls.Canonical, root)) continue;
            if (cls.BasedPointerField is { } addr)
                yield return new(new FieldRef(self, addr, RuntimeRefs.Types.ManagedPointer, data.StorageTier.StaticBasedBridgeAddrs.Contains(addr)),
                    b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)), null);
            else if (data.StorageTier.AddressableCellOf.TryGetValue(cls, out var cell))
            {
                var member = new FieldRef(self, cell, CellType, data.LifetimeOfCell(cell) == CellLifetime.Static);
                yield return new(member, new DataEmitter(Ctx).NewCellNode(root, cls.Width),
                    b.Do(b.Call(RuntimeRefs.StorageCell.End, b.Load(ActivationPointerSeed.At(b, member)), b.Constant(RuntimeRefs.Types.StorageEnd, (int)StorageEnd.ActivationEnded))));
            }
        }
    }

    /// <summary>True when this unit must emit a <c>DescribeExternals()</c> activation-entry registration
    /// (ISO §2023:14.8.4): the compilation group has an enabling EC-EXTERNAL <c>&gt;&gt;TURN</c> somewhere AND the
    /// unit describes any external record or external file connector. False keeps the generated source
    /// byte-identical to a pre-VCR-15 build (zero-scaffolding).</summary>
    public static bool WantsExternalDescribes(DataBindResult data) =>
        data.UnitChecking.ExternalDescribe && (data.Linkage.ExternalBackings.Count > 0 || data.Files.Declared.Any(f => f.IsExternal));

    /// <summary>The <c>DescribeExternals()</c> ABI method as a member node: one <c>ExternalStore.Describe</c> per external
    /// record (§2023:14.8.4.3 / §2023:13.18.22.4 GR6 facts: byte count, record-name VALUE clause spec, strong TYPE name,
    /// CONSTANT RECORD presence) and per external file connector (§2023:14.8.4.2 file-referencing control-item
    /// identities + the §2023:12.4.5.3 GR1 a–m entry fingerprint), each carrying the unit's before-Environment-
    /// division mask (§2023:14.8.4.1). It is an <see cref="ICobolProgram"/> member, not a private callee-body step:
    /// the §2023:14.9.4.4 GR3e check is part of the ACTIVATION ATTEMPT and precedes GR3g's transfer of control, so
    /// the boundary (<c>ProgramTable.CallProgram</c>) calls it before <c>Call</c>, which is what makes
    /// "escaped from <c>Call</c>" an exact test for GR3i's "the program was successfully called".
    /// The main-program entry (<c>Activate</c>) calls it itself. A complete-record REDEFINES
    /// contributes nothing (GR6's explicit exemption: the descriptor is built from the base record only).
    /// The file connector's §2023:12.4.5.3 GR1 identity is the bound <see cref="FileModel.SelectFingerprint"/> and, for item c),
    /// whose agreement is not an equality, the written <see cref="FileModel.RecordDelimiter"/>.</summary>
    /// <param name="b">The builder of the type's members.</param>
    /// <param name="data">The describing element's data.</param>
    /// <param name="unitPath">The describer's run-unit identity (the program's path, or the class half's
    /// <see cref="OoClassSymbol.HalfKey"/>, both rooted at the EXTERNALIZED name).</param>
    /// <param name="classHalf">False for the program ABI's <c>public void DescribeExternals()</c>, whose mask is the unit's own
    /// (<see cref="CheckingSlices.ExternalCheckMask"/>); true for a class half's <c>private static void __DescribeExternals(int __self)</c>, which each method's
    /// prologue passes to <c>ExternalStore.DescribeAtMethodActivation</c> with the METHOD's own mask as <c>__self</c>.</param>
    public MethodDecl ExternalDescribes(EmitBuilder b, DataBindResult data, string unitPath, bool classHalf)
    {
        using var family = b.Family(EmitFamily.ExternalAndGlobalData);
        var int32 = new PrimitiveType(Primitive.Int32);
        var flag = new PrimitiveType(Primitive.Boolean);
        var nullableInt = new GenericInstance(RuntimeRefs.Types.Nullable_1, [int32]);
        EmitExpr Mask() => classHalf ? b.Load(b.ParamAt(0, "__self", int32)) : b.Constant(int32, data.UnitChecking.ExternalCheckMask);
        EmitExpr Text(string? value) => b.Constant(Str, value);
        EmitStmt Describe(string name, EmitExpr descriptor, string note) => b.Commented(b.Do(b.Call(RuntimeRefs.ExternalStore.Describe, null, Text(unitPath), Text(name),
            b.Convert(descriptor, RuntimeRefs.Types.ExternalDescriptor, ConversionKind.Reference), Mask())), note);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var ext in data.Linkage.ExternalBackings)
        {
            // §2023:13.18.22.4 GR6: the ONE description of the record, the one the compile-time agreement compares too
            // (CallExternalBacking.Descriptor); its VALUE identity is the RECORD NAME's own VALUE clause
            // specification, not the subordinate items' clauses.
            var d = ext.Descriptor;
            EmitExpr byteCount = d.ByteCount is { } bc ? b.New(new CtorRef(nullableInt, [int32]), b.Constant(int32, bc)) : b.Constant(nullableInt, null);
            body.Add(Describe(ext.ExternalName, b.New(RuntimeRefs.ExternalRecordDescriptor.New, byteCount, Text(d.ValueImage), Text(d.StrongTypeKey), b.Constant(flag, d.ConstantRecord)),
                "§2023:14.8.4.3 / §2023:13.18.22.4 GR6"));
        }
        foreach (var f in data.Files.Declared.Where(f => f.IsExternal))
        {
            // §2023:14.8.4.2: each reference is the item's identity key, compared at run time for equality only; a present item
            // that is NOT external is marked in the descriptor's own NonExternalItem field, never by a token a reader would have to
            // find in the text, since an AS literal-1 record name inside a key may hold any character.
            var fsId = f.FileStatusOperand is null ? null : f.FileStatusItem?.ExternalItemIdentity(f.FileStatusSubscripts);
            var rkId = f.RelativeKeyOperand is null ? null : f.RelativeKeyItem?.ExternalItemIdentity(f.RelativeKeySubscripts);
            bool nonExternal = (f.FileStatusOperand is not null && fsId is null) || (f.RelativeKeyOperand is not null && rkId is null)
                || (f.Linage?.Operands.Any(op => op.DataName is not null && op.Item?.ExternalItemIdentity(op.Subscripts) is null) ?? false);
            string? ItemRef(string? clauseName, ExternalDataItemIdentity? identity) => clauseName is null ? null
                : identity?.Key ?? "!";   // "!" = the place of an item that is not external; NonExternalItem says so
            // Each LINAGE operand's token is written with its length before it, so the joined text is injective whatever a key holds.
            string? linage = f.Linage is null ? null
                : string.Concat(f.Linage.Operands.Select(op => op.DataName is null
                    ? $"={op.Literal}"
                    : op.Item?.ExternalItemIdentity(op.Subscripts)?.Key ?? "!").Select(tok => $"{tok.Length}:{tok};"));
            string fingerprint = f.SelectFingerprint
                ?? throw new InvalidOperationException($"OoEmitter: the EXTERNAL file '{f.ExternalName}' has no bound entry identity (BackendAnswers writes one for every EXTERNAL file)");
            body.Add(Describe(f.ExternalName!, b.New(RuntimeRefs.ExternalFileDescriptor.New, Text(ItemRef(f.FileStatusOperand?.Name, fsId)),
                    Text(ItemRef(f.RelativeKeyOperand?.Name, rkId)), Text(linage), Text(fingerprint), Text(f.RecordDelimiter), b.Constant(flag, nonExternal)),
                "§2023:14.8.4.2 / §2023:14.8.4.4 / §2023:12.4.5.3 GR1"));
        }
        return classHalf
            ? b.Stamp(new MethodDecl("__DescribeExternals", [b.Stamp(new ParameterDecl("__self", int32, Nullability.Oblivious, null))], new PrimitiveType(Primitive.Void),
                Nullability.Oblivious, IsStatic: true, Visibility.Private, b.Block(body.ToImmutable()), []))
            : b.Stamp(new MethodDecl("DescribeExternals", [], new PrimitiveType(Primitive.Void), Nullability.Oblivious, IsStatic: false, Visibility.Public,
                b.Block(body.ToImmutable()), []));
    }

    /// <summary>⛔ THE FILE CONNECTORS OF AN OBJECT OR FACTORY (M2-OO-1i; ISO §2023:9.3.1, one connector per object; §2023:9.1.4, closed when the object is deleted): a minted-key
    /// field for each instance file, initialized once per object (a field initializer runs before the constructor's base call and body, so the registration sees it live), and
    /// the constructor that runs its base class's parameterless one, then registers each host file under its key (<see cref="UseTierEmitter.FileKey"/>), then constructs the report engines AFTER their FDs register
    /// (REPORT_WRITER_DESIGN §4), then tracks each instance file for the implicit CLOSE. An EXTERNAL file has a static literal key and no field; an SD is the runtime's sort work,
    /// never a host connector. The registration is FileRegistrationEmitter's nodes; the report construction is its emitter's text (a door), a run of it.</summary>
    /// <para>⛔ Nothing else installs here. Dynamic file assignment (ISO §2023:12.4.5.3 GR3 b / §2023:9.1.21) and the LINAGE operand values (§2023:13.18.34.4 GR6b) travel with
    /// the OPEN/WRITE statements that read them, so this constructor and DispatchEmitter's <c>__Activate</c> cannot drift apart on them.</para>
    private ImmutableArray<EmitMember> FileMembers(string csName, EmitType baseType, DataBindResult data, CodeWriter w)
    {
        var hostFiles = data.Files.Declared.Where(f => !f.IsSortMerge).ToList();
        if (hostFiles.Count == 0) return [];
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var self = new ModuleType(csName);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var f in hostFiles.Where(f => f.InstanceKeyField is not null))
            members.Add(b.Stamp(new FieldDecl(f.InstanceKeyField!, Str, Nullability.Oblivious, false, true, Visibility.Private, [],
                b.Call(RuntimeRefs.CobolFile.MintInstanceKey, null, b.Constant(Str, f.CobolName)))));
        UnconvertedStatements Text(Action write)
        {
            var run = w.OpenStatements();
            write();
            return run.Close();
        }
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.AddRange(U.SeqIo.Registration.FileRegistration(U.KeyedIo));   // each file registers under its key: a literal, or this.__fkey_X
        body.Add(Text(() => U.ReportWriter.EmitReportConstruction(w)));   // a REPORT SECTION's engines, after their FDs register
        foreach (var f in hostFiles.Where(f => f.InstanceKeyField is not null))   // closed and dropped when the object is deleted (§2023:9.1.4)
            body.Add(b.Do(b.Call(RuntimeRefs.CobolObject.__TrackInstanceFile, b.Load(b.ThisAt(self)), UseTierEmitter.FileKey(b, f, self))));
        members.Add(b.Stamp(new ConstructorDecl([], Visibility.Public, b.Block(body.ToImmutable())) { Base = b.BaseConstructor(new CtorRef(baseType, [])) }));   // the base class's parameterless constructor runs first
        return members.ToImmutable();
    }

    /// <summary>
    /// Emit one COBOL class as a real C# class (deep-dive D1/D2/D3/D7): instance fields from OBJECT data
    /// (VALUE clauses become field initializers — the generated public parameterless ctor IS the predefined
    /// NEW factory, D4: C# runs base-then-derived initialization exactly like COBOL's inherited-then-own
    /// order), one <c>public virtual</c> method per METHOD-ID whose body runs its exit-bounded pc range, and
    /// ONE <c>__Dispatch</c> over the class's whole method-paragraph space (the same dispatcher body a program
    /// class gets — the emit-into-a-type reuse). Runs on the SAME per-unit emitter-state switch as
    /// <c>ProgramClassEmitter.EmitProgramClass</c>. Returns the class unit's text, in order: each type half's and each class
    /// interface's run of the module's top-level text, which the module's builder places as the unit's body (kb/Work PB6980).
    /// </summary>
    public (ImmutableArray<TypeDecl> Halves, ImmutableArray<TypeDecl> Interfaces, ImmutableArray<TypeDecl> Copies) EmitClassUnit(OoClassUnit cls, IReadOnlyList<OoClassUnit> group, CodeWriter w)
    {
        // The INSTANCE class (D1/D2 + slice 3a: `: BASE` when the class INHERITS, else the CobolObject runtime root; Roslyn
        // needs no declaration ordering). A class with several superclasses derives from its FIRST, through the copies it
        // carries of the others' definitions, stacked above it nearest first (CopyBaseOf). The DIRECT
        // IMPLEMENTS list joins the base list (§2023:11.8 — the closure arrives transitively at the C# level), and a CARRIED
        // class's interface with it; covariant-return conformances render as EXPLICIT interface implementations (D-I1's
        // adapter cure: C# forbids covariant interface implementations that §2023:9.3.8.2.3 5a/5c2 permit).
        // A copy whose lineage holds a copy stacked above it implements its interfaces here (OoClassSymbol.CopiesImplementedAt).
        var copies = cls.Symbol.CopiedSuperclasses();
        var implementedHere = cls.Symbol.CopiesImplementedAt(0).ToList();
        var instBase = ClassNamed(CopyBaseOf(cls.Symbol, copies, 0, factory: false));
        var instFaces = cls.Symbol.Implements.Select(i => i.ClrName)
            .Concat(cls.Symbol.IsCarried ? [NamingConvention.ClassInterfaceName(cls.Symbol.ClrName)] : [])
            .Concat(implementedHere.SelectMany(c => c.Implements.Select(i => i.ClrName).Append(NamingConvention.ClassInterfaceName(c.ClrName))))
            .Distinct().ToList();
        var members = new EmitBuilder();
        using var memberFamily = members.Family(EmitFamily.ObjectOrientedUnits);
        var instSelf = new ModuleType(cls.Symbol.ClrName);
        var instExtras = new List<EmitMember>(Adapters(members, cls.Symbol, instSelf, cls.Symbol));
        foreach (var c in implementedHere) instExtras.AddRange(Adapters(members, cls.Symbol, instSelf, c));
        // §2023:16.2.2.2 GR1 — FactoryObject "determines the class of the object": the runtime BASE reads it from this
        // override, and the most-derived class's override is the runtime class's factory. Only a class that has
        // BASE's object interface has one (§2023:16.1: "This use is not required").
        bool lifeCycle = cls.Symbol.InheritsStandardBase;
        // §2023:9.3.6 match rule 3 d) 4./5. — "the class specified in the invocation" of a universal INVOKE is the class of the
        // object it runs on; each half names the other half's type, so the run-time relation can ask an ACTIVE-CLASS
        // formal's question of either (CobolObject.__FactoryClassType / __InstanceClassType).
        instExtras.Add(FactoryClassTypeOverride(members, cls.Symbol.FactoryClrName));
        if (lifeCycle) instExtras.Add(FactoryOfClassOverride(members, cls.Symbol.FactoryClrName));   // FactoryObject (ISO §2023:16.2.2.2 GR1)
        // The class's repository record (ISO §2023:8.13; DESIGN-external-repository §6.2): its [CobolUnit] always, and with
        // --repository-update on its facts and tables on this type, each method's on its CLR method, each property's on the
        // type of its accessors. The record's methods are the object roster, then the factory roster (the binder's encoder).
        var record = cls.Record;
        var methodRecords = record?.Class!.Methods;
        List<AttributeApplication> instAttributes = [RepositoryAttributes.UnitAttribute(expansions.KindOf(cls.Symbol.ClrName, RepositoryUnitKind.Class), cls.Name, cls.Symbol.ExternalizedName, record)];
        if (record is not null)
            instAttributes.AddRange(RepositoryAttributes.TableAttributes(record)
                .Concat(RepositoryAttributes.PropertyAttributes(record.Class!, factory: false))
                .Concat(record.Class!.Definition is { } definition ? [RepositoryAttributes.DefinitionAttribute(definition)] : []));
        // A class whose module publishes its record can be imported and inherited, so every type of its derivation renders each
        // method's SUPER target, which a SUPER in the importing module reaches (DESIGN-external-repository §6.2).
        bool publishes = record is not null && !cls.Symbol.IsFinal;
        _frame = new(cls.Symbol, 0, Factory: false, publishes);
        var text = ImmutableArray.CreateBuilder<TypeDecl>();
        text.Add(EmitTypeHalf(cls.Name, cls.Symbol.ClrName, cls.Symbol.HalfKey(factory: false), instBase, instFaces,
            cls.Data, cls.Places, cls.Bound, cls.Symbol.Methods, w,
            headerMembers: instExtras,
            sealedType: cls.Symbol.IsFinal,
            typeAttributes: instAttributes,
            methodRecords: methodRecords?.Take(cls.Symbol.Methods.Count).ToList()));

        // The FACTORY class (brief D11 — a REAL sibling singleton, NEVER statics: §2023:8.6.4 per-class copies of
        // inherited factory data; SELF-in-factory polymorphism SR4f + GR2; §2023:9.3.6 chain resolution). Every
        // CLASS-ID emits one — a class with no FACTORY paragraph still needs its own factory object and a
        // chain node for inherited factory methods.
        var facBase = ClassNamed(CopyBaseOf(cls.Symbol, copies, 0, factory: true));
        var facFaces = cls.Symbol.FactoryImplements.Select(i => i.ClrName)
            .Concat(cls.Symbol.IsCarried ? [NamingConvention.FactoryInterfaceName(cls.Symbol.ClrName)] : [])
            .Concat(implementedHere.SelectMany(c => c.FactoryImplements.Select(i => i.ClrName).Append(NamingConvention.FactoryInterfaceName(c.ClrName))))
            .Distinct().ToList();
        // The factory object (§2023:9.3.14.2), the current run unit's; a factory with any superclass hides that superclass's accessor (FactoryInstance).
        var extras = new List<EmitMember>
        {
            FactoryInstance(members, cls.Symbol.FactoryClrName, hides: cls.Symbol.Base is not null),
            InstanceClassTypeOverride(members, cls.Symbol.ClrName),
        };
        // New's creation step (§2023:16.2.1.2 GR1), exactly when the class has BaseFactoryInterface through INHERITS
        // (§2023:16.2; §2023:9.3.9): a covariant override of __FACTORY_BASE.__Create, so New invoked on a subclass's factory —
        // or through SELF in an inherited factory method — creates the RUNTIME factory's class. The generated
        // constructor IS the initialization (deep-dive D4); __FACTORY_BASE.__New wraps it with GR2's
        // resource-failure leg. A class that does not inherit BASE has no New at all.
        if (lifeCycle)
            extras.Add(CreateOverride(members, cls.Symbol.ClrName, ClassNamed(CopyBaseOf(cls.Symbol, copies, copies.Count, factory: true)),
                ClassNamed(CopyBaseOf(cls.Symbol, copies, copies.Count, factory: false))));   // New (ISO §2023:16.2.1.2 GR1)
        // The class's METHOD working-storage is static data (OO deep-dive D3), so a new run unit cannot make it fresh
        // by construction: each half that has any emits __ResetStatics (the ONE predicate, DataBindResult.EmitsStaticReset,
        // shared with RecordStructEmitter), and the factory ADOPTS both into the run unit that creates it — reset at
        // its start (§2023:14.6.2.3.2 case 1) and released at its termination (§2023:14.6.11 3/4/6). The base
        // call keeps a superclass's own adoption on the chain.
        // A copy of an imported class renders the unit its carried definition bound to (OoClassSymbol.CopySource).
        var copyUnits = CopyUnits(cls, group);
        var adopt = StaticResetOwners(cls, group);
        if (adopt.Count > 0)   // method WORKING-STORAGE → this run unit (ISO §2023:14.6.2.3.2 / §2023:14.6.11)
            extras.Add(AdoptRunUnitStorageOverride(members, cls.Symbol.FactoryClrName, BaseAdoption(cls.Symbol, group), adopt));
        _frame = new(cls.Symbol, 0, Factory: true, publishes);
        text.Add(EmitTypeHalf(cls.Name, cls.Symbol.FactoryClrName, cls.Symbol.HalfKey(factory: true), facBase, facFaces,
            cls.FactoryData, cls.FactoryPlaces, cls.FactoryBound, cls.Symbol.FactoryMethods, w, headerMembers: extras,
            sealedType: cls.Symbol.IsFinal,
            typeAttributes: record is null ? [] : [.. RepositoryAttributes.PropertyAttributes(record.Class!, factory: true)],
            methodRecords: methodRecords?.Skip(cls.Symbol.Methods.Count).ToList()));
        _frame = null;

        var copied = ImmutableArray.CreateBuilder<TypeDecl>();
        for (int k = 0; k < copyUnits.Count; k++)
            copied.AddRange(EmitCopy(cls.Symbol, copies, k, copyUnits[k], publishes, w));
        // the module's order is the types' order in its metadata: the halves, the class interfaces, then the copies
        return (text.ToImmutable(), cls.Symbol.IsCarried ? EmitClassInterfaces(cls.Symbol) : [], copied.ToImmutable());
    }

    /// <summary>The bound unit of each class whose definitions <paramref name="cls"/> carries as a copy (<see cref="OoClassSymbol.CopiedSuperclasses"/>), in its order: a copy of an
    /// imported class renders the unit its carried definition bound to (<see cref="OoClassSymbol.CopySource"/>).</summary>
    private static List<OoClassUnit> CopyUnits(OoClassUnit cls, IReadOnlyList<OoClassUnit> group) =>
        [.. cls.Symbol.CopiedSuperclasses().Select(c => group.FirstOrDefault(u => ReferenceEquals(u.Symbol, c.CopySource ?? c)) is { } u ? u
            : throw new InvalidOperationException($"OoEmitter: class '{cls.Name}' carries a copy of '{c.Name}', which this module does not bind (OoClassTableBuilder refuses it COBOL9467 or COBOL9468)"))];

    /// <summary>The types of <paramref name="cls"/>'s derivation whose method WORKING-STORAGE its factory adopts (OO deep-dive D3): each half, its own and each copy's, that emits
    /// <c>__ResetStatics</c> (the ONE predicate, <see cref="DataBindResult.EmitsStaticReset"/>, shared with RecordStructEmitter).</summary>
    private static List<string> StaticResetOwners(OoClassUnit cls, IReadOnlyList<OoClassUnit> group) =>
        [.. new[] { (cls.Data, cls.Symbol.ClrName), (cls.FactoryData, cls.Symbol.FactoryClrName) }
            .Concat(CopyUnits(cls, group).SelectMany((u, k) => new[]
            {
                (u.Data, NamingConvention.CopyClassName(cls.Symbol.ClrName, k + 1)),
                (u.FactoryData, NamingConvention.FactoryClassName(NamingConvention.CopyClassName(cls.Symbol.ClrName, k + 1))),
            }))
            .Where(h => h.Item1.EmitsStaticReset)
            .Select(h => h.Item2)];

    /// <summary>The <c>__AdoptRunUnitStorage</c> a factory's own adoption runs first, by a base call: the nearest factory down the emitted bases that declares one (a class of the
    /// module whose factory adopts any storage, <see cref="StaticResetOwners"/>), else the runtime root's; a class the module only imports answers for itself, as its own
    /// factory type (Roslyn reads it; the IL printer refuses a module that names one). A copy's factory declares none: its class's factory adopts the copy's storage.</summary>
    private static MethodRef BaseAdoption(OoClassSymbol cls, IReadOnlyList<OoClassUnit> group)
    {
        for (var below = cls.EmittedBase; below is not null && ClassNamed(below.ClrName) is ModuleType; below = below.EmittedBase)
        {
            var unit = group.FirstOrDefault(u => ReferenceEquals(u.Symbol, below));
            if (unit is null || StaticResetOwners(unit, group).Count > 0)
                return new MethodRef(new ModuleType(NamingConvention.FactoryClassName(below.ClrName)), "__AdoptRunUnitStorage", [RuntimeRefs.Types.RunUnit], OoSignatureNodes.Void, false, 0);
        }
        return RuntimeRefs.CobolObject.__AdoptRunUnitStorage;
    }

    /// <summary>The type of a class's emitted derivation being rendered: <see cref="Stack"/>'s own type
    /// (<see cref="Position"/> 0) or its <see cref="Position"/>-th copy (<see cref="EmitCopy"/>), one half of it. With
    /// <see cref="Publishes"/> it renders every method's SUPER target, not only those a SUPER of the compilation reaches.</summary>
    private readonly record struct DerivationFrame(OoClassSymbol Stack, int Position, bool Factory, bool Publishes)
    {
        /// <summary>The class whose definitions this type renders: the stack's own class, or the class it carries a copy of.</summary>
        public OoClassSymbol Rendered => Position == 0 ? Stack : Stack.CopiedSuperclasses()[Position - 1];
    }

    /// <summary>The type <see cref="EmitTypeHalf"/> is rendering for a class (null outside a class): what a SUPER call in its method
    /// bodies reaches (<see cref="SuperCallTarget"/>), which of its methods override one below (<see cref="Overrides"/>), and
    /// which SUPER targets it renders (<see cref="OoClassSymbol.SuperTargets"/>).</summary>
    private DerivationFrame? _frame;

    /// <summary>The emitted C# type at <paramref name="position"/> of <paramref name="stack"/>'s derivation, one half of it: the
    /// class's own type (0) or its copy (see <see cref="CopyBaseOf"/>).</summary>
    private static string DerivationTypeName(OoClassSymbol stack, int position, bool factory)
    {
        string type = position == 0 ? stack.ClrName : NamingConvention.CopyClassName(stack.ClrName, position);
        return factory ? NamingConvention.FactoryClassName(type) : type;
    }

    /// <summary>The receiver and C# method name of a SUPER call that selected <paramref name="selected"/> (§2023:8.4.3.8.4 GR3/GR4),
    /// made in the type being rendered: a non-virtual C# base call when the emitted derivation reaches the selected method below
    /// it, else the selected method's SUPER TARGET in the type that defines it, reached directly
    /// (<c>OoClassTable.ResolveSuperCalls</c> records it).</summary>
    private (string Target, string Method) SuperCallTarget(OoMethodSymbol? selected, string methodClrName)
    {
        if (selected is null || _frame is not { } f || f.Stack.SuperCallReaches(f.Position, selected))
            return ("base", methodClrName);
        var (host, position) = f.Stack.DefinitionSite(selected.Owner);
        // A class of this compilation renders the targets OoClassTable.ResolveSuperCalls recorded; an imported class and the standard
        // class BASE render every method's (the SUPER contract, DESIGN-external-repository §6.2).
        if (host.Origin is OoSymbolOrigin.Source && !host.SuperTargets.Contains((position, selected)))
            throw new InvalidOperationException($"OoEmitter: SUPER selects '{selected.Owner.Name}'.'{selected.Name}', which no base call "
                + $"of '{f.Stack.Name}' reaches and no SUPER target renders (OoClassTable.ResolveSuperCalls)");
        return ($"(({DerivationTypeName(host, position, selected.IsFactory)})this)",
            NamingConvention.SuperTargetName(selected.Owner, selected.ClrName));
    }

    /// <summary>The receiver and C# method name of an UNQUALIFIED SUPER call that selected <paramref name="selected"/>, made in the type
    /// being rendered: the virtual SUPER ENTRY of the class whose definitions the type renders (<see cref="OoClassSymbol.SuperEntries"/>),
    /// so the call dispatches on the runtime class (§2023:8.4.3.8.4 GR3), or, in a FINAL class, which has no
    /// subclass and so no entry, the selected method itself (<see cref="SuperCallTarget"/>).</summary>
    private (string Target, string Method) SuperEntryCall(OoMethodSymbol? selected, string methodClrName) =>
        selected is not null && _frame is { } f && f.Rendered.SuperEntries.Contains((selected.RosterKey, selected.IsFactory))
            ? ("this", NamingConvention.SuperEntryName(f.Rendered, selected.ClrName))
            : SuperCallTarget(selected, methodClrName);

    /// <summary>The C# base of the emitted type at <paramref name="position"/> of a class's derivation stack: position 0 is the
    /// class's own type, position k (1-based) its k-th copy (<see cref="EmitCopy"/>). Each derives from the copy below it, and the
    /// last from the emitted base's type — the derivation every C# base call walks.</summary>
    private static string CopyBaseOf(OoClassSymbol cls, IReadOnlyList<OoClassSymbol> copies, int position, bool factory)
    {
        string type = position < copies.Count ? NamingConvention.CopyClassName(cls.ClrName, position + 1)
            : cls.EmittedBase is { } b ? b.ClrName
            : "CobolObject";
        return factory && type != "CobolObject" ? NamingConvention.FactoryClassName(type) : type;
    }

    /// <summary>The class an emitted type derives from, by its C# name: the runtime's universal root, the standard class BASE and its factory (§2023:16.1) are the runtime's types
    /// (<see cref="CarrierTypes.OfClass"/> names them the same way), every other a class of the module or an imported one the module names.</summary>
    private static EmitType ClassNamed(string name) =>
        name == ObjectRefDescriptor.UniversalClrName ? RuntimeRefs.Types.CobolObject
        : name == DataItem.WordIdentifier(OoStandardClasses.BaseName) ? RuntimeRefs.Types.BASE
        : name == OoStandardClasses.BaseFactoryClrName ? RuntimeRefs.Types.__FACTORY_BASE
        : new ModuleType(name);

    /// <summary>⛔ ONE COPY OF A SUPERCLASS'S DEFINITIONS (§2002:9.3.9 NOTE: "the subclasses are treated as if their source code had a
    /// copy of the superclass definitions"). The <paramref name="k"/>-th class of
    /// <see cref="OoClassSymbol.CopiedSuperclasses"/> renders a second time — its object and factory halves, from its OWN bound
    /// unit, by the same <see cref="EmitTypeHalf"/> — as two types of <paramref name="cls"/>'s derivation stack, so every object of
    /// <paramref name="cls"/> has its own copy of that class's data (§2002:9.3.9: "Each instance object has its own copy of
    /// inherited data") and runs its methods with SELF the object itself. A copy renders the methods
    /// <see cref="OoClassSymbol.CopyRenders"/> names (method resolution inspects the lineage in the order §2002:9.3.5 GRL2.2
    /// gives, and a copy wins over the emitted base by C# dispatch), and each that a base call there reaches is an override. A copy
    /// implements its class's interfaces, so the object is an object of that class (§2023:9.3.9), and the interfaces of each copy
    /// stacked below it whose lineage holds it (<see cref="OoClassSymbol.CopiesImplementedAt"/>). No repository record: the copy is
    /// no unit (§2023:6.2 "Anchoring"). Returns its two halves' runs of the module's top-level text, the instance half first.</summary>
    private ImmutableArray<TypeDecl> EmitCopy(OoClassSymbol cls, IReadOnlyList<OoClassSymbol> copies, int k, OoClassUnit of, bool publishes, CodeWriter w)
    {
        var copied = of.Symbol;
        var halves = ImmutableArray.CreateBuilder<TypeDecl>(2);
        var implementedHere = cls.CopiesImplementedAt(k + 1).ToList();
        foreach (bool factory in new[] { false, true })
        {
            string type = NamingConvention.CopyClassName(cls.ClrName, k + 1);
            var copyBase = ClassNamed(CopyBaseOf(cls, copies, k + 1, factory));
            var copyFaces = implementedHere.SelectMany(c => (factory ? c.FactoryImplements : c.Implements).Select(i => i.ClrName)
                    .Append(factory ? NamingConvention.FactoryInterfaceName(c.ClrName) : NamingConvention.ClassInterfaceName(c.ClrName)))
                .Distinct().ToList();
            var members = new EmitBuilder();
            using var memberFamily = members.Family(EmitFamily.ObjectOrientedUnits);
            List<EmitMember> adapterExtras = factory ? [] : [.. implementedHere.SelectMany(c => Adapters(members, cls, new ModuleType(type), c))];
            // A copy of an imported class: its factory type, initialized before any of its methods runs (RunUnit.FactoryObject), verifies the
            // deployed class still carries the definition the copy was made from (docs/OO_DESIGN.md, "A copy of an imported class", R2).
            StaticConstructorDecl? typeInitializer = factory && copied.CopyOf is { } imported ? CopiedDefinitionCheck(members, imported) : null;
            _frame = new(cls, k + 1, factory, publishes);
            try
            {
                halves.Add(EmitTypeHalf(copied.Name, factory ? NamingConvention.FactoryClassName(type) : type, copied.HalfKey(factory), copyBase, copyFaces,
                    factory ? of.FactoryData : of.Data, factory ? of.FactoryPlaces : of.Places, factory ? of.FactoryBound : of.Bound,
                    factory ? copied.FactoryMethods : copied.Methods, w,
                    headerMembers: adapterExtras, typeInitializer: typeInitializer,
                    sealedType: false, typeAttributes: [], methodRecords: null, emits: m => cls.CopyRenders(k + 1, m)));
            }
            finally { _frame = null; }
        }
        return halves.MoveToImmutable();
    }

    /// <summary>Whether <paramref name="m"/>'s C# method overrides one below it in the type being rendered: in a copy, whenever a base
    /// call there reaches a method of its name (<see cref="OoClassSymbol.BaseCallReach"/>), whatever its OVERRIDE marking in its own
    /// class; elsewhere the marking decides.</summary>
    private bool Overrides(OoMethodSymbol m) => _frame is { Position: > 0 } f
        ? f.Stack.BaseCallReach(f.Position, m.RosterKey, m.IsFactory) is not null
        : m.OverrideOf is not null;

    /// <summary>⛔ THE CLASS INTERFACES OF A CARRIED CLASS: the type of every reference to the class that admits a
    /// subclass (<see cref="ObjectRefDescriptor.ClrTypeName"/>), implemented by the class and by every copy of it, so an object of
    /// a class that carries it as a copy is an object of it (§2023:9.3.9). The instance interface declares every method of the
    /// class's instance interface (§2023:9.3.8.2.1 — the class's own and the inherited, first in <see cref="OoClassSymbol.Lineage"/>
    /// order), the factory interface every method of its factory interface, each with the signature the method's own type
    /// declares, except its return type, which is the C# return type of the method it overrides at the root of its override
    /// chain (<see cref="OverriddenRoot"/>): C# implements an interface member through an override's overridden member, so a
    /// copy whose slot is another superclass's override of the same root, with its own covariant return type, implements it
    /// too. Each extends the interfaces of the carried classes it inherits from and the interfaces the class's half implements
    /// (its IMPLEMENTS, and those of every class of its lineage that is not carried: §2023:11.8.4 GR2, the conformance closure), so a
    /// reference to the class converts to each as the class itself does, hiding a method they declare.
    /// The methods of the standard class BASE are among them (New and FactoryObject, §2023:16.2), typed as the runtime declares
    /// them (<see cref="OoReturnClrType"/>). Returns the two interfaces as one run of the module's top-level text.</summary>
    private ImmutableArray<TypeDecl> EmitClassInterfaces(OoClassSymbol sym)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var types = ImmutableArray.CreateBuilder<TypeDecl>();
        var carriedAncestors = sym.Lineage().Skip(1).Where(c => c.IsCarried).ToList();
        foreach (bool factory in new[] { false, true })
        {
            string name = factory ? NamingConvention.FactoryInterfaceName(sym.ClrName) : NamingConvention.ClassInterfaceName(sym.ClrName);
            var implemented = sym.Lineage().Where(c => ReferenceEquals(c, sym) || !c.IsCarried)
                .SelectMany(c => factory ? c.FactoryImplements : c.Implements).DistinctBy(i => i.ClrName).ToList();
            var baseNames = carriedAncestors.Select(c => factory ? NamingConvention.FactoryInterfaceName(c.ClrName) : NamingConvention.ClassInterfaceName(c.ClrName))
                .Concat(implemented.Select(i => i.ClrName)).ToList();
            var hidden = new HashSet<ExternalizedMethodName>(carriedAncestors
                .SelectMany(c => c.Lineage()).SelectMany(c => factory ? c.FactoryMethods : c.Methods).Select(m => m.RosterKey)
                .Concat(implemented.SelectMany(InterfaceClosure).SelectMany(i => i.Prototypes).Select(m => m.RosterKey)));
            var seen = new HashSet<ExternalizedMethodName>();
            var members = ImmutableArray.CreateBuilder<EmitMember>();
            foreach (var m in sym.Lineage().SelectMany(c => factory ? c.FactoryMethods : c.Methods))
            {
                if (!seen.Add(m.RosterKey)) continue;
                // METHOD-ID m of its owner (§2023:9.3.8.2.1): the signature of the method's own type, its return type that of the root of its override chain
                members.Add(OoSignatureNodes.Abstract(b, m, OverriddenRoot(m), record: null, hides: hidden.Contains(m.RosterKey)));
            }
            types.Add(b.Stamp(new TypeDecl(name, TypeDeclKind.Interface, Visibility.Public, [.. baseNames.Select(n => (EmitType)new ModuleType(n))], members.ToImmutable(), [])));
        }
        return types.ToImmutable();
    }

    /// <summary><paramref name="iface"/> and every interface it inherits, directly or indirectly (§2023:11.6.4 GR2).</summary>
    private static IEnumerable<OoInterfaceSymbol> InterfaceClosure(OoInterfaceSymbol iface) => iface.Inherits.SelectMany(InterfaceClosure).Prepend(iface);

    /// <summary>The method at the root of <paramref name="m"/>'s override chain: the one it overrides, through every
    /// <see cref="OoMethodSymbol.OverrideOf"/>, that overrides nothing (<paramref name="m"/> itself when it overrides nothing).</summary>
    internal static OoMethodSymbol OverriddenRoot(OoMethodSymbol m)
    {
        while (m.OverrideOf is { } overridden) m = overridden;
        return m;
    }

    /// <summary>The emit-into-a-type parameterization, realized (deep-dive Summary): ONE routine renders
    /// fields + methods + dispatch into a named type — called for the instance class and the factory class
    /// of every CLASS-ID (identical machinery; only the type identity, base, data forest, roster, and header
    /// extras differ). <paramref name="typeAttributes"/> are the type's repository attributes and
    /// <paramref name="methodRecords"/>, when the module carries signatures, the roster's method records in roster order. Returns the half as one run of the
    /// module's top-level text.</summary>
    private TypeDecl EmitTypeHalf(string cobolName, string csName, string describerPath, EmitType baseType, IReadOnlyList<string> interfaces,
        DataBindResult data, PlaceTable places, BoundProgram bound, IReadOnlyList<OoMethodSymbol> roster,
        CodeWriter w, IReadOnlyList<EmitMember> headerMembers, bool sealedType,
        IReadOnlyList<AttributeApplication> typeAttributes, IReadOnlyList<MethodRecord>? methodRecords, Func<OoMethodSymbol, bool>? emits = null,
        StaticConstructorDecl? typeInitializer = null)
    {
        if (methodRecords is not null && methodRecords.Count != roster.Count)
            throw new InvalidOperationException($"OoEmitter: {csName} has {roster.Count} methods and {methodRecords.Count} method records");
        // A class half is a source element of its own: its facts are built once, as the root of its unit's
        // emission context, so nothing of the program or class half emitted before it is in force here.
        program.BeginUnit(w, data, places, container: null, ElementEmissionScope.OfClassHalf(bound), selfType: csName);
        dispatch.BeforeReportingSelectors.Clear();   // no GR4 report selector crosses into a class unit

        // The class's members, in declaration order: the nodes the converted producers write and the text the rest still writes between them (the class-body door).
        var run = w.OpenMembers();
        {
            if (typeInitializer is not null) w.Member(typeInitializer);
            foreach (var member in headerMembers) w.Member(member);
            var fields = new DataEmitter(Ctx);
            fields.Emit();   // WS → INSTANCE fields (D3/D11); method WS → statics; VALUE inits = field initializers (D4)
            // The class's OBJECT-COMPUTER members (ISO §2023:12.3.6 — §2023:11.3: a CLASS-ID's ENVIRONMENT DIVISION applies to its
            // methods): __COLLATE / __COLLATE_NAT as per-type constants, from the ONE helper the program emitter uses
            // (a method that compares or cases reads them, so a class that did not declare them would fail with CS0103). The
            // classification is NOT a field of a class: a method is re-entered on the same object, so each method body
            // resolves its own activation LOCAL (EmitMethod).
            foreach (var member in ObjectComputerEmit.Members(new EmitBuilder(), data, classificationField: false)) w.Member(member);
            var self = new ModuleType(csName);
            var members = new EmitBuilder();
            foreach (var member in ExternalBackings(members, data, self)) w.Member(member);   // M2-OO-1i inc 5: a class EXTERNAL FD record → the shared run-unit cell
            // §2023:14.9.23.4 GR7d: each METHOD activation checks the external items its statements can
            // reference — this factory's or object's — so the half renders their registrations once, and every method
            // prologue passes them to the activation boundary with its own §2023:14.8.4.1 mask (EmitMethod).
            if (WantsExternalDescribes(data) && roster.Count > 0)
                w.Member(ExternalDescribes(members, data, describerPath, classHalf: true));
            foreach (var member in PointerBackings(members, data, self)) w.Member(member);   // BASED bridges + ADDRESS-OF cells of object/factory AND method data
            foreach (var member in U.ReportWriter.EmitReportMembers(w)) w.Member(member);   // M2-OO-1i review: a class REPORT SECTION's engine fields + compose methods (Report Writer is complete)
            foreach (var member in FileMembers(csName, baseType, data, w)) w.Member(member);   // M2-OO-1i: object/factory file connectors + report construction register in an emitted ctor
            // A method file verb under >>TURN EC-I-O … CHECKING emits an __IoCheckEc call (§2023:9.1.13.1 fatal-status
            // default); the class type must declare it. A class has no USE declaratives (Declaratives == null), so
            // EcEmitIoCheckEc reduces to the status→EC bridge — no __RunUse/__EcDispatch needed (M2-OO-1i review).
            // C1 (design SSOT §9.10.1): when ANY method has an F3 PERFORM (bound.Ec.HasF3Perform is class-level true),
            // the class-member __IoCheckEc must carry its frame-first branch (GR17 — a WHEN preempts the USE) and the
            // class needs the __EcPerform raise-site funnel. Both read Ctx.Element.UnitHasF3Perform AT EMIT TIME, which is false
            // for the class half (set true only PER METHOD) — so these two class members are emitted under the class members'
            // own facts (ElementEmissionScope.OfClassMembers). Byte-identical when no method has F3 (HasF3Perform false ⇒ flag false).
            using (Ctx.EnterElement(Ctx.Element.OfClassMembers(bound, roster)))
            {
                if (bound.Ec is { HasIoChecked: true } && U.Ec.EmitIoCheckEc([], local: null) is { } ioCheck) w.Member(ioCheck);
                if (bound.Ec is { HasF3Perform: true } && U.Ec.EmitEcPerformMember(local: null) is { } perform) w.Member(perform);   // the raise-site funnel, once per class (§9.10.1-C1)
            }
            if (bound.Paragraphs.Count > 0)
            {
                // the paragraph count of every method: one pc space
                var constants = Ctx.Tree!.Builder;
                using var constantFamily = constants.Family(EmitFamily.ObjectOrientedUnits);
                w.Member(constants.Stamp(new ConstDecl("__N", Visibility.Private, constants.Constant(Int, bound.Paragraphs.Count))));
            }
            // A SUPER TARGET of this type (OoClassSymbol.SuperTargets) renders its body under the non-virtual target
            // name, which a SUPER call reaches directly, and its method slot, when the type has one, calls it.
            var targets = _frame is { } frame
                ? frame.Stack.SuperTargets.Where(t => t.Position == frame.Position && t.Method.IsFactory == frame.Factory)
                    .Select(t => t.Method).ToHashSet()
                : [];
            bool everyTarget = _frame is { Publishes: true };
            var slots = new EmitBuilder();
            using var slotFamily = slots.Family(EmitFamily.ObjectOrientedUnits);
            for (int i = 0; i < roster.Count; i++)
            {
                bool slot = emits?.Invoke(roster[i]) ?? true;
                if (!everyTarget && !targets.Contains(roster[i]))
                {
                    if (slot) EmitMethod(bound, roster[i], bound.Methods![i], fields, w, methodRecords?[i]);
                    continue;
                }
                string target = NamingConvention.SuperTargetName(roster[i].Owner, roster[i].ClrName);
                EmitMethod(bound, roster[i], bound.Methods![i], fields, w, record: null, superTarget: target);
                if (slot) w.Member(SuperTargetSlot(slots, self, roster[i], target, methodRecords?[i]));
            }
            foreach (var entry in SuperEntries(slots, self)) w.Member(entry);
            EmitCobolInvoke(cobolName, emits is null ? roster : [.. roster.Where(emits)], w);   // D10: the universal-dispatch switch (BOTH halves —
                                                       // a universal reference can hold a factory object)
        }
        var typeBuilder = Ctx.Tree!.Builder;
        using var family = typeBuilder.Family(EmitFamily.ObjectOrientedUnits);
        return typeBuilder.Stamp(new TypeDecl(csName, sealedType ? TypeDeclKind.SealedClass : TypeDeclKind.Class, Visibility.Public,
            [.. interfaces.Select(i => (EmitType)new ModuleType(i))], run.Close(), [.. typeAttributes.Select(a => RepositoryAttributeNodes.Node(typeBuilder, a))]) { BaseType = baseType });
    }

    /// <summary>The factory singleton class of the class an INVOKE names by class-name (the New and Factory forms): the
    /// binder sets that form's class C# name, so a null here is a binder defect, never a name to emit.</summary>
    private static string FactoryClassOf(string? classClrName) =>
        NamingConvention.FactoryClassName(classClrName
            ?? throw new InvalidOperationException("a class-name INVOKE form carries no class C# name"));

    /// <summary>Render the §2023:14.9.23.4 GR7c two-arm stop for one <c>__CobolInvoke</c> conformance check.
    ///
    /// <para>GR7c sets EC-OO-UNIVERSAL "if checking for it is enabled in BOTH the activated method and the
    /// activating runtime element". The activator's half is <c>ExceptionState.OoUniversalChecking</c>, set by the
    /// emitted statement guard around the INVOKE; the METHOD's half is a compile-time literal folded at bind time
    /// (<see cref="MethodChecking.OoUniversalChecking"/>) — it is a property of the callee's SOURCE, not of
    /// run-unit state, so it cannot be a flag.</para>
    ///
    /// <para>When it is not enabled in both, no exception condition exists and none may be attributed — but a
    /// nonconforming crossing still cannot proceed into typed-native code, so the stop is a
    /// <c>CobolImplementorFatalException</c>, which carries NO EC name and therefore cannot be selected by any
    /// statement guard's <c>EcName ==</c> match (§2023:14.6.13.1.1 NOTE 3 undefined-results latitude).</para></summary>
    private static string OoUnivStop(OoMethodSymbol m, string cond, string detailExpr) =>
        $"if ({cond}) {{ {OoUnivThrow(m, detailExpr)} }}";

    /// <summary>The unconditional form of <see cref="OoUnivStop"/> — for a violation the bound method carries whatever
    /// the arguments (an ANY LENGTH formal or returning item, §2023:14.9.23.4 GR7c).</summary>
    private static string OoUnivThrow(OoMethodSymbol m, string detailExpr)
    {
        string both = m.Checking.OoUniversalChecking ? $"{RuntimeApi.Access.ExceptionStateOoUniversalChecking}" : "false";
        return $"if ({both}) throw new CobolFatalException(\"EC-OO-UNIVERSAL\", {detailExpr}); "
            + $"throw new CobolImplementorFatalException({detailExpr});";
    }

    /// <summary>Emit the class's <c>__CobolInvoke</c> override (D10/D-U2/D-U4): a switch over the methods
    /// this type DECLARES that are NOT overrides (an override needs no case — the BASE class's case calls
    /// <c>this.M(…)</c> and C# virtual dispatch delivers the override; 0829 guarantees identical
    /// descriptions), keyed by each method's EXTERNALIZED name (<see cref="OoMethodSymbol.DispatchKey"/>), and a
    /// method that is absent or does not MATCH falls out of the switch into <c>base.__CobolInvoke</c> — the chain IS
    /// §2023:9.3.6 resolution order, and the CobolObject root raises EC-OO-METHOD (§2023:9.3.6 6); GR7 b)). Each case asks the
    /// run-time relations (<see cref="ActivationMatch"/>, <see cref="ArgumentConformance"/>, <see cref="ReturningConformance"/>) of the caller's
    /// <see cref="ActivationDescription"/>s and the method's, which are <c>static readonly</c> fields of the type
    /// (<see cref="EmitCobolInvokeCase"/>). Box forms are CANONICAL BY DESCRIPTION (D-U6a — never by either side's
    /// StoreAsImage): a string-carried item → string; a zoned numeric → its display IMAGE string (bridged by the
    /// FormatDisplay/StoreDisplay overload pair); another numeric → the native value; an object reference → the
    /// reference; a variable-length group → its carrier; a strong group with no image → its leaf vector. A type
    /// declaring zero non-override methods emits no override.</summary>
    private void EmitCobolInvoke(string cobolName, IReadOnlyList<OoMethodSymbol> roster, CodeWriter w)
    {
        var cases = roster.Where(m => !Overrides(m)).ToList();
        if (cases.Count == 0) return;
        w.Line();
        // The method side's descriptions, rendered once per type: the binder built them (OoMethodBinding.FormalDescriptions,
        // by the ONE builder the caller's side is built by too).
        for (int c = 0; c < cases.Count; c++)
        {
            var b = cases[c].Binding!;
            if (b.Formals.Any(f => f.ByValue)) continue;   // never a match (EmitCobolInvokeCase), so never asked
            var described = FormalDescriptionsOf(cases[c]);
            for (int i = 0; i < b.Formals.Count; i++)
                if (described[i] is { } fd)
                    w.Line($"private static readonly {nameof(ActivationDescription)} {CaseDescription(c, i)} = {EmitHole.Text(ActivationDescriptionTree.Of(fd))};");
            if (b.ReturningDescription is { } rd)
                w.Line($"private static readonly {nameof(ActivationDescription)} {CaseDescription(c, -1)} = {EmitHole.Text(ActivationDescriptionTree.Of(rd))};");
        }
        using (w.Block("public override void __CobolInvoke(string __name, CobolInvokeArg[] __a, CobolInvokeArg? __ret)"))
        {
            using (w.Block("switch (__name)"))
            {
                for (int c = 0; c < cases.Count; c++)
                    // ⛔ THE CASE LABEL IS THE METHOD'S DISPATCH KEY: §2023:8.3.2.2 1) maps a universal INVOKE's
                    // method-name "to the externalized name of the method to be invoked", which is the roster key the TYPED
                    // path resolves by — never the declared METHOD-ID word, which an AS phrase replaces.
                    using (w.Block($"case {CSharpLiteral.Format(cases[c].DispatchKey, quote: true)}:"))
                        EmitCobolInvokeCase(cobolName, cases[c], c, w);
            }
            // §2023:9.3.6 2)/4): a class that declares no method of this name, or whose method does not MATCH the invocation, hands
            // the search to the class it inherits from; the CobolObject root is step 6) — EC-OO-METHOD (§2023:14.9.23.4 GR7b).
            w.Line("base.__CobolInvoke(__name, __a, __ret);");
        }
    }

    /// <summary>The descriptions the binder wrote for a method that has a case in the universal dispatch switch
    /// (<see cref="OoMethodBinding.FormalDescriptions"/>); a case with none is a bind defect, never a method without one.</summary>
    private static IReadOnlyList<ActivationDescription?> FormalDescriptionsOf(OoMethodSymbol m) =>
        m.Binding!.FormalDescriptions ?? throw new InvalidOperationException(
            $"OoEmitter: method '{m.Name}' has a universal dispatch case and no bound descriptions (BackendAnswers writes them)");

    /// <summary>The name of the <c>static readonly</c> description of case <paramref name="c"/>'s formal
    /// <paramref name="i"/> (−1: its returning item).</summary>
    private static string CaseDescription(int c, int i) => i < 0 ? $"__ad{c}_r" : $"__ad{c}_{i}";

    /// <summary>One method's arm of the universal dispatch switch, in the order §2023:14.9.23.4 GR7 prescribes.
    ///
    /// <para><b>GR7 b) — does this method MATCH?</b> §2023:9.3.6's match rules are conditions of METHOD RESOLUTION: rule 1 (an
    /// equal argument count, trailing OPTIONAL formals counting as equal; RETURNING present on both sides or neither),
    /// rule 3 for every argument (all BY REFERENCE, §2023:14.9.23.3 SR6 — <see cref="ActivationMatch.Matches"/>: an
    /// OMITTED one needs an OPTIONAL formal, an object reference the 3 d) description or, for an ACTIVE-CLASS formal, an
    /// object of the class the method is invoked on; any other the same class, category and 3 e) clauses), and rules
    /// 6)/7) for the RETURNING items (<see cref="ActivationMatch.ReturningMatches"/>). A method that does not match is
    /// not bound: the arm <c>break</c>s out of the switch into the inherited class's search, and when no class matches,
    /// §2023:9.3.6 6) sets EC-OO-METHOD.</para>
    ///
    /// <para><b>GR7 c) — the bound method's conformance.</b> "neither a formal parameter nor the returning item in the
    /// invoked method shall be described with the ANY LENGTH clause, and the rules for conformance specified in 14.8.2 …
    /// and 14.8.3 … apply" — <see cref="ArgumentConformance.ParameterViolation"/> and
    /// <see cref="ReturningConformance.ReturningViolation"/>, raised as EC-OO-UNIVERSAL through
    /// <see cref="OoUnivStop"/>; the ANY LENGTH ban, a ban on the METHOD's description rather than a relation of a pair,
    /// is this arm's unconditional stop for such a method (the typed lane asks the same two relations at compile time,
    /// and the ban does not govern it).</para>
    ///
    /// <para>A GROUP formal whose argument has another shape the relations admitted — a smaller formal (§2023:14.8.2.2 rule
    /// 1's prefix) or a fixed / variable-length pair (§2023:8.5.1.12) — is carried by <see cref="UniversalGroupCarrier"/>,
    /// which the RETURNING delivery uses too.</para></summary>
    private void EmitCobolInvokeCase(string cobolName, OoMethodSymbol m, int c, CodeWriter w)
    {
        var formalsList = m.Binding!.Formals;
        var returning = m.Binding!.Returning;
        int formals = formalsList.Count;
        // §2023:9.3.6 match rule 3 a): every argument of a universal invocation is BY REFERENCE (§2023:14.9.23.3 SR6), and "for each
        // parameter of the invocation that is passed by reference there shall be a corresponding parameter in the invoked
        // method that is specified with the BY REFERENCE phrase" — a method with a BY VALUE formal never matches one, so
        // the search continues upward and ends in EC-OO-METHOD (§2023:9.3.6 resolution step 6).
        // ⛔ COBOL-2002 BINDS BY THE METHOD-NAME ALONE (DialectBehavior.MethodResolutionBySignatureMatch): §2002:9.3.5
        // binds "a method with the method-name specified in the invocation" found in the class, so no §2023:9.3.6 MATCH is
        // asked and no arm breaks out to the inherited search; every pairing the match would have refused is instead a
        // violation of the §2002:14.7 conformance the bound method owes (§2002:14.8.22.3 GR7c: EC-OO-UNIVERSAL).
        bool byName = !DialectBehaviors.IsActive(DialectBehavior.MethodResolutionBySignatureMatch, Ctx.Data.DialectLevel);
        if (formalsList.Any(f => f.ByValue))
        {
            if (!byName)
                w.Line("break;   // a BY VALUE formal: not a §2023:9.3.6 match for a universal (all BY REFERENCE) invocation — the search continues upward");
            else
                w.Line(OoUnivThrow(m, CSharpLiteral.Format(
                    $"INVOKE '{cobolName}' '{m.Name}': a formal parameter is specified BY VALUE and a universal invocation passes "
                    + $"every argument by reference (ISO §2002:14.8.22.2 SR5a, SR6; §2002:14.8.22.3 GR7c)", quote: true)));
            return;
        }
        // A formal or returning item with no universal crossing form (a Tier-C group) can match no argument: the binder
        // refuses every such argument (COBOL0866), so no description of the caller's can be its.
        var described = FormalDescriptionsOf(m);
        var returningDescription = m.Binding!.ReturningDescription;
        if (described.Any(d => d is null) || returning is not null && returningDescription is null)
        {
            if (!byName)
                w.Line("break;   // a formal or returning item with no universal crossing form matches no invocation");
            else
                w.Line(OoUnivThrow(m, CSharpLiteral.Format(
                    $"INVOKE '{cobolName}' '{m.Name}': a formal parameter or the returning item has no universal crossing form, "
                    + $"so no argument conforms to it (ISO §2002:14.8.22.3 GR7c)", quote: true)));
            return;
        }
        // §2023:14.8.2.1 and §2023:9.3.6 match rule 1: fewer arguments than formals is an EQUAL number when every formal to the
        // right of the last argument is OPTIONAL — so the least admissible count is one past the last NON-optional
        // formal.
        int minArgs = formalsList.FindLastIndex(f => !f.Optional) + 1;
        var noMatch = new List<string>
        {
            minArgs == formals ? $"__a.Length != {formals}" : $"__a.Length < {minArgs} || __a.Length > {formals}",
            returning is null ? "__ret is not null" : "__ret is null",
        };
        // A position past the supplied arguments is a trailing omission (§2023:14.9.23.4 GR9); the arity term above has
        // already proved every such formal OPTIONAL.
        string Present(int i) => i < minArgs ? "" : $"__a.Length > {i} && ";
        for (int i = 0; i < formals; i++)
            noMatch.Add($"{Present(i)}!{nameof(ActivationMatch)}.{nameof(ActivationMatch.Matches)}(__a[{i}].Description, "
                + $"__a[{i}].Value, {CaseDescription(c, i)}, this)");
        if (returning is not null)
            noMatch.Add($"!{nameof(ActivationMatch)}.{nameof(ActivationMatch.ReturningMatches)}(__ret!.Description, "
                + $"{CaseDescription(c, -1)})");
        // The by-name arm asks no match: the arity and returning-presence terms become the first violations (§2002:14.7.1 "The
        // number of arguments ... shall be equal"; §2002:14.7.2 "A returning item shall be specified ... if and only if"), and
        // each argument's relation is §2002:14.7.1's whole (ArgumentConformance.NameBoundParameterViolation).
        if (!byName)
            w.Line($"if ({string.Join(" || ", noMatch.Select(t => $"({t})"))}) break;   // not a §2023:9.3.6 match — the search continues upward");

        // GR7 c): the bound method's conformance — §2023:14.8.2 per argument, §2023:14.8.3 for the returning item.
        string parameterRelation = byName ? nameof(ArgumentConformance.NameBoundParameterViolation) : nameof(ArgumentConformance.ParameterViolation);
        // The by-name relation is §2002:14.7.1's by definition; the match arm cites its edition's chapter.
        string returningClauses = $", {nameof(ConformanceClauses)}.{ConformanceChapter.Of(EditionInfo.Of(Ctx.Data.DialectLevel)).Field}";
        string relationClauses = byName ? "" : returningClauses;
        var violations = Enumerable.Range(0, formals)
            .Select(i => $"({(i < minArgs ? "" : $"__a.Length <= {i} ? null : ")}{nameof(ArgumentConformance)}."
                + $"{parameterRelation}(__a[{i}].Description, {CaseDescription(c, i)}{relationClauses}))")
            .Concat(returning is null ? [] : [$"{nameof(ReturningConformance)}.{nameof(ReturningConformance.ReturningViolation)}("
                + $"__ret!.Description, {CaseDescription(c, -1)}{returningClauses})"])
            .ToList();
        if (byName)
            violations.InsertRange(0,
            [
                $"({noMatch[0]} ? \"the invocation's number of arguments differs from the method's number of formal parameters "
                + $"({formals}{(minArgs == formals ? "" : $", {minArgs} without the trailing OPTIONAL ones")}) (ISO §2002:14.7.1)\" : null)",
                $"({noMatch[1]} ? \"a returning item is specified for the invocation if and only if the method has one (ISO §2002:14.7.2)\" : null)",
            ]);
        if (violations.Count > 0)
        {
            w.Line($"string? __viol = {string.Join(" ?? ", violations)};");
            w.Line(OoUnivStop(m, "__viol is not null",
                byName ? $"$\"INVOKE '{cobolName}' '{m.Name}': {{__viol}} (ISO §2002:14.8.22.3 GR7c)\""
                    : $"$\"INVOKE '{cobolName}' '{m.Name}': {{__viol}} (ISO §2023:14.9.23.4 GR7c)\""));
        }
        // ⛔ AN ACTIVE-CLASS RETURNING ITEM IS SENT AS A UNIVERSAL OBJECT REFERENCE (§2023:14.8.3.3 rule 2 b) 4.):
        // the invoking reference is universal, so the item conforms only to a universal receiving item. Its own check, not
        // a __viol term: unchecked, the invocation proceeds and the delivery's class narrowing is the floor.
        if (returning is not null && returningDescription is { ObjectKind: ObjectReferenceKind.ActiveClass })
            w.Line(RuntimeApi.ObjCheckActiveClassReturning(m.Checking.OoUniversalChecking ? "true" : "false",
                $"INVOKE '{cobolName}' '{m.Name}'", "__ret!.Description", CaseDescription(c, -1)) + ";");
        // ⛔ AN ACTIVE-CLASS FORMAL IS HANDED ITS ARGUMENT BY A UNIVERSAL INVOCATION (§2023:14.8.2.3.2 rule 4): the
        // invoking reference is neither SELF, SUPER, ACTIVE-CLASS nor an object-class-name, so the argument cannot conform.
        // The returning item's twin — its own check, not a __viol term: unchecked, the invocation proceeds (the match,
        // §2023:9.3.6 3 d) 4./5., already required an object of the class the method runs on). A trailing OMITTED position
        // has no argument to ask.
        for (int i = 0; i < formals; i++)
            if (described[i] is { Shape: ActivationShape.ObjectReference, ObjectKind: ObjectReferenceKind.ActiveClass })
                w.Line((i < minArgs ? "" : $"if (__a.Length > {i}) ")
                    + RuntimeApi.ObjCheckActiveClassFormal(m.Checking.OoUniversalChecking ? "true" : "false",
                        $"INVOKE '{cobolName}' '{m.Name}'", $"__a[{i}].Description", CaseDescription(c, i)) + ";");
        // An ANY LENGTH formal or returning item is a violation whatever the arguments (GR7 c) bans the DESCRIPTION) —
        // including an OPTIONAL one whose argument is OMITTED or trailing-omitted, which no relation is asked about — so
        // the bound method's stop is unconditional here: no activation of the method is emitted (its ANY LENGTH
        // signature takes lengths a box cannot supply).
        if (formalsList.Any(f => f.Item.IsAnyLength) || returning is { IsAnyLength: true })
        {
            w.Line(OoUnivThrow(m, CSharpLiteral.Format(
                $"INVOKE '{cobolName}' '{m.Name}': a formal parameter or the returning item is described with the ANY "
                + "LENGTH clause, which a method invoked through a universal object reference shall not have "
                + "(ISO §2023:14.9.23.4 GR7c)", quote: true)));
            return;
        }
        // ⛔ EACH FORMAL'S CARRIER IS A VIEW OVER ITS ARGUMENT'S BOX, AND THE BOX IS THE ARGUMENT'S STORAGE (ISO §2023:14.2.3
        // GR8): every argument of a universal invocation is BY REFERENCE (§2023:14.9.23.3 SR6), the caller's
        // box reads and writes the argument itself (CobolInvokeArg's live accessors), and this view converts between
        // the box's canonical form and the formal's crossing form on every access — so a store through the formal is a
        // store to the argument at once, and an area formal is laid over the argument's own cell (__a[i].Area).
        for (int i = 0; i < formals; i++)
        {
            var fi = formalsList[i].Item;
            w.Line($"bool __o{i} = {(i < minArgs ? "" : $"__a.Length <= {i} || ")}__a[{i}].Omitted;   // §2023:14.9.23.4 GR9");
            // ⛔ BY NAME, AN ALPHANUMERIC ELEMENTARY FORMAL CAN BE HANDED A GROUP (§2002:14.7.1.1: "that argument or the formal
            // parameter ... shall be an alphanumeric group item or an elementary item of category alphanumeric, and the formal
            // parameter shall be described with the same number or a smaller number of bytes as the corresponding argument"):
            // it sees the argument's leading positions and stores back over only those (§2023:14.2.3 GR8's shared storage
            // area), the fixed-image carrier a smaller group formal takes. The §2023:9.3.6 match never lets that pair through.
            bool? carried = OoUnivGroupCarried(fi) ?? (byName && AcceptsGroupArgumentByName(fi) ? false : null);
            string unbox = carried is { } g
                ? g ? $"{nameof(UniversalGroupCarrier)}.{nameof(UniversalGroupCarrier.VariableCarrier)}(__a[{i}].Value, __a[{i}].Description, {CaseDescription(c, i)})"
                    : $"{nameof(UniversalGroupCarrier)}.{nameof(UniversalGroupCarrier.FixedImage)}(__a[{i}].Value, __a[{i}].Description, {CaseDescription(c, i)})"
                : OoUnivUnbox(fi, $"__a[{i}].Value");
            // A GROUP formal's write-back is a view over STORAGE (ManagedPointer.OverStorage): the method's
            // fresh area hands it the receiving references made through the formal (__r), so a store past the capacity of
            // the argument's dynamic-capacity table creates the occurrence whatever image it stored (§2023:8.5.1.9.3).
            string rebox = carried is { } rg
                ? rg ? $"{nameof(UniversalGroupCarrier)}.{nameof(UniversalGroupCarrier.WriteBackVariable)}(__a[{i}].Value, __a[{i}].Description, {CaseDescription(c, i)}, __v, __r)"
                    : $"{nameof(UniversalGroupCarrier)}.{nameof(UniversalGroupCarrier.WriteBackFixed)}(__a[{i}].Value, __a[{i}].Description, {CaseDescription(c, i)}, __v, __r)"
                : OoUnivRebox(fi, "__v");
            string crossing = OoFormalCrossingType(fi);
            string view = carried is not null
                ? $"ManagedPointer<{crossing}>.{nameof(ManagedPointer<string>.OverStorage)}(() => {unbox}, (__v, __r) => __a[{i}].Value = {rebox})"
                : $"ManagedPointer<{crossing}>.OverField(() => {unbox}, __v => __a[{i}].Value = {rebox})";
            w.Line($"var __p{i} = __o{i} ? ManagedPointer<{crossing}>.Cell(default!) : {view};");
        }
        string argList = string.Join(", ", Enumerable.Range(0, formals).Select(i => OoArgPair($"__p{i}", $"__o{i} ? null : __a[{i}].Area", $"__o{i}")));
        w.Line(returning is null ? $"this.{m.ClrName}({argList});" : $"var __rv = this.{m.ClrName}({argList});");
        if (returning is not null)
            w.Line(OoUnivGroupCarried(returning) is not null
                ? $"__ret!.Value = {nameof(UniversalGroupCarrier)}.{nameof(UniversalGroupCarrier.Deliver)}({OoUnivRebox(returning, "__rv")}, "
                  + $"__ret!.Description, {CaseDescription(c, -1)});   // GR8 delivery in the receiving item's form"
                : $"__ret!.Value = {OoUnivRebox(returning, "__rv")};");
        w.Line("return;");
    }

    /// <summary>Whether an ELEMENTARY formal opposite which §2002:14.7.1.1 admits an alphanumeric group argument: an item of
    /// category alphanumeric (§2002:14.7.1.1: "an elementary item of category alphanumeric"), the JUSTIFIED clause included —
    /// it governs only what a MOVE stores into the formal, never which of the argument's positions the formal shares — with
    /// no editing (alphanumeric-edited is another category) and no ANY LENGTH (that formal's length is the argument's, so it
    /// shares the whole image and the plain unbox and re-box are already exact).</summary>
    private static bool AcceptsGroupArgumentByName(DataItem item) =>
        !item.IsGroup && item.Pic is { Category: PicCategory.Alphanumeric, EditMask: null } && !item.IsAnyLength
        && ActivationCrossing.StringCarried(item);

    /// <summary>Whether a group formal or returning item crosses through <see cref="UniversalGroupCarrier"/> — true for
    /// a VARIABLE-length group, false for a FIXED-length alphanumeric group (the two shapes §2023:14.8.2.2 / §2023:8.5.1.12 pair
    /// with an argument of another shape), null for every other item, whose argument the relations admit only in its own
    /// shape and form.</summary>
    private static bool? OoUnivGroupCarried(DataItem item) =>
        item.IsPlainGroup && !StrongTypeModel.IsStrongGroup(item)
            ? OoVarGroupCarried(item) ? true : item.IsImageCapable ? false : null
            : null;

    /// <summary>D-U6a: true when the item's canonical UNIVERSAL box form is the display IMAGE string while
    /// its local crossing form is native — the FormatDisplay/StoreDisplay bridge applies both directions.</summary>
    private static bool OoUnivImageBridged(DataItem item) =>
        !ActivationCrossing.StringCarried(item)
        && item.Pic is { Category: PicCategory.Numeric, IsFloat: false, Usage: Usage.Display };   // CARRIAGE, not image form

    /// <summary>D-U6a's OTHER bridge: true when the item's canonical box is its NATIVE value — a
    /// byte-form numeric other than zoned DISPLAY boxes by value (N:Float / N:Binary / N:Packed …) — while its
    /// local crossing form is the IMAGE string, because the item is windowed (a REDEFINES / cell-backed class
    /// member) or was promoted by StorageFormPass.UnifyCrossing. The box is decided by DESCRIPTOR and never by
    /// either side's storage, so the side whose storage is the image converts through the item's own byte
    /// form; without this arm the callee cast a boxed float to <c>string</c> (InvalidCastException on legal
    /// source) and a windowed caller boxed its image where the callee expected the value.</summary>
    private static bool OoUnivNativeBoxOverImage(DataItem item) =>
        ActivationCrossing.StringCarried(item) && !item.IsGroup && !OoUnivDisplayBoxed(item)
        && item.Pic is { HasImageByteForm: true } && item.Pic.Usage is not Usage.National;

    /// <summary>True when the descriptor's canonical box is the zoned display IMAGE (N:Display:*) — the item's
    /// usage, never its storage (D-U6a).</summary>
    private static bool OoUnivDisplayBoxed(DataItem item) =>
        item.Pic is { Category: PicCategory.Numeric, IsFloat: false } p && p.ByteForm is NumericByteForm.Zoned
        && p.Usage is not Usage.National;

    /// <summary>The callee-side unbox: box value → a local in the FORMAL's own crossing form.</summary>
    private static string OoUnivUnbox(DataItem item, string box) =>
        // The variable-length carrier boxes and unboxes VERBATIM — it is already the crossing form, and its
        // descriptor (V:…) is what the GR7c check compares. Without this arm __CobolInvoke
        // would spell `(string)box!` into a `ref CobolVarGroup` parameter: CS1503 on a method merely DECLARED.
        OoVarGroupCarried(item) ? $"({RuntimeApi.VarGroupType}){box}!"
        // A strong group's leaf vector: the relations admit only an argument of the same type, which
        // the caller boxes as the same vector (OoUnivCallerRead).
        : ActivationCrossing.LeafCarried(item) ? $"(object?[]){box}!"
        : OoUnivNativeBoxOverImage(item) ? NumericRenderer.ImageOfCarrier($"({item.Pic!.EmitType()}){box}!", item)
        : ActivationCrossing.StringCarried(item) ? $"(string){box}!"
        : OoUnivImageBridged(item) ? RuntimeApi.NumStoreDisplay($"(string){box}!", item.ProfileName, $"({item.EmitElementType()})0")
        : OoIsActiveClassFormal(item) ? $"(CobolObject?){box}"   // the universal crossing (OoFormalCrossingType)
        : item.Pic is { Category: PicCategory.ObjectReference } p ? $"({p.EmitType()}){box}"
        : $"({item.EmitElementType()}){box}!";

    /// <summary>The callee-side re-box: a local in the formal's crossing form → the canonical box form.</summary>
    private static string OoUnivRebox(DataItem item, string local) =>
        OoUnivImageBridged(item) ? RuntimeApi.NumFormatDisplay(local, item.ProfileName)
        : OoUnivNativeBoxOverImage(item) ? $"(object?){NumericRenderer.CarrierOfImage(local, item)}"
        : $"(object?){local}";

    /// <summary>Caller-side universal dispatch (D-U6): box every argument per ITS OWN descriptor's canonical
    /// form, dispatch through the GR5 null guard with the bind-normalized literal or the runtime-normalized
    /// identifier-2 value, and deliver RETURNING (GR8) through the receiver's own storage form. Every identifier
    /// argument's box is LIVE over the argument (SR6 — all BY REFERENCE; §2023:14.2.3 GR8): the callee's
    /// formal is a view over it and its area is the argument's cell, so there is no copy-out.</summary>
    public void EmitUniversalInvoke(BoundInvokeUniversal u)
    {
        var w = Ctx.Writer;
        int id = Ctx.Names.NextStoreTmp();
        // A spelled OMITTED argument boxes as the omitted sentinel; a forwarded formal (§2023:8.8.4.8.4 GR1c) boxes its
        // presence and is read only when present (§2023:14.9.23.4 GR10's "except as an argument").
        string?[] fwd = u.Args.Select(a => a.Source is { } s && Ctx.Element.WholeFormalProbe(s) is { } pr
            ? CallEmitter.OmittedTest(pr) : null).ToArray();
        string boxes = string.Join(", ", u.Args.Select((a, i) => a.Address is { } ao
            // An ADDRESS-IDENTIFIER boxes its pointer VALUE — the ONE address-operand renderer the
            // typed path uses — under its class-pointer descriptor; SR19 makes it sending, so nothing copies back.
            ? $"new CobolInvokeArg({EmitHole.Text(ActivationDescriptionTree.Of(a.Description))}, (object?){U.Ptr.AddressOperandText(ao)})"
            : a.Source is not { } src
            ? RuntimeApi.ObjOmittedArgument
            // ⛔ THE BOX IS LIVE OVER THE ARGUMENT (§2023:14.2.3 GR8): its accessors read and write the
            // argument's own storage, so the method's formal (a view over the box) is the argument, and there is no
            // copy-out. A forwarded formal that is omitted boxes as omitted and is never read (GR1c / GR10).
            : (fwd[i] is { } t ? $"{t} ? new CobolInvokeArg({EmitHole.Text(ActivationDescriptionTree.Of(a.Description))}, null, true) : " : "")
              // A reference-modified argument's length is its EVALUATED length (§2023:8.4.3.3.4 GR5c): the runtime measures
              // the slice the box reads, whatever the modifier's form (a literal one measures to its static length).
              + (src is RefModPlace
                ? RuntimeApi.ObjReferenceModifiedArgument(EmitHole.Text(ActivationDescriptionTree.Of(a.Description)),
                    $"(object?){OoUnivCallerRead(src)}", OoUnivCallerWrite(src, "__v", argumentView: true), U.Call.ArgumentArea(src))
                : RuntimeApi.ObjLiveArgument(EmitHole.Text(ActivationDescriptionTree.Of(a.Description)),
                    $"(object?){OoUnivCallerRead(src)}", OoUnivCallerWrite(src, "__v", argumentView: true), U.Call.ArgumentArea(src)))));
        w.Line($"var __ua{id} = new CobolInvokeArg[] {{ {boxes} }};");
        w.Line(u.Returning is not null
            ? $"var __ur{id} = new CobolInvokeArg({EmitHole.Text(ActivationDescriptionTree.Of(u.ReturningDescription!))});"
            : $"CobolInvokeArg? __ur{id} = null;");
        string selector = u.MethodLiteral is { } lit
            ? CSharpLiteral.Format(lit, quote: true)
            // identifier-2's CHARACTER VALUE through the one operand-image reader (§2023:14.9.23.4 GR2a): "the content
            // of the data item referenced by identifier-2"), so an alphanumeric or national GROUP sends its
            // positions as an elementary item does — PlaceRenderer.Read handed the group's struct to a string
            // parameter (CS1503).
            : RuntimeApi.ObjNormalizeMethodName(RuntimeApi.ExternalizedNameInEdition(
                OperandText.FieldImage(u.MethodSource!), Ctx.Data.DialectLevel));   // the edition's spelling, as the literal's
        w.Line($"{RuntimeApi.ObjRequireNonNull(PlaceRenderer.Read(u.Receiver))}.__CobolInvoke({selector}, __ua{id}, __ur{id});");
        if (u.Returning is { } ret)
            w.Line(OoUnivCallerWrite(ret, $"__ur{id}!.Value", argumentView: false) + "   // RETURNING delivery (§2023:14.9.23.4 GR8)");
        U.Call.EmitActivationReturned(u);   // the universal path returns identically (D-EO6)
    }

    /// <summary>INVOKE NULL: identifier-1 is the predefined NULL object reference, so §2023:14.9.23.4 GR5 sets
    /// EC-OO-NULL and terminates the statement. It is raised by the ONE null-receiver guard every instance dispatch goes
    /// through (<c>CobolObject.RequireNonNull</c>) — the same checking-gated raise an INVOKE through a data item
    /// holding NULL takes, inside the same statement guard (the EC-OO-NULL row of <c>StatementRaiseDeclarations.NodeKindRaises</c>), so a
    /// USE declarative on EC-OO-NULL receives it exactly as it does that one.</summary>
    public void EmitNullInvoke(BoundInvokeNull n)
    {
        var b = Statement(out _, out var family);
        using (family)
            Ctx.Writer.Node(b.Commented(b.Do(RequireNonNull(b, b.Constant(new NullableType(RuntimeRefs.Types.CobolObject), null), RuntimeRefs.Types.CobolObject)),
                "INVOKE NULL → EC-OO-NULL (§2023:14.9.23.4 GR5)"));
    }

    /// <summary>The builder and places of an object-oriented statement, under its family's scope (<paramref name="family"/>, which the caller disposes).</summary>
    private EmitBuilder Statement(out TreeEmission tree, out IDisposable family)
    {
        tree = Ctx.RequiredTree("OoEmitter: an object-oriented statement");
        family = tree.Builder.Family(EmitFamily.ObjectOrientedStatements);
        return tree.Builder;
    }

    /// <summary>The null-receiver guard of an invocation (§2023:14.9.23.4 GR5: EC-OO-NULL), <c>CobolObject.RequireNonNull&lt;T&gt;</c> over <paramref name="receiver"/> of the object type
    /// <paramref name="type"/>: the one guard every instance dispatch goes through.</summary>
    private static Call RequireNonNull(EmitBuilder b, EmitExpr receiver, EmitType type) =>
        b.Call(new MethodInstance(RuntimeRefs.CobolObject.RequireNonNull, [type]), null, receiver);

    /// <summary>The object type an object reference <paramref name="target"/> holds, which a reference stored into it converts to (§2023:14.9.39.4 GR9, §2023:8.4.3.5.4).</summary>
    private static EmitType ObjectTypeOf(Place target) => CarrierTypes.Of(target.Item.Carrier);

    /// <summary>The explicit reference conversion of <paramref name="value"/> to the object type <paramref name="target"/> holds: total, since bind proved the conformance
    /// (§2023:14.8.3.3, §2023:14.9.39.3), and a reference conversion changes no object.</summary>
    private static EmitExpr AsObjectOf(EmitBuilder b, EmitExpr value, Place target) =>
        b.Convert(value, ObjectTypeOf(target), ConversionKind.Reference, isImplicit: false);

    /// <summary>SET Format 5 (D-U7; §2023:14.9.39.4 GR9/GR10): copy the ONE sender reference into each target in
    /// order. The cast renders total: conformance was bind-checked (0867), and C# reference conversions
    /// cover the widening directions (typed→universal, subclass→base, null, this).</summary>
    public void EmitSetObjectRef(BoundSetObjectRef s)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        var w = Ctx.Writer;
        var str = new PrimitiveType(Primitive.String);
        if (s.FromExceptionObject)
        {
            // §2023:8.4.3.6 — the register is implicitly UNIVERSAL: a universal target copies the reference;
            // a TYPED target takes the runtime narrow check (conformance through a universal source is a RUNTIME
            // question; failure = EC-OO-UNIVERSAL, Table 13 "A runtime type check failed"), through the one narrowing
            // (CobolObject.NarrowUniversal): the condition is raised only when the SET enables it, and unchecked the
            // run unit ends with none raised (§2023:14.6.13.1.1).
            foreach (var tp in s.Targets)
            {
                var register = b.Call(RuntimeRefs.ExceptionState.get_ExceptionObject, null);
                var td = tp.Item.Pic!.ObjectRef ?? ObjectRefDescriptor.Universal;
                if (td.IsUniversal)
                {
                    w.Node(b.Commented(tree.Places.Write(tp, AsObjectOf(b, register, tp)), "SET universal TO EXCEPTION-OBJECT (§2023:8.4.3.6)"));
                    continue;
                }
                var narrowed = b.Call(new MethodInstance(RuntimeRefs.CobolObject.NarrowUniversal, [ObjectTypeOf(tp)]), null,
                    b.Convert(register, new PrimitiveType(Primitive.Object), ConversionKind.Reference, isImplicit: false),
                    b.Constant(str, $"SET {tp.Item.CobolName} TO EXCEPTION-OBJECT"), b.Constant(str, "ISO §2023:8.4.3.6.3 SR2; §2023:14.6.13.1.6 Table 13"));
                w.Node(b.Commented(tree.Places.Write(tp, narrowed), "SET typed TO EXCEPTION-OBJECT (runtime-narrowed)"));
            }
            return;
        }
        // §2023:14.9.39.4 GR9 — the reference is stored in each receiver "in the order specified", so the SENDER is
        // evaluated once. NULL / SELF / a factory singleton are constants; only a data-item read
        // (which may be subscripted, and which a prior receiver may alias) needs the local (§2023:14.9.39.4 GR16).
        Func<Place, EmitExpr> sender;
        if (s.SourceIsNull) sender = tp => b.Constant(new NullableType(ObjectTypeOf(tp)), null);
        else if (s.SourceIsSelf) sender = _ => b.Load(b.ThisAt(tree.Self));
        else if (s.SourceFactoryCs is { } fac)
        {
            var factory = new ModuleType(fac);
            sender = _ => b.Call(FactoryInstanceGetter(factory), null);
        }
        else if (s.Targets.Count > 1)
        {
            var read = tree.Places.Read(s.Source!);
            var once = b.NewLocal(Ctx.SendOnceName("setOr"), read.Type);
            w.Node(b.Commented(b.LocalDecl(once, read), "ONE evaluation of the sending operand (ISO §2023:14.9.39.4 GR16)"));
            sender = _ => b.Load(b.LocalAt(once));
        }
        else sender = _ => tree.Places.Read(s.Source!);
        foreach (var tp in s.Targets)
            w.Node(b.Commented(tree.Places.Write(tp, AsObjectOf(b, sender(tp), tp)), "SET F5 (ISO §2023:14.9.39.4 GR9 — reference copy)"));
    }

    /// <summary>An object-view's pre-op (ISO §2023:8.4.3.5.4): store identifier-1's reference into the
    /// view's temporary under the AS phrase's description. GR7's UNIVERSAL view checks nothing — every object is a
    /// <c>CobolObject</c>, so the reference converts up; every other description takes the run-time conformance
    /// check (GR2–GR6, EC-OO-CONFORMANCE).</summary>
    public void EmitObjectView(BoundObjectView v)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        EmitExpr source = v.Source is { } s ? tree.Places.Read(s) : b.Load(b.ThisAt(tree.Self));
        EmitExpr viewed = v.View.IsUniversal
            ? AsObjectOf(b, source, v.Target)
            : b.Call(new MethodInstance(RuntimeRefs.CobolObject.ObjectView, [CarrierTypes.OfClass(v.View.Class)]), null,
                b.Convert(source, new PrimitiveType(Primitive.Object), ConversionKind.Reference, isImplicit: false),
                b.Constant(new PrimitiveType(Primitive.Boolean), v.View.Only), b.Constant(new PrimitiveType(Primitive.String), v.Written));
        Ctx.Writer.Node(b.Commented(tree.Places.Write(v.Target, viewed), "object-view (ISO §2023:8.4.3.5.4)"));
    }

    /// <summary>SELF as an identifier operand (ISO §2023:8.4.3.8.4 GR1): store the reference to the object the
    /// method was invoked on into the ACTIVE-CLASS temporary. The object is of that class by GR1, so nothing is
    /// checked.</summary>
    public void EmitSelfReference(BoundSelfReference s)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        Ctx.Writer.Node(b.Commented(tree.Places.Write(s.Target, AsObjectOf(b, b.Load(b.ThisAt(tree.Self)), s.Target)), "SELF (ISO §2023:8.4.3.8.4 GR1)"));
    }

    /// <summary>The two §2023:8.5.1.12 shapes of a FIXED-length group argument and the variable-length group formal it meets
    /// — what <c>VarGroupConversion.FromImage</c> / <c>OverlaidImage</c> convert between; null when the
    /// argument is itself variable-length (it composes its own carrier) or is not a group place a shape can be stated for.
    /// A redefinition or cell VIEW of a group is that group's storage and has its shape like any other (a group passed BY
    /// REFERENCE is claimed onto a cell — the INVOKE twin of <c>CallEmitter.BoundaryAtoms</c>); a
    /// reference-modified operand denotes no item, so it has none. Bind has already run the §2023:8.5.1.12 relation, so the
    /// pair is compatible here, as it is for a MOVE.</summary>
    private static (GroupAtom[] Argument, GroupAtom[] Formal)? FixedArgumentShapes(Place arg, DataItem formal) =>
        ActivationCrossing.Of(arg) is not CallCrossing.VarGroup
        && arg.DescribedItem is { IsImageCapable: true } item
        && VariableLengthCompatibility.GroupAtoms(item) is { } argShape
        && VariableLengthCompatibility.GroupAtoms(formal) is { } formalShape
            ? (argShape, formalShape)
            : null;

    /// <summary>The mirror of <see cref="FixedArgumentShapes"/>: the shapes of the VARIABLE-length
    /// group place <paramref name="varSide"/> and of the FIXED-length group <paramref name="fixedSide"/> it meets — a
    /// variable-length argument into a fixed-length group formal, or a RETURNING pair with one side of each (§2023:14.8.2.2 /
    /// §2023:14.8.3.2: "shall be compatible, as described in 8.5.1.12"). Null for any other pair — including two
    /// variable-length groups, which cross component-wise (<see cref="VarGroupShapes"/>).</summary>
    private static (GroupAtom[] Variable, GroupAtom[] Fixed)? VarPlaceShapes(Place varSide, DataItem fixedSide) =>
        ActivationCrossing.Of(varSide) is CallCrossing.VarGroup && ItemCategory.IsGroupItem(fixedSide)
        && !VariableLengthCompatibility.IsVariableLength(fixedSide)
        && VariableLengthCompatibility.GroupAtoms(varSide.Item) is { } varShape
        && VariableLengthCompatibility.GroupAtoms(fixedSide) is { } fixedShape
            ? (varShape, fixedShape)
            : null;

    /// <summary>The §2023:8.5.1.12 atoms of the variable-length group place <paramref name="place"/> and of the
    /// variable-length group <paramref name="other"/> it crosses to or from, when the two are of DIFFERENT shapes —
    /// compatible (bind proved it) but not carried alike, so the carrier is rebuilt (<c>VarGroupConversion.Reshape</c>) and a
    /// store overlaid back (<c>VarGroupConversion.Overlay</c>). Null when the shapes are the same (the carrier
    /// crosses as it is) or either side is not a variable-length group.</summary>
    private static (GroupAtom[] PlaceShape, GroupAtom[] OtherShape)? VarGroupShapes(Place place, DataItem other) =>
        ActivationCrossing.Of(place) is CallCrossing.VarGroup && place.DescribedItem is { } item
        && VariableLengthCompatibility.IsVariableLength(other)
        && VariableLengthCompatibility.GroupAtoms(item) is { } placeShape
        && VariableLengthCompatibility.GroupAtoms(other) is { } otherShape
        && !GroupCompatibility.SameShape(placeShape, otherShape)
            ? (placeShape, otherShape)
            : null;

    /// <summary>⛔ THE CALLER'S BOX OF ONE UNIVERSAL ARGUMENT — D10's canonical box, in the ARGUMENT's own form (the
    /// callee converts a group box it admits in another shape, <see cref="UniversalGroupCarrier"/>): a string-carried
    /// item → string, a variable-length group → its carrier, a strong group with no image → its leaf vector (the vector its
    /// typed crossing uses), an object reference → the reference, a numeric → per
    /// <see cref="OoUnivImageBridged"/> / <see cref="OoUnivNativeBoxOverImage"/>. Any other GROUP is string-carried, so
    /// its box is its character IMAGE — read through <see cref="CallEmitter.CallStringRead"/>, the ONE boundary reader
    /// the CALL and the typed INVOKE lanes use (the full image of an alphanumeric group, the elementary alphabet of a bit
    /// / national group). <see cref="OoUnivCallerWrite"/> carries the twin of every arm
    /// here; <c>UniversalCrossingShapeDriftTests</c> holds the pair together shape by shape.</summary>
    private static string OoUnivCallerRead(Place p) =>
        p is RefModPlace ? PlaceRenderer.Read(p)
        // Every universal argument is BY REFERENCE (§2023:14.9.23.3 SR6), so the box reads the argument's STORAGE.
        : ActivationCrossing.Of(p) is CallCrossing.VarGroup ? PlaceRenderer.VarGroupBoundaryImage(p, "INVOKE argument", byReference: true)
        : ActivationCrossing.LeafCarried(p.Item) ? PlaceRenderer.GroupLeaves(p)
        : p.Item.IsGroup ? CallEmitter.CallStringRead(p)
        : OoUnivImageBridged(p.Item) ? PlaceRenderer.Read(new NumericImagePlace(p))
        : OoUnivNativeBoxOverImage(p.Item) ? $"(object?){NumericRenderer.CarrierOfImage(PlaceRenderer.Read(p), p.Item)}"
        : PlaceRenderer.Read(p);

    /// <summary>The caller's copy-out / RETURNING delivery of a universal box — the twin of <see cref="OoUnivCallerRead"/>,
    /// arm for arm. The box comes back in the argument's own form (a smaller formal group's write-back is spliced over the
    /// argument's image by the callee, §2023:14.8.2.2 SR1), so a fixed group takes its whole image back through the boundary
    /// writer that distributes the FULL image (the elementary alphabet for a bit / national group).
    /// <para>⛔ <paramref name="argumentView"/> is true for the WRITE HALF of an argument's live box, false for the RETURNING
    /// delivery. The write half of a group's box is the method's whole image stored back
    /// at its return, whichever occurrences it stored into, so it is a boundary copy that records no receiving reference
    /// (<see cref="CallEmitter.BoundaryCopyWrite"/>); the RETURNING delivery is the INVOKE statement's own store into its
    /// receiving item (§2023:14.9.23.4 GR8), recorded like any other store (<see cref="CallEmitter.CallStringWrite"/>).</para></summary>
    private static string OoUnivCallerWrite(Place p, string box, bool argumentView) =>
        p is RefModPlace ? PlaceRenderer.Write(p, $"(string){box}!")
        : ActivationCrossing.Of(p) is CallCrossing.VarGroup
            ? PlaceRenderer.WriteVarGroupImage(p, $"({RuntimeApi.VarGroupType}){box}!", "INVOKE copy-out into")
        : ActivationCrossing.LeafCarried(p.Item) ? PlaceRenderer.WriteGroupLeaves(p, $"(object?[]){box}!")
        : p.Item.IsGroup ? argumentView ? CallEmitter.BoundaryCopyWrite(p, $"(string){box}!") : CallEmitter.CallStringWrite(p, $"(string){box}!")
        : OoUnivNativeBoxOverImage(p.Item) ? PlaceRenderer.Write(p, NumericRenderer.ImageOfCarrier($"({p.Item.Pic!.EmitType()}){box}!", p.Item))
        : ActivationCrossing.StringCarried(p.Item) ? PlaceRenderer.Write(p, $"(string){box}!")
        : OoUnivImageBridged(p.Item) ? PlaceRenderer.Write(new NumericImagePlace(p), $"(string){box}!")
        : p.Item.Pic is { Category: PicCategory.ObjectReference } pic
            ? PlaceRenderer.Write(p, RuntimeApi.ObjNarrowUniversal(pic.EmitType().TrimEnd('?'), box,
                $"INVOKE (universal) delivery into '{p.Item.CobolName}'", "ISO §2023:14.9.23.4 GR7c; §2023:14.8.3.3"))
        : PlaceRenderer.Write(p, $"({p.Item.EmitElementType()}){box}!");

    /// <summary>
    /// Emit one METHOD-ID as a real typed C# method (slice 2 — deep-dive D3/D6/D7/D8): every formal arrives as its
    /// argument's carrier, area and presence flag (<see cref="OoSignatureNodes"/>) and OCCUPIES the argument's storage
    /// (§2023:14.2.3 GR8) — a resident formal through its carrier, an area formal laid over the argument's
    /// cell; the other LINKAGE/LOCAL-STORAGE roots are locals (LOCAL-STORAGE re-initializes each activation, §2023:8.6.4), the
    /// method's paragraph slice is a LOCAL-FUNCTION dispatcher (<c>__MDispatch</c> — it captures the locals by
    /// reference, so PERFORM recursion and the implicitly-RECURSIVE method rule, §12032/:12032, are structural), and
    /// the RETURNING local is the C# return value (§2023:14.9.23.4 GR8). D7: <c>virtual</c> by default. The exit-bounded
    /// slice is the trap-#4 guard.
    /// </summary>
    /// <para>With <paramref name="superTarget"/> the body renders under that NON-virtual name instead, a SUPER TARGET
    /// (<see cref="OoClassSymbol.SuperTargets"/>), and the method's slot is <see cref="SuperTargetSlot"/>.</para>
    private void EmitMethod(BoundProgram bound, OoMethodSymbol m, BoundMethod boundMethod, DataEmitter fields, CodeWriter w, MethodRecord? record,
        string? superTarget = null)
    {
        foreach (var (index, flag) in PresenceParameters(m)) Ctx.Tree!.Places.DeclarePresence(index, flag);
        string name = superTarget ?? m.ClrName;
        // The method's declaration (kb/Work PB7251 wave D): the one method ABI's signature (OoSignatureNodes), its slot in the type (SlotOf; a SUPER target is a direct,
        // non-virtual method), and with the method's repository record its attributes (DESIGN-external-repository §6.2).
        var (slot, overridden) = superTarget is null ? SlotOf(m) : (MethodSlot.Direct, (MethodRef?)null);
        MethodDecl Declared(EmitBuilder b, Block body)
        {
            using var unitFamily = b.Family(EmitFamily.ObjectOrientedUnits);
            var (returns, nullability) = OoSignatureNodes.Return(m);
            return OoSignatureNodes.WithRecord(b, b.Stamp(new MethodDecl(name, OoSignatureNodes.Parameters(b, m, record), returns, nullability, false, Visibility.Public, body, []))
                with { Slot = slot, Overridden = overridden, Comments = [b.Stamp(new Comment($"METHOD-ID {m.Name} (ISO §2023:11.7)", CommentPlacement.OwnLine))] }, record);
        }
        if (m.PropertySubject is { } subject)
        {
            // A PROPERTY-clause-synthesized accessor (D-P1): a DIRECT field body — identical descriptions
            // make the spec's implicit MOVE a straight copy (§2023:13.18.42.4 GR1/GR2 :21214-21229).
            // ⛔ THROUGH THE SUBJECT'S PLACE, never its C# name: a subject whose record is
            // cell-backed (an ADDRESS OF target) or a Tier-B REDEFINES window has NO field of its own — its storage
            // is a window over the class backing — so `=> {ClrName}` was a CS0103 on legal source. A plain field's
            // place renders as its name, so the ordinary accessor is unchanged.
            var subjPlace = Places.Of(subject);
            string getExpr = subjPlace is null ? subject.ClrName : PlaceRenderer.Read(subjPlace);
            // An accessor is a method activation too (§2023:14.9.23.4 GR7d) — its external-item check precedes its body.
            var checks = new EmitBuilder();
            using var family = checks.Family(EmitFamily.ObjectOrientedStatements);
            var accessor = ImmutableArray.CreateBuilder<EmitStmt>();
            if (MethodExternalCheck(checks, m) is { } check) accessor.Add(checks.Do(check));
            if (m.Accessor == 'G')
                // PROPERTY GET (§2023:13.18.42.4 GR1): the subject's value
                accessor.Add(checks.Return(checks.Text(getExpr, OoSignatureNodes.Return(m).Type)));
            else
            {
                // The setter's one formal (§2023:11.7.3 SR7) crosses through the SAME signature builder as every
                // method, so a PROPERTY SET that overrides or implements a written SET method cannot drift from it.
                string param = m.Binding!.Formals[0].ParamName;
                // An ACTIVE-CLASS property's setter formal crosses as the universal type (OoFormalCrossingType); the
                // subject is the containing class's reference, so the store narrows it (GR22 e)).
                string value = OoIsActiveClassFormal(m.Binding!.Formals[0].Item) ? $"({subject.EmitElementType()}){param}.Value" : $"{param}.Value";
                string store = subjPlace is null ? $"{subject.ClrName} = {value};" : PlaceRenderer.Write(subjPlace, value);
                // PROPERTY SET (GR2): the subject receives the formal's value, through the subject's place (D4's text, a run of it)
                var stored = w.OpenStatements();
                w.Line(store);
                accessor.Add(stored.Close());
            }
            w.Member(Declared(checks, checks.Block(accessor.ToImmutable())));
            return;
        }
        // METHOD-ID (ISO §2023:11.7)
        {
            // The body is nodes of the object-oriented statements family (kb/Work PB7003). What the formals, the data pointers, the boundary values and the
            // statements still write as text stands in it as runs of that text: the per-activation data-pointer seeds and their restore, the storage of the
            // activation (its formals' adaptation and its locals), the dispatcher with its selection machinery (DispatchEmitter.EmitDispatchMethod), the copy-out
            // and the RETURNING delivery.
            var b = Ctx.Tree!.Builder;
            using var family = b.Family(EmitFamily.ObjectOrientedStatements);
            var body = ImmutableArray.CreateBuilder<EmitStmt>();
            // ⛔ THE METHOD IS ITS OWN SOURCE ELEMENT: its declaratives, handlers,
            // automatic propagation, header RAISING census and formals are in force for its whole body, over the class half's,
            // and the end of this block restores the half's by construction (ElementEmissionScope.OfMethod).
            using var methodElement = Ctx.EnterElement(ElementEmissionScope.OfMethod(Ctx.Element, m, boundMethod, bound));
            var methodName = b.Constant(Str, m.Name.ToUpperInvariant());
            var className = b.Constant(Str, m.Owner.Name.ToUpperInvariant());
            // §2023:14.9.23.4 GR7b: "If the method is not found or the resources necessary to execute the
            // method are not available, the EC-OO-METHOD exception condition is set to exist, the method invocation is not
            // successful" — the resource is the stack the activation needs (ActivationStack), asked first, as GR7 b)
            // precedes d). Here, in the body, for the reason the frame push below is: a method is reached by a typed direct
            // call, by __CobolInvoke and by an inline invocation, and this is the one place all three pass through.
            body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ActivationStack.RequireForMethod, null, methodName, className)), "§2023:14.9.23.4 GR7 b) — the activation's stack"));
            // §2023:14.9.23.4 GR7d BEFORE e): the external items are checked as part of the ACTIVATION ATTEMPT, so a
            // violation leaves before control is transferred — no module-stack frame, no storage seeded, no statement
            // run ("the method invocation is not successful").
            if (MethodExternalCheck(b, m) is { } extCheck)
                body.Add(b.Commented(b.Do(extCheck), "§2023:14.9.23.4 GR7 d) — the method activation's §2023:14.8.4 external-item check"));
            // ⛔ THE METHOD IS A RUNTIME ELEMENT AND MUST APPEAR ON THE MODULE-NAME STACK.
            // §2023:15.65.4 RV5 names the four activation mechanisms outright — "This may be by a CALL statement, an
            // INVOKE statement, a function reference, or an inline invocation" — and INVOKE was the one missing,
            // so inside a method ACTIVATING returned the SINGLE SPACE r5 reserves for a main program (claiming the
            // method WAS one), CURRENT returned the caller's name, and STACK omitted the method entirely.
            // ⚠ THE FORMER JUSTIFICATION CITED REAL RULES THAT DO NOT GOVERN: r3 is about elements that are NOT
            // COBOL runtime elements, and r4 is about the FORM of the name — it even lists "method-id" among the
            // forms an implementor may return, which presumes the element is THERE. Latitude over which name
            // string, never over whether the frame exists.
            // The push is HERE, not at the INVOKE site, because a method is reached by a typed direct call, by the
            // universal __CobolInvoke switch, and by an inline invocation — one mechanism, not three arms.
            // Frame = (method name, declaring class as the compilation unit's outermost element, not nested), so
            // r7 CURRENT yields the class, r5 ACTIVATING the invoker, and r9 STACK the full chain.
            var stack = b.NewLocal("__ms", RuntimeRefs.Types.ModuleStack);
            EmitExpr Stack() => b.Load(b.LocalAt(stack));
            body.Add(b.LocalDecl(stack, b.Call(RuntimeRefs.CobolModule.get_Stack, null)));
            body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ModuleStack.Push, Stack(), methodName, className, b.Constant(Bool, false), b.Constant(Bool, true),
                    b.Constant(RuntimeRefs.ModuleStack.Push.ParameterTypes[4], null))),
                "§2023:15.65.4 RV5 — INVOKE is an activation; §2023:8.6.6: a method is always recursive"));
            // ⛔ THE METHOD'S OWN OPTIONS AND LOCAL-STORAGE ROOTS GOVERN ITS LOCAL-STORAGE INITIAL STATE:
            // §2023:13.6.4 GR2 sends LOCAL-STORAGE to §2023:11.9.10, whose GR2 applies the OPTIONS INITIALIZE clause of the source
            // element — this method's own OPTIONS paragraph, else the class's (§2023:11.9.4 GR1) — to "the storage allocated
            // for" the sections it names. The class half's data model carries the class-level clause only and no method
            // roots, so both are swapped in for EVERY initializer of the activation — the cell seeds below (an ADDRESS-OF-taken record's cell has no other
            // initializer), the LOCAL-STORAGE locals and the method body (the options scope is closed after the body, the activation roots after the locals).
            var methodOptions = m.MethodOptions is { } own ? Ctx.Options.Push(own) : (Scoped<OptionsModel>.RestoreScope?)null;
            var savedActivationRoots = Ctx.ActivationLocalRoots;
            Ctx.ActivationLocalRoots = m.Binding!.LocalRoots;
            // The per-ACTIVATION data-pointer members: save the activator's, start this activation
            // fresh, and restore in the activation's finally — so a recursive INVOKE on the same object neither
            // inherits nor clobbers its caller's based address or LOCAL-STORAGE cell (§2023:8.6.4; §2023:8.6.5).
            var ptrSeeds = ActivationPointerSeeds(b, Ctx.RequiredTree("OoEmitter: a method's data-pointer seeds").Self, Ctx.Data,
                m.Binding!.LocalRoots.Concat(m.Binding!.LinkageRoots)).ToList();
            var ptrSaved = new List<Local>(ptrSeeds.Count);
            foreach (var seed in ptrSeeds)
            {
                var saved = b.NewLocal($"__ptrSv{ptrSaved.Count}", seed.Member.Type);
                ptrSaved.Add(saved);
                body.Add(b.Commented(b.LocalDecl(saved, b.Load(seed.At(b))), "the activator's data-pointer storage, restored at the exit (ISO §2023:8.6.4)"));
                body.Add(b.Commented(b.Do(b.Store(seed.At(b), seed.Fresh)), "per-activation data-pointer storage (ISO §2023:8.6.4)"));
            }
            // The ACTIVATION's nonfatal selector (the method twin of ProgramTable's install): a
            // condition raised at a RUNTIME site while this method executes selects over THIS method's declaratives
            // (§2023:14.9.49.4 GR4a), never its invoker's. Installed on the method's own frame where its selection is in
            // scope (below); the frame's pop in the activation's finally hands back the invoker's. Only an
            // EC-model group raises through it.
            bool nfInstall = ecState.Active && (m.Binding!.EntryPc <= m.Binding!.EndPc || boundMethod.Declaratives.Count > 0);
            // The activation: its storage, its statements, its copy-out and its RETURNING delivery, in a try whose finally ends it.
            var activation = ImmutableArray.CreateBuilder<EmitStmt>();
            var storage = w.OpenStatements();
            if (Ctx.Data.Configuration.Classification is { } cls)
                // The class's CHARACTER CLASSIFICATION, resolved at THIS method's activation (ISO §2023:12.3.6.4 GR8; §2023:14.6.6 GR2 —
                // a method is a runtime element) into a local the method's dispatch local function captures.
                w.Line(ObjectComputerEmit.ClassificationLocal(cls));
            // LINKAGE roots → locals: a formal seeds from its parameter (copy-in; the copy-out below realizes
            // the BY REFERENCE write-through at the method boundary); the RETURNING item and unattached
            // entries start at their initial state (§2023:14.2.3 GR6 — callee-allocated). An OMITTED formal
            // (its presence flag true — §2023:14.9.23.4 GR9) has no argument to copy in: its local starts at its
            // initial state instead, and §2023:14.9.23.4 GR10 makes any content a reference observes undefined.
            foreach (var root in m.Binding!.LinkageRoots)
            {
                // A Tier-A (alias) view root forwards to its canonical's field — no local (symmetry with
                // BuildPhysicals; DESIGN §4.1; M2-OO-1h review C).
                if (root.IsAliasView) continue;
                // ⛔ A FORMAL OCCUPIES ITS ARGUMENT'S STORAGE (ISO §2023:14.2.3 GR8: "If the argument is passed by reference, the
                // activated runtime element operates as if the formal parameter occupies the same storage area as the
                // argument", the method arm). A RESIDENT formal reads and writes through the argument's
                // carrier local on every access (its C# path IS `{carrier}.Value`, the local LocalNames.Of spells from
                // OoFormal.Carrier); an AREA formal's description is laid
                // over the argument's own cell, so a second formal passed the same argument, the activating element's own
                // references and a callback all see every store at once. Only an argument with no cell area (BY CONTENT,
                // a BY VALUE formal, storage that is not a cell) gives an area formal a fresh cell, filled here from the
                // carrier and, BY REFERENCE, stored back at return.
                if (m.Binding!.Formals.FirstOrDefault(f => ReferenceEquals(f.Item, root)) is { } bf)
                {
                    if (bf.CarrierResident)
                    {
                        // An ACTIVE-CLASS formal crosses as the universal type (OoFormalCrossingType) and is viewed as the
                        // containing class — GR22 e) guarantees the invoker's class is that class or a subclass.
                        var (rType, rInit) = fields.RootDecl(root);
                        string adopt = OoIsActiveClassFormal(root)
                            ? $"ManagedPointer<{rType}>.OverField(() => ({rType}){bf.ParamName}.Value, __v => {bf.ParamName}.Value = {CallEmitter.ObjectReferenceAs(root, OoFormalCrossingType(root), "__v")})"
                            : bf.ParamName;
                        // An OMITTED formal (§2023:14.9.23.4 GR9) has no argument: its storage starts at its initial state,
                        // which an unchecked reference reads (GR10 leaves it undefined — the documented leniency).
                        RootLocal(w, LocalRootSegment.CarrierPointerTo(bf.Carrier, root, null), $"{bf.OmittedFlag} ? ManagedPointer<{rType}>.Cell({rInit}) : {adopt}",
                            $"LINKAGE formal {root.CobolName} — the argument's carrier, per-access (§2023:14.2.3 GR8)");
                        continue;
                    }
                    if (bf.IsArea)
                    {
                        var (shape, fresh) = fields.AreaFormalShape(root);
                        w.Line($"{bf.AreaPointerClrName} = {RuntimeApi.ArgAdaptAreaOf(bf.ByValue ? "null" : bf.AreaParam, $"!{bf.OmittedFlag}", root.Class!.Width, shape, fresh)};   "
                            + $"// LINKAGE formal {root.CobolName} — laid over the argument's area (§2023:14.2.3 GR8)");
                        // …and, BY REFERENCE, records from then on the receiving references made through it, which a view
                        // over storage a store can grow takes back at return (ManagedPointer.Watch).
                        string watch = bf.ByValue ? "" : $" {bf.ParamName}.{nameof(ManagedPointer<string>.Watch)}({bf.AreaPointerClrName});";
                        w.Line($"if (!{bf.OmittedFlag} && !ReferenceEquals({bf.AreaPointerClrName}, {bf.AreaParam})) {{ {MethodCellFormalStore(root, $"{bf.ParamName}.Value")}{watch} }}   "
                            + "// no area to share: the fresh cell takes the argument's value (§2023:14.2.3 GR9 / GR10)");
                        continue;
                    }
                }
                // A method Tier-B REDEFINES canonical's storage is its string backing, not the root struct (M2-OO-1h
                // step 3) — emit that as the local; a LINKAGE formal seeds it from the caller's image, width-normalized
                // to the class width (a wider redefiner needs the full backing — review D), else from the initializer.
                if (MethodBackingDecl(fields, root) is { } bkl)
                {
                    var formalB = m.Binding!.Formals.FirstOrDefault(f => ReferenceEquals(f.Item, root));
                    RootLocal(w, LocalRootSegment.ForCharacters(bkl.Local, null),
                        formalB is null ? bkl.Init : $"{formalB.OmittedFlag} ? {bkl.Init} : {RuntimeApi.StrStore($"{formalB.ParamName}.Value", $"{root.Class!.Width}")}",
                        $"LINKAGE Tier-B REDEFINES backing for {root.CobolName}");
                    continue;
                }
                // A NON-canonical Tier-B member is a WINDOW over that backing, never a second storage — the same
                // skip ProgramEmitter's LOCAL-STORAGE loop makes (one rule, three loops). Without it a method-scoped view root
                // would declare its OWN local, splitting one §2023:13.18.44 storage area in two; and a collapsed GROUP
                // emits no record-struct type at all, so it would be a CS0246 on legal source.
                // An ADDRESS-OF-taken LINKAGE formal (method arm): its storage is the per-activation
                // StorageCell ActivationPointerSeeds just re-seeded with the initial image (§2023:14.2.3 GR6 for the RETURNING
                // item and an omitted formal), so a PRESENT formal copies the argument into that cell — the same
                // boundary copy every other formal takes, into the one storage its ADDRESS OF names (§2023:8.4.3.11.4 GR1).
                if (root.Class is { Tier: RedefinesTier.StringCanonical, IsCellBacked: true } cellCls
                    && ReferenceEquals(cellCls.Canonical, root))
                {
                    if (m.Binding!.Formals.FirstOrDefault(f => ReferenceEquals(f.Item, root)) is { } cf)
                        w.Line($"if (!{cf.OmittedFlag}) {{ {MethodCellFormalStore(root, $"{cf.ParamName}.Value")} }}   "
                            + $"// LINKAGE formal {root.CobolName} (BY REFERENCE copy-in to its addressable cell, §2023:14.2.3 GR8)");
                    continue;
                }
                if (root.Class is { Tier: RedefinesTier.StringCanonical }) continue;
                var (type, init) = fields.RootDecl(root);
                var ownStorage = LocalRootSegment.ForField(ActivationLocalOf(root), root);   // the root's own storage
                var formal = m.Binding!.Formals.FirstOrDefault(f => ReferenceEquals(f.Item, root));
                if (formal is null && root is { IsAnyLength: true, Pic: { } anyPic })
                    // An ANY LENGTH RETURNING item starts as n repetitions of its picture symbol, n being the activator's
                    // receiver length (§2023:13.18.2.4 GR1b) — OoSignatureNodes's trailing parameter.
                    RootLocal(w, ownStorage, $"new string({RuntimeApi.AnyLengthFill(anyPic)}, {RetLenParam})",
                        $"LINKAGE {root.CobolName} (ANY LENGTH RETURNING — n is the activator's, §2023:13.18.2.4 GR1 b))");
                else if (formal is null)
                    RootLocal(w, ownStorage, init, $"LINKAGE {root.CobolName} (§2023:14.2.3 GR6)");
                else if (root.IsGroup)
                {
                    // The image crossing: construct (arrays allocated), then distribute the caller's image
                    // through ⛔ THE ONE GROUP-IMAGE STORE (the capability-consulting store). Spelling
                    // `{root}.FromImage({param})` directly, with NO capability consult, so a method DECLARING
                    // `01 G. 05 P USAGE POINTER. 05 A PIC X(4).` as a formal would fail BACKEND compilation with
                    // CS1061 — `RecordStructEmitter` emits the codec for exactly `ElementImageCapable` items and
                    // a POINTER leaf is in neither of its category lists. Nothing invoked the method: the bind
                    // side (`OoDataBinder`) applies no image screen and the relations' description of such a
                    // group (`ActivationDescriptions.Of` answers none) is asked only when an INVOKE or an
                    // override/implements PAIR exists, so a merely-DECLARED method must not emit uncompilable C#.
                    RootLocal(w, ownStorage, init, $"LINKAGE formal {root.CobolName} (group — image crossing)");
                    w.Line($"if (!{formal.OmittedFlag}) {{ " + (OoVarGroupCarried(root)
                        // §2023:8.5.1.12's component carrier — the variable-length twin of the
                        // image distribution, through the SAME ONE channel.
                        ? PlaceRenderer.WriteVarGroupImage(MethodRootPlace(root), $"{formal.ParamName}.Value",
                            "OO method LINKAGE formal copy-in of", formalStorage: true)
                        // A bit / national group receives its ELEMENTARY value through the CALL boundary's ONE
                        // write (the twin of MethodBoundaryValue's arm).
                        : root.IsAsIfElementary ? CallEmitter.CallStringWrite(MethodRootPlace(root), $"{formal.ParamName}.Value")
                        // A strong group with no character image is rebuilt from its leaf vector.
                        : ActivationCrossing.LeafCarried(root) ? PlaceRenderer.WriteGroupLeaves(MethodRootPlace(root), $"{formal.ParamName}.Value")
                        : PlaceRenderer.WriteFullGroupImage(MethodRootPlace(root), $"{formal.ParamName}.Value",
                            "OO method LINKAGE formal copy-in")) + " }");
                }
                else
                    // An ACTIVE-CLASS formal crosses as the universal type (OoFormalCrossingType) and is viewed as the
                    // containing class here — GR22 e) guarantees the invoker's class is that class or a subclass.
                    RootLocal(w, ownStorage, $"{formal.OmittedFlag} ? {init} : {(OoIsActiveClassFormal(root) ? $"({type})" : "")}{formal.ParamName}.Value",
                        $"LINKAGE formal {root.CobolName} (BY REFERENCE copy-in; omitted → initial state)");
            }
            foreach (var root in m.Binding!.LocalRoots)
            {
                if (root.IsAliasView) continue;   // Tier-A view → no local (review C)
                if (MethodBackingDecl(fields, root) is { } bkl)   // Tier-B canonical → the string backing local (M2-OO-1h step 3)
                {
                    RootLocal(w, LocalRootSegment.ForCharacters(bkl.Local, null), bkl.Init,
                        $"LOCAL-STORAGE Tier-B REDEFINES backing for {root.CobolName} (§2023:8.6.4)");
                    continue;
                }
                if (root.Class is { Tier: RedefinesTier.StringCanonical }) continue;   // a view — a window over the backing, no local
                RootLocal(w, LocalRootSegment.ForField(ActivationLocalOf(root), root), fields.RootDecl(root).Init,
                    $"LOCAL-STORAGE {root.CobolName} — re-initialized each activation (§2023:8.6.4)");
            }
            Ctx.ActivationLocalRoots = savedActivationRoots;
            // A method LOCAL/LINKAGE table's INDEXED BY cell is a per-activation local (§2023:8.6.4; M2-OO-1h step 4) —
            // the method's own cell (§2023:11.7.4 GR5), reset to 1 each activation, never the shared class index field.
            foreach (var root in m.Binding!.LocalRoots.Concat(m.Binding!.LinkageRoots))
                foreach (var idx in IndexDeclaration.Under(root))
                    w.Line($"long {idx.Cell} = 1;   // INDEX-NAME {idx.Name} (LOCAL/LINKAGE table cell, §2023:8.6.4)");
            activation.Add(storage.Close());
            // ⛔ THE METHOD IS ITS OWN SELECTION SCOPE (design SSOT §9.10). §2023:14.9.49.4 GR3 selects
            // over "the USE statements in the source element" and GR4 a) makes that the element containing the
            // raising statement — this method. So the per-unit selection state is set to THIS method's for the
            // duration of its body and restored after: its USE declaratives (§2023:14.2.2 SR10 admits them in a method
            // definition) and/or its Format-3 PERFORM handlers (whose pc-ranges were appended to the class pc space;
            // F3HandlerBasePc is the CLASS handler base, HandlerUseId = DeclCount + (pc − base)). A method with
            // neither keeps no selection machinery and is byte-identical.
            var mDecls = boundMethod.Declaratives;
            bool methodF3 = m.Binding!.HandlerCount > 0;
            bool methodSelects = methodF3 || mDecls.Count > 0;
            // BY REFERENCE copy-out (§2023:14.2.3 GR8). A Tier-B REDEFINES canonical's storage IS its string backing (a
            // width-correct image), not the suppressed root struct — write that back, else the generated C# names an
            // undeclared local (review A/emission).
            var copyOut = new List<string>();
            foreach (var f in m.Binding!.Formals)
            {
                // A BY VALUE formal is a detached copy: "stores must never reach the caller" (§2023:14.2.3 GR10), so there is
                // no copy-out — the activator's slot is a temporary it discards. A RESIDENT formal has
                // nothing to copy: every store already went through the argument's carrier.
                if (f.ByValue || f.CarrierResident) continue;
                // An AREA formal laid over its argument's own cell has no copy; one that took a fresh cell stores it back.
                // No copy-out for an omitted formal: there is no argument, and the caller's slot is a placeholder.
                copyOut.Add(f.IsArea
                    ? $"if (!{f.OmittedFlag} && !ReferenceEquals({f.AreaPointerClrName}, {f.AreaParam})) {f.ParamName}.Value = {MethodCellFormalLoad(f.Item)};   "
                        + "// BY REFERENCE store-back of a fresh area (§2023:14.2.3 GR8)"
                    : $"if (!{f.OmittedFlag}) {f.ParamName}.Value = {MethodBoundaryValue(fields, f.Item, "OO method BY REFERENCE copy-out")};   "
                        + "// BY REFERENCE copy-out of a formal whose area no cell carries (see DataBinder.CellCanCarry)");
            }
            if (m.Binding!.EntryPc <= m.Binding!.EndPc || mDecls.Count > 0)
            {
                // The method's slice of the class's one pc space, as the LOCAL FUNCTION __MDispatch (kb/Work PB6907; it captures the locals
                // above by reference — zero allocation for direct calls). The slice opens at the method's
                // declarative sections (DeclStartPc), entered only through the method's own __RunUse.
                // The method's GR4 a) USE BEFORE REPORTING selectors — declared BEFORE the dispatch
                // local function whose GENERATE/TERMINATE statements capture the cached-delegate slot.
                // The machinery's local functions are named first (DispatchState.MethodUse): the report selectors call __RunUse, the selectors call one another, and
                // the statements of __MDispatch call them, each through DispatchState.UseMachineryCall.
                var mdispatch = b.NewLocalFunction("__MDispatch", Int);
                bool methodIoChecked = mDecls.Count > 0 && bound.Ec is { HasIoChecked: true };
                using var methodUse = methodSelects ? dispatch.EnterMethodUse(U.Dispatch.MethodUseFunctions(b, mDecls, methodIoChecked, methodF3)) : null;
                var dispatcher = w.OpenStatements();
                void PlaceStatement(EmitStmt statement)
                {
                    if (dispatcher.Close() is { Recording.IsEmpty: false } text) activation.Add(text);
                    activation.Add(statement);
                    dispatcher = w.OpenStatements();
                }
                U.ReportWriter.EmitMethodBeforeReportingSelectors(mDecls, PlaceStatement);
                if (methodSelects)
                    // The ONE selection-machinery emitter, as LOCAL FUNCTIONS of this method (they call the local
                    // __MDispatch and capture the method's data). __useActive is sized to the declaratives plus the
                    // CLASS total handler count (the ONE HandlerUseId formula). ⛔ EMITTED BEFORE __MDispatch, as a
                    // program's machinery is emitted before its __Dispatch: the guard array is a LOCAL here, and C#
                    // refuses a local function body that names a local declared after it (CS0841) — a format 1 SORT
                    // in the method's body registers it for §2023:14.9.40.4 GR17 (EcEmitter.SortUseScope).
                    // The local functions themselves may reference __MDispatch before its declaration.
                    U.Dispatch.EmitUseMachinery(mDecls,
                        methodF3 && bound.F3HandlerBasePc is int cb ? bound.Paragraphs.Count - cb : 0,
                        hasIoChecked: methodIoChecked, hasF3Perform: methodF3, new DispatchEmitter.LocalUse(b, mdispatch, PlaceStatement));
                var dispatchBody = methodF3
                    ? U.Dispatch.EmitDispatchMethod(bound, w, b, m.Binding!.DeclStartPc, m.Binding!.EndPc, inMethod: true,
                        m.Binding!.HandlerStartPc, m.Binding!.HandlerStartPc + m.Binding!.HandlerCount - 1, mdispatch)
                    : U.Dispatch.EmitDispatchMethod(bound, w, b, m.Binding!.DeclStartPc, m.Binding!.EndPc, inMethod: true, dispatchFunction: mdispatch);
                // int __MDispatch(int __startPc, int __exitPc, bool __direct = false): the default serves the text that still calls it (the report writer's selectors)
                PlaceStatement(b.LocalFunctionDecl(mdispatch,
                    [
                        b.Stamp(new ParameterDecl("__startPc", Int, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__exitPc", Int, Nullability.Oblivious, null)),
                        b.Stamp(new ParameterDecl(DispatchState.DirectParam, Bool, Nullability.Oblivious, b.Constant(Bool, false))),
                    ], dispatchBody));
                if (dispatcher.Close() is { Recording.IsEmpty: false } after) activation.Add(after);
                dispatch.BeforeReportingSelectors.Clear();   // the selectors are this method's locals — no other unit's statement may name them
                // The ACTIVATION boundary's checking scope (the INVOKE twin of ProgramTable.CallProgram):
                // the method's statements are its own source text (§2023:7.3.25.4 GR6), so they start from all-off whatever
                // guard the INVOKE ran under, and the activator's flags come back on return. Taken HERE, after
                // __CobolInvoke's §2023:14.9.23.4 GR7c check has read the activator's EC-OO-UNIVERSAL half.
                var baseline = b.NewLocal("__ckM", RuntimeRefs.Types.CheckingFlags);
                activation.Add(b.Commented(b.LocalDecl(baseline, b.Call(RuntimeRefs.ExceptionState.PushAllCheckingOff, null)), "the method's checking baseline (§2023:7.3.25.4 GR6)"));
                EmitStmt Restore() => b.Do(b.Call(RuntimeRefs.ExceptionState.RestoreChecking, null, b.Load(b.LocalAt(baseline))));
                if (nfInstall)
                {
                    // the selector over this method's declaratives: the EC funnel's selection over the raised name and no file, or none
                    EmitExpr selector = b.Load(b.FieldAt(null, RuntimeRefs.NonfatalSelectorFn.None));
                    if (U.Ec.UnitHasDispatchFunnel)
                    {
                        var ecName = b.Stamp(new ParameterDecl("__ec", Str, Nullability.Oblivious, null));
                        var select = U.Ec.EcDispatchNode(b, Ctx.RequiredTree("OoEmitter: a method's nonfatal selector").Self, b.Load(b.ParamAt(0, "__ec", Str)), b.Constant(Str, ""));
                        selector = b.New(RuntimeRefs.NonfatalSelectorFn.New,
                            b.Lambda(null, [ecName], b.Block(b.Return(select)), new GenericInstance(RuntimeRefs.Types.Func_2, [Str, Int]), isStatic: false));
                    }
                    activation.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ModuleStack.InstallSelector, Stack(),
                            b.Convert(selector, RuntimeRefs.ModuleStack.InstallSelector.ParameterTypes[0], ConversionKind.Reference))),
                        "this method's USE selection for a runtime-site nonfatal raise (§2023:14.9.49.4 GR4 a))"));
                }
                // No frame-stack floor here: the method's ModuleStack push is the boundary the exception-checking
                // PERFORM's WHEN frames stop at, for EVERY method (ExceptionEngine.RunTopFrame).
                // the activation runs the method's statements through its local function __MDispatch, as a direct call (its __direct argument true)
                EmitStmt Run() => b.Do(b.CallLocal(mdispatch, b.Constant(Int, m.Binding!.EntryPc), b.Constant(Int, m.Binding!.EndPc), b.Constant(Bool, true)));
                const string returnsHere = "GOBACK / falling off the last paragraph returns HERE (§2023:14.9.18.4 GR4; deep-dive D8)";
                if (copyOut.Count == 0)
                    activation.Add(b.Commented(b.Try(b.Block(Run()), [b.Catch(RuntimeRefs.Types.MethodReturn, null, null, b.Block())], b.Block(Restore())), returnsHere,
                        CommentPlacement.OwnLine));
                else
                {
                    // ⛔ THE ACTIVATION ENDS TWO WAYS THAT OWE THE COPY-OUT (the CALL twin is
                    // ProgramEmitter's): it returns, or a USE procedure that did not complete normally terminated the
                    // format 1 SORT whose range invoked it (§2023:14.9.40.4 GR17), whose signal unwinds it to the statement's
                    // landing — after which the invoker resumes, and the method's stores through a copied BY REFERENCE
                    // formal must reach it (§2023:14.2.3 GR8). A condition that terminates the run unit owes nothing.
                    var ended = b.NewLocal("__ended", Bool);
                    EmitStmt Ended() => b.Do(b.Store(b.LocalAt(ended), b.Constant(Bool, true)));
                    activation.Add(b.Commented(b.LocalDecl(ended, b.Constant(Bool, false)), "returned, or ended with a terminated SORT's range (§2023:14.9.40.4 GR17)"));
                    var stored = w.OpenStatements();
                    foreach (var line in copyOut) w.Line(line);
                    activation.Add(b.Commented(b.Try(b.Block(Run(), Ended()),
                        [
                            b.Catch(RuntimeRefs.Types.MethodReturn, null, null, b.Block(Ended())),
                            // the filter declines (never runs): the signal goes on
                            b.Catch(RuntimeRefs.Types.SortTerminationSignal, null,
                                b.Call(RuntimeRefs.SortTerminationSignal.EndsActivation, null, b.AddressOf(b.LocalAt(ended))), b.Block(b.Rethrow())),
                        ],
                        b.Block(Restore(), b.If(b.Load(b.LocalAt(ended)), b.Block(stored.Close())))), returnsHere, CommentPlacement.OwnLine));
                    copyOut.Clear();   // stored back above, whichever way the activation ended
                }
            }
            // The method's own OPTIONS govern its WHOLE body, not only its LOCAL-STORAGE initializers (ISO §2023:11.9.4 GR1: the
            // clauses of a method's OPTIONS paragraph apply to that source element): the renderers read the
            // arithmetic mode and the intermediate rounding from the emitter's scoped override while the dispatch above
            // renders the statements. An emission error abandons the whole compile, so no finally is owed.
            methodOptions?.Dispose();
            // A method with no statements to run has no dispatch, so its copy-out is the plain store-back here.
            // RETURNING (§2023:14.9.23.4 GR8) — a Tier-B REDEFINES canonical returns its string backing, as above.
            if (copyOut.Count > 0 || m.Binding!.Returning is not null)
            {
                var delivery = w.OpenStatements();
                foreach (var line in copyOut) w.Line(line);
                if (m.Binding!.Returning is { } r)
                {
                    string src = MethodBoundaryValue(fields, r, "OO method RETURNING delivery");
                    w.Line($"return {OoReturnConversion(m, r)}{src};   // the invocation result (§2023:14.9.23.4 GR8)");
                }
                activation.Add(delivery.Close());
            }
            // The activation's finally covers every exit — the RETURNING `return` above, a GOBACK's return (direct, or MethodReturn), and an
            // exception propagating to the invoker — or the stack leaks a frame and every later MODULE-NAME reads one element too deep.
            // This activation's cells end BEFORE the activator's are restored (§2023:8.6.4 / §2023:8.6.5): a pointer
            // taken into the method's LOCAL-STORAGE is not a valid address once the method returns.
            var ending = ImmutableArray.CreateBuilder<EmitStmt>();
            for (int i = 0; i < ptrSeeds.Count; i++)
            {
                if (ptrSeeds[i].End is { } end) ending.Add(end);
                ending.Add(b.Do(b.Store(ptrSeeds[i].At(b), b.Load(b.LocalAt(ptrSaved[i])))));
            }
            ending.Add(b.Do(b.Call(RuntimeRefs.ModuleStack.Pop, Stack())));
            body.Add(b.Commented(b.Try(b.Block(activation.ToImmutable()), [], b.Block(ending.ToImmutable())),
                "§2023:15.65.4 — the activation ends with the method, and its frame's facts with it (kb/Work PB6294)", CommentPlacement.OwnLine));
            w.Member(Declared(b, b.Block(body.ToImmutable())));
        }
    }

    /// <summary>The method activation's §2023:14.8.4 external-item check (§2023:14.9.23.4 GR7d): the containing
    /// half's registrations (<c>__DescribeExternals</c>, emitted by <see cref="EmitTypeHalf"/> under the same
    /// <see cref="WantsExternalDescribes"/> test) run by the activation boundary with THIS method's §2023:14.8.4.1 mask. Null
    /// when the half describes nothing — a group with no EC-EXTERNAL TURN, or a half with no external items. The call is a node built with
    /// <paramref name="b"/>; the half (<see cref="EmitContext.UnitType"/>) declares <c>__DescribeExternals</c>.</summary>
    private Call? MethodExternalCheck(EmitBuilder b, OoMethodSymbol m)
    {
        if (!WantsExternalDescribes(Ctx.Data)) return null;
        var half = new ModuleType(Ctx.UnitType
            ?? throw new InvalidOperationException($"OoEmitter: the method '{m.SourceName}' is emitted where no class half is open"));
        var describe = RuntimeRefs.ExternalStore.DescribeAtMethodActivation;
        return b.Call(describe, null,
            b.MethodGroup(new MethodRef(half, "__DescribeExternals", [Int], Void, isStatic: true, genericArity: 0), describe.ParameterTypes[0]),
            b.Constant(Int, m.Checking.ExternalCheckMask));
    }

    /// <summary>The presence parameters of <paramref name="m"/>'s formals (<see cref="OoSignatureNodes.Parameters"/>: the third of each formal's triple, TRUE when the argument was
    /// omitted, §2023:14.9.23.4 GR9), which a guarded reference to an omitted formal reads (<see cref="PlaceTree.DeclarePresence"/>).</summary>
    private static IEnumerable<(int Index, string Name)> PresenceParameters(OoMethodSymbol m) => m.Binding!.Formals.Select((f, i) => (3 * i + 2, f.OmittedFlag));

    /// <summary>⛔ THE C# RETURN TYPE OF A METHOD — <see cref="OoCrossingType"/> of its RETURNING item,
    /// except for the rule-5 pairs C# cannot override covariantly. §2023:9.3.8.2.3 GR5 admits in interface-1 a returning item
    /// that conforms to interface-2's (any object reference where that item is universal, a subclass's reference where it names
    /// a class), and an OVERRIDE is such an interface-1 (§2023:11.7.3 SR9): a method whose RETURNING item crosses as a C#
    /// INTERFACE (an interface-name, or a class carried by multiple inheritance, <see cref="ObjectRefDescriptor.IsClrInterface"/>)
    /// overriding a method whose C# return type is a CLASS has no C# spelling of its own — C# covariant returns need an implicit
    /// reference conversion to the overridden type, and an interface type has none to a class (CS0508). So that override keeps
    /// the overridden method's C# return type and converts at the <c>return</c> (<see cref="OoReturnConversion"/>); the question
    /// is asked of the overridden method's PROJECTED type, so a chain of such overrides stays on one type. A method of the
    /// standard class BASE is the runtime's virtual member, typed the universal class (<c>WiseOwl.Cobol.Runtime.BASE</c>: New and
    /// FactoryObject return <c>CobolObject?</c>), whatever §2023:16.2 writes as its ACTIVE-CLASS returning item. The covariant
    /// adapters (IMPLEMENTS) take the same conversion.</summary>
    private static string OoReturnClrType(OoMethodSymbol m) => OoReturnProjection(m).ClrType;

    /// <summary>The projected C# return type of <paramref name="m"/> (<see cref="OoReturnClrType"/>) and whether that type is a
    /// C# interface.</summary>
    private static (string ClrType, bool IsInterface) OoReturnProjection(OoMethodSymbol m)
    {
        if (m.Standard is not StandardMethod.None) return (ObjectRefDescriptor.UniversalClrName + "?", false);
        if (m.Binding!.Returning is not { } ret) return ("void", false);
        bool isInterface = ret.Pic is { ObjectRef: { IsClrInterface: true } };
        if (isInterface && m.OverrideOf is { } baseM && OoReturnProjection(baseM) is { ClrType: not "void", IsInterface: false } kept)
            return kept;   // the overridden method's spelling, nullability included ("CobolObject?")
        return (OoCrossingType(ret), isInterface);
    }

    /// <summary>The C# conversion to the method's projected return type (<see cref="OoReturnClrType"/>) for a value of
    /// the RETURNING item's own crossing type — the explicit cast exactly when the two differ (an interface-typed
    /// value returned as the universal type, which is total for every emitted COBOL object), else nothing.</summary>
    private static string OoReturnConversion(OoMethodSymbol m, DataItem ret) =>
        OoReturnClrType(m) is var projected && projected != OoCrossingType(ret) ? $"({projected})" : "";

    /// <summary>The trailing parameter that carries the INVOKE receiver's length to an ANY LENGTH RETURNING item
    /// (<see cref="OoSignatureNodes"/>; ISO §2023:13.18.2.4 GR1b).</summary>
    internal const string RetLenParam = "__retLen";

    /// <summary>True when the method's RETURNING item is described with ANY LENGTH — the one test that adds
    /// <see cref="RetLenParam"/> to the signature, the typed INVOKE, the covariant adapter and the seed.</summary>
    internal static bool OoReturnsAnyLength(OoMethodSymbol m) => m.Binding!.Returning is { IsAnyLength: true };

    /// <summary>⛔ THE METHOD ABI'S ARGUMENT PAIR — one formal crosses as its typed <c>ref</c> value AND its
    /// omitted-presence flag (OO_DESIGN D6). ISO §2023:14.9.23.4 GR9: "If an OMITTED phrase is
    /// specified or a trailing argument is omitted, the omitted-argument condition for that parameter shall be
    /// true in the invoked method" — a C# <c>ref T</c> has no omitted state, so the pair IS the state. Every
    /// caller renders its pair here (the typed INVOKE, the covariant adapter, the universal switch), so the
    /// signature <see cref="OoSignatureNodes"/> builds and the argument lists cannot drift apart.</summary>
    private static string OoArgPair(string carrier, string area, string omitted) => $"{carrier}, {area}, {omitted}";

    /// <summary>Emit a PARAMETERIZED definition's skeleton (ISO §2023:9.3.12, §2023:9.3.13; DESIGN-external-repository §7.2): a
    /// <c>public static class</c> that carries the definition's <c>[CobolUnit]</c> and, with <c>--repository-update on</c>
    /// (<paramref name="publishesSignatures"/>, <see cref="BoundCompilation.PublishesSignatures"/>), its <c>[CobolSkeleton]</c> and its <c>[CobolDefinition]</c>.
    /// The definition itself emits nothing else — its expansions are the classes. A declaration of the module, as nodes (kb/Work PB6980): a type with no member,
    /// its records the repository attributes <see cref="RepositoryAttributeNodes"/> lowers.</summary>
    public static TypeDecl EmitSkeletonUnit(PublishedSkeleton skeleton, bool publishesSignatures)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var attributes = ImmutableArray.CreateBuilder<AttributeUse>();
        attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.SkeletonUnitAttribute(skeleton, publishesSignatures)));
        if (publishesSignatures)
        {
            attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.SkeletonAttribute(skeleton.Skeleton)));
            attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.DefinitionAttribute(skeleton.Skeleton.Definition)));
        }
        return b.Stamp(new TypeDecl(skeleton.ClrName, TypeDeclKind.StaticClass, Visibility.Public, [], [], attributes.ToImmutable()));
    }

    /// <summary>Emit one INTERFACE-ID as an interface declaration (§2023:11.6; D-I1): members are the prototypes' signatures
    /// (the SAME builder class methods use, <see cref="OoSignatureNodes"/>); the prototypes' numeric profiles and group struct types are interface STATICS (C# 8+) so
    /// cross-unit CONTENT conversions can qualify them. Its repository record (ISO §2023:8.13; DESIGN-external-repository §6.2) is its attributes: its <c>[CobolUnit]</c> always,
    /// and with <c>--repository-update on</c> its facts, tables and properties here and each prototype's on its method.</summary>
    public TypeDecl EmitInterfaceUnit(OoInterfaceSymbol iface, CodeWriter w)
    {
        var data = ifaceData[iface];
        // Interface units emit no statements, so the per-unit resolver is never consulted — and none can
        // exist: interfaces emit FIRST, before any program/class unit begins.
        program.BeginUnit(w, data, null!, container: null, ElementEmissionScope.None, selfType: iface.ClrName);
        var b = Ctx.Tree!.Builder;
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var record = ifaceRecords.GetValueOrDefault(iface);
        var attributes = ImmutableArray.CreateBuilder<AttributeUse>();
        attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.UnitAttribute(expansions.KindOf(iface.ClrName, RepositoryUnitKind.Interface), iface.Name, iface.ExternalizedName, record)));
        if (record is not null)
            attributes.AddRange(RepositoryAttributes.TableAttributes(record).Concat(RepositoryAttributes.PropertyAttributes(record.Class!, factory: false))
                .Select(a => RepositoryAttributeNodes.Node(b, a)));
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        var run = w.OpenMembers();
        new DataEmitter(Ctx).Emit();   // profiles + struct types only (LINKAGE roots are suppressed)
        members.AddRange(run.Close());
        MethodDecl Prototype(OoMethodSymbol proto, MethodRecord? methodRecord, bool hides) => OoSignatureNodes.Abstract(b, proto, proto, methodRecord, hides);
        for (int i = 0; i < iface.Prototypes.Count; i++)
            members.Add(Prototype(iface.Prototypes[i], record?.Class!.Methods[i], hides: false));   // METHOD-ID (prototype, §2023:10.6.2 SR4f)
        // §2023:11.6.3 SR5: a name inherited from SEVERAL interfaces is ONE method of this interface (the prototype the
        // others conform to). C# sees two base-interface members and every call through this interface is ambiguous
        // (CS0121), so the presented prototype is declared here, hiding both; a class's one public method still
        // implements all three. The presented prototype is the inherited interface's method, which that interface's record states: it carries
        // no [CobolMethod] here (§2023:6.2 "Anchoring": a reader skips a CLR method without one).
        foreach (var presented in iface.PresentedInherited)
            members.Add(Prototype(presented, methodRecord: null, hides: true));
        return b.Stamp(new TypeDecl(iface.ClrName, TypeDeclKind.Interface, Visibility.Public, [.. iface.Inherits.Select(i => (EmitType)new ModuleType(i.ClrName))],
            members.ToImmutable(), attributes.ToImmutable()));
    }

    /// <summary>True when an OO boundary item crosses as the §2023:8.5.1.12 VARIABLE-LENGTH carrier — the THIRD
    /// crossing form, the exact twin of <see cref="ActivationCrossing.Of(Place)"/>'s variable-length arm at the CALL
    /// boundary. §2023:14.9.23.3 contains no prohibition on such an operand and §2023:14.8.2.2 / §2023:14.8.3.2 ADMIT it
    /// subject to compatibility, so an INVOKE crossing one is conforming source.</summary>
    internal static bool OoVarGroupCarried(DataItem item) => item.CurrentExtentImageCapable;

    /// <summary>⛔ THE ONE C# CROSSING TYPE of an OO boundary item — the dispatch every signature, property
    /// accessor, box lane and marshaling arm reads, so the three forms cannot drift (one function in place of the
    /// two-way ternary <c>ActivationCrossing.StringCarried(x) ? "string" : x.EmitElementType()</c>; adding a form
    /// to a ternary spelled at every site is how the two-arm defect gets made).</summary>
    private static string OoCrossingType(DataItem item) =>
        OoVarGroupCarried(item) ? RuntimeApi.VarGroupType
        : ActivationCrossing.LeafCarried(item) ? "object?[]"   // the strong group's leaf vector
        : ActivationCrossing.StringCarried(item) ? "string"
        : item.EmitElementType();

    /// <summary>True for a method formal described <c>USAGE OBJECT REFERENCE [FACTORY OF] ACTIVE-CLASS</c>.</summary>
    internal static bool OoIsActiveClassFormal(DataItem formal) =>
        formal.Pic is { Category: PicCategory.ObjectReference, ObjectRef: { IsActiveClass: true } };

    /// <summary>⛔ THE C# CROSSING TYPE OF A METHOD FORMAL. An ACTIVE-CLASS
    /// formal names "the same class as the object that was used to invoke the method" (§2023:13.18.60.4 GR22e) — a
    /// property of the ACTIVATION, not of the description (§2023:9.3.8.2.3 GR2d) compares only the phrase and the
    /// FACTORY presence) — so it crosses the method ABI as the universal object type, whatever class the method is
    /// written in: one wire type for the method, for every override of it (a <c>ref</c> parameter admits no
    /// subclass) and for the interface prototype that has no class at all. The body views the formal as its
    /// containing class through the checked cast of its copy-in (<see cref="EmitMethod"/>); the caller's temporary is
    /// the same universal type, narrowed back into the argument on copy-out. Every other formal crosses as
    /// <see cref="OoCrossingType"/>.</summary>
    private static string OoFormalCrossingType(DataItem formal) =>
        OoIsActiveClassFormal(formal) ? "CobolObject?" : OoCrossingType(formal);


    /// <summary>Emit one bound INVOKE (deep-dive D5/D6 — the binder already resolved the call form and
    /// validated §2023:14.8.2 strict conformance; this renders the type-preserving marshaling).</summary>
    public void EmitInvoke(BoundInvoke inv)
    {
        switch (inv.Form)
        {
            case InvokeForm.New:
            case InvokeForm.NewSelf:
            case InvokeForm.NewSuper:
            case InvokeForm.NewSuperOf:
                EmitNew(inv);
                return;
            case InvokeForm.Instance:
            case InvokeForm.Self:
            case InvokeForm.Super:
            case InvokeForm.SuperOf:
            case InvokeForm.Factory:
                EmitInstanceInvoke(inv);
                return;
            default:
                throw new InvalidOperationException($"OoEmitter: the binder produced an INVOKE of no call form ('{inv.Form}')");
        }
    }

    /// <summary>Every invocation of the standard class BASE's New (ISO §2023:16.2.1) — through a class-name (§2023:14.9.23.3
    /// SR3), a FACTORY OF reference (§2023:14.9.23.3 SR4 a/c) or SELF/SUPER in a factory method (§2023:14.9.23.3 SR4 f/h) —
    /// reaches the ONE body <c>__FACTORY_BASE.__New</c> on the factory object the form names, so
    /// §2023:16.2.1.2 GR1 (creation of the factory's RUNTIME class through its covariant <c>__Create</c>) and GR2 (NULL +
    /// EC-OO-RESOURCE when the object cannot be created) hold identically for all of them. The receiving item is
    /// set to NULL before the call because GR2 says "the returned object reference is set to NULL" and
    /// EC-OO-RESOURCE, when checking for it is enabled, is raised from inside New — before any value could be
    /// delivered. The result is narrowed to the receiving item's type: the binder's §2023:14.8.3.3 check proved it
    /// conforms, and New's declared result is <c>BASE</c>.</summary>
    private void EmitNew(BoundInvoke inv)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        var w = Ctx.Writer;
        var ret = inv.Returning!;
        var self = tree.Self;
        var newMethod = RuntimeRefs.__FACTORY_BASE.__New;
        EmitExpr call;
        if (inv.Form is InvokeForm.NewSelf)
            call = b.Call(newMethod, b.Load(b.ThisAt(self)));   // SELF in a factory method: the RUNTIME factory, virtually (§2023:14.9.23.3 SR4f) — an override runs
        else if (inv.Form is InvokeForm.NewSuper)
            // SUPER: New as GR3 selects it on the runtime class, through the SUPER entry (§2023:8.4.3.8.4 GR3; SR4 h), reached
            // non-virtually there — never the caller's override
            call = SuperCall(b, self, inv.Method, newMethod, entry: true);
        else if (inv.Form is InvokeForm.NewSuperOf)
            call = SuperCall(b, self, inv.Method, newMethod, entry: false);   // object-class-name-1 OF SUPER: GR4's New, non-virtually
        else if (inv.Receiver is { } recv)
        {
            // A FACTORY OF reference: GR5's null-receiver test comes first, and "execution of the INVOKE statement
            // is terminated" there, so the receiving item is untouched when it raises.
            var read = tree.Places.Read(recv);
            var factory = b.NewLocal($"__nf{Ctx.Names.NextStoreTmp()}", read.Type);
            w.Node(b.Commented(b.LocalDecl(factory, RequireNonNull(b, read, read.Type)), "§2023:14.9.23.4 GR5"));
            // a reference typed by an interface (a carried class's factory interface, which declares BASE's New among its methods: EmitClassInterfaces) calls the
            // interface's member; any other is a factory class, which derives from the runtime's factory base
            var calledOn = recv.Item.Pic?.ObjectRef is { IsClrInterface: true } ? newMethod with { DeclaringType = ObjectTypeOf(recv) } : newMethod;
            call = b.Call(calledOn, b.Load(b.LocalAt(factory)));
        }
        else
            call = b.Call(newMethod, b.Call(FactoryInstanceGetter(new ModuleType(FactoryClassOf(inv.ClassClrName))), null));
        w.Node(b.Commented(tree.Places.Write(ret, b.Constant(new NullableType(ObjectTypeOf(ret)), null)), "§2023:16.2.1.2 GR2 — NULL unless New creates the object"));
        w.Node(b.Commented(tree.Places.Write(ret, AsObjectOf(b, call, ret)), "INVOKE … \"New\" (ISO §2023:16.2.1.2)"));
        U.Call.EmitActivationReturned(inv);   // a NEW OVERRIDE is a user method: it returns like any other
    }

    /// <summary>⛔ A SUPER call as a node (§2023:8.4.3.8.4 GR3/GR4), of the method <paramref name="method"/> the selected definition <paramref name="selected"/> overrides or is, made in
    /// the type being rendered, <paramref name="self"/>: through the virtual SUPER ENTRY of the class whose definitions the type renders when <paramref name="entry"/> (an
    /// unqualified SUPER) and the class has one; else a non-virtual base call when the emitted derivation reaches the selected method below the type, naming the type that
    /// defines it; else the selected method's SUPER TARGET in the type that defines it, reached directly. The node twin of <see cref="SuperEntryCall"/> and
    /// <see cref="SuperCallTarget"/>, which decide the same three ways.</summary>
    private Call SuperCall(EmitBuilder b, ModuleType self, OoMethodSymbol? selected, MethodRef method, bool entry, params ImmutableArray<EmitExpr> args)
    {
        MethodRef Named(EmitType type, string name) => method with { DeclaringType = type, Name = name, Role = MethodRole.Ordinary };
        if (entry && selected is not null && _frame is { } f && f.Rendered.SuperEntries.Contains((selected.RosterKey, selected.IsFactory)))
            return b.Call(Named(self, NamingConvention.SuperEntryName(f.Rendered, selected.ClrName)), b.Load(b.ThisAt(self)), args);
        if (selected is null || _frame is not { } frame || frame.Stack.SuperCallReaches(frame.Position, selected))
        {
            // the base call names the method of the type that defines what it reaches: the selected definition's, or the declaring runtime type's
            var declaring = selected is null || _frame is not { } at ? method.DeclaringType
                : at.Stack.DefinitionSite(selected.Owner) is var (definer, position) ? new ModuleType(DerivationTypeName(definer, position, selected.IsFactory)) : method.DeclaringType;
            return b.BaseCall(self, method with { DeclaringType = declaring }, args);
        }
        var (host, hostPosition) = frame.Stack.DefinitionSite(selected.Owner);
        if (host.Origin is OoSymbolOrigin.Source && !host.SuperTargets.Contains((hostPosition, selected)))
            throw new InvalidOperationException($"OoEmitter: SUPER selects '{selected.Owner.Name}'.'{selected.Name}', which no base call "
                + $"of '{frame.Stack.Name}' reaches and no SUPER target renders (OoClassTable.ResolveSuperCalls)");
        var hostType = new ModuleType(DerivationTypeName(host, hostPosition, selected.IsFactory));
        return b.Call(Named(hostType, NamingConvention.SuperTargetName(selected.Owner, selected.ClrName)),
            b.Convert(b.Load(b.ThisAt(self)), hostType, ConversionKind.Reference, isImplicit: false), args);
    }

    /// <summary>Whether the class or factory type <paramref name="clrName"/> lives in another assembly: a class or interface IMPORTED
    /// from the external repository, or an EXPANSION placed in one (imported, or written to an assembly of its own; DESIGN-external-repository
    /// §2023:10.5), which this module names through a <c>using</c> alias of its local name. The owner's internal profile fields are that
    /// assembly's own, named by ITS binder's uids, so they are never spelled through the owner.</summary>
    private bool OwnerIsInAnotherAssembly(string? clrName) =>
        clrName is not null && (imported.Declares(clrName) || expansions.LivesElsewhere(clrName));

    /// <summary>The instance-call marshaling (D6; §2023:14.9.23.4 GR6/GR7a/GR8): every formal crosses as its argument's
    /// CARRIER, its AREA and its omitted flag (<see cref="OoArgPair"/>). ⛔ A BY REFERENCE identifier argument's carrier
    /// is a VIEW over the argument itself (ISO §2023:14.2.3 GR8 — "the activated runtime element operates as if the formal
    /// parameter occupies the same storage area as the argument"): each access reads the argument in the
    /// formal's crossing form (the arm chain below) and each store reaches it back (<see cref="InvokeArgumentStore"/>),
    /// so there is no copy-out, and its area is the cell it lives in (an area formal is laid over it). Subscripts
    /// evaluate once at the beginning (GR7a — the binder's <c>BoundIdentify</c> froze them). Every other argument is a
    /// detached cell: BY CONTENT crossings CONVERT into the formal's description per §2023:14.8.2.3.3 (COMPUTE/MOVE/SET),
    /// composing the formal's value/image through the OWNER class's internal profiles (<c>{OWNER}._P_n</c>). The
    /// RETURNING delivery follows the call — identifier-4's store is the FINAL effect (GR8).</summary>
    private void EmitInstanceInvoke(BoundInvoke inv)
    {
        var w = Ctx.Writer;
        int id = Ctx.Names.NextOoInvoke();
        var argExprs = new List<string>();

        var args = inv.Args ?? [];
        for (int i = 0; i < args.Count; i++)
        {
            var a = args[i];
            bool stringCarried = ActivationCrossing.StringCarried(a.Formal);
            // The owner's internal profile field when the owner is a class of this module; for a class IMPORTED from another assembly
            // (whose profile fields are its own internals, named by ITS binder's uids) the same profile, spelled out.
            string qualProfile = a.Formal.Pic is not { Category: PicCategory.Numeric } ? ""
                : OwnerIsInAnotherAssembly(inv.OwnerClrName) ? EmitHole.Text(NumProfileTree.Of(a.Formal.Pic, Ctx.SignEncoding))
                : $"{inv.OwnerClrName}.{a.Formal.ProfileName}";

            string crossing = OoFormalCrossingType(a.Formal);
            // ⛔ THE OMITTED ARGUMENT — spelled, or trailing-omitted: its carrier is a placeholder cell of
            // the formal's crossing type, never read by the callee, paired with TRUE (§2023:14.9.23.4 GR9).
            if (a.Omitted)
            {
                argExprs.Add(OoArgPair($"ManagedPointer<{crossing}>.Cell(default!)", "null", "true"));
                continue;
            }
            // ⛔ A FORWARDED FORMAL (§2023:8.8.4.8.4 GR1c): an argument that is itself a whole formal parameter of this
            // source element carries its presence on, and — because §2023:14.9.23.4 GR10 / §2023:14.9.4.4 GR12 exempt a
            // reference "as an argument" — it is read only when it is present (a view reads lazily; a detached cell's
            // value is taken under the presence test). The recognition is the ONE ElementEmissionScope.WholeFormalProbe the
            // CALL arm uses.
            string? fwdTest = a.Source is { } fsrc && Ctx.Element.WholeFormalProbe(fsrc) is { } fprobe
                ? CallEmitter.OmittedTest(fprobe) : null;
            // The arm chain states the argument's VALUE in the formal's crossing form, once; the declared type each arm
            // names is that crossing form (the C# signature takes exactly it).
            string? argValue = null;
            void Decl(string type, string value) => argValue = value;
            // BY CONTENT boolean-expression-1 / boolean literal-2 (§2023:14.9.23.2) — its OWN value
            // channel (D-B1: a '0'/'1' bit string), so it is rendered by the BOOLEAN renderer and stored by the
            // MOVE's receiving store, never through NumStore. FIRST in the chain because a boolean and an alphanumeric
            // formal are both string-CARRIED, and the string arm below reads a Source or a literal this
            // argument does not have.
            if (a.ContentBool is { } cb)
            {
                // §2023:8.8.2 GR10 — the value's length is the largest boolean ITEM referenced (literals only carry
                // no item width, so the receiver's store fits them). The same width §2023:14.9.8.4 GR3 states for a
                // boolean COMPUTE, carried at run time by the ONE renderer EmitComputeBoolean uses.
                Decl("string", U.Call.BooleanArgumentRecord(cb, a.Formal));
            }
            // A figurative-constant / ALL-literal literal-2: §2023:14.2.3 GR9's MOVE into the method
            // formal's allocated record, filled to that record's character positions (§2023:8.3.3.6.4 GR2) by the ONE
            // argument fill the CALL and function lanes use. A group formal is the case that makes it load-bearing:
            // the image arm below would space-pad one occurrence.
            // An ELEMENTARY non-numeric formal's record is the MOVE's, so an edited formal's
            // insertion positions keep their own characters (`SPACE` into PIC XX/XX is "  /  ", §2023:14.9.25.4 GR6).
            else if (a.ContentFill is { } fill)
                Decl("string", CallEmitter.IsMovedFormal(a.Formal) ? U.Records.RecordValue(fill, a.Formal)
                    : CallEmitter.FigurativeArgumentImage(fill, a.Formal, Ctx.Data));
            else if (OoVarGroupCarried(a.Formal))
            {
                // §2023:14.8.2.2's variable-length sentence at the INVOKE boundary: the carrier is
                // the group's §2023:8.5.1.12 components, not a width-fitted image — there is no width to fit, and
                // the receiving side's own FromVarImage re-fits both halves. Bind has already run the
                // compatibility relation (OoBinder → ArgumentConformance.ParameterViolation), so the pairing is sound here.
                // ⛔ A FIXED-length group argument is admitted too (§2023:8.5.1.12.1 "only one of the operands may be
                // a variable-length group"): its image is a carrier in its OWN shape, reshaped into the
                // formal's by the same two-shape conversion a MOVE uses, element by element where the
                // formal's table holds variable-length elements — both descriptions are in hand here.
                // Two variable-length groups of DIFFERENT shapes: the argument's carrier is rebuilt in
                // the formal's (§2023:8.5.1.12 constrains only where their variable-length items lie).
                Decl(RuntimeApi.VarGroupType, a.Source is { } vgp
                    ? FixedArgumentShapes(vgp, a.Formal) is (var argImageShape, var formalShapeOfFixed)
                        ? RuntimeApi.VarGroupFromImage(CallEmitter.CallStringRead(vgp), Atoms(argImageShape), Atoms(formalShapeOfFixed))
                        : VarGroupShapes(vgp, a.Formal) is (var argShape, var formalShape)
                            ? RuntimeApi.VarGroupReshape(PlaceRenderer.VarGroupBoundaryImage(vgp, "INVOKE argument", byReference: a.WriteBack),
                                Atoms(argShape), Atoms(formalShape))
                            : PlaceRenderer.VarGroupBoundaryImage(vgp, "INVOKE argument", byReference: a.WriteBack)
                    : RuntimeApi.VarGroupEmpty);
            }
            else if (a.Source is { } vsp && VarPlaceShapes(vsp, a.Formal) is (var vsArg, var vsFormal))
                // ⛔ A VARIABLE-length group argument into a FIXED-length group formal (§2023:14.8.2.2):
                // the formal reads the argument's carrier in its own shape, each corresponding table fitted to the
                // formal's occurrence count (§2023:8.5.1.12.3 sentence 3) — BY REFERENCE the argument's STORAGE, whose
                // tables show the occurrences past their capacity as they create them.
                Decl("string", RuntimeApi.VarGroupToImage(PlaceRenderer.VarGroupBoundaryImage(vsp, "INVOKE argument", byReference: a.WriteBack), Atoms(vsArg), Atoms(vsFormal), a.Formal.ImageWidth));
            // ⛔ A BY CONTENT VALUE INTO A FLOATING-POINT FORMAL OF ANOTHER DESCRIPTION. §2023:14.8.2.3.3 2)
            // a) — "the same as for a COMPUTE statement" — and §2023:14.2.3 GR9's "a COMPUTE statement without the ROUNDED
            // phrase" have no floating-point exemption, so a fixed-point or other-usage float sender, a literal-2 or an
            // arithmetic-expression-1 lands through FloatResultant, THE one transfer of an arithmetic value into a float
            // resultant identifier (implied TRUNCATION; the CALL lane's CobolArgAdapt.LandForFormal is the same store).
            // FIRST in the chain, before the image-carried arms, because an image-carried float formal takes the landed
            // value in its STORAGE image. A same-usage float identifier keeps the verbatim read below (§2023:14.9.25.4 GR6c).
            else if (IsFloatLanding(a))
            {
                var fpF = a.Formal.Pic!;
                NumX fv = a.Source is { } lsrc ? Num.AsNum(new BoundFieldOperand(lsrc), ReceiverContext.None)
                    : a.ContentExpr is { } fex ? FormalValue(fex, fpF)
                    : UnscaledLit(a.NumericLiteral!);
                string landed = ecState.SizeTruncationChecking
                    ? RuntimeApi.FloatResultantStoreOrRaise(fv, CobolRounding.Truncation, fpF.IsSingle)
                    : RuntimeApi.FloatResultantStore(fv, CobolRounding.Truncation, fpF.IsSingle);
                string algebraic = $"({fpF.EmitType()})({landed})";
                if (stringCarried) Decl("string", RuntimeApi.NumFormatImageFloat(algebraic, qualProfile, fpF.IsSingle));
                else Decl(fpF.EmitType(), algebraic);
            }
            // ⛔ A NUMERIC VALUE INTO AN IMAGE-CARRIED FIXED-POINT FORMAL: a method formal is a character
            // channel (§2023:14.2.3 GR8), so a numeric-DISPLAY formal is carried as its image — and a literal-2 or an
            // arithmetic-expression-1 has no image, only a VALUE. §2023:14.2.3 GR9 fills the formal's record by "a COMPUTE
            // statement without the ROUNDED phrase", so the value is the SAME store the native arms below render
            // (MethodNumericContent — one rule, two carriers), and the image is that record's storage image.
            else if (stringCarried && a.Source is null && a.StringLiteral is null
                     && a.Formal.Pic is { Category: PicCategory.Numeric, IsFloat: false }
                     && MethodNumericContent(a, qualProfile) is { } imageValue)
                Decl("string", RuntimeApi.NumFormatImage(imageValue, qualProfile));
            // ⛔ A STRONG GROUP WITH NO CHARACTER IMAGE: the argument is of the formal's type (bind
            // proved it), so it crosses as its leaf vector — a fresh vector, so BY CONTENT is a copy and BY REFERENCE
            // is copied back below. FIRST among the group arms: StringCarried is true of every group.
            else if (ActivationCrossing.LeafCarried(a.Formal))
                Decl("object?[]", PlaceRenderer.GroupLeaves(a.Source!));
            else if (a.Formal.IsGroup || (stringCarried && a.Source?.Item.IsGroup == true))
            {
                // The image crossing. BY REFERENCE allows a SMALLER formal (§2023:14.8.2.2 SR1 — a PREFIX of
                // the argument): pass the leading formal-width characters; the write-back below splices the
                // prefix back, preserving the argument's tail. CONTENT pads/truncates per MOVE.
                int fw = a.Formal.IsGroup ? CallEmitter.BoundaryImageWidth(a.Formal) : CallEmitter.ElementaryFormalWindow(a.Formal);
                // …and an ELEMENTARY USAGE BIT / USAGE NATIONAL argument BY CONTENT into a plain GROUP formal is that same
                // unconverted move: its storage image crosses, not its operand text.
                // A LITERAL argument is the same unconverted move: the bound literal - a national one
                // keeps its category, a numeric one is its text - through the same codec, so it crosses as a MOVE of it to the
                // group stores it (docs/CONFORMANCE.md D-B3, D-B4).
                BoundOperand? literal = a.StringLiteral is { } sl ? sl
                    : a.NumericLiteral is { } nl ? new BoundNumericLiteral(nl) : null;
                string read = a.Source is { } gsp
                    ? a.ByContent
                        ? a.Formal.IsPlainGroup && StorageImage.CarrierDiffersFromStorage(gsp)
                            ? StorageImage.GroupMoveSender(new BoundFieldOperand(gsp), Num, "INVOKE argument")
                            : CallEmitter.CallContentRead(gsp)
                        : CallEmitter.CallStringRead(gsp)
                    : literal is not null ? StorageImage.GroupMoveSender(literal, Num, "INVOKE argument")
                    // A numeric FUNCTION's value is the same unconverted move: its digits, through the one codec.
                    : a is { ContentFunctionValue: true, ContentExpr: { } fn }
                        ? StorageImage.GroupMoveSender(new BoundComputedOperand(fn) { FunctionValue = true }, Num, "INVOKE argument")
                    : throw new InvalidOperationException("an INVOKE argument into a group formal is neither an identifier, a literal nor a numeric function");
                // A GROUP argument BY CONTENT into an ELEMENTARY formal is §2023:14.2.3 GR9's MOVE into the formal's record,
                // and a group sender makes it §2023:14.9.25.4 GR4's group move: the receiver's
                // JUSTIFIED still applies and a national or bit formal decodes the group's bytes — the CALL lane's one
                // record value (MovedRecordBuilder.RecordValue), not a plain width fit. A literal into such a formal (a bit or
                // national group is "treated as an elementary item") is the elementary MOVE into its record.
                Decl("string", a.ByContent && CallEmitter.IsMovedFormal(a.Formal)
                               && (a.Source is { } gms ? new BoundFieldOperand(gms) : literal) is { } moved
                    ? U.Records.RecordValue(moved, a.Formal)
                    : RuntimeApi.StrStore(read, $"{fw}"));
            }
            else if (stringCarried)
                Decl("string", a.Source is { } sp
                    ? OoStringReadOf(sp, a, qualProfile)
                    : a.StringLiteral is { } slit
                    // An ANY LENGTH formal sees the literal AT ITS OWN length (§2023:13.18.2.4 GR1) — no width-fit.
                    ? a.Formal.IsAnyLength ? CsLiteral(slit.Value)
                        // §2023:14.2.3 GR9's MOVE into a non-numeric formal's record: a JUSTIFIED formal
                        // right-justifies the literal and an edited one edits it (§2023:14.9.25.4 GR6), as the CALL lane does.
                        : CallEmitter.IsMovedFormal(a.Formal)
                            ? U.Records.RecordValue(slit, a.Formal)
                            : RuntimeApi.StrStore(CsLiteral(slit.Value), $"{CallEmitter.ElementaryFormalWindow(a.Formal)}")
                    // A numeric literal into a formal of ANOTHER category (alphanumeric, numeric-edited, national):
                    // §2023:14.8.2.3.3 rule 2d's MOVE, stored by the receiving category's ONE MOVE store — the store the
                    // identifier arm reaches through OoStringReadOf (the sign is not moved into an
                    // alphanumeric receiver, §2023:14.9.25.4 GR6; a numeric-edited receiver edits).
                    : a.ContentExpr is { } cexpr
                    // An arithmetic expression likewise: its VALUE is the numeric sender,
                    // so it crosses through the same receiving-category MOVE store, never as a digit image of its own.
                    ? U.Converter.ConvertSource(new BoundComputedOperand(cexpr), a.Formal)
                    : U.Converter.ConvertSource(new BoundNumericLiteral(a.NumericLiteral!), a.Formal));
            // The PICTURE-less carriers (object reference, data pointer, program pointer) cross VERBATIM: they
            // have no picture, no scale and no character image, so the crossing is a reference/handle copy and
            // never a numeric store. Pointer/ProgramPointer belong to this arm by the §2023:14.8.2.3.2 class-pointer
            // conformance rule — the plain arm below
            // would run Num.AsNum over a ManagedPointer.
            // An ADDRESS-IDENTIFIER argument crosses the same verbatim carrier, its value
            // rendered by the ONE address-operand renderer — a detached pointer value (§2023:14.9.23.3 SR19).
            else if (a.Address is { } ao)
                Decl(a.Formal.EmitElementType(), U.Ptr.AddressOperandText(ao));
            // The predefined NULL (§2023:8.4.3.7 / §2023:8.4.3.10) — BY CONTENT, the FORMAL's own null:
            // its PicInfo.DefaultInitializer, the value INITIALIZE's implicit SET TO NULL stores (ManagedPointer.Null /
            // ProgramPointer.Null / FunctionPointer.Null / null). A bare `null` was right only for an object reference.
            else if (a.PredefinedNull)
                Decl(OoFormalCrossingType(a.Formal), a.Formal.Pic!.DefaultInitializer);
            // SELF (§2023:8.4.3.8) — the object the containing method runs on, the SET F5 rendering.
            else if (a.SelfObject)
                Decl(OoFormalCrossingType(a.Formal), "this");
            else if (a.Formal.Pic is { Category: PicCategory.ObjectReference or PicCategory.Pointer
                                                 or PicCategory.ProgramPointer or PicCategory.FunctionPointer })
                Decl(crossing, CallEmitter.ObjectReferenceAs(a.Source!.Item, crossing, PlaceRenderer.Read(a.Source!)));
            else if (a.Formal.Pic is { IsFloat: true })
                // Same-usage float — a BY REFERENCE pairing (§2023:14.8.2.3.2, bind-enforced), or a BY CONTENT identifier
                // of the formal's own usage (every other BY CONTENT shape took IsFloatLanding above): read the float
                // value directly — never through the
                // scaled-integer path (the review's silent-truncation finding) — and on the item's OWN carrier
                // (NumericRenderer.FloatCarrierRead): a same-usage transfer is §2023:14.9.25.4 GR6c's "without
                // change", which a windowed binary32 decoded through binary64 is not.
                Decl(a.Formal.EmitElementType(), NumericRenderer.FloatCarrierRead(a.Source!, SendingRef.SameUsageMove));
            // BY CONTENT arithmetic-expression-1 (§2023:14.9.23.2) — §2023:14.8.2.3.3 2) a): "the
            // conformance rules are the same as for a COMPUTE statement with the argument as the sending operand",
            // and §2023:14.2.3 GR9 fills the formal's record by "a COMPUTE statement without the ROUNDED phrase" — i.e.
            // rescale + truncate into the formal's
            // description through the OWNER's internal profile, exactly as the identifier CONTENT arm below
            // does. The binder proved the formal is fixed-point category numeric, so this is the one shape.
            // …through the ONE store (NumericRenderer.StoreExpr): an SDIDI intermediate (a
            // STANDARD-DECIMAL expression, a native integer power) takes the CobolDec overload; spelling
            // the native store only would be a Roslyn CS1503 on `INVOKE … BY CONTENT A ** 2`.
            else if (a.ContentExpr is not null && MethodNumericContent(a, qualProfile) is { } exprValue)
                Decl(a.Formal.EmitElementType(), $"({a.Formal.EmitElementType()}){exprValue}");
            else if (a.ByContent && a.Source is { } cp
                     && Num.AsNum(new BoundFieldOperand(cp), ReceiverContext.None) is var cx
                     && (cp.Item.Pic?.Digits != a.Formal.Pic!.Digits || cp.Item.Pic?.Scale != a.Formal.Pic.Scale
                         // …and the SIGN rule, which the digit/scale pair does not imply. §2023:14.9.25.4 GR6d.2.b:
                         // "When an unsigned numeric item is the receiving item, the ABSOLUTE VALUE of the
                         // sending value is used, and no operational sign is generated for the receiving
                         // item." A signed argument whose description otherwise matches an UNSIGNED formal
                         // would fall to the plain arm below, which copies the native value verbatim —
                         // the carrier is `long` for every fixed-point usage, so −7 would arrive as −7. The reverse
                         // (unsigned → signed) needs no conversion: GR6d2a makes the sign positive and the
                         // value is unchanged, so testing `!=` here would convert a provable identity.
                         || (cp.Item.Pic is { Signed: true } && !a.Formal.Pic!.Signed)))
                // CONTENT numeric conversion (COMPUTE rules, §2023:14.8.2.3.3 2a): rescale + truncate into the
                // formal's description through the OWNER's internal profile.
                Decl(a.Formal.EmitElementType(), $"({a.Formal.EmitElementType()}){NumericRenderer.StoreExpr(cx, a.Formal.Pic!.Scale, qualProfile, raiseOnSizeError: ecState.SizeTruncationChecking)}");
            else if (a.Source is { } np)
                Decl(a.Formal.EmitElementType(), $"({a.Formal.EmitElementType()})({Num.AsNum(new BoundFieldOperand(np), ReceiverContext.None).Expr})");
            else
            {
                // A numeric LITERAL argument: its exact value as the (unscaled, scale) pair, stored through the
                // formal's own profile (§2023:14.8.2.3.3 rule 2a's COMPUTE regime, as the CONTENT arms above).
                // ⛔ THE THIRD ARM OF THE SAME LITERAL-RENDERING DISPATCH as the CALL lane's two:
                // UnscaledLit does not hand back a binary64 `Real` NumX for a canonical floating-point form, which
                // for `INVOKE … USING BY CONTENT 1.5E+3` would emit a C# `double` into an Int128-typed store and the
                // generated code would not compile — a raw Roslyn CS1503 on conforming source. It decomposes
                // BOTH notations to the exact scaled integer of ISO §2023:8.3.3.3.3 GR5 / §2023:8.3.3.3.2 rule 4.
                // (Evaluated ONCE: UnscaledLit is called once for its two halves.)
                // ⛔ THROUGH THE SAME StoreExpr AS THE TWO IDENTIFIER/EXPRESSION ARMS: it is not
                // the bare RuntimeApi.NumStore, which would miss HERE the unsigned-wide lane (StoreU) and the raising kernel the
                // other two arms select — the third arm of one rule.
                Decl(a.Formal.EmitElementType(), $"({a.Formal.EmitElementType()}){MethodNumericContent(a, qualProfile)}");
            }
            if (a.WriteBack && a.Source is { } src)
            {
                string store = InvokeArgumentStore(a, src, "__v", "__r", out bool overStorage);
                argExprs.Add(OoArgPair(overStorage
                        ? $"ManagedPointer<{crossing}>.{nameof(ManagedPointer<string>.OverStorage)}(() => {argValue}, (__v, __r) => {{ {store} }})"
                        : $"ManagedPointer<{crossing}>.OverField(() => {argValue}, __v => {{ {store} }})",
                    U.Call.ArgumentArea(src), fwdTest ?? "false"));
                continue;
            }
            string tmp = $"__iv{id}_{i}";
            w.Line($"{crossing} {tmp} = {(fwdTest is null ? argValue : $"{fwdTest} ? default! : {argValue}")};");
            argExprs.Add(OoArgPair($"ManagedPointer<{crossing}>.Cell({tmp})", "null", fwdTest ?? "false"));
        }

        // The trailing __retLen of an ANY LENGTH RETURNING item (OoSignatureNodes; §2023:13.18.2.4 GR1b): the length of the
        // item the result is delivered to — and, when the statement has no RETURNING phrase, GR1 is silent, so the
        // declared PICTURE length (docs/CONFORMANCE.md; the program ABI's CobolArgAdapt.ReturningSeed agrees).
        if (inv.ReturningSource is { IsAnyLength: true, Pic: { } anyRetPic })
            argExprs.Add(inv.Returning is { } anyRecv ? ReceiverLength(anyRecv) : $"{Math.Max(1, anyRetPic.Length)}");

        var (superTarget, method) = inv.Form switch
        {
            InvokeForm.Super => SuperEntryCall(inv.Method, inv.MethodClrName!),
            InvokeForm.SuperOf => SuperCallTarget(inv.Method, inv.MethodClrName!),
            _ => ("", inv.MethodClrName!),
        };
        string target = inv.Form switch
        {
            InvokeForm.Self => "this",
            InvokeForm.Super or InvokeForm.SuperOf => superTarget,
            // The factory singleton is never null — no GR5 guard (brief D11); virtual dispatch through the
            // factory hierarchy realizes §2023:9.3.6 factory resolution.
            InvokeForm.Factory => $"{FactoryClassOf(inv.ClassClrName)}.{NamingConvention.FactoryInstanceField}",
            _ => RuntimeApi.ObjRequireNonNull(PlaceRenderer.Read(inv.Receiver!)),
        };
        string call = $"{target}.{method}(" + string.Join(", ", argExprs) + ")";

        if (inv.ReturningSource is { } rs && inv.Returning is { } recv)
        {
            // GR8 — capture the result AT RETURN and store into identifier-4 LAST (the final effect of the INVOKE;
            // every BY REFERENCE argument already holds the method's stores — its carrier was a view over it).
            string tmp = $"__ivr{id}";
            bool retString = ActivationCrossing.StringCarried(rs);
            w.Line($"var {tmp} = {call};   // INVOKE (§2023:14.9.23.4; null receiver → EC-OO-NULL, GR5)");
            // ⛔ A RETURNING pair with ONE variable-length side (§2023:14.8.3.2 "If either the sending or the receiving
            // operand is a variable length group, the sending operand and the receiving operand shall be
            // compatible, as described in 8.5.1.12"): delivered through the pair's correspondence
            // — a dynamic table's occurrences fitted to the fixed table (§2023:14.6.9.2), a fixed table crossing at its
            // occurrence count (§2023:8.5.1.12.3 sentence 3). The same two legs the program ABI's StoreReturn takes. A cell or
            // redefinition VIEW of a fixed group is that group's storage (a receiver also passed BY REFERENCE somewhere is
            // claimed onto a cell — the FixedArgumentShapes twin); a reference-modified receiver
            // denotes no item.
            if (OoVarGroupCarried(rs) && recv.DescribedItem is { } ri
                && ActivationCrossing.Of(recv) is not CallCrossing.VarGroup && ItemCategory.IsGroupItem(ri)
                && VariableLengthCompatibility.GroupAtoms(rs) is { } rsShape
                && VariableLengthCompatibility.GroupAtoms(ri) is { } riShape)
                w.Line(CallEmitter.CallStringWrite(inv.Returning,
                    RuntimeApi.VarGroupToImage(tmp, Atoms(rsShape), Atoms(riShape), ri.ImageWidth)));
            else if (OoVarGroupCarried(rs))
                // A variable-length receiver of another shape takes the result rebuilt in its own.
                w.Line(PlaceRenderer.WriteVarGroupImage(inv.Returning,
                    VarGroupShapes(recv, rs) is (var recvShape, var sendShape)
                        ? RuntimeApi.VarGroupReshape(tmp, Atoms(sendShape), Atoms(recvShape))
                        : tmp,
                    "INVOKE RETURNING delivery into"));
            else if (ItemCategory.IsGroupItem(rs) && VarPlaceShapes(recv, rs) is (var recvVarShape, var rsFixedShape))
                w.Line(PlaceRenderer.WriteVarGroupImage(inv.Returning,
                    RuntimeApi.VarGroupFromImage(tmp, Atoms(rsFixedShape), Atoms(recvVarShape)), "INVOKE RETURNING delivery into"));
            else if (ActivationCrossing.LeafCarried(rs))
                w.Line(PlaceRenderer.WriteGroupLeaves(inv.Returning, tmp));   // §2023:14.8.3.2 same type — the leaf vector
            else if (rs.IsGroup || recv.Item.IsGroup)
                w.Line(CallEmitter.CallStringWrite(inv.Returning, tmp));
            else if (recv is RefModPlace)
                w.Line(PlaceRenderer.Write(recv, tmp));
            else if (recv.Item.Pic is { Category: PicCategory.ObjectReference } orp)
                // An object reference delivers "as if a SET statement were performed" (§2023:14.8.3.3 rule 1), and the
                // binder proved the SET conformance — including the one sender whose C# type is WIDER than its
                // COBOL description: an ACTIVE-CLASS result, such as the standard class BASE's FactoryObject,
                // whose runtime member returns CobolObject (ISO §2023:16.2). The narrowing is therefore total.
                w.Line(PlaceRenderer.Write(recv, $"({orp.EmitType()}){tmp}"));
            else if (retString == ActivationCrossing.StringCarried(recv.Item))
                // ANY LENGTH at the delivery boundary (ISO §2023:14.8.3.3 rules 4/5; §2023:13.18.2.4 GR1): a varying-length
                // SENDER delivers width-fitted into a fixed receiver (rule 5 — its length "considered to match");
                // a varying-length RECEIVER stores at its own current length (its n is fixed by ITS activation).
                w.Line(PlaceRenderer.Write(recv,
                    recv.Item.IsAnyLength
                        ? RuntimeApi.StrStore(tmp, $"{PlaceRenderer.Read(recv)}.Length")
                    : rs.IsAnyLength && recv.Item.Pic is { } rvp
                        ? RuntimeApi.StrStore(tmp, $"{Math.Max(1, rvp.Length)}")
                    : tmp));
            else if (retString)   // string-carried result into native-numeric storage
                w.Line(PlaceRenderer.Write(recv, NumericRenderer.CarrierOfImage(tmp, recv.Item)));
            else                  // native result into image-stored numeric storage
                w.Line(PlaceRenderer.Write(recv, NumericRenderer.ImageOfCarrier(tmp, recv.Item)));
        }
        else
        {
            w.Line($"{call};   // INVOKE (§2023:14.9.23; null receiver → EC-OO-NULL, §2023:14.9.23.4 GR5)");
        }
        U.Call.EmitActivationReturned(inv);   // after GR8: identifier-4 already holds the result
    }

    /// <summary>⛔ HOW A STORE THROUGH A METHOD FORMAL REACHES ITS BY REFERENCE ARGUMENT (ISO §2023:14.2.3 GR8):
    /// <paramref name="value"/>, in the formal's crossing form, written into the argument's own storage — the inverse of
    /// the read the typed INVOKE's arm chain states, so the formal's carrier (a view over the argument) round-trips on
    /// every access. It is the write half of the view, never a copy-out after the call.
    /// <para>The two arms that OVERLAY a variable-length argument's storage set <paramref name="overStorage"/>: their store
    /// can create occurrences of its dynamic-capacity tables, so the view is <c>ManagedPointer.OverStorage</c> and the store
    /// takes the receiving references the method made (<paramref name="received"/>; §2023:8.5.1.9.3).</para></summary>
    private string InvokeArgumentStore(BoundInvokeArg a, Place src, string value, string received, out bool overStorage)
    {
        bool stringCarried = ActivationCrossing.StringCarried(a.Formal);
        overStorage = false;
        if (OoVarGroupCarried(a.Formal))
        {
            // No prefix splice: a variable-length crossing carries whole components, so the write-back is
            // the exact inverse of the read — for a FIXED-length argument, the inverse of
            // its decomposition, each component fitted to its fixed table as §2023:14.6.9.2 fits a dynamic
            // sender into a non-dynamic receiver.
            if (FixedArgumentShapes(src, a.Formal) is (var fixedArgShape, var fixedFormalShape))
                return CallEmitter.BoundaryCopyWrite(src,
                    RuntimeApi.VarGroupOverlaidImage(CallEmitter.CallStringRead(src), Atoms(fixedArgShape), value, Atoms(fixedFormalShape)));
            // …and of a variable-length argument of another shape, the formal's store overlaid on the argument's
            // storage: its material past the formal and its components the formal does not reach survive (§2023:14.2.3 GR8).
            if (VarGroupShapes(src, a.Formal) is not (var argShape, var formalShape))
                return PlaceRenderer.WriteVarGroupImage(src, value, "INVOKE copy-out into");
            overStorage = true;
            return PlaceRenderer.WriteVarGroupImage(src,
                RuntimeApi.VarGroupOverlay(PlaceRenderer.VarGroupBoundaryImage(src, "INVOKE copy-out into", byReference: true), value,
                    Atoms(argShape), Atoms(formalShape), received),
                "INVOKE copy-out into");
        }
        else if (VarPlaceShapes(src, a.Formal) is (var wvArg, var wvFormal))
        {
            // …and its write-back OVERLAYS the argument's storage (§2023:14.2.3 GR8): the argument's tables keep
            // their current capacities, but for the occurrences the method stored into past one (§2023:8.5.1.9.3), and its
            // material past the formal survives.
            overStorage = true;
            return PlaceRenderer.WriteVarGroupImage(src,
                RuntimeApi.VarGroupOverlayImage(PlaceRenderer.VarGroupBoundaryImage(src, "INVOKE copy-out into", byReference: true), Atoms(wvArg), value, Atoms(wvFormal), received),
                "INVOKE copy-out into");
        }
        else if (ActivationCrossing.LeafCarried(a.Formal))
            return PlaceRenderer.WriteGroupLeaves(src, value);   // the leaf vector's copy-back
        else if (a.Formal.IsGroup || src.Item.IsGroup)
        {
            int fw = a.Formal.IsGroup ? CallEmitter.BoundaryImageWidth(a.Formal) : CallEmitter.ElementaryFormalWindow(a.Formal);
            // The §2023:14.8.2.2 rule-1 prefix: splice the formal's characters back over the argument's
            // LEADING positions, preserving the tail beyond the formal's width.
            return CallEmitter.BoundaryCopyWrite(src,
                // to-the-end window from fw+1 — the OMITTED-length sentinel; empty when the argument is no wider than
                // the formal (an image WINDOW the compiler chose, not a program's reference modification — it
                // neither raises nor terminates).
                $"{value} + {RuntimeApi.StrWindow(CallEmitter.CallStringRead(src), $"{fw + 1}", RuntimeApi.OmittedRefModLength)}");
        }
        else if (OoIsActiveClassFormal(a.Formal))
            // The universal crossing narrows back into the argument: §2023:14.8.2.3.2 rule 4 / §2023:14.8.2.3.3 proved the
            // argument is of the active class, which is the class of the argument's own description (ONLY) or an
            // ACTIVE-CLASS reference of the invoking class — so the cast cannot fail.
            return PlaceRenderer.Write(src, $"({src.Item.EmitElementType()}){value}");
        else if (src is RefModPlace)
            return PlaceRenderer.Write(src, value);   // RefModPlace.Write splices the window (§2023:8.4.3.3.4 GR6)
        else if (stringCarried)
            return ActivationCrossing.StringCarried(src.Item) ? PlaceRenderer.Write(src, value) : PlaceRenderer.Write(new NumericImagePlace(src), value);
        else
            return PlaceRenderer.WriteCarrier(src, value);
    }

    /// <summary>A RETURNING receiver's length in character positions, as a C# int expression — the n of §2023:13.18.2.4 GR1b
    /// when the method's RETURNING item is ANY LENGTH. A varying receiver (ANY LENGTH, DYNAMIC LENGTH, a
    /// reference-modified window) is read at run time; a group is its image width; any other elementary item is its
    /// PICTURE's length.</summary>
    private static string ReceiverLength(Place recv) =>
        recv is RefModPlace || recv.Item is { IsAnyLength: true } or { IsDynamicLength: true }
            ? $"{PlaceRenderer.Read(recv)}.Length"
            : recv.Item.IsGroup ? $"{CallEmitter.BoundaryImageWidth(recv.Item)}"
            : $"{CallEmitter.ElementaryFormalWindow(recv.Item)}";

    /// <summary>True when a BY CONTENT argument lands in a FLOATING-POINT method formal by the §2023:14.2.3 GR9 COMPUTE:
    /// the formal is floating-point, and the argument is a literal-2, an arithmetic expression or an
    /// identifier that is NOT a same-usage float — a same-usage float identifier crosses verbatim, which is §2023:14.9.25.4
    /// GR6 c)'s "without change" (a windowed binary32 decoded through binary64 is not). One predicate, for the
    /// emitter arm that lands and the arms that must leave the same-usage crossing alone.</summary>
    private static bool IsFloatLanding(BoundInvokeArg a) =>
        a.ByContent && !a.Formal.IsGroup && a.Formal.Pic is { Category: PicCategory.Numeric, IsFloat: true } fp
        && !(a.Source?.Item.Pic is { IsFloat: true } sp && sp.Usage == fp.Usage);

    /// <summary>⛔ AN ARITHMETIC-EXPRESSION-1 ARGUMENT EVALUATED FOR THE FORMAL'S DESCRIPTION (the INVOKE twin
    /// of <c>CallEmitter.ArgText</c>'s computed-operand arm). §2023:14.2.3 GR9 fills the formal's record by "a COMPUTE statement
    /// without the ROUNDED phrase", so the expression is the sending operand and the formal the resultant: it renders as the
    /// FINAL TRANSFER into a resultant of the formal's description (<see cref="ReceiverContext.Of"/> — the arithmetic
    /// statements' own rule), never receiver-less at the 6-digit working scale that dropped the digits the formal could hold.
    /// Checking is the ambient EC-SIZE state, as for every receiver-less render in this statement.</summary>
    private NumX FormalValue(BoundExpr expr, PicInfo formalPic) =>
        Num.Render(expr, ReceiverContext.Of(formalPic, CobolRounding.Truncation, rounded: false, ecState.EnabledChecks),
            outermost: true);

    /// <summary>The VALUE a literal-2 or arithmetic-expression-1 argument stores into a fixed-point numeric method formal:
    /// §2023:14.2.3 GR9 fills the formal's record by "a COMPUTE statement without the ROUNDED phrase", so
    /// it is the ONE numeric store (<see cref="NumericRenderer.StoreExpr"/> — its SDIDI overloads and raising
    /// kernel) into the formal's scale through the OWNER's profile, and the literal is the exact scaled integer of both
    /// notations. A native formal casts it to its element type; an image-carried one formats it to its storage
    /// image. Null when the argument is neither.</summary>
    private string? MethodNumericContent(BoundInvokeArg a, string qualProfile)
    {
        NumX? value = a.ContentExpr is { } cex ? FormalValue(cex, a.Formal.Pic!)
            : a.NumericLiteral is { } lit ? UnscaledLit(lit)
            : null;
        return value is not { } v ? null
            : NumericRenderer.StoreExpr(v, a.Formal.Pic!.Scale, qualProfile, raiseOnSizeError: ecState.SizeTruncationChecking);
    }

    private string OoStringReadOf(Place sp, BoundInvokeArg a, string qualProfile)
    {
        string read = sp is RefModPlace ? PlaceRenderer.Read(sp)
            : ActivationCrossing.StringCarried(sp.Item) ? PlaceRenderer.Read(sp)
            : PlaceRenderer.Read(new NumericImagePlace(sp));
        // An ANY LENGTH formal takes the argument's characters AT the argument's length (ISO §2023:13.18.2.4 GR1 —
        // n = the length of the corresponding argument), so the CONTENT copy must NOT width-normalize to the
        // formal's Pic.Length (1); the raw read IS the width-correct crossing.
        if (!a.ByContent || a.Formal.IsAnyLength || a.Formal.Pic is not { } fp) return read;
        // ⛔ A FIXED-POINT NUMERIC formal carried as its image (a redefined formal): §2023:14.2.3 GR9
        // fills the formal's record by "a COMPUTE statement without the ROUNDED phrase" (§2023:14.8.2.3.3 2) a) states
        // the matching conformance rule), so the argument's VALUE is stored into the formal's description and the carrier is that record's STORAGE image — through the
        // OWNER's profile, qualified, exactly as the native CONTENT arm does. The MOVE store below rendered the
        // formal's profile BARE in the activating class, a Roslyn CS0103 on conforming source.
        // ⛔ THE SENDER IS ANY NUMERIC ONE: a COMPUTE's sending operand may be a
        // FLOATING-POINT item too (§2023:14.2.3 GR9 has no float exemption on the sender), and a float sender fell to the
        // MOVE store below — the same bare-profile CS0103, and a MOVE where §2023:14.7.5 r4 owes the EC-SIZE raise.
        // StoreExpr tells the lanes apart (a Real intermediate lands through ToScaled, CHECKED when it raises).
        if (fp.IsClassNumericFixedPoint
            && sp.DescribedItem is { Pic.IsClassNumeric: true })
        {
            return RuntimeApi.NumFormatImage(NumericRenderer.StoreExpr(
                Num.AsNum(new BoundFieldOperand(sp), ReceiverContext.None), fp.Scale, qualProfile,
                raiseOnSizeError: ecState.SizeTruncationChecking), qualProfile);
        }
        // ⭐ THE CROSSING TAKES THE RECEIVING CATEGORY'S MOVE STORE, REACHED RATHER THAN RE-DERIVED
        // §2023:14.8.2.3.3 rule 2d makes a BY CONTENT crossing conform "as for a MOVE statement",
        // and the store discipline that rule implies already exists, written once, in
        // <see cref="ElementaryMoveConverter.ConvertSource"/>: a BOOLEAN receiver pads and truncates in boolean ZEROS
        // (§2023:14.6.8.6), an ALPHANUMERIC one in spaces, a NATIONAL one in national spaces, a numeric-EDITED one
        // EDITS into its mask (§2023:14.9.25.4 GR5).
        // ⛔ ONLY ALPHANUMERIC WAS HANDLED HERE, AND THAT WAS SAFE ONLY BECAUSE THE BINDER OVER-REJECTED. The
        // screen demanded §2023:14.8.2.3.2 strict IDENTITY for every other string-carried formal, so widths and
        // categories always matched and no store discipline was needed. Table 16 admits differing categories,
        // so the moment the screen was corrected this line became load-bearing.
        return fp.Category is PicCategory.Alphanumeric && sp.Item.Pic?.Category == PicCategory.Alphanumeric
                && fp.EditMask is null
            // The identical-category fast path: the read itself, stored by the ONE elementary character store — which is
            // what right-justifies a JUSTIFIED formal (§2023:14.9.25.4 GR6a) / §2023:14.6.8: a plain width
            // fit here left-justified `ABCD` in a PIC X(6) JUSTIFIED RIGHT method formal).
            ? ReceivingStore.Characters(a.Formal, read, $"{Math.Max(1, fp.Length)}")
            : U.Converter.ConvertSource(new BoundFieldOperand(sp), a.Formal);
    }

}

/// <summary>One per-activation data-pointer seed (<see cref="OoEmitter.ActivationPointerSeeds"/>): the member <paramref name="Member"/> an activation starts afresh, the value
/// <paramref name="Fresh"/> it starts from, and the statement <paramref name="End"/> that ends the activation's life of a cell (none for a BASED pointer).</summary>
internal sealed record ActivationPointerSeed(FieldRef Member, EmitExpr Fresh, EmitStmt? End)
{
    /// <summary>The place of the member <paramref name="member"/> of the type being built: a static field, or the instance's.</summary>
    public static EmitPlace At(EmitBuilder b, FieldRef member) => b.FieldAt(member.IsStatic ? null : b.Load(b.ThisAt(member.DeclaringType)), member);

    /// <summary>The place of <see cref="Member"/>.</summary>
    public EmitPlace At(EmitBuilder b) => At(b, Member);
}
