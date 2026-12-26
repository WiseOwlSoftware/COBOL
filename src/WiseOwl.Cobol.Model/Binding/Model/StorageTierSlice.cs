// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The STORAGE-TIER facts of ONE bound unit (ISO §2023:13.5.4 GR1 static data, §2023:14.6.2.3.2 initial state, §2023:13.18.5 BASED and
/// ADDRESS OF; docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1)): the four STATIC channels that
/// say which emitted members are ONE copy in a run unit, and the cell backings and bridges the pointer pass forces. A value
/// slice of <c>DataBindState</c> with two producers, each in its own phase and neither reading the other's output
/// before it is done: <c>PtrBindBasedAndAddressablesPass</c> (the BASED bridges, the ADDRESS-OF cell claims) and
/// <c>RouteStaticUnitStoragePass</c> (the static channels, which read the claims so a claimed class is routed once).
/// Its one LATE writer is <see cref="ClaimTemporaryCell"/>: the cell of a user-defined function's result temporary, minted by
/// the PROCEDURE binders, so the slice is frozen only when they are done.
/// </summary>
public sealed class StorageTierSlice
{
    private readonly HashSet<string> _staticRootFields = new(StringComparer.Ordinal);
    private readonly HashSet<string> _staticBasedBridgeAddrs = new(StringComparer.Ordinal);
    private readonly HashSet<string> _staticAddressableCells = new(StringComparer.Ordinal);
    private readonly HashSet<string> _staticIndexCells = new(StringComparer.Ordinal);
    private readonly List<(string CellField, DataItem Canonical, int Width)> _addressableBackings = [];
    private readonly List<(string CellProp, string AddrField, int Positions)> _basedBridges = [];
    private readonly Dictionary<RedefinesClass, string> _addressableCellOf = [];

    /// <summary>The STATIC-field channel: every emitted root field name whose storage is ONE copy in a run unit (§2023:8.6.4) — a field of the unit's static storage
    /// object (<c>StaticStorage</c>). ONE producer: a RECURSIVE-and-not-INITIAL unit's (incl.
    /// every FUNCTION's, §2023:8.6.6) WORKING-STORAGE roots + Tier-B backings (<c>RouteStaticUnitStoragePass.Run</c> —
    /// §2023:13.5.4 GR1 static data, ONE last-used copy across all activations, §2023:14.6.2.3.3). A method has no WORKING-STORAGE to put
    /// here (§2023:13.5.3 SR1).</summary>
    public IReadOnlySet<string> StaticRootFields => _staticRootFields;

    /// <summary>The BASED bridge address fields of a RECURSIVE unit's static WORKING-STORAGE (§2023:14.6.2.3.2
    /// action 5): the `__addr_X` field is in the static storage, whose reset sets it back to NULL.</summary>
    public IReadOnlySet<string> StaticBasedBridgeAddrs => _staticBasedBridgeAddrs;

    /// <summary>The ADDRESS-OF cell fields of a RECURSIVE unit's static WORKING-STORAGE: the record's
    /// <c>StorageCell</c> — its ONE storage, which <c>ManagedPointer.At</c> aliases — is in the static storage (§2023:13.5.4 GR1: one copy
    /// shared by every activation), whose reset re-seeds it IN PLACE (§2023:14.6.2.3.2 action 2).</summary>
    public IReadOnlySet<string> StaticAddressableCells => _staticAddressableCells;

    /// <summary>The STATIC index-cell channel — INDEXED BY cells that are <c>long</c> fields of the static storage because their
    /// table's storage is static: a RECURSIVE unit's WS table cells (<c>RouteStaticUnitStoragePass.Run</c> — the cell
    /// rides its table's §2023:13.5.4 GR1 static storage; these DO also appear in <c>IndexNames</c>, so the
    /// emitter's instance-cell loop consults this set). A method table's cell is instead a per-activation
    /// method local, emitted in <c>OoEmitMethod</c>, and never appears here.</summary>
    public IReadOnlySet<string> StaticIndexCells => _staticIndexCells;

    /// <summary>⛔ THE ONE QUESTION "IS THIS MEMBER IN THE UNIT'S STATIC STORAGE?" — true when <paramref name="csMember"/> is on any of the four
    /// static channels (<see cref="StaticRootFields"/>, <see cref="StaticBasedBridgeAddrs"/>, <see cref="StaticAddressableCells"/>,
    /// <see cref="StaticIndexCells"/>): ONE copy in a run unit (§2023:8.6.4, §2023:13.5.4 GR1), reached through the storage object the unit's
    /// instance holds. A member computed from one (a BASED item's dereferencing cell) is the instance's. A contained program's reference to a container's member asks it, through
    /// <see cref="AnchorOf"/>, so a container with static working-storage composes with its containees' GLOBAL bridges.
    /// A new static channel joins THIS predicate and nothing else.</summary>
    public bool IsStaticMember(string csMember) =>
        _staticRootFields.Contains(csMember) || _staticBasedBridgeAddrs.Contains(csMember)
        || _staticAddressableCells.Contains(csMember) || _staticIndexCells.Contains(csMember);

