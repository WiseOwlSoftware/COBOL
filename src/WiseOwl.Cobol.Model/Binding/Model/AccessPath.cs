// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The access direction of a subscripted OCCURS DYNAMIC element (data-model D9): a SENDING read (benign
/// scratch on out-of-range) vs a RECEIVING write (grows-and-seeds the table past its current capacity). A fixed
/// table ignores this — its <c>CobolTable.At</c> <c>ref T</c> serves both directions. It is resolved at RENDER time
/// (the backend picks the accessor from whether it is reading or writing), NOT baked into the segment.</summary>
public enum AccessDir { Sending, Receiving }

/// <summary>
/// A structural access path to a storage location (P7 Step 11 — structural <see cref="Place"/>): an ordered chain of
/// <see cref="AccessSegment"/>s the BACKEND renders to a C# lvalue expression (a field chain, table accessors), so a
/// <see cref="MemberPlace"/>/<see cref="RedefViewPlace"/>/<see cref="CapacityRegisterPlace"/> carries STRUCTURE, not
/// C# text. A table segment's subscript INDEX is a typed <see cref="Position"/> (
/// DESIGN-binder-bound-tree.md §3.9). The nodes are built by <c>Lowering.Roslyn.PlaceTree.PathPlace</c>.
/// </summary>
[OperandModel]
public sealed record AccessPath(IReadOnlyList<AccessSegment> Segments)
{
    /// <summary>Extend the path with one trailing segment (used by the cursor walks in the binder).</summary>
    public AccessPath Add(AccessSegment seg) => new([.. Segments, seg]);

    /// <summary>True when any segment evaluates a subscript (a table access) — the structural replacement for the
    /// former <c>path.Contains("CobolTable.At(")</c> string-sniff (CORRESPONDING ref-vs-value anchoring).</summary>
    public bool HasIndex => Segments.Any(s => s is FixedTableSegment or DynTableSegment or CellTableSegment);
}

/// <summary>One step of an <see cref="AccessPath"/>. <see cref="Type"/> is the type of the storage the path designates AFTER the step (kb/Work PB6869): the field a
/// root or member names, the element a table step reaches, the value a carrier holds. A backend builds the typed access from it, so no printer decides what a step holds.</summary>
[OperandModel]
public closed record AccessSegment
{
    private readonly TypeSource _source;

    /// <summary>The type of the storage the path designates after the step. A step that stands for a data item reads it from the item's DECIDED storage each time it is
    /// asked: the procedure binder builds paths before <c>StorageFormPass</c> decides which numeric items are stored as their character image
    /// (<see cref="DataItem.StoreAsImage"/>), so a type fixed when the step is built would state the native carrier of an item whose field is its image (kb/Work PB6890).
    /// No <c>with</c> can change it.</summary>
    public StorageType Type => _source.Resolve();

    private protected AccessSegment(TypeSource source) => _source = source;

    /// <summary>The source of this step's type, for a step that stands for the same storage (<see cref="LocalRootSegment.HoistedFrom"/>).</summary>
    internal TypeSource Source => _source;

    /// <summary>Where a step's <see cref="Type"/> comes from: a type the step states itself (a backing, a cell), or one storage of a data item, read when asked: its whole
    /// field (<see cref="StorageType.OfField"/>), one occurrence of it (<see cref="StorageType.OfElement"/>), or a formal's carrier of one occurrence
    /// (<see cref="StorageType.CarrierPointer"/>). Closed, so <see cref="Resolve"/> names every kind.</summary>
    internal closed record TypeSource
    {
        /// <summary>A type the step states itself.</summary>
        public sealed record Fixed(StorageType Type) : TypeSource;

        /// <summary>The whole field of <paramref name="Item"/>.</summary>
        public sealed record FieldOf(DataItem Item) : TypeSource;

        /// <summary>One occurrence of <paramref name="Item"/>.</summary>
        public sealed record ElementOf(DataItem Item) : TypeSource;

        /// <summary>A formal's carrier of one occurrence of <paramref name="Item"/>.</summary>
        public sealed record CarrierPointerTo(DataItem Item) : TypeSource;

        /// <summary>The type the source states now.</summary>
        public StorageType Resolve() => this switch
        {
            Fixed f => f.Type,
            FieldOf f => StorageType.OfField(f.Item),
            ElementOf e => StorageType.OfElement(e.Item),
            CarrierPointerTo c => new StorageType.CarrierPointer(StorageType.OfElement(c.Item)),
        };
    }
}

