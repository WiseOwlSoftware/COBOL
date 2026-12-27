// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// The Roslyn backend's reading of where a line's first sequence point lies (DESIGN-listing.md section 6.9;
/// <see cref="CSharpDirectiveWriter.FirstSequencePoint(string)"/>): the lexical reading of a line (<see cref="LexicalLine.TryRead"/>)
/// is held equal to Roslyn's parse (<see cref="CSharpDirectiveWriter.ParsedSequencePoint"/>) on every line of a real program's generated source and on
/// hand-written shapes, so the fast path can never place a point the parser would not.
/// </summary>
public sealed class CSharpDirectiveWriterTests : WiseOwlCobolTestBase
{
    /// <summary>What follows the last use of a constant local decides nothing of whether the build keeps its store, so the text is read to that use: the inner statements of a nest of inline
    /// PERFORMs are not read once per level. A longer name that begins with the local's is no use of it.</summary>
    [Theory]
    [InlineData("long __n1 = 2L;\nfor (long i = 0L; i < __n1; i++)\n{\nx = 1;\n", true)]
    [InlineData("long __n1 = 2L;\nlong y = __n1;\nfor (long i = 0L; i < 3; i++)\n{\nx = 1;\n", false)]
    [InlineData("bool f = false;\ntry\n{\nif (f)\n{\ny = 1;\n", true)]
    [InlineData("bool f = false;\nif (a)\n{\ny = f;\n}\nelse\n{\n", true)]
    [InlineData("bool f = false;\nif (f)\n{\n", false)]
    public void TheTextAfterTheLastUseOfALocal_ChangesNoAnswer(string start, bool kept)
    {
        List<string> locals = [start.Split(' ')[1]];
        foreach (string rest in (string[])["", "z = 2;\n", $"while (b)\n{{\n{locals[0]}2 = {locals[0]}22 + 1;\n}}\n"])
        {
            Assert.Equal(kept, CSharpDirectiveWriter.Kept(start + rest, locals));
            Assert.Equal(kept, CSharpDirectiveWriter.KeptByParse(start + rest, locals));
        }
    }

