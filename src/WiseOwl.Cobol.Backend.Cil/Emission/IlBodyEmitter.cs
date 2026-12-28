// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>
/// One method body of the emit tree, printed as IL. The tree states structured control,
/// typed values, places and exact members; this class and the expressions' emitter it calls (<see cref="IlExprEmitter"/>) lower them privately to the seam's instructions
/// (<see cref="IlBodyBuilder"/>, which chooses every short form, sizes the branches and types the stack). It makes no code-generation decision of its own: every one is the tree's, so the IL and the C# printers cannot disagree about
/// one. The rules it carries are the CLI's and C#'s for the same tree:
/// <list type="bullet">
/// <item><b>Unreachable statements are not printed</b>: after a statement that cannot complete (a <see cref="Return"/>, <see cref="Throw"/>, <see cref="Goto"/>, or a
/// compound statement none of whose paths completes) nothing is printed until the next <see cref="Label"/>, as C# drops unreachable code (CS0162) and emits no IL or
/// sequence point for it.</item>
/// <item><b>Sequence points come from <see cref="StatementScope"/></b>: a scope's first instruction is the statement's point;
/// code after a nested scope inside an enclosing one resumes the enclosing statement's point; code outside every scope that follows code inside one (the dispatcher's
/// fall-through and its tests) starts at a hidden point, so a debugger never attributes scaffolding to the statement before it.</item>
/// <item>A <see cref="Goto"/> or <see cref="Return"/> that leaves a <see cref="Try"/> is a <c>leave</c> (ECMA-335 III.3.46); a return from inside one stores its value and leaves to
/// the method's one return block, as C# does.</item>
/// </list>
/// </summary>
internal sealed class IlBodyEmitter : IEmitStmtVisitor<bool>
{
    private readonly IlBodyFrame _frame;
    private readonly IlReferences _refs;
    private readonly IlBodyBuilder _il;
    private readonly IlClosureScope _closures;
    private readonly IlExprEmitter _expressions;
    private readonly EmitType _returns;
    private readonly Func<string, IlDocument> _document;
    private readonly Dictionary<int, IlLabel> _labels = [];
    private readonly Dictionary<int, ImmutableArray<Block>> _labelRegions;
    private ImmutableArray<Block> _regions = [];   // the try bodies and handlers the printer is inside, outermost first
    private readonly Stack<Scope> _scopes = new();
    private bool _resume;       // the next statement of the innermost scope follows a nested scope: it resumes the scope's point
    private (StatementSpan Span, bool Resumed)? _point;   // the sequence point the code being printed carries; null when hidden or none yet
    private bool _hidden;       // the next statement outside every scope follows code inside one: it starts at a hidden point
    private IlDocument? _lastDocument;
    private IlLabel? _returnLabel;
    private IlLocal? _returnLocal;

    /// <summary>A COBOL statement being printed: its span, and whether its sequence point is written, that is marked at an instruction no nested statement's point took
    /// (<see cref="Instruction"/> the one it was last marked at). A statement whose code begins with a nested statement's has written none until its own code resumes, and that
    /// point is its first, spanning the statement, as the C# back end writes it.</summary>
    private sealed class Scope(StatementSpan span)
    {
        public StatementSpan Span { get; } = span;
        public bool Written { get; set; }
        public int Instruction { get; set; } = -1;
    }

    private IlBodyEmitter(IlReferences refs, bool isStatic, ImmutableArray<ParameterDecl> parameters, EmitType returns, IlLambdaHost lambdas,
        Func<string, IlDocument> document, Block body, IlEnvironment? environment)
    {
        _frame = new IlBodyFrame(refs, isStatic, parameters);
        (_refs, _il) = (refs, _frame.Il);
        _closures = new IlClosureScope(_frame, lambdas, environment);
        _expressions = new IlExprEmitter(_frame, _closures, lambdas);
        _returns = returns;
        _document = document;
        _labelRegions = LabelRegions.Of(body);
    }