/// <summary>⛔ THE ROOT OF AN ACCESS PATH, its first segment: storage named by an allocated CLR name
/// (<see cref="RootFieldSegment"/>) or a local of the generated method named by its identity
/// (<see cref="LocalRootSegment"/>). The two kinds
/// share what a root carries whichever storage it names: <paramref name="Guard"/> is non-null when the root is a FORMAL
/// PARAMETER's storage whose reference can raise its *-ARG-OMITTED condition, and the backend then
/// renders the root through the runtime guard. A path step that asks "is this a root" asks this type, so a third kind of
/// root is answered everywhere at once.</summary>
public closed record RootSegment : AccessSegment
{
    /// <summary>The guard of a formal's root that can raise its *-ARG-OMITTED condition, else null.</summary>
    public OmittedFormalGuard? Guard { get; init; }

    private protected RootSegment(TypeSource type, OmittedFormalGuard? guard) : base(type) => Guard = guard;
}

/// <summary>A root named by an allocated CLR name (DESIGN-backend-abstraction §1.1): a static or instance MEMBER of the
/// program class — a data item's storage, a Tier-B class's backing or cell, a program's formal carrier.
/// <paramref name="MemberClrName"/> is never an access expression and never the name of a local of the
/// generated method: a statement's local, a method's carrier and a METHOD's data root or Tier-B backing are each a
/// <see cref="LocalRootSegment"/>.
/// A containing program's member is the contained program's own by a GLOBAL bridge of the same name
/// (<see cref="CallBridge"/>, which carries the <see cref="ContainerAnchor"/> that says how the program reaches it), so a
/// root never names which program holds it.</summary>
public sealed record RootFieldSegment : RootSegment
{
    /// <summary>The CLR name of the program class's member that holds the storage.</summary>
    public string MemberClrName { get; }

    private RootFieldSegment(string memberClrName, TypeSource type, OmittedFormalGuard? guard) : base(type, guard) => MemberClrName = memberClrName;

    /// <summary>The member that holds <paramref name="item"/>'s whole field (<see cref="StorageType.OfField"/>).</summary>
    public static RootFieldSegment ForField(DataItem item, OmittedFormalGuard? guard) => new(item.ClrName, new TypeSource.FieldOf(item), guard);

    /// <summary>The program's carrier member of a carrier-resident formal <paramref name="item"/>: the pointer to one occurrence of it.</summary>
    public static RootFieldSegment CarrierPointerTo(FormalCarrier.Member carrier, DataItem item, OmittedFormalGuard? guard) =>
        new(carrier.MemberClrName, new TypeSource.CarrierPointerTo(item), guard);

    /// <summary>The member that holds a Tier-B class's character backing.</summary>
    public static RootFieldSegment ForArea(RedefinesClass cls, OmittedFormalGuard? guard) => new(cls.BackingClrName, new TypeSource.Fixed(new StorageType.Area()), guard);

    /// <summary>The member that holds a cell-backed area's <c>StorageCell</c>.</summary>
    public static RootFieldSegment ForCell(RedefinesClass cls, OmittedFormalGuard? guard) => new(cls.BackingCellClrName, new TypeSource.Fixed(new StorageType.Cell()), guard);
}

