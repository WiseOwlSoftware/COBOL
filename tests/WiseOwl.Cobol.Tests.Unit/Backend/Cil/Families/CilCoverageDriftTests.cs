// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Backend.Cil.Families;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Lowering.Tree.EmitFamily;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ THE CIL LOWERING'S REFUSALS ARE WITNESSED (kb/Work PB6834 P6, PB6855): the interim lowering the CIL back ends still run from the bound tree (until the IL printer
/// replaces it, PB6838 P3) refuses what it does not compile, family by family and shape by shape, by <see cref="EmitFamilies"/>' names. Every refusal the lowering's source
/// can make (each <c>Refuse</c> of <c>CilLowering.Admit</c>, <c>ProgramLowering</c> and <c>StatementLowering</c>, each <c>Unlowered</c> shape, and each refusing arm of
/// <c>StatementLowering.Refused.cs</c>) has a refusal witness that draws it, or is named in <see cref="Unreachable"/> with the reason no program reaches it. The table
/// itself, and the status each family holds, are <c>EmitFamiliesDriftTests</c>'s.
/// The families an accepted witness exercises are READ FROM ITS BOUND TREE, not declared: the program shell always, the zoned integer data family when it describes an
/// item, and the family of every statement of every paragraph (<see cref="FamiliesExercised"/>).
/// </summary>
public sealed class CilCoverageDriftTests
{
    /// <summary>The refusals the lowering's source states that no program can reach today, each with the reason. A row
    /// here that the source no longer states fails <see cref="EveryRefusalTheSourceStates_HasAWitness"/>, so the list
    /// cannot outlive its refusal.</summary>
    internal static readonly IReadOnlyDictionary<(EmitFamily Family, string? Shape), string> Unreachable = new Dictionary<(EmitFamily, string?), string>
    {
        [(ProgramShell, "a program that is not the compilation group's one host entry and main program")] =
            "the one unit of a group is its host entry and main program unless it is a function, a prototype or a contained or attributed program, and each of those is refused first, so the shape is named only when nothing else explains it",
        [(ProgramShell, "a unit whose sign encoding is not the compilation's")] =
            "a group of one unit: the unit's sign encoding is the compilation's",
        [(Tables, "a table")] =
            "a root the source writes is level 01 or 77, where OCCURS is not admitted (probe: COBOL2404, ISO §2023:13.18.38.3 SR1), and the one compiler temporary the lowered statements make (the sending value of a MOVE to several receivers) is elementary and is refused by the level check first (rmovesendval)",
        [(ZonedIntegerData, "an item the compiler synthesized or carries for another unit")] =
            "the level check precedes it, and the compiler temporaries a lowered statement makes are at no level 01 or 77 (rmovesendval draws the level shape for __SENDVAL); no item the source writes carries these facts",
        [(Move, "a MOVE another statement implies, or one that owes table element moves")] =
            "an implied MOVE is bound inside a statement of a refused family; element moves are bound only for a variable-length group sender whose table elements convert (MoveBinder.ElementMovesOf), and the probe (OCCURS DEPENDING groups, PIC 9 elements to PIC X) drew none: its MOVE reached the receiver shape",
        [(FileInputOutput, null)] = "an input-output statement needs a file; a file refuses the unit's admission, and statements are lowered only for an admitted unit",
        [(SortAndMerge, null)] = "SORT, MERGE, RELEASE and RETURN need a sort file; a file refuses the unit's admission, and statements are lowered only for an admitted unit",
        [(ReportWriter, null)] = "the report writer statements need a report file; a file refuses the unit's admission, and statements are lowered only for an admitted unit",
        [(ExceptionStatements, null)] = "RAISE, RESUME and the exception-checked statements give the unit exception machinery, which refuses its admission (probe: rraise), and statements are lowered only for an admitted unit",
        [(Search, null)] = "SEARCH needs a table, and a table's index-name gives the unit its own indexes, which refuse its admission (probe: rsearch drew only EXTERNAL, GLOBAL, BASED and static storage), and statements are lowered only for an admitted unit",
        [(BinderResidue, null)] = "a refused, unsupported or deferred statement fails the compilation before any back end runs",
    }.Where(pair => pair.Value.Length > 0).ToDictionary();

    [Fact]
    public void EveryRefusalTheSourceStates_HasAWitness()
    {
        IReadOnlyList<(EmitFamily Family, string? Shape)> stated = SourceRefusals();
        Assert.NotEmpty(stated);
        (EmitFamily Family, string? Shape)[] drawn = [.. CilRefusalWitnesses.All.SelectMany(w => w.Refusals)];
        // A data shape is drawn with the item's name after it: "<shape> (<name>)".
        bool Drawn((EmitFamily Family, string? Shape) s) => drawn.Any(d => d.Family == s.Family
            && (d.Shape == s.Shape || (s.Shape is not null && d.Shape is not null && d.Shape.StartsWith(s.Shape + " (", StringComparison.Ordinal))));
        List<string> missing = [.. stated.Where(s => !Drawn(s) && !Unreachable.ContainsKey(s)).Select(s => $"{s.Family}: {s.Shape ?? "(the whole family)"}")];
        List<string> stale = [.. Unreachable.Keys.Where(u => !stated.Contains(u)).Select(u => $"{u.Family}: {u.Shape ?? "(the whole family)"} is listed unreachable and the source states no such refusal")];
        List<string> witnessed = [.. Unreachable.Keys.Where(Drawn).Select(u => $"{u.Family}: {u.Shape ?? "(the whole family)"} is listed unreachable and a witness draws it")];
        // A shape refused under the family of the statement a node wraps (StatementLowering.Visit(BoundActivationSite)) is
        // drawn under whichever family its witness's wrapped statement has.
        IReadOnlyList<string> wrapped = WrappedShapes();
        // The pattern below reads the source; one that matched nothing would make this check vacuous (it did once, when the
        // argument of EmitFamilies.Of was renamed), so the arm's existence is asserted, not assumed.
        Assert.True(wrapped.Count > 0, "StatementLowering.cs states no refusal under the family of a wrapped statement "
            + "(_refusals.Refuse(EmitFamilies.Of(<statement>).Family, \"...\")): the arm moved or was renamed; update WrappedShapes");
        missing.AddRange(wrapped.Where(w => !drawn.Any(d => d.Shape == w)).Select(w => $"(the wrapped statement's family): {w}"));
        Assert.True(missing.Count + stale.Count + witnessed.Count == 0, string.Join("\n", [.. missing, .. stale, .. witnessed]));
    }