    /// <summary>The IL of <paramref name="body"/>, a method's whose parameters are <paramref name="parameters"/> and which returns <paramref name="returns"/>.
    /// <paramref name="prologue"/> prints first, outside every scope (a constructor's field initializers and base call); <paramref name="signature"/> is the method's.</summary>
    public static IlBody Print(IlReferences refs, IlLambdaHost lambdas, Func<string, IlDocument> document, bool isStatic, ImmutableArray<ParameterDecl> parameters,
        EmitType returns, Block body, IlMethodSignature signature, Action<IlBodyBuilder, IlExprEmitter>? prologue = null, IlEnvironment? environment = null)
    {
        var printer = new IlBodyEmitter(refs, isStatic, parameters, returns, lambdas, document, body, environment);
        LocalFunctionFrames.Frame functions = LocalFunctionFrames.Of(body);
        IlLambdaHost.FrameLayout? layout = functions.Functions.IsEmpty ? null : printer._closures.Lay(functions);
        // a function that reads a closure environment of the body is printed after the body, which makes the environment's class where it opens it
        bool afterBody = !functions.Environments.IsEmpty;
        if (layout is not null && !afterBody) PrintFunctions(refs, lambdas, document, isStatic, layout);
        printer._closures.HoistCapturedParameters();
        prologue?.Invoke(printer._il, printer._expressions);
        IlBody printed = printer.Finish(body, returns, signature);
        if (layout is not null && afterBody) PrintFunctions(refs, lambdas, document, isStatic, layout);
        return printed;
    }

    /// <summary>Print the body of each local function <paramref name="layout"/> lays out into its method.</summary>
    private static void PrintFunctions(IlReferences refs, IlLambdaHost lambdas, Func<string, IlDocument> document, bool isStatic, IlLambdaHost.FrameLayout layout)
    {
        foreach (LocalFunctionDecl function in layout.Frame.Functions)
        {
            IlMethodDef method = layout.Methods[function.Function.Id];
            // a function of a class frame is an instance method of the frame's class, whose instance is argument 0
            var printer = new IlBodyEmitter(refs, isStatic && layout.Environment is null, function.Parameters, function.Function.Return, lambdas, document, function.Body,
                environment: layout.Environment);
            printer._closures.EnterFunction(layout, function);
            method.Body = printer.Finish(function.Body, function.Function.Return, method.Signature);
        }
    }

    /// <summary>Print <paramref name="body"/>, which returns <paramref name="returns"/>, and its return block: the IL of a method or of a local function.</summary>
    private IlBody Finish(Block body, EmitType returns, IlMethodSignature signature)
    {
        // the body's own block is the method's root local scope, which the builder holds open from the start (Roslyn's root scope is the method's block)
        Preamble(body);
        bool completes = Statements(body);
        if (completes)
        {
            if (!EmitTypeText.Is(returns, Primitive.Void))
                throw new IlModelException("a method that returns a value lets control reach the end of its body");
            HiddenIfPending();
            _il.Emit(IlOp.Ret);
        }
        if (_returnLabel is { } label)
        {
            _il.MarkLabel(label);
            if (_returnLocal is { } local) _il.Emit(IlOp.Ldloc, local);
            _il.Emit(IlOp.Ret);
        }
        return _il.Build(signature);
    }

    // ── statements ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Print <paramref name="statement"/>; true when control can reach its end.</summary>
    private bool Statement(EmitStmt statement)
    {
        Preamble(statement);
        return statement.Accept(this);
    }

    /// <summary>The sequence point the code of <paramref name="statement"/> starts under, before it prints.</summary>
    private void Preamble(EmitStmt statement)
    {
        if (statement is StatementScope) return;
        // A label is no code: the point a nested statement left pending waits for the code after it (the C# back end writes a label hidden).
        if (_scopes.Count == 0) HiddenIfPending();
        else if (_resume && statement is not Label) Resume();
    }

    private void HiddenIfPending()
    {
        if (!_hidden) return;
        _hidden = false;
        if (_lastDocument is { } document) _il.MarkHiddenSequencePoint(document);
        _point = null;
    }

    private void Resume()
    {
        _resume = false;
        Mark(_scopes.Peek());
    }

    /// <summary>Mark the point of <paramref name="scope"/> at the next instruction: its first, spanning the statement, unless it has written one, then its verb.</summary>
    private void Mark(Scope scope)
    {
        Point(scope.Span, resumed: scope.Written);
        scope.Written = true;
        scope.Instruction = _il.Count;
    }

    /// <summary>A sequence point of the statement at <paramref name="span"/>: its first spans the statement, a later one (<paramref name="resumed"/>, its code after a
    /// statement nested in it) spans its verb.</summary>
    private void Point(StatementSpan span, bool resumed = false)
    {
        IlDocument document = _document(span.File);
        _lastDocument = document;
        // The span the binder recorded, its end column exclusive as the portable PDB records it.
        (int endLine, int endColumn) = resumed ? span.ResumedPointEnd : span.PointEnd;
        _il.MarkSequencePoint(document, span.Line, span.Column, endLine, endColumn);
        _point = (span, resumed);
    }

    /// <summary>The point a loop's header carries inside a statement (<see cref="InScope"/>): the loop's test (and a <c>for</c> loop's step) is code of the header, which the C#
    /// back end writes on the header's line, so it carries what that line carries however the body's code left the point. The line takes a point
    /// only where one is due: the statement's point when the header is the first code after it was marked (<see cref="Point"/> non-null), and none, a hidden point, when the
    /// statement's own code precedes the header on its earlier lines.</summary>
    private readonly record struct Header(bool InScope, (StatementSpan Span, bool Resumed)? Point);

