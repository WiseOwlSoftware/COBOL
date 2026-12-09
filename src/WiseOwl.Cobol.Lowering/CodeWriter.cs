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
/// program through it, and it RECORDS what they write, as <see cref="RecordedOperation"/>s, instead of building text. The recording is the
/// emit module's <see cref="UnconvertedStatements"/>, which the C# printer (<c>WiseOwl.Cobol.Backend.CSharp.CSharpPrinter</c>) replays
/// verbatim into its line-directive writer, so the program's text, its <c>#line</c> directives and its sequence points are the printer's, not
/// the lowering's, and the lowering references no Roslyn package (the directives are read with Roslyn's parser).
/// <para>Two answers the emitters ask DURING emission are given here, from the operations the recorder holds: whether a
/// <see cref="DeferBlock(string)"/>'s header was written (<see cref="DeferredBlock.Opened"/>) and the text a statement emitter writes when it is
/// captured into one expression (<see cref="CaptureText(Action)"/>). Neither needs a line directive: a captured text is spliced into one
/// line, where no directive may stand, and a deferred header is two lines and a brace.</para>
/// </summary>
public sealed class CodeWriter
{
    private List<RecordedOperation> _operations = [];        // inside Record: the nested recording's own list
    private readonly List<(string Name, int Start, string Site, string? SelfType)> _units = [];
    private readonly List<(int Unit, TypeDecl Type)> _declared = [];   // the module's top-level types, each with the unit that prints it
    private readonly SortedSet<string> _textRecords = new(StringComparer.Ordinal);   // the record structs written as text (EmitModule.TextRecords)
    private ModuleDecl? _module;                                      // the module's own declaration (DeclareModule), whose types ToModule fills in

    /// <summary>The record struct <paramref name="name"/> is declared as text, here (<see cref="EmitModule.TextRecords"/>).</summary>
    public void DeclareTextRecord(string name) => _textRecords.Add(name);

    /// <summary>⛔ DECLARE THE MODULE ITSELF (kb/Work PB6939, the program shell): its namespace, imports and assembly attributes, a node of the family that built it; <see cref="ToModule"/>
    /// gives it the declared types. A recording that declares none (a fragment of the lowering a test prints) is a module of no namespace, of the hatch's family.</summary>
    public void DeclareModule(ModuleDecl module)
    {
        if (_module is not null) throw new InvalidOperationException("the module is declared twice");
        _module = module;
    }
    private readonly List<StatementSpan> _mappings = [];       // the statements being emitted, innermost last (mirrors the printer's)
    private StringBuilder? _capture;                           // inside CaptureText: the captured lines, which are never recorded
    private int _capturedIndent;                               // the capture's own indentation

    /// <summary>Begin the next emitted unit (the module header, an interface, a class, a program class, the host entries, the module
    /// trailer): the operations written from here until the next call are that unit's <see cref="UnconvertedStatements"/>. The caller's file and
    /// member are the recording's <see cref="UnconvertedStatements.Site"/>.</summary>
    public void StartUnit(string name, string? selfType = null, [CallerFilePath] string file = "", [CallerMemberName] string member = "")
    {
        if (_capture is not null || _runs.Count > 0) throw new InvalidOperationException($"unit '{name}' started inside a captured text or a nested recording");
        _units.Add((name, _operations.Count, SiteName.Of(file, member), selfType));
    }

    /// <summary>The recorded program as an emit module: one <see cref="EmitUnit"/> per <see cref="StartUnit(string, string, string)"/>, each one
    /// <see cref="UnconvertedStatements"/> of <see cref="EmitFamily.Unconverted"/>. Operations written before the first unit form a unit named
    /// <c>module</c>. <paramref name="moduleName"/> names the module's (empty) declaration: the emitted assembly's simple name; <paramref name="ooTypes"/> are the
    /// object types a node names that the module does not declare (<see cref="EmitModule.OoTypes"/>).</summary>
    public EmitModule ToModule(string moduleName, IEnumerable<string>? ooTypes = null, [CallerFilePath] string file = "", [CallerMemberName] string member = "")
    {
        var units = new List<EmitUnit>(_units.Count + 1);
        int first = _units.Count > 0 ? _units[0].Start : _operations.Count;
        if (first > 0 || _units.Count == 0) units.Add(Unit(-1, "module", 0, first, SiteName.Of(file, member), null));
        for (int i = 0; i < _units.Count; i++)
        {
            int end = i + 1 < _units.Count ? _units[i + 1].Start : _operations.Count;
            units.Add(Unit(i, _units[i].Name, _units[i].Start, end, _units[i].Site, _units[i].SelfType));
        }
        ModuleDecl declaration = _module is { } declared
            ? declared.Name == moduleName ? declared with { Types = [.. _declared.Select(d => d.Type)] }
                : throw new InvalidOperationException($"the module was declared as '{declared.Name}' and recorded as '{moduleName}'")
            : new ModuleDecl(moduleName, [.. _declared.Select(d => d.Type)], []) { Origin = EmitFamily.Unconverted };
        return new EmitModule(units, declaration,
            ooTypes is null ? [] : [.. ooTypes.Distinct(StringComparer.Ordinal)], [.. _textRecords]);
    }