    /// <summary>⛔ THE ONE ANCHOR OF A CONTAINER MEMBER: how a program <paramref name="depth"/>
    /// containment levels INSIDE the unit this slice belongs to reaches that unit's member <paramref name="csMember"/> —
    /// through the chain of containing instances, and from the last of them its static storage for a static item
    /// (<see cref="IsStaticMember"/>).
    /// Every place a contained program reaches into a container's data asks here: the GLOBAL bridges
    /// (<c>LinkageBinder.GlobalBridgesOf</c>, through <c>InheritStep.Merge</c>). The answer is structure, which each backend states.</summary>
    public ContainerAnchor AnchorOf(string csMember, int depth) =>
        IsStaticMember(csMember) ? new ContainerAnchor.Static(depth) : new ContainerAnchor.Instance(depth);

    /// <summary>True when any static channel holds a member: the data half of <see cref="DataBindResult.HasStaticStorage"/>, which
    /// adds the unit-scoped file-registration guard and the screen attributes.</summary>
    public bool HasStaticMembers =>
        _staticRootFields.Count > 0 || _staticBasedBridgeAddrs.Count > 0 || _staticAddressableCells.Count > 0 || _staticIndexCells.Count > 0;

    /// <summary>The per-instance cells the emitter renders for ADDRESS-OF-taken records:
    /// <c>private readonly StorageCell {CellField} = «ImageInitializer.NewCell(Canonical, Width)»;</c>. The seed honors the record's VALUE clauses exactly like
    /// the Tier-B stored-backing initializer (the emitter composes both through the ONE <c>ImageInitializer.AreaImage</c> — the
    /// based_pointer first-run lesson: a default image loses VALUE).</summary>
    public IReadOnlyList<(string CellField, DataItem Canonical, int Width)> AddressableBackings => _addressableBackings;

    /// <summary>The BASED bridges the emitter renders: the implicit data-address pointer field
    /// (<c>private ManagedPointer {AddrField} = ManagedPointer.Null;</c> — initially NULL, §2023:13.18.5.4 GR2) + the deref bridge
    /// (<c>private StorageCell {CellProp} =&gt; CobolPtr.Deref({AddrField}, {Positions});</c> — GR3/GR4 loud at every
    /// reference), with the positions of storage the address must have for the description to stand there.</summary>
    public IReadOnlyList<(string CellProp, string AddrField, int Positions)> BasedBridges => _basedBridges;

    /// <summary>ADDRESS-OF-forced classes → their cell FIELD name (the emitter's <c>ManagedPointer.At({cell}, {offset})</c>
    /// source; bind-time validation checks membership).</summary>
    public IReadOnlyDictionary<RedefinesClass, string> AddressableCellOf => _addressableCellOf;

    internal void AddStaticRootField(string csMember) => _staticRootFields.Add(csMember);
    internal void AddStaticBasedBridgeAddr(string csMember) => _staticBasedBridgeAddrs.Add(csMember);
    internal void AddStaticAddressableCell(string csMember) => _staticAddressableCells.Add(csMember);
    internal void AddStaticIndexCell(string csMember) => _staticIndexCells.Add(csMember);

    /// <summary>Record the BASED bridge of <paramref name="cls"/> the emitter renders. The address must have one position of storage (none for a description of no
    /// position), and each reference is judged by the positions it takes; a description with components of no fixed position, dynamic-length items and dynamic-capacity
    /// tables, needs its whole fixed run, since a reference to such a component takes no position that could be judged.</summary>
    internal void AddBasedBridge(RedefinesClass cls, string addrField) =>
        _basedBridges.Add((cls.BackingCellClrName, addrField, cls.Members.Any(RecordLayout.IsVariableLengthRecord) ? cls.Width : Math.Min(cls.Width, 1)));

    /// <summary>Record a forced class's per-instance cell. ⛔ THE CLASS NAMES ITS OWN CELL: the field is
    /// <see cref="RedefinesClass.BackingCellClrName"/>, the ONE name every cell surface uses and
    /// <c>PlaceBuilder.BuildCellPath</c> resolves, so a place builder reaches the cell to address the area's MANAGED SLOTS.</summary>
    internal void ClaimAddressableCell(RedefinesClass cls) => Claim(cls);

    /// <summary>⛔ THE LATE DOOR: record the cell of a compiler temporary a PROCEDURE binder minted
    /// (<c>DataBinder.ClaimTemporarySlotCarriedCell</c>) after the claims of
    /// <c>PtrBindBasedAndAddressablesPass</c> were made and <c>RouteStaticUnitStoragePass</c> routed the static
    /// channels. A temporary is per-activation and never static, so it joins <see cref="AddressableBackings"/> and
    /// <see cref="AddressableCellOf"/> without a channel; the slice is complete only when the procedure binders are done (the
    /// group tail, when <c>DataBindResult</c> is built).</summary>
    internal void ClaimTemporaryCell(RedefinesClass cls) => Claim(cls);

    private void Claim(RedefinesClass cls)
    {
        string cell = cls.BackingCellClrName;
        _addressableCellOf[cls] = cell;
        _addressableBackings.Add((cell, cls.Canonical, cls.Width));
    }
}
