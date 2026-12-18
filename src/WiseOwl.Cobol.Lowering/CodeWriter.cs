// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Runtime.CompilerServices;
using System.Text;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE LOWERING'S WRITER (kb/Work PB6838, PB6839; DESIGN-backend-abstraction.md §3.2; the plan's §2.5): the emitters write the generated
/// program through it, and it RECORDS what they write, as <see cref="RecordedOperation"/>s, instead of building text. Each run of the recording
/// (<see cref="OpenUnit"/>, <see cref="OpenMembers"/>, <see cref="OpenStatements"/>) closes into a hatch node the module's builders place: the module, its units and its
/// declared types are theirs (kb/Work PB6980), never the writer's. The hatch is the <see cref="UnconvertedStatements"/> (or <see cref="UnconvertedMembers"/>), which the C# printer (<c>WiseOwl.Cobol.Backend.CSharp.CSharpPrinter</c>) replays
/// verbatim into its line-directive writer, so the program's text, its <c>#line</c> directives and its sequence points are the printer's, not
/// the lowering's, and the lowering references no Roslyn package (the directives are read with Roslyn's parser).
/// <para>Two answers the emitters ask DURING emission are given here, from the operations the recorder holds: whether a
/// <see cref="DeferBlock(string)"/>'s header was written (<see cref="DeferredBlock.Opened"/>) and the text a statement emitter writes when it is
/// captured into one expression (<see cref="CaptureText(Action)"/>). Neither needs a line directive: a captured text is spliced into one
/// line, where no directive may stand, and a deferred header is two lines and a brace.</para>
/// </summary>
public sealed class CodeWriter
{
    private List<RecordedOperation> _operations = [];        // inside a run: the run's own list
    private readonly SortedSet<string> _textRecords = new(StringComparer.Ordinal);   // the record structs written as text (EmitModule.TextRecords)
    private readonly bool _textInUnitsOnly;                   // the module's writer: every operation stands in a run (OpenUnit, and the runs inside one)

    /// <summary>A writer. <paramref name="textInUnitsOnly"/> makes it the MODULE's writer (<c>ProgramEmitter</c>): the module's units are values its builder places
    /// (kb/Work PB6980), so text written outside every run would belong to no unit, and the writer refuses it, loudly, instead of losing it. A writer that records a
    /// fragment (a test's, or a text a producer splices into another through <see cref="ToString"/>) writes outside every run.</summary>
    public CodeWriter(bool textInUnitsOnly = false) => _textInUnitsOnly = textInUnitsOnly;

    /// <summary>The record struct <paramref name="name"/> is declared as text, here (<see cref="EmitModule.TextRecords"/>).</summary>
    public void DeclareTextRecord(string name) => _textRecords.Add(name);

    /// <summary>The record structs declared as text so far (<see cref="DeclareTextRecord"/>), in ordinal order: what the module's builder states as
    /// <see cref="EmitModule.TextRecords"/>. A read of what was recorded, as <see cref="ToString"/> is.</summary>
    public ImmutableArray<string> TextRecords => [.. _textRecords];

    private readonly List<StatementSpan> _mappings = [];       // the statements being emitted, innermost last (mirrors the printer's)

    private StringBuilder? _capture;                           // inside CaptureText: the captured lines, which are never recorded
    private int _capturedIndent;                               // the capture's own indentation

    /// <summary>Whether the writer is inside <see cref="CaptureText(Action)"/>: what is written lands in a text, and no run of text can open.</summary>
    public bool IsCapturingText => _capture is not null;

    /// <summary>⛔ OPEN A RUN OF THE MODULE'S TOP-LEVEL TEXT (kb/Work PB6980): until <see cref="UnitRun.Close"/>, what the emitters write is text of an emitted unit, at
    /// the module's top level, which the module's builder places as a unit's body or a part of one (<see cref="EmitUnit.Body"/>). A unit run is the outermost run: the runs
    /// of members and of statements stand inside one, and a converted member may stand in it (<see cref="Member"/>), where the C# printer prints it. The caller's file and
    /// member are its <see cref="UnconvertedStatements.Site"/>.</summary>
    public UnitRun OpenUnit([CallerFilePath] string file = "", [CallerMemberName] string member = "")
    {
        if (_capture is not null || _runs.Count > 0) throw new InvalidOperationException("a unit's text is opened inside a captured text or another run of text");
        return Open(new UnitRun(this, SiteName.Of(file, member)));
    }

