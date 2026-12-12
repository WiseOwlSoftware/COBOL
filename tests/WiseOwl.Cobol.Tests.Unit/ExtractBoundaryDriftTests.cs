// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A GOD CLASS THE EXTRACT WAVES SPLIT STAYS SPLIT (DESIGN-architecture-review §8.3).
/// Each wave replaced one type the R0 census measured over its god-class line (DESIGN-architecture-review section 3, R0) (~800 lines across its partials) with
/// the target types section 8.3 names, one type per file. Nothing in the compiler stops the next fix from adding a partial back
/// beside a target (the shape every one of these classes grew by) or from writing the seam's work a second time in another
/// target; this test does, from the source, so the boundary each wave drew is checked at every gate.
/// <list type="bullet">
/// <item><see cref="EachTarget_IsOneNonPartialTypeInItsOwnFile_UnderTheGodClassLine"/>: each target type is declared once,
/// in its file, never <c>partial</c>, and its file stays under the census line.</item>
/// <item>One test per seam: the work the seam hands over is done by the one type that owns it.</item>
/// </list>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ExtractBoundaryDriftTests
{
    private static readonly string CompilerRoot = TestRepo.Src("WiseOwl.Cobol.Compiler");
    private static readonly string LoweringRoot = TestRepo.Src("WiseOwl.Cobol.Lowering");
    private static readonly string SrcRoot = Path.GetDirectoryName(CompilerRoot)!;

    /// <summary>The census's god-class candidate line (DESIGN-architecture-review §3 R0): a type over ~800 lines across its
    /// partials is a candidate, so a target type that reaches it is a god class again.</summary>
    private const int GodClassLine = 800;

    /// <summary>Every target type an Extract wave made, the note that made it, and its one file (relative to <c>src/</c>).</summary>
    public static TheoryData<string, string, string> Targets => new()
    {
        // EcBinder.
        { "PB2312", "EcBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/EcBinder.cs" },
        { "PB2312", "EcNameSetBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/EcNameSetBinder.cs" },
        { "PB2312", "RaisingBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/RaisingBinder.cs" },
        { "PB2312", "ExceptionPerformBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ExceptionPerformBinder.cs" },
        { "PB2312", "OmittedArgumentBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/OmittedArgumentBinder.cs" },
        // The raise tables are their own static type.
        { "PB6536", "StatementRaiseDeclarations", "WiseOwl.Cobol.Compiler/Binding/StatementRaiseDeclarations.cs" },
        // ConditionBinder.
        { "PB2313", "ConditionBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ConditionBinder.cs" },
        { "PB2313", "RelationConditionBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/RelationConditionBinder.cs" },
        { "PB2313", "ClassConditionBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ClassConditionBinder.cs" },
        { "PB2313", "BooleanExpressionBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/BooleanExpressionBinder.cs" },
        { "PB2313", "AbbreviatedConditionBinder", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/AbbreviatedConditionBinder.cs" },
        { "PB2313", "AbbrevCarry", "WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/AbbrevCarry.cs" },
        // ConditionRenderer.
        { "PB2330", "ConditionRenderer", "WiseOwl.Cobol.Lowering/Emit/ConditionRenderer.cs" },
        { "PB2330", "MembershipRenderer", "WiseOwl.Cobol.Lowering/Emit/MembershipRenderer.cs" },
        { "PB2330", "ClassConditionRenderer", "WiseOwl.Cobol.Lowering/Emit/ClassConditionRenderer.cs" },
        // SequentialIoEmitter.
        { "PB2326", "SequentialIoEmitter", "WiseOwl.Cobol.Lowering/Verbs/SequentialIoEmitter.cs" },
        { "PB2326", "OpenCloseEmitter", "WiseOwl.Cobol.Lowering/Verbs/OpenCloseEmitter.cs" },
        { "PB2326", "ReadEmitter", "WiseOwl.Cobol.Lowering/Verbs/ReadEmitter.cs" },
        { "PB2326", "WriteEmitter", "WiseOwl.Cobol.Lowering/Verbs/WriteEmitter.cs" },
        { "PB2326", "ReleasedRecordEmitter", "WiseOwl.Cobol.Lowering/Verbs/ReleasedRecordEmitter.cs" },
        { "PB2326", "FileRegistrationEmitter", "WiseOwl.Cobol.Lowering/Verbs/FileRegistrationEmitter.cs" },
    };

    private static IEnumerable<string> SourceFiles(string root) =>
        Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories)
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)
                        && !f.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}", StringComparison.Ordinal));

    /// <summary>The code of a file with its comment lines removed (prose about a member is not a site).</summary>
    private static string CodeOf(string file) =>
        string.Join("\n", File.ReadAllLines(file).Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal)));

    [Theory]
    [MemberData(nameof(Targets))]
    public void EachTarget_IsOneNonPartialTypeInItsOwnFile_UnderTheGodClassLine(string note, string type, string file)
    {
        var declaration = new Regex($@"^\s*(?:(?:public|internal|private|sealed|static|abstract|partial|readonly)\s+)*"
            + $@"(?:class|struct|record(?:\s+struct)?|interface)\s+{Regex.Escape(type)}\b", RegexOptions.Multiline);
        var declaredIn = SourceFiles(SrcRoot).Where(f => declaration.IsMatch(CodeOf(f)))
            .Select(f => Path.GetRelativePath(SrcRoot, f).Replace('\\', '/')).ToList();
        Assert.True(declaredIn.SequenceEqual([file]),
            $"{note}: {type} is declared in [{string.Join(", ", declaredIn)}], expected only in {file}: the Extract wave made it "
            + "one type in one file (DESIGN-architecture-review §8.3). A second file is a partial grown back.");

        string text = File.ReadAllText(Path.Combine(SrcRoot, file));
        Assert.DoesNotMatch(new Regex($@"\bpartial\s+(?:class|struct|record)\s+{Regex.Escape(type)}\b"), text);
        int lines = File.ReadAllLines(Path.Combine(SrcRoot, file)).Length;
        Assert.True(lines <= GodClassLine,
            $"{note}: {file} is {lines} lines, over the census's god-class line ({GodClassLine}, the R0 census of DESIGN-architecture-review section 3). "
            + "Split the new work out along the seam DESIGN-architecture-review section 8.3 names, never grow the target back into the class it was cut from.");
    }

    /// <summary>The exception-name set's seam: the bound exception-name set. The tables a statement's names come from are
    /// <c>StatementRaiseDeclarations</c>'s alone, the checked wrapper built from them is <c>EcNameSetBinder</c>'s, and the
    /// omitted-formal guard is <c>OmittedArgumentBinder</c>'s: a second table, or a second wrapper site, is a statement whose
    /// enabled set nothing else agrees with.</summary>
    [Fact]
    public void TheExceptionNameSet_IsBuiltByEcNameSetBinderAlone()
    {
        string binding = Path.Combine(CompilerRoot, "Binding");
        var owners = new (Regex Site, string Owner)[]
        {
            (new(@"\b(NodeKindRaise|FileRaise|AmbientRaise)\[\]\s+\w+\s*="), "StatementRaiseDeclarations.cs"),
            (new(@"\bnew\s+BoundEcChecked\("), "EcNameSetBinder.cs"),
            (new(@"\bnew\s+OmittedFormalGuard\("), "OmittedArgumentBinder.cs"),
        };
        var strays = (from f in SourceFiles(binding)
                      let code = CodeOf(f)
                      from o in owners
                      where o.Site.IsMatch(code) && Path.GetFileName(f) != o.Owner
                      select $"{Path.GetRelativePath(CompilerRoot, f)}: {o.Site} belongs to {o.Owner}").ToList();
        Assert.True(strays.Count == 0, "the exception-name set is built outside its owner (kb/Work PB2312):\n" + string.Join("\n", strays));
    }

    /// <summary>The condition binder's seam: each part returns its <c>BoundCondition</c> leaf and <c>ConditionBinder</c> keeps the dispatch. Among
    /// the condition binder's five files, only <c>ConditionBinder.cs</c> declares <c>BindCondition</c>, only the relation part
    /// builds a <c>BoundRelational</c> (THE one checkpoint) and only the class part builds a class-condition leaf: a second
    /// builder is a relation or class test that skips the screens its owner applies.</summary>
    [Fact]
    public void TheConditionParts_EachBuildTheirOwnLeaf_AndTheDispatchStaysInConditionBinder()
    {
        string verbs = Path.Combine(CompilerRoot, "Binding", "Procedure", "Verbs");
        string[] family = ["ConditionBinder.cs", "RelationConditionBinder.cs", "ClassConditionBinder.cs", "BooleanExpressionBinder.cs",
            "AbbreviatedConditionBinder.cs"];
        var owners = new (Regex Site, string Owner)[]
        {
            (new(@"\bBoundCondition\s+BindCondition\("), "ConditionBinder.cs"),
            (new(@"\bnew\s+BoundRelational\("), "RelationConditionBinder.cs"),
            (new(@"\bnew\s+Bound(User)?ClassCondition\("), "ClassConditionBinder.cs"),
        };
        var strays = (from f in family
                      let code = CodeOf(Path.Combine(verbs, f))
                      from o in owners
                      where o.Site.IsMatch(code) && f != o.Owner
                      select $"{f}: {o.Site} belongs to {o.Owner}").ToList();
        Assert.True(strays.Count == 0, "a condition part builds another part's leaf (kb/Work PB2313):\n" + string.Join("\n", strays));
    }

    /// <summary>The condition renderer's seam: <c>Render(leaf)</c> with <c>ConditionRenderer</c> keeping the dispatch. Only <c>ConditionRenderer</c>
    /// implements the generated <c>IBoundConditionVisitor</c> (every leaf reaches its part through one exhaustive dispatch), only
    /// the class part switches over a class condition's kind, and only the membership part renders a level-88 test.</summary>
    [Fact]
    public void TheConditionRenderers_KeepOneDispatch_AndEachPartItsOwnLeaf()
    {
        string emit = Path.Combine(LoweringRoot, "Emit");
        string[] family = ["ConditionRenderer.cs", "MembershipRenderer.cs", "ClassConditionRenderer.cs"];
        var owners = new (Regex Site, string Owner)[]
        {
            (new(@"IBoundConditionVisitor<"), "ConditionRenderer.cs"),
            (new(@"\.ClassKind\s+switch\b"), "ClassConditionRenderer.cs"),
            (new(@"\bstring\s+RenderCondition88\("), "MembershipRenderer.cs"),
        };
        var strays = (from f in family
                      let code = CodeOf(Path.Combine(emit, f))
                      from o in owners
                      where o.Site.IsMatch(code) && f != o.Owner
                      select $"{f}: {o.Site} belongs to {o.Owner}").ToList();
        Assert.True(strays.Count == 0, "a condition renderer part holds another's work (kb/Work PB2330):\n" + string.Join("\n", strays));
    }

    /// <summary>The sequential I-O emitter's seam: one emitter per statement leaf, the shared I-O services in <c>SequentialIoEmitter</c>. Among the
    /// sequential I-O emitter's six files, only <c>SequentialIoEmitter.cs</c> builds the post-status USE hook and stores the FILE
    /// STATUS (every verb, sequential or keyed, asks those two there), and each verb's entry is declared by its own part.</summary>
    [Fact]
    public void TheSequentialIoEmitters_EmitOneLeafEach_AndShareTheStatusServices()
    {
        string verbs = Path.Combine(LoweringRoot, "Verbs");
        string[] family = ["SequentialIoEmitter.cs", "OpenCloseEmitter.cs", "ReadEmitter.cs", "WriteEmitter.cs", "ReleasedRecordEmitter.cs",
            "FileRegistrationEmitter.cs"];
        var owners = new (Regex Site, string Owner)[]
        {
            (new(@"\bUseHookResult\s+EmitUseHook\("), "SequentialIoEmitter.cs"),
            (new(@"\bvoid\s+EmitStoreFileStatus\("), "SequentialIoEmitter.cs"),
            (new(@"\bvoid\s+(EmitOpen|EmitClose|EmitCloseStatement|EmitUnlock)\("), "OpenCloseEmitter.cs"),
            (new(@"\bvoid\s+EmitRead\("), "ReadEmitter.cs"),
            (new(@"\bvoid\s+(EmitWrite|EmitRewrite)\("), "WriteEmitter.cs"),
            (new(@"\bvoid\s+EmitFileRegistration\("), "FileRegistrationEmitter.cs"),
        };
        var strays = (from f in family
                      let code = CodeOf(Path.Combine(verbs, f))
                      from o in owners
                      where o.Site.IsMatch(code) && f != o.Owner
                      select $"{f}: {o.Site} belongs to {o.Owner}").ToList();
        Assert.True(strays.Count == 0, "a sequential I-O emitter part holds another's work (kb/Work PB2326):\n" + string.Join("\n", strays));
    }

    /// <summary>⛔ THE READ RECORD-LANDING PROTOCOL IS WRITTEN ONCE (kb/Work PB6323). The steps after a READ's physical retrieval, the
    /// §2023:9.1.13.6 item 4 b) '34' verdict on the landed record and the RELATIVE KEY store of the record number (§2023:14.9.30.4 GR25,
    /// §2023:14.9.51.4 GR29a), are <c>ReadEmitter</c>'s for the sequential READ, the keyed READ and WRITE, and the SORT/MERGE USING and GIVING
    /// transfers alike: no other emitter of the lowering asks the runtime for the verdict or the relative slot, so a step taught to one READ
    /// arm cannot leave another arm disagreeing about what the record area or the RELATIVE KEY item holds after the same status.</summary>
    [Fact]
    public void TheReadRecordLanding_IsWrittenOnlyByTheReadEmitter()
    {
        var site = new Regex(@"\bRuntimeApi\.(FileReadExceedsRecordMaximum|FileRelativeSlot)\(");
        var strays = (from f in SourceFiles(LoweringRoot)
                      where Path.GetFileName(f) is not ("ReadEmitter.cs" or "RuntimeApi.cs")
                      from Match m in site.Matches(CodeOf(f))
                      select $"{Path.GetRelativePath(LoweringRoot, f)}: {m.Value}").ToList();
        Assert.True(strays.Count == 0, "a READ landing step is written outside ReadEmitter's record-landing protocol (kb/Work PB6323):\n" + string.Join("\n", strays));
    }
}
