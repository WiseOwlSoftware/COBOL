// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>What <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>
/// answers for a named OCCURS DYNAMIC CAPACITY register (§2023:13.18.38.3 SR30): the dynamic tables whose register carries the
/// name and that the reference's scope reaches, nearest declaring source element first (§2023:8.4.6.2.1 GR3). A TYPE or SAME AS copy
/// of one written entry reproduces its register (kb/Work PB2988), so the reference's qualifiers tell the copies apart; its funnel
/// (<c>ReferenceResolver.CapacityRegisterFor</c>) applies them and words the ambiguity, so it is no identification until the funnel
/// has one table, and listing step 7b records an occurrence only then (as for <see cref="ReportCandidates{T}"/>).</summary>
internal sealed record CapacityRegisterCandidates(IReadOnlyList<DataItem> Tables, IReadOnlyList<SymbolId> Ids) : ICandidateEntries;

public sealed partial class SymbolTable
{
    /// <summary>The named OCCURS DYNAMIC <c>CAPACITY IN data-name-3</c> registers this element sees, by name: a list of the owning
    /// dynamic tables per name, nearest declaring source element first (kb/Work PB1674). The register is implicitly defined at the
    /// OCCURS entry (§2023:13.18.38.3 SR30) and is no data item of the forest; it is reached only through this table. The register of
    /// a dynamic table in a GLOBAL record is subordinate to a global name, so it is a global name too (§2023:8.4.6.2.2), and a
    /// contained program inherits it with the rest of the record (<see cref="InheritGlobalItem"/>). This element's own registers are
    /// the tables at depth 0. A METHOD's own registers are its <see cref="MethodTier.CapacityRegisters"/> (kb/Work PB3165).</summary>
    private readonly Dictionary<CobolName, List<DataItem>> _capacityRegisters = [];

    /// <summary>⛔ THE ONE INSERT OF A CAPACITY REGISTER NAME: this element's own register (from <c>DynamicResolvePass</c>) and each
    /// container's GLOBAL one (from <see cref="InheritGlobalItem"/>, nearest container first), into <paramref name="method"/>'s own
    /// table when the dynamic table is a method's. ⛔ THE LIST IS KEPT IN NEAREST-DECLARING-ELEMENT ORDER BY THE INSERT, NOT BY THE
    /// ORDER OF THE CALLS (kb/Work PB1674; PB3766 review R2-1): the containers' names are inherited before this element's registers
    /// are minted, so a register goes after the last one at its own depth or nearer, the order <see cref="CapacityRegisterNamed"/>'s
    /// funnel reads (its first table is the nearest).</summary>
    internal void DeclareCapacityRegister(OoMethodDataScope? method, string name, DataItem table)
    {
        var registers = method is null ? _capacityRegisters : MethodTiers.Of(method).CapacityRegisters;
        if (!registers.TryGetValue(NameKeys.Key(name), out var tables)) registers[NameKeys.Key(name)] = tables = [];
        // The register's entry, made by the element that defines it, on its table's line (SR30: "as though implicitly defined at the
        // same level as the entry containing the OCCURS clause"); a container's GLOBAL register, inherited here, is the container's.
        if (table.OccursSpec?.CapacityRegister is { } register && !Entries.EntryOf(register).IsSet)
            Entries.Enter(NameClass.CapacityRegister, name, NameKeys.PositionOf(table.ReferenceSite.DeclaredAt), register);
        int depth = _data.State.Forest.DeclaringDepth(table);
        int at = tables.Count;
        while (at > 0 && _data.State.Forest.DeclaringDepth(tables[at - 1]) > depth) at--;
        tables.Insert(at, table);
    }

    /// <summary>§2023:13.18.38.3 SR30, "Data-name-3 shall not be defined elsewhere in the source element": whether a register named
    /// <paramref name="name"/> on <paramref name="table"/> duplicates a data-name of its source element (this element's own, or the
    /// method's when the table is a method's, kb/Work PB3165) or the register of another written entry. A container's GLOBAL name
    /// is defined in ANOTHER source element, which this element's declaration hides (§2023:8.4.6.2.1 GR3); kb/Work PB3766 review
    /// R2-1), and a TYPE or SAME AS copy of the same written entry reproduces the one register (kb/Work PB2988). Asked while the
    /// registers are still being minted, so it reads them with no watermark gate.</summary>
    internal bool DuplicatesCapacityRegister(OoMethodDataScope? method, string name, DataItem table)
    {
        var registers = method is null ? _capacityRegisters : MethodTiers.Find(method)?.CapacityRegisters;
        return (method is null ? DeclaresOwnDataName(name) : MethodTiers.Find(method) is { } own && own.DataNames.ContainsKey(NameKeys.Key(name)))
            || (registers is not null && registers.TryGetValue(NameKeys.Key(name), out var sameName)
                && !sameName.TrueForAll(t => _data.State.Forest.DeclaringDepth(t) != 0
                                             || ReferenceEquals(t.WrittenDefinition, table.WrittenDefinition)));
    }

