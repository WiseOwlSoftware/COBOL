// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// What a contained program inherits from the programs that contain it (ISO §2023:13.18.27.4 GR1: "A constant-name, data-name,
/// file-name, report-name, or screen-name described using a GLOBAL clause is a global name"; GR2: a contained program "may
/// reference that name without describing it again"; §2023:8.4.6.2): the value slice of <see cref="DataBindState"/> whose one
/// producer is <see cref="InheritStep"/>,
/// which writes it before the unit's first data phase from its containers, nearest container first. Empty for an outermost
/// program and for every OO source element.
/// <para>A lookup reads the unit's own declarations first and this slice after (<see cref="NameTables.FileNames.VisibleFiles"/>,
/// <c>TypeNames.TypeDeclarationOf</c>), which is the §2023:8.4.6.2.1 GR3a rule ("if the name is declared in source
/// element B, the item in source element B is the referenced item") made structural: an own declaration never has to
/// displace an inherited one.</para>
/// </summary>
public sealed class InheritedGlobals
{
    private readonly Dictionary<FileModel, int> _fileDepths = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<DataItem, FileModel> _recordAreas = new(ReferenceEqualityComparer.Instance);
    private readonly List<FileModel> _containerLocalFiles = [];

    /// <summary>How many containment levels out <paramref name="file"/> is declared: n for a GLOBAL file of the n-th
    /// container (<c>FileNames.InheritFiles</c>), 0 for any other, the file-name twin of <see cref="ForestSlice.DeclaringDepth"/>
    /// and <see cref="ReportScope.Depth"/>, so a name a container declares as a file and a nearer element declares
    /// as something else resolves to the nearer declaration (§2023:8.4.6.2.1 GR3).</summary>
    public int FileDepth(FileModel file) => _fileDepths.GetValueOrDefault(file);

    /// <summary>The record areas of every containing program's files that are GLOBAL names (§2023:13.18.27.4 GR1: the record of a
    /// GLOBAL FD, or a level-1 entry with its own GLOBAL clause), each mapped to the file that owns it, §2023:12.4.6.3.3 SR11's
    /// "a file or record area … declared with the GLOBAL clause". Keyed by the record itself, never by its name: the
    /// record is a data item this unit inherits with its depth, so the one data-name lookup decides which record a written
    /// operand names, and this map only says whether that record is a GLOBAL record area and of which file.</summary>
    public IReadOnlyDictionary<DataItem, FileModel> RecordAreas => _recordAreas;

    /// <summary>Every file of every containing program that is not a global name here: its FD has no GLOBAL clause
    /// (§2023:13.18.27.3 SR1d), so its file-name is not among the inherited file-names (<see cref="NameTables.FileNames.InheritFiles"/>). It is still reachable through a record: a
    /// file-section level-1 entry may carry its own GLOBAL clause (SR1b), and the record-name is then visible here.
    /// Read by <c>FileOperandResolution.ResolveRecordName</c>, to refuse WRITE / REWRITE of such a record by §2023:14.9.51.3 SR21
    /// / §2023:14.9.35.3 SR3, and by the APPLY COMMIT screen (§2023:12.4.6.3.3 SR1).</summary>
    public IReadOnlyList<FileModel> ContainerLocalFiles => _containerLocalFiles;

    /// <summary>The containers' GLOBAL reports, nearest container first, each with how many containment levels out it
    /// lives (the <c>__outer</c> chain length a reference to its storage renders through). Like a GLOBAL FD, the report is
    /// shared, never re-declared: the child's verbs hold the container's <see cref="ReportModel"/>. Offered here and made
    /// visible by the unit's own data division at the end of its declaration half (<c>ReportSectionBinder.InheritContainerReports</c>),
    /// so the unit's own clauses that name a report item (FILE STATUS, ODO, ASSIGN USING) see them.</summary>
    public IReadOnlyList<(ReportModel Report, int Depth)> Reports { get; private set; } = [];

    /// <summary>The nearest container's report that is not a global name here (its RD has no GLOBAL clause), or null: the report twin of
    /// <see cref="ContainerLocalFiles"/>, read by <c>CounterResolver.ReportOf</c> to say why its counters are no names of this program
    /// (§2023:8.4.6.2.5: "otherwise, they are local").</summary>
    public ReportModel? ContainerLocalReport { get; private set; }

