// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.PortableExecutable;
using System.Text.Json;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ THE MIGRATION HATCH ONLY SHRINKS (kb/Work PB6838 decision 7, PB6848; DESIGN-emit-tree.md §5; the plan's section 2.5). A Roslyn semantic walk over
/// <c>src/WiseOwl.Cobol.Lowering</c> lists every member that writes raw C# text, that is, that calls a method of the emitters' writer (<c>CodeWriter</c>) or makes an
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
/// are the mechanism, not its users, and are not read. Once <c>EmitFamilies.Sources</c> exists (PB6838 W1-3), a member of a Converted or Lowered family on the list is red too.
/// To prune the list after a conversion run this test class with <c>WISEOWL_WRITE_UNCONVERTED_SITES=1</c>: the file is rewritten as the members still found, and never wider.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class UnconvertedCSharpRatchetDriftTests
{
    private const string LoweringProject = "WiseOwl.Cobol.Lowering";
    private static readonly string[] Mechanism = ["CodeWriter.cs", "Tree/EmitBuilder.cs"];
    private static readonly string[] WriterMembers = ["Indent", "Outdent", "Line", "Block", "DeferBlock", "CloseBrace", "HideUnmappedLines", "MapStatement", "CaptureText", "StartUnit", "ToModule",
        "OpenMembers", "OpenStatements"];
    private static readonly string[] RunTypes = ["RecordedRun", "MemberRun", "StatementRun"];   // CodeWriter's runs of text: Close() returns the door the run recorded
    private static readonly string[] HatchNodes = ["UnconvertedStatements", "UnconvertedExpr", "UnconvertedMembers"];
    private static readonly string[] HatchFactories = ["Unconverted", "UnconvertedExpr", "Text"];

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
        var options = new CSharpParseOptions(LanguageVersion.Preview);
        var trees = documents.Select(d => CSharpSyntaxTree.ParseText(File.ReadAllText(d), options, path: d)).ToList();
        string platform = (string)AppContext.GetData("TRUSTED_PLATFORM_ASSEMBLIES")!;
        var references = platform.Split(Path.PathSeparator)
            .Concat(Directory.EnumerateFiles(AppContext.BaseDirectory, "*.dll").Where(p => withLoweringReference || !Path.GetFileName(p).Equals($"{LoweringProject}.dll", StringComparison.OrdinalIgnoreCase)))
            .GroupBy(Path.GetFileName, StringComparer.OrdinalIgnoreCase).Select(g => g.First())
            .Where(IsManagedAssembly)
            .Select(p => (MetadataReference)MetadataReference.CreateFromFile(p)).ToList();
        var compilation = CSharpCompilation.Create(withLoweringReference ? "Planted" : LoweringProject, trees, references,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Enable, metadataImportOptions: MetadataImportOptions.All));
        var sites = new SortedSet<string>(StringComparer.Ordinal);
        foreach (var tree in trees)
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

    private static bool WritesRawText(SyntaxNode node, SemanticModel model)
    {
        switch (node)
        {
            case InvocationExpressionSyntax invocation when model.GetSymbolInfo(invocation).Symbol is IMethodSymbol method:
                var owner = method.ContainingType;
                if (owner.Name == "CodeWriter" && WriterMembers.Contains(method.Name)) return true;
                if (RunTypes.Contains(owner.Name) && owner.ContainingType?.Name == "CodeWriter" && method.Name == "Close") return true;
                return owner.Name == "EmitBuilder" && HatchFactories.Contains(method.Name);
            case ObjectCreationExpressionSyntax or ImplicitObjectCreationExpressionSyntax:
                return model.GetTypeInfo(node).Type is { } created && HatchNodes.Contains(created.Name);
            default:
                return false;
        }
    }

    /// <summary>How a site names its member: the containing types and the member with its parameter types (<c>EcEmitter.EmitChecked(CodeWriter, BoundStatement)</c>), so an
    /// overload, or a member of a nested type of the same name, is a site of its own.</summary>
    private static readonly SymbolDisplayFormat SiteFormat = new(
        typeQualificationStyle: SymbolDisplayTypeQualificationStyle.NameAndContainingTypes,
        genericsOptions: SymbolDisplayGenericsOptions.IncludeTypeParameters,
        memberOptions: SymbolDisplayMemberOptions.IncludeContainingType | SymbolDisplayMemberOptions.IncludeParameters,
        parameterOptions: SymbolDisplayParameterOptions.IncludeType | SymbolDisplayParameterOptions.IncludeParamsRefOut,
        miscellaneousOptions: SymbolDisplayMiscellaneousOptions.UseSpecialTypes);

    /// <summary>The member <paramref name="node"/> lies in, by its full signature: the innermost method, constructor, operator, property, indexer, event or field
    /// declaration (a local function or a lambda belongs to the member that holds it).</summary>
    private static string MemberOf(SyntaxNode node, SemanticModel model)
    {
        foreach (var ancestor in node.Ancestors())
        {
            ISymbol? member = ancestor switch
            {
                BaseMethodDeclarationSyntax or BasePropertyDeclarationSyntax => model.GetDeclaredSymbol(ancestor),
                VariableDeclaratorSyntax field when field.Ancestors().Take(2).Any(a => a is BaseFieldDeclarationSyntax) => model.GetDeclaredSymbol(field),     // a field, not a local
                _ => null,
            };
            if (member is not null) return member.ToDisplayString(SiteFormat);
            if (ancestor is BaseTypeDeclarationSyntax type && model.GetDeclaredSymbol(type) is { } owner) return owner.ToDisplayString(SiteFormat) + ".<unnamed>";
        }
        return "<global>.<unnamed>";
    }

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

    /// <summary>The sites of <paramref name="sites"/> (<c>WiseOwl.Cobol.Lowering/File.cs#Type.Member(Params)</c>) that a family whose status in <paramref name="statuses"/> is Converted or Lowered owns,
    /// each with that family: a member of a family that has left the hatch may not write raw text (<see cref="EmitFamilies.Sources"/>; the plan's section 2.5). A source that names a member beats one that
    /// names its whole file, so a shared renderer partitioned by member is judged member by member.</summary>
    internal static List<(string Site, EmitFamily Family)> SitesOfConvertedFamilies(IEnumerable<string> sites, EmitFamilyStatuses statuses)
    {
        var found = new List<(string, EmitFamily)>();
        foreach (string site in sites)
        {
            int hash = site.IndexOf('#', StringComparison.Ordinal);
            string file = site[(LoweringProject.Length + 1)..hash], signature = site[(hash + 1)..];
            var owners = EmitFamilies.Sources.Where(o => o.Source.Owns(file, signature)).ToList();
            var specific = owners.Where(o => o.Source.Member is not null).ToList();
            foreach ((EmitFamily family, _) in specific.Count > 0 ? specific : owners)
                if (statuses.Of(family) >= EmitFamilyStatus.Converted) found.Add((site, family));
        }
        return found;
    }

    [Fact]
    public void NoMemberOfAConvertedOrLoweredFamilyWritesRawText()
    {
        var offending = SitesOfConvertedFamilies(Current(), EmitFamilyStatuses.Current);
        Assert.True(offending.Count == 0, "a member of a family whose status is Converted or Lowered (EmitFamilies.Sources) writes raw C# text; build nodes with EmitBuilder:\n  "
            + string.Join("\n  ", offending.Select(o => $"{o.Family}: {o.Site}")));
    }

    [Fact]
    public void TheFamilyRule_SeesAConvertedFamilyAndPrefersTheMemberSourceOverTheFile()
    {
        string[] sites =
        [
            "WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs#MoveEmitter.Emit(BoundMove, CodeWriter)",
            "WiseOwl.Cobol.Lowering/Verbs/SetEmitter.cs#SetEmitter.Emit(BoundSetTo, CodeWriter)",
        ];
        Assert.Empty(SitesOfConvertedFamilies(sites, EmitFamilyStatuses.Current));
        var moved = SitesOfConvertedFamilies(sites, EmitFamilyStatuses.Current.With(EmitFamily.Move, EmitFamilyStatus.Converted));
        Assert.Equal([(sites[0], EmitFamily.Move)], moved);
        Assert.Empty(SitesOfConvertedFamilies(sites, EmitFamilyStatuses.Current.With(EmitFamily.Arithmetic, EmitFamilyStatus.Lowered)));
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

    /// <summary>A member that calls the writer, one that makes a hatch node by <c>new</c>, one that makes it through the builder, and one that does neither are each classified;
    /// an overload of a writing member and a same-named member of a nested type are sites of their own (a list holding only <c>Writes(CodeWriter)</c> would not admit them).</summary>
    [Fact]
    public void TheWalk_SeesACounterexample()
    {
        string dir = ScratchDirectory.Create("unconverted-ratchet");
        try
        {
            string file = Path.Combine(dir, "Planted.cs");
            File.WriteAllText(file, """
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
                    public int Converted(EmitBuilder b) { using (b.Family(EmitFamily.Move)) { return b.Constant(new PrimitiveType(Primitive.Int32), 1).Origin.GetHashCode(); } }
                    public int Unrelated(System.Text.StringBuilder sb) { sb.Append("x"); return sb.Length; }
                }
                """);
            var sites = Census([file], dir, withLoweringReference: true);
            // a member that opens a run of text, or closes one, is a site though it writes no line itself (review R1-3); a member it hands the writer to is not, unless it writes
            Assert.Equal(["Planted.cs#Planted.ClosesARun(CodeWriter.MemberRun)", "Planted.cs#Planted.MakesAnExpression()", "Planted.cs#Planted.MakesStatements()",
                "Planted.cs#Planted.MakesThroughTheBuilder(EmitBuilder)", "Planted.cs#Planted.Nested.Writes(CodeWriter)", "Planted.cs#Planted.OpensMembers(CodeWriter)",
                "Planted.cs#Planted.OpensStatements(CodeWriter)", "Planted.cs#Planted.Writes(CodeWriter)", "Planted.cs#Planted.Writes(CodeWriter, bool)"], sites);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