    private readonly Stack<(List<RecordedOperation> Outer, RecordedRun Run)> _runs = new();   // the open runs of text, innermost on top

    /// <summary>⛔ OPEN A RUN OF MEMBERS WRITTEN AS TEXT (kb/Work PB6902): until <see cref="MemberRun.Close"/>, what the emitters write is a run of a type's members whose
    /// emitters are not converted yet, recorded apart from the unit as a class-body door (<see cref="UnconvertedMembers"/>) that stands among the type's declared members, at
    /// the indentation it is printed at. The caller's file and member are its <see cref="UnconvertedMembers.Site"/>. A caller writes a type's members in order: a run, a
    /// member node, the next run, so each node stands where its text stood.</summary>
    public MemberRun OpenMembers([CallerFilePath] string file = "", [CallerMemberName] string member = "") => Open(new MemberRun(this, SiteName.Of(file, member)));

    /// <summary>⛔ OPEN A RUN OF STATEMENTS WRITTEN AS TEXT INSIDE A NODE BODY (kb/Work PB6902): until <see cref="StatementRun.Close"/>, what the emitters write is a run of
    /// statements whose emitters are not converted yet, recorded apart as the <see cref="UnconvertedStatements"/> that stands among a node body's statements (a converted
    /// method whose body calls an unconverted producer), at the indentation the body prints it at. The caller's file and member are its site.</summary>
    public StatementRun OpenStatements([CallerFilePath] string file = "", [CallerMemberName] string member = "") => Open(new StatementRun(this, SiteName.Of(file, member)));

    /// <summary>⛔ THE MEMBERS PRODUCERS WRITE, AS NODES ONLY: each member node written (<see cref="Member"/>) while <paramref name="write"/> runs, in order, for a type whose
    /// families are all converted (an OO class half, an interface). A producer that writes a member as C# text there throws with the site and the text
    /// (<see cref="MemberRun.CloseAsNodes"/>): no printer prints it. It records no text of its own, so a converted family calls it.</summary>
    public ImmutableArray<EmitMember> CollectMembers(Action write, [CallerFilePath] string file = "", [CallerMemberName] string member = "")
    {
        var run = OpenMembers(file, member);
        write();
        return run.CloseAsNodes();
    }

    /// <summary>⛔ THE STATEMENTS PRODUCERS WRITE, AS NODES OF <paramref name="b"/> ONLY, for a body whose families are all converted (an OO method's activation): each
    /// statement written while <paramref name="write"/> runs, inside the statement mappings that enclose it (<see cref="StatementRun.CloseAsNodes"/>), and each statement a
    /// producer hands back as a node (<paramref name="write"/>'s argument) placed where it stands among them. A producer that writes a statement as C# text throws
    /// (<see cref="StatementRun.CloseAsNodesOnly"/>). It records no text of its own, so a converted family calls it.</summary>
    public ImmutableArray<EmitStmt> CollectStatements(EmitBuilder b, Action<Action<EmitStmt>> write, [CallerFilePath] string file = "", [CallerMemberName] string member = "")
    {
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        var run = OpenStatements(file, member);
        void Place(EmitStmt statement)
        {
            statements.AddRange(run.CloseAsNodesOnly(b));
            statements.Add(statement);
            run = OpenStatements(file, member);
        }
        write(Place);
        statements.AddRange(run.CloseAsNodesOnly(b));
        return statements.ToImmutable();
    }

    private T Open<T>(T run) where T : RecordedRun
    {
        if (_capture is not null) throw new InvalidOperationException("a run of text cannot be recorded inside a captured text");
        _runs.Push((_operations, run));
        _operations = [];
        return run;
    }

    /// <summary>An open run of text recorded apart from the unit (<see cref="OpenMembers"/>, <see cref="OpenStatements"/>).</summary>
    public abstract class RecordedRun
    {
        private readonly CodeWriter _writer;
        private bool _closed;

