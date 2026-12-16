// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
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
using WiseOwl.Cobol.Lowering.DataDivision;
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
/// by construction (the whole-population oracle then holds the whole file). The census floors guard against a witness set that stopped witnessing: every segment kind the builder supports is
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

    /// <summary>The census's name for a bit or national group's place, whose store is its value's (<c>FromBits</c> / <c>FromNat</c>, kb/Work PB6874): the witness set must hold one.</summary>
    private const string GroupValueStore = "BitOrNationalGroupValueStore";

    /// <summary>The census's names for a REDEFINES view read and written through its byte window (kb/Work PB6878), at a constant offset and at one displaced by a subscript: the witness
    /// set must hold one of each.</summary>
    private const string ByteWindow = "ByteWindowView", ByteWindowSubscripted = "ByteWindowViewSubscripted";

    /// <summary>The census's names for an elementary item viewed as the bytes it occupies (kb/Work PB6878): a numeric item's image (<see cref="NumericImagePlace"/>, the inner of a
    /// reference modification over it and of a RENAMES span's leaf) and a national item's UTF-16BE pairs (<see cref="NationalBytesPlace"/>): the witness set must hold one of each.</summary>
    private const string NumericImage = "NumericImageView", NationalBytes = "NationalBytesView";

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
            // The first edition the case is accepted at: a list's first or the `{from: <edition>}` start (DESIGN-conformance-suite.md section 3.5).
            var accepted = Regex.Match(text, @"^\s*\*>\s*accept:\s*(?:\[\s*|\{\s*from:\s*)(\d+)", RegexOptions.Multiline);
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
        foreach (var kind in new[] { nameof(RootFieldSegment), nameof(MemberSegment), nameof(FixedTableSegment), nameof(CarrierValueSegment), "GuardedCarrierRoot", GroupValueStore, ByteWindow, ByteWindowSubscripted,
                     NumericImage, NationalBytes })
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
                if (place is not (MemberPlace or DynTablePlace or RedefViewPlace { Coding: null })) continue;
                CompareOne(census, program, unit, item, place);
                // the views PlaceBuilder lays over an elementary leaf as its storage bytes (PlaceBuilder.SpanLeafPlace, RefModBinder): a numeric item's image, a national item's pairs
                if (place is RedefViewPlace || item.IsGroup) continue;
                Place bytes = item.Pic is { Category: PicCategory.Numeric } ? new NumericImagePlace(place) : place;
                if (item.Pic is { Usage: Usage.National }) bytes = new NationalBytesPlace(bytes);
                if (bytes != place) CompareOne(census, program, unit, item, bytes);
            }
        }
    }

    private static void CompareOne(Census census, string program, BoundUnit unit, DataItem item, Place place)
    {
        var elementary = place;
        while (elementary is NumericImagePlace or NationalBytesPlace) elementary = ((PlaceDecorator)elementary).Inner;
        var path = elementary switch { MemberPlace m => m.Path, DynTablePlace d => d.Path, _ => ((RedefViewPlace)elementary).Backing };
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var tree = new PlaceTree(b, Self.QualifiedName, unit.Data.StorageTier.StaticRootFields, unit.Data.StorageTier.StaticIndexCells,
            TreeEmission.ProfileOwners(unit.Data, Self.QualifiedName, []), ProgramClassEmitter.ReferenceBridges(unit), WiseOwl.Cobol.Lowering.Verbs.OoEmitter.CellBackingBridges(unit.Data), WiseOwl.Cobol.Lowering.Verbs.OoEmitter.CellProperties(unit.Data), []);
        var printer = new CSharpExprPrinter(Self.QualifiedName);
        string readText, writeText;
        string readTree, writeTree;
        EmitExpr readNode;
        EmitStmt writeNode;
        try
        {
            // The text first: a place the text renders is the only one the tree is owed.
            readText = PlaceRenderer.Read(place);
            writeText = PlaceRenderer.Write(place, "RHS");
        }
        catch (Exception e) when (e is InvalidOperationException or NotSupportedException) { return; }
        try
        {
            readNode = tree.Read(place);
            readTree = printer.Print(readNode);
            // A bit or national group receives its value, boolean or national positions (§2023:13.18.29.4 GR1b, GR2b), through FromBits / FromNat: not its record struct.
            // A REDEFINES view's byte window receives the characters of its window (§2023:13.18.44.4 GR1).
            // A byte view receives the bytes it views.
            EmitType rhsType = item.IsAsIfElementary || place is RedefViewPlace or NumericImagePlace or NationalBytesPlace
                ? new PrimitiveType(Primitive.String) : StorageTypes.Of(StorageType.OfElement(item));
            var rhsLocal = b.NewLocal("RHS", rhsType);
            writeNode = tree.Write(place, b.Load(b.LocalAt(rhsLocal)));
            writeTree = CSharpStmtPrinter.OneLine(writeNode, printer);
            // The emit-tree checker, B2 included, holds the trees a family records: the read as a local's initializer, the write after the local it stores.
            foreach (var finding in EmitTreeChecker.Check(RecordedModule(readNode, writeNode)))
                census.Mismatches.Add($"{program} {item.CobolName ?? item.ClrName}: the checker finds {finding}");
        }
        catch (NotSupportedException e)
        {
            // Only the named refusals: a guarded root, a foreign dynamic length, a local no family declared, a position of no stated type.
            census.Declined[e.Message[..Math.Min(80, e.Message.Length)]] = census.Declined.GetValueOrDefault(e.Message[..Math.Min(80, e.Message.Length)]) + 1;
            return;
        }
        foreach (var segment in path.Segments)
        {
            census.SegmentKinds.Add(segment.GetType().Name);
            if (segment is RootSegment { Guard: { } guard }) census.SegmentKinds.Add(guard.PassesCarrier ? "GuardedCarrierRoot" : "GuardedStorageRoot");
        }
        if (item.IsAsIfElementary) census.SegmentKinds.Add(GroupValueStore);
        if (place is RedefViewPlace view) census.SegmentKinds.Add(view.Offset is PositionOffset { Terms.Count: > 0 } ? ByteWindowSubscripted : ByteWindow);
        else if (place is NationalBytesPlace) census.SegmentKinds.Add(NationalBytes);
        else if (place is NumericImagePlace) census.SegmentKinds.Add(NumericImage);
        else CheckTypes(census, program, item, path);
        foreach (var (text, built, node, what) in new (string, string, EmitNode, string)[] { (readText, readTree, readNode, "read"), (writeText, writeTree, writeNode, "write") })
        {
            census.Compared++;
            if (text == built) census.Exact++;
            if (text == built) { }
            else if (!SameAsTree(text, built, node))
                census.Mismatches.Add($"{program} {item.CobolName ?? item.ClrName} {what}: text [{text}] tree [{built}]");
            else census.SegmentKinds.Add("ParenthesisOnly");
        }
    }

    /// <summary>The comparison that lets the tree's print differ from the text only by the conversions the text leaves to C# (<c>SameAsTree</c>) is not blind: a tree that drops a
    /// widening the text writes, or adds one the text does not write, is a mismatch.</summary>
    [Fact]
    public void ADroppedWidening_AndASpuriousCast_AreNotTakenForTheTextsConversions()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var i = b.Load(b.LocalAt(b.NewLocal("i", new PrimitiveType(Primitive.Int32))));
        var eight = b.Constant(new PrimitiveType(Primitive.Int32), 8);
        var printer = new CSharpExprPrinter(Self.QualifiedName);
        // the text widens the local before it multiplies: a tree that multiplies two ints wraps where the text does not
        var widened = b.Binary(BinaryOp.Multiply, b.Convert(i, new PrimitiveType(Primitive.Int64), ConversionKind.NumericWiden), b.Convert(eight, new PrimitiveType(Primitive.Int64), ConversionKind.NumericWiden));
        Assert.True(SameAsTree("(long)i * 8", printer.Print(widened), widened));
        var dropped = b.Binary(BinaryOp.Multiply, i, eight);
        Assert.False(SameAsTree("(long)i * 8", printer.Print(dropped), dropped));
        // a widening of a local that the text does not write is no conversion the text leaves to C#
        var spurious = b.Binary(BinaryOp.Add, b.Convert(i, new PrimitiveType(Primitive.Int64), ConversionKind.NumericWiden), b.Constant(new PrimitiveType(Primitive.Int64), 8L));
        Assert.False(SameAsTree("i + 8", printer.Print(spurious), spurious));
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
        var tree = new PlaceTree(b, Self.QualifiedName, new HashSet<string>(), new HashSet<string> { "IX2" }, new Dictionary<string, string> { [item.ProfileName] = Self.QualifiedName }, new HashSet<string>(), new Dictionary<string, bool>(), new Dictionary<string, bool>(), []);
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
            var node = tree.PositionOf(position);
            Assert.True(SameAsTree(text, built, node), $"{position.GetType().Name}: text [{text}] tree [{built}]");
        }
    }

    /// <summary>The module the checker sees when a family records its trees (kb/Work PB6863): one unit of unconverted text whose recording holds the write as a converted statement
    /// and the read as the hole of a line, which the checker checks as fragments (<see cref="EmitBodyChecker.ForFragment"/>).</summary>
    private static EmitModule RecordedModule(EmitExpr read, EmitStmt write)
    {
        var recording = ImmutableArray.Create(
            new RecordedOperation(RecordedKind.Statement, Node: write),
            new RecordedOperation(RecordedKind.Line, "read", Holes: [read]));
        return new EmitModule([new EmitUnit("place", new UnconvertedStatements(recording, "PlaceTreeDriftTests") { Origin = EmitFamily.Unconverted })],
            new ModuleDecl("PlaceTreeWitness", [], []) { Origin = EmitFamily.Unconverted });
    }

    /// <summary>Whether the text of a place and the printer's text of its tree <paramref name="node"/> are the same C# (see <see cref="SameAsTree(string, string, EmitNode)"/>).</summary>
    internal static void AssertSameAsTree(string text, CSharpExprPrinter printer, EmitPlace node)
    {
        string built = printer.Print(node);
        Assert.True(SameAsTree(text, built, node), $"the tree path differs from the text path: text [{text}] tree [{built}]");
    }

    /// <summary>
    /// Whether <paramref name="text"/> (<see cref="PlaceRenderer"/>'s) and <paramref name="built"/> (the printer's text of <paramref name="node"/>) are one C# syntax tree once parentheses
    /// are ignored, and the casts to <c>long</c> and <c>Occurrence</c> are accounted for. The text leaves a conversion to C# where C# applies it itself
    /// (<c>CobolTable.At(t, 1)</c>, a position passed as an <c>Occurrence</c>) and writes the one cast it needs: the <c>(long)</c> of a local that a position's arithmetic reads as a <c>long</c>
    /// (<c>(long)i * 8</c>). Since B2 (DESIGN-emit-tree.md section 5) allows no implicit conversion in an argument, the tree states each as a cast. So the shapes are compared with those
    /// casts removed from both sides, and the casts are compared by number: the tree has exactly the text's, plus one for each conversion the tree marks <c>NumericWiden</c> or
    /// <c>UserDefined</c> other than the widening of a local the text writes. A widening the tree drops (a <c>long</c> multiply turned into a wrapping <c>int</c> one) leaves the tree one cast
    /// short, and a cast the tree adds that the text does not leave to C# leaves it one over.
    /// </summary>
    internal static bool SameAsTree(string text, string built, EmitNode node) =>
        Shape(text) == Shape(built) && Casts(built) - Casts(text) == ConversionsTheTextLeavesToCSharp(EmitTreeDump.Dump(node));

    private static int Casts(string text)
    {
        var root = CSharpSyntaxTree.ParseText("class C { void M() { " + (text.EndsWith(';') ? text : "_ = " + text + ";") + " } }").GetRoot();
        return root.DescendantNodes().OfType<CastExpressionSyntax>().Count(c => LeftToCSharp(c.Type.ToString()));
    }

    /// <summary>The conversions of a tree's dump that the text writes no cast for: each <c>Conversion</c> of kind <c>NumericWiden</c> or <c>UserDefined</c>, less each <c>NumericWiden</c>
    /// whose operand is the load of a place (the <c>(long)</c> the text writes before a local).</summary>
    private static int ConversionsTheTextLeavesToCSharp(string dump)
    {
        var lines = dump.Split('\n', StringSplitOptions.RemoveEmptyEntries);
        var node = new Regex(@"^(\s*)(?:- |[A-Za-z]+: )?([A-Z][A-Za-z]*)$");
        int count = 0;
        for (int i = 0; i < lines.Length; i++)
        {
            var at = node.Match(lines[i]);
            if (!at.Success || at.Groups[2].Value != "Conversion") continue;
            int indent = at.Groups[1].Length;
            // the node's own properties are the lines one level in: an operand's dump holds a Kind of its own deeper
            var children = lines.Skip(i + 1).TakeWhile(l => l.Length - l.TrimStart().Length > indent)
                .Where(l => l.Length - l.TrimStart().Length == indent + 2).Select(l => l.Trim()).ToArray();
            string kind = children.First(l => l.StartsWith("Kind = ", StringComparison.Ordinal));
            string operand = children.First(l => l.StartsWith("Operand: ", StringComparison.Ordinal));
            if (kind == "Kind = UserDefined" || (kind == "Kind = NumericWiden" && operand != "Operand: Load")) count++;
        }
        return count;
    }

    /// <summary>The casts a conversion C# applies itself is written as: to <c>long</c>, to <c>Occurrence</c>, and the <c>Int128</c> a native binary item's value widens to when a
    /// call takes the wide overload (<c>CobolNum.FormatImage</c> of a <c>long</c> item's image, kb/Work PB6878).</summary>
    private static bool LeftToCSharp(string type) => type is "long" or "Occurrence" or "Int128";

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
            if (n.AsNode() is CastExpressionSyntax { Type: PredefinedTypeSyntax or IdentifierNameSyntax } cast && LeftToCSharp(cast.Type.ToString())) { Walk(cast.Expression); return; }
            shape.Append('{').Append(n.Kind()).Append(' ');
            foreach (var child in n.ChildNodesAndTokens()) Walk(child);
            shape.Append('}');
        }
        Walk(root);
        return shape.ToString();
    }
}
