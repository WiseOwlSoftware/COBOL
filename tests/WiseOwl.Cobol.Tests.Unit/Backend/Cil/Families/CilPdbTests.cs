// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ A DEBUGGER STOPS ONCE PER STATEMENT, AT THE STATEMENT'S TEXT, WHICHEVER BACK END WROTE THE PROGRAM (kb/Work PB6834
/// P6; DESIGN-listing section 6.9). For each accepted witness, the portable PDB srm writes and the one cecil writes hold,
/// for every statement of the bound program, exactly one visible sequence point at the statement's span, and no visible
/// point anywhere else; and the visible points are the ones the C# back end's PDB holds for the same program, document,
/// lines and columns.
/// </summary>
public sealed class CilPdbTests
{
    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.All.Select(w => w.Name)];

    /// <summary>A visible sequence point, by its document's name and its span.</summary>
    internal readonly record struct Point(string Document, int Line, int Column, int EndLine, int EndColumn)
    {
        public override string ToString() => $"{Path.GetFileName(Document)}({Line},{Column})-({EndLine},{EndColumn})";
    }

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void EachStatement_HasOneSequencePointAtItsSpan_AsInTheCSharpBackEndsPdb(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            CilCompilation csharp = compilations[0];
            List<Point> statements = StatementSpans(csharp);
            Assert.NotEmpty(statements);
            List<Point> reference = Visible(csharp.Pdb, new HashSet<string> { witness.SourceFile });
            foreach (CilCompilation c in compilations.Skip(1))
            {
                string who = $"{BackendNames.Of(c.Backend)} on {witness}";
                Assert.True(File.Exists(c.Pdb), $"{who}: no PDB beside the assembly");
                List<Point> actual = Visible(c.Pdb, documents: null);
                // Every statement, one point on its lines and of its width; no other point. (The test's own bind reads the
                // source through the front end alone, whose spans name the text and count columns from the program text
                // area, so the columns themselves are compared against the C# back end's PDB below, not against it.)
                string[] expectedSpans = [.. statements.Select(Shape).Order(StringComparer.Ordinal)];
                string[] actualSpans = [.. actual.Select(Shape).Order(StringComparer.Ordinal)];
                Assert.True(expectedSpans.SequenceEqual(actualSpans),
                    $"{who}: the visible sequence points are not one per statement at its span\nstatements:\n  {string.Join("\n  ", expectedSpans)}\npoints:\n  {string.Join("\n  ", actualSpans)}");
                string[] csharpPoints = [.. reference.Select(p => p.ToString()).Order(StringComparer.Ordinal)];
                string[] cilPoints = [.. actual.Select(p => p.ToString()).Order(StringComparer.Ordinal)];
                Assert.True(csharpPoints.SequenceEqual(cilPoints),
                    $"{who}: the visible sequence points differ from the C# back end's PDB\ncsharp:\n  {string.Join("\n  ", csharpPoints)}\n{BackendNames.Of(c.Backend)}:\n  {string.Join("\n  ", cilPoints)}");
                string[] csharpDocuments = [.. reference.Select(p => p.Document).Distinct().Order(StringComparer.Ordinal)];
                string[] cilDocuments = [.. actual.Select(p => p.Document).Distinct().Order(StringComparer.Ordinal)];
                Assert.True(csharpDocuments.SequenceEqual(cilDocuments),
                    $"{who}: the PDB names its documents unlike the C# back end's\ncsharp: {string.Join(", ", csharpDocuments)}\n{BackendNames.Of(c.Backend)}: {string.Join(", ", cilDocuments)}");
            }
        });

        static string Shape(Point p) => $"lines {p.Line}-{p.EndLine}, width {p.EndColumn - p.Column}";
    }

    /// <summary>The span of every statement of the witness's bound program, as the lowering marks it (the end column
    /// exclusive, at least one past the start). Its lines and its width are the statement's; its document and columns are
    /// the test bind's (see the caller).</summary>
    private static List<Point> StatementSpans(CilCompilation c)
    {
        var compilation = RepositoryCodecTests.BindFile(Path.Combine(c.Directory, c.Witness.SourceFile), c.Witness.Edition, c.Witness.Format);
        var points = new List<Point>();
        foreach (var unit in compilation.Units)
            foreach (var paragraph in unit.Bound.Paragraphs)
                foreach (BoundStatement statement in paragraph.Statements)
                {
                    StatementSpan span = statement.Span ?? throw new InvalidOperationException($"{statement.GetType().Name} of {c.Witness} has no span");
                    int endLine = Math.Max(span.EndLine, span.Line);
                    int endColumn = endLine == span.Line ? Math.Max(span.EndColumn, span.Column + 1) : Math.Max(span.EndColumn, 2);
                    points.Add(new Point(span.File, span.Line, span.Column, endLine, endColumn));
                }
        return points;
    }

    /// <summary>The visible sequence points of the portable PDB at <paramref name="pdb"/>, of the documents whose file names
    /// are those of <paramref name="documents"/> (every document when null).</summary>
    private static List<Point> Visible(string pdb, IReadOnlySet<string>? documents)
    {
        HashSet<string>? names = documents?.Select(Path.GetFileName).OfType<string>().ToHashSet(StringComparer.OrdinalIgnoreCase);
        using var provider = MetadataReaderProvider.FromPortablePdbStream(new MemoryStream(File.ReadAllBytes(pdb)));
        MetadataReader md = provider.GetMetadataReader();
        var points = new List<Point>();
        foreach (MethodDebugInformationHandle h in md.MethodDebugInformation)
            foreach (SequencePoint point in md.GetMethodDebugInformation(h).GetSequencePoints())
            {
                if (point.IsHidden) continue;
                string document = md.GetString(md.GetDocument(point.Document).Name);
                if (names is not null && !names.Contains(Path.GetFileName(document))) continue;
                points.Add(new Point(document, point.StartLine, point.StartColumn, point.EndLine, point.EndColumn));
            }
        return points;
    }
}
