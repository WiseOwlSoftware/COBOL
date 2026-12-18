// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ WHAT A UNIT NEEDS TO WRITE EMIT-TREE NODES (kb/Work PB6871, PB6838; DESIGN-emit-tree.md section 4): the unit's one <see cref="EmitBuilder"/> and the
/// <see cref="PlaceTree"/> over it, made once per emitted program class and per OO class half (a class's object half and its factory half, each its own type) by
/// <c>ProgramEmitter.BeginUnit</c> and read by every converted family through <see cref="EmitContext.Tree"/>. A unit that holds no statement (an interface, a skeleton) has none:
/// <see cref="PlaceTree"/> names the class its fields belong to, and those units have no such class.
/// </summary>
internal sealed class TreeEmission
{
    private static readonly AsyncLocal<TreeEmission?> s_current = new();

    /// <summary>⛔ THE TREE OF THE UNIT BEING EMITTED (<c>ProgramEmitter.Current</c>'s), for a renderer that has no <see cref="EmitContext"/> to read it from
    /// (<c>NumericRenderer</c>'s profile names).</summary>
    public static TreeEmission? Current
    {
        get => s_current.Value;
        set => s_current.Value = value;
    }

    /// <summary>The qualified name of the class the unit's code stands in.</summary>
    public string SelfType { get; }

    /// <summary>The unit's builder: it allocates the unit's locals, labels and environments and stamps each node's family.</summary>
    public EmitBuilder Builder { get; }

    /// <summary>The places of the unit's data, built over <see cref="Builder"/> for the unit's program class.</summary>
    public PlaceTree Places { get; }

    /// <summary>The allocator of the names numbered in each unit (<see cref="NameLifetime.Unit"/>): an intrinsic function's table(ALL) binding and a data-name-1 search's label.</summary>
    public NameAllocator Names { get; } = new(NameLifetime.Unit);

    /// <summary>The program class the unit's code stands in: the declaring type of the fields the program shell declares (<c>__asCalled</c>, <c>__useActive</c>).</summary>
    public ModuleType Self { get; }

    /// <param name="selfType">The qualified name of the program class the unit's code stands in.</param>
    /// <param name="isStaticMember">Whether a member of the unit's class is static (<c>StorageTierSlice.IsStaticMember</c>).</param>
    /// <param name="profileOwners">The class that declares each <c>NumProfile</c> field the unit's code may name (<see cref="ProfileOwners"/>).</param>
    /// <param name="referenceBridges">The members of the unit's class that alias a containing program's storage by reference (a contained program's GLOBAL bridges,
    /// <c>ProgramClassEmitter.ReferenceBridges</c>): each is a by-reference property, never a field.</param>
    /// <param name="cellBridges">The backing bridges of the unit's cell-backed classes, each to whether it is static (<c>OoEmitter.CellBackingBridges</c>): each is a by-reference
    /// property over its cell, never a field.</param>
    /// <param name="cellProperties">The cells of the unit's cell-backed classes that are properties, each to whether it is static (<c>OoEmitter.CellProperties</c>).</param>
    /// <param name="containerClasses">The qualified names of the unit's containing programs' classes, nearest first (<see cref="PlaceTree"/>'s walk out of a contained program).</param>
    /// <param name="pointerFields">The implicit data-address pointer of each BASED item of the unit, each to whether it is static (<c>OoEmitter.PointerFieldStatics</c>).</param>
    public TreeEmission(string selfType, Func<string, bool> isStaticMember, IReadOnlyDictionary<string, string> profileOwners,
        IReadOnlySet<string> referenceBridges, IReadOnlyDictionary<string, bool> cellBridges, IReadOnlyDictionary<string, bool> cellProperties, IReadOnlyList<string> containerClasses, IReadOnlyDictionary<string, bool> pointerFields)
    {
        SelfType = selfType;
        Builder = new EmitBuilder();
        Self = new ModuleType(selfType);
        Places = new PlaceTree(Builder, Names, selfType, isStaticMember, profileOwners, referenceBridges, cellBridges, cellProperties, containerClasses, pointerFields);
    }