    private EmitUnit Unit(int index, string name, int start, int end, string site, string? selfType)
    {
        var types = _declared.Where(d => d.Unit == index).Select(d => d.Type.Name).ToImmutableArray();
        // a unit that recorded nothing holds no code: its body is the empty block, of the family that declared the module (kb/Work PB6939), which every printer takes
        EmitStmt body = end == start
            ? new Block([]) { Origin = _module?.Origin ?? EmitFamily.Unconverted }
            : new UnconvertedStatements([.. _operations.GetRange(start, end - start)], site) { Origin = EmitFamily.Unconverted };
        return new(name, body, selfType, types.IsEmpty ? default : types);
    }

    /// <summary>⛔ DECLARE A TOP-LEVEL TYPE OF THE MODULE (kb/Work PB6902, the program shell): <paramref name="type"/> joins <see cref="ModuleDecl.Types"/> and is printed by the
    /// current unit after its recording (<see cref="EmitUnit.Types"/>), so it stands where the text around it always stood.</summary>
    public void Declare(TypeDecl type)
    {
        if (_units.Count == 0 || _capture is not null || _runs.Count > 0)
            throw new InvalidOperationException($"the type '{type.Name}' is declared outside a unit, or inside a captured text or a nested recording");
        _declared.Add((_units.Count - 1, type));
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

        /// <summary>⛔ End the run: the members written since it opened, in the order they were written (kb/Work PB6939). Each member node written into it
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
    }

    /// <summary>An open run of statements written as text inside a node body (<see cref="OpenStatements"/>).</summary>
    public sealed class StatementRun : RecordedRun
    {
        internal StatementRun(CodeWriter writer, string site) : base(writer, site) { }

        /// <summary>End the run: the statements written since it opened, as the hatch that stands where they were written.</summary>
        public UnconvertedStatements Close() => new(Take(), Site) { Origin = EmitFamily.Unconverted };

        /// <summary>⛔ End the run as NODES when it holds nothing but nodes (kb/Work PB6939, plan r2 P3): a recording that is only converted statements, each inside the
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

    /// <summary>Increase the indentation level by one (4 spaces).</summary>
    public void Indent()
    {
        if (_capture is not null) _capturedIndent++;
        else
        {
            _operations.Add(new RecordedOperation(RecordedKind.Indent));
        }
    }

    /// <summary>Decrease the indentation level by one.</summary>
    public void Outdent()
    {
        if (_capture is not null) _capturedIndent = Math.Max(0, _capturedIndent - 1);
        else
        {
            _operations.Add(new RecordedOperation(RecordedKind.Outdent));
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
            _operations.Add(new RecordedOperation(RecordedKind.Line, resolved, Holes: holes));
        }
        else _operations.Add(new RecordedOperation(RecordedKind.Line, text));
    }

    /// <summary>⛔ WRITE A CONVERTED MEMBER (kb/Work PB6939): inside a run of members (<see cref="OpenMembers"/>) the node becomes one of the type's members where it was
    /// written (<see cref="MemberRun.Close"/>); in a unit's text (a type an unconverted emitter still declares as text) the C# printer prints it where the recording stands. A
    /// member cannot stand inside a captured text or a run of statements.</summary>
    public void Member(EmitMember member)
    {
        if (_capture is not null || _runs.Count > 0 && _runs.Peek().Run is not MemberRun)
            throw new InvalidOperationException($"a member node ({member.GetType().Name}) is written inside a captured text or a run of statements");
        _operations.Add(new RecordedOperation(RecordedKind.Member, Member: member));
    }

    /// <summary>⛔ WRITE A CONVERTED STATEMENT (kb/Work PB6863): the node is recorded as it is, and the C# printer prints it where the recording stands, at the indentation the
    /// recording has reached. Inside <see cref="CaptureText(Action)"/> the statement is captured as a hole, which the printer prints as one line, so a statement that is more
    /// than one line (a block) cannot be captured: the printer refuses it where the captured text lands.</summary>
    public void Node(EmitStmt statement)
    {
        if (_capture is not null) { Append(EmitHole.Text(statement)); return; }
        _deferred?.Open();
        _operations.Add(new RecordedOperation(RecordedKind.Statement, Node: statement));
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

    /// <summary>⛔ A BLOCK WHOSE HEADER IS WRITTEN ONLY IF SOMETHING IS WRITTEN INSIDE IT (kb/Work PB6821): like <see cref="Block"/>, but the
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
        _operations.Add(new RecordedOperation(RecordedKind.HideUnmappedLines, documentRoot));

    /// <summary>Map the C# a statement emits to where the statement is written (<paramref name="span"/>; null: a statement with no
    /// position of its own, whose code belongs to the statement enclosing it), until the scope is disposed (the printer's
    /// <c>CodeWriter.BeginStatement</c> does the mapping, DESIGN-listing.md section 6.9). A nested node at the same span (a wrapper's inner
    /// node) is the same statement and maps nothing of its own.</summary>
    public StatementScope MapStatement(StatementSpan? span)
    {
        if (span is null || (_mappings.Count > 0 && _mappings[^1] == span)) return default;
        _mappings.Add(span);
        // Recorded inside a captured text too: the captured lines are the printer's no line, but a statement that ends there resumes the
        // statement enclosing it (CodeWriter.EndStatement), as it always did.
        _operations.Add(new RecordedOperation(RecordedKind.BeginStatement, Span: span));
        return new StatementScope(this);
    }

    private void EndStatement()
    {
        _mappings.RemoveAt(_mappings.Count - 1);
        _operations.Add(new RecordedOperation(RecordedKind.EndStatement));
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
public readonly record struct RecordedOperation(RecordedKind Kind, string? Text = null, StatementSpan? Span = null, ImmutableArray<EmitNode> Holes = default,
    EmitStmt? Node = null, EmitMember? Member = null);