/// <summary>The storage a reference-type CARRIER designates: the step from a carrier-resident formal parameter's
/// <c>ManagedPointer&lt;T&gt;</c> carrier — the path's root, <see cref="DataItem.ResidentCarrier"/> — to the argument
/// storage it aliases on every access (ISO §2023:14.2.3 GR8: the activated element operates as if the formal parameter
/// occupies the same storage area as the argument). A structural step, so each backend lowers the access itself and
/// no name on the model holds the access text (DESIGN-backend-abstraction §1.3 L7).</summary>
public sealed record CarrierValueSegment : AccessSegment
{
    /// <summary>The storage a carrier-resident formal <paramref name="item"/> designates: one occurrence of it (<see cref="StorageType.OfElement"/>).</summary>
    public CarrierValueSegment(DataItem item) : this(new TypeSource.ElementOf(item)) { }

    private CarrierValueSegment(TypeSource type) : base(type) { }
}

/// <summary>The character-string BACKING of a CELL-BACKED area: the step from the area's <c>StorageCell</c> (the
/// accumulated path: the class's cell, or an element cell of a dynamic-capacity table) to the storage
/// the area's members are read from and written to. A structural step, so no model string spells the runtime cell's
/// member (DESIGN-backend-abstraction §1.3 L7). A view reads and stores its window through the cell itself
/// (<c>PlaceTree.AreaRead</c>, <c>PlaceTree.AreaWrite</c>), so the whole image this step names, <c>StorageCell.Ref</c>, is composed for no view.</summary>
public sealed record CellBackingSegment : AccessSegment
{
    /// <summary>The one instance: the step carries no data, and its storage is always the character string (<see cref="StorageType.Characters"/>).</summary>
    public static readonly CellBackingSegment Instance = new();
    private CellBackingSegment() : base(new TypeSource.Fixed(StorageType.Characters)) { }
}

/// <summary>⛔ HOW A CONTAINED PROGRAM REACHES A MEMBER OF A CONTAINING PROGRAM. ISO §2023:13.18.27.4 GR2: "A statement in a
/// program contained directly or indirectly within a program that describes a global name may reference that name
/// without describing it again" — the storage stays the container's. Decided once per member by
/// <c>BoundUnit.AnchorOf</c> and carried as structure on a GLOBAL bridge
/// (<c>CallBridge</c>), so no model string holds the access text (DESIGN-backend-abstraction §1.3
/// L7); each backend spells it.</summary>
public closed record ContainerAnchor
{
    private ContainerAnchor() { }

    /// <summary>An INSTANCE member of the <paramref name="Depth"/>-th containing program (1 = the directly containing
    /// one), reached through the chain of containing instances every contained program holds.</summary>
    public sealed record Instance(int Depth) : ContainerAnchor;

    /// <summary>A STATIC item of the <paramref name="Depth"/>-th containing program — a RECURSIVE unit's WORKING-STORAGE
    /// is "static data" (ISO §2023:13.5.4 GR1), one copy in the run unit — reached through the static storage object that
    /// program's instance holds.</summary>
    public sealed record Static(int Depth) : ContainerAnchor;
}

/// <summary>A root that is a LOCAL of the generated method, named by its identity, never its name
/// (<see cref="MethodLocal"/>; DESIGN-backend-abstraction §1.2, §1.3 L8): a CORRESPONDING
/// statement's hoisted group anchor (ISO §2023:14.7.6: "Any item identification associated with a corresponding pair of
/// operands is done at the start of the execution of the statement containing the CORRESPONDING phrase"), a METHOD's
/// carrier-resident formal's carrier (<see cref="FormalCarrier.Local"/>), a METHOD's level-1 data root
/// (<see cref="MethodDataLocal"/>, ISO §2023:8.6.4) and its Tier-B class backing (<see cref="MethodRedefinesBackingLocal"/>), and the backend's own cell locals (a hoisted cell, a recreated dynamic table's element cell). A local is never a containing program's member.</summary>
public sealed record LocalRootSegment : RootSegment
{
    /// <summary>The local of the generated method that holds the storage.</summary>
    public MethodLocal Local { get; }

    private LocalRootSegment(MethodLocal local, TypeSource type, OmittedFormalGuard? guard) : base(type, guard) => Local = local;

