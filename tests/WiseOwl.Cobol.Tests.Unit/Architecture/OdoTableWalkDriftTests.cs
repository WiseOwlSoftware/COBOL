// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE OCCURS DEPENDING TABLE BENEATH A GROUP IS FOUND BY ONE WALK (kb/Work PB6658). <c>DataItem.OdoTableBeneath</c> is the
/// walk; <c>OdoTableOnOrBeneath</c>, <c>HasOdoBeneath</c>, <c>HasOdoOnOrBeneath</c> and <c>HasOdoTableOfVariableLengthElements</c>
/// are questions over it. Five walks once answered it — <c>OdoModel.TableUnder</c>, <c>FileModel.HasVaryingTableBeneath</c> and three
/// in <c>DataItem</c> — and two disagreed about a REDEFINES subtree (<c>TableUnder</c> stepped into one, the others did not), so
/// the record's minimum extent and the group operand's geometry could answer differently about one record. A redefinition is
/// skipped because §2023:13.18.44.3 SR5 refuses an occurs-depending table in either definition (COBOL0855).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class OdoTableWalkDriftTests
{
    /// <summary>Behaviour: the walk finds the table at depth, skips a redefinition and the group's own clause, and every question
    /// over it agrees with it.</summary>
    [Fact]
    public void TheOneWalk_FindsTheTableBeneath_AndSkipsARedefinition()
    {
        var record = new DataItem { Level = 1, CobolName = "R", ClrName = "R" };
        var n = Leaf("N", "9(2)");
        var original = Leaf("O", "X(4)");
        var redefining = new DataItem { Level = 5, CobolName = "V", ClrName = "V", RedefinesTargetName = "O" };
        var hidden = Odo("H", level: 10);
        Adopt(redefining, hidden);
        var holder = new DataItem { Level = 5, CobolName = "G", ClrName = "G" };
        var table = Odo("T", level: 10);
        Adopt(holder, table);
        Adopt(record, n, original, redefining, holder);

        Assert.Same(table, DataItem.OdoTableBeneath(record));
        Assert.Same(table, DataItem.OdoTableBeneath(holder));
        Assert.Null(DataItem.OdoTableBeneath(table));            // strictly beneath: the table's own clause is not beneath it
        Assert.Same(table, DataItem.OdoTableOnOrBeneath(table));
        Assert.Null(DataItem.OdoTableBeneath(n));                // an elementary item has nothing beneath it
        Assert.True(DataItem.HasOdoBeneath(record));
        Assert.False(DataItem.HasOdoBeneath(table));
        Assert.True(DataItem.HasOdoOnOrBeneath(table));

        // The redefinition alone holds a table: the walk does not step into it.
        var other = new DataItem { Level = 1, CobolName = "S", ClrName = "S" };
        var o2 = Leaf("O2", "X(4)");
        var v2 = new DataItem { Level = 5, CobolName = "V2", ClrName = "V2", RedefinesTargetName = "O2" };
        Adopt(v2, Odo("H2", level: 10));
        Adopt(other, o2, v2);
        Assert.Null(DataItem.OdoTableBeneath(other));
        Assert.False(DataItem.HasOdoBeneath(other));
    }

    /// <summary>Structure: no compiler source but <c>DataItem.cs</c> walks a group's children for an OCCURS DEPENDING clause — a
    /// <c>foreach</c> over <c>.Children</c> or a <c>.Children.Any/Where/Select/FirstOrDefault</c> that tests <c>DependingOperand</c>
    /// within the next few lines.</summary>
    [Fact]
    public void NoSecondWalk_SearchesTheChildrenForAnOccursDependingTable()
    {
        var walk = new Regex(@"(foreach\s*\(\s*var\s+\w+\s+in\s+[\w.?!()]*\.Children\b[^\n]*\)|\.Children\s*\.\s*(Any|Where|Select|FirstOrDefault)\s*\()[\s\S]{0,300}?DependingOperand",
            RegexOptions.CultureInvariant);
        string compiler = TestRepo.Src("WiseOwl.Cobol.Compiler");
        string home = Path.Combine(compiler, "Binding", "Model", "DataItem.cs");
        var offenders = new[] { compiler, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !string.Equals(Path.GetFullPath(f), Path.GetFullPath(home), StringComparison.OrdinalIgnoreCase))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Where(f => walk.IsMatch(File.ReadAllText(f)))
            .Select(f => Path.GetRelativePath(TestRepo.Src(), f))
            .ToList();
        Assert.True(offenders.Count == 0,
            "a group's children are searched for an OCCURS DEPENDING table outside DataItem.OdoTableBeneath (kb/Work PB6658):\n  "
            + string.Join("\n  ", offenders));
    }

    private static void Adopt(DataItem group, params DataItem[] children)
    {
        foreach (var child in children)
        {
            child.Parent = group;
            group.AddMember(child);
        }
    }

    private static DataItem Odo(string name, int level) =>
        new()
        {
            Level = level, CobolName = name, ClrName = name, Pic = Picture(name, "X(2)"), PictureText = "X(2)", Occurs = 4,
            OccursSpec = new OccursSpec { Min = 1, Max = 4, DependingOperand = new WrittenDataName("N") },
        };

    private static DataItem Leaf(string name, string picture, int level = 5) =>
        new() { Level = level, CobolName = name, ClrName = name, Pic = Picture(name, picture), PictureText = picture };

    private static PicInfo Picture(string name, string picture)
    {
        var pic = PictureAnalyzer.Analyze(picture, Usage.Display, new EditionContext(2023), $"data item '{name}'",
            currencies: new Dictionary<char, CurrencyDefinition>(), decimalPointIsComma: false);
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return pic;
    }
}