    /// <summary>The header of a loop that begins at the next instruction (<see cref="Header"/>).</summary>
    private Header HeaderAt() => _scopes.TryPeek(out var scope) ? new Header(true, scope.Instruction == _il.Count ? _point : null) : new Header(false, null);

    /// <summary>Give the code at the next instruction the point of <paramref name="header"/>, its loop's header, unless that code already carries it.</summary>
    private void ResumeHeader(Header header)
    {
        if (!header.InScope) return;
        if (header.Point is { } point)
        {
            if (_point != point) Point(point.Span, point.Resumed);
        }
        else if (_point is not null && _lastDocument is { } document)
        {
            _il.MarkHiddenSequencePoint(document);
            _point = null;
        }
    }

    /// <summary>A block is a local scope: the C# printer writes it in braces, and Roslyn's PDB lists the locals a block declares in a scope over the block's
    /// code, nested in the scope of the block that encloses it; so is this one's (<see cref="IlBodyBuilder.OpenLocalScope"/>). A <see cref="StatementScope"/>'s and a
    /// <see cref="DisplayClassDecl"/>'s statements are no C# block (the printer writes them at the enclosing block's level), so they print through <see cref="Statements"/>
    /// in the enclosing scope, as does a method's body, whose block is the root scope.</summary>
    public bool Visit(Block n)
    {
        _il.OpenLocalScope();
        bool reachable = Statements(n);
        _il.CloseLocalScope();
        return reachable;
    }

    /// <summary>The statements of <paramref name="n"/> in the innermost open local scope; true when control can reach their end.</summary>
    private bool Statements(Block n)
    {
        bool reachable = true;
        foreach (EmitStmt statement in n.Statements)
        {
            // An unreachable statement prints nothing; a label is a jump target, so code from it on is reachable again.
            if (!reachable && statement is not Label) continue;
            reachable = Statement(statement);
        }
        return reachable;
    }

    public bool Visit(LocalDecl n)
    {
        // declared here, with or without a value, so the debugger lists it in the scope of the block that declares it and not of the first block that uses it
        _expressions.Places.Declare(n.Local);
        if (n.Init is { } init) _expressions.Places.Store(new LocalPlace(n.Local), init, keep: false);
        return true;
    }

    public bool Visit(ExprStmt n)
    {
        _expressions.PushDiscarded(n.Expr);
        return true;
    }

    public bool Visit(If n)
    {
        IlLabel otherwise = _il.DefineLabel();
        _expressions.Push(n.Condition);
        _il.Branch(IlOp.Brfalse, otherwise);
        bool thenCompletes = Statement(n.Then);
        if (n.Else is not { } elseBlock)
        {
            _il.MarkLabel(otherwise);
            HiddenAfter(n.Then);
            return true;
        }
        IlLabel end = _il.DefineLabel();
        if (thenCompletes) _il.Branch(IlOp.Br, end);
        _il.MarkLabel(otherwise);
        HiddenAfter(n.Then);
        bool elseCompletes = Statement(elseBlock);
        if (thenCompletes || elseCompletes)
        {
            _il.MarkLabel(end);
            HiddenAfter(elseBlock);
        }
        return thenCompletes || elseCompletes;
    }

    public bool Visit(While n)
    {
        var header = HeaderAt();
        ResumeHeader(header);
        // a variable the condition declares (out var) is the while statement's own, visible over its condition and its body (AddressOf.Declares; ECMA-334 §7.7.1): a scope
        // that encloses the body's block, the variable declared in it before the body, whose code precedes the test's
        _il.OpenLocalScope();
        foreach (Local declared in OutDeclarations(n.Condition)) _expressions.Places.Declare(declared);
        IlLabel test = _il.DefineLabel(), body = _il.DefineLabel();
        _il.Branch(IlOp.Br, test);
        _il.MarkLabel(body);
        Statement(n.Body);
        _il.MarkLabel(test);
        HiddenAfter(n.Body);
        ResumeHeader(header);
        _expressions.Push(n.Condition);
        _il.Branch(IlOp.Brtrue, body);
        _il.CloseLocalScope();
        return !IsTrue(n.Condition);
    }