        private protected RecordedRun(CodeWriter writer, string site) => (_writer, Site) = (writer, site);

        /// <summary>The emitter member that opened the run.</summary>
        protected string Site { get; }

        /// <summary>End the run and return what was written since it opened. Runs close innermost first.</summary>
        private protected ImmutableArray<RecordedOperation> Take()
        {
            if (_closed || _writer._runs.Count == 0 || !ReferenceEquals(_writer._runs.Peek().Run, this))
                throw new InvalidOperationException("a run of text is closed twice, or before a run opened inside it");
            _closed = true;
            var (outer, _) = _writer._runs.Pop();
            var recorded = _writer._operations;
            _writer._operations = outer;
            return [.. recorded];
        }
    }

    /// <summary>An open run of members written as text (<see cref="OpenMembers"/>).</summary>
    public sealed class MemberRun : RecordedRun
    {
        internal MemberRun(CodeWriter writer, string site) : base(writer, site) { }

        /// <summary>⛔ End the run: the members written since it opened, in the order they were written. Each member node written into it
        /// (<see cref="CodeWriter.Member"/>) is itself; the text between two of them is the door (<see cref="UnconvertedMembers"/>) that stands where it was written, unless it
        /// is only blank lines before a member node, which are that member's <see cref="EmitMember.BlankLinesBefore"/>. Empty text is no member.</summary>
        public ImmutableArray<EmitMember> Close()
        {
            ImmutableArray<RecordedOperation> recording = Take();
            var members = ImmutableArray.CreateBuilder<EmitMember>();
            int start = 0;
            for (int i = 0; i <= recording.Length; i++)
            {
                if (i < recording.Length && recording[i].Kind != RecordedKind.Member) continue;
                ImmutableArray<RecordedOperation> text = recording[start..i];
                EmitMember? member = i < recording.Length ? recording[i].Member : null;
                if (member is not null && text.All(static op => op is { Kind: RecordedKind.Line, Text: "" }))
                    member = member with { BlankLinesBefore = member.BlankLinesBefore + text.Length };
                else if (!text.IsEmpty)
                    members.Add(new UnconvertedMembers(text, Site) { Origin = EmitFamily.Unconverted });
                if (member is not null) members.Add(member);
                start = i + 1;
            }
            return members.ToImmutable();
        }

        /// <summary>⛔ End the run as NODES ONLY: the member nodes written since it opened (<see cref="CodeWriter.Member"/>), in order. A run that holds text is a producer that
        /// still writes a member as C# text into a type whose families are converted, which no printer prints, so it throws with the site and the text.</summary>
        public ImmutableArray<EmitMember> CloseAsNodes()
        {
            var members = Close();
            if (members.OfType<UnconvertedMembers>().FirstOrDefault() is { } text)
                throw new InvalidOperationException($"{Site}: a producer wrote a member of a converted type as C# text, which no printer prints: {Excerpt(text.Recording)}");
            return members;
        }
    }

    /// <summary>The first lines of a recording, for the message of a run that should have held only nodes.</summary>
    private static string Excerpt(ImmutableArray<RecordedOperation> recording) =>
        string.Join(" ", recording.Select(static op => op.Text).Where(static t => !string.IsNullOrWhiteSpace(t)).Take(3));

    /// <summary>An open run of statements written as text inside a node body (<see cref="OpenStatements"/>).</summary>
    public sealed class StatementRun : RecordedRun
    {
        internal StatementRun(CodeWriter writer, string site) : base(writer, site) { }

        /// <summary>End the run: the statements written since it opened, as the hatch that stands where they were written.</summary>
        public UnconvertedStatements Close() => new(Take(), Site) { Origin = EmitFamily.Unconverted };