    /// <summary>The shapes <c>StatementLowering.cs</c> refuses under the family of a statement another node wraps
    /// (<c>_refusals.Refuse(EmitFamilies.Of(written).Family, "...")</c>, whatever the statement's local is named).</summary>
    internal static IReadOnlyList<string> WrappedShapes()
    {
        string statements = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Backend.Cil", "Lowering", "StatementLowering.cs"));
        return [.. Regex.Matches(statements, @"_refusals\.Refuse\(EmitFamilies.Of\([\w.]+\)\.Family,\s*""([^""]+)""").Select(m => m.Groups[1].Value)];
    }

    /// <summary>The families <paramref name="witness"/> exercises, read from its bound tree.</summary>
    internal static IEnumerable<EmitFamily> FamiliesExercised(CilWitnessProgram witness)
    {
        string dir = ScratchDirectory.Create("cil-families-");
        try
        {
            string path = Path.Combine(dir, witness.SourceFile);
            File.WriteAllText(path, witness.Source);
            var compilation = RepositoryCodecTests.BindFile(path, witness.Edition, witness.Format);
            var families = new HashSet<EmitFamily> { ProgramShell };
            foreach (BoundUnit unit in compilation.Units)
            {
                if (unit.Data.Forest.WorkingStorageRoots.Count > 0) families.Add(ZonedIntegerData);
                foreach (var paragraph in unit.Bound.Paragraphs)
                    foreach (BoundStatement statement in paragraph.Statements)
                        families.Add(EmitFamilies.Of(statement).Family);
            }
            return families;
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Every refusal the lowering's source states: each family and shape a <c>Refuse</c> call or an
    /// <c>Unlowered</c> arm names (a refusal with no shape is the whole family), and each refusing arm of
    /// <c>StatementLowering.Refused.cs</c>, by its statement's family.</summary>
    internal static IReadOnlyList<(EmitFamily Family, string? Shape)> SourceRefusals()
    {
        string lowering = TestRepo.Src("WiseOwl.Cobol.Backend.Cil", "Lowering");
        var found = new List<(EmitFamily, string?)>();
        void Add(EmitFamily family, string? shape) { if (!found.Contains((family, shape))) found.Add((family, shape)); }

        string admit = File.ReadAllText(Path.Combine(lowering, "CilLowering.cs"));
        foreach (Match m in Regex.Matches(admit, @"refusals\.Refuse\(EmitFamily\.(\w+)(?:,\s*""([^""]+)"")?\)"))
            Add(Enum.Parse<EmitFamily>(m.Groups[1].Value), m.Groups[2].Success ? m.Groups[2].Value : null);

        string program = File.ReadAllText(Path.Combine(lowering, "ProgramLowering.cs"));
        foreach (Match m in Regex.Matches(program, @"(?:_refusals\.Refuse\(|return \()EmitFamily\.(\w+),\s*""([^""]+)""\)"))
            Add(Enum.Parse<EmitFamily>(m.Groups[1].Value), m.Groups[2].Value);

        Dictionary<string, EmitFamily> byNode = EmitFamilies.All.SelectMany(row => row.Nodes.Select(n => (n.Name, row.Family))).ToDictionary();
        string statements = File.ReadAllText(Path.Combine(lowering, "StatementLowering.cs"));
        // Each arm's text runs from its Visit header to the next; a Refuse(n, "...") in it is that statement's family.
        MatchCollection arms = Regex.Matches(statements, @"public bool Visit\((Bound\w+) n\)");
        for (int i = 0; i < arms.Count; i++)
        {
            int end = i + 1 < arms.Count ? arms[i + 1].Index : statements.Length;
            EmitFamily family = byNode[arms[i].Groups[1].Value];
            foreach (Match m in Regex.Matches(statements[arms[i].Index..end], @"Refuse\(n,\s*""([^""]+)""\)")) Add(family, m.Groups[1].Value);
        }
        string refusedArms = File.ReadAllText(Path.Combine(lowering, "StatementLowering.Refused.cs"));
        foreach (Match m in Regex.Matches(refusedArms, @"public bool Visit\((Bound\w+) n\) => Refuse\(n\);"))
            Add(byNode[m.Groups[1].Value], null);
        return found;
    }
}