    /// <summary>The locals <paramref name="condition"/> declares (<see cref="AddressOf.Declares"/>), in the order written, a lambda's own excepted.</summary>
    private static List<Local> OutDeclarations(EmitExpr condition)
    {
        var declared = new List<Local>();
        EmitRewrite.Rewrite(condition, node =>
        {
            switch (node)
            {
                case Lambda:
                    return node;   // its body is a method of its own
                case AddressOf { Declares: true, Place: LocalPlace { Local: var local } }:
                    declared.Add(local);
                    return null;
                default:
                    return null;
            }
        });
        return declared;
    }

    public bool Visit(For n)
    {
        var header = HeaderAt();
        ResumeHeader(header);
        // the loop's variables are visible over the whole for statement, a scope that encloses its body's block, as Roslyn writes the for statement's own scope; a loop
        // whose variables a lambda captures holds them in an environment, whose instance is that scope's local (DisplayLocalName), as Roslyn's display class local is
        _il.OpenLocalScope();
        bool loops;
        if (n.Environment is { } id)
        {
            // the loop's variables are one variable for the whole loop (ECMA-334 §13.9.4), fields of an environment made at the for's entry, as C# makes it
            IlEnvironment environment = _closures.OpenEnvironment(id, n.Init.Select(i => i.Local), !_frame.IsStatic && Closures.CapturesThis(id, n));
            foreach (var init in n.Init)
                if (init.Init is { } value)
                {
                    _closures.PushEnvironment(id);
                    _expressions.Push(value);
                    _il.Emit(IlOp.Stfld, environment.Fields[init.Local.Id]);
                }
            loops = ForLoop(n, header);
            _closures.CloseEnvironment(id);
        }
        else
        {
            foreach (var init in n.Init) Statement(init);
            loops = ForLoop(n, header);
        }
        _il.CloseLocalScope();
        return loops;
    }

    /// <summary>A <c>for</c> loop after its variables are initialized: <paramref name="header"/> is its header (<see cref="HeaderAt"/>).</summary>
    private bool ForLoop(For n, Header header)
    {
        IlLabel test = _il.DefineLabel(), body = _il.DefineLabel();
        _il.Branch(IlOp.Br, test);
        _il.MarkLabel(body);
        bool completes = Statement(n.Body);
        if (completes)
        {
            ResumeHeader(header);
            _expressions.PushDiscarded(n.Step);
        }
        _il.MarkLabel(test);
        HiddenAfter(n.Body);
        ResumeHeader(header);
        _expressions.Push(n.Condition);
        _il.Branch(IlOp.Brtrue, body);
        return !IsTrue(n.Condition);
    }

    public bool Visit(DoWhile n)
    {
        IlLabel body = _il.MarkNewLabel();
        Statement(n.Body);
        HiddenAfter(n.Body);
        // The test follows the body on a line of its own (the C# back end's `while (condition);`): code after a nested statement, which resumes the scope's point.
        if (_scopes.Count > 0 && _resume) Resume();
        _expressions.Push(n.Condition);
        _il.Branch(IlOp.Brtrue, body);
        return !IsTrue(n.Condition);
    }

    public bool Visit(Loop n)
    {
        IlLabel body = _il.MarkNewLabel();
        if (Statement(n.Body)) _il.Branch(IlOp.Br, body);
        return false;
    }

    /// <summary>A jump on an <c>int</c>: the CLI's <c>switch</c> over the dense run of the values from the least (ECMA-335 III.3.66), every gap and value beyond it the default;
    /// values too sparse for that (a run longer than three times their number, and than 8) are found by halving instead (<see cref="Search"/>).</summary>
    public bool Visit(Switch n)
    {
        var sections = n.Sections.Select(_ => _il.DefineLabel()).ToImmutableArray();
        IlLabel fallback = _il.DefineLabel(), end = _il.DefineLabel();
        var targets = new SortedDictionary<int, IlLabel>();
        for (int s = 0; s < n.Sections.Length; s++)
            foreach (int value in n.Sections[s].Values)
                if (!targets.TryAdd(value, sections[s])) throw new IlModelException($"the switch value {value} labels two sections");
        _expressions.Push(n.Value);
        if (targets.Count == 0) _il.Emit(IlOp.Pop);
        else
        {
            int least = targets.Keys.First(), most = targets.Keys.Last();
            long span = (long)most - least + 1;
            if (span <= Math.Max(8, 3L * targets.Count))
            {
                if (least != 0)
                {
                    _il.Emit(IlOp.Ldc_I4, least);
                    _il.Emit(IlOp.Sub);
                }
                _il.Switch([.. Enumerable.Range(0, (int)span).Select(i => targets.TryGetValue(least + i, out IlLabel l) ? l : fallback)]);
            }
            else
            {
                IlLocal value = _il.DeclareLocal(_refs.Type(n.Value.Type));
                _il.Emit(IlOp.Stloc, value);
                var (keys, labels) = (targets.Keys.ToArray(), targets.Values.ToArray());
                void Against(int key)
                {
                    _il.Emit(IlOp.Ldloc, value);
                    _il.Emit(IlOp.Ldc_I4, keys[key]);
                }
                Search(keys.Length, (key, below) => { Against(key); _il.Branch(IlOp.Blt, below); }, key => { Against(key); _il.Branch(IlOp.Beq, labels[key]); });
            }
        }
        return Sections([.. n.Sections.Select(s => s.Body)], sections, n.Default, fallback, end);
    }