    /// <summary>A local that holds one occurrence of <paramref name="item"/> (its <see cref="StorageType.OfElement"/>).</summary>
    public static LocalRootSegment ForElement(MethodLocal local, DataItem item) => new(local, new TypeSource.ElementOf(item), null);

    /// <summary>A local that holds <paramref name="item"/>'s whole field (its <see cref="StorageType.OfField"/>: a table is an array).</summary>
    public static LocalRootSegment ForField(MethodLocal local, DataItem item, OmittedFormalGuard? guard = null) => new(local, new TypeSource.FieldOf(item), guard);

    /// <summary>A method's carrier local of a carrier-resident formal <paramref name="item"/>: the pointer to one occurrence of it.</summary>
    public static LocalRootSegment CarrierPointerTo(MethodLocal local, DataItem item, OmittedFormalGuard? guard) =>
        new(local, new TypeSource.CarrierPointerTo(item), guard);

    /// <summary>A local that holds a Tier-B class's character backing.</summary>
    public static LocalRootSegment ForArea(MethodLocal local, OmittedFormalGuard? guard) => new(local, new TypeSource.Fixed(new StorageType.Area()), guard);

    /// <summary>A backend-owned local that holds a <c>StorageCell</c>.</summary>
    public static LocalRootSegment ForCell(MethodLocal local) => new(local, new TypeSource.Fixed(new StorageType.Cell()), null);

    /// <summary>The same storage as <paramref name="root"/>, held in <paramref name="local"/> (a hoisted copy of the root): its type is the root's own, read from the same
    /// source, so no type is chosen.</summary>
    public static LocalRootSegment HoistedFrom(RootSegment root, MethodLocal local, OmittedFormalGuard? guard) => new(local, root.Source, guard);
}

/// <summary>A <c>.Member</c> access on the accumulated path: <paramref name="MemberClrName"/> is the CLR name of a
/// nested <c>record struct</c> member or a class's backing member, never a runtime type's member (a cell's backing is
/// a <see cref="CellBackingSegment"/>).</summary>
public sealed record MemberSegment : AccessSegment
{
    /// <summary>The CLR name of the member.</summary>
    public string MemberClrName { get; }

    private MemberSegment(string memberClrName, TypeSource type) : base(type) => MemberClrName = memberClrName;

    /// <summary>The member <paramref name="item"/> is, typed as its declared field: the ONE way a producer that has the item builds this step, so no producer states the item's type itself.</summary>
    public MemberSegment(DataItem item) : this(item.ClrName, new TypeSource.FieldOf(item)) { }

    /// <summary>A Tier-B class's character backing member.</summary>
    public static MemberSegment Backing(RedefinesClass cls) => new(cls.BackingClrName, new TypeSource.Fixed(new StorageType.Area()));
}

/// <summary>A FIXED OCCURS subscript — the accumulated path is wrapped in <c>CobolTable.At(path, index)</c>
/// (ISO §2023:8.4.2.3.4 GR2, benign out-of-range). <paramref name="OneBasedIndex"/> is the typed occurrence number.
/// <paramref name="Odo"/>, when present, is the level's OCCURS DEPENDING bound that the reference itself must test
/// (<see cref="OdoReferenceCheck"/>).</summary>
public sealed record FixedTableSegment : AccessSegment
{
    /// <summary>The typed occurrence number.</summary>
    public Position OneBasedIndex { get; init; }

    /// <summary>The OCCURS DEPENDING bound the reference itself tests, when attached.</summary>
    public OdoReferenceCheck? Odo { get; init; }

    /// <summary>The table's highest permissible occurrence number (§2023:8.4.2.3.4 GR2), which a test of the subscript with no access of the element compares with.</summary>
    public int Highest { get; init; }

    private FixedTableSegment(Position oneBasedIndex, TypeSource type, OdoReferenceCheck? odo) : base(type) => (OneBasedIndex, Odo) = (oneBasedIndex, odo);