        /// <summary>⛔ End the run as NODES when it holds nothing but nodes (plan r2 P3): a recording that is only converted statements, each inside the
        /// statement mappings (<see cref="MapStatement"/>) that enclose it, is those statements, each mapping a <see cref="Tree.StatementScope"/> stamped with
        /// <paramref name="b"/>'s family, which the C# printer prints exactly as the recording replays (the mapping's begin, the statements, its end) and the IL printer
        /// can print at all. A recording that holds any text stays the one hatch <see cref="Close"/> returns; an empty one is no statement.</summary>
        public ImmutableArray<EmitStmt> CloseAsNodes(EmitBuilder b)
        {
            UnconvertedStatements run = Close();
            if (run.Recording.IsEmpty) return [];
            int at = 0;
            ImmutableArray<EmitStmt>? nodes = Scoped(b, run.Recording, ref at);
            return nodes is { } lifted && at == run.Recording.Length ? lifted : [run];
        }

        /// <summary>⛔ <see cref="CloseAsNodes"/> for a body whose families are all converted: a run that holds text is a producer that still writes a statement as C# text,
        /// which no printer prints, so it throws with the site and the text instead of handing back the hatch.</summary>
        public ImmutableArray<EmitStmt> CloseAsNodesOnly(EmitBuilder b)
        {
            var statements = CloseAsNodes(b);
            if (statements is [UnconvertedStatements text])
                throw new InvalidOperationException($"{text.Site}: a producer wrote a statement of a converted body as C# text, which no printer prints: {Excerpt(text.Recording)}");
            return statements;
        }

        /// <summary>The statements from <paramref name="at"/> up to the end of the recording or the <see cref="RecordedKind.EndStatement"/> that closes the scope they stand
        /// in; null when any operation is text.</summary>
        private static ImmutableArray<EmitStmt>? Scoped(EmitBuilder b, ImmutableArray<RecordedOperation> recording, ref int at)
        {
            var statements = ImmutableArray.CreateBuilder<EmitStmt>();
            while (at < recording.Length)
            {
                RecordedOperation operation = recording[at];
                switch (operation.Kind)
                {
                    case RecordedKind.Statement:
                        statements.Add(operation.Node!);
                        at++;
                        break;
                    case RecordedKind.BeginStatement:
                        at++;
                        if (Scoped(b, recording, ref at) is not { } inner || at == recording.Length) return null;
                        at++;   // its EndStatement
                        statements.Add(b.Stamp(new Tree.StatementScope(operation.Span!, b.Block(inner))));
                        break;
                    case RecordedKind.EndStatement:
                        return statements.ToImmutable();
                    default:
                        return null;
                }
            }
            return statements.ToImmutable();
        }
    }

    /// <summary>An open run of the module's top-level text (<see cref="OpenUnit"/>).</summary>
    public sealed class UnitRun : RecordedRun
    {
        internal UnitRun(CodeWriter writer, string site) : base(writer, site) { }

        /// <summary>End the run: the text written since it opened, as the hatch the module's builder places in a unit's body (an empty recording when nothing was
        /// written).</summary>
        public UnconvertedStatements Close() => new(Take(), Site) { Origin = EmitFamily.Unconverted };
    }

    /// <summary>Record one operation in the innermost open run, or outside every run when the writer records a fragment; the module's writer refuses an operation
    /// outside every run, which no unit would hold.</summary>
    private void Record(RecordedOperation operation)
    {
        if (_textInUnitsOnly && _runs.Count == 0)
            throw new InvalidOperationException($"the module's writer recorded a {operation.Kind} outside every unit's run of text (CodeWriter.OpenUnit): no unit holds it");
        _operations.Add(operation);
    }

    /// <summary>Increase the indentation level by one (4 spaces).</summary>
    public void Indent()
    {
        if (_capture is not null) _capturedIndent++;
        else
        {
            Record(new RecordedOperation(RecordedKind.Indent));
        }
    }

    /// <summary>Decrease the indentation level by one.</summary>
    public void Outdent()
    {
        if (_capture is not null) _capturedIndent = Math.Max(0, _capturedIndent - 1);
        else
        {
            Record(new RecordedOperation(RecordedKind.Outdent));
        }
    }

    /// <summary>Write a line at the current indentation. An empty argument writes a blank line.</summary>
    public void Line(string text = "")
    {
        if (text.Length == 0)
        {
            Append(text);
            return;
        }
        EmitHole.Check(text);
        _deferred?.Open();
        Append(text);
    }

