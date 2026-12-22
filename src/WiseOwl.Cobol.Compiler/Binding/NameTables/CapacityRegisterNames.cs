// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>What <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>
/// answers for a named OCCURS DYNAMIC CAPACITY register (§2023:13.18.38.3 SR30): the dynamic tables whose register carries the
/// name and that the reference's scope reaches, nearest declaring source element first (§2023:8.4.6.2.1 GR3). A TYPE or SAME AS copy
/// of one written entry reproduces its register, so the reference's qualifiers tell the copies apart; its funnel
/// (<c>ReferenceResolver.CapacityRegisterFor</c>) applies them and words the ambiguity, so it is no identification until the funnel
/// has one table, and listing step 7b records an occurrence only then (as for <see cref="ReportCandidates{T}"/>).</summary>
internal sealed record CapacityRegisterCandidates(IReadOnlyList<DataItem> Tables, IReadOnlyList<SymbolId> Ids) : ICandidateEntries;

/// <summary>The named OCCURS DYNAMIC CAPACITY registers of ONE source element (docs/rearchitecture/DESIGN-architecture-review.md
/// section 8.3 (10) step 11): its own and the containers' GLOBAL ones, nearest declaring element first, each method's in its
/// <see cref="MethodTier"/>. The element's table composes it (<see cref="SymbolTable.CapacityRegisters"/>) and enters each register
/// through the element's <see cref="ElementEntries"/>; the binder's active scope, its watermark gate and its bound methods' scopes
/// are the facts it reads, so it holds no binder.</summary>
internal sealed class CapacityRegisterNames(ElementEntries entries, MethodTiers tiers, ForestSlice forest, Func<Scope> activeScope,
    Action<Passes.PassPhase, string> require, Func<IEnumerable<OoMethodDataScope>> methodScopes)
{
    /// <summary>The named OCCURS DYNAMIC <c>CAPACITY IN data-name-3</c> registers this element sees, by name: a list of the owning
    /// dynamic tables per name, nearest declaring source element first. The register is implicitly defined at the
    /// OCCURS entry (§2023:13.18.38.3 SR30) and is no data item of the forest; it is reached only through this table. The register of
    /// a dynamic table in a GLOBAL record is subordinate to a global name, so it is a global name too (§2023:8.4.6.2.2), and a
    /// contained program inherits it with the rest of the record (<see cref="SymbolTable.InheritGlobalItem"/>). This element's own registers are
    /// the tables at depth 0. A METHOD's own registers are its <see cref="MethodTier.CapacityRegisters"/>.</summary>
    private readonly Dictionary<CobolName, List<DataItem>> _capacityRegisters = [];

    /// <summary>⛔ THE ONE INSERT OF A CAPACITY REGISTER NAME: this element's own register (from <c>DynamicResolvePass</c>) and each
    /// container's GLOBAL one (from <see cref="InheritGlobalItem"/>, nearest container first), into <paramref name="method"/>'s own
    /// table when the dynamic table is a method's. ⛔ THE LIST IS KEPT IN NEAREST-DECLARING-ELEMENT ORDER BY THE INSERT, NOT BY THE
    /// ORDER OF THE CALLS: the containers' names are inherited before this element's registers
    /// are minted, so a register goes after the last one at its own depth or nearer, the order <see cref="CapacityRegisterNamed"/>'s
    /// funnel reads (its first table is the nearest).</summary>
    internal void DeclareCapacityRegister(OoMethodDataScope? method, string name, DataItem table)
    {
        var registers = method is null ? _capacityRegisters : tiers.Of(method).CapacityRegisters;
        if (!registers.TryGetValue(NameKeys.Key(name), out var tables)) registers[NameKeys.Key(name)] = tables = [];
        // The register's entry, made by the element that defines it, on its table's line (SR30: "as though implicitly defined at the
        // same level as the entry containing the OCCURS clause"); a container's GLOBAL register, inherited here, is the container's.
        if (table.OccursSpec?.CapacityRegister is { } register && !entries.EntryOf(register).IsSet)
            entries.Enter(NameClass.CapacityRegister, name, NameKeys.PositionOf(table.ReferenceSite.DeclaredAt), register, register.WrittenName);
        int depth = forest.DeclaringDepth(table);
        int at = tables.Count;
        while (at > 0 && forest.DeclaringDepth(tables[at - 1]) > depth) at--;
        tables.Insert(at, table);
    }

    /// <summary>The register half of §2023:13.18.38.3 SR30's duplicate (<see cref="SymbolTable.DuplicatesCapacityRegister"/>, which
    /// asks the data-name half first): whether the register of another written entry of <paramref name="table"/>'s source element
    /// (this element's, or the method's when the table is a method's) carries <paramref name="name"/>. A container's GLOBAL register
    /// is defined in ANOTHER source element, and a TYPE or SAME AS copy of the same written entry reproduces the one register.
    /// Asked while the registers are still being minted, so it reads them with no watermark gate.</summary>
    internal bool DuplicatesRegister(OoMethodDataScope? method, string name, DataItem table)
    {
        var registers = method is null ? _capacityRegisters : tiers.Find(method)?.CapacityRegisters;
        return registers is not null && registers.TryGetValue(NameKeys.Key(name), out var sameName)
            && !sameName.TrueForAll(t => forest.DeclaringDepth(t) != 0
                                         || ReferenceEquals(t.WrittenDefinition, table.WrittenDefinition));
    }

    /// <summary>The register half of "defined elsewhere in the source element" for a VARYING clause's data-name-1 (§2023:13.18.64.3 SR2;
    /// <see cref="SymbolTable.DefinedElsewhere"/> is the other half): what defines <paramref name="name"/>, as the message says it, when a
    /// dynamic table of this element (of <paramref name="method"/> when it is not null) has a register of that name, else null.</summary>
    internal string? Defines(OoMethodDataScope? method, string name) =>
        (method is null ? _capacityRegisters : tiers.Find(method)?.CapacityRegisters) is { } registers
        && registers.TryGetValue(NameKeys.Key(name), out var tables) && tables.Exists(t => forest.DeclaringDepth(t) == 0)
            ? "the CAPACITY register of a dynamic-capacity table" : null;

    /// <summary>The dynamic tables this element and its methods declare a named CAPACITY register for (this element's own, then each
    /// method's): the registers the record emitter declares.</summary>
    internal IEnumerable<DataItem> DeclaredCapacityRegisterTables =>
        _capacityRegisters.Values.SelectMany(static t => t).Where(t => forest.DeclaringDepth(t) == 0)
            .Concat(methodScopes().SelectMany(m => tiers.Find(m)?.CapacityRegisters.Values
                ?? Enumerable.Empty<List<DataItem>>()).SelectMany(static t => t));

    /// <summary>⛔ THE ONE CAPACITY-REGISTER-NAME LOOKUP: the dynamic tables whose named OCCURS DYNAMIC
    /// <c>CAPACITY IN</c> register the written word reaches in the binder's active scope, or null when it reaches none. The register
    /// is a data-name of its entry's source element (§2023:13.18.38.3 SR30), so it has the data-name's visibility (§2023:11.7.4
    /// GR5): a method sees its OWN registers first, and they REPLACE the object's; a method-local name of the spelling in any
    /// other class (<see cref="MethodTiers.Declares(OoMethodDataScope, CobolName)"/>) hides an object-level register (the object's declaration is
    /// "inaccessible to this method"); a sibling method's registers are not in the scope at all. Else this element's, nearest
    /// declaring element first, read only once <c>DynamicResolvePass</c> has minted every register (the
    /// <see cref="Passes.PassPhase.CapacityRegistersMinted"/> watermark, the P6 Step-6 gate): a read before it would see a null register.</summary>
    internal CapacityRegisterCandidates? CapacityRegisterNamed(CobolName key) => CapacityRegisterNamed(key, activeScope());

    /// <summary>The CAPACITY register lookup in <paramref name="scope"/> (<see cref="CapacityRegisterNamed(CobolName)"/> asks it in
    /// the binder's active scope, for <see cref="NameClasses.CapacityRegister"/>; a data division clause's operand in the scope of its
    /// entry).</summary>
    internal CapacityRegisterCandidates? CapacityRegisterNamed(CobolName key, Scope scope)
    {
        switch (new TieredNames<List<DataItem>>(tiers, static (own, k) => own.CapacityRegisters.TryGetValue(k, out var mine) ? mine : null).Find(scope.Method, key))
        {
            case (NameTier.Method, { } tables): return RegistersOf(tables);
            case (NameTier.Hidden, _): return null;   // any other method-local name of the spelling wins (GR5 covers every name class)
        }
        require(Passes.PassPhase.CapacityRegistersMinted, "CapacityRegisters");
        return _capacityRegisters.TryGetValue(key, out var registers) ? RegistersOf(registers) : null;
    }

    /// <summary>The registers this element can name and a place can be built for: its own, its methods' and its containers' GLOBAL ones,
    /// each on a table with no table ancestor (§2023:13.18.38.3 SR31 leaves the others no writable reference). The items a data
    /// division clause may name off the forest, which the place table must hold.</summary>
    internal IEnumerable<DataItem> ReferenceableRegisters =>
        _capacityRegisters.Values.Concat(methodScopes().SelectMany(m => tiers.Find(m)?.CapacityRegisters.Values ?? Enumerable.Empty<List<DataItem>>()))
            .SelectMany(static t => t).Select(static t => t.OccursSpec!.CapacityRegister!).Where(static r => r.SubscriptArity == 0);

    /// <summary>The declaring depth and line of the table whose named CAPACITY register of <paramref name="name"/>, minted so far, is
    /// declared in the nearest source element, or null when none is: the register arm of §1985:X.1.3.8.2's one resolver
    /// (<see cref="NameSet.NearestInNameSet"/>), asked here because only this file reads a name in the register tables.
    /// A METHOD's own register is never in this table: it lives in the method's <c>MethodTier</c>.</summary>
    internal (int Depth, int Line)? NearestCapacityRegisterTable(string name)
    {
        if (!_capacityRegisters.TryGetValue(NameKeys.Key(name), out var tables)) return null;
        DataItem? nearest = null;
        foreach (var table in tables)
            if (nearest is null || forest.DeclaringDepth(table) < forest.DeclaringDepth(nearest)) nearest = table;
        return nearest is null ? null : (forest.DeclaringDepth(nearest), nearest.ReferenceSite.DeclaredAt.Line);
    }

    /// <summary>The registers of <paramref name="tables"/>, each with its entry.</summary>
    private CapacityRegisterCandidates RegistersOf(List<DataItem> tables) =>
        new(tables, [.. tables.Select(t => entries.EntryOf(t.OccursSpec!.CapacityRegister!))]);
}
