// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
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

    /// <summary>Analyzer WOCA0006 (PB6857, W1-11) reads <c>Tree/ConvertedFamilySources.txt</c>: one repository-root-relative file per line after the leading # comment lines, for every file a Converted or Lowered family owns
    /// (<see cref="EmitFamilies.Sources"/>, the one source of truth). The file's lines equal that set, ordinal and sorted, so a stale or missing entry is red. A file that does
    /// not exist yet (PB6857 adds it) is the empty list.</summary>
    [Fact]
    public void ConvertedFamilySourcesFile_EqualsTheFilesOfConvertedAndLoweredFamilies()
    {
        string path = Path.Combine(TestRepo.Src("WiseOwl.Cobol.Lowering"), "Tree", "ConvertedFamilySources.txt");
        string[] actual = File.Exists(path)
            ? [.. File.ReadAllLines(path).Select(l => l.Trim()).Where(l => l.Length > 0 && l[0] != '#')]
            : [];
        string[] expected = [.. EmitFamilies.All.Where(r => r.Status >= EmitFamilyStatus.Converted)
            .SelectMany(r => r.Sources.Select(s => "src/WiseOwl.Cobol.Lowering/" + s.File)).Distinct(StringComparer.Ordinal).Order(StringComparer.Ordinal)];
        Assert.True(expected.SequenceEqual(actual, StringComparer.Ordinal),
            $"Tree/ConvertedFamilySources.txt must list exactly the files of Converted and Lowered families, sorted:\nexpected: [{string.Join(", ", expected)}]\nactual:   [{string.Join(", ", actual)}]");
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

    [Fact]
    public void ASourceOwnsItsMembers_ByFileOrByMemberPrefix()
    {
        var whole = new FamilySource("Verbs/MoveEmitter.cs");
        var part = new FamilySource("Roslyn/PlaceRenderer.cs", "PlaceRenderer.Index");
        Assert.True(whole.Owns("Verbs/MoveEmitter.cs", "MoveEmitter.Emit(BoundMove)"));
        Assert.False(whole.Owns("Verbs/SetEmitter.cs", "MoveEmitter.Emit(BoundMove)"));
        Assert.True(part.Owns("Roslyn/PlaceRenderer.cs", "PlaceRenderer.Index(Place, int)"));
        Assert.True(part.Owns("Roslyn/PlaceRenderer.cs", "PlaceRenderer.Index.Nested(int)"));
        Assert.False(part.Owns("Roslyn/PlaceRenderer.cs", "PlaceRenderer.IndexOf(Place)"));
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