    private void Append(string text)
    {
        if (_capture is { } capture)
        {
            if (text.Length > 0) capture.Append(' ', _capturedIndent * 4).Append(text);
            capture.Append('\n');
        }
        else if (EmitHole.Has(text))
        {
            // A converted node stands in this line (EmitHole): the operation holds the nodes, and the text its markers renumbered to them.
            string resolved = EmitHole.Resolve(text, out var holes);
            Record(new RecordedOperation(RecordedKind.Line, resolved, Holes: holes));
        }
        else Record(new RecordedOperation(RecordedKind.Line, text));
    }

    /// <summary>⛔ WRITE A CONVERTED MEMBER: inside a run of members (<see cref="OpenMembers"/>) the node becomes one of the type's members where it was
    /// written (<see cref="MemberRun.Close"/>); in a unit's text (a type an unconverted emitter still declares as text) the C# printer prints it where the recording stands. A
    /// member cannot stand inside a captured text or a run of statements.</summary>
    public void Member(EmitMember member)
    {
        if (_capture is not null || _runs.Count > 0 && _runs.Peek().Run is StatementRun)
            throw new InvalidOperationException($"a member node ({member.GetType().Name}) is written inside a captured text or a run of statements");
        Record(new RecordedOperation(RecordedKind.Member, Member: member));
    }

    /// <summary>⛔ WRITE A CONVERTED STATEMENT (kb/Work PB6863): the node is recorded as it is, and the C# printer prints it where the recording stands, at the indentation the
    /// recording has reached. Inside <see cref="CaptureText(Action)"/> the statement is captured as a hole, which the printer prints as one line, so a statement that is more
    /// than one line (a block) cannot be captured: the printer refuses it where the captured text lands.</summary>
    public void Node(EmitStmt statement)
    {
        if (_capture is not null) { Append(EmitHole.Text(statement)); return; }
        _deferred?.Open();
        Record(new RecordedOperation(RecordedKind.Statement, Node: statement));
    }

    /// <summary>
    /// Write an open-brace line and increase indentation; pair with <see cref="CloseBrace"/>. Returns a
    /// disposable so callers can use a <c>using</c> block to scope a brace pair.
    /// </summary>
    public BlockScope Block(string header)
    {
        Line(header);
        Line("{");
        Indent();
        return new BlockScope(this);
    }

    private DeferredBlock? _deferred;   // the innermost block whose header waits for the first line of code inside it

    /// <summary>⛔ A BLOCK WHOSE HEADER IS WRITTEN ONLY IF SOMETHING IS WRITTEN INSIDE IT: like <see cref="Block"/>, but the
    /// header and its brace wait for the first line of code written while the block is not <see cref="DeferredBlock.Suspend"/>ed. A caller
    /// that wraps a body in a guard the body may not need (the outer try of a COBOL-85 arithmetic statement whose every evaluation sits
    /// inside its receivers' own tries) learns from <see cref="DeferredBlock.Opened"/> whether the guard exists, and the text it would
    /// have written for nothing is never produced. Dispose closes the brace when the header was written.</summary>
    public DeferredBlock DeferBlock(string header) => _deferred = new DeferredBlock(this, header, _deferred);

    /// <summary>The header of a <see cref="DeferBlock"/>, written when its first line of code arrives.</summary>
    public sealed class DeferredBlock : IDisposable
    {
        private readonly CodeWriter _writer;
        private readonly string _header;
        private readonly DeferredBlock? _parent;
        private int _suspended;

        internal DeferredBlock(CodeWriter writer, string header, DeferredBlock? parent) => (_writer, _header, _parent) = (writer, header, parent);

        /// <summary>The header and its opening brace have been written, so a line of code stands inside the block.</summary>
        public bool Opened { get; private set; }

        /// <summary>Lines written until the returned scope ends do not open the block: they are inside a guard of their own.</summary>
        public SuspendScope Suspend()
        {
            _suspended++;
            return new SuspendScope(this);
        }

