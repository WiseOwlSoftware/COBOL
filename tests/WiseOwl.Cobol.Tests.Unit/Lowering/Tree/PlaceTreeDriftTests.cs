// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE TREE PLACE IS THE TEXT PLACE (kb/Work PB6869, PB6838; DESIGN-emit-tree.md section 4.3). <see cref="PlaceTree"/> builds the read, the write and the path of an elementary place as
/// emit-tree nodes typed from the access path's own facts; <see cref="PlaceRenderer"/> still writes them as text for the families not yet converted. For every elementary and table-element
/// place of a FIXED witness set of programs (the NIST programs named below, which hold every kind of table, subscript and root the compiler binds, and the one program of
/// <c>ModelAccessStructureTests</c> that holds a carrier-resident formal), the C# printer's text of the tree must be the text, so the conversion of a caller is behaviour-neutral
/// by construction (the PB2116 oracle then holds the whole file). The census floors guard against a witness set that stopped witnessing: every segment kind the builder supports is
/// seen, and at least 3,000 places are compared.
/// <para>Equality is the exact text, except where the text and the printer write the SAME expression with different parentheses (a position's arithmetic, which the text parenthesizes as the
/// source wrote it and the printer as the structure needs): those are compared as C# syntax with parentheses ignored, and the test counts them so a regression of the exact form shows.</para>
/// </summary>
public sealed class PlaceTreeDriftTests(Xunit.Abstractions.ITestOutputHelper output)
{
    private const string CarrierSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB6869A.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 T.
                  05 E OCCURS 3.
                     10 G.
                        15 K PIC 9.
               LINKAGE SECTION.
               01 L-X PIC 9(4) GLOBAL.
               PROCEDURE DIVISION USING L-X.
                   GOBACK.
        """;


    /// <summary>Every <see cref="Stride"/>th conformance-suite case, in ordinal path order, that accepts an edition: a fixed RULE over the committed suite, the same on every machine, which grows with
    /// the suite; the census floors say when it stopped witnessing.</summary>
    private const int Stride = 12;

    private static readonly ModuleType Self = new("PlaceTreeWitness");

    /// <summary>One place of the census and the verdict on it.</summary>
    private sealed record Compared(string Program, string Item, string Kind, string Text, string Tree, bool Exact);

    [Fact]
    public void EveryElementaryPlaceOfTheWitnessSet_PrintsAsThePlaceRendererWritesIt()
    {
        var census = new Census();
        var cases = Directory.EnumerateFiles(TestRepo.At("conformance-suite", "cases"), "*.cob", SearchOption.AllDirectories)
            .OrderBy(f => f, StringComparer.Ordinal).Where((_, i) => i % Stride == 0).ToList();
        int bound = 0;
        foreach (string path in cases)
        {
            string text = File.ReadAllText(path);
            var accepted = Regex.Match(text, @"^\s*\*>\s*accept:\s*\[\s*(\d+)", RegexOptions.Multiline);
            if (!accepted.Success) continue;   // a case refused at every edition binds to no program
            int year = int.Parse(accepted.Groups[1].Value, CultureInfo.InvariantCulture);
            BoundCompilation compilation;
            try { compilation = RepositoryCodecTests.BindFile(path, year == 1985 ? 85 : year, TestSourceFormat.OfSuiteCase(text)); }
            catch (Exception e) when (e is not OutOfMemoryException) { continue; }   // a case that does not bind in the test host (it needs a library, or checks a refusal)
            bound++;
            Compare(census, Path.GetFileName(path), compilation);
        }
        Assert.True(bound >= cases.Count / 2, $"only {bound} of {cases.Count} witness cases bind");
        Compare(census, "PB6869A", RepositoryCodecTests.Bind(CarrierSource, 2023));

        output.WriteLine($"compared {census.Compared}, exact {census.Exact}, segments {string.Join(",", census.SegmentKinds.Order())}");
        foreach (var (why, count) in census.Declined.OrderByDescending(d => d.Value)) output.WriteLine($"declined {count}: {why}");
        Assert.True(census.Mismatches.Count == 0, census.Mismatches.Count + " places print differently:\n" + string.Join("\n", census.Mismatches.Take(20)));
        Assert.True(census.Compared >= 3000, $"only {census.Compared} places compared; the witness set stopped witnessing");
        foreach (var kind in new[] { nameof(RootFieldSegment), nameof(MemberSegment), nameof(FixedTableSegment), nameof(CarrierValueSegment) })
            Assert.True(census.SegmentKinds.Contains(kind), $"no place of the witness set has a {kind}");
        Assert.True(census.Exact >= census.Compared * 9 / 10, $"only {census.Exact} of {census.Compared} places print exactly as the text does");
    }

    private sealed class Census
    {
        public int Compared, Exact;
        public readonly HashSet<string> SegmentKinds = [];
        public readonly List<string> Mismatches = [];
        public readonly Dictionary<string, int> Declined = [];
    }

    private static void Compare(Census census, string program, BoundCompilation compilation)
    {
        foreach (var unit in compilation.Units)
        {
            var roots = unit.Data.Forest.Roots.Concat(unit.Data.Linkage.Roots);
            foreach (var item in roots.SelectMany(DataItem.SelfAndDescendantsOf))
            {
                Place? place;
                try
                {
                    place = item.SubscriptArity == 0
                        ? unit.Places.Of(item)
                        : unit.Places.Window(item, [.. Enumerable.Range(0, item.SubscriptArity).Select(i => (Position)new PositionConstant(i + 1))]);
                }
                catch (InvalidOperationException) { continue; }   // an item the place table never saw (a level-88, a renames): no place to compare
                if (place is not (MemberPlace or DynTablePlace)) continue;
                CompareOne(census, program, unit, item, place);
            }
        }
    }

    private static void CompareOne(Census census, string program, BoundUnit unit, DataItem item, Place place)
    {
        var path = place is MemberPlace m ? m.Path : ((DynTablePlace)place).Path;
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var tree = new PlaceTree(b, Self.QualifiedName, unit.Data.StorageTier.StaticRootFields, unit.Data.StorageTier.StaticIndexCells);
        var printer = new CSharpExprPrinter(Self.QualifiedName);
        string readText, writeText;
        string readTree, writeTree;
        try
        {
            // The text first: a place the text renders is the only one the tree is owed.
            readText = PlaceRenderer.Read(place);
            writeText = PlaceRenderer.Write(place, "RHS");
        }
        catch (Exception e) when (e is InvalidOperationException or NotSupportedException) { return; }
        try
        {
            readTree = printer.Print(tree.Read(place));
            var rhs = b.Load(b.LocalAt(b.NewLocal("RHS", StorageTypes.Of(StorageType.OfElement(item)))));
            writeTree = CSharpStmtPrinter.OneLine(tree.Write(place, rhs), printer);
        }
        catch (NotSupportedException e)
        {
            // Only the named refusals: a guarded root, a foreign dynamic length, a bit or national group, a local no family declared, a position of no stated type.
            census.Declined[e.Message[..Math.Min(80, e.Message.Length)]] = census.Declined.GetValueOrDefault(e.Message[..Math.Min(80, e.Message.Length)]) + 1;
            return;
        }
        foreach (var segment in path.Segments) census.SegmentKinds.Add(segment.GetType().Name);
        foreach (var (text, built, what) in new[] { (readText, readTree, "read"), (writeText, writeTree, "write") })
        {
            census.Compared++;
            if (text == built) census.Exact++;
            else if (!SameIgnoringParentheses(text, built))
                census.Mismatches.Add($"{program} {item.CobolName ?? item.ClrName} {what}: text [{text}] tree [{built}]");
            else census.SegmentKinds.Add("ParenthesisOnly");
        }
    }

    /// <summary>Whether two C# texts are the same syntax tree once parentheses and trivia are ignored.</summary>
    private static bool SameIgnoringParentheses(string a, string b) => Shape(a) == Shape(b);

    private static string Shape(string text)
    {
        var root = CSharpSyntaxTree.ParseText("class C { void M() { " + (text.EndsWith(';') ? text : "_ = " + text + ";") + " } }").GetRoot();
        var shape = new StringBuilder();
        void Walk(SyntaxNodeOrToken n)
        {
            if (n.IsToken)
            {
                if (!n.AsToken().IsKind(SyntaxKind.OpenParenToken) && !n.AsToken().IsKind(SyntaxKind.CloseParenToken)) shape.Append(n.AsToken().Text).Append(' ');
                return;
            }
            if (n.AsNode() is ParenthesizedExpressionSyntax p) { Walk(p.Expression); return; }
            shape.Append('{').Append(n.Kind()).Append(' ');
            foreach (var child in n.ChildNodesAndTokens()) Walk(child);
            shape.Append('}');
        }
        Walk(root);
        return shape.ToString();
    }
}