    /// <summary>The jump to the one of <paramref name="count"/> ordered constants that a value equals: the constants are halved until few are left, and those are compared one after the
    /// other, so a switch costs the logarithm of its number of cases. Falls through when the value equals none.</summary>
    /// <param name="count">The number of constants.</param>
    /// <param name="below">Emits the jump to the label when the value is less than the constant of the index.</param>
    /// <param name="equal">Emits the jump to its section when the value equals the constant of the index.</param>
    private void Search(int count, Action<int, IlLabel> below, Action<int> equal)
    {
        const int Few = 4;
        IlLabel none = _il.DefineLabel();
        Half(0, count);
        _il.MarkLabel(none);

        void Half(int from, int to)
        {
            if (to - from <= Few)
            {
                for (int i = from; i < to; i++) equal(i);
                if (to - from < count) _il.Branch(IlOp.Br, none);
                return;
            }
            int middle = from + (to - from) / 2;
            IlLabel lower = _il.DefineLabel();
            below(middle, lower);
            Half(middle, to);
            _il.MarkLabel(lower);
            Half(from, middle);
        }
    }

    /// <summary>The sections of a switch, each ending with a jump past the switch when it completes, then the default.</summary>
    private bool Sections(ImmutableArray<Block> bodies, ImmutableArray<IlLabel> labels, Block? fallbackBody, IlLabel fallback, IlLabel end)
    {
        _il.Branch(IlOp.Br, fallback);
        bool completes = false;
        for (int s = 0; s < bodies.Length; s++)
        {
            _il.MarkLabel(labels[s]);
            if (Statement(bodies[s]))
            {
                completes = true;
                _il.Branch(IlOp.Br, end);
            }
        }
        _il.MarkLabel(fallback);
        if (fallbackBody is null) completes = true;
        else if (Statement(fallbackBody)) completes = true;
        if (completes)
        {
            _il.MarkLabel(end);
            foreach (Block body in bodies) HiddenAfter(body);
            if (fallbackBody is not null) HiddenAfter(fallbackBody);
        }
        return completes;
    }

    /// <summary>A jump on a string: the cases in the order written, a constant by ordinal equality (<c>string.op_Equality</c>, as C# compares a string switch) and a guard by its
    /// own value, then the default. The constants between two guards are different strings, so which of them is asked first is not observable and they are found together
    /// (<see cref="Search"/>, in the ordinal order of <c>string.CompareOrdinal</c>).</summary>
    public bool Visit(StringSwitch n)
    {
        IlLocal value = _il.DeclareLocal(_refs.Type(n.Value.Type));
        _expressions.Push(n.Value);
        _il.Emit(IlOp.Stloc, value);
        var labels = n.Sections.Select(_ => _il.DefineLabel()).ToImmutableArray();
        var constants = new List<(Constant Key, IlLabel Target)>();
        for (int s = 0; s < n.Sections.Length; s++)
            foreach (SwitchCase c in n.Sections[s].Cases)
                switch (c)
                {
                    case ConstantCase k:
                        constants.Add((k.Value, labels[s]));
                        break;
                    case GuardCase g:
                        Constants();
                        _expressions.Push(g.Guard);
                        _il.Branch(IlOp.Brtrue, labels[s]);
                        break;
                    default:
                        throw new IlModelException($"the IL emitter emits no {c.GetType().Name} case");
                }
        Constants();
        IlLabel fallback = _il.DefineLabel(), end = _il.DefineLabel();
        return Sections([.. n.Sections.Select(s => s.Body)], labels, n.Default, fallback, end);

        void Constants()
        {
            constants.Sort((x, y) => string.CompareOrdinal((string?)x.Key.Value, (string?)y.Key.Value));
            Search(constants.Count, (key, below) =>
            {
                Against(key);
                _expressions.StringOrder();
                _il.Emit(IlOp.Ldc_I4, 0);
                _il.Branch(IlOp.Blt, below);
            }, key =>
            {
                Against(key);
                _expressions.StringEquality();
                _il.Branch(IlOp.Brtrue, constants[key].Target);
            });
            constants.Clear();
        }

        void Against(int key)
        {
            _il.Emit(IlOp.Ldloc, value);
            _expressions.Push(constants[key].Key);
        }
    }