    /// <summary>The tree of a host-entry class (<c>HostEntryEmitter</c>), whose code is the fresh cells of the records the host builds an area of: every member of the class is
    /// static, and the numeric profiles its seeds name are the class's own fields (<paramref name="declaredProfiles"/>, the items whose <c>_P_</c> fields the host entry declares);
    /// a seed that names any other profile is refused (<see cref="PlaceTree.UnbuiltPlaceException"/>).</summary>
    public static TreeEmission OfHostEntry(string entryClass, IEnumerable<DataItem> declaredProfiles)
    {
        var owners = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var item in declaredProfiles) owners[item.ProfileName] = entryClass;
        return new TreeEmission(entryClass, static _ => true, owners, new HashSet<string>(), new Dictionary<string, bool>(), new Dictionary<string, bool>(), [],
            new Dictionary<string, bool>());
    }

    /// <summary>⛔ THE CLASS THAT DECLARES EACH <c>NumProfile</c> A UNIT'S CODE MAY NAME: every profile of the unit's own data (<c>RecordStructEmitter.ProfiledItems</c>, the one
    /// answer for the declarations) is a field of <paramref name="selfType"/>, and every profile of a GLOBAL item of a containing program (§2023:13.18.27.4 GR2: a contained
    /// program references it, the container holds it) and of an item a containing program's GLOBAL file or entry names in its own clauses (the unit's I-O and VALIDATE statements
    /// reach it through the file or the record) is a field of the container whose data declares it, named by that container's class (the second kind is a container item the
    /// unit's place table holds, <c>PlaceTable.Holds</c>). The registers a report
    /// declares outside the storage forest, each SUM entry's (§2023:13.18.54.4 GR1) and PAGE-COUNTER's (§2023:8.4.3.15.4 GR1), are fields of the class of the program whose RD
    /// declares the report (<c>ReportSectionEmitter.EmitReportMembers</c>), a GLOBAL report's those of its container's.</summary>
    /// <param name="containers">The unit's containing programs' data, nearest first, each with its class's qualified name.</param>
    /// <param name="places">The unit's place table: the container items its statements can reach.</param>
    /// <param name="classRegisters">The registers the unit's class declares outside its data: the 1985 DEBUG-SUB-1, DEBUG-SUB-2 and DEBUG-SUB-3 of a debug-active program
    /// (§1985:XV.3.2.4 GR10; <c>DispatchEmitter.DebugFields</c>), whose profiles are fields of the class.</param>
    public static IReadOnlyDictionary<string, string> ProfileOwners(DataBindResult data, string selfType, IEnumerable<(DataBindResult Data, string Class)> containers,
        PlaceTable? places, IEnumerable<DataItem> classRegisters)
    {
        var owners = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var item in RecordStructEmitter.ProfiledItems(data)) owners[item.ProfileName] = selfType;
        foreach (var register in classRegisters) owners[register.ProfileName] = selfType;
        foreach (var register in ReportRegisters(data, globalOnly: false)) owners[register.ProfileName] = selfType;
        foreach (var (containerData, containerClass) in containers)
        {
            foreach (var item in RecordStructEmitter.ProfiledItems(containerData))
                if (item.IsGlobalName || (places ?? throw new InvalidOperationException("a contained program has no place table")).Holds(item))
                    owners.TryAdd(item.ProfileName, containerClass);
            foreach (var register in ReportRegisters(containerData, globalOnly: true)) owners.TryAdd(register.ProfileName, containerClass);
        }
        return owners;
    }

    /// <summary>The numeric items the reports of <paramref name="data"/> declare (every one, or a GLOBAL report's only), whose profiles the report writer emits
    /// (<c>ReportSectionEmitter.EmitReportMembers</c>): the SUM counters' and PAGE-COUNTER's registers and the fixed-point numeric printable items.</summary>
    private static IEnumerable<DataItem> ReportRegisters(DataBindResult data, bool globalOnly) =>
        data.Reports.Declared.Where(r => !globalOnly || r.IsGlobal)
            .SelectMany(r => r.SumFamilies.Select(f => f.Register).Append(r.PageCounterRegister).Where(static register => register.Pic is not null)
                .Concat(r.Groups.SelectMany(g => g.Lines).SelectMany(l => l.Fields).Select(f => f.PrintItem)
                    .Where(static item => item.Pic is { Category: PicCategory.Numeric, IsFloat: false })));
}
