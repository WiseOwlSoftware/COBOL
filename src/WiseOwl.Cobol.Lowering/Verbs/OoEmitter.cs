// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Verbs;

using WiseOwl.Cobol.Lowering.Tree;

/// <summary>The OO EMIT half (the BIND half is <c>OoDriver</c>'s, run from
/// <c>BinderDriver.Bind</c>): class/factory/interface unit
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
    MethodResolutionTable resolution,
    IReadOnlyDictionary<OoInterfaceSymbol, DataBindResult> ifaceData,
    IReadOnlyDictionary<OoInterfaceSymbol, RepositoryRecord> ifaceRecords,
    IReadOnlyList<AdapterPair> adapters,
    ImportedTypes imported,
    ExpansionPlacements expansions)
{
    /// <summary>A <see cref="Place"/> over a METHOD BOUNDARY ROOT — the ONE thing that lets the OO boundary join
    /// the group-image channel every other operand path already uses.
    /// <para>A method's LINKAGE / LOCAL-STORAGE roots are C# LOCALS, not fields (§2023:8.6.4 — re-initialized each
    /// activation), so a boundary site has no field <see cref="Place"/>; this one gives it the place builder's capability guard and
    /// window arm. A root local is structurally an <see cref="AccessPath"/> of exactly one
    /// <see cref="LocalRootSegment"/> over the root's identity (<see cref="DataItem.ActivationLocal"/>), so
    /// building it here costs nothing and buys the ONE reader's whole arm list, including any arm added to it later.</para>
    /// <para>⛔ NEVER used for a Tier-B REDEFINES canonical: that root's storage IS its string backing local
    /// (<c>MethodRedefinesBackingDecl</c>), whose width is the CLASS width — a wider level-01 redefiner needs
    /// the full backing (§2023:13.18.44.3 SR8) — not the canonical VIEW's width. Every caller tests
    /// <c>MethodRedefinesBackingDecl</c> first and takes that arm, so the place built here is always a plain
    /// struct root: never a <c>RedefViewPlace</c>, never an <c>OdoGroupPlace</c> (a method boundary carries the
    /// FULL allocation, §2023:14.2.3 GR8, exactly as <c>CallArgumentNodes.BoundaryImage</c> derives for CALL).</para></summary>
    private static Place MethodRootPlace(DataItem root) =>
        new MemberPlace(new AccessPath([LocalRootSegment.ForField(ActivationLocalOf(root), root)]), root);

    /// <summary>The declaration of the local a method activation holds one of its roots in (<see cref="PlaceTree.DeclareRoot"/>), so the places of the method's body that start
    /// at it build: <paramref name="init"/> is its initial value.</summary>
    private EmitStmt RootLocal(EmitBuilder b, LocalRootSegment root, EmitExpr init, string comment) =>
        b.Commented(b.LocalDecl(Ctx.Tree!.Places.DeclareRoot(root), init), comment);

    /// <summary>The local of the activation that holds <paramref name="identity"/> (<see cref="RootLocal"/> declared it).</summary>
    private Local ActivationLocal(MethodLocal identity) =>
        Ctx.Tree!.Places.TryLocal(identity, out var local) ? local
            : throw new InvalidOperationException($"OO method: the activation local {identity} is read before the method declares it");

    /// <summary>The local that holds a METHOD root's own storage, the identity <c>OoDataBinder.BindMethodData</c> gave it
    /// (ISO §2023:8.6.4). Its declaration and every read go through <see cref="PlaceTree.DeclareRoot"/>, so they cannot name two locals.</summary>
    private static MethodLocal ActivationLocalOf(DataItem root) =>
        root.ActivationLocal ?? throw new InvalidOperationException(
            $"OO method: the data root '{root.CobolName}' carries no activation local (OoDataBinder.BindMethodData sets one on every method root)");

    /// <summary>The declaration of a METHOD Tier-B REDEFINES canonical's string backing local, or null when <paramref name="root"/> is no such canonical
    /// (<see cref="DataEmitter.MethodRedefinesBackingDeclNode"/>): the class's local identity (<see cref="RedefinesClass.BackingLocal"/>), the identity every access path to the
    /// backing starts at, and its initial image.</summary>
    private static (MethodLocal Local, EmitExpr Init)? MethodBackingDecl(DataEmitter fields, DataItem root) =>
        fields.MethodRedefinesBackingDeclNode(root) is { } decl
            ? root.Class?.BackingLocal is { } backing ? (backing, decl.Init)
                : throw new InvalidOperationException($"OO method: the Tier-B canonical '{root.CobolName}' declares a backing local its class has no identity for")
            : null;

    /// <summary>⛔ THE ONE VALUE A METHOD LINKAGE ROOT HANDS BACK ACROSS THE ACTIVATION BOUNDARY — the BY REFERENCE
    /// copy-out (§2023:14.2.3 GR8) and the RETURNING delivery (§2023:14.9.23.4 GR8) both read it, so the storage arms
    /// cannot drift between them: a Tier-B REDEFINES canonical's string backing local; an ADDRESS-OF-taken
    /// root's addressable cell (<see cref="MethodCellFormalLoad"/>); a variable-length or fixed
    /// group's image; else the root's own local.</summary>
    private EmitExpr MethodBoundaryValue(DataEmitter fields, DataItem root, string what)
    {
        var b = Ctx.Tree!.Builder;
        var places = Ctx.Tree!.Places;
        if (MethodBackingDecl(fields, root) is { } bk) return NumericAs(root, b.Load(b.LocalAt(ActivationLocal(bk.Local))), OoSignatureNodes.CrossingType(root));
        if (root.Class is { Tier: RedefinesTier.StringCanonical, IsCellBacked: true }) return MethodCellFormalLoad(root);
        if (OoVarGroupCarried(root)) return places.VarGroupBoundaryImage(MethodRootPlace(root), what + " of");
        // A bit / national group hands back its ELEMENTARY value, an alphanumeric group its image — the CALL boundary's ONE read, so the method ABI and the program ABI cannot
        // speak two alphabets.
        if (root.IsAsIfElementary) return U.Call.BoundaryImage(MethodRootPlace(root));
        // A strong group with no character image hands back its leaf vector.
        if (ActivationCrossing.LeafCarried(root)) return places.GroupLeaves(MethodRootPlace(root));
        if (root.IsGroup) return places.GroupImage(MethodRootPlace(root), transfer: false, what);
        return NumericAs(root, b.Load(b.LocalAt(ActivationLocal(ActivationLocalOf(root)))), OoSignatureNodes.CrossingType(root));
    }

    /// <summary>⛔ THE ONE CONVERSION BETWEEN HOW A METHOD STORES A NUMERIC ITEM AND HOW THE ITEM CROSSES: <paramref name="value"/> as <paramref name="type"/>, the value itself
    /// unless one of the two is the item's image (<c>string</c>) and the other its native carrier. The storage form is the element's own decision (<c>StorageFormPass</c>) and the
    /// crossing type the description's (<see cref="OoSignatureNodes.CrossingType"/>), so every read and store of a boundary item passes here. <paramref name="profile"/> is
    /// the item's profile when the element at hand does not declare it (an argument formed for another class's formal, <see cref="OwnerProfile"/>).</summary>
    private EmitExpr NumericAs(DataItem item, EmitExpr value, EmitType type, Func<EmitExpr>? profile = null)
    {
        bool characters = EmitTypeText.Is(type, Primitive.String);
        if (item is not { IsGroup: false, Pic.Category: PicCategory.Numeric } || EmitTypeText.Is(value.Type, Primitive.String) == characters) return value;
        var tree = Ctx.RequiredTree("OoEmitter: a method's boundary item");
        var described = profile is null ? tree.Places.Profile(item) : profile();
        return characters ? NumValue.ImageOfCarrier(tree.Builder, value, item, described) : NumValue.CarrierOfImage(tree.Builder, value, item, described);
    }

    /// <summary>The type <paramref name="item"/>'s own storage reads and stores a numeric value as: characters when it is stored as its image, else its native carrier.</summary>
    private static EmitType StoredType(DataItem item) => item.ElementTreeType();

    /// <summary>An ADDRESS-OF-taken method LINKAGE root (method arm) lives in its per-activation
    /// <c>StorageCell</c> (<see cref="ActivationPointerSeeds"/>), so its crossing value is read from that storage: a
    /// root that crosses as characters (a group, or an elementary item stored as its image) is the cell's whole backing image, through the CALL boundary's ONE reader (a group's
    /// image, a bit / national group's ELEMENTARY value — never the cell's raw backing, whose packed bits are not the crossing's alphabet); a variable-length group its
    /// §2023:8.5.1.12 component carrier; a strong group with no character image its leaf vector; a typed crossing reads the item through its place (the window over the cell).</summary>
    private EmitExpr MethodCellFormalLoad(DataItem root)
    {
        var places = Ctx.Tree!.Places;
        var cell = MethodCellPlace(root);
        if (CrossesAsCharacters(root)) return U.Call.BoundaryImage(cell);
        if (OoVarGroupCarried(root)) return places.VarGroupBoundaryImage(cell, "OO method boundary value of");
        if (ActivationCrossing.LeafCarried(root)) return places.GroupLeaves(cell);
        return NumericAs(root, places.Read(cell), OoSignatureNodes.CrossingType(root));
    }

    /// <summary>The inverse of <see cref="MethodCellFormalLoad"/>: store the argument into the root's cell — a formal's copy-in, so a boundary copy that records no receiving
    /// reference (<see cref="CallEmitter.BoundaryCopy"/>).</summary>
    private EmitStmt MethodCellFormalStore(DataItem root, EmitExpr value)
    {
        var places = Ctx.Tree!.Places;
        var cell = MethodCellPlace(root);
        if (CrossesAsCharacters(root)) return U.Call.BoundaryCopy(cell, value);
        if (OoVarGroupCarried(root)) return places.WriteVarGroupImage(cell, value, "OO method formal copy-in of", formalStorage: true);
        if (ActivationCrossing.LeafCarried(root)) return places.WriteGroupLeaves(cell, value);
        return places.Write(cell, NumericAs(root, value, StoredType(root)));
    }

    /// <summary>Whether <paramref name="root"/> crosses the method boundary as characters (<see cref="OoSignatureNodes.CrossingType"/> <c>string</c>).</summary>
    private static bool CrossesAsCharacters(DataItem root) => EmitTypeText.Is(OoSignatureNodes.CrossingType(root), Primitive.String);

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
    private static readonly PrimitiveType Long = new(Primitive.Int64);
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
    /// <paramref name="roots"/> — the activation's LOCAL-STORAGE roots, its non-formal LINKAGE roots and the temporaries of its statements — the member and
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
    internal static IEnumerable<ActivationPointerSeed> ActivationPointerSeeds(EmitContext ctx, EmitBuilder b, ModuleType self, DataBindResult data, IEnumerable<DataItem> roots)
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
                yield return new(member, new DataEmitter(ctx).NewCellNode(root, cls.Width),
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
        foreach (var ext in ExternalRecordDescription.DescribedBy(data))
        {
            // §2023:13.18.22.4 GR6: the ONE description of the record, the one the compile-time agreement compares too, each record of
            // an external file under its own name (GR5); its VALUE identity is the RECORD NAME's own VALUE clause
            // specification, not the subordinate items' clauses.
            var d = ext.Descriptor;
            EmitExpr byteCount = d.ByteCount is { } bc ? b.New(RuntimeRefs.Nullable_1.New.On(int32), b.Constant(int32, bc)) : b.Constant(nullableInt, null);
            body.Add(Describe(ext.Name, b.New(RuntimeRefs.ExternalRecordDescriptor.New, byteCount, Text(d.ValueImage), Text(d.StrongTypeKey), b.Constant(flag, d.ConstantRecord)),
                "§2023:14.8.4.3 / §2023:13.18.22.4 GR6"));
        }
        foreach (var f in data.Files.Declared.Where(f => f.IsExternal))
        {
            // §2023:14.8.4.2: each reference is the item's identity key, compared at run time for equality only; a present item
            // that is NOT external is marked in the descriptor's own NonExternalItem field, never by a token a reader would have to
            // find in the text, since an AS literal-1 record name inside a key may hold any character.
            var fsId = f.FileStatusOperand is null ? null : f.FileStatusItem?.ExternalItemIdentity(f.FileStatusOccurrence);
            var rkId = f.RelativeKeyOperand is null ? null : f.RelativeKeyItem?.ExternalItemIdentity(f.RelativeKeyOccurrence);
            bool nonExternal = (f.FileStatusOperand is not null && fsId is null) || (f.RelativeKeyOperand is not null && rkId is null)
                || (f.Linage?.Operands.Any(op => op.DataName is not null && op.Item?.ExternalItemIdentity(op.Occurrence) is null) ?? false);
            string? ItemRef(string? clauseName, ExternalDataItemIdentity? identity) => clauseName is null ? null
                : identity?.Key ?? "!";   // "!" = the place of an item that is not external; NonExternalItem says so
            // Each LINAGE operand's token is written with its length before it, so the joined text is injective whatever a key holds.
            string? linage = f.Linage is null ? null
                : string.Concat(f.Linage.Operands.Select(op => op.DataName is null
                    ? $"={op.Literal}"
                    : op.Item?.ExternalItemIdentity(op.Occurrence)?.Key ?? "!").Select(tok => $"{tok.Length}:{tok};"));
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
    /// never a host connector. The registration is FileRegistrationEmitter's nodes; the report construction is ReportSectionEmitter's.</summary>
    /// <para>⛔ Nothing else installs here. Dynamic file assignment (ISO §2023:12.4.5.3 GR3 b / §2023:9.1.21) and the LINAGE operand values (§2023:13.18.34.4 GR6b) travel with
    /// the OPEN/WRITE statements that read them, so this constructor and DispatchEmitter's <c>__Activate</c> cannot drift apart on them.</para>
    private ImmutableArray<EmitMember> FileMembers(string csName, EmitType baseType, DataBindResult data)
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
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.AddRange(U.SeqIo.Registration.FileRegistration(U.KeyedIo));   // each file registers under its key: a literal, or this.__fkey_X
        body.AddRange(U.ReportSection.EmitReportConstruction());   // a REPORT SECTION's engines, after their FDs register
        members.AddRange(U.ReportSection.TakeHeldControlFields(b));   // the held CONTROL subscripts the construction named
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
    public (ImmutableArray<TypeDecl> Halves, ImmutableArray<TypeDecl> Interfaces, ImmutableArray<TypeDecl> Copies) EmitClassUnit(OoClassUnit cls, IReadOnlyList<OoClassUnit> group)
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
        var instExtras = new List<EmitMember>(Adapters(members, cls.Symbol, instSelf, cls.Symbol, factory: false));
        foreach (var c in implementedHere) instExtras.AddRange(Adapters(members, cls.Symbol, instSelf, c, factory: false));
        instExtras.AddRange(ClassInterfaceAdapters(members, cls.Symbol, 0, instSelf, factory: false));   // §2002:11.2.2 SR7: one name, two inherited prototypes
        // §2023:16.2.2.2 GR1 — FactoryObject "determines the class of the object": the runtime BASE reads it from this
        // override, and the most-derived class's override is the runtime class's factory. Only a class that has
        // BASE's object interface has one (§2023:16.1: "This use is not required").
        bool lifeCycle = cls.Symbol.InheritsStandardBase;
        // §2023:9.3.6 match rule 3 d) 4./5. — "the class specified in the invocation" of a universal INVOKE is the class of the
        // object it runs on; each half names the other half's type, so the run-time relation can ask an ACTIVE-CLASS
        // formal's question of either (CobolObject.__FactoryClassType / __InstanceClassType).
        instExtras.Add(FactoryClassTypeOverride(members, cls.Symbol.FactoryClrName));
        instExtras.Add(EditionOverride(members, cls.Data.DialectLevel));   // the edition the run time's BASE methods resolve by (kb/Work PB7676)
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
            cls.Data, cls.Places, cls.Bound, cls.Symbol.Methods,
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
            EditionOverride(members, cls.Data.DialectLevel),
        };
        var facSelf = new ModuleType(cls.Symbol.FactoryClrName);
        foreach (var c in implementedHere.Prepend(cls.Symbol)) extras.AddRange(Adapters(members, cls.Symbol, facSelf, c, factory: true));
        extras.AddRange(ClassInterfaceAdapters(members, cls.Symbol, 0, facSelf, factory: true));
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
            cls.FactoryData, cls.FactoryPlaces, cls.FactoryBound, cls.Symbol.FactoryMethods, headerMembers: extras,
            sealedType: cls.Symbol.IsFinal,
            typeAttributes: record is null ? [] : [.. RepositoryAttributes.PropertyAttributes(record.Class!, factory: true)],
            methodRecords: methodRecords?.Skip(cls.Symbol.Methods.Count).ToList()));
        _frame = null;

        var copied = ImmutableArray.CreateBuilder<TypeDecl>();
        for (int k = 0; k < copyUnits.Count; k++)
            copied.AddRange(EmitCopy(cls.Symbol, copies, k, copyUnits[k], publishes));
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
    /// factory type (Roslyn reads it; the IL emitter refuses a module that names one). A copy's factory declares none: its class's factory adopts the copy's storage.</summary>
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
        : name == OoStandardClasses.BaseClrName ? RuntimeRefs.Types.BASE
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
    private ImmutableArray<TypeDecl> EmitCopy(OoClassSymbol cls, IReadOnlyList<OoClassSymbol> copies, int k, OoClassUnit of, bool publishes)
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
            var self = new ModuleType(factory ? NamingConvention.FactoryClassName(type) : type);
            List<EmitMember> adapterExtras = [.. implementedHere.SelectMany(c => Adapters(members, cls, self, c, factory)),
                .. ClassInterfaceAdapters(members, cls, k + 1, self, factory)];
            // A copy of an imported class: its factory type, initialized before any of its methods runs (RunUnit.FactoryObject), verifies the
            // deployed class still carries the definition the copy was made from (docs/OO_DESIGN.md, "A copy of an imported class", R2).
            StaticConstructorDecl? typeInitializer = factory && copied.CopyOf is { } imported ? CopiedDefinitionCheck(members, imported) : null;
            _frame = new(cls, k + 1, factory, publishes);
            try
            {
                halves.Add(EmitTypeHalf(copied.Name, factory ? NamingConvention.FactoryClassName(type) : type, copied.HalfKey(factory), copyBase, copyFaces,
                    factory ? of.FactoryData : of.Data, factory ? of.FactoryPlaces : of.Places, factory ? of.FactoryBound : of.Bound,
                    factory ? copied.FactoryMethods : copied.Methods,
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
    /// chain (<see cref="OoMethodSymbol.OverriddenRoot"/>): C# implements an interface member through an override's overridden member, so a
    /// copy whose slot is another superclass's override of the same root, with its own covariant return type, implements it
    /// too. Each extends the interfaces of the carried classes it inherits from and the interfaces the class's half implements
    /// (its IMPLEMENTS, and those of every class of its lineage that is not carried: §2023:11.8.4 GR2, the conformance closure), so a
    /// reference to the class converts to each as the class itself does, hiding a method they declare.
    /// The methods of the standard class BASE are among them (New and FactoryObject, §2023:16.2), typed as the runtime declares
    /// them (<see cref="OoSignatureNodes.ReturnProjection"/>). Returns the two interfaces as one run of the module's top-level text.</summary>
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
                members.Add(OoSignatureNodes.Abstract(b, m, m.OverriddenRoot, record: null, hides: hidden.Contains(m.RosterKey)));
            }
            types.Add(b.Stamp(new TypeDecl(name, TypeDeclKind.Interface, Visibility.Public, [.. baseNames.Select(CarrierTypes.OfInterface)], members.ToImmutable(), [])));
        }
        return types.ToImmutable();
    }

    /// <summary><paramref name="iface"/> and every interface it inherits, directly or indirectly (§2023:11.6.4 GR2).</summary>
    private static IEnumerable<OoInterfaceSymbol> InterfaceClosure(OoInterfaceSymbol iface) => iface.Inherits.SelectMany(InterfaceClosure).Prepend(iface);

    /// <summary>The emit-into-a-type parameterization, realized (deep-dive Summary): ONE routine renders
    /// fields + methods + dispatch into a named type — called for the instance class and the factory class
    /// of every CLASS-ID (identical machinery; only the type identity, base, data forest, roster, and header
    /// extras differ). <paramref name="typeAttributes"/> are the type's repository attributes and
    /// <paramref name="methodRecords"/>, when the module carries signatures, the roster's method records in roster order. Returns the half as one run of the
    /// module's top-level text.</summary>
    private TypeDecl EmitTypeHalf(string cobolName, string csName, string describerPath, EmitType baseType, IReadOnlyList<string> interfaces,
        DataBindResult data, PlaceTable places, BoundProgram bound, IReadOnlyList<OoMethodSymbol> roster,
        IReadOnlyList<EmitMember> headerMembers, bool sealedType,
        IReadOnlyList<AttributeApplication> typeAttributes, IReadOnlyList<MethodRecord>? methodRecords, Func<OoMethodSymbol, bool>? emits = null,
        StaticConstructorDecl? typeInitializer = null)
    {
        if (methodRecords is not null && methodRecords.Count != roster.Count)
            throw new InvalidOperationException($"OoEmitter: {csName} has {roster.Count} methods and {methodRecords.Count} method records");
        // A class half is a source element of its own: its facts are built once, as the root of its unit's
        // emission context, so nothing of the program or class half emitted before it is in force here.
        program.BeginUnit(data, places, container: null, ElementEmissionScope.OfClassHalf(bound), selfType: csName);
        dispatch.BeforeReportingSelectors.Clear();   // no GR4 report selector crosses into a class unit

        // The class's members, in declaration order: the nodes its producers return.
        var classMembers = ImmutableArray.CreateBuilder<EmitMember>();
        {
            if (typeInitializer is not null) classMembers.Add(typeInitializer);
            foreach (var member in headerMembers) classMembers.Add(member);
            var fields = new DataEmitter(Ctx);
            classMembers.AddRange(fields.Emit());   // WS → INSTANCE fields (D3/D11); method WS → statics; VALUE inits = field initializers (D4)
            // The class's OBJECT-COMPUTER members (ISO §2023:12.3.6 — §2023:11.3: a CLASS-ID's ENVIRONMENT DIVISION applies to its
            // methods): __COLLATE / __COLLATE_NAT as per-type constants, from the ONE helper the program emitter uses
            // (a method that compares or cases reads them, so a class that did not declare them would fail with CS0103). The
            // classification is NOT a field of a class: a method is re-entered on the same object, so each method body
            // resolves its own activation LOCAL (EmitMethod).
            foreach (var member in ObjectComputerEmit.Members(new EmitBuilder(), data, classificationField: false)) classMembers.Add(member);
            var self = new ModuleType(csName);
            var members = new EmitBuilder();
            foreach (var member in ExternalBackings(members, data, self)) classMembers.Add(member);   // M2-OO-1i inc 5: a class EXTERNAL FD record → the shared run-unit cell
            // §2023:14.9.23.4 GR7d: each METHOD activation checks the external items its statements can
            // reference — this factory's or object's — so the half renders their registrations once, and every method
            // prologue passes them to the activation boundary with its own §2023:14.8.4.1 mask (EmitMethod).
            if (WantsExternalDescribes(data) && roster.Count > 0)
                classMembers.Add(ExternalDescribes(members, data, describerPath, classHalf: true));
            foreach (var member in PointerBackings(members, data, self)) classMembers.Add(member);   // BASED bridges + ADDRESS-OF cells of object/factory AND method data
            foreach (var member in U.ReportSection.EmitReportMembers()) classMembers.Add(member);   // M2-OO-1i review: a class REPORT SECTION's engine fields + compose methods (Report Writer is complete)
            foreach (var member in FileMembers(csName, baseType, data)) classMembers.Add(member);   // M2-OO-1i: object/factory file connectors + report construction register in an emitted ctor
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
                if (bound.Ec is { HasIoChecked: true }) classMembers.Add(U.Ec.EmitIoCheckEc([], inMethod: false));
                if (bound.Ec is { HasF3Perform: true }) classMembers.Add(U.Ec.EmitEcPerformMember());   // the raise-site funnel, once per class (§9.10.1-C1)
            }
            if (bound.Paragraphs.Count > 0)
            {
                // the paragraph count of every method: one pc space
                var constants = Ctx.Tree!.Builder;
                using var constantFamily = constants.Family(EmitFamily.ObjectOrientedUnits);
                classMembers.Add(constants.Stamp(new ConstDecl("__N", Visibility.Private, constants.Constant(Int, bound.Paragraphs.Count))));
            }
            // A SUPER TARGET of this type (OoClassSymbol.SuperTargets) renders its body under the non-virtual target
            // name, which a SUPER call reaches directly, and its method slot, when the type has one, calls it.
            var targets = _frame is { } frame
                ? frame.Stack.SuperTargets.Where(t => t.Position == frame.Position && t.Method.IsFactory == frame.Factory)
                    .Select(t => t.Method).ToHashSet()
                : [];
            bool everyTarget = _frame is { Publishes: true };
            // The names for which the class has several methods an invocation can bind (§2023:9.3.6), which its own type selects among.
            var selectors = _frame is { Position: 0 } own ? own.Stack.UniversalSearches.Where(s => s.Factory == own.Factory && s.Methods.Count > 1).Select(s => s.Methods).ToList() : [];
            var slots = new EmitBuilder();
            using var slotFamily = slots.Family(EmitFamily.ObjectOrientedUnits);
            for (int i = 0; i < roster.Count; i++)
            {
                bool slot = emits?.Invoke(roster[i]) ?? true;
                if (!everyTarget && !targets.Contains(roster[i]))
                {
                    if (slot) classMembers.Add(EmitMethod(bound, roster[i], bound.Methods![i], fields, methodRecords?[i]));
                    continue;
                }
                string target = NamingConvention.SuperTargetName(roster[i].Owner, roster[i].ClrName);
                classMembers.Add(EmitMethod(bound, roster[i], bound.Methods![i], fields, record: null, superTarget: target));
                if (selectors.Find(s => ReferenceEquals(s[0], roster[i])) is { } presented) classMembers.Add(MethodSelector(slots, self, presented, methodRecords?[i]));
                else if (slot) classMembers.Add(SuperTargetSlot(slots, self, roster[i], target, methodRecords?[i]));
            }
            foreach (var presented in selectors.Where(s => !roster.Contains(s[0]))) classMembers.Add(MethodSelector(slots, self, presented, record: null));
            foreach (var entry in SuperEntries(slots, self)) classMembers.Add(entry);
            // the members that evaluate the clause operands' subscripts the half's code named (ClauseSubscriptMembers), once every method is emitted
            using (Ctx.Tree!.Builder.Family(EmitFamily.ObjectOrientedUnits)) classMembers.AddRange(U.ClauseSubscripts.TakeMembers(Ctx.Tree!.Builder));
            // D10: the universal-dispatch switch (BOTH halves — a universal reference can hold a factory object)
            foreach (var member in CobolInvokeMembers(self, cobolName, emits is null ? roster : [.. roster.Where(emits)])) classMembers.Add(member);
        }
        var typeBuilder = Ctx.Tree!.Builder;
        using var family = typeBuilder.Family(EmitFamily.ObjectOrientedUnits);
        return typeBuilder.Stamp(new TypeDecl(csName, sealedType ? TypeDeclKind.SealedClass : TypeDeclKind.Class, Visibility.Public,
            [.. interfaces.Select(CarrierTypes.OfInterface)], classMembers.ToImmutable(), [.. typeAttributes.Select(a => RepositoryAttributeNodes.Node(typeBuilder, a))]) { BaseType = baseType });
    }

    /// <summary>The factory singleton class of the class an INVOKE names by class-name (the New and Factory forms): the
    /// binder sets that form's class C# name, so a null here is a binder defect, never a name to emit.</summary>
    private static string FactoryClassOf(string? classClrName) =>
        NamingConvention.FactoryClassName(classClrName
            ?? throw new InvalidOperationException("a class-name INVOKE form carries no class C# name"));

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

    /// <summary>D-U6a: true when the canonical UNIVERSAL box form of the ARGUMENT (or receiver) <paramref name="item"/> is the character IMAGE string (a fixed-point item of usage
    /// DISPLAY or NATIONAL) while its own storage is native — the image is formed and read back in both directions.</summary>
    private static bool OoUnivImageBridged(DataItem item) =>
        !ActivationCrossing.StringCarried(item)
        && item.Pic is { Category: PicCategory.Numeric, IsFloat: false, Usage: Usage.Display or Usage.National };   // CARRIAGE, not image form

    /// <summary>D-U6a's OTHER bridge: true when the item's canonical box is its NATIVE value — a
    /// byte-form numeric other than zoned DISPLAY boxes by value (N:Float / N:Binary / N:Packed …) — while the side at hand
    /// holds it as its IMAGE string (<paramref name="heldAsCharacters"/>): an argument its element stores as its image, or a formal or
    /// returning item, which crosses as the description says. The box is decided by DESCRIPTOR and never by
    /// either side's storage, so the side that holds the image converts through the item's own byte form.</summary>
    private static bool OoUnivNativeBoxOverImage(DataItem item, bool heldAsCharacters) =>
        heldAsCharacters && !item.IsGroup && !OoUnivDisplayBoxed(item)
        && item.Pic is { HasImageByteForm: true } && item.Pic.Usage is not Usage.National;

    /// <summary>True when the descriptor's canonical box is the zoned display IMAGE (N:Display:*) — the item's
    /// usage, never its storage (D-U6a).</summary>
    private static bool OoUnivDisplayBoxed(DataItem item) =>
        item.Pic is { Category: PicCategory.Numeric, IsFloat: false } p && p.ByteForm is NumericByteForm.Zoned
        && p.Usage is not Usage.National;

    /// <summary>The two §2023:8.5.1.12 shapes of a FIXED-length group argument and the variable-length group formal it meets
    /// — what <c>VarGroupConversion.FromImage</c> / <c>OverlaidImage</c> convert between; null when the
    /// argument is itself variable-length (it composes its own carrier) or is not a group place a shape can be stated for.
    /// A redefinition or cell VIEW of a group is that group's storage and has its shape like any other (a group passed BY
    /// REFERENCE is claimed onto a cell — the INVOKE twin of <c>CallEmitter.BoundaryAtomsNode</c>); a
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
    private MethodDecl EmitMethod(BoundProgram bound, OoMethodSymbol m, BoundMethod boundMethod, DataEmitter fields, MethodRecord? record,
        string? superTarget = null)
    {
        var tree = Ctx.Tree!;
        string name = superTarget ?? m.ClrName;
        // The method's declaration (kb/Work PB7251 wave D): the one method ABI's signature (OoSignatureNodes), its slot in the type (SlotOf; a SUPER target is a direct,
        // non-virtual method), and with the method's repository record its attributes (DESIGN-external-repository §6.2).
        var (slot, overridden) = superTarget is null ? SlotOf(m) : (MethodSlot.Direct, (MethodRef?)null);
        MethodDecl Declared(EmitBuilder b, ImmutableArray<ParameterDecl> parameters, Block body)
        {
            using var unitFamily = b.Family(EmitFamily.ObjectOrientedUnits);
            var (returns, nullability) = OoSignatureNodes.Return(m);
            return OoSignatureNodes.WithRecord(b, b.Stamp(new MethodDecl(name, parameters, returns, nullability, false, Visibility.Public, body, []))
                with { Slot = slot, Overridden = overridden, Comments = [b.Stamp(new Comment($"METHOD-ID {m.Name} (ISO §2023:11.7)", CommentPlacement.OwnLine))] }, record);
        }
        if (m.PropertySubject is { } subject)
        {
            // A PROPERTY-clause-synthesized accessor (D-P1): a DIRECT field body — identical descriptions
            // make the spec's implicit MOVE a straight copy (§2023:13.18.42.4 GR1/GR2 :21214-21229).
            // ⛔ THROUGH THE SUBJECT'S PLACE, never its C# name: a subject whose record is
            // cell-backed (an ADDRESS OF target) or a Tier-B REDEFINES window has NO field of its own — its storage
            // is a window over the class backing.
            var checks = tree.Builder;   // the unit's builder, whose places the subject's read and write build
            using var family = checks.Family(EmitFamily.ObjectOrientedStatements);
            var places = tree.Places;
            places.DeclareParameters([]);   // an accessor reads its one formal itself, never a formal's presence or area
            var subjPlace = Places.Of(subject);
            var parameters = OoSignatureNodes.Parameters(checks, m, record);
            var accessor = ImmutableArray.CreateBuilder<EmitStmt>();
            // An accessor is a method activation too (§2023:14.9.23.4 GR7d) — its external-item check precedes its body.
            if (superTarget is null) accessor.AddRange(Matched(checks, m, () => InvocationOf(checks, parameters)));
            if (MethodExternalCheck(checks, m) is { } check) accessor.Add(checks.Do(check));
            if (m.Accessor == 'G')
                // PROPERTY GET (§2023:13.18.42.4 GR1): the subject's value, in the form a method written with this returning item gives it
                accessor.Add(checks.Return(NumericAs(subject, subjPlace is null ? checks.Load(places.MemberPlace(subject.ClrName, subject.ElementTreeType())) : places.Read(subjPlace),
                    OoSignatureNodes.CrossingType(subject))));
            else
            {
                // The setter's one formal (§2023:11.7.3 SR7) crosses through the SAME signature builder as every method, so a PROPERTY SET that overrides or implements a written
                // SET method cannot drift from it.
                var formal = m.Binding!.Formals[0];
                var crossing = OoSignatureNodes.FormalCrossingType(formal.Item);
                EmitExpr value = checks.Call(RuntimeRefs.ManagedPointer_1.get_Value.On(crossing), checks.Load(checks.ParamAt(0, formal.ParamName, parameters[0].Type)));
                // An ACTIVE-CLASS property's setter formal crosses as the universal type; the subject is the containing class's reference, so the store narrows it (GR22 e)).
                value = OoIsActiveClassFormal(formal.Item) ? checks.Convert(value, subject.ElementTreeType(), ConversionKind.Reference) : NumericAs(subject, value, StoredType(subject));
                // PROPERTY SET (GR2): the subject receives the formal's value, through the subject's place
                accessor.Add(subjPlace is null ? checks.Do(checks.Store(places.MemberPlace(subject.ClrName, subject.ElementTreeType()), value)) : places.Write(subjPlace, value));
            }
            return Declared(checks, parameters, checks.Block(accessor.ToImmutable()));
        }
        // METHOD-ID (ISO §2023:11.7)
        {
            // The body is nodes of the object-oriented statements family (kb/Work PB7003), and of each family its statements and selection machinery build.
            var b = tree.Builder;
            using var family = b.Family(EmitFamily.ObjectOrientedStatements);
            var parameters = OoSignatureNodes.Parameters(b, m, record);
            // The body reads and stores the method's parameters as locals, one per parameter (Closures.Body makes them the parameters, captured where a view's lambda reads one).
            var parameterLocals = parameters.Select(p => b.NewLocal(p.Name, p.Type)).ToImmutableArray();
            tree.Places.DeclareParameters(parameterLocals);   // a place of the body reads a formal's presence, and the area a forwarded formal passes on, by name
            EmitExpr Parameter(int index) => b.Load(b.LocalAt(parameterLocals[index]));
            int FormalIndex(OoFormal f)
            {
                for (int i = 0; i < m.Binding!.Formals.Count; i++)
                    if (ReferenceEquals(m.Binding!.Formals[i], f)) return i;
                throw new InvalidOperationException($"OO method: '{f.Item.CobolName}' is no formal of '{m.Name}'");
            }
            EmitExpr Carrier(OoFormal f) => Parameter(3 * FormalIndex(f));
            EmitExpr Area(OoFormal f) => Parameter(3 * FormalIndex(f) + 1);
            EmitExpr Omitted(OoFormal f) => Parameter(3 * FormalIndex(f) + 2);
            EmitExpr Present(OoFormal f) => b.Unary(UnaryOp.Not, Omitted(f));
            EmitExpr CarrierValue(OoFormal f) => b.Call(RuntimeRefs.ManagedPointer_1.get_Value.On(OoSignatureNodes.FormalCrossingType(f.Item)), Carrier(f));
            // A variable-length group's carrier has the length the invoking element gave it, which this method's may differ from (§2023:9.3.8.2.3).
            EmitStmt StoreCarrier(OoFormal f, EmitExpr value) => OoVarGroupCarried(f.Item) ? b.Do(b.Call(RuntimeRefs.VarGroupConversion.StoreBack, null, Carrier(f), value)) : b.Do(b.Call(RuntimeRefs.ManagedPointer_1.set_Value.On(OoSignatureNodes.FormalCrossingType(f.Item)), Carrier(f), value));
            var body = ImmutableArray.CreateBuilder<EmitStmt>();
            // ⛔ THE METHOD IS ITS OWN SOURCE ELEMENT: its declaratives, handlers,
            // automatic propagation, header RAISING census and formals are in force for its whole body, over the class half's,
            // and the end of this block restores the half's by construction (ElementEmissionScope.OfMethod).
            using var methodElement = Ctx.EnterElement(ElementEmissionScope.OfMethod(Ctx.Element, m, boundMethod, bound));
            // The names as their METHOD-ID and CLASS-ID paragraphs write them: what MODULE-NAME returns, as it returns a program's
            // PROGRAM-ID (§2023:15.65.4 RV4; docs/CONFORMANCE.md DOC-A.1-135).
            var methodName = b.Constant(Str, m.Name);
            var className = b.Constant(Str, m.Owner.Name);
            // GR7b's other half first: the method the object's class binds is this one, or no method is found (§2023:9.3.6 6)).
            if (superTarget is null) body.AddRange(Matched(b, m, () => Parameter(parameters.Length - 1)));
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
            // INVOKE statement, a function reference, or an inline invocation" — so inside a method ACTIVATING returns the
            // invoker, CURRENT the class and STACK the full chain.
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
            var ptrSeeds = ActivationPointerSeeds(Ctx, b, tree.Self, Ctx.Data, [.. m.Binding!.LocalRoots, .. m.Binding!.LinkageRoots, .. m.Binding!.Temporaries]).ToList();
            var (ptrEntry, ptrExit) = ActivationPointerSeed.Around(b, ptrSeeds);
            body.AddRange(ptrEntry);
            // An AREA formal's carrier is its class's data-address pointer, one of the seeds above (FormalCarrier.AreaPointerName).
            EmitPlace AreaPointer(OoFormal f) => (ptrSeeds.FirstOrDefault(s => s.Member.Name == f.AreaPointerClrName)
                ?? throw new InvalidOperationException($"OO method: the area formal '{f.Item.CobolName}' has no per-activation data-address pointer '{f.AreaPointerClrName}'")).At(b);
            EmitExpr Fresh(OoFormal f) => b.Unary(UnaryOp.Not, new ConditionNodes(b).ReferenceEquals(b.Load(AreaPointer(f)), Area(f)));
            // The ACTIVATION's nonfatal selector (the method twin of ProgramTable's install): a
            // condition raised at a RUNTIME site while this method executes selects over THIS method's declaratives
            // (§2023:14.9.49.4 GR4a), never its invoker's. Installed on the method's own frame where its selection is in
            // scope (below); the frame's pop in the activation's finally hands back the invoker's. Only an
            // EC-model group raises through it.
            bool nfInstall = ecState.Active && (m.Binding!.EntryPc <= m.Binding!.EndPc || boundMethod.Declaratives.Count > 0);
            // The activation: its storage, its statements, its copy-out and its RETURNING delivery, in a try whose finally ends it.
            var activation = ImmutableArray.CreateBuilder<EmitStmt>();
            if (Ctx.Data.Configuration.Classification is { } cls)
                // The class's CHARACTER CLASSIFICATION, resolved at THIS method's activation (ISO §2023:12.3.6.4 GR8; §2023:14.6.6 GR2 —
                // a method is a runtime element) into a local the method's dispatch local function captures.
                activation.Add(ObjectComputerEmit.ClassificationLocal(tree, cls));
            // The temporaries the method's statements hold values in: this activation's own, so an activation a statement starts, of this method included, leaves them alone (§2023:9.3.4).
            activation.AddRange(fields.TemporaryLocals(m.Binding!.Temporaries));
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
                var formal = m.Binding!.Formals.FirstOrDefault(f => ReferenceEquals(f.Item, root));
                // ⛔ A FORMAL OCCUPIES ITS ARGUMENT'S STORAGE (ISO §2023:14.2.3 GR8: "If the argument is passed by reference, the
                // activated runtime element operates as if the formal parameter occupies the same storage area as the
                // argument", the method arm). A RESIDENT formal reads and writes through the argument's
                // carrier on every access (its local IS the carrier, OoFormal.Carrier); an AREA formal's description is laid
                // over the argument's own cell, so a second formal passed the same argument, the activating element's own
                // references and a callback all see every store at once. Only an argument with no cell area (BY CONTENT,
                // a BY VALUE formal, storage that is not a cell) gives an area formal a fresh cell, filled here from the
                // carrier and, BY REFERENCE, stored back at return.
                if (formal is { CarrierResident: true })
                {
                    var (rType, rInit) = fields.RootDeclNode(root);
                    var crossing = OoSignatureNodes.FormalCrossingType(root);
                    // An ACTIVE-CLASS formal crosses as the universal type and is viewed as the containing class — GR22 e) guarantees the invoker's class is that class or a
                    // subclass.
                    var adopt = OoIsActiveClassFormal(root)
                        ? CarrierView(b, rType, b.Convert(CarrierValue(formal), rType, ConversionKind.Reference),
                            StoreCarrier(formal, b.Convert(ViewParameters(b, rType).Written, crossing, ConversionKind.Reference)), overStorage: false)
                        : EmitTypeText.Same(rType, crossing) ? Carrier(formal)
                        // a formal this method stores in another form than it crosses in: its local views the argument's carrier through the conversion
                        : CarrierView(b, rType, NumericAs(root, CarrierValue(formal), rType),
                            StoreCarrier(formal, NumericAs(root, ViewParameters(b, rType).Written, crossing)), overStorage: false);
                    // An OMITTED formal (§2023:14.9.23.4 GR9) has no argument: its storage starts at its initial state,
                    // which an unchecked reference reads (GR10 leaves it undefined — the documented leniency).
                    activation.Add(RootLocal(b, LocalRootSegment.CarrierPointerTo(formal.Carrier, root, null),
                        b.Conditional(Omitted(formal), b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(rType), null, rInit), adopt),
                        $"LINKAGE formal {root.CobolName} — the argument's carrier, per-access (§2023:14.2.3 GR8)"));
                    continue;
                }
                if (formal is { IsArea: true })
                {
                    var (shape, fresh) = fields.AreaFormalShape(b, root);
                    var crossing = OoSignatureNodes.FormalCrossingType(root);
                    activation.Add(b.Commented(b.Do(b.Store(AreaPointer(formal), b.Convert(b.Call(RuntimeRefs.CobolArgAdapt.Area_CellPointer_Boolean_Int32_GroupAtomArray_Func_StorageCell, null,
                            formal.ByValue ? b.Constant(new NullableType(RuntimeRefs.Types.CellPointer), null) : Area(formal), Present(formal), b.Constant(Int, root.Class!.Width), shape, fresh),
                        RuntimeRefs.Types.ManagedPointer, ConversionKind.Reference, isImplicit: true))),
                        $"LINKAGE formal {root.CobolName} — laid over the argument's area (§2023:14.2.3 GR8)"));
                    // no area to share: the fresh cell takes the argument's value (§2023:14.2.3 GR9 / GR10) …
                    var filled = ImmutableArray.CreateBuilder<EmitStmt>();
                    filled.Add(MethodCellFormalStore(root, CarrierValue(formal)));
                    // …and, BY REFERENCE, records from then on the receiving references made through it, which a view
                    // over storage a store can grow takes back at return (ManagedPointer.Watch).
                    if (!formal.ByValue) filled.Add(b.Do(b.Call(RuntimeRefs.ManagedPointer_1.Watch.On(crossing), Carrier(formal), b.Load(AreaPointer(formal)))));
                    activation.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Present(formal), Fresh(formal)), b.Block(filled.ToImmutable())),
                        "no area to share: the fresh cell takes the argument's value (§2023:14.2.3 GR9 / GR10)"));
                    continue;
                }
                // A method Tier-B REDEFINES canonical's storage is its string backing, not the root struct (M2-OO-1h
                // step 3) — emit that as the local; a LINKAGE formal seeds it from the caller's image, width-normalized
                // to the class width (a wider redefiner needs the full backing — review D), else from the initializer.
                if (MethodBackingDecl(fields, root) is { } backing)
                {
                    activation.Add(RootLocal(b, LocalRootSegment.ForCharacters(backing.Local, null),
                        formal is null ? backing.Init : b.Conditional(Omitted(formal), backing.Init, StringStore(b, NumericAs(root, CarrierValue(formal), Str), b.Constant(Int, root.Class!.Width))),
                        $"LINKAGE Tier-B REDEFINES backing for {root.CobolName}"));
                    continue;
                }
                // A NON-canonical Tier-B member is a WINDOW over that backing, never a second storage — the same
                // skip ProgramEmitter's LOCAL-STORAGE loop makes (one rule, three loops). Without it a method-scoped view root
                // would declare its OWN local, splitting one §2023:13.18.44 storage area in two.
                // An ADDRESS-OF-taken LINKAGE formal (method arm): its storage is the per-activation
                // StorageCell ActivationPointerSeeds just re-seeded with the initial image (§2023:14.2.3 GR6 for the RETURNING
                // item and an omitted formal), so a PRESENT formal copies the argument into that cell — the same
                // boundary copy every other formal takes, into the one storage its ADDRESS OF names (§2023:8.4.3.11.4 GR1).
                if (root.Class is { Tier: RedefinesTier.StringCanonical, IsCellBacked: true } cellCls && ReferenceEquals(cellCls.Canonical, root))
                {
                    if (formal is not null)
                        activation.Add(b.Commented(b.If(Present(formal), b.Block(MethodCellFormalStore(root, CarrierValue(formal)))),
                            $"LINKAGE formal {root.CobolName} (BY REFERENCE copy-in to its addressable cell, §2023:14.2.3 GR8)"));
                    continue;
                }
                if (root.Class is { Tier: RedefinesTier.StringCanonical }) continue;
                var (type, init) = fields.RootDeclNode(root);
                var ownStorage = LocalRootSegment.ForField(ActivationLocalOf(root), root);   // the root's own storage
                if (formal is null && root is { IsAnyLength: true, Pic: { } anyPic })
                    // An ANY LENGTH RETURNING item starts as n repetitions of its picture symbol, n being the activator's
                    // receiver length (§2023:13.18.2.4 GR1b) — OoSignatureNodes's trailing parameter.
                    activation.Add(RootLocal(b, ownStorage, b.New(RuntimeRefs.String.New_Char_Int32, b.Constant(new PrimitiveType(Primitive.Char), ActivatedFormalEmitter.AnyLengthFillChar(anyPic)),
                            Parameter(parameterLocals.Length - 1)),
                        $"LINKAGE {root.CobolName} (ANY LENGTH RETURNING — n is the activator's, §2023:13.18.2.4 GR1 b))"));
                else if (formal is null)
                    activation.Add(RootLocal(b, ownStorage, init, $"LINKAGE {root.CobolName} (§2023:14.2.3 GR6)"));
                else if (root.IsGroup)
                {
                    // The image crossing: construct (arrays allocated), then distribute the caller's image
                    // through ⛔ THE ONE GROUP-IMAGE STORE (the capability-consulting store), never `FromImage` spelled directly: a method
                    // DECLARING a group with a POINTER leaf as a formal has no image codec, and a merely-DECLARED method must still compile.
                    activation.Add(RootLocal(b, ownStorage, init, $"LINKAGE formal {root.CobolName} (group — image crossing)"));
                    var rootPlace = MethodRootPlace(root);
                    var value = CarrierValue(formal);
                    // §2023:8.5.1.12's component carrier — the variable-length twin of the image distribution, through the SAME ONE channel; a bit / national group receives its
                    // ELEMENTARY value through the CALL boundary's ONE write (the twin of MethodBoundaryValue's arm); a strong group with no character image is rebuilt from its
                    // leaf vector.
                    var copyIn = OoVarGroupCarried(root) ? tree.Places.WriteVarGroupImage(rootPlace, value, "OO method LINKAGE formal copy-in of", formalStorage: true)
                        : root.IsAsIfElementary ? U.Call.BoundaryStore(rootPlace, value)
                        : ActivationCrossing.LeafCarried(root) ? tree.Places.WriteGroupLeaves(rootPlace, value)
                        : tree.Places.WriteFullGroupImage(rootPlace, value, "OO method LINKAGE formal copy-in");
                    activation.Add(b.If(Present(formal), b.Block(copyIn)));
                }
                else
                    // An ACTIVE-CLASS formal crosses as the universal type and is viewed as the containing class here — GR22 e) guarantees the invoker's class is that class or
                    // a subclass.
                    activation.Add(RootLocal(b, ownStorage,
                        b.Conditional(Omitted(formal), init, OoIsActiveClassFormal(root) ? b.Convert(CarrierValue(formal), type, ConversionKind.Reference)
                            : NumericAs(root, CarrierValue(formal), type)),
                        $"LINKAGE formal {root.CobolName} (BY REFERENCE copy-in; omitted → initial state)"));
            }
            foreach (var root in m.Binding!.LocalRoots)
            {
                if (root.IsAliasView) continue;   // Tier-A view → no local (review C)
                if (MethodBackingDecl(fields, root) is { } backing)   // Tier-B canonical → the string backing local (M2-OO-1h step 3)
                {
                    activation.Add(RootLocal(b, LocalRootSegment.ForCharacters(backing.Local, null), backing.Init,
                        $"LOCAL-STORAGE Tier-B REDEFINES backing for {root.CobolName} (§2023:8.6.4)"));
                    continue;
                }
                if (root.Class is { Tier: RedefinesTier.StringCanonical }) continue;   // a view — a window over the backing, no local
                activation.Add(RootLocal(b, LocalRootSegment.ForField(ActivationLocalOf(root), root), fields.RootDeclNode(root).Init,
                    $"LOCAL-STORAGE {root.CobolName} — re-initialized each activation (§2023:8.6.4)"));
            }
            Ctx.ActivationLocalRoots = savedActivationRoots;
            // A method LOCAL/LINKAGE table's INDEXED BY cell is a per-activation local (§2023:8.6.4; M2-OO-1h step 4) —
            // the method's own cell (§2023:11.7.4 GR5), reset to 1 each activation, never the shared class index field.
            foreach (var root in m.Binding!.LocalRoots.Concat(m.Binding!.LinkageRoots))
                foreach (var idx in IndexDeclaration.Under(root))
                {
                    var cell = b.NewLocal(idx.Cell, Long);
                    tree.Places.Declare(new IndexCellLocal(idx.Cell), cell);
                    activation.Add(b.Commented(b.LocalDecl(cell, b.Constant(Long, 1L)), $"INDEX-NAME {idx.Name} (LOCAL/LINKAGE table cell, §2023:8.6.4)"));
                }
            // ⛔ THE METHOD IS ITS OWN SELECTION SCOPE (design SSOT §9.10). §2023:14.9.49.4 GR3 selects
            // over "the USE statements in the source element" and GR4 a) makes that the element containing the
            // raising statement — this method. So the per-unit selection state is set to THIS method's for the
            // duration of its body and restored after: its USE declaratives (§2023:14.2.2 SR10 admits them in a method
            // definition) and/or its Format-3 PERFORM handlers (whose pc-ranges were appended to the class pc space;
            // F3HandlerBasePc is the CLASS handler base, HandlerUseId = DeclCount + (pc − base)). A method with
            // neither keeps no selection machinery.
            var mDecls = boundMethod.Declaratives;
            bool methodF3 = m.Binding!.HandlerCount > 0;
            bool methodSelects = methodF3 || mDecls.Count > 0;
            // BY REFERENCE copy-out (§2023:14.2.3 GR8). A Tier-B REDEFINES canonical's storage IS its string backing (a
            // width-correct image), not the suppressed root struct — MethodBoundaryValue reads that.
            var copyOut = new List<EmitStmt>();
            foreach (var f in m.Binding!.Formals)
            {
                // A BY VALUE formal is a detached copy: "stores must never reach the caller" (§2023:14.2.3 GR10), so there is
                // no copy-out — the activator's slot is a temporary it discards. A RESIDENT formal has
                // nothing to copy: every store already went through the argument's carrier.
                if (f.ByValue || f.CarrierResident) continue;
                // An AREA formal laid over its argument's own cell has no copy; one that took a fresh cell stores it back.
                // No copy-out for an omitted formal: there is no argument, and the caller's slot is a placeholder.
                copyOut.Add(f.IsArea
                    ? b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Present(f), Fresh(f)), b.Block(StoreCarrier(f, MethodCellFormalLoad(f.Item)))),
                        "BY REFERENCE store-back of a fresh area (§2023:14.2.3 GR8)")
                    : b.Commented(b.If(Present(f), b.Block(StoreCarrier(f, MethodBoundaryValue(fields, f.Item, "OO method BY REFERENCE copy-out")))),
                        "BY REFERENCE copy-out of a formal whose area no cell carries (see DataBinder.CellCanCarry)"));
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
                // the method's cached LINAGE readers are its locals, declared before the local functions that capture them (CS0841)
                int linageReadersAt = activation.Count;
                U.SeqIo.Registration.EnterMethodLinageReaders();
                U.ClauseSubscripts.EnterMethod();   // a clause operand's evaluated subscript is a local function of the method
                // the selection machinery's local functions and __MDispatch, in order
                activation.AddRange(U.ReportWriter.EmitMethodBeforeReportingSelectors(mDecls));
                if (methodSelects)
                    // The ONE selection-machinery emitter, as LOCAL FUNCTIONS of this method (they call the local
                    // __MDispatch and capture the method's data). __useActive is sized to the declaratives plus the
                    // CLASS total handler count (the ONE HandlerUseId formula). ⛔ EMITTED BEFORE __MDispatch, as a
                    // program's machinery is emitted before its __Dispatch: the guard array is a LOCAL here, and C#
                    // refuses a local function body that names a local declared after it (CS0841) — a format 1 SORT
                    // in the method's body registers it for §2023:14.9.40.4 GR17 (EcEmitter.SortUseScope).
                    // The local functions themselves may reference __MDispatch before its declaration.
                    activation.AddRange(U.Dispatch.EmitMethodUseMachinery(mDecls,
                        methodF3 && bound.F3HandlerBasePc is int cb ? bound.Paragraphs.Count - cb : 0,
                        hasIoChecked: methodIoChecked, hasF3Perform: methodF3, new DispatchEmitter.LocalUse(b, mdispatch)));
                var dispatchBody = methodF3
                    ? U.Dispatch.EmitDispatchMethod(bound, b, m.Binding!.DeclStartPc, m.Binding!.EndPc, inMethod: true,
                        m.Binding!.HandlerStartPc, m.Binding!.HandlerStartPc + m.Binding!.HandlerCount - 1, mdispatch)
                    : U.Dispatch.EmitDispatchMethod(bound, b, m.Binding!.DeclStartPc, m.Binding!.EndPc, inMethod: true, dispatchFunction: mdispatch);
                activation.InsertRange(linageReadersAt, U.SeqIo.Registration.TakeMethodLinageReaders(b));
                activation.AddRange(U.ClauseSubscripts.TakeMethodFunctions(b));   // after every local they read (CS0841)
                // int __MDispatch(int __startPc, int __exitPc, bool __direct = false): the default serves a call that states no direct return (__RunUse's)
                activation.Add(b.LocalFunctionDecl(mdispatch,
                    [
                        b.Stamp(new ParameterDecl("__startPc", Int, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__exitPc", Int, Nullability.Oblivious, null)),
                        b.Stamp(new ParameterDecl(DispatchState.DirectParam, Bool, Nullability.Oblivious, b.Constant(Bool, false))),
                    ], dispatchBody));
                dispatch.BeforeReportingSelectors.Clear();   // the selectors are this method's locals — no other unit's statement may name them
                // The ACTIVATION boundary's checking scope (the INVOKE twin of ProgramTable.CallProgram):
                // the method's statements are its own source text (§2023:7.3.25.4 GR6), so they start from all-off whatever
                // guard the INVOKE ran under, and the activator's flags come back on return. Taken HERE, after
                // __CobolInvoke's §2023:14.9.23.4 GR7c check has read the activator's EC-OO-UNIVERSAL half.
                var baseline = b.NewLocal("__ckM", RuntimeRefs.Types.CheckingFlags);
                activation.Add(b.Commented(EcEmitter.PushedBaseline(b, baseline), "the method's checking baseline (§2023:7.3.25.4 GR6)"));
                EmitStmt Restore() => EcEmitter.RestoredChecking(b, baseline);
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
                    activation.Add(b.Commented(b.Try(b.Block(Run(), Ended()),
                        [
                            b.Catch(RuntimeRefs.Types.MethodReturn, null, null, b.Block(Ended())),
                            // the filter declines (never runs): the signal goes on
                            b.Catch(RuntimeRefs.Types.SortTerminationSignal, null,
                                b.Call(RuntimeRefs.SortTerminationSignal.EndsActivation, null, b.AddressOf(b.LocalAt(ended))), b.Block(b.Rethrow())),
                        ],
                        b.Block(Restore(), b.If(b.Load(b.LocalAt(ended)), b.Block([.. copyOut])))), returnsHere, CommentPlacement.OwnLine));
                    copyOut.Clear();   // stored back above, whichever way the activation ended
                }
            }
            // The method's own OPTIONS govern its WHOLE body, not only its LOCAL-STORAGE initializers (ISO §2023:11.9.4 GR1: the
            // clauses of a method's OPTIONS paragraph apply to that source element): the renderers read the
            // arithmetic mode and the intermediate rounding from the emitter's scoped override while the dispatch above
            // renders the statements. An emission error abandons the whole compile, so no finally is owed.
            methodOptions?.Dispose();
            // A method with no statements to run has no dispatch, so its copy-out is the plain store-back here.
            activation.AddRange(copyOut);
            // RETURNING (§2023:14.9.23.4 GR8) — a Tier-B REDEFINES canonical returns its string backing, as above. A method whose C# return type is not its RETURNING item's
            // crossing type (an object reference of an overriding method, OoSignatureNodes.ReturnProjection) converts at the return.
            if (m.Binding!.Returning is { } r)
            {
                var result = MethodBoundaryValue(fields, r, "OO method RETURNING delivery");
                var projected = OoSignatureNodes.ReturnProjection(m);
                activation.Add(b.Commented(b.Return(EmitTypeText.Same(projected, OoSignatureNodes.CrossingType(r)) ? result : b.Convert(result, projected, ConversionKind.Reference)),
                    "the invocation result (§2023:14.9.23.4 GR8)"));
            }
            // The activation's finally covers every exit — the RETURNING `return` above, a GOBACK's return (direct, or MethodReturn), and an
            // exception propagating to the invoker — or the stack leaks a frame and every later MODULE-NAME reads one element too deep.
            // This activation's cells end BEFORE the activator's are restored (§2023:8.6.4 / §2023:8.6.5): a pointer
            // taken into the method's LOCAL-STORAGE is not a valid address once the method returns.
            var ending = ImmutableArray.CreateBuilder<EmitStmt>();
            ending.AddRange(ptrExit);
            ending.Add(b.Do(b.Call(RuntimeRefs.ModuleStack.Pop, Stack())));
            // the activation's locals a view or a selector reads are captured variables of its scope (Closures.Convert), as C# captures them
            body.Add(b.Commented(b.Try(b.Block(Closures.Convert(b, activation.ToImmutable())), [], b.Block(ending.ToImmutable())),
                "§2023:15.65.4 — the activation ends with the method, and its frame's facts with it (kb/Work PB6294)", CommentPlacement.OwnLine));
            return Declared(b, parameters, b.Block(Closures.Body(b, parameterLocals, body.ToImmutable())));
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

    /// <summary>The trailing parameter that carries the INVOKE receiver's length to an ANY LENGTH RETURNING item
    /// (<see cref="OoSignatureNodes"/>; ISO §2023:13.18.2.4 GR1b).</summary>
    internal const string RetLenParam = "__retLen";

    /// <summary>True when the method's RETURNING item is described with ANY LENGTH — the one test that adds
    /// <see cref="RetLenParam"/> to the signature, the typed INVOKE, the covariant adapter and the seed.</summary>
    internal static bool OoReturnsAnyLength(OoMethodSymbol m) => m.Binding!.Returning is { IsAnyLength: true };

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
    public TypeDecl EmitInterfaceUnit(OoInterfaceSymbol iface)
    {
        var data = ifaceData[iface];
        // Interface units emit no statements, so the per-unit resolver is never consulted — and none can
        // exist: interfaces emit FIRST, before any program/class unit begins.
        program.BeginUnit(data, null!, container: null, ElementEmissionScope.None, selfType: iface.ClrName);
        var b = Ctx.Tree!.Builder;
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var record = ifaceRecords.GetValueOrDefault(iface);
        var attributes = ImmutableArray.CreateBuilder<AttributeUse>();
        attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.UnitAttribute(expansions.KindOf(iface.ClrName, RepositoryUnitKind.Interface), iface.Name, iface.ExternalizedName, record)));
        if (record is not null)
            attributes.AddRange(RepositoryAttributes.TableAttributes(record).Concat(RepositoryAttributes.PropertyAttributes(record.Class!, factory: false))
                .Select(a => RepositoryAttributeNodes.Node(b, a)));
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        members.AddRange(new DataEmitter(Ctx).Emit());   // profiles + struct types only (LINKAGE roots are suppressed)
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
        return b.Stamp(new TypeDecl(iface.ClrName, TypeDeclKind.Interface, Visibility.Public, [.. iface.Inherits.Select(i => CarrierTypes.OfInterface(i.ClrName))],
            members.ToImmutable(), attributes.ToImmutable()));
    }

    /// <summary>True when an OO boundary item crosses as the §2023:8.5.1.12 VARIABLE-LENGTH carrier — the THIRD
    /// crossing form, the exact twin of <see cref="ActivationCrossing.Of(Place)"/>'s variable-length arm at the CALL
    /// boundary. §2023:14.9.23.3 contains no prohibition on such an operand and §2023:14.8.2.2 / §2023:14.8.3.2 ADMIT it
    /// subject to compatibility, so an INVOKE crossing one is conforming source.</summary>
    internal static bool OoVarGroupCarried(DataItem item) => item.CurrentExtentImageCapable;

    /// <summary>True for a method formal described <c>USAGE OBJECT REFERENCE [FACTORY OF] ACTIVE-CLASS</c>.</summary>
    internal static bool OoIsActiveClassFormal(DataItem formal) =>
        formal.Pic is { Category: PicCategory.ObjectReference, ObjectRef: { IsActiveClass: true } };
}