    /// <summary>What the directly containing program offers (<see cref="ContainerGlobals"/>), and through it every container's GLOBAL data by name; null for an outermost program. It is here before the
    /// unit's own data division binds: FILE STATUS, RECORD / RELATIVE KEY, OCCURS … DEPENDING ON and ASSIGN … USING of that division, a SAME AS clause and a constant's LENGTH OF
    /// may name a container's GLOBAL item.</summary>
    internal ContainerGlobals? Container { get; private set; }

    /// <summary>What each containing program offers, the nearest first.</summary>
    internal IEnumerable<ContainerGlobals> Containers
    {
        get
        {
            for (var container = Container; container is not null; container = container.Outer) yield return container;
        }
    }

    /// <summary>The declarations of <paramref name="name"/> in the GLOBAL records of the containing programs, the nearest first, each with its containment distance. A name this unit declares hides a container's
    /// (§2023:8.4.6.2.1 GR3) at the reference (<see cref="NameTables.SymbolTable.NearerNameHides"/>), never by being left out here. Null while no containing program is known: an outermost program has none, and a contained one's
    /// is known when <see cref="InheritStep.Seed"/> has run.</summary>
    internal IEnumerable<(GlobalDeclarations Declared, int Depth)>? Named(CobolName name) => Container is null ? null : NamedInContainers(name);

    private IEnumerable<(GlobalDeclarations Declared, int Depth)> NamedInContainers(CobolName name)
    {
        if (!Container!.MayName(name)) yield break;
        int depth = 1;
        foreach (var container in Containers)
        {
            if (container.Named(name) is { } declared) yield return (declared, depth);
            depth++;
        }
    }

    /// <summary>The containers' DEFAULT and DESTINATION clauses as written and as each container bound them in its own scope, nearest container first. A contained program's VALIDATE statement may name a container's GLOBAL record (§2023:13.18.27.4
    /// GR2), and the stage two of its elements is the clauses the container's entries wrote, whose operands name what the container sees
    /// (<see cref="ValidationClauseBindings"/>, read by <c>ValidationClauseScope.ClausesOf</c>).</summary>
    internal IReadOnlyList<ValidationClauseBindings> ContainerValidationClauses { get; private set; } = [];

    /// <summary>Record one containing program's files, <paramref name="depth"/> containment levels out: a non-GLOBAL one is known
    /// for the one question <see cref="ContainerLocalFiles"/> answers, and a record that is a GLOBAL name is recorded with its file.
    /// <paramref name="globalRoots"/> is the container's GLOBAL data roots. Answers the GLOBAL files, whose file-names
    /// <c>FileNames.InheritFiles</c> (the one caller) makes visible.</summary>
    internal List<FileModel> AddContainerFiles(IEnumerable<FileModel> files, IReadOnlyCollection<DataItem> globalRoots, int depth)
    {
        var global = new List<FileModel>();
        foreach (var f in files)
        {
            if (!f.IsGlobal)
                _containerLocalFiles.Add(f);
            else
                global.Add(f);
            foreach (var record in f.Records)
                if (globalRoots.Contains(record))
                    _recordAreas.TryAdd(record, f);
        }
        return global;
    }

    /// <summary>The containment depth of a GLOBAL file whose file-name the table made visible (<c>FileNames.InheritFiles</c>).</summary>
    internal void SetFileDepth(FileModel file, int depth) => _fileDepths[file] = depth;

    /// <summary>Record the reports one containing program declares, asked of the nearest container first (<see cref="InheritStep"/> only).</summary>
    internal void NoteContainerReports(IEnumerable<ReportModel> reports) => ContainerLocalReport ??= reports.FirstOrDefault(r => !r.IsGlobal);

    /// <summary>Offer what the directly containing program offers, the containers' GLOBAL reports and their DEFAULT and DESTINATION clauses, nearest container first. <see cref="InheritStep"/>
    /// only.</summary>
    internal void OfferContainerGlobals(ContainerGlobals? container, IReadOnlyList<(ReportModel Report, int Depth)> reports,
        IReadOnlyList<ValidationClauseBindings> validationClauses)
    {
        Reports = reports;
        container?.Offer();
        Container = container;
        ContainerValidationClauses = validationClauses;
    }
}