    /// <summary>The dynamic tables this element and its methods declare a named CAPACITY register for (this element's own, then each
    /// method's): the registers the record emitter declares.</summary>
    internal IEnumerable<DataItem> DeclaredCapacityRegisterTables =>
        _capacityRegisters.Values.SelectMany(static t => t).Where(t => _data.State.Forest.DeclaringDepth(t) == 0)
            .Concat(_data.Oo.BoundMethods.SelectMany(m => MethodTiers.Find(m.DataScope)?.CapacityRegisters.Values
                ?? Enumerable.Empty<List<DataItem>>()).SelectMany(static t => t));

    /// <summary>⛔ THE ONE CAPACITY-REGISTER-NAME LOOKUP (kb/Work PB3165): the dynamic tables whose named OCCURS DYNAMIC
    /// <c>CAPACITY IN</c> register the written word reaches in the binder's active scope, or null when it reaches none. The register
    /// is a data-name of its entry's source element (§2023:13.18.38.3 SR30), so it has the data-name's visibility (§2023:11.7.4
    /// GR5): a method sees its OWN registers first, and they REPLACE the object's; a method-local name of the spelling in any
    /// other class (<see cref="MethodTiers.Declares(OoMethodDataScope, CobolName)"/>) hides an object-level register (the object's declaration is
    /// "inaccessible to this method"); a sibling method's registers are not in the scope at all. Else this element's, nearest
    /// declaring element first, read only once <c>DynamicResolvePass</c> has minted every register (the
    /// <see cref="Passes.PassPhase.OccursResolved"/> watermark, the P6 Step-6 gate): a read before it would see a null register.</summary>
    internal CapacityRegisterCandidates? CapacityRegisterNamed(CobolName key) => CapacityRegisterNamed(key, _data.ActiveScope);

    /// <summary>The CAPACITY register lookup in <paramref name="scope"/> (<see cref="CapacityRegisterNamed(CobolName)"/> asks it in
    /// the binder's active scope, for <see cref="NameClasses.CapacityRegister"/>).</summary>
    private CapacityRegisterCandidates? CapacityRegisterNamed(CobolName key, Scope scope)
    {
        switch (new TieredNames<List<DataItem>>(MethodTiers, static (own, k) => own.CapacityRegisters.TryGetValue(k, out var mine) ? mine : null).Find(scope.Method, key))
        {
            case (NameTier.Method, { } tables): return RegistersOf(tables);
            case (NameTier.Hidden, _): return null;   // any other method-local name of the spelling wins (GR5 covers every name class)
        }
        _data.State.Require(Passes.PassPhase.OccursResolved, "CapacityRegisters");
        return _capacityRegisters.TryGetValue(key, out var registers) ? RegistersOf(registers) : null;
    }

    /// <summary>The table whose named CAPACITY register of <paramref name="name"/>, minted so far, is declared in the nearest source
    /// element, or null when none is: the register arm of §1985:X.1.3.8.2's one resolver (<see cref="NearestInNameSet"/>, kb/Work
    /// PB5975), asked here because only this file reads a name in the register tables (<c>CapacityRegisterReferenceDriftTests</c>).
    /// A METHOD's own register is never in this table: it lives in the method's <c>MethodTier</c> (kb/Work PB3165).</summary>
    private DataItem? NearestCapacityRegisterTable(string name)
    {
        if (!_capacityRegisters.TryGetValue(NameKeys.Key(name), out var tables)) return null;
        DataItem? nearest = null;
        foreach (var table in tables)
            if (nearest is null || _data.State.Forest.DeclaringDepth(table) < _data.State.Forest.DeclaringDepth(nearest)) nearest = table;
        return nearest;
    }

    /// <summary>The registers of <paramref name="tables"/>, each with its entry.</summary>
    private CapacityRegisterCandidates RegistersOf(List<DataItem> tables) =>
        new(tables, [.. tables.Select(t => Entries.EntryOf(t.OccursSpec!.CapacityRegister!))]);
}