        internal void Open()
        {
            _parent?.Open();
            if (Opened || _suspended > 0) return;
            Opened = true;
            // The header's own lines must not open it again: the writer is detached while they are written.
            var innermost = _writer._deferred;
            _writer._deferred = null;
            _writer.Block(_header);
            _writer._deferred = innermost;
        }

        /// <summary>End the block: it closes its brace when it opened, and the enclosing deferred block is the writer's again.</summary>
        public void Dispose()
        {
            _writer._deferred = _parent;
            if (Opened) _writer.CloseBrace();
        }

        /// <summary>A <see cref="Suspend"/>ed stretch of lines.</summary>
        public readonly struct SuspendScope(DeferredBlock? block) : IDisposable
        {
            /// <summary>Ends the stretch; the default scope, suspending nothing, ends nothing.</summary>
            public void Dispose()
            {
                if (block is not null) block._suspended--;
            }
        }
    }

    /// <summary>Outdent and write a closing brace.</summary>
    public void CloseBrace()
    {
        Outdent();
        Line("}");
    }

    /// <summary>⛔ THE ROSLYN BACKEND'S SEQUENCE POINTS (DESIGN-listing.md section 6.9; behind the backend seam): from here on, every line
    /// written outside a statement is hidden from a debugger (<c>#line hidden</c>), so the only sequence points of the program are the
    /// statements' own. The program emitter calls it once, after the file's header. Each directive names its file relative to
    /// <paramref name="documentRoot"/> (<see cref="BackendOptions.DocumentRoot"/>), or by its full path when it is null. The printer writes
    /// the directives; this records that they are wanted.</summary>
    public void HideUnmappedLines(string? documentRoot) =>
        Record(new RecordedOperation(RecordedKind.HideUnmappedLines, documentRoot));

    /// <summary>Map the C# a statement emits to where the statement is written (<paramref name="span"/>; null: a statement with no
    /// position of its own, whose code belongs to the statement enclosing it), until the scope is disposed (the printer's
    /// <c>CodeWriter.BeginStatement</c> does the mapping, DESIGN-listing.md section 6.9). A nested node at the same span (a wrapper's inner
    /// node) is the same statement and maps nothing of its own. <paramref name="family"/> is the statement's construct family, recorded with the span, so a run of text
    /// the statement writes is declined in its family's name (<see cref="Tree.Admission"/>), not in the name of the member that opened the run.</summary>
    public StatementScope MapStatement(StatementSpan? span, EmitFamily family)
    {
        if (span is null || (_mappings.Count > 0 && _mappings[^1] == span)) return default;
        _mappings.Add(span);
        // Recorded inside a captured text too: the captured lines are the printer's no line, but a statement that ends there resumes the
        // statement enclosing it (CodeWriter.EndStatement), as it always did.
        Record(new RecordedOperation(RecordedKind.BeginStatement, Span: span, Family: family));
        return new StatementScope(this);
    }

    private void EndStatement()
    {
        _mappings.RemoveAt(_mappings.Count - 1);
        Record(new RecordedOperation(RecordedKind.EndStatement));
    }

    /// <summary>
    /// Run <paramref name="emit"/> and return everything it wrote, INSTEAD of recording it — the
    /// statement-emitter's output captured as a string.
    /// <para>It exists for EXPRESSION-POSITION statement text: a <c>BoundUdfEvaluated</c> per-evaluation window
    /// (ISO §2023:8.8.4.13 GR2) renders its pre-ops inside an immediately-invoked <c>Func&lt;bool&gt;</c>, whose body is
    /// C# statement text the condition renderer must have as a string. Capturing lets that body come from the ONE
    /// statement emitter — so a hoisted store gets the same scale alignment, truncation and wide-tier handling as
    /// it would at statement position — instead of a second hand-written store renderer.</para>
    /// <para>Indentation is reset to zero for the duration (the captured text is spliced into a single line) and
    /// restored afterwards, so a capture cannot perturb the surrounding layout. Re-entrant: the nested capture's
    /// span is its own.</para>
    /// </summary>
    public string CaptureText(Action emit)
    {
        var outer = _capture;
        int outerIndent = _capturedIndent;
        var capture = _capture = new StringBuilder();
        _capturedIndent = 0;
        try
        {
            emit();
            return capture.ToString();
        }
        finally
        {
            _capture = outer;
            _capturedIndent = outerIndent;
        }
    }

