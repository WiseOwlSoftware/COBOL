// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// What a contained program inherits from the programs that contain it (ISO §2023:13.18.27.4 GR1: "A constant-name, data-name,
/// file-name, report-name, or screen-name described using a GLOBAL clause is a global name"; GR2: a contained program "may
/// reference that name without describing it again"; §2023:8.4.6.2): the slice of <see cref="DataBindState"/> whose one
/// producer is <see cref="InheritStep"/>, which writes it before the unit's first data phase. It holds the way to the containing program's names
/// (<see cref="ContainerGlobals"/>) and none of them: a name table asks for the word a reference writes. Empty for an outermost
/// program and for every OO source element.
/// <para>A lookup reads the unit's own declarations first and this slice after, which is the §2023:8.4.6.2.1 GR3a rule ("if the name is declared in source
/// element B, the item in source element B is the referenced item") made structural: an own declaration never has to
/// displace an inherited one.</para>
/// </summary>
public sealed class InheritedGlobals
{
    private readonly Containment _containment;

    internal InheritedGlobals(Containment containment) => _containment = containment;

    /// <summary>How many containment levels out <paramref name="file"/> is declared: n for a GLOBAL file of the n-th
    /// container, 0 for any other, the file-name twin of <see cref="ForestSlice.DeclaringDepth"/>
    /// and <see cref="ReportScope.Depth"/>, so a name a container declares as a file and a nearer element declares
    /// as something else resolves to the nearer declaration (§2023:8.4.6.2.1 GR3).</summary>
    public int FileDepth(FileModel file) => _containment.DepthOf(file);

    /// <summary>The file of a containing program whose record area <paramref name="record"/> is, when the record is a GLOBAL name (§2023:13.18.27.4 GR1: the record of a
    /// GLOBAL FD, or a level-1 entry with its own GLOBAL clause), §2023:12.4.6.3.3 SR11's "file or record area" of a containing source element; null for any other item. Asked of the record itself, never of its
    /// name: the record is a data item this unit inherits with its depth, so the one data-name lookup decides which record a written operand names.</summary>
    internal FileModel? FileOfRecordArea(DataItem record) => record.RecordOfFile is { } file && _containment.DepthOf(record) > 0 ? file : null;

    /// <summary>What the directly containing program offers (<see cref="ContainerGlobals"/>), and through it every container's GLOBAL names; null for an outermost program. It is here before the
    /// unit's own data division binds: FILE STATUS, RECORD / RELATIVE KEY, OCCURS … DEPENDING ON and ASSIGN … USING of that division, a SAME AS clause and a constant's LENGTH OF
    /// may name a container's GLOBAL item.</summary>
    internal ContainerGlobals? Container { get; private set; }

    /// <summary>What the nearest container that declares the GLOBAL name <paramref name="name"/> offers under it, and through it (<see cref="GlobalDeclarations.Outer"/>) what the farther ones do; null when none
    /// declares it. A name this unit declares hides a container's (§2023:8.4.6.2.1 GR3) at the reference (<see cref="NameTables.SymbolTable.NearerNameHides"/>), never by being left out here.</summary>
    internal GlobalDeclarations? Declarations(CobolName name) => Container?.Named(name);

    /// <summary>How many containment levels out the program that offers <paramref name="declarations"/> stands.</summary>
    internal int DepthOf(GlobalDeclarations declarations) => _containment.Level - declarations.Level;

    /// <summary>What each container that declares <paramref name="name"/> offers under it, the nearest first, each with its containment distance. Null while no containing program is known: an outermost
    /// program has none, and a contained one's is known when <see cref="InheritStep.Seed"/> has run.</summary>
    internal IEnumerable<(GlobalDeclarations Declared, int Depth)>? Named(CobolName name) => Container is null ? null : Chain(Declarations(name), static d => d.Outer);

    /// <summary>The same for the names a record declares (data-names, condition-names, index-names, CAPACITY registers): of the containers after the nearest, those a reference can identify one of
    /// (<see cref="GlobalDeclarations.OuterData"/>).</summary>
    internal IEnumerable<(GlobalDeclarations Declared, int Depth)>? RecordNamed(CobolName name) => Container is null ? null : Chain(Declarations(name), static d => d.OuterData);

    private IEnumerable<(GlobalDeclarations Declared, int Depth)> Chain(GlobalDeclarations? declarations, Func<GlobalDeclarations, GlobalDeclarations?> next)
    {
        for (; declarations is not null; declarations = next(declarations)) yield return (declarations, DepthOf(declarations));
    }

    /// <summary>The nearest container's answer to <paramref name="of"/> among those that declare <paramref name="name"/>, or null when none has one.</summary>
    internal T? Nearest<T>(CobolName name, Func<GlobalDeclarations, T?> of) where T : class
    {
        for (var declarations = Declarations(name); declarations is not null; declarations = declarations.Outer)
            if (of(declarations) is { } answer) return answer;
        return null;
    }

    /// <summary>The containing program whose GLOBAL record <paramref name="item"/> belongs to, or null when it belongs to none. A contained program's VALIDATE statement may name a container's GLOBAL record
    /// (§2023:13.18.27.4 GR2), and the stages of its elements are the clauses the container's entries wrote, whose operands name what the container sees (<see cref="ValidationClauseBindings"/>).</summary>
    internal ContainerGlobals? DeclaringContainer(DataItem item)
    {
        int depth = _containment.DepthOf(item.Root);
        if (depth == 0) return null;
        var container = Container;
        for (; depth > 1; depth--) container = container?.Outer;
        return container;
    }

    /// <summary>The directly containing program's names, and its containers', are visible here from now on. <see cref="InheritStep"/> only.</summary>
    internal void ContainedIn(ContainerGlobals container) => Container = container;
}
