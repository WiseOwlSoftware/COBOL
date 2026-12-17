// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Emit;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ A DEBUGGER STOPS ONCE PER REACHABLE STATEMENT, AT THE STATEMENT'S TEXT (kb/Work PB6834, PB6867; DESIGN-listing section 6.9). For each accepted witness:
/// <list type="bullet">
/// <item>the portable PDBs srm and cecil write hold, for every statement of the bound program that does not follow an unconditional STOP RUN or GOBACK in its
/// paragraph, exactly one visible sequence point at the statement's span, and no other visible point; the two PDBs' points are equal. A statement after such an
/// end is unreachable, has no code and so no point (kb/Work PB6867: the IL printer prints no statement after an unconditional transfer, as the C# compiler
/// compiles none);</item>
/// <item>the C# back end's PDB is a comparison, not the authority (Roslyn is a guide): the set of its distinct visible spans is exactly the CIL points.</item>
/// </list>
/// </summary>
public sealed class CilPdbTests
{
    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.Admitted.Where(w => !w.NestedStatements).Select(w => w.Name)];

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
    public void CilPdb_HasOnePointPerReachableStatement_AndTheCSharpPdbsSpans(string name)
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
            string[] expectedShapes = [.. statements.Where(s => !s.AfterUnconditionalEnd).Select(s => s.Span.Shape).Order(StringComparer.Ordinal)];

            List<string>? first = null;
            foreach (CilCompilation c in compilations.Skip(1))
            {
                string who = $"{BackendNames.Of(c.Backend)} on {witness}";
                Assert.True(File.Exists(c.Pdb), $"{who}: no PDB beside the assembly");
                List<Point> actual = Visible(c.Pdb, document: null);
                // (a) One point per reachable statement at its span, no other.
                string[] actualShapes = [.. actual.Select(p => p.Shape).Order(StringComparer.Ordinal)];
                Assert.True(expectedShapes.SequenceEqual(actualShapes),
                    $"{who}: the visible sequence points are not one per reachable statement at its span\nstatements:\n  {string.Join("\n  ", expectedShapes)}\npoints:\n  {string.Join("\n  ", actualShapes)}");
                List<string> points = [.. actual.Select(p => p.ToString()).Order(StringComparer.Ordinal)];
                if (first is null) first = points;
                else Assert.True(first.SequenceEqual(points), $"{who}: the points differ from srm's\nsrm:\n  {string.Join("\n  ", first)}\ncecil:\n  {string.Join("\n  ", points)}");

                // (b) Against the C# back end: its distinct spans are exactly CIL's.
                List<string> missing = [.. reference.Where(r => !points.Contains(r))];
                Assert.True(missing.Count == 0, $"{who}: spans of the C# back end's PDB the CIL PDB lacks:\n  {string.Join("\n  ", missing)}");
                List<string> extra = [.. points.Where(p => !reference.Contains(p))];
                Assert.True(extra.Count == 0, $"{who}: CIL points the C# back end's PDB lacks:\n  {string.Join("\n  ", extra)}");
            }
        });
    }

    /// <summary>
    /// ⛔ EACH POINT IS AT ITS STATEMENT'S FIRST INSTRUCTION (the lead's review item 5: a point one statement late passed
    /// the span test). In the dispatcher, in IL order:
    /// <list type="bullet">
    /// <item>every sequence point is at an instruction boundary, and the visible points, in offset order, are the
    /// statements in the order the program states them (paragraph by paragraph);</item>
    /// <item>the first statement of each paragraph has its point at that paragraph's case of the dispatcher's
    /// <c>switch</c>, the paragraph's first instruction;</item>
    /// <item>the code from a statement's point to the next point (visible or hidden) is that statement's: a DISPLAY's
    /// region loads exactly its own alphanumeric literals (<c>ldstr</c>, in the order written), and no other statement's
    /// region loads any DISPLAY literal of the program.</item>
    /// </list>
    /// A point one statement late fails the second check at a paragraph's first statement and the third wherever a
    /// DISPLAY's code falls into its neighbour's region.
    /// </summary>
    [Theory]
    [MemberData(nameof(Witnesses))]
    public void EachPoint_IsAtTheFirstInstructionOfItsStatement(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.Cil, compilations =>
        {
            foreach (CilCompilation c in compilations)
            {
                Assert.True(c.Result.Success, CilWitness.Describe(c));
                string who = $"{BackendNames.Of(c.Backend)} on {witness}";
                var bound = RepositoryCodecTests.BindFile(Path.Combine(c.Directory, c.Witness.SourceFile), c.Witness.Edition, c.Witness.Format);
                // a statement after an unconditional STOP RUN or GOBACK in its paragraph has no code and no point (kb/Work PB6867)
                HashSet<BoundStatement> unreachable = [.. StatementReachability.Of(bound.Units.Single().Bound).Where(r => r.AfterUnconditionalEnd).Select(r => r.Statement)];
                List<List<BoundStatement>> paragraphs = [.. bound.Units.Single().Bound.Paragraphs.Select(p => p.Statements.Where(st => !unreachable.Contains(st)).ToList())];
                List<BoundStatement> statements = [.. paragraphs.SelectMany(p => p)];
                HashSet<string> displayLiterals = [.. statements.OfType<BoundDisplay>().SelectMany(Literals)];

                var (instructions, switchTargets) = DispatcherCode(c.Dll);
                List<(int Offset, bool Hidden)> points = DispatcherPoints(c.Dll, c.Pdb);
                HashSet<int> boundaries = [.. instructions.Select(i => i.Offset)];
                Assert.All(points, p => Assert.True(boundaries.Contains(p.Offset), $"{who}: a sequence point at IL_{p.Offset:X4}, inside an instruction"));
                List<int> visible = [.. points.Where(p => !p.Hidden).Select(p => p.Offset)];
                Assert.True(visible.Count == statements.Count, $"{who}: {visible.Count} visible points in the dispatcher, {statements.Count} statements");

                int k = 0;
                for (int pi = 0; pi < paragraphs.Count; pi++)
                    for (int si = 0; si < paragraphs[pi].Count; si++, k++)
                    {
                        BoundStatement statement = paragraphs[pi][si];
                        int start = visible[k];
                        if (si == 0)
                            Assert.True(start == switchTargets[pi],
                                $"{who}: paragraph {pi}'s first statement ({statement.GetType().Name}) has its point at IL_{start:X4}, its case at IL_{switchTargets[pi]:X4}");
                        int end = points.Select(p => p.Offset).Where(o => o > start).DefaultIfEmpty(int.MaxValue).Min();
                        List<string> loaded = [.. instructions.Where(i => i.Offset >= start && i.Offset < end && i.String is not null).Select(i => i.String!)];
                        if (statement is BoundDisplay display)
                            Assert.True(Literals(display).SequenceEqual(loaded.Where(displayLiterals.Contains)),
                                $"{who}: DISPLAY {k}'s region [IL_{start:X4}, IL_{end:X4}) loads [{string.Join(", ", loaded)}], its literals are [{string.Join(", ", Literals(display))}]");
                        else
                            Assert.True(!loaded.Any(displayLiterals.Contains),
                                $"{who}: {statement.GetType().Name} {k}'s region [IL_{start:X4}, IL_{end:X4}) loads a DISPLAY's literal: [{string.Join(", ", loaded)}]");
                    }
            }
        });
    }

    /// <summary>The non-empty alphanumeric literals of <paramref name="display"/>, in the order written.</summary>
    private static IEnumerable<string> Literals(BoundDisplay display) =>
        display.Operands.OfType<BoundStringLiteral>().Select(l => l.Value).Where(v => v.Length > 0);

    private static readonly Dictionary<ushort, OpCode> s_opcodes = typeof(OpCodes)
        .GetFields(BindingFlags.Public | BindingFlags.Static).Select(f => (OpCode)f.GetValue(null)!).ToDictionary(o => (ushort)o.Value);

    /// <summary>The program's dispatcher (<c>__Dispatch</c>): each instruction's offset and the string an <c>ldstr</c> loads,
    /// and the targets of its paragraph <c>switch</c> (its first), one per paragraph.</summary>
    private static (List<(int Offset, string? String)> Instructions, int[] SwitchTargets) DispatcherCode(string dll)
    {
        using var pe = new PEReader(new MemoryStream(File.ReadAllBytes(dll)));
        MetadataReader md = pe.GetMetadataReader();
        MethodDefinition dispatch = Dispatcher(md);
        byte[] il = pe.GetMethodBody(dispatch.RelativeVirtualAddress).GetILBytes()!;
        var instructions = new List<(int, string?)>();
        int[]? targets = null;
        int pos = 0;
        while (pos < il.Length)
        {
            int start = pos;
            ushort value = il[pos++];
            if (value == 0xFE) value = (ushort)(0xFE00 | il[pos++]);
            OpCode op = s_opcodes[value];
            string? loaded = null;
            switch (op.OperandType)
            {
                case OperandType.InlineNone: break;
                case OperandType.ShortInlineVar or OperandType.ShortInlineI or OperandType.ShortInlineBrTarget: pos += 1; break;
                case OperandType.InlineVar: pos += 2; break;
                case OperandType.InlineI8 or OperandType.InlineR: pos += 8; break;
                case OperandType.InlineSwitch:
                    int count = BitConverter.ToInt32(il, pos);
                    int baseOffset = pos + 4 + 4 * count;
                    // the dispatcher's own switch, over its paragraphs, is its first: it stands at the head, before any paragraph's code, so a later one is a statement's (GO TO DEPENDING ON's
                    // selection, §2023:14.9.17.4 GR2)
                    targets ??= [.. Enumerable.Range(0, count).Select(i => baseOffset + BitConverter.ToInt32(il, pos + 4 + 4 * i))];
                    pos = baseOffset;
                    break;
                case OperandType.InlineString:
                    loaded = md.GetUserString(MetadataTokens.UserStringHandle(BitConverter.ToInt32(il, pos) & 0xFFFFFF));
                    pos += 4;
                    break;
                default: pos += 4; break;   // a token, a 32-bit immediate or branch target, a float32
            }
            instructions.Add((start, loaded));
        }
        return (instructions, targets ?? throw new InvalidOperationException($"{dll}: the dispatcher has no switch"));
    }

    /// <summary>The dispatcher's sequence points, visible and hidden, in IL offset order.</summary>
    private static List<(int Offset, bool Hidden)> DispatcherPoints(string dll, string pdb)
    {
        using var pe = new PEReader(new MemoryStream(File.ReadAllBytes(dll)));
        MetadataReader md = pe.GetMetadataReader();
        MethodDefinitionHandle dispatch = md.MethodDefinitions.Single(h => md.GetString(md.GetMethodDefinition(h).Name) == "__Dispatch");
        using var provider = MetadataReaderProvider.FromPortablePdbStream(new MemoryStream(File.ReadAllBytes(pdb)));
        MetadataReader debug = provider.GetMetadataReader();
        return [.. debug.GetMethodDebugInformation(dispatch.ToDebugInformationHandle()).GetSequencePoints()
            .Select(p => (p.Offset, p.IsHidden)).OrderBy(p => p.Offset)];
    }

    private static MethodDefinition Dispatcher(MetadataReader md) =>
        md.MethodDefinitions.Select(md.GetMethodDefinition).Single(m => md.GetString(m.Name) == "__Dispatch");

    /// <summary>The span of every statement of the witness's bound program, as the lowering marks it (the end column
    /// exclusive, at least one past the start), and whether an unconditional STOP RUN or GOBACK precedes it in its paragraph (<see cref="StatementReachability"/>, the one reading the CIL census shares).
    /// The test binds the source through the front end alone, whose spans name the text and count columns from the program
    /// text area, so a statement is matched to a point by its lines and width (<see cref="Point.Shape"/>).</summary>
    private static List<Statement> StatementSpans(CilCompilation c)
    {
        var compilation = RepositoryCodecTests.BindFile(Path.Combine(c.Directory, c.Witness.SourceFile), c.Witness.Edition, c.Witness.Format);
        var statements = new List<Statement>();
        foreach (var unit in compilation.Units)
            foreach (var (statement, ended) in StatementReachability.Of(unit.Bound))
            {
                StatementSpan span = statement.Span ?? throw new InvalidOperationException($"{statement.GetType().Name} of {c.Witness} has no span");
                int endLine = Math.Max(span.EndLine, span.Line);
                int endColumn = endLine == span.Line ? Math.Max(span.EndColumn, span.Column + 1) : Math.Max(span.EndColumn, 2);
                statements.Add(new Statement(new Point(span.File, span.Line, span.Column, endLine, endColumn), ended));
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