    public bool Visit(Label n)
    {
        _il.MarkLabel(LabelOf(n.Target));
        if (_scopes.Count == 0 && _lastDocument is not null) _hidden = true;
        return true;
    }

    public bool Visit(Goto n)
    {
        ImmutableArray<Block> target = _labelRegions.TryGetValue(n.Target.Id, out ImmutableArray<Block> r) ? r
            : throw new IlModelException($"a goto to the label {n.Target.Name}, which the method body does not place");
        _il.Branch(Leaves(target) ? IlOp.Leave : IlOp.Br, LabelOf(n.Target));
        return false;
    }

    /// <summary>Whether a jump from the current region to one inside <paramref name="target"/> leaves a protected region: the target's regions must be the current ones or an
    /// outer run of them (a jump into a try body is no C#, CS0159).</summary>
    private bool Leaves(ImmutableArray<Block> target)
    {
        if (target.Length > _regions.Length) throw new IlModelException("a jump into a try block or handler");
        for (int i = 0; i < target.Length; i++)
            if (!ReferenceEquals(target[i], _regions[i])) throw new IlModelException("a jump into a try block or handler");
        return target.Length < _regions.Length;
    }

    public bool Visit(Return n)
    {
        if (n.Value is { } value) _expressions.Push(value);
        if (_regions.IsEmpty)
        {
            _il.Emit(IlOp.Ret);
            return false;
        }
        // From inside a protected region: the value waits in the method's return local while every enclosing finally runs (ECMA-335 III.3.46).
        _returnLabel ??= _il.DefineLabel();
        if (n.Value is not null)
        {
            _returnLocal ??= _il.DeclareLocal(_refs.Type(_returns));
            _il.Emit(IlOp.Stloc, _returnLocal);
        }
        _il.Branch(IlOp.Leave, _returnLabel.Value);
        return false;
    }

    public bool Visit(Throw n)
    {
        _expressions.Push(n.Exception);
        _il.Emit(IlOp.Throw);
        return false;
    }

    public bool Visit(Rethrow n)
    {
        _il.Emit(IlOp.Rethrow);
        return false;
    }

    /// <summary><c>try</c>, its catches in order, then its finally: a try with both is a try-catch inside a try-finally (ECMA-335 II.19: a protected block has catch handlers
    /// or one finally, not both), as C# compiles it.</summary>
    public bool Visit(Try n)
    {
        if (n.Finally is not { } final) return TryCatch(n.Body, n.Catches);
        IlLabel end = _il.DefineLabel();
        IlLabel tryStart = _il.MarkNewLabel();
        bool completes = Region(n.Body, () => n.Catches.IsEmpty ? Statement(n.Body) : TryCatch(n.Body, n.Catches));
        if (completes) _il.Branch(IlOp.Leave, end);
        IlLabel handler = _il.MarkNewLabel();
        if (!Region(final, () => Statement(final))) throw new IlModelException("a finally block that does not complete");
        _il.Emit(IlOp.Endfinally);
        _il.MarkLabel(end);
        _il.AddFinally(tryStart, handler, handler, end);
        return completes;
    }

    private bool TryCatch(Block body, ImmutableArray<CatchClause> catches)
    {
        if (catches.IsEmpty) throw new IlModelException("a try with neither a catch nor a finally");
        IlLabel end = _il.DefineLabel();
        IlLabel tryStart = _il.MarkNewLabel();
        bool completes = Region(body, () => Statement(body));
        if (completes) _il.Branch(IlOp.Leave, end);
        var firsts = new List<IlLabel>(catches.Length);   // each clause's first instruction: its filter, or its handler when it has none
        var handlers = new List<IlLabel>(catches.Length);
        foreach (CatchClause c in catches)
        {
            IlLabel first = _il.MarkNewLabel();
            firsts.Add(first);
            // the catch variable is visible over its clause, its filter included: a scope that encloses the body's block, as Roslyn writes a catch's own scope
            _il.OpenLocalScope();
            if (c.Variable is { } declared) _expressions.Places.Declare(declared);
            if (c.Filter is { } filter)
            {
                Filter(c, filter);
                IlLabel handler = _il.MarkNewLabel();
                handlers.Add(handler);
                _il.Emit(IlOp.Pop);   // the filter took the exception from the stack into the catch variable; the handler is entered with it on the stack again
            }
            else
            {
                handlers.Add(first);
                if (c.Variable is { } variable) _expressions.Places.StoreTop(variable);
                else _il.Emit(IlOp.Pop);
            }
            if (Region(c.Body, () => Statement(c.Body)))
            {
                completes = true;
                _il.Branch(IlOp.Leave, end);
            }
            _il.CloseLocalScope();
        }
        _il.MarkLabel(end);
        for (int i = 0; i < catches.Length; i++)
        {
            IlLabel handlerEnd = i + 1 < firsts.Count ? firsts[i + 1] : end;
            if (catches[i].Filter is null) _il.AddCatch(tryStart, firsts[0], handlers[i], handlerEnd, _refs.Type(catches[i].ExceptionType));
            else _il.AddFilter(tryStart, firsts[0], firsts[i], handlers[i], handlerEnd);
        }
        HiddenAfter(body);
        return completes;
    }

