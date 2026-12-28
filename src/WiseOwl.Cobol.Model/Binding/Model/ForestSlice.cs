// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The type forest of one bound unit (ISO §2023:8.4.6.2.1 GR3): the roots of its WORKING-STORAGE, LOCAL-STORAGE and the rest of the
/// forest, the element's own index declarations and type declarations in source order, and the inheritance tier of each GLOBAL item a
/// container offered. It holds no name table: every name of the element (its data-names, condition-names, index-names, type-names,
/// CAPACITY registers and screen-names) is keyed by <c>SymbolTable</c>, the one store of names.
/// A value slice of <c>DataBindState</c>: its one writer is the data binder's declaration walk
/// (<c>BindEntries</c>, the roots and the declarations) and its inheritance of a container's GLOBAL subtree, plus the one late door
/// <see cref="AddTemporaryRoot"/> that the procedure binders' compiler temporaries use; everyone else reads the
/// read-only views below.
/// <para>A model-layer value: it names no binder type, so <see cref="DataBindResult"/> hands it to a backend as it is. It has no gated read: the CAPACITY registers' <c>PassPhase.CapacityRegistersMinted</c> watermark gate is the symbol
/// table's (<c>CapacityRegisterNames.CapacityRegisterNamed</c>).</para>
/// </summary>
public sealed class ForestSlice
{
    private readonly List<DataItem> _roots = [];
    private readonly List<DataItem> _workingStorageRoots = [];
    private readonly List<DataItem> _localStorageRoots = [];
    private Dictionary<DataItem, int> _globalRecordLevels = new(ReferenceEqualityComparer.Instance);
    private int _level;
    private bool _offered;
    private readonly List<DataItem> _typeDeclarations = [];

    /// <summary>The top-level (01/77) items, in source order: WORKING-STORAGE, the FILE records and the compiler
    /// temporaries share it (<see cref="WorkingStorageRoots"/> and <see cref="LocalStorageRoots"/> are the section subsets).</summary>
    public IReadOnlyList<DataItem> Roots => _roots;

    /// <summary>The unit's WORKING-STORAGE SECTION roots, in source order: the subset of <see cref="Roots"/> whose storage
    /// class is decided by §2023:13.5.4 (static/initial data), captured at bind so the static-WS routing
    /// (<c>RouteStaticUnitStoragePass.Run</c>) and the emitter's reset of the static storage never guess from the mixed
    /// forest (FILE records and compiler temps share <see cref="Roots"/>). The one walk that reset is emitted from; each
    /// arm there is gated on the static-channel membership, so an automatic-storage root in this list contributes nothing.</summary>
    public IReadOnlyList<DataItem> WorkingStorageRoots => _workingStorageRoots;

    /// <summary>The unit's LOCAL-STORAGE SECTION roots, in source order (ISO §2023:13.6, automatic data, §2023:13.6.4 GR1). Emitted as
    /// ordinary instance fields: for an INITIAL or RECURSIVE unit the fresh instance per activation is the §2023:14.6.2.3.2
    /// per-activation initial state; for a cached-singleton unit the emitted <c>Call</c> entry re-initializes them
    /// (ProgramEmitter), automatic data is in initial state on every activation regardless of the unit's attributes.</summary>
    public IReadOnlyList<DataItem> LocalStorageRoots => _localStorageRoots;

    /// <summary>The index-name declarations this source element makes, in declaration order: every INDEXED BY of
    /// its own data division, each with its own <c>long</c> cell (1-based occurrence numbers), the cells it emits.
    /// The index-names, its own and the GLOBAL tables' of every containing program (§2023:8.4.6.2.3), are the symbol table's
    /// (<c>IndexNames.DeclareIndex</c>, which adds each own declaration here); a reference resolves through it, counted, never
    /// keyed by spelling alone.</summary>
    public IReadOnlyList<IndexDeclaration> OwnIndexes => _ownIndexes;
    private readonly List<IndexDeclaration> _ownIndexes = [];


