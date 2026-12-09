// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Analyzers;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE FAMILY TABLE IS TRUE (kb/Work PB6838 plan section 6, PB6855; <see cref="EmitFamilies"/>): it replaces the <c>CilFamilies</c> coverage tests.
/// <list type="bullet">
/// <item>every concrete <see cref="BoundStatement"/> kind belongs to exactly one row, and a row names no other type;</item>
/// <item><see cref="EmitFamilies.All"/> is one row per construct family of <see cref="EmitFamily"/>, in order, and each row has a title;</item>
/// <item>every <see cref="FamilySource"/> names a file that exists under <c>src/WiseOwl.Cobol.Lowering</c>, a member that file declares, and no file is owned whole by
/// two families (a shared file is partitioned by member, and then no family owns it whole);</item>
/// <item>a family that is Converted or Lowered has accepted witnesses that exercise it, and each compiles under both IL writers (a Lowered family's are the evidence
/// the promotion bar reads).</item>
/// </list>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class EmitFamiliesDriftTests
{
    private static readonly EmitFamily[] s_constructFamilies = [.. Enum.GetValues<EmitFamily>().Where(f => f is not (EmitFamily.None or EmitFamily.Unconverted))];

    [Fact]
    public void EveryConcreteBoundStatement_BelongsToExactlyOneFamily()
    {
        Type[] statements = [.. typeof(BoundStatement).Assembly.GetTypes()
            .Where(t => typeof(BoundStatement).IsAssignableFrom(t) && !t.IsAbstract && !t.IsInterface)];
        Assert.NotEmpty(statements);
        var owners = EmitFamilies.All.SelectMany(row => row.Nodes.Select(node => (node, row.Family))).ToLookup(p => p.node, p => p.Family);
        List<string> wrong = [.. statements.Where(t => owners[t].Count() != 1)
            .Select(t => $"{t.Name}: {(owners[t].Any() ? string.Join(", ", owners[t]) : "no family")}")];
        wrong.AddRange(owners.Select(g => g.Key).Where(node => !statements.Contains(node)).Select(node => $"{node.Name}: a row names a type that is no concrete bound statement"));
        Assert.True(wrong.Count == 0, "every concrete BoundStatement belongs to exactly one EmitFamilies row:\n" + string.Join("\n", wrong));
    }

    [Fact]
    public void All_IsInFamilyEnumOrder_OneTitledRowPerConstructFamily()
    {
        Assert.Equal(s_constructFamilies, EmitFamilies.All.Select(row => row.Family));
        foreach (EmitFamily family in s_constructFamilies)
        {
            Assert.Equal(family, EmitFamilies.Of(family).Family);
            Assert.False(string.IsNullOrWhiteSpace(EmitFamilies.Of(family).Title), $"{family} has no title");
            Assert.Equal(EmitFamilies.Of(family).Status, EmitFamilyStatuses.Current.Of(family));
        }
        Assert.Throws<ArgumentOutOfRangeException>(() => EmitFamilies.Of(EmitFamily.None));
        Assert.Throws<ArgumentOutOfRangeException>(() => EmitFamilies.Of(EmitFamily.Unconverted));
        Assert.Equal(EmitFamilyStatus.Unconverted, EmitFamilyStatuses.Current.Of(EmitFamily.Unconverted));
    }

    [Fact]
    public void EverySource_ExistsAndDeclaresItsMember_AndNoFileIsOwnedWholeTwice()
    {
        string root = TestRepo.Src("WiseOwl.Cobol.Lowering");
        var wrong = new List<string>();
        foreach ((EmitFamily family, FamilySource source) in EmitFamilies.Sources)
        {
            string path = Path.Combine(root, source.File.Replace('/', Path.DirectorySeparatorChar));
            if (!File.Exists(path)) { wrong.Add($"{family}: {source.File} does not exist"); continue; }
            if (source.Member is { } member)
            {
                string simple = member[(member.LastIndexOf('.') + 1)..];
                if (!File.ReadAllText(path).Contains(simple, StringComparison.Ordinal)) wrong.Add($"{family}: {source.File} does not declare {member}");
            }
        }
        foreach (var group in EmitFamilies.Sources.Where(s => s.Source.Member is null).GroupBy(s => s.Source.File).Where(g => g.Select(s => s.Family).Distinct().Count() > 1))
            wrong.Add($"{group.Key} is owned whole by {string.Join(", ", group.Select(s => s.Family).Distinct())}: partition it by member");
        foreach (var group in EmitFamilies.Sources.GroupBy(s => s.Source.File).Where(g => g.Any(s => s.Source.Member is null) && g.Any(s => s.Source.Member is not null)))
            wrong.Add($"{group.Key} is owned whole and by member");
        Assert.True(wrong.Count == 0, string.Join("\n", wrong));
    }

    /// <summary>⛔ A SPLIT FILE IS PARTITIONED COMPLETELY (kb/Work PB6958): in a file the table owns member by member, every member that writes raw text (the members the hatch ratchet
    /// lists, <c>Architecture/UnconvertedCSharpSites.json</c>, which that ratchet holds equal to the code) is named by exactly one family's row, or is a door
    /// (<see cref="EmitFamilies.Doors"/>) no family owns, never both and never neither. A raw-text member no row names would never be Converted, counted against a family or refused by
    /// WOCA0006, and could keep writing text after every family that touches its file converts. Ownership is the analyzer's (<see cref="ConvertedFamilyRawTextAnalyzer.Owns"/>).
    /// A door must stand in a split file and be named by no row.</summary>
    [Fact]
    public void EveryRawTextMemberOfASplitFile_IsOneFamilysOrADoor()
    {
        const string prefix = "WiseOwl.Cobol.Lowering/";
        var split = EmitFamilies.Sources.Where(s => s.Source.Member is not null).Select(s => s.Source.File).ToHashSet(StringComparer.Ordinal);
        using var json = JsonDocument.Parse(File.ReadAllText(TestRepo.Tests("WiseOwl.Cobol.Tests.RepoDrift", "Architecture", "UnconvertedCSharpSites.json")));
        var wrong = new List<string>();
        foreach (string site in json.RootElement.GetProperty("sites").EnumerateArray().Select(e => e.GetString()!))
        {
            int hash = site.IndexOf('#');
            string file = site[prefix.Length..hash], key = site[(hash + 1)..];
            if (!split.Contains(file)) continue;
            var owners = EmitFamilies.Sources.Where(s => s.Source.File == file && s.Source.Member is { } m && ConvertedFamilyRawTextAnalyzer.Owns(m, key)).Select(s => s.Family).Distinct().ToList();
            bool door = EmitFamilies.Doors.Any(d => d.File == file && ConvertedFamilyRawTextAnalyzer.Owns(d.Member!, key));
            if (owners.Count > 1) wrong.Add($"{file}#{key} is owned by {string.Join(", ", owners)}: name it in one row");
            else if (owners.Count == 0 && !door) wrong.Add($"{file}#{key} writes raw text, and no row of a file the table splits names it: name it in the row of its family, or list it as a door (EmitFamilies.Doors)");
            else if (owners.Count == 1 && door) wrong.Add($"{file}#{key} is a door and is also owned by {owners[0]}");
        }
        foreach (FamilySource door in EmitFamilies.Doors)
        {
            if (door.Member is null || !split.Contains(door.File)) wrong.Add($"the door {door.TableEntry} names no member of a file the table splits");
            else if (EmitFamilies.Sources.Any(s => s.Source.File == door.File && s.Source.Member == door.Member)) wrong.Add($"the door {door.TableEntry} is also a family's source");
        }
        Assert.True(wrong.Count == 0, string.Join("\n", wrong));
    }

    [Fact]
    public void AConvertedOrLoweredFamily_HasWitnessesThatCompileUnderBothWriters()
    {
        var wrong = new List<string>();
        foreach (EmitFamilyRow row in EmitFamilies.All.Where(r => r.Status >= EmitFamilyStatus.Converted))
        {
            CilWitnessProgram[] witnesses = [.. CilWitnesses.All.Where(w => CilCoverageDriftTests.FamiliesExercised(w).Contains(row.Family))];
            if (witnesses.Length == 0) wrong.Add($"{row.Family} is {row.Status}, and no accepted witness exercises it");
            foreach (CilWitnessProgram witness in witnesses)
                CilWitness.WithEach(witness, CilWitness.Cil, compilations =>
                {
                    foreach (CilCompilation c in compilations)
                        if (!c.Result.Success) wrong.Add($"{row.Family}: {CilWitness.Describe(c)}");
                });
        }
        Assert.True(wrong.Count == 0, string.Join("\n", wrong));
    }

    /// <summary>Analyzer WOCA0006 (PB6857, W1-11, PB6954) reads <c>Tree/ConvertedFamilySources.txt</c>: one entry per line after the leading # comment lines, for every source a Converted
    /// or Lowered family owns (<see cref="EmitFamilies.Sources"/>, the one source of truth), a whole file as its repository-root-relative path and one member of a shared file as
    /// <c>path#Type.Member</c> (<see cref="FamilySource.TableEntry"/>). The file's lines equal that set, ordinal and sorted, so a stale or missing entry is red.</summary>
    [Fact]
    public void ConvertedFamilySourcesFile_EqualsTheSourcesOfConvertedAndLoweredFamilies()
    {
        string path = Path.Combine(TestRepo.Src("WiseOwl.Cobol.Lowering"), "Tree", "ConvertedFamilySources.txt");
        string[] actual = [.. File.ReadAllLines(path).Select(l => l.Trim()).Where(l => l.Length > 0 && l[0] != '#')];
        string[] expected = [.. EmitFamilies.All.Where(r => r.Status >= EmitFamilyStatus.Converted)
            .SelectMany(r => r.Sources.Select(s => s.TableEntry)).Distinct(StringComparer.Ordinal).Order(StringComparer.Ordinal)];
        Assert.True(expected.SequenceEqual(actual, StringComparer.Ordinal),
            $"Tree/ConvertedFamilySources.txt must list exactly the sources of Converted and Lowered families, sorted:\nexpected: [{string.Join(", ", expected)}]\nactual:   [{string.Join(", ", actual)}]");
    }

    [Fact]
    public void TheFingerprint_ChangesWithAStatus_AndOnlyWithAStatus()
    {
        EmitFamilyStatuses current = EmitFamilyStatuses.Current;
        Assert.Equal(current.Fingerprint, EmitFamilyStatuses.Current.Fingerprint);
        Assert.Matches("^[0-9a-f]{12}$", current.Fingerprint);
        EmitFamilyStatuses moved = current.With(EmitFamily.Display, EmitFamilyStatus.Converted);
        Assert.NotEqual(current.Fingerprint, moved.Fingerprint);
        Assert.Equal(EmitFamilyStatus.Converted, moved.Of(EmitFamily.Display));
        Assert.Equal(current.Of(EmitFamily.Display), EmitFamilyStatuses.Current.Of(EmitFamily.Display));   // a snapshot: the original is unchanged
        Assert.Equal(current.Fingerprint, moved.With(EmitFamily.Display, current.Of(EmitFamily.Display)).Fingerprint);
        Assert.False(current.AnyLowered);
        Assert.True(current.With(EmitFamily.Move, EmitFamilyStatus.Lowered).AnyLowered);
    }

    /// <summary>A whole-file source and a member source are written as the table's two entry forms (what a member entry owns is the analyzer's to state:
    /// <c>ConvertedFamilyRawTextAnalyzerTests</c>).</summary>
    [Fact]
    public void ASource_IsWrittenAsItsTableEntry()
    {
        const string whole = "src/WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs";
        Assert.Equal(whole, new FamilySource("Verbs/MoveEmitter.cs").TableEntry);
        Assert.Equal(whole + "#MoveEmitter.Emit", new FamilySource("Verbs/MoveEmitter.cs", "MoveEmitter.Emit").TableEntry);
    }

    /// <summary>⛔ THE TEXT BRIDGE HAS A DELETION DATE (kb/Work PB6863, review R1-2): EmitHole (a node inside text) and EmitBuilder.Text (text inside a
    /// node) exist so a family can convert while its callers still compose text. When the last family leaves <see cref="EmitFamilyStatus.Unconverted"/> nothing composes text, and
    /// this test fails until both are deleted.</summary>
    [Fact]
    public void TheTextBridge_IsDeleted_WhenNoFamilyIsUnconverted()
    {
        if (EmitFamilies.All.Any(row => row.Status == EmitFamilyStatus.Unconverted)) return;
        var lowering = typeof(EmitBuilder).Assembly;
        Assert.True(lowering.GetType("WiseOwl.Cobol.Lowering.Tree.EmitHole") is null && typeof(EmitBuilder).GetMethod("Text") is null,
            "no family is Unconverted: delete EmitHole, EmitBuilder.Text, CodeWriter's hole resolution and the printer's HolePrinter (the text bridge, kb/Work PB6863)");
    }
}
