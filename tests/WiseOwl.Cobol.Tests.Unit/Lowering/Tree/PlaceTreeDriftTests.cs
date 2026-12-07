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
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE TREE PLACE IS THE TEXT PLACE (kb/Work PB6869, PB6838; DESIGN-emit-tree.md section 4). <see cref="PlaceTree"/> builds the read, the write and the path of an elementary place as
/// emit-tree nodes typed from the access path's own facts; <see cref="PlaceRenderer"/> still writes them as text for the families not yet converted. For every elementary and table-element
/// place of a FIXED witness set of programs (the conformance-suite cases named in <c>PlaceTreeWitnesses.txt</c>, which hold every kind of table, subscript and root the compiler binds, and the one program of
/// <c>ModelAccessStructureTests</c> that holds a carrier-resident formal), the C# printer's text of the tree must be the text, so the conversion of a caller is behaviour-neutral
/// by construction (the PB2116 oracle then holds the whole file). The census floors guard against a witness set that stopped witnessing: every segment kind the builder supports is
/// seen, and at least 3,000 places are compared.
/// <para>Equality is the exact text, except where the text and the printer write the SAME expression with different parentheses (a position's arithmetic, which the text parenthesizes as the
/// source wrote it and the printer as the structure needs): those are compared as C# syntax with parentheses ignored, and the test counts them so a regression of the exact form shows.</para>
/// </summary>
[Trait("Sweep", "tree")]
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


    /// <summary>The fixed witness set: the conformance-suite cases (paths under <c>conformance-suite/cases</c>) <c>PlaceTreeWitnesses.txt</c> names, one per line. It does not move when the suite
    /// grows; a case is added by a line, and a line whose case is gone fails the test. The census floors say when the set stopped witnessing.</summary>
    private static List<string> Witnesses() =>
        [.. File.ReadAllLines(TestRepo.At("tests", "WiseOwl.Cobol.Tests.Unit", "Lowering", "Tree", "PlaceTreeWitnesses.txt")).Where(l => l.Length > 0 && l[0] != '#')
            .Select(l => TestRepo.At(["conformance-suite", "cases", .. l.Split('/')]))];

    private static readonly ModuleType Self = new("PlaceTreeWitness");

    /// <summary>One place of the census and the verdict on it.</summary>
    private sealed record Compared(string Program, string Item, string Kind, string Text, string Tree, bool Exact);

    [Fact]
    public void EveryElementaryPlaceOfTheWitnessSet_PrintsAsThePlaceRendererWritesIt()
    {
        var census = new Census();
        var cases = Witnesses();
        Assert.All(cases, c => Assert.True(File.Exists(c), $"the witness case {c} is gone"));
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
        Assert.True(census.TypesChecked >= 1000, $"only {census.TypesChecked} places had their segment types checked");
        Assert.True(census.Compared >= 3000, $"only {census.Compared} places compared; the witness set stopped witnessing");
        foreach (var kind in new[] { nameof(RootFieldSegment), nameof(MemberSegment), nameof(FixedTableSegment), nameof(CarrierValueSegment) })
            Assert.True(census.SegmentKinds.Contains(kind), $"no place of the witness set has a {kind}");
    }

    /// <summary>The types the segments carry are the item's declared ones: the segment naming the item's own field has the type its field is declared with
    /// (<c>EmitFieldType</c>), and a table step (or a field with no table) the type of one occurrence (<c>EmitElementType</c>). The printer never prints these, so the text comparison
    /// cannot see a producer that used the field type where the element type belongs.</summary>
    private static void CheckTypes(Census census, string program, DataItem item, AccessPath path)
    {
        var segments = path.Segments.ToArray();
        int owner = -1;
        for (int i = 0; i < segments.Length; i++) if (segments[i] is RootFieldSegment or MemberSegment or LocalRootSegment) owner = i;
        if (owner < 0 || segments[owner].Type is StorageType.CarrierPointer) return;   // a carrier-resident formal's field is the pointer, not the item's own type
        static string Text(StorageType t) => CSharpTypeText.Of(StorageTypes.Of(t)).Replace("WiseOwl.Cobol.Runtime.", "");
        // an object reference is declared nullable in the text; the tree type is the class
        static string Declared(string text) => text.TrimEnd('?');
        string field = Text(segments[owner].Type);
        if (field != Declared(item.EmitFieldType())) census.Mismatches.Add($"{program} {item.ClrName}: the field segment is {field}, declared {item.EmitFieldType()}");
        var last = segments[^1];
        if (last is FixedTableSegment or DynTableSegment && Text(last.Type) != Declared(item.EmitElementType()))
            census.Mismatches.Add($"{program} {item.ClrName}: the table step is {Text(last.Type)}, declared {item.EmitElementType()}");
        census.TypesChecked++;
    }

    private sealed class Census
    {
        public int Compared, Exact, TypesChecked;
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
        CheckTypes(census, program, item, path);
        foreach (var (text, built, what) in new[] { (readText, readTree, "read"), (writeText, writeTree, "write") })
        {
            census.Compared++;
            if (text == built) census.Exact++;
            if (text == built) { }
            else if (!SameIgnoringParentheses(text, built))
                census.Mismatches.Add($"{program} {item.CobolName ?? item.ClrName} {what}: text [{text}] tree [{built}]");
            else census.SegmentKinds.Add("ParenthesisOnly");
        }
    }

    /// <summary>Every shape of position an elementary place's subscript can take (the census witnesses constants, index cells and item reads; the arithmetic, the locals and the wide constant
    /// are the compiler's own loops and the largest literals, which the suite's cases rarely reach): the tree's print is <see cref="PositionRenderer"/>'s text, the arithmetic as the same
    /// expression with the parentheses the structure needs.</summary>
    [Fact]
    public void EveryPositionShape_PrintsAsThePositionRendererWritesIt()
    {
        var item = new DataItem { Level = 1, CobolName = "S", ClrName = "S", Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 4, Digits: 4, Scale: 0, Signed: false) };
        var read = new AccessPath([TestSegments.RootField("S", StorageType.OfField(item))]);
        var counter = new StatementLocal(StatementLocalRole.InitializeOccurrence, 1);
        var vector = new LocalVector(new StatementLocal(StatementLocalRole.TableAllIndices, 2));
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var tree = new PlaceTree(b, Self.QualifiedName, new HashSet<string>(), new HashSet<string> { "IX2" });
        tree.Declare(counter, b.NewLocal(LocalNames.Of(counter), new PrimitiveType(Primitive.Int32)));
        tree.Declare(vector.Local, b.NewLocal(LocalNames.Of(vector.Local), new ArrayType(new PrimitiveType(Primitive.Int64))));
        var printer = new CSharpExprPrinter(Self.QualifiedName);
        Position one = new PositionConstant(1);
        Position[] positions =
        [
            new PositionConstant(7), new PositionWideConstant(Int128.Parse("123456789012345678901234567890", CultureInfo.InvariantCulture)), new PositionIndexCell("IX1"),
            new PositionIndexCell("IX2"), new PositionItemRead(read, item, PositionReadForm.Subscript), new PositionItemRead(read, item, PositionReadForm.RefMod),
            new PositionItemRead(read, item, PositionReadForm.Digits), new PositionLocal(counter), new PositionLocal(counter, AsLong: true), new PositionLocalElement(vector, 1),
            new PositionBinary(new PositionLocal(counter, AsLong: true), PositionOperator.Add, one),
            new PositionGroup(new PositionBinary(new PositionLocal(counter, AsLong: true), PositionOperator.Add, one)),
            new PositionBinary(new PositionGroup(new PositionBinary(new PositionLocal(counter, AsLong: true), PositionOperator.Subtract, one)), PositionOperator.Multiply, new PositionConstant(8)),
            new PositionBinary(new PositionConstant(4), PositionOperator.Add, new PositionBinary(new PositionLocal(counter, AsLong: true), PositionOperator.Multiply, new PositionConstant(2))),
            new PositionNegate(new PositionGroup(new PositionBinary(new PositionLocal(counter, AsLong: true), PositionOperator.Add, one))),
        ];
        foreach (var position in positions)
        {
            string text = PositionRenderer.Render(position);
            string built = printer.Print(tree.PositionOf(position));
            Assert.True(SameIgnoringParentheses(text, built), $"{position.GetType().Name}: text [{text}] tree [{built}]");
        }
    }

    /// <summary>Whether two C# texts are the same syntax tree once parentheses, trivia and the widening casts to <c>long</c> and <c>Occurrence</c> are ignored. The text writes a position
    /// where C# applies those conversions itself (<c>CobolTable.At(t, 1)</c>); the tree states each conversion and, since B2 (DESIGN-emit-tree.md section 5) allows no implicit one in an
    /// argument, prints it as a cast. A caller that converts a family prints the casts C# needs, so the oracle on the generated code, not this text, holds the family.</summary>
    internal static bool SameIgnoringParentheses(string a, string b) => Shape(a) == Shape(b);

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
            if (n.AsNode() is CastExpressionSyntax { Type: PredefinedTypeSyntax or IdentifierNameSyntax } cast && cast.Type.ToString() is "long" or "Occurrence") { Walk(cast.Expression); return; }
            shape.Append('{').Append(n.Kind()).Append(' ');
            foreach (var child in n.ChildNodesAndTokens()) Walk(child);
            shape.Append('}');
        }
        Walk(root);
        return shape.ToString();
    }
}