    /// <summary>A line stands at most 64 levels in, so the text of nested statements grows with their number.</summary>
    [Fact]
    public void ADeepNest_IsIndentedToAFixedDepth()
    {
        const int depth = 150;
        string source = Path.Combine(TempDir, "nest.cob");
        File.WriteAllText(source, "IDENTIFICATION DIVISION.\nPROGRAM-ID. NEST.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 T PIC 9(4) VALUE 0.\nPROCEDURE DIVISION.\n"
            + string.Concat(Enumerable.Repeat("PERFORM 1 TIMES\n", depth)) + "ADD 1 TO T\n" + string.Concat(Enumerable.Repeat("END-PERFORM\n", depth)) + "DISPLAY T.\nSTOP RUN.\n");
        var result = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Of(2023), Path.Combine(TempDir, "nest.dll"),
            SourceFormat: WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Free), new RoslynBackend());
        Assert.True(result.Success, string.Join('\n', result.Diagnostics.Errors()));
        string[] lines = File.ReadAllLines(result.GeneratedSourcePath!);
        Assert.Equal(depth, lines.Count(line => line.Contains("for (long __i", StringComparison.Ordinal)));
        Assert.Equal(256, lines.Max(line => line.Length - line.TrimStart(' ').Length));
        Assert.Equal((true, "0001", ""), RunAssembly(result.OutputDll));
    }

    /// <summary>The shapes the writer reads without a parse (<see cref="LexicalLine"/>): each is the parser's answer, point
    /// and droppable locals alike. A shape the reading answers differently from Roslyn would place a point the build never keeps.</summary>
    [Theory]
    [InlineData("    B = (long)(FixedPointStore.Store(A, 0, _P_1, CobolRounding.Truncation));")]
    [InlineData("Foo(a, b);")]
    [InlineData("    X.Y[3] = Z == W;  ")]
    [InlineData("s = \"a;b\";")]                         // a string holding a semicolon
    [InlineData("c = ';'; d = 2;")]                      // two statements: the first is the point
    [InlineData("__pc = 5; __atExit = false; goto __xfer;")]
    [InlineData("x.y.Z(\"q\\\"r\");")]                    // an escaped quote
    [InlineData("global::Cobol.X.Y(1, 2);")]
    [InlineData("i++;")]
    [InlineData("n += 3;")]
    [InlineData("a[1] = 2;")]
    [InlineData("return;")]
    [InlineData("return Foo(1, \"x;y\");")]
    [InlineData("throw new StopRun();")]
    [InlineData("goto __xfer;")]
    [InlineData("break;")]
    [InlineData("continue;")]
    [InlineData("if (A > 1L)")]
    [InlineData("if (__Dispatch(8, 8, __direct) == ElementReturn.Returned) return ElementReturn.Returned;")]
    [InlineData("if (f(\"a)b\")) x = 1;")]               // a parenthesis inside a string
    [InlineData("    while (i < n)")]
    [InlineData("switch (__name)")]
    [InlineData("lock (typeof(C))")]
    [InlineData("using (var d = new System.IO.MemoryStream())")]
    [InlineData("try")]
    [InlineData("    else")]
    [InlineData("finally")]
    [InlineData("do")]
    [InlineData("{")]
    [InlineData("    }")]
    [InlineData("bool __sizeErr0 = false;")]            // a constant local: droppable
    [InlineData("long __n3 = 2L;")]
    [InlineData("string s = \"a;b\";")]
    [InlineData("var x = default(long);")]
    [InlineData("var x = default;")]
    [InlineData("object o = null;")]
    [InlineData("double d = 1e3;")]
    [InlineData("long m = -1;")]                        // a negation: not a literal
    [InlineData("long n = 2 * k;")]
    [InlineData("long d = 1 - x;")]                     // a number then an operator: not a literal
    [InlineData("double e = 1e-3;")]                    // a signed exponent: a literal
    [InlineData("long h = 0x1F_FFUL;")]
    [InlineData("long x = default (long);")]            // a default expression with a space before its parenthesis
    [InlineData("long t = default(long) + 1;")]
    [InlineData("bool earlier = flag; flag = false;")]
    [InlineData("var __kst0 = CobolFile.ReadShared(\"IX::A\", false, out var __kim0);")]
    [InlineData("x = 1; // trailing")]                   // the comment follows the point
    [InlineData("for (long __i3 = 0; __i3 < __n3; __i3++)")]
    [InlineData("for (i = 0; i < n; i++)")]
    [InlineData("    for (int i = 0 ; i < n; i++)")]
    [InlineData("long k;")]                              // no initializer
    [InlineData("global::System.Int64 w = 4;")]
    public void ALineTheWriterReadsLexically_IsAsTheParserReadsIt(string line)
    {
        Assert.True(LexicalLine.TryRead(line, out var lexical), line);
        var parsed = CSharpDirectiveWriter.ParsedPoint(line);
        Assert.Equal(parsed?.Start, lexical?.Start);
        Assert.Equal(parsed?.End, lexical?.End);
        Assert.Equal(parsed?.Droppable ?? [], lexical?.Droppable ?? []);
    }

    [Theory]
    [InlineData("x = F(() => { y = 2; return y; });")] // a lambda
    [InlineData("s = $\"a{b}\";")]                    // an interpolated string
    [InlineData("s = @\"a\";")]                       // a verbatim string
    [InlineData("Foo<int, long>(x);")]               // a generic call
    [InlineData("List<int> x = new();")]             // a generic type
    [InlineData("int[] a = null;")]                  // an array type
    [InlineData("string? s = null;")]                // a nullable type
    [InlineData("long a = 1, b = 2;")]               // two variables
    [InlineData("var r = 1..2;")]                    // a range, not a literal
    [InlineData("var m = 2.x;")]                     // a member of a number
    [InlineData("int[ ] a = null;")]                 // an array type with a space inside its brackets
    [InlineData("x = y is 1 and 2;")]                // a pattern combinator
    [InlineData("while (true)")]                     // no point of its own: the parser says so
    [InlineData("else if (a == 2)")]                 // a continuation
    [InlineData("} else {")]
    [InlineData("for (;;)")]                         // no initializer: the parser decides
    [InlineData("for (int i = 0, j = 1; i < j; i++)")]
    [InlineData("foreach (var c in s)")]
    [InlineData("case 1: x = 2; break;")]
    [InlineData("__xfer:")]                          // a label
    [InlineData("new Foo();")]
    [InlineData("x = y // no semicolon")]
    [InlineData("x = 1")]
    [InlineData("return Foo(x")]
    [InlineData("if (x switch { 1 => true, _ => false })")]
    public void AnythingElse_IsLeftToTheParser(string line) => Assert.False(LexicalLine.TryRead(line, out _), line);

    /// <summary>A constant local no line reads is settled without a parse; any other mention of the name leaves the decision to the
    /// parser, and where the reading answers, it is the parser's answer (<c>CSharpDirectiveWriter.Kept</c>).</summary>
    [Theory]
    [InlineData("bool f = false;\ntry\n{\nf = true;\n}", false)]
    [InlineData("bool f = false;\nif (f) x = 1;", true)]
    [InlineData("bool f = false;\nf += 1;", true)]
    [InlineData("bool f = false;\nG(out f);", true)]
    [InlineData("bool f = false;\ny = o.f;", true)]
    [InlineData("bool f = false;\nbool ff = false;\nff = true;", false)]
    [InlineData("bool f = false;\nif (f == g) { }", true)]
    [InlineData("bool f = false;\ntry { p->f = 1; }", true)]   // a member of a pointed-to object
    [InlineData("bool f = false;\ntry { a::f = 1; }", true)]
    [InlineData("bool f = false;\ntry { (f) = true; }", true)]
    [InlineData("bool f = false;\nif (g) f = true;\nelse f = false;", false)]
    public void ALocalNoLineReads_NeedsNoParse(string text, bool mayBeRead)
    {
        Assert.Equal(mayBeRead, LexicalLine.MayBeRead(text, ["f"]));
        if (!mayBeRead) Assert.False(CSharpDirectiveWriter.KeptByParse(text, ["f"]));
    }

    /// <summary>A line that continues a statement an earlier line began (an EVALUATE's second WHEN compiles to
    /// an <c>else if (...)</c> line, which a parse of the line alone reads as no statement) is read as Roslyn compiles it: the expected point
    /// is the first visible sequence point Roslyn itself writes on that line, in an optimized build with a portable PDB, read back here with
    /// <c>System.Reflection.Metadata</c>; none when Roslyn writes none.</summary>
    [Theory]
    [InlineData("if (a == 1)\n{\nF();\n}", "else if (a == 2)", "{\nF();\n}")]
    [InlineData("if (a == 1) G = 2;", "else G = 3;", "")]
    [InlineData("if (a == 1) G = 2;", "else F();", "")]
    [InlineData("if (a == 1) {\nF();", "} else {", "F();\n}")]
    [InlineData("if (a == 1) {\nF();", "} else if (a == 3) {", "F();\n}")]
    [InlineData("if (a == 1) G = 2;", "else", "F();")]
    [InlineData("try { F(); }", "catch (System.InvalidOperationException e) when (e.Message == \"x\")", "{ G = 1; }")]
    [InlineData("try { F(); }", "catch (System.InvalidOperationException) { G = 1; }", "")]
    [InlineData("try { F(); }", "catch (System.InvalidOperationException)", "{ G = 1; }")]
    [InlineData("try { F(); }", "catch { G = 1; }", "")]
    [InlineData("try {\nF();", "} catch (System.InvalidOperationException e) {", "G = 1;\n}")]
    [InlineData("try {\nF();", "} finally {", "G = 2;\n}")]
    [InlineData("if (a == 1)\n{\nG = 1;", "}", "")]
    [InlineData("while (a == 1)\n{\nG = 1;", "}", "")]
    [InlineData("for (int i = 0; i < a; i++)\n{\nG = 1;", "}", "")]
    [InlineData("foreach (var c in \"ab\")\n{\nG = 1;", "}", "")]
    [InlineData("switch (a)\n{\ncase 1:\n{\nG = 1;", "}", "break;\n}")]
    [InlineData("{\nG = 1;", "}", "")]
    [InlineData("try { F(); }", "finally { G = 2; }", "")]
    [InlineData("try { F(); }\ncatch (System.InvalidOperationException) { G = 1; }", "finally", "{ G = 2; }")]
    [InlineData("do\n{\nF();", "} while (G < 3);", "")]
    [InlineData("switch (a)\n{", "case 1: G = 3; break;", "default: break;\n}")]
    [InlineData("switch (a)\n{", "case 1:", "G = 3; break;\ndefault: break;\n}")]
    [InlineData("switch (a)\n{\ncase 1: G = 3; break;", "default: G = 4; break;", "}")]
    [InlineData("", "elsewhere = 3;", "")]   // a name that begins with a keyword is no continuation
    public void AContinuationLine_IsReadAsRoslynCompilesIt(string before, string line, string after)
    {
        string[] head = before.Length == 0 ? [] : before.Split('\n');
        string source = "class C\n{\nstatic int G;\nstatic int elsewhere;\nstatic void F() { G++; }\nstatic void M(int a)\n{\n"
            + string.Join("", head.Select(l => l + "\n")) + line + "\n" + after + "\n}\n}\n";
        int lineNumber = 7 + head.Length + 1;   // 1-based: the class's seven lines, the lines before, then the line
        var onLine = VisiblePoints(source)
            .Where(p => p.Line == lineNumber)
            .Select(p => (Start: p.Column - 1, End: p.EndLine == lineNumber ? p.EndColumn - 1 : line.Length))
            .OrderBy(p => p.Start).ToList();
        (int Start, int End)? expected = onLine.Count == 0 ? null : onLine[0];
        Assert.Equal(expected, CSharpDirectiveWriter.FirstSequencePoint(line));
    }

    /// <summary>Every visible sequence point Roslyn writes for <paramref name="source"/>, compiled optimized with a portable PDB: its document,
    /// 1-based start and end, and its method and IL offset.</summary>
    private static List<(string Document, int Line, int Column, int EndLine, int EndColumn, int Method, int Offset)> VisiblePoints(string source)
    {
        var tree = Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree.ParseText(source);
        var compilation = Microsoft.CodeAnalysis.CSharp.CSharpCompilation.Create("probe", [tree],
            [Microsoft.CodeAnalysis.MetadataReference.CreateFromFile(typeof(object).Assembly.Location)],
            new Microsoft.CodeAnalysis.CSharp.CSharpCompilationOptions(Microsoft.CodeAnalysis.OutputKind.DynamicallyLinkedLibrary,
                optimizationLevel: Microsoft.CodeAnalysis.OptimizationLevel.Release));
        using var pe = new MemoryStream();
        using var pdb = new MemoryStream();
        var emit = compilation.Emit(pe, pdb, options: new Microsoft.CodeAnalysis.Emit.EmitOptions(
            debugInformationFormat: Microsoft.CodeAnalysis.Emit.DebugInformationFormat.PortablePdb));
        Assert.True(emit.Success, string.Join("\n", emit.Diagnostics));
        pdb.Position = 0;
        using var provider = System.Reflection.Metadata.MetadataReaderProvider.FromPortablePdbStream(pdb);
        var reader = provider.GetMetadataReader();
        return [.. reader.MethodDebugInformation.SelectMany(m => reader.GetMethodDebugInformation(m).GetSequencePoints()
                .Where(p => !p.IsHidden)
                .Select(p => (reader.GetString(reader.GetDocument(p.Document).Name), p.StartLine, p.StartColumn, p.EndLine, p.EndColumn,
                    System.Reflection.Metadata.Ecma335.MetadataTokens.GetRowNumber(m), p.Offset)))];
    }

    /// <summary>The brace that ends a try, catch, finally, lock or using block is a sequence point of an optimized build (the leave, the
    /// release, the dispose), which a reading of the line alone cannot tell from an if's; the writer reads it from the blocks its lines
    /// opened. A statement that writes such a block around a nested statement owns that code: the brace takes the statement's point once
    /// more, after the nested statement's point. After an if block, nothing of the statement's follows.</summary>
    [Theory]
    [InlineData("try", "finally { G = 2; }", true)]
    [InlineData("lock (typeof(C))", "", true)]
    [InlineData("using (var d = new System.IO.MemoryStream())", "", true)]
    [InlineData("try   // a comment", "catch (System.InvalidOperationException) { }", true)]
    [InlineData("if (G == 1)", "", false)]
    [InlineData("while (G == 1)", "", false)]
    public void TheBraceEndingABlock_IsTheEnclosingStatementsCode_WhenRoslynGivesItAPoint(string header, string trailer, bool resumed)
    {
        string file = Path.Combine(TempDir, "brace.cob");
        var outer = new WiseOwl.Cobol.Compiler.Binding.Bound.StatementSpan(file, 1, 8, 1, 20, 12);
        var inner = new WiseOwl.Cobol.Compiler.Binding.Bound.StatementSpan(file, 2, 12, 2, 24, 16);
        var w = new CSharpDirectiveWriter();
        w.HideUnmappedLines(TempDir);
        using (w.Block("class C"))
        {
            w.Line("static int G;");
            using (w.Block("static void M()"))
            using (w.Map(outer))
            {
                w.Line("G = 0;");
                using (w.Block(header))
                using (w.Map(inner))
                    w.Line("G = 1;");
                if (trailer.Length > 0) w.Line(trailer);
            }
        }
        var points = VisiblePoints(w.ToString());
        Assert.All(points, p => Assert.Equal("brace.cob", p.Document));
        var atOuter = points.Where(p => (p.Line, p.Column) == (1, 8)).OrderBy(p => p.Offset).ToList();
        var atInner = Assert.Single(points, p => (p.Line, p.Column) == (2, 12));
        Assert.Equal(points.Count, atOuter.Count + 1);
        Assert.Equal(resumed ? 2 : 1, atOuter.Count);
        Assert.True(atOuter[0].Offset < atInner.Offset);
        if (resumed) Assert.True(atInner.Offset < atOuter[1].Offset && atOuter[1].EndColumn < atOuter[0].EndColumn);   // the later point spans the verb
    }

    /// <summary>A statement whose C# begins with a local declared with a constant (an ADD ON SIZE ERROR's <c>bool __sizeErr0 = false;</c>),
    /// which an optimized build keeps or drops as the code after it reads the local: either way the statement's
    /// first point is at its first code, so the statement before it holds its own code alone (a call, five bytes of IL), and where the writer
    /// can show the store kept (the local read, and used in a try or catch block, an if's body or a loop) the statement has one point; with a nested statement, the
    /// statement's own first code is a call too, and so is the nested one's. The expected points are the
    /// ones Roslyn itself writes, read back from its PDB; the stops are each shape's: kept and shown (one), kept but not shown (two, the
    /// store's and the next line's), dropped (one: Roslyn keeps the last point of an IL offset). After a nested statement the same holds
    /// for the enclosing statement's resumed point.</summary>
    [Theory]
    [InlineData("try { if (G > 3) e = true; else G = 1; } catch (System.Exception) { e = true; }|if (e) F();", 1, false)]
    [InlineData("F();|if (G > 2) e = true;|if (e) F();", 1, false)]
    [InlineData("while (G < 3) { if (e) F(); G++; }", 1, false)]
    [InlineData("F();|if (e) F();", 2, false)]
    [InlineData("e = G > 5;|if (e) F();", 1, false)]
    [InlineData("try { F(); } catch (System.Exception) { e = true; }", 1, false)]
    [InlineData("try { if (G > 3) e = true; else G = 1; } catch (System.Exception) { e = true; }|if (e) F();", 1, true)]
    [InlineData("e = G > 5;|if (e) F();", 1, true)]
    public void AStatementBeginningWithAConstantStore_OwnsItsFirstCode(string lines, int stops, bool resumed)
    {
        string file = Path.Combine(TempDir, "flag.cob");
        var before = new WiseOwl.Cobol.Compiler.Binding.Bound.StatementSpan(file, 1, 8, 1, 20, 12);
        var statement = new WiseOwl.Cobol.Compiler.Binding.Bound.StatementSpan(file, 2, 8, 2, 30, 11);
        var nested = new WiseOwl.Cobol.Compiler.Binding.Bound.StatementSpan(file, 3, 12, 3, 24, 16);
        var w = new CSharpDirectiveWriter();
        w.HideUnmappedLines(TempDir);
        using (w.Block("class C"))
        {
            w.Line("static int G;");
            w.Line("static void F() { G++; }");
            using (w.Block("static void M()"))
            {
                using (w.Map(before)) w.Line("F();");   // call: 5 bytes of IL
                using (w.Map(statement))
                {
                    if (resumed)
                    {
                        w.Line("F();");                              // the statement's own first code: 5 bytes
                        using (w.Map(nested)) w.Line("F();");   // the nested statement's: 5 bytes
                    }
                    w.Line("bool e = false;");
                    foreach (string line in lines.Split('|')) w.Line(line);
                }
            }
        }
        var points = VisiblePoints(w.ToString());
        Assert.Equal(0, Assert.Single(points, p => p.Line == 1).Offset);
        if (resumed)
        {
            Assert.Equal(10, Assert.Single(points, p => p.Line == 3).Offset);
            var own = points.Where(p => p.Line == 2).OrderBy(p => p.Offset).ToList();
            Assert.Equal(5, own[0].Offset);   // the statement's first point spans the statement
            var verb = own.Skip(1).ToList();
            Assert.Equal(stops, verb.Count);
            Assert.Equal(15, verb[0].Offset);   // the resumed point: the store after the nested statement is the enclosing one's
            Assert.All(verb, p => Assert.Equal(11, p.EndColumn));   // spanning the verb
        }
        else
        {
            var own = points.Where(p => p.Line == 2).OrderBy(p => p.Offset).ToList();
            Assert.Equal(stops, own.Count);
            Assert.Equal(5, own[0].Offset);
            Assert.All(own, p => Assert.Equal(30, p.EndColumn));   // each spanning the statement
        }
    }

    /// <summary>The points of a copybook's statement at one position, paired with its copies' listing lines (DESIGN-listing.md section 6.9):
    /// "S" a first point (spanning the statement, end (1, 30)), "V" a later one (its verb, end (1, 15)). One first point per copy, or two
    /// (a droppable store kept and not shown kept, <see cref="AStatementBeginningWithAConstantStore_OwnsItsFirstCode"/>), each copy takes
    /// its own; a verb point goes with the first point before it; counts that do not divide fall back to k-th to k-th, the rest to the
    /// last.</summary>
    [Theory]
    [InlineData("S S", 2, "0 1")]
    [InlineData("S V S V", 2, "0 0 1 1")]
    [InlineData("S S V S S V", 2, "0 0 0 1 1 1")]
    [InlineData("S S S S", 2, "0 0 1 1")]
    [InlineData("S S S", 2, "0 1 1")]
    [InlineData("S S V", 1, "0 0 0")]
    public void ACopybooksPoints_GoToTheirCopies(string points, int lines, string expected)
    {
        var ends = points.Split(' ').Select(p => p == "S" ? (1, 30) : (1, 15)).ToList();
        Assert.Equal(expected, string.Join(" ", WiseOwl.Cobol.Compiler.Listing.ObjectCodeMapBuilder.Copies(ends, lines)));
    }

    /// <summary>The reviewer's hand-written shapes (<c>Fixtures/LexicalLines.txt</c>, one C# line each): on
    /// every one the reading refuses or gives the parser's answer, point and droppable locals alike.</summary>
    public static TheoryData<int> HandWrittenLines() => [.. Enumerable.Range(0, Fixture("LexicalLines.txt").Split('\n').Length)];

    [Theory]
    [MemberData(nameof(HandWrittenLines))]
    public void OnAHandWrittenLine_TheLexicalReadingRefusesOrAgreesWithTheParse(int index)
    {
        string line = Fixture("LexicalLines.txt").Split('\n')[index];
        if (LexicalLine.TryRead(line, out var lexical)) AssertParsed(line, lexical);
    }

    /// <summary>The reviewer's statements after a constant local's declaration (<c>Fixtures/LexicalKept.txt</c>: the locals, then the
    /// text, each block ended by a <c>%%</c> line): where the reading says no line reads the local, the parser keeps no store.</summary>
    public static TheoryData<int> HandWrittenStatements() => [.. Enumerable.Range(0, KeptBlocks().Length)];

    [Theory]
    [MemberData(nameof(HandWrittenStatements))]
    public void OnAHandWrittenStatement_ALocalTheReadingCallsUnreadIsNotKept(int index)
    {
        string[] parts = KeptBlocks()[index].Split('\n', 2);
        List<string> locals = [.. parts[0].Split(',')];
        if (!LexicalLine.MayBeRead(parts[1], locals)) Assert.False(CSharpDirectiveWriter.KeptByParse(parts[1], locals), parts[1]);
    }

    private static string[] KeptBlocks() =>
        [.. Fixture("LexicalKept.txt").Split("\n%%\n").Select(b => b.Trim('\n')).Where(b => b.Length > 0)];

    private static string Fixture(string name) =>
        File.ReadAllText(TestRepo.Tests("WiseOwl.Cobol.Tests.Unit", "Listing", "Fixtures", name)).Replace("\r", "").TrimEnd('\n');

    /// <summary>The drift net over generated source: every line of a slice of the NIST corpus, programs of each module (so each emitter
    /// family writes its shapes), compiled and read both ways. A new emitter shape the reading answers differently from the parser fails
    /// here and never reaches a PDB.</summary>
    [Theory]
    [InlineData("NC101A")]
    [InlineData("NC124A")]
    [InlineData("NC201A")]
    [InlineData("IX101A")]
    [InlineData("IX215A")]
    [InlineData("SQ101M")]
    [InlineData("SQ127A")]
    [InlineData("RL101A")]
    [InlineData("RL205A")]
    [InlineData("IC101A")]
    [InlineData("IF101A")]
    [InlineData("IF136A")]
    [InlineData("SM101A")]
    [InlineData("SM205A")]
    [InlineData("ST101A")]
    [InlineData("ST124A")]
    [InlineData("SG101A")]
    [InlineData("DB101A")]
    [InlineData("RW101A")]
    [InlineData("CM101M")]
    [InlineData("IC222A")]
    public void OnAProgramsGeneratedSource_TheLexicalReadingAgreesWithTheParse(string program)
    {
        string dll = Path.Combine(TempDir, program + ".dll");
        var result = CompilerDriver.Compile(new CompilerDriver.Options(TestRepo.Nist("programs", program + ".cob"), EditionInfo.Of(85), dll,
            NistTestName: program, CopyPaths: [TestRepo.Nist("copylib")]), new RoslynBackend());
        Assert.True(result.GeneratedSourcePath is { } cs && File.Exists(cs), program + " generated no C#");
        int read = 0;
        foreach (string line in File.ReadLines(result.GeneratedSourcePath!))
        {
            if (line.TrimStart().StartsWith('#') || !LexicalLine.TryRead(line, out var lexical)) continue;
            read++;
            AssertParsed(line, lexical);
        }
        Assert.True(read > 100, $"only {read} lines were compared");
    }

    private static void AssertParsed(string line, CSharpDirectiveWriter.LinePoint? lexical)
    {
        var parsed = CSharpDirectiveWriter.ParsedPoint(line);
        Assert.True(parsed?.Start == lexical?.Start && parsed?.End == lexical?.End
            && (parsed?.Droppable ?? []).SequenceEqual(lexical?.Droppable ?? []), $"lexical {lexical} parsed {parsed}: {line}");
    }
}

/// <summary>The scopes the printer opens on the directive writer, as a test writes them: a block (its header, a brace, an indented body and the closing brace, as
/// <c>CSharpStmtPrinter</c> prints one) and a statement's mapping (<see cref="CSharpDirectiveWriter.BeginStatement"/> to <see cref="CSharpDirectiveWriter.EndStatement"/>,
/// as a <c>StatementScope</c> prints).</summary>
file static class DirectiveWriterScopes
{
    public static IDisposable Block(this CSharpDirectiveWriter w, string header)
    {
        w.Line(header);
        w.Line("{");
        w.Indent();
        return new Closing(() => { w.Outdent(); w.Line("}"); });
    }

    public static IDisposable Map(this CSharpDirectiveWriter w, WiseOwl.Cobol.Compiler.Binding.Bound.StatementSpan span)
    {
        w.BeginStatement(span, resumed: false);
        return new Closing(w.EndStatement);
    }

    private sealed class Closing(Action close) : IDisposable
    {
        public void Dispose() => close();
    }
}