/// <summary>One per-activation data-pointer seed (<see cref="OoEmitter.ActivationPointerSeeds"/>): the member <paramref name="Member"/> an activation starts afresh, the value
/// <paramref name="Fresh"/> it starts from, and the statement <paramref name="End"/> that ends the activation's life of a cell (none for a BASED pointer).</summary>
internal sealed record ActivationPointerSeed(FieldRef Member, EmitExpr Fresh, EmitStmt? End)
{
    /// <summary>The place of the member <paramref name="member"/> of the type being built: a static field, or the instance's.</summary>
    public static EmitPlace At(EmitBuilder b, FieldRef member) => b.FieldAt(member.IsStatic ? null : b.Load(b.ThisAt(member.DeclaringType)), member);

    /// <summary>The place of <see cref="Member"/>.</summary>
    public EmitPlace At(EmitBuilder b) => At(b, Member);

    /// <summary>⛔ THE ONE SAVE AND RESTORE OF PER-ACTIVATION CELLS HELD BY MEMBERS OF A SHARED OBJECT (a method's activation; a clause operand's evaluation,
    /// <c>ClauseSubscriptMembers</c>): on entry each member's value is saved in a local and the member starts afresh, and on exit — a <c>finally</c> of what runs between —
    /// this activation's cell ends and the member is the activator's again.</summary>
    public static (ImmutableArray<EmitStmt> Entry, ImmutableArray<EmitStmt> Exit) Around(EmitBuilder b, IReadOnlyList<ActivationPointerSeed> seeds)
    {
        var entry = ImmutableArray.CreateBuilder<EmitStmt>();
        var exit = ImmutableArray.CreateBuilder<EmitStmt>();
        for (int i = 0; i < seeds.Count; i++)
        {
            var seed = seeds[i];
            var saved = b.NewLocal($"__ptrSv{i}", seed.Member.Type);
            entry.Add(b.Commented(b.LocalDecl(saved, b.Load(seed.At(b))), "the activator's data-pointer storage, restored at the exit (ISO §2023:8.6.4)"));
            entry.Add(b.Commented(b.Do(b.Store(seed.At(b), seed.Fresh)), "per-activation data-pointer storage (ISO §2023:8.6.4)"));
            if (seed.End is { } end) exit.Add(end);
            exit.Add(b.Do(b.Store(seed.At(b), b.Load(b.LocalAt(saved)))));
        }
        return (entry.ToImmutable(), exit.ToImmutable());
    }
}