    /// <summary>A catch filter (<c>catch (T v) when (cond)</c>; ECMA-335 II.19, III.3.34): the filter block is entered with the exception object on the stack, tests it is a
    /// <c>T</c> (<c>isinst</c>; an exception of another type is not caught, the block answers 0), stores it into the catch variable, evaluates the condition and
    /// answers its truth as 0 or 1 (<c>cgt.un</c> against 0, as C# compiles it) to <c>endfilter</c>.</summary>
    private void Filter(CatchClause clause, EmitExpr condition)
    {
        // The filter's code is its enclosing statement's, as a statement's first instruction is: C# marks a sequence point at the `when` clause, under the #line in force,
        // which is the statement's resumed one after a statement nested in it (a catch body laid out before this clause), else the statement's own.
        // Unmarked, it would fall in the region of the nested statement laid out before it, and a debugger would stop there.
        if (_scopes.Count == 0) HiddenIfPending();
        else if (_resume) Resume();
        IlLabel isType = _il.DefineLabel(), done = _il.DefineLabel();
        _il.Emit(IlOp.Isinst, _refs.Type(clause.ExceptionType));
        _il.Emit(IlOp.Dup);
        _il.Branch(IlOp.Brtrue, isType);
        _il.Emit(IlOp.Pop);
        _il.Emit(IlOp.Ldc_I4, 0);
        _il.Branch(IlOp.Br, done);
        _il.MarkLabel(isType);
        if (clause.Variable is { } variable) _expressions.Places.StoreTop(variable);
        else _il.Emit(IlOp.Pop);
        _expressions.Push(condition);
        _il.Emit(IlOp.Ldc_I4, 0);
        _il.Emit(IlOp.Cgt_Un);
        _il.MarkLabel(done);
        _il.Emit(IlOp.Endfilter);
    }

    private bool Region(Block region, Func<bool> print)
    {
        ImmutableArray<Block> outer = _regions;
        _regions = _regions.Add(region);
        try
        {
            return print();
        }
        finally
        {
            _regions = outer;
        }
    }

    /// <summary>A COBOL statement: its point at its first instruction; code after a nested statement resumes this one's point. A statement with no
    /// code (CONTINUE, EXIT) has no point, as in the C# back end's PDB: the code after it is not its own, so what the emitter would have marked there without it stands.</summary>
    public bool Visit(StatementScope n)
    {
        int start = _il.Count;
        var before = (Pending: _il.PendingPoint, Hidden: _hidden, Resume: _resume, Point: _point, Document: _lastDocument, Written: _scopes.TryPeek(out var outer) && outer.Written);
        _hidden = false;
        _resume = false;
        // A nested statement's point at the instruction its enclosing statement's took replaces it (the builder keeps one point per instruction): that statement has written none.
        if (_scopes.TryPeek(out var enclosing) && enclosing.Instruction == _il.Count) enclosing.Written = false;
        var scope = new Scope(n.Span) { Written = n.Resumed };
        _scopes.Push(scope);
        Mark(scope);
        bool completes;
        try
        {
            completes = Statements(n.Body);
        }
        finally
        {
            _scopes.Pop();
        }
        if (_il.Count == start)
        {
            _il.RestorePendingPoint(before.Pending);
            (_hidden, _resume, _point, _lastDocument) = (before.Hidden, before.Resume, before.Point, before.Document);
            if (outer is not null) outer.Written = before.Written;
        }
        else if (_scopes.Count > 0) _resume = true;
        else _hidden = true;
        return completes;
    }

    /// <summary>Code at a join after <paramref name="body"/>: when the body held a statement, what follows outside every scope starts at a hidden point.</summary>
    private void HiddenAfter(EmitStmt body)
    {
        if (_scopes.Count == 0 && _lastDocument is not null && ContainsScope(body)) _hidden = true;
    }

