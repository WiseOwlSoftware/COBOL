// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Reflection;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>The canonical dump and the generated shape it reads (kb/Work PB6848; DESIGN-emit-tree.md §6): one line per node, scalar or list item; deterministic across machines and
/// cultures; and complete, because every node kind's state comes from <see cref="EmitShape"/>, which these tests hold to the types' own properties.</summary>
public sealed class EmitTreeDumpTests
{
    private static readonly string Root = Path.GetFullPath(Path.Combine("dump-root"));
    private static readonly StatementSpan RootedSpan = new(Path.Combine(Root, "prog.cob"), 12, 8, 12, 30, 15);

    private static EmitNode Sample()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Display);
        return b.Statement(RootedSpan, b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "hi\n")))));
    }

    [Fact]
    public void ANode_DumpsAsOneLinePerNodeScalarAndListItem_BaseStateFirst()
    {
        const string expected =
            """
            StatementScope
              Origin = Display
              Comments[0]
              Span = "prog.cob":12:8-12:30/15
              Body: Block
                Origin = Display
                Comments[0]
                Statements[1]
                  - ExprStmt
                    Origin = Display
                    Comments[0]
                    Expr: Call
                      Origin = Display
                      Target: MethodRef(DeclaringType=System.Console:System.Console, Name="WriteLine", ParameterTypes=[string], ReturnType=void, IsStatic=true, GenericArity=0, Role=Ordinary, Defaults=[], IsParams=false)
                      Receiver: null
                      Args[1]
                        - Constant
                          Origin = Display
                          ConstantType: string
                          Value = "hi\n"
                      IsBaseCall = false

            """;
        Assert.Equal(expected.ReplaceLineEndings("\n"), EmitTreeDump.Dump(Sample(), Root));
    }

    [Fact]
    public void AGenericMethodInstance_AndAByRefType_DumpOnOneLine()
    {
        var instance = new MethodInstance(new MethodRef(ConsoleT, "Id", [new GenericParameter(0, GenericOwner.Method)], new GenericParameter(0, GenericOwner.Method), true, 1), [new ByRefType(Int, EmitRefKind.In)]);
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Display);
        string text = EmitTreeDump.Dump(b.Call(instance, null, b.Constant(Int, 1)), Root);
        Assert.Contains("Target: MethodInstance(Method=MethodRef(DeclaringType=System.Console:System.Console, Name=\"Id\", ParameterTypes=[!!0], ReturnType=!!0, IsStatic=true, GenericArity=1, Role=Ordinary, Defaults=[], IsParams=false), TypeArgs=[in int])", text, StringComparison.Ordinal);
    }

    [Fact]
    public void TheHatch_DumpsItsRecordingAndItsSite()
    {
        var hatch = new UnconvertedStatements([new(RecordedKind.Line, "a;"), new(RecordedKind.Indent), new(RecordedKind.BeginStatement, Span: RootedSpan, Family: EmitFamily.Display),
            new(RecordedKind.Line, "b;"), new(RecordedKind.EndStatement), new(RecordedKind.HideUnmappedLines, Root)], "EmitTreeDumpTests.cs#TheHatch_DumpsItsRecordingAndItsSite")
            { Origin = EmitFamily.Unconverted };
        string text = EmitTreeDump.Dump(hatch, Root);
        Assert.Contains("Recording[6]\n", text, StringComparison.Ordinal);
        foreach (string line in new[] { "- Line \"a;\"", "- Indent", "- BeginStatement \"prog.cob\":12:8-12:30/15", "- Line \"b;\"", "- EndStatement", "- HideUnmappedLines <document root>" })
            Assert.Contains("\n    " + line + "\n", text, StringComparison.Ordinal);
        Assert.Contains("Site = \"EmitTreeDumpTests.cs#TheHatch_DumpsItsRecordingAndItsSite\"\n", text, StringComparison.Ordinal);
    }

    [Fact]
    public void TheModuleDump_HoldsTheDeclarationAndEachUnit()
    {
        string text = EmitTreeDump.Dump(new EmitModule([new EmitUnit("module header", new EmitBuilder().TextStatement("x"))], new ModuleDecl("M", [], []) { Origin = EmitFamily.Unconverted }));
        Assert.StartsWith("EmitModule\n  Declaration: ModuleDecl\n    Origin = Unconverted\n    Name = \"M\"\n    Types[0]\n    AssemblyAttributes[0]\n    Namespace = null\n    Imports[0]\n  Units[1]\n    - unit \"module header\"\n      Body: UnconvertedStatements\n", text, StringComparison.Ordinal);
    }

    [Fact]
    public void TheDump_IsDeterministic_AndTheHashFollowsIt()
    {
        string a = EmitTreeDump.Dump(Sound()), b = EmitTreeDump.Dump(Sound());
        Assert.Equal(a, b);
        string hash = EmitTreeDump.Hash(Sound());
        Assert.Matches("^[0-9a-f]{64}$", hash);
        Assert.Equal(hash, EmitTreeDump.Hash(Sound()));
        // A changed constant, a changed origin and a changed kind each change it.
        Assert.NotEqual(hash, EmitTreeDump.Hash(Wrap(b => b.Block(b.Do(b.Constant(Int, 1))))));
        Assert.NotEqual(EmitTreeDump.Hash(Wrap(b => b.Block(b.Do(b.Constant(Int, 1))))), EmitTreeDump.Hash(Wrap(b => b.Block(b.Do(b.Constant(Int, 2))))));
        Assert.NotEqual(EmitTreeDump.Hash(Wrap(b => b.Block(b.Do(b.Constant(Int, 1))), family: EmitFamily.Display)),
            EmitTreeDump.Hash(Wrap(b => b.Block(b.Do(b.Constant(Int, 1))), family: EmitFamily.Move)));
    }

    /// <summary>A lone surrogate is escaped, so two trees that differ only in one (a national literal of NX"D800" against NX"DBFF") have different texts and
    /// different hashes; UTF-8 would otherwise turn both into U+FFFD. A paired surrogate is escaped too, one unit at a time.</summary>
    [Fact]
    public void ALoneSurrogate_IsEscaped_SoTwoTreesThatDifferOnlyInOneHashApart()
    {
        static EmitModule Holding(string text) => Wrap(b => b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, text)))));
        string low = EmitTreeDump.Dump(Holding("\uD800")), high = EmitTreeDump.Dump(Holding("\uDBFF"));
        Assert.Contains("\"\\ud800\"", low, StringComparison.Ordinal);
        Assert.Contains("\"\\udbff\"", high, StringComparison.Ordinal);
        Assert.NotEqual(EmitTreeDump.Hash(Holding("\uD800")), EmitTreeDump.Hash(Holding("\uDBFF")));
        Assert.NotEqual(EmitTreeDump.Hash(Holding("\uDC00")), EmitTreeDump.Hash(Holding("\uFFFD")));
        Assert.Contains("\"\\ud83d\\ude00\"", EmitTreeDump.Dump(Holding("\U0001F600")), StringComparison.Ordinal);
        Assert.Contains("\"\\ud800\"", EmitTreeDump.Dump(Wrap(b => b.Block(b.Do(b.Constant(new PrimitiveType(Primitive.Char), '\uD800'))))), StringComparison.Ordinal);
    }

    [Fact]
    public void AFilesNameIsRelativeToTheDocumentRoot_SoTheTextIsTheSameOnEveryMachine()
    {
        string here = EmitTreeDump.Dump(Sample(), Root);
        string other = Path.GetFullPath(Path.Combine("elsewhere", "deeper"));
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Display);
        var moved = b.Statement(new StatementSpan(Path.Combine(other, "prog.cob"), 12, 8, 12, 30, 15), b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "hi\n")))));
        Assert.Equal(here, EmitTreeDump.Dump(moved, other));
    }

    [Theory]
    [InlineData("de-DE")]
    [InlineData("fr-FR")]
    [InlineData("tr-TR")]
    public void NumbersAndTextPrintInvariant_InEveryCulture(string culture)
    {
        var saved = CultureInfo.CurrentCulture;
        try
        {
            CultureInfo.CurrentCulture = CultureInfo.GetCultureInfo(culture);
            var b = new EmitBuilder();
            using var scope = b.Family(EmitFamily.Display);
            string text = EmitTreeDump.Dump(b.Block(b.Do(b.Constant(new PrimitiveType(Primitive.Double), 1234.5)), b.Do(b.Constant(Int, 1234567)),
                b.Do(b.Constant(new PrimitiveType(Primitive.Decimal), 12.50m)), b.Do(b.Constant(Str, "I"))));
            Assert.Contains("Value = 1234.5\n", text, StringComparison.Ordinal);
            Assert.Contains("Value = 1234567\n", text, StringComparison.Ordinal);
            Assert.Contains("Value = 12.50\n", text, StringComparison.Ordinal);
            Assert.Contains("Value = \"I\"\n", text, StringComparison.Ordinal);
        }
        finally { CultureInfo.CurrentCulture = saved; }
    }

    [Fact]
    public void TextIsQuotedAndEscaped_SoOneLineIsOneItem()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Display);
        string text = EmitTreeDump.Dump(b.Constant(Str, "a\"b\\c\r\n\t\u0001\u007f é"));
        Assert.Contains("Value = \"a\\\"b\\\\c\\r\\n\\t\\u0001\\u007f é\"\n", text, StringComparison.Ordinal);
    }

    [Fact]
    public void AScalarTheDumpHasNoTextFor_IsRefused()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Display);
        Assert.Throws<InvalidOperationException>(() => EmitTreeDump.Dump(b.Constant(Int, new object())));
    }

    // ── the generated shape ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private sealed class NameSink : IEmitShapeSink
    {
        public readonly List<string> Names = [];
        private int _depth;
        public void Begin(string kind) => _depth++;
        public void End() => _depth--;
        public void Scalar(string name, object? value) { if (_depth == 1) Names.Add(name); }
        public void Child(string name, object? node) { if (_depth == 1) Names.Add(name); }
        public void BeginList(string name, int count) { if (_depth == 1) Names.Add(name); }
        public void EndList() { }
        public void Item(object? node) { }
        public void ScalarItem(object? value) { }
    }

    private static IEnumerable<Type> Leaves() =>
        typeof(EmitNode).Assembly.GetTypes().Where(t => !t.IsAbstract && !t.IsNested && (t.IsSubclassOf(typeof(EmitNode)) || t.IsSubclassOf(typeof(EmitValue))));

    /// <summary>The state of a kind, by reflection: every property backed by a field of its own, over the base chain.</summary>
    private static IEnumerable<string> StateOf(Type leaf)
    {
        var chain = new List<Type>();
        for (var t = leaf; t is not null && t != typeof(object); t = t.BaseType) chain.Add(t);
        foreach (var t in chain)
            foreach (var p in t.GetProperties(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly))
                if (t.GetField($"<{p.Name}>k__BackingField", BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.DeclaredOnly) is not null)
                    yield return p.Name;
    }

    [Fact]
    public void TheShape_ReadsEveryPropertyEachKindHolds_AndOnlyThose()
    {
        var leaves = Leaves().ToList();
        Assert.True(leaves.Count > 70, $"the census found {leaves.Count} node kinds");
        foreach (var leaf in leaves)
        {
            var sink = new NameSink();
            EmitShape.Describe(RuntimeHelpers.GetUninitializedObject(leaf), sink);
            Assert.True(StateOf(leaf).Order(StringComparer.Ordinal).SequenceEqual(sink.Names.Order(StringComparer.Ordinal)),
                $"{leaf.Name}: the generated shape reads [{string.Join(", ", sink.Names)}], the type holds [{string.Join(", ", StateOf(leaf))}]");
            if (leaf.IsSubclassOf(typeof(EmitNode))) Assert.Equal("Origin", sink.Names[0]);
        }
    }

    [Fact]
    public void TheVisitors_NameEveryConcreteKind()
    {
        // The dispatch is exhaustive by construction (the generator); this holds that it names every concrete kind exactly once, by counting the interface's methods.
        var visitors = typeof(EmitNode).Assembly.GetTypes().Where(t => t.IsInterface && t.Name.StartsWith("IEmit", StringComparison.Ordinal) && t.Name.EndsWith("Visitor`1", StringComparison.Ordinal)).ToList();
        var nodeVisitor = Assert.Single(visitors, t => t.Name == "IEmitNodeVisitor`1");
        int nodeKinds = Leaves().Count(t => t.IsSubclassOf(typeof(EmitNode)));
        Assert.Equal(nodeKinds, nodeVisitor.GetMethods().Length);
        var valueVisitor = Assert.Single(visitors, t => t.Name == "IEmitValueVisitor`1");
        Assert.Equal(Leaves().Count(t => t.IsSubclassOf(typeof(EmitValue))), valueVisitor.GetMethods().Length);
    }

    [Fact]
    public void ThePrimitiveNames_AlignWithThePrimitiveEnum()
    {
        foreach (var kind in Enum.GetValues<Primitive>())
            Assert.False(string.IsNullOrEmpty(EmitTypeText.PrimitiveName(kind)), kind.ToString());
        Assert.Equal(["void", "bool", "char", "sbyte", "byte", "short", "ushort", "int", "uint", "long", "ulong", "Int128", "UInt128", "float", "double", "decimal", "string", "object"],
            Enum.GetValues<Primitive>().Select(EmitTypeText.PrimitiveName));
        Assert.Equal("int", EmitTypeText.PrimitiveName(Primitive.Int32));
        Assert.Equal("object", EmitTypeText.PrimitiveName(Primitive.Object));
    }

    [Fact]
    public void TypesFormatAsCanonicalText_AndCompareByIt()
    {
        var listOfInt = new GenericInstance(new RuntimeType(new TypeRef("System.Collections", "System.Collections.Generic", "List`1", 1)), [Int]);
        Assert.Equal("System.Collections:System.Collections.Generic.List`1<int>", EmitTypeText.Format(listOfInt));
        Assert.Equal("int[]", EmitTypeText.Format(new ArrayType(Int)));
        Assert.Equal("ref this:Prog", EmitTypeText.Format(new ByRefType(Self, EmitRefKind.Ref)));
        Assert.Equal("!1", EmitTypeText.Format(new GenericParameter(1, GenericOwner.Type)));
        Assert.Equal("!!0", EmitTypeText.Format(new GenericParameter(0, GenericOwner.Method)));
        Assert.True(EmitTypeText.Same(listOfInt, new GenericInstance(listOfInt.Definition, [new PrimitiveType(Primitive.Int32)])));   // two arrays of one content: one type
        Assert.False(EmitTypeText.Same(listOfInt, new GenericInstance(listOfInt.Definition, [Long])));
    }
}