    /// <summary>The recorded lines as plain text, with no line directive (the printer adds those): the text of a recording that is spliced
    /// into another, as the host entry emitter splices its records.</summary>
    public override string ToString()
    {
        if (_operations.Any(o => o.Kind == RecordedKind.Statement || !o.Holes.IsDefaultOrEmpty))
            throw new InvalidOperationException("a recording that holds converted nodes is not plain text: it cannot be spliced as a string (kb/Work PB6863)");
        var text = new StringBuilder();
        int indent = 0;
        foreach (var operation in _operations)
            switch (operation.Kind)
            {
                case RecordedKind.Indent: indent++; break;
                case RecordedKind.Outdent: indent = Math.Max(0, indent - 1); break;
                case RecordedKind.Line:
                    if (operation.Text!.Length > 0) text.Append(' ', indent * 4).Append(operation.Text);
                    text.Append('\n');
                    break;
            }
        return text.ToString();
    }

    /// <summary>A <c>using</c>-scoped statement mapping (<see cref="MapStatement"/>); the default value maps nothing.</summary>
    public readonly struct StatementScope(CodeWriter? writer) : IDisposable
    {
        /// <summary>End the statement's mapping.</summary>
        public void Dispose() => writer?.EndStatement();
    }

    /// <summary>A <c>using</c>-scoped brace pair; closing it emits the matching <c>}</c>.</summary>
    public readonly struct BlockScope(CodeWriter writer) : IDisposable
    {
        /// <summary>Emit the closing brace for the block.</summary>
        public void Dispose() => writer.CloseBrace();
    }
}

/// <summary>The kind of one recorded writer call.</summary>
public enum RecordedKind : byte
{
    /// <summary><see cref="CodeWriter.Indent"/>.</summary>
    Indent,
    /// <summary><see cref="CodeWriter.Outdent"/>.</summary>
    Outdent,
    /// <summary><see cref="CodeWriter.Line"/>: <see cref="RecordedOperation.Text"/> is the line.</summary>
    Line,
    /// <summary><see cref="CodeWriter.HideUnmappedLines"/>: <see cref="RecordedOperation.Text"/> is the document root, or null.</summary>
    HideUnmappedLines,
    /// <summary>A statement's mapping begins: <see cref="RecordedOperation.Span"/> is where the statement is written.</summary>
    BeginStatement,
    /// <summary>The innermost statement's mapping ends.</summary>
    EndStatement,
    /// <summary><see cref="CodeWriter.Node"/>: <see cref="RecordedOperation.Node"/> is a converted statement the printer prints where the recording stands.</summary>
    Statement,
    /// <summary><see cref="CodeWriter.Member"/>: <see cref="RecordedOperation.Member"/> is a converted member of the type the recording declares.</summary>
    Member,
}

/// <summary>One call the emitters made on the <see cref="CodeWriter"/>, in the order they made it.</summary>
/// <param name="Kind">Which call.</param>
/// <param name="Text">The line (<see cref="RecordedKind.Line"/>) or the document root (<see cref="RecordedKind.HideUnmappedLines"/>).</param>
/// <param name="Span">The statement's place (<see cref="RecordedKind.BeginStatement"/>).</param>
/// <param name="Holes">The converted nodes a <see cref="RecordedKind.Line"/>'s text stands for: the marker numbered n in the text is hole n (<see cref="EmitHole"/>); default when none.</param>
/// <param name="Node">The converted statement of a <see cref="RecordedKind.Statement"/>.</param>
/// <param name="Member">The converted member of a <see cref="RecordedKind.Member"/>.</param>
/// <param name="Family">The construct family of the statement a <see cref="RecordedKind.BeginStatement"/> begins.</param>
public readonly record struct RecordedOperation(RecordedKind Kind, string? Text = null, StatementSpan? Span = null, ImmutableArray<EmitNode> Holes = default,
    EmitStmt? Node = null, EmitMember? Member = null, EmitFamily Family = EmitFamily.None);