    private static bool ContainsScope(EmitStmt statement) => statement switch
    {
        StatementScope => true,
        Block b => b.Statements.Any(ContainsScope),
        If i => ContainsScope(i.Then) || (i.Else is { } e && ContainsScope(e)),
        While w => ContainsScope(w.Body),
        For f => ContainsScope(f.Body),
        DoWhile d => ContainsScope(d.Body),
        Loop l => ContainsScope(l.Body),
        Switch s => s.Sections.Any(x => ContainsScope(x.Body)) || (s.Default is { } d && ContainsScope(d)),
        StringSwitch s => s.Sections.Any(x => ContainsScope(x.Body)) || (s.Default is { } d && ContainsScope(d)),
        Try t => ContainsScope(t.Body) || t.Catches.Any(c => ContainsScope(c.Body)) || (t.Finally is { } f && ContainsScope(f)),
        _ => false,
    };

    /// <summary>A closure environment (<see cref="DisplayClassDecl"/>), as C# lowers one: its class is made where the statement stands (<see cref="IlLambdaHost.DefineEnvironment"/>),
    /// its instance held in a local, and filled with the environment it was made in, <c>this</c> when its lambdas capture it, and each captured parameter's value, before
    /// its scope runs. A captured variable is a field of the instance (<see cref="CapturedPlace"/>).</summary>
    public bool Visit(DisplayClassDecl n)
    {
        IlEnvironment environment = _closures.OpenEnvironment(n.Id, [.. n.Fields, .. n.Parameters.Select(p => p.Variable)], n.CapturesThis);
        foreach (CapturedParameter parameter in n.Parameters)
        {
            _closures.PushEnvironment(n.Id);
            _il.EmitArgument(IlOp.Ldarg, _frame.ArgumentAt(parameter.Index));
            _il.Emit(IlOp.Stfld, environment.Fields[parameter.Variable.Id]);
        }
        Preamble(n.Scope);
        bool completes = Statements(n.Scope);
        _closures.CloseEnvironment(n.Id);
        return completes;
    }

    /// <summary>A local function is a method of the type, printed with the body that declares it (<see cref="Print"/>, <see cref="IlLambdaHost.Lay"/>): where it
    /// is declared, nothing runs.</summary>
    public bool Visit(LocalFunctionDecl n) => true;

    private IlLabel LabelOf(LabelRef label)
    {
        if (!_labels.TryGetValue(label.Id, out IlLabel made)) _labels.Add(label.Id, made = _il.DefineLabel());
        return made;
    }

    private static bool IsTrue(EmitExpr condition) => condition is Constant { Value: true };

    /// <summary>Where each label of a body stands: the try bodies and handlers that enclose it, outermost first, so a jump knows whether it leaves one.</summary>
    private static class LabelRegions
    {
        public static Dictionary<int, ImmutableArray<Block>> Of(Block body)
        {
            var found = new Dictionary<int, ImmutableArray<Block>>();
            Walk(body, [], found);
            return found;
        }

        private static void Walk(EmitStmt statement, ImmutableArray<Block> regions, Dictionary<int, ImmutableArray<Block>> found)
        {
            switch (statement)
            {
                case Label l: found[l.Target.Id] = regions; break;
                case Block b: foreach (EmitStmt s in b.Statements) Walk(s, regions, found); break;
                case If i: Walk(i.Then, regions, found); if (i.Else is { } e) Walk(e, regions, found); break;
                case While w: Walk(w.Body, regions, found); break;
                case For f: Walk(f.Body, regions, found); break;
                case DoWhile d: Walk(d.Body, regions, found); break;
                case Loop lp: Walk(lp.Body, regions, found); break;
                case Switch s: foreach (SwitchSection x in s.Sections) Walk(x.Body, regions, found); if (s.Default is { } sd) Walk(sd, regions, found); break;
                case StringSwitch s: foreach (StringSwitchSection x in s.Sections) Walk(x.Body, regions, found); if (s.Default is { } ssd) Walk(ssd, regions, found); break;
                case StatementScope sc: Walk(sc.Body, regions, found); break;
                // a closure environment's scope is the statements it stands for, in the same protected regions (Visit(DisplayClassDecl) prints them in place)
                case DisplayClassDecl dc: Walk(dc.Scope, regions, found); break;
                case Try t:
                    // a try with a finally and catches is a try-catch inside the try-finally (Visit(Try)): the inner region is the same body
                    ImmutableArray<Block> inner = t.Finally is not null && !t.Catches.IsEmpty ? regions.Add(t.Body).Add(t.Body) : regions.Add(t.Body);
                    Walk(t.Body, inner, found);
                    ImmutableArray<Block> handlerOuter = t.Finally is not null ? regions.Add(t.Body) : regions;
                    foreach (CatchClause c in t.Catches) Walk(c.Body, handlerOuter.Add(c.Body), found);
                    if (t.Finally is { } fin) Walk(fin, regions.Add(fin), found);
                    break;
            }
        }
    }
}
