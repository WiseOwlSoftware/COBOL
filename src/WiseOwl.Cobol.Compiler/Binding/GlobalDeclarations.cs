// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>What one program offers under one word to the programs it contains, each name class in the order its entries stand (<see cref="ContainerGlobals.Named"/>): the program at containment level
/// <paramref name="level"/> declares it, and <paramref name="outer"/> is what the next program round it that declares the word offers, so the whole chain of a word is reached from its nearest
/// declaration and holds no program that does not declare it.</summary>
internal sealed class GlobalDeclarations(int level, GlobalDeclarations? outer)
{
    /// <summary>The containment level of the declaring program (<see cref="Containment.Level"/>).</summary>
    internal int Level => level;

    /// <summary>What the next program round the declaring one that declares the word offers, or null.</summary>
    internal GlobalDeclarations? Outer => outer;

    /// <summary>The next of the outer programs whose data items, condition-names, index-names or CAPACITY registers of the word a reference can still identify. One is hidden from every reference when this
    /// program, or one between, declares the word in the same class with every name that can qualify it: whatever qualifiers identify the farther one identify the nearer one too, and the nearer is
    /// the referenced item (§2023:8.4.6.2.1 GR3). So the way out along a word that every program of a deep nest declares alike has one step.</summary>
    internal GlobalDeclarations? OuterData { get; private set; }

    /// <summary>The nearest declarations of the word, from these outward, that hold a member of a type declaration, or null.</summary>
    internal GlobalDeclarations? WithTypeMembers { get; private set; }

    /// <summary>The nearest declarations of the word, from these outward, that hold a report group description entry, or null.</summary>
    internal GlobalDeclarations? WithReportEntries { get; private set; }

    /// <summary>Every declaration of this program is here: what a look-up has to read farther out is known from now on.</summary>
    internal void Settle()
    {
        var next = outer;
        while (next is not null && Hides(next)) next = next.OuterData;
        OuterData = next;
        WithTypeMembers = TypeMembers is { Items.Count: 0, Conditions.Count: 0, IndexedTables.Count: 0 } ? outer?.WithTypeMembers : this;
        WithReportEntries = ReportEntries.Count == 0 ? outer?.WithReportEntries : this;
    }

    /// <summary>The number of entries of a class up to which <see cref="Hides(GlobalDeclarations)"/> compares them.</summary>
    private const int Compared = 8;

    private bool Hides(GlobalDeclarations farther) =>
        Hides(Items, farther.Items, static i => i.Parent) && Hides(Conditions, farther.Conditions, static c => c.Parent) && Hides(Indexes, farther.Indexes, static i => i.Table)
        && Hides(CapacityTables, farther.CapacityTables, static t => t);

    private static bool Hides<T>(List<T> near, List<T> far, Func<T, DataItem?> firstQualifiable) => far.Count <= Compared && near.Count <= Compared
        && far.TrueForAll(f => near.Exists(n => QualifiesAlike(firstQualifiable(n), firstQualifiable(f))));

    /// <summary>Whether every sequence of qualifiers that qualifies the entry <paramref name="far"/> starts the hierarchy of qualifies the one <paramref name="near"/> starts it of: the names of the farther hierarchy
    /// are names of the nearer one, in its order (§2023:8.4.2.2.3 SR4), and a file that qualifies the farther record has the name of the nearer record's file.</summary>
    private static bool QualifiesAlike(DataItem? near, DataItem? far)
    {
        if (far is null) return true;
        if (far.Root.RecordOfFile is { } file && !(near?.Root.RecordOfFile is { } own && CobolNames.Same(own.CobolName, file.CobolName))) return false;
        for (; far is not null; far = far.Parent)
        {
            if (far.CobolName is not { } name) continue;
            while (near is not null && !CobolNames.Same(near.CobolName, name)) near = near.Parent;
            if (near is null) return false;
            near = near.Parent;
        }
        return true;
    }

    /// <summary>The data items (levels 01 to 49, 66 and 77) of the word.</summary>
    internal List<DataItem> Items => field ??= [];

    /// <summary>The condition-names of the word.</summary>
    internal List<Condition88> Conditions => field ??= [];

    /// <summary>The index-names of the word.</summary>
    internal List<IndexDeclaration> Indexes => field ??= [];

    /// <summary>The dynamic-capacity tables whose CAPACITY phrase defines the word.</summary>
    internal List<DataItem> CapacityTables => field ??= [];

    /// <summary>The value of the constant-name, or null when the word names no GLOBAL constant.</summary>
    internal ConstantDef? Constant { get; set; }

    /// <summary>The type declaration of the type-name, or null when the word names no GLOBAL type declaration.</summary>
    internal DataItem? TypeDeclaration { get; set; }

    /// <summary>What the word names in the GLOBAL type declarations (<see cref="NameTables.TypeMembers"/>).</summary>
    internal TypeMembers TypeMembers => field ??= new();

    /// <summary>The GLOBAL files of the file-name.</summary>
    internal List<FileModel> Files => field ??= [];

    /// <summary>The files of the file-name with no GLOBAL clause. They are no names of a contained program: a refusal is worded from them.</summary>
    internal List<FileModel> LocalFiles => field ??= [];

    /// <summary>The GLOBAL files whose file control entry declares the record-key-name.</summary>
    internal List<FileModel> KeyedFiles => field ??= [];

    /// <summary>The GLOBAL reports of the report-name.</summary>
    internal List<ReportModel> Reports => field ??= [];

    /// <summary>The report group description entries of the word in the GLOBAL reports, those that define a sum counter included.</summary>
    internal List<(ReportModel Report, ReportEntry Entry)> ReportEntries => field ??= [];

    /// <summary>The screen items of the word in the GLOBAL screen records.</summary>
    internal List<ScreenItemModel> ScreenItems => field ??= [];
}