    /// <summary>This source element's own TYPEDEF type declarations, in source order (ISO §2023:13.18.58): each the
    /// template root <see cref="DataItem"/>. A method's declarations are its own source element's
    /// (<see cref="OoMethodDataScope.TypeDeclarations"/>), and <c>DataForests.AllTypeDecls</c> walks both. Their
    /// type-names are the symbol table's (<c>TypeNames.DeclareType</c>, which adds each here).
    /// The template is built by <c>BindEntries</c> but kept off <see cref="Roots"/> and the symbol table's data-names (it
    /// allocates no storage; its subordinate names are not globally referenceable, GR1/GR2). A <c>TYPE IS type-name</c> reference
    /// clones this subtree into the referencing entry in the post-build <c>ExpandTypesPass.Run</c> pass, which runs before
    /// every resolution pass, so each sees the clone.</summary>
    public IReadOnlyList<DataItem> TypeDeclarations => _typeDeclarations;

    // ── The inheritance tier ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>How many containment levels out <paramref name="item"/> is declared: 0 for an item this source element
    /// declares (or any item of a unit that inherits nothing), n for a GLOBAL item of its n-th container. The nesting
    /// distance of every inherited GLOBAL declaration: the tier ISO §2023:8.4.6.2.1 GR3 selects on. It is read from the
    /// record the item belongs to: a program notes the containment level of each GLOBAL record and type declaration it
    /// offers (<see cref="OfferGlobalRecords"/>), once, in the one table of its run of nested programs, and the distance is
    /// what this element's level is above it.</summary>
    public int DeclaringDepth(DataItem item) =>
        InheritsGlobalData && _globalRecordLevels.TryGetValue(item.Root, out int level) ? _level - level : 0;

    /// <summary>True when this unit inherits any container's global data: the only case in which a candidate set can span
    /// tiers, so the nearest-tier filter is free for every other unit.</summary>
    public bool InheritsGlobalData { get; private set; }



    // ── The writers (internal: the data binder's declaration walk, its passes and its inheritance of a container's GLOBALs) ──

    /// <summary>Append a top-level item to the forest, in source order.</summary>
    internal void AddRoot(DataItem root) => _roots.Add(root);

    /// <summary>The late door: append the root of a compiler temporary (<see cref="DataItem.IsCompilerTemp"/>) a PROCEDURE
    /// binder minted (<c>CompilerTemps.Create</c>: a subscript, sending-value or function-result temporary, an ACCEPT or DISPLAY
    /// operand), after the declaration walk and every data pass. The temporary joins <see cref="Roots"/> and no name table (its
    /// name is never referenceable), and the slice is complete only when the procedure binders are done (the group tail, when
    /// <c>DataBindResult</c> is built). <c>CompilerTemps</c> is its one caller.</summary>
    internal void AddTemporaryRoot(DataItem temp) => _roots.Add(temp);

    /// <summary>Record the roots a WORKING-STORAGE SECTION bound.</summary>
    internal void AddWorkingStorageRoots(IEnumerable<DataItem> roots) => _workingStorageRoots.AddRange(roots);

    /// <summary>Record the roots a LOCAL-STORAGE SECTION bound.</summary>
    internal void AddLocalStorageRoots(IEnumerable<DataItem> roots) => _localStorageRoots.AddRange(roots);

    /// <summary>Append one INDEXED BY declaration of this element's own data division, in declaration order:
    /// <c>IndexNames.DeclareIndex</c>'s, once it has keyed the index-name.</summary>
    internal void AddOwnIndex(IndexDeclaration decl) => _ownIndexes.Add(decl);

    /// <summary>Append a TYPEDEF template of this element, in source order: <c>TypeNames.DeclareType</c>'s, once it has keyed the
    /// type-name.</summary>
    internal void AddTypeDeclaration(DataItem template) => _typeDeclarations.Add(template);

    /// <summary>Note the records and type declarations whose names this element offers to the programs it contains, at this element's containment level. The first contained program asks it;
    /// a later one adds nothing.</summary>
    internal void OfferGlobalRecords(IEnumerable<DataItem> records)
    {
        if (_offered) return;
        _offered = true;
        foreach (var record in records) _globalRecordLevels.TryAdd(record, _level);
    }

    /// <summary>This element is directly contained in the program of <paramref name="container"/>, whose GLOBAL records, and those of its containers, it can name (ISO §2023:13.18.27.4
    /// GR2: "may reference that name without describing it again").</summary>
    internal void ContainedIn(ForestSlice container)
    {
        _globalRecordLevels = container._globalRecordLevels;
        _level = container._level + 1;
        InheritsGlobalData = _globalRecordLevels.Count != 0;
    }
}
