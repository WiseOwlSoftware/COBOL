// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ A DEBUGGER STOPS ONCE PER STATEMENT, AT THE STATEMENT'S TEXT, DEAD OR NOT (kb/Work PB6834 P6; DESIGN-listing section
/// 6.9; the lead's ruling 2026-12-06). For each accepted witness:
/// <list type="bullet">
/// <item>the portable PDBs srm and cecil write hold, for every statement of the bound program, exactly one visible
/// sequence point at the statement's span, and no other visible point; the two PDBs' points are equal;</item>
/// <item>the C# back end's PDB is a comparison, not the authority (Roslyn is a guide): the SET of its distinct visible
/// spans is a subset of the CIL points, and a CIL point it lacks belongs to an UNREACHABLE STATEMENT, one that follows an
/// unconditional STOP RUN or GOBACK in its paragraph (Roslyn writes no point for code after the throw that ends the
/// run unit), computed from the bound tree.</item>
/// </list>
/// </summary>
public sealed class CilPdbTests
{
    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.All.Select(w => w.Name)];

    /// <summary>A visible sequence point, by its document's name and its span.</summary>
    internal readonly record struct Point(string Document, int Line, int Column, int EndLine, int EndColumn)
    {
        public override string ToString() => $"{Path.GetFileName(Document)}({Line},{Column})-({EndLine},{EndColumn})";

        /// <summary>The span's lines and width: what the test's own bind and a PDB state alike (see <see cref="StatementSpans"/>).</summary>
        public string Shape => $"lines {Line}-{EndLine}, width {EndColumn - Column}";
    }

    /// <summary>A bound statement's span, and whether it follows an unconditional STOP RUN or GOBACK in its paragraph.</summary>
    private readonly record struct Statement(Point Span, bool AfterUnconditionalEnd);

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void CilPdb_HasOnePointPerStatement_AndCoversTheCSharpPdbsSpans_BeyondThemOnlyAfterAnUnconditionalEnd(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            CilCompilation csharp = compilations[0];
            List<Statement> statements = StatementSpans(csharp);
            Assert.NotEmpty(statements);
            HashSet<string> reference = [.. Visible(csharp.Pdb, witness.SourceFile).Select(p => p.ToString())];
            Assert.NotEmpty(reference);
            string[] expectedShapes = [.. statements.Select(s => s.Span.Shape).Order(StringComparer.Ordinal)];
            HashSet<string> deadShapes = [.. statements.Where(s => s.AfterUnconditionalEnd).Select(s => s.Span.Shape)];

            List<string>? first = null;
            foreach (CilCompilation c in compilations.Skip(1))
            {
                string who = $"{BackendNames.Of(c.Backend)} on {witness}";
                Assert.True(File.Exists(c.Pdb), $"{who}: no PDB beside the assembly");
                List<Point> actual = Visible(c.Pdb, document: null);
                // (a) One point per statement at its span, no other.
                string[] actualShapes = [.. actual.Select(p => p.Shape).Order(StringComparer.Ordinal)];
                Assert.True(expectedShapes.SequenceEqual(actualShapes),
                    $"{who}: the visible sequence points are not one per statement at its span\nstatements:\n  {string.Join("\n  ", expectedShapes)}\npoints:\n  {string.Join("\n  ", actualShapes)}");
                List<string> points = [.. actual.Select(p => p.ToString()).Order(StringComparer.Ordinal)];
                if (first is null) first = points;
                else Assert.True(first.SequenceEqual(points), $"{who}: the points differ from srm's\nsrm:\n  {string.Join("\n  ", first)}\ncecil:\n  {string.Join("\n  ", points)}");

                // (b) Against the C# back end: its distinct spans are CIL's, and CIL's extra spans are unreachable statements'.
                List<string> missing = [.. reference.Where(r => !points.Contains(r))];
                Assert.True(missing.Count == 0, $"{who}: spans of the C# back end's PDB the CIL PDB lacks:\n  {string.Join("\n  ", missing)}");
                List<string> extra = [.. actual.Where(p => !reference.Contains(p.ToString()) && !deadShapes.Contains(p.Shape)).Select(p => p.ToString())];
                Assert.True(extra.Count == 0,
                    $"{who}: CIL points the C# back end's PDB lacks, of statements that do not follow an unconditional STOP RUN or GOBACK:\n  {string.Join("\n  ", extra)}");
            }
        });
    }

    /// <summary>The span of every statement of the witness's bound program, as the lowering marks it (the end column
    /// exclusive, at least one past the start), and whether an unconditional STOP RUN or GOBACK precedes it in its paragraph.
    /// The test binds the source through the front end alone, whose spans name the text and count columns from the program
    /// text area, so a statement is matched to a point by its lines and width (<see cref="Point.Shape"/>).</summary>
    private static List<Statement> StatementSpans(CilCompilation c)
    {
        var compilation = RepositoryCodecTests.BindFile(Path.Combine(c.Directory, c.Witness.SourceFile), c.Witness.Edition, c.Witness.Format);
        var statements = new List<Statement>();
        foreach (var unit in compilation.Units)
            foreach (var paragraph in unit.Bound.Paragraphs)
            {
                bool ended = false;
                foreach (BoundStatement statement in paragraph.Statements)
                {
                    StatementSpan span = statement.Span ?? throw new InvalidOperationException($"{statement.GetType().Name} of {c.Witness} has no span");
                    int endLine = Math.Max(span.EndLine, span.Line);
                    int endColumn = endLine == span.Line ? Math.Max(span.EndColumn, span.Column + 1) : Math.Max(span.EndColumn, 2);
                    statements.Add(new Statement(new Point(span.File, span.Line, span.Column, endLine, endColumn), ended));
                    ended |= statement is BoundStop or BoundGoback;
                }
            }
        return statements;
    }

    /// <summary>The visible sequence points of the portable PDB at <paramref name="pdb"/>, of the document whose file name is
    /// <paramref name="document"/> (every document when null).</summary>
    private static List<Point> Visible(string pdb, string? document)
    {
        using var provider = MetadataReaderProvider.FromPortablePdbStream(new MemoryStream(File.ReadAllBytes(pdb)));
        MetadataReader md = provider.GetMetadataReader();
        var points = new List<Point>();
        foreach (MethodDebugInformationHandle h in md.MethodDebugInformation)
            foreach (SequencePoint point in md.GetMethodDebugInformation(h).GetSequencePoints())
            {
                if (point.IsHidden) continue;
                string name = md.GetString(md.GetDocument(point.Document).Name);
                if (document is not null && !string.Equals(Path.GetFileName(name), document, StringComparison.OrdinalIgnoreCase)) continue;
                points.Add(new Point(name, point.StartLine, point.StartColumn, point.EndLine, point.EndColumn));
            }
        return points;
    }
}
