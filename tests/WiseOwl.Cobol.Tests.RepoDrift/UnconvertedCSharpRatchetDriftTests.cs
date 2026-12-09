// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.PortableExecutable;
using System.Text.Json;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Microsoft.CodeAnalysis.Diagnostics;
using Microsoft.CodeAnalysis.Text;
using WiseOwl.Cobol.Analyzers;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ THE MIGRATION HATCH ONLY SHRINKS (kb/Work PB6838 decision 7, PB6848; DESIGN-emit-tree.md §5; the plan's section 2.5). A Roslyn semantic walk over
/// <c>src/WiseOwl.Cobol.Lowering</c> lists every member that writes raw C# text, that is, that calls a text-recording method of the emitters' writer (<c>CodeWriter</c>) or makes an
/// <c>UnconvertedStatements</c>, <c>UnconvertedExpr</c> or <c>UnconvertedMembers</c> node (by <c>new</c>, through <c>EmitBuilder</c>, or by opening or closing a run of text,
/// <c>CodeWriter.OpenMembers</c>/<c>OpenStatements</c> and the run's <c>Close</c>, kb/Work PB6902 review R1-3: a member that opens a run and hands the writer to an unconverted
/// producer makes a door though it writes no line itself, so it stays a site until it opens no run), keyed <c>file#Type.Member(ParameterTypes)</c> by its full
/// signature, so a new overload of a listed member, or a member of a same-named nested type, is a new member. The committed file <c>Architecture/UnconvertedCSharpSites.json</c>
/// lists the members allowed to, seeded with the members that wrote text when the lowering assembly was made (kb/Work PB6839).
/// <list type="bullet">
/// <item>A member may LEAVE the list: it was converted, and the list follows (a stale entry fails here, so the list is never wider than the code).</item>
/// <item>A new member may NOT join it: new lowering code is written against <c>EmitBuilder</c> (DESIGN-emit-tree.md §4).</item>
/// <item>How many raw calls an allowed member makes is not pinned: a fix to an unconverted emitter adds no friction.</item>
/// </list>
/// The recorder's own file (<c>CodeWriter.cs</c>) and the builder's (<c>EmitBuilder.cs</c>, whose <c>Unconverted</c> factories are the one door the hatch nodes are made through)
/// are the mechanism, not its users, and are not read. That a member of a Converted or Lowered family writes no raw text is not judged here: analyzer WOCA0006
/// (<c>ConvertedFamilyRawTextAnalyzer</c>, kb/Work PB6954) judges it member by member at build time, the one mechanism for that rule. What counts as raw text and how a member is keyed are the
/// analyzer's alone (<c>TryRawText</c>, <c>MemberKey</c>, kb/Work PB6957): this census calls them, so the two cannot disagree.
/// To prune the list after a conversion run this test class with <c>WISEOWL_WRITE_UNCONVERTED_SITES=1</c>: the file is rewritten as the members still found, and never wider.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class UnconvertedCSharpRatchetDriftTests
{
    private const string LoweringProject = "WiseOwl.Cobol.Lowering";
    private static readonly string[] Mechanism = ["CodeWriter.cs", "Tree/EmitBuilder.cs"];
    private static string SitesFile => TestRepo.Tests("WiseOwl.Cobol.Tests.RepoDrift", "Architecture", "UnconvertedCSharpSites.json");

    private static List<string> LoweringSources() =>
        Directory.EnumerateFiles(TestRepo.Src(LoweringProject), "*.cs", SearchOption.AllDirectories)
            .Where(p => !p.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)
                && !p.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Order(StringComparer.Ordinal).ToList();

    private static bool IsManagedAssembly(string path)
    {
        try
        {
            using var pe = new PEReader(File.OpenRead(path));
            return pe.HasMetadata;
        }
        catch (BadImageFormatException) { return false; }
    }

    /// <summary>The members of <paramref name="documents"/> that write raw text, as <c>project/relative/File.cs#Type.Member(ParameterTypes)</c> sorted. The documents are compiled as the Lowering assembly
    /// against the built product (<paramref name="withLoweringReference"/> false), or as a client of the built Lowering assembly (a planted counterexample).</summary>
    internal static SortedSet<string> Census(IReadOnlyList<string> documents, string relativeTo, bool withLoweringReference, IReadOnlyList<string>? skip = null)
    {
        var compilation = Compile(documents, withLoweringReference);
        var sites = new SortedSet<string>(StringComparer.Ordinal);
        foreach (var tree in compilation.SyntaxTrees)
        {
            string relative = Path.GetRelativePath(relativeTo, tree.FilePath).Replace('\\', '/');
            if (skip?.Any(s => relative.EndsWith(s, StringComparison.Ordinal)) == true) continue;
            var model = compilation.GetSemanticModel(tree);
            foreach (var node in tree.GetRoot().DescendantNodes())
            {
                if (!WritesRawText(node, model)) continue;
                sites.Add($"{relative}#{MemberOf(node, model)}");
            }
        }
        return sites;
    }

    /// <summary>The compilation of <paramref name="documents"/> the census and the analyzer cross-check read.</summary>
    private static CSharpCompilation Compile(IReadOnlyList<string> documents, bool withLoweringReference)
    {
        var options = new CSharpParseOptions(LanguageVersion.Preview);
        var trees = documents.Select(d => CSharpSyntaxTree.ParseText(File.ReadAllText(d), options, path: d)).ToList();
        string platform = (string)AppContext.GetData("TRUSTED_PLATFORM_ASSEMBLIES")!;
        var references = platform.Split(Path.PathSeparator)
            .Concat(Directory.EnumerateFiles(AppContext.BaseDirectory, "*.dll").Where(p => withLoweringReference || !Path.GetFileName(p).Equals($"{LoweringProject}.dll", StringComparison.OrdinalIgnoreCase)))
            .GroupBy(Path.GetFileName, StringComparer.OrdinalIgnoreCase).Select(g => g.First())
            .Where(IsManagedAssembly)
            .Select(p => (MetadataReference)MetadataReference.CreateFromFile(p)).ToList();
        return CSharpCompilation.Create(withLoweringReference ? "Planted" : LoweringProject, trees, references,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Enable, metadataImportOptions: MetadataImportOptions.All));
    }

    /// <summary>Whether <paramref name="node"/> writes raw text, by the analyzer's one definition (<see cref="ConvertedFamilyRawTextAnalyzer.TryRawText"/>, kb/Work PB6957): a call or a
    /// method group of a text-recording method, or a hatch node made by <c>new</c>. Only the nodes that can hold such an operation are bound to one.</summary>
    private static bool WritesRawText(SyntaxNode node, SemanticModel model) =>
        node is InvocationExpressionSyntax or ObjectCreationExpressionSyntax or ImplicitObjectCreationExpressionSyntax or IdentifierNameSyntax or MemberAccessExpressionSyntax
        && model.GetOperation(node) is { } operation && ConvertedFamilyRawTextAnalyzer.TryRawText(operation, out _, out _);

    /// <summary>The key of the member <paramref name="node"/> lies in: the analyzer's (<see cref="ConvertedFamilyRawTextAnalyzer.MemberKey"/>), the one writer of the key.</summary>
    private static string MemberOf(SyntaxNode node, SemanticModel model) =>
        model.GetEnclosingSymbol(node.SpanStart) is { } symbol ? ConvertedFamilyRawTextAnalyzer.MemberKey(symbol) : "<global>.<unnamed>";

    private static HashSet<string> Allowed()
    {
        using var json = JsonDocument.Parse(File.ReadAllText(SitesFile));
        return [.. json.RootElement.GetProperty("sites").EnumerateArray().Select(e => e.GetString()!)];
    }

    private static SortedSet<string> Current() => Census(LoweringSources(), TestRepo.Src(), withLoweringReference: false, skip: Mechanism.Select(m => $"{LoweringProject}/{m}").ToList());

    [Fact]
    public void NoMemberWritesRawTextThatIsNotOnTheList_AndTheListHoldsNoMemberThatNoLongerDoes()
    {
        var current = Current();
        Assert.True(current.Count > 100, $"the census found {current.Count} members: the walk no longer reads the emitters (it binds no CodeWriter call)");
        bool write = Environment.GetEnvironmentVariable("WISEOWL_WRITE_UNCONVERTED_SITES") == "1";
        if (write && !File.Exists(SitesFile)) Write(current);      // the seed: the one time the list may take every member the code has
        var allowed = Allowed();
        if (write) Write(current.Where(allowed.Contains));         // after that, a rewrite only prunes
        var joined = current.Where(s => !allowed.Contains(s)).ToList();
        var left = allowed.Where(s => !current.Contains(s)).Order(StringComparer.Ordinal).ToList();
        Assert.True(joined.Count == 0, "A member that writes raw C# text is not on Architecture/UnconvertedCSharpSites.json, and the list never takes a new member (kb/Work PB6838 decision 7). "
            + "Write the node with EmitBuilder (DESIGN-emit-tree.md §4):\n  " + string.Join("\n  ", joined));
        Assert.True(left.Count == 0, "A member on Architecture/UnconvertedCSharpSites.json no longer writes raw text (it was converted, or moved): prune it by running this test "
            + "with WISEOWL_WRITE_UNCONVERTED_SITES=1:\n  " + string.Join("\n  ", left));
    }

    private static void Write(IEnumerable<string> sites)
    {
        var list = sites.Order(StringComparer.Ordinal).ToList();
        string text = JsonSerializer.Serialize(new
        {
            schema = 1,
            rule = "kb/Work PB6838 decision 7: the members of src/WiseOwl.Cobol.Lowering that write raw C# text (call the CodeWriter or make an Unconverted node). A member may leave this list; a new one may not join it (UnconvertedCSharpRatchetDriftTests).",
            sites = list,
        }, new JsonSerializerOptions { WriteIndented = true, Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping });
        File.WriteAllText(SitesFile, text.ReplaceLineEndings("\n") + "\n");
    }

    /// <summary>A planted table of one whole file (<c>ConvertedFamilySources.txt</c> as the analyzer reads it).</summary>
    private sealed class PlantedTable(string entry) : AdditionalText
    {
        public override string Path => "ConvertedFamilySources.txt";
        public override SourceText GetText(CancellationToken cancellationToken = default) => SourceText.From(entry + "\n");
    }

    /// <summary>A member that calls the writer, one that makes a hatch node by <c>new</c>, one that makes it through the builder, and one that does neither are each classified;
    /// an overload of a writing member and a same-named member of a nested type are sites of their own (a list holding only <c>Writes(CodeWriter)</c> would not admit them).</summary>
    [Fact]
    public async Task TheWalk_SeesACounterexample()
    {
        string dir = ScratchDirectory.Create("unconverted-ratchet");
        try
        {
            string file = Path.Combine(dir, "Planted.cs");
            File.WriteAllText(file, """
                using System.Collections.Generic;
                using System.Collections.Immutable;
                using WiseOwl.Cobol.Lowering;
                using WiseOwl.Cobol.Lowering.Tree;
                internal sealed class Planted
                {
                    public void Writes(CodeWriter w) { w.Line("x"); }
                    public void Writes(CodeWriter w, bool extra) { w.Line(extra ? "y" : "z"); }
                    internal sealed class Nested { public void Writes(CodeWriter w) { w.Line("n"); } }
                    public object MakesStatements() => new UnconvertedStatements([], "site");
                    public object MakesThroughTheBuilder(EmitBuilder b) => b.Unconverted([], "site");
                    public object MakesAnExpression() => new UnconvertedExpr([], "site", new PrimitiveType(Primitive.Int32));
                    public object OpensMembers(CodeWriter w) => Produce(w, w.OpenMembers());
                    public object OpensStatements(CodeWriter w) { var run = w.OpenStatements(); Hand(w); return run.Close(); }
                    public object ClosesARun(CodeWriter.MemberRun run) => run.Close();
                    private static object Produce(CodeWriter w, CodeWriter.MemberRun run) { Hand(w); return run; }
                    private static void Hand(CodeWriter w) { }
                    public void MethodGroup(CodeWriter w, List<string> lines) => lines.ForEach(w.Line);
                    public void WritesANode(CodeWriter w, EmitStmt statement) { w.Node(statement); }
                    public void WritesAMember(CodeWriter w, EmitMember member) { w.Member(member); }
                    public int Converted(EmitBuilder b) { using (b.Family(EmitFamily.Move)) { return b.Constant(new PrimitiveType(Primitive.Int32), 1).Origin.GetHashCode(); } }
                    public int Unrelated(System.Text.StringBuilder sb) { sb.Append("x"); return sb.Length; }
                }
                """);
            var sites = Census([file], dir, withLoweringReference: true);
            // a member that opens a run of text, or closes one, is a site though it writes no line itself (review R1-3); a member it hands the writer to is not, unless it writes
            Assert.Equal(["Planted.cs#Planted.ClosesARun(CodeWriter.MemberRun)", "Planted.cs#Planted.MakesAnExpression()", "Planted.cs#Planted.MakesStatements()",
                "Planted.cs#Planted.MakesThroughTheBuilder(EmitBuilder)", "Planted.cs#Planted.MethodGroup(CodeWriter, List<string>)", "Planted.cs#Planted.Nested.Writes(CodeWriter)", "Planted.cs#Planted.OpensMembers(CodeWriter)",
                "Planted.cs#Planted.OpensStatements(CodeWriter)", "Planted.cs#Planted.Writes(CodeWriter)", "Planted.cs#Planted.Writes(CodeWriter, bool)"], sites);

            // PB6957: the analyzer, run over the same file with the file listed whole, refuses exactly these members: one definition of raw text and one member key
            var refused = (await Compile([file], withLoweringReference: true)
                .WithAnalyzers([new ConvertedFamilyRawTextAnalyzer()], new AnalyzerOptions([new PlantedTable("Planted.cs")])).GetAnalyzerDiagnosticsAsync())
                .Where(d => d.Id == ConvertedFamilyRawTextAnalyzer.RawTextId)
                .Select(d => "Planted.cs#" + Regex.Match(d.GetMessage(System.Globalization.CultureInfo.InvariantCulture), "in '(.*)', a member of").Groups[1].Value)
                .ToHashSet(StringComparer.Ordinal);
            Assert.Equal(sites.OrderBy(x => x, StringComparer.Ordinal), refused.OrderBy(x => x, StringComparer.Ordinal));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
