// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Emit;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ A DEBUGGER STOPS ONCE PER REACHABLE STATEMENT, AT THE STATEMENT'S TEXT (kb/Work PB6834, PB6867; DESIGN-listing section 6.9). For each accepted witness:
/// <list type="bullet">
/// <item>the portable PDBs srm and cecil write hold, in the types that define the program's code, a visible sequence point at the span of every statement of the bound program that does not follow an
/// unconditional STOP RUN or GOBACK in its paragraph, a statement nested in another's phrase (ON OVERFLOW's DISPLAY, a WHEN's or an inline PERFORM's
/// statements) included, and exactly one point at that span; the two PDBs' points are equal. Every other visible point resumes a statement that encloses
/// another, spanning its verb (<see cref="StatementSpan.ResumedPointEnd"/>): the statement's code after the nested one (a WHEN's test after the previous
/// WHEN's statements, an inline PERFORM's step and test) is its own, so the debugger never shows the nested statement's line while it runs. A statement after an
/// unconditional STOP RUN or GOBACK in its paragraph is unreachable, has no code and so no point (kb/Work PB6867: the IL emitter emits no statement after an unconditional transfer, as the C# compiler
/// compiles none). A copy a class carries of a superclass's definitions (<c>__COPY_n_</c>, §2002:9.3.9 NOTE) renders that superclass's statements again, so its methods'
/// points are the same statements' second points: they are compared with the C# back end's and between the writers, never counted as statements of their own;</item>
/// <item>the C# back end's PDB is a comparison, not the authority (Roslyn is a guide): the set of its distinct visible spans is exactly the CIL points.</item>
/// </list>
/// </summary>
public sealed class CilPdbTests
{
    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.Admitted.Select(w => w.Name)];

    /// <summary>A visible sequence point, by its document's name and its span.</summary>
    internal readonly record struct Point(string Document, int Line, int Column, int EndLine, int EndColumn)
    {
        public override string ToString() => $"{Path.GetFileName(Document)}({Line},{Column})-({EndLine},{EndColumn})";

        /// <summary>The span's lines and width: what the test's own bind and a PDB state alike (see <see cref="StatementSpans"/>).</summary>
        public string Shape => $"lines {Line}-{EndLine}, width {EndColumn - Column}";
    }

    /// <summary>A bound statement's first point, whether it follows an unconditional STOP RUN or GOBACK in its paragraph (or is nested in one that does), and
    /// whether it encloses another statement, whose code after the nested one resumes at <paramref name="Verb"/>.</summary>
    private readonly record struct Statement(Point Span, Point Verb, bool AfterUnconditionalEnd, bool Encloses);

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
            List<Statement> reachable = [.. statements.Where(s => !s.AfterUnconditionalEnd)];
            string[] expectedShapes = [.. reachable.Select(s => s.Span.Shape).Order(StringComparer.Ordinal)];
            HashSet<string> resumable = [.. reachable.Where(s => s.Encloses).Select(s => s.Verb.Shape)];
            // a loop's test and step are code of its header, which carries the statement's first point again (DESIGN-listing section 6.9): only a statement that encloses another has one
            HashSet<string> recurring = [.. reachable.Where(s => s.Encloses).Select(s => s.Span.Shape)];

            List<string>? first = null;
            foreach (CilCompilation c in compilations.Skip(1))
            {
                string who = $"{BackendNames.Of(c.Backend)} on {witness}";
                Assert.True(File.Exists(c.Pdb), $"{who}: no PDB beside the assembly");
                List<Point> actual = Visible(c.Pdb, document: null);
                HashSet<MethodDefinitionHandle> copies = CopyMethods(c.Dll);
                // (a) One point per reachable statement at its span; every other point resumes an enclosing statement, at its verb or, where its loop header's code resumes, at its span.
                string[] firstShapes = [.. Visible(c.Pdb, document: null, exclude: copies).Select(p => p.Shape).Where(shape => !resumable.Contains(shape)).GroupBy(shape => shape)
                    .SelectMany(g => recurring.Contains(g.Key) ? g.Take(expectedShapes.Count(e => e == g.Key)) : g).Order(StringComparer.Ordinal)];
                Assert.True(expectedShapes.SequenceEqual(firstShapes),
                    $"{who}: the visible sequence points are not one per reachable statement at its span (and the verbs of enclosing statements)\nstatements:\n  {string.Join("\n  ", expectedShapes)}\npoints:\n  {string.Join("\n  ", actual.Select(p => p.Shape).Order(StringComparer.Ordinal))}");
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
    /// <item>every sequence point is at an instruction boundary; every reachable statement has its first visible point, and
    /// any other visible point resumes a statement already met that encloses another, at its verb or (its loop's test or step,
    /// code of the loop's header) at its span. Code need not follow the order the statements are written: a TEST AFTER loop's
    /// body precedes its test, and RETURN tests NOT AT END before AT END;</item>
    /// <item>each paragraph's first instruction, its case of the dispatcher's <c>switch</c>, carries the first point of the
    /// paragraph's first statement or of the statement its code begins with: the first statement nested in it, and so on;</item>
    /// <item>the code from a statement's point (its first or a resumed one) to the next point (visible or hidden) is that
    /// statement's: a DISPLAY's region loads exactly its own alphanumeric literals (<c>ldstr</c>, in the order written), and
    /// no other statement's region loads any DISPLAY literal of the program.</item>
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
                var bound = RepositoryCodecTests.BindFile(Path.Combine(c.Directory, c.Witness.SourceFile), c.Witness.Edition, c.Witness.Format,
                    repositoryDirectory: c.Witness.Repository is null ? null : c.Directory);
                // each program of the source (a contained program, the target of a CALL, included) has its own class and dispatcher
                foreach (var unit in bound.Units)
                    EachPointOfTheDispatcher(c, $"{BackendNames.Of(c.Backend)} on {witness}, program {unit.Name}", unit);
            }
        });
    }

    private static void EachPointOfTheDispatcher(CilCompilation c, string who, BoundUnit unit)
    {
        // a statement after an unconditional STOP RUN or GOBACK in its paragraph has no code and no point (kb/Work PB6867)
        HashSet<BoundStatement> unreachable = [.. StatementReachability.Of(unit.Bound).Where(r => r.AfterUnconditionalEnd).Select(r => r.Statement)];
        List<List<BoundStatement>> paragraphs = [.. unit.Bound.Paragraphs
            .Select(p => p.Statements.Where(st => !unreachable.Contains(st)).SelectMany(Preorder).ToList())];
        List<BoundStatement> statements = [.. paragraphs.SelectMany(p => p)];
        HashSet<string> displayLiterals = [.. statements.OfType<BoundDisplay>().SelectMany(Literals)];

        var (instructions, switchTargets) = DispatcherCode(c.Dll, unit.ClassName);
        List<(int Offset, bool Hidden, string Shape)> points = DispatcherPoints(c.Dll, c.Pdb, unit.ClassName);
        HashSet<int> boundaries = [.. instructions.Select(i => i.Offset)];
        Assert.All(points, p => Assert.True(boundaries.Contains(p.Offset), $"{who}: a sequence point at IL_{p.Offset:X4}, inside an instruction"));

        // each paragraph's case carries the first point of its first statement or of the statement its code begins with
        for (int pi = 0; pi < paragraphs.Count; pi++)
        {
            if (paragraphs[pi].Count == 0) continue;
            int target = switchTargets[pi];
            HashSet<string> leading = [.. Leading(paragraphs[pi][0]).Select(Shape)];
            Assert.True(points.Any(p => p.Offset == target && !p.Hidden && leading.Contains(p.Shape)),
                $"{who}: paragraph {pi}'s case at IL_{target:X4} carries no first point of its leading statements ({string.Join("; ", leading)})");
        }

        // the visible points in offset order: each is a statement's first point, or resumes a statement already met that encloses another
        var met = new List<BoundStatement>();
        foreach (var (start, _, shape) in points.Where(p => !p.Hidden))
        {
            BoundStatement statement;
            if (statements.FirstOrDefault(st => !met.Contains(st) && Shape(st) == shape) is { } fresh)
            {
                statement = fresh;
                met.Add(statement);
            }
            else
            {
                BoundStatement? resumed = met.LastOrDefault(st => (VerbShape(st) == shape || Shape(st) == shape) && Preorder(st).Skip(1).Any());
                Assert.True(resumed is not null,
                    $"{who}: the visible point at IL_{start:X4} ({shape}) is neither a statement's first point nor the point of a statement met that encloses another");
                statement = resumed!;
            }
            int end = points.Select(p => p.Offset).Where(o => o > start).DefaultIfEmpty(int.MaxValue).Min();
            List<string> loaded = [.. instructions.Where(i => i.Offset >= start && i.Offset < end && i.String is not null).Select(i => i.String!)];
            if (statement is BoundDisplay display)
                Assert.True(Literals(display).SequenceEqual(loaded.Where(displayLiterals.Contains)),
                    $"{who}: a DISPLAY's region [IL_{start:X4}, IL_{end:X4}) loads [{string.Join(", ", loaded)}], its literals are [{string.Join(", ", Literals(display))}]");
            else
                Assert.True(!loaded.Any(displayLiterals.Contains),
                    $"{who}: {statement.GetType().Name}'s region [IL_{start:X4}, IL_{end:X4}) loads a DISPLAY's literal: [{string.Join(", ", loaded)}]");
        }
        List<BoundStatement> pointless = [.. statements.Where(st => !met.Contains(st))];
        Assert.True(pointless.Count == 0, $"{who}: {pointless.Count} statements have no visible point in the dispatcher, the first {(pointless.Count > 0 ? pointless[0].GetType().Name : "")}");
    }

    /// <summary><paramref name="statement"/>, the first statement nested in it, the first nested in that, and so on: the statements whose point the code of
    /// <paramref name="statement"/> may begin with (a TEST AFTER loop's code begins with its body's).</summary>
    private static IEnumerable<BoundStatement> Leading(BoundStatement statement)
    {
        for (BoundStatement? s = Preorder(statement).FirstOrDefault(); s is not null; s = Preorder(s).Skip(1).FirstOrDefault()) yield return s;
    }

    /// <summary><paramref name="statement"/> and the statements nested in its phrases, in the order written: each statement that has a span, and so a point
    /// (CONTINUE and EXIT, <see cref="BoundNop"/>, have no code and so none); a
    /// statement list with none (an imperative statement's sequence) is the statements it holds.</summary>
    private static IEnumerable<BoundStatement> Preorder(BoundStatement statement)
    {
        if (statement.Span is not null && statement is not BoundNop) yield return statement;
        // a SEARCH lays its WHEN statements out in the scan and its AT END statements after it (§2023:14.9.37.4 GR1), not in the order the phrases are written
        IEnumerable<BoundStatement> children = statement is BoundSearch search
            ? [.. search.Whens.SelectMany(w => w.Statements), .. search.AtEnd ?? []]
            : statement.StatementChildren();
        foreach (BoundStatement child in children)
            foreach (BoundStatement nested in Preorder(child))
                yield return nested;
    }

    /// <summary>A bound statement's first point as <see cref="Point.Shape"/> states it.</summary>
    private static string Shape(BoundStatement statement) => PointOf(statement.Span!).Shape;

    /// <summary>A bound statement's later (resumed) point as <see cref="Point.Shape"/> states it.</summary>
    private static string VerbShape(BoundStatement statement) => VerbPointOf(statement.Span!).Shape;

    /// <summary>The first point of a bound span (<see cref="StatementSpan.PointEnd"/>).</summary>
    private static Point PointOf(StatementSpan span) => new(span.File, span.Line, span.Column, span.PointEnd.Line, span.PointEnd.Column);

    /// <summary>A later point of a bound span, at its verb (<see cref="StatementSpan.ResumedPointEnd"/>).</summary>
    private static Point VerbPointOf(StatementSpan span) => new(span.File, span.Line, span.Column, span.ResumedPointEnd.Line, span.ResumedPointEnd.Column);

    /// <summary>The alphanumeric literals of <paramref name="display"/> as its code loads them, in the order written: each run of adjacent literal operands is one string
    /// of their characters (the concatenation's constant operands are folded once, kb/Work PB6864), and an empty one loads nothing this test reads.</summary>
    private static IEnumerable<string> Literals(BoundDisplay display)
    {
        var run = new System.Text.StringBuilder();
        foreach (BoundOperand operand in display.Operands)
        {
            if (operand is BoundStringLiteral literal)
            {
                run.Append(literal.Value);
                continue;
            }
            if (run.Length > 0) yield return run.ToString();
            run.Clear();
        }
        if (run.Length > 0) yield return run.ToString();
    }

    private static readonly Dictionary<ushort, OpCode> s_opcodes = typeof(OpCodes)
        .GetFields(BindingFlags.Public | BindingFlags.Static).Select(f => (OpCode)f.GetValue(null)!).ToDictionary(o => (ushort)o.Value);

    /// <summary>The program's dispatcher (<c>__Dispatch</c>): each instruction's offset and the string an <c>ldstr</c> loads,
    /// and the targets of its paragraph <c>switch</c> (its first), one per paragraph.</summary>
    private static (List<(int Offset, string? String)> Instructions, int[] SwitchTargets) DispatcherCode(string dll, string programClass)
    {
        using var pe = new PEReader(new MemoryStream(File.ReadAllBytes(dll)));
        MetadataReader md = pe.GetMetadataReader();
        MethodDefinition dispatch = md.GetMethodDefinition(Dispatcher(md, programClass));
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

    /// <summary>The dispatcher's sequence points, visible and hidden, in IL offset order, each visible one with its span's <see cref="Point.Shape"/>.</summary>
    private static List<(int Offset, bool Hidden, string Shape)> DispatcherPoints(string dll, string pdb, string programClass)
    {
        using var pe = new PEReader(new MemoryStream(File.ReadAllBytes(dll)));
        MetadataReader md = pe.GetMetadataReader();
        MethodDefinitionHandle dispatch = Dispatcher(md, programClass);
        using var provider = MetadataReaderProvider.FromPortablePdbStream(new MemoryStream(File.ReadAllBytes(pdb)));
        MetadataReader debug = provider.GetMetadataReader();
        return [.. debug.GetMethodDebugInformation(dispatch.ToDebugInformationHandle()).GetSequencePoints()
            .Select(p => (p.Offset, p.IsHidden, p.IsHidden ? "" : new Point("", p.StartLine, p.StartColumn, p.EndLine, p.EndColumn).Shape)).OrderBy(p => p.Offset)];
    }

    /// <summary>The dispatcher (<c>__Dispatch</c>) of the program whose class is <paramref name="programClass"/> (<see cref="BoundUnit.ClassName"/>).</summary>
    private static MethodDefinitionHandle Dispatcher(MetadataReader md, string programClass) =>
        md.MethodDefinitions.Single(h => md.GetMethodDefinition(h) is var m && md.GetString(m.Name) == "__Dispatch"
            && md.GetString(md.GetTypeDefinition(m.GetDeclaringType()).Name) == programClass);

    /// <summary>The span of every statement of the witness's bound programs (its units and its class units' halves, <see cref="StatementReachability.Programs"/>), nested statements included (<see cref="Preorder"/>), as the lowering marks it (the end column
    /// exclusive, at least one past the start), and whether an unconditional STOP RUN or GOBACK precedes it in its paragraph (<see cref="StatementReachability"/>, the one reading the CIL census shares).
    /// The test binds the source through the front end alone, whose spans name the text and count columns from the program
    /// text area, so a statement is matched to a point by its lines and width (<see cref="Point.Shape"/>).</summary>
    private static List<Statement> StatementSpans(CilCompilation c)
    {
        var compilation = RepositoryCodecTests.BindFile(Path.Combine(c.Directory, c.Witness.SourceFile), c.Witness.Edition, c.Witness.Format,
            repositoryDirectory: c.Witness.Repository is null ? null : c.Directory);
        var statements = new List<Statement>();
        // every bound program that holds statements, the class units' object and factory halves (their methods' statements) included, as the CIL census reads them
        foreach (var program in StatementReachability.Programs(compilation))
            foreach (var (top, ended) in StatementReachability.Of(program))
            {
                if (top.Span is null) throw new InvalidOperationException($"{top.GetType().Name} of {c.Witness} has no span");
                foreach (BoundStatement statement in Preorder(top))
                    statements.Add(new Statement(PointOf(statement.Span!), VerbPointOf(statement.Span!), ended, Preorder(statement).Skip(1).Any()));
            }
        return statements;
    }

    /// <summary>The visible sequence points of the portable PDB at <paramref name="pdb"/>, of the document whose file name is
    /// <paramref name="document"/> (every document when null).</summary>
    private static List<Point> Visible(string pdb, string? document, IReadOnlySet<MethodDefinitionHandle>? exclude = null)
    {
        using var provider = MetadataReaderProvider.FromPortablePdbStream(new MemoryStream(File.ReadAllBytes(pdb)));
        MetadataReader md = provider.GetMetadataReader();
        var points = new List<Point>();
        foreach (MethodDebugInformationHandle h in md.MethodDebugInformation)
        {
            if (exclude is not null && exclude.Contains(h.ToDefinitionHandle())) continue;
            foreach (SequencePoint point in md.GetMethodDebugInformation(h).GetSequencePoints())
            {
                if (point.IsHidden) continue;
                string name = md.GetString(md.GetDocument(point.Document).Name);
                if (document is not null && !string.Equals(Path.GetFileName(name), document, StringComparison.OrdinalIgnoreCase)) continue;
                points.Add(new Point(name, point.StartLine, point.StartColumn, point.EndLine, point.EndColumn));
            }
        }
        return points;
    }

    /// <summary>The methods of the assembly <paramref name="dll"/> that a copy of a superclass's definitions holds (<see cref="NamingConvention.CopyClassName"/>, its factory half
    /// too), nested types (a closure's) by their outermost type.</summary>
    private static HashSet<MethodDefinitionHandle> CopyMethods(string dll)
    {
        using var pe = new PEReader(new MemoryStream(File.ReadAllBytes(dll)));
        MetadataReader md = pe.GetMetadataReader();
        var copies = new HashSet<MethodDefinitionHandle>();
        foreach (TypeDefinitionHandle handle in md.TypeDefinitions)
        {
            TypeDefinition outermost = md.GetTypeDefinition(handle);
            while (!outermost.GetDeclaringType().IsNil) outermost = md.GetTypeDefinition(outermost.GetDeclaringType());
            string name = md.GetString(outermost.Name);
            if (name.StartsWith(NamingConvention.CopyClassPrefix, StringComparison.Ordinal)
                || name.StartsWith(NamingConvention.FactoryClassPrefix + NamingConvention.CopyClassPrefix, StringComparison.Ordinal))
                copies.UnionWith(md.GetTypeDefinition(handle).GetMethods());
        }
        return copies;
    }
}