    /// <summary>One occurrence of the table <paramref name="item"/>, typed as its element: the ONE way a producer that has the item builds this step.</summary>
    public FixedTableSegment(Position oneBasedIndex, DataItem item, OdoReferenceCheck? odo = null) : this(oneBasedIndex, new TypeSource.ElementOf(item), odo) =>
        Highest = item.Occurs ?? throw new InvalidOperationException($"'{item.DisplayName}' is no fixed table");
}

/// <summary>⛔ §2023:13.18.38.4 GR7 AT AN ELEMENT REFERENCE: "At the time the subject of entry is
/// referenced or any data item subordinate or superordinate to the subject of entry is referenced, the value of the
/// data item referenced by data-name-1 shall fall within the bounds from integer-1 through integer-2. If the value of
/// the data item does not fall within the specified bounds, the EC-BOUND-ODO exception condition is set to exist."
/// The SUPERORDINATE reference was already checked where a group's current extent is computed
/// (<c>CobolTable.OdoExtent</c>); a reference to the SUBJECT or to an item SUBORDINATE to it passes through this
/// table level's subscript, so the check rides the segment: <c>CobolTable.At(path, index, count, min, max)</c>.
/// Attached only when the compilation group can enable EC-BOUND-ODO at all (<see cref="CheckingReach.OdoReference"/>,
/// the zero-scaffolding invariant): where nothing enables it the raise could never fire and the reference renders as
/// before. <paramref name="Depending"/> is data-name-1's place, resolved in the referencing unit's context.</summary>
public sealed record OdoReferenceCheck(Place Depending, int MinOccurs, int MaxOccurs);

/// <summary>An OCCURS DYNAMIC subscript (§2023:8.5.1.9.2/.9.3, D9) — the accessor is direction-specific
/// (<c>RefSending</c> on a read, <c>RefReceiving</c> on a write), chosen at RENDER time from the operation.
/// <paramref name="OneBasedIndex"/> is the typed occurrence number.</summary>
public sealed record DynTableSegment : AccessSegment
{
    /// <summary>The typed occurrence number.</summary>
    public Position OneBasedIndex { get; init; }

    private DynTableSegment(Position oneBasedIndex, TypeSource type) : base(type) => OneBasedIndex = oneBasedIndex;

    /// <summary>One occurrence of the dynamic table <paramref name="item"/>, typed as its element: the ONE way a producer that has the item builds this step.</summary>
    public DynTableSegment(Position oneBasedIndex, DataItem item) : this(oneBasedIndex, new TypeSource.ElementOf(item)) { }

    /// <summary>One element cell of a cell-backed area's dynamic table.</summary>
    public static DynTableSegment OfCell(Position oneBasedIndex) => new(oneBasedIndex, new TypeSource.Fixed(new StorageType.Cell()));
}

/// <summary>A CELL-BACKED area's dynamic-capacity table (<see cref="CellComponents"/>): the
/// accumulated path is the area's <c>StorageCell</c> (or an element cell of an enclosing such table) and this step
/// reaches its component <paramref name="Ordinal"/> — <c>StorageCell.DynTableAt</c>, a <c>CobolDynTable</c> whose
/// occurrences are element cells. <paramref name="Ordinal"/> is the typed component ordinal (a
/// <see cref="PositionOffset"/> carrying a subscript term for each enclosing fixed table level). <paramref name="Min"/> and <paramref name="ElementWidth"/>
/// are the REFERENCING description's OCCURS facts — its FROM minimum and its element's storage width — which the
/// runtime asks the shared table to agree with (ISO §2023:14.6.13.2 GR6).</summary>
public sealed record CellTableSegment(Position Ordinal, int Min, int ElementWidth)
    : AccessSegment(new TypeSource.Fixed(new StorageType.DynTable(new StorageType.Cell())))
{
    /// <summary>The step to <paramref name="table"/>'s component at <paramref name="ordinal"/>, carrying the table's
    /// own description.</summary>
    public static CellTableSegment Of(DataItem table, Position ordinal) =>
        new(ordinal, table.OccursSpec?.InitialCap ?? 0, table.ByteWidth);
}
