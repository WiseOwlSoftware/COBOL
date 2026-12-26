// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>
/// ⛔ ONE METHOD BODY OF THE EMIT TREE, PRINTED AS IL (the plan's sections 2.1 to 2.3; DESIGN-emit-tree.md section 2). The tree states structured control,
/// typed values, places and exact members; this class lowers them privately to the seam's instructions (<see cref="IlBodyBuilder"/>, which chooses every short form,
/// sizes the branches and types the stack). It makes no code-generation decision of its own: every one is the tree's, so the IL and the C# printers cannot disagree about
/// one. The rules it carries are the CLI's and C#'s for the same tree:
/// <list type="bullet">
/// <item><b>Unreachable statements are not printed</b>: after a statement that cannot complete (a <see cref="Return"/>, <see cref="Throw"/>, <see cref="Goto"/>, or a
/// compound statement none of whose paths completes) nothing is printed until the next <see cref="Label"/>, as C# drops unreachable code (CS0162) and emits no IL or
/// sequence point for it.</item>
/// <item><b>An identity conversion of a float or a double narrows</b>: C# compiles <c>(double)x</c> of a <c>double</c> to <c>conv.r8</c> (and <c>(float)</c> to
/// <c>conv.r4</c>), which drops the extra precision the CLI lets an intermediate hold (ECMA-335 I.12.1.3); every other identity is no instruction.</item>
/// <item><b>Sequence points come from <see cref="StatementScope"/></b> (the plan's section 2.2): a scope's first instruction is the statement's point;
/// code after a nested scope inside an enclosing one resumes the enclosing statement's point; code outside every scope that follows code inside one (the dispatcher's
/// fall-through and its tests) starts at a hidden point, so a debugger never attributes scaffolding to the statement before it.</item>
/// <item>A <see cref="Goto"/> or <see cref="Return"/> that leaves a <see cref="Try"/> is a <c>leave</c> (ECMA-335 III.3.46); a return from inside one stores its value and leaves to
/// the method's one return block, as C# does.</item>
/// </list>
/// </summary>
internal sealed class IlBodyEmitter : IEmitStmtVisitor<bool>, IEmitExprVisitor<Unit>
{
    private readonly IlBodyFrame _frame;
    private readonly IlReferences _refs;
    private readonly IlBodyBuilder _il;
    private readonly IlClosureScope _closures;
    private readonly IlPlaceEmitter _places;
    private readonly EmitType _returns;
    private readonly IlLambdaHost _lambdas;
    private readonly Func<string, IlDocument> _document;
    private readonly Dictionary<int, IlLabel> _labels = [];
    private readonly Dictionary<int, ImmutableArray<Block>> _labelRegions;
    private ImmutableArray<Block> _regions = [];   // the try bodies and handlers the printer is inside, outermost first
    private readonly Stack<Scope> _scopes = new();

    /// <summary>A COBOL statement being printed: its span, and whether its sequence point is written, that is marked at an instruction no nested statement's point took
    /// (<see cref="Instruction"/> the one it was last marked at). A statement whose code begins with a nested statement's has written none until its own code resumes, and that
    /// point is its first, spanning the statement, as the C# back end writes it (DESIGN-listing section 6.9).</summary>
    private sealed class Scope(StatementSpan span)
    {
        public StatementSpan Span { get; } = span;
        public bool Written { get; set; }
        public int Instruction { get; set; } = -1;
    }
    private bool _resume;       // the next statement of the innermost scope follows a nested scope: it resumes the scope's point
    private (StatementSpan Span, bool Resumed)? _point;   // the sequence point the code being printed carries; null when hidden or none yet
    private bool _hidden;       // the next statement outside every scope follows code inside one: it starts at a hidden point
    private IlLabel? _returnLabel;
    private IlLocal? _returnLocal;

    private IlBodyEmitter(IlReferences refs, bool isStatic, ImmutableArray<ParameterDecl> parameters, EmitType returns, IlLambdaHost lambdas,
        Func<string, IlDocument> document, Block body, IlEnvironment? environment)
    {
        _frame = new IlBodyFrame(refs, isStatic, parameters);
        (_refs, _il) = (refs, _frame.Il);
        _closures = new IlClosureScope(_frame, lambdas, environment);
        _places = new IlPlaceEmitter(_frame, _closures, this);
        _returns = returns;
        _lambdas = lambdas;
        _document = document;
        _labelRegions = LabelRegions.Of(body);
    }

    /// <summary>The IL of <paramref name="body"/>, a method's whose parameters are <paramref name="parameters"/> and which returns <paramref name="returns"/>.
    /// <paramref name="prologue"/> prints first, outside every scope (a constructor's field initializers and base call); <paramref name="signature"/> is the method's.</summary>
    public static IlBody Print(IlReferences refs, IlLambdaHost lambdas, Func<string, IlDocument> document, bool isStatic, ImmutableArray<ParameterDecl> parameters,
        EmitType returns, Block body, IlMethodSignature signature, Action<IlBodyEmitter>? prologue = null, IlEnvironment? environment = null)
    {
        var printer = new IlBodyEmitter(refs, isStatic, parameters, returns, lambdas, document, body, environment);
        LocalFunctionFrames.Frame functions = LocalFunctionFrames.Of(body);
        IlLambdaHost.FrameLayout? layout = functions.Functions.IsEmpty ? null : printer._closures.Lay(functions);
        // a function that reads a closure environment of the body is printed after the body, which makes the environment's class where it opens it
        bool afterBody = !functions.Environments.IsEmpty;
        if (layout is not null && !afterBody) PrintFunctions(refs, lambdas, document, isStatic, layout);
        printer._closures.HoistCapturedParameters();
        prologue?.Invoke(printer);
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
        IlBodyEmitter printer = this;
        // the body's own block is the method's root local scope, which the builder holds open from the start (Roslyn's root scope is the method's block)
        printer.Preamble(body);
        bool completes = printer.Statements(body);
        if (completes)
        {
            if (!EmitTypeText.Is(returns, Primitive.Void))
                throw new IlModelException("a method that returns a value lets control reach the end of its body");
            printer.HiddenIfPending();
            printer._il.Emit(IlOp.Ret);
        }
        if (printer._returnLabel is { } label)
        {
            printer._il.MarkLabel(label);
            if (printer._returnLocal is { } local) printer._il.Emit(IlOp.Ldloc, local);
            printer._il.Emit(IlOp.Ret);
        }
        return printer._il.Build(signature);
    }

    /// <summary>The builder, for a prologue.</summary>
    internal IlBodyBuilder Builder => _il;

    /// <summary>Push <paramref name="value"/>, for a prologue (a field initializer).</summary>
    internal void Push(EmitExpr value) => Emit(value);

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

    private IlDocument? _lastDocument;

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
    /// statement nested in it) spans its verb (DESIGN-listing section 6.9).</summary>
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
    /// back end writes on the header's line, so it carries what that line carries however the body's code left the point (DESIGN-listing section 6.9). The line takes a point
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

    /// <summary>⛔ A BLOCK IS A LOCAL SCOPE (kb/Work PB7250): the C# printer writes it in braces, and Roslyn's PDB lists the locals a block declares in a scope over the block's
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
        if (_closures.Holds(n.Local))
        {
            if (n.Init is { } held) _places.Store(new LocalPlace(n.Local), held, keep: false);
            return true;
        }
        // declared here, with or without a value, so the debugger lists it in the scope of the block that declares it and not of the first block that uses it
        IlLocal local = _frame.DeclareLocal(n.Local);
        if (n.Init is { } init)
        {
            Emit(init);
            _il.Emit(IlOp.Stloc, local);
        }
        return true;
    }

    public bool Visit(ExprStmt n)
    {
        EmitDiscarded(n.Expr);
        return true;
    }

    public bool Visit(If n)
    {
        IlLabel otherwise = _il.DefineLabel();
        Emit(n.Condition);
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
        foreach (Local declared in OutDeclarations(n.Condition)) _places.Declare(declared);
        IlLabel test = _il.DefineLabel(), body = _il.DefineLabel();
        _il.Branch(IlOp.Br, test);
        _il.MarkLabel(body);
        Statement(n.Body);
        _il.MarkLabel(test);
        HiddenAfter(n.Body);
        ResumeHeader(header);
        Emit(n.Condition);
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
                    Emit(value);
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
            EmitDiscarded(n.Step);
        }
        _il.MarkLabel(test);
        HiddenAfter(n.Body);
        ResumeHeader(header);
        Emit(n.Condition);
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
        Emit(n.Condition);
        _il.Branch(IlOp.Brtrue, body);
        return !IsTrue(n.Condition);
    }

    public bool Visit(Loop n)
    {
        IlLabel body = _il.MarkNewLabel();
        if (Statement(n.Body)) _il.Branch(IlOp.Br, body);
        return false;
    }

    /// <summary>A jump on an <c>int</c>: the CLI's <c>switch</c> over the dense run of the values from the least (ECMA-335 III.3.66), every gap and value beyond it the default.</summary>
    public bool Visit(Switch n)
    {
        var sections = n.Sections.Select(_ => _il.DefineLabel()).ToImmutableArray();
        IlLabel fallback = _il.DefineLabel(), end = _il.DefineLabel();
        var targets = new SortedDictionary<int, IlLabel>();
        for (int s = 0; s < n.Sections.Length; s++)
            foreach (int value in n.Sections[s].Values)
                if (!targets.TryAdd(value, sections[s])) throw new IlModelException($"the switch value {value} labels two sections");
        Emit(n.Value);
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
                foreach ((int v, IlLabel target) in targets)
                {
                    _il.Emit(IlOp.Ldloc, value);
                    _il.Emit(IlOp.Ldc_I4, v);
                    _il.Branch(IlOp.Beq, target);
                }
            }
        }
        return Sections([.. n.Sections.Select(s => s.Body)], sections, n.Default, fallback, end);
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

    /// <summary>A jump on a string: each case in the order written, a constant by ordinal equality (<c>string.op_Equality</c>, as C# compares a string switch) and a guard by its
    /// own value, then the default.</summary>
    public bool Visit(StringSwitch n)
    {
        IlLocal value = _il.DeclareLocal(_refs.Type(n.Value.Type));
        Emit(n.Value);
        _il.Emit(IlOp.Stloc, value);
        var labels = n.Sections.Select(_ => _il.DefineLabel()).ToImmutableArray();
        IlMethod equality = _refs.Method(new MethodRef(new PrimitiveType(Primitive.String), "op_Equality",
            [new PrimitiveType(Primitive.String), new PrimitiveType(Primitive.String)], new PrimitiveType(Primitive.Boolean), true, 0));
        for (int s = 0; s < n.Sections.Length; s++)
            foreach (SwitchCase c in n.Sections[s].Cases)
            {
                switch (c)
                {
                    case ConstantCase k:
                        _il.Emit(IlOp.Ldloc, value);
                        Emit(k.Value);
                        _il.Emit(IlOp.Call, equality);
                        break;
                    case GuardCase g:
                        Emit(g.Guard);
                        break;
                    default:
                        throw new IlModelException($"the IL emitter emits no {c.GetType().Name} case");
                }
                _il.Branch(IlOp.Brtrue, labels[s]);
            }
        IlLabel fallback = _il.DefineLabel(), end = _il.DefineLabel();
        return Sections([.. n.Sections.Select(s => s.Body)], labels, n.Default, fallback, end);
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
        if (n.Value is { } value) Emit(value);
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
        Emit(n.Exception);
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
            if (c.Variable is { } declared) _places.Declare(declared);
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
                if (c.Variable is { } variable) _places.StoreTop(variable);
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

    /// <summary>⛔ A CATCH FILTER (<c>catch (T v) when (cond)</c>; ECMA-335 II.19, III.3.34): the filter block is entered with the exception object on the stack, tests it is a
    /// <c>T</c> (<c>isinst</c>; an exception of another type is not caught, the block answers 0), stores it into the catch variable, evaluates the condition and
    /// answers its truth as 0 or 1 (<c>cgt.un</c> against 0, as C# compiles it) to <c>endfilter</c>.</summary>
    private void Filter(CatchClause clause, EmitExpr condition)
    {
        // The filter's code is its enclosing statement's, as a statement's first instruction is: C# marks a sequence point at the `when` clause, under the #line in force,
        // which is the statement's resumed one after a statement nested in it (a catch body laid out before this clause), else the statement's own (DESIGN-listing
        // section 6.9). Unmarked, it would fall in the region of the nested statement laid out before it, and a debugger would stop there.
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
        if (clause.Variable is { } variable) _places.StoreTop(variable);
        else _il.Emit(IlOp.Pop);
        Emit(condition);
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

    /// <summary>A COBOL statement: its point at its first instruction; code after a nested statement resumes this one's point (the plan's section 2.2). A statement with no
    /// code (CONTINUE, EXIT) has no point, as in the C# back end's PDB: the code after it is not its own, so what the emitter would have marked there without it stands.</summary>
    public bool Visit(StatementScope n)
    {
        int start = _il.Count;
        var before = (Pending: _il.PendingPoint, Hidden: _hidden, Resume: _resume, Point: _point, Document: _lastDocument, Written: _scopes.TryPeek(out var outer) && outer.Written);
        _hidden = false;
        _resume = false;
        // A nested statement's point at the instruction its enclosing statement's took replaces it (the builder keeps one point per instruction): that statement has written none.
        if (_scopes.TryPeek(out var enclosing) && enclosing.Instruction == _il.Count) enclosing.Written = false;
        var scope = new Scope(n.Span);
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

    /// <summary>⛔ A closure environment (<see cref="DisplayClassDecl"/>), as C# lowers one: its class is made where the statement stands (<see cref="IlLambdaHost.DefineEnvironment"/>),
    /// its instance held in a local, and filled with the environment it was made in, <c>this</c> when its lambdas capture it, and each captured parameter's value (rule B21), before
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

    /// <summary>A local function (kb/Work PB6907) is a method of the type, printed with the body that declares it (<see cref="Print"/>, <see cref="IlLambdaHost.Lay"/>): where it
    /// is declared, nothing runs.</summary>
    public bool Visit(LocalFunctionDecl n) => true;

    // ── expressions ──────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Push the value of <paramref name="expression"/> (nothing for a void call).</summary>
    private void Emit(EmitExpr expression) => expression.Accept(this);

    /// <summary>Evaluate <paramref name="expression"/> for its effect: a store stores without keeping its value, and any other value is popped.</summary>
    private void EmitDiscarded(EmitExpr expression)
    {
        if (expression is Store store)
        {
            _places.Store(store.Place, store.Value, keep: false);
            return;
        }
        if (expression is PostIncrement increment)
        {
            _places.Increment(increment, keep: false);
            return;
        }
        Emit(expression);
        if (!EmitTypeText.Is(expression.Type, Primitive.Void)) _il.Emit(IlOp.Pop);
    }

    public Unit Visit(Constant n)
    {
        EmitConstant(n.ConstantType, n.Value);
        return default;
    }

    private void EmitConstant(EmitType type, object? value)
    {
        switch (value)
        {
            case null when !_refs.Type(type).IsValueType:
                _il.Emit(IlOp.Ldnull);
                return;
            // null of a nullable value type is its default (C#: the HasValue-false Nullable<T>, which Roslyn builds in a temporary: ldloca, initobj, ldloc)
            case null when type is GenericInstance { Definition: RuntimeType { Type: { Namespace: "System", Name: "Nullable`1" } } }:
                Visit(new DefaultValue(type));
                return;
            case null:
                throw new IlModelException($"a null constant of the value type {EmitTypeText.Format(type)}");
            case string s:
                _il.Emit(IlOp.Ldstr, s);
                return;
            case bool b:
                _il.Emit(IlOp.Ldc_I4, b ? 1 : 0);
                return;
            case char c:
                _il.Emit(IlOp.Ldc_I4, c);
                return;
            case sbyte or byte or short or ushort or int:
                _il.Emit(IlOp.Ldc_I4, Convert.ToInt32(value, System.Globalization.CultureInfo.InvariantCulture));
                return;
            case uint u:
                _il.Emit(IlOp.Ldc_I4, unchecked((int)u));
                return;
            case long l:
                _il.Emit(IlOp.Ldc_I8, l);
                return;
            case ulong ul:
                _il.Emit(IlOp.Ldc_I8, unchecked((long)ul));
                return;
            case float f:
                _il.Emit(IlOp.Ldc_R4, f);
                return;
            case double d:
                _il.Emit(IlOp.Ldc_R8, d);
                return;
            default:
                throw new IlModelException($"the IL emitter pushes no constant of {value.GetType().Name} ({EmitTypeText.Format(type)})");
        }
    }

    public Unit Visit(DefaultValue n)
    {
        IlType type = _refs.Type(n.ValueType);
        if (!type.IsValueType) _il.Emit(IlOp.Ldnull);
        else if (n.ValueType is PrimitiveType { Kind: var kind } && Zero(kind)) { }
        else
        {
            IlLocal temp = _il.DeclareLocal(type);
            _il.Emit(IlOp.Ldloca, temp);
            _il.Emit(IlOp.Initobj, type);
            _il.Emit(IlOp.Ldloc, temp);
        }
        return default;

        bool Zero(Primitive p)
        {
            switch (p)
            {
                case Primitive.Boolean or Primitive.Char or Primitive.SByte or Primitive.Byte or Primitive.Int16 or Primitive.UInt16 or Primitive.Int32 or Primitive.UInt32:
                    _il.Emit(IlOp.Ldc_I4, 0);
                    return true;
                case Primitive.Int64 or Primitive.UInt64:
                    _il.Emit(IlOp.Ldc_I8, 0L);
                    return true;
                case Primitive.Single:
                    _il.Emit(IlOp.Ldc_R4, 0f);
                    return true;
                case Primitive.Double:
                    _il.Emit(IlOp.Ldc_R8, 0d);
                    return true;
                default:
                    return false;
            }
        }
    }

    public Unit Visit(Load n)
    {
        _places.Load(n.Place);
        return default;
    }

    public Unit Visit(AddressOf n)
    {
        if (n is { Declares: true, Place: LocalPlace { Local: var declared } }) _places.Declare(declared);
        _places.AddressOf(n.Place);
        return default;
    }

    public Unit Visit(Store n)
    {
        _places.Store(n.Place, n.Value, keep: true);
        return default;
    }

    public Unit Visit(Call n)
    {
        MethodRef definition = n.Target.Definition;
        bool viaCall = definition.IsStatic;
        if (n.IsBaseCall)
        {
            // a base call (rule B17): `this`, then `call` of the implementation the direct base class has (IlReferences.BaseMethod), never a virtual dispatch (ECMA-335 III.3.19)
            if (definition.IsStatic || n.Receiver is not Load { Place: ThisPlace { SelfType: ModuleType enclosing } } self)
                throw new IlModelException($"the base call of {definition.Name} has no receiver this (rule B17)");
            Emit(self);
            Arguments(definition, n.Args);
            _il.Emit(IlOp.Call, _refs.BaseMethod(enclosing, n.Target));
            return default;
        }
        if (n.Receiver is { } receiver)
        {
            if (definition.IsStatic) throw new IlModelException($"a receiver for the static method {definition.Name}");
            if (receiver.Type is ByRefType { Element: var referenced } && !_frame.IsValueType(referenced))
            {
                // a by-ref to a reference is read through (ldind.ref) to the object the method runs on, as C# calls through a ref or in variable of a class type
                Emit(receiver);
                _il.Emit(IlOp.Ldind_Ref);
            }
            else if (_frame.IsValueType(receiver.Type) || receiver.Type is ByRefType)
            {
                _places.AddressOfValue(receiver);
                viaCall = true;
            }
            else
            {
                Emit(receiver);
                // C# calls a method of its own class through `this` directly unless the method is a virtual slot an override may replace (rule D23); any other instance
                // call is callvirt, which also tests the receiver for null.
                viaCall = receiver is Load { Place: ThisPlace } && definition.DeclaringType is ModuleType && !_refs.IsOverridable(n.Target);
            }
        }
        else if (!definition.IsStatic) throw new IlModelException($"no receiver for the instance method {definition.Name}");
        Arguments(definition, n.Args);
        _il.Emit(viaCall ? IlOp.Call : IlOp.Callvirt, _refs.Method(n.Target));
        return default;
    }

    /// <summary>The arguments, positionally against the signature. A <c>params</c> argument given as its elements (<see cref="ArrayInit"/>) is the array; one of a
    /// <c>ReadOnlySpan&lt;T&gt;</c> parameter is converted to the span by its implicit operator (C# 13's params collections lower the same way when no inline array is used).</summary>
    private void Arguments(MethodRef method, ImmutableArray<EmitExpr> args) => Arguments(method.Name, method.ParameterTypes, method.Defaults, method.IsParams, args);

    /// <summary>The arguments of a construction by <paramref name="ctor"/> (<see cref="New"/>, an <see cref="ObjectInit"/>'s, a constructor's base call), by the one rule a method's
    /// take: an argument left out (<see cref="OmittedArgument"/>) is its parameter's declared default (rule B20), wherever the construction stands.</summary>
    private void ConstructorArguments(CtorRef ctor, ImmutableArray<EmitExpr> args) =>
        Arguments("the constructor of " + EmitTypeText.Format(ctor.DeclaringType), ctor.ParameterTypes, ctor.Defaults, ctor.IsParams, args);

    private void Arguments(string callee, ImmutableArray<EmitType> parameterTypes, ImmutableArray<ParameterDefault> defaults, bool isParams, ImmutableArray<EmitExpr> args)
    {
        if (args.Length != parameterTypes.Length)
            throw new IlModelException($"{callee} takes {parameterTypes.Length} argument(s) and the call passes {args.Length}");
        for (int i = 0; i < args.Length; i++)
        {
            if (args[i] is OmittedArgument omitted) { EmitDefault(omitted, defaults, i, callee); continue; }
            Emit(args[i]);
            if (isParams && i == args.Length - 1 && args[i] is ArrayInit elements
                && parameterTypes[i] is GenericInstance { Definition: RuntimeType { Type.Name: "ReadOnlySpan`1" } span })
                _il.Emit(IlOp.Call, _refs.Method(new MethodRef(span, "op_Implicit", [new ArrayType(new GenericParameter(0, GenericOwner.Type))],
                    new GenericInstance(span, [new GenericParameter(0, GenericOwner.Type)]), true, 0).On(elements.Element)));
        }
    }

    /// <summary>The runtime type object of a type (rule B18): <c>ldtoken T</c>, then <c>System.Type.GetTypeFromHandle</c> (ECMA-335 III.4.17), as C# lowers <c>typeof</c>.</summary>
    public Unit Visit(TypeOf n)
    {
        _il.Emit(IlOp.Ldtoken, _refs.Type(n.Operand));
        _il.Emit(IlOp.Call, _refs.Imports.Method(RuntimeMembers.Type.GetTypeFromHandle));
        return default;
    }

    /// <summary>A constructor's base call (<see cref="ConstructorDecl.Base"/>, rule D23), in its prologue: <c>this</c>, the arguments positionally against the base's
    /// constructor, then <c>call</c> of it (ECMA-335 II.10.5.1).</summary>
    internal void BaseConstructor(BaseConstructorCall call)
    {
        _il.EmitArgument(IlOp.Ldarg, 0);
        ConstructorArguments(call.Ctor, call.Args);
        _il.Emit(IlOp.Call, _refs.Constructor(call.Ctor));
    }

    public Unit Visit(New n)
    {
        IlType type = _refs.Type(n.Ctor.DeclaringType);
        if (type.IsValueType && n.Args.IsEmpty && _refs.DeclarationOf(n.Ctor.DeclaringType) is not { Constructors.IsEmpty: false })
        {
            // `new S()` of a runtime struct, or of a record struct the module declares with no constructor, is its default value: such a struct declares no parameterless
            // constructor in metadata (ECMA-335 II.10.5.1).
            IlLocal temp = _il.DeclareLocal(type);
            _il.Emit(IlOp.Ldloca, temp);
            _il.Emit(IlOp.Initobj, type);
            _il.Emit(IlOp.Ldloc, temp);
            return default;
        }
        ConstructorArguments(n.Ctor, n.Args);
        _il.Emit(IlOp.Newobj, _refs.Constructor(n.Ctor));
        return default;
    }

    public Unit Visit(NewArray n)
    {
        Emit(n.Length);
        _il.Emit(IlOp.Newarr, _refs.Type(n.Element));
        return default;
    }

    public Unit Visit(ArrayInit n)
    {
        _il.Emit(IlOp.Ldc_I4, n.Elements.Length);
        _il.Emit(IlOp.Newarr, _refs.Type(n.Element));
        for (int i = 0; i < n.Elements.Length; i++)
        {
            _il.Emit(IlOp.Dup);
            _il.Emit(IlOp.Ldc_I4, i);
            Emit(n.Elements[i]);
            _places.StoreElement(n.Element);
        }
        return default;
    }

    /// <summary>A read-only span of its elements (B10): the array of them, converted by <c>ReadOnlySpan&lt;T&gt;.op_Implicit(T[])</c>. The span reads the same elements the C# compiler's
    /// static-data or stack span holds; only where they live differs, which no reader of a <c>ReadOnlySpan&lt;T&gt;</c> observes.</summary>
    public Unit Visit(SpanInit n)
    {
        Visit(new ArrayInit(n.Element, n.Elements));
        var span = (GenericInstance)n.Type;
        _il.Emit(IlOp.Call, _refs.Method(new MethodRef(span.Definition, "op_Implicit", [new ArrayType(new GenericParameter(0, GenericOwner.Type))],
            new GenericInstance(span.Definition, [new GenericParameter(0, GenericOwner.Type)]), true, 0).On(n.Element)));
        return default;
    }

    /// <summary>A call of a local function: its method, through <c>this</c> where the body has an instance, every argument written, then the body's frame by reference when its
    /// functions capture a local (<see cref="IlLambdaHost.Lay"/>); or, for a function of a class frame, an instance method of the frame, through the frame's instance.</summary>
    public Unit Visit(LocalFunctionCall n)
    {
        IlLambdaHost.FrameLayout layout = _closures.LayoutOf(n.Function);
        bool onClass = layout.Environment is not null;
        if (onClass) _closures.PushFrame(layout);
        else if (!_frame.IsStatic) _il.EmitArgument(IlOp.Ldarg, 0);
        foreach (EmitExpr argument in n.Args) Emit(argument);
        if (!onClass && layout.Type is not null) _closures.PushFrame(layout);
        _il.Emit(IlOp.Call, layout.Methods[n.Function.Id]);
        return default;
    }

    /// <summary>The declared default of the parameter at <paramref name="position"/>, which C# passes for an argument left out (ECMA-335 II.22.9 holds it in metadata; rule B20).</summary>
    private void EmitDefault(OmittedArgument omitted, ImmutableArray<ParameterDefault> defaults, int position, string callee)
    {
        var declared = (defaults.IsDefaultOrEmpty ? null : defaults.FirstOrDefault(d => d.Position == position))
            ?? throw new IlModelException($"argument {position + 1} of {callee} is omitted, and its parameter declares no default");
        if (declared.Value is null) Visit(new DefaultValue(omitted.ParameterType));
        else EmitConstant(omitted.ParameterType, declared.Value);
    }

    /// <summary>An omitted argument is pushed by its call (<see cref="Arguments"/>), which reads the parameter's default; anywhere else it is a defect of the tree (rule B20).</summary>
    public Unit Visit(OmittedArgument n) => throw new IlModelException("an omitted argument stands outside a call's argument list (rule B20)");

    public Unit Visit(ObjectInit n)
    {
        IlType type = _refs.Type(n.Type);
        if (!type.IsValueType)
        {
            Visit(n.New);
            foreach (MemberInit init in n.Inits)
            {
                _il.Emit(IlOp.Dup);
                Initialize(init, viaAddress: false);
            }
            return default;
        }
        // A struct is built in a temporary: created, each member set through its address, then read (as C# lowers an object initializer of a struct).
        IlLocal temp = _il.DeclareLocal(type);
        _il.Emit(IlOp.Ldloca, temp);
        if (n.New.Args.IsEmpty && _refs.DeclarationOf(n.New.Ctor.DeclaringType) is not { Constructors.IsEmpty: false }) _il.Emit(IlOp.Initobj, type);
        else
        {
            ConstructorArguments(n.New.Ctor, n.New.Args);
            _il.Emit(IlOp.Call, _refs.Constructor(n.New.Ctor));
        }
        foreach (MemberInit init in n.Inits)
        {
            _il.Emit(IlOp.Ldloca, temp);
            Initialize(init, viaAddress: true);
        }
        _il.Emit(IlOp.Ldloc, temp);
        return default;
    }

    /// <summary>One member initializer, its instance (or the instance's address) on the stack.</summary>
    private void Initialize(MemberInit init, bool viaAddress)
    {
        switch (init)
        {
            case PropertyInit p:
                MethodRef setter = p.Property.Setter ?? throw new IlModelException($"the property {p.Property.Name} is initialized and has no setter");
                Emit(p.Value);
                _il.Emit(viaAddress ? IlOp.Call : IlOp.Callvirt, _refs.Method(setter));
                return;
            case FieldInit f:
                Emit(f.Value);
                _il.Emit(IlOp.Stfld, _refs.Field(f.Field));
                return;
            default:
                throw new IlModelException($"the IL emitter emits no {init.GetType().Name}");
        }
    }

    /// <summary>A <c>with</c> expression as C# lowers it (the C# records feature specification, "with expression"; a record struct's, the record structs specification): a record class is copied by its <c>&lt;Clone&gt;$</c> method and
    /// each init setter called on the copy, which <c>dup</c> keeps on the stack; a record struct is copied by value into a temporary, each setter called through its address,
    /// and the temporary read.</summary>
    public Unit Visit(CloneWith n)
    {
        IlType type = _refs.Type(n.Type);
        Emit(n.Record);
        if (type.IsValueType)
        {
            IlLocal temp = _il.DeclareLocal(type);
            _il.Emit(IlOp.Stloc, temp);
            foreach (PropertyInit init in n.Inits)
            {
                _il.Emit(IlOp.Ldloca, temp);
                Initialize(init, viaAddress: true);
            }
            _il.Emit(IlOp.Ldloc, temp);
            return default;
        }
        _il.Emit(IlOp.Callvirt, _refs.Method(new MethodRef(n.Type, CloneMethodName, [], n.Type, false, 0)));
        foreach (PropertyInit init in n.Inits)
        {
            _il.Emit(IlOp.Dup);
            Initialize(init, viaAddress: false);
        }
        return default;
    }

    /// <summary>The name C# gives a record class's copy method, the clone method a <c>with</c> expression calls (the C# records feature specification, "Copy and Clone members").</summary>
    private const string CloneMethodName = "<Clone>$";

    /// <summary>A conversion (the plan's section 2.1: the lowering inserts every one; ECMA-335 III.3.27 to III.3.29 and III.4.1 to III.4.33).</summary>
    public Unit Visit(Conversion n)
    {
        Emit(n.Operand);
        switch (n.Kind)
        {
            case ConversionKind.Identity:
                // C#'s explicit cast of a float or a double narrows an intermediate the CLI may hold at a higher precision (ECMA-335 I.12.1.3).
                if (EmitTypeText.Is(n.To, Primitive.Single)) _il.Emit(IlOp.Conv_R4);
                else if (EmitTypeText.Is(n.To, Primitive.Double)) _il.Emit(IlOp.Conv_R8);
                break;
            case ConversionKind.NumericWiden or ConversionKind.NumericNarrowUnchecked or ConversionKind.NumericNarrowChecked:
                Numeric(Kind(n.Operand.Type), Kind(n.To), n.Kind == ConversionKind.NumericNarrowChecked);
                break;
            case ConversionKind.UserDefined:
                _il.Emit(IlOp.Call, _refs.Method(n.UserMethod ?? throw new IlModelException("a user-defined conversion that names no operator")));
                break;
            case ConversionKind.Box:
                _il.Emit(IlOp.Box, _refs.Type(n.Operand.Type));
                break;
            case ConversionKind.Unbox:
                _il.Emit(IlOp.Unbox_Any, _refs.Type(n.To));
                break;
            case ConversionKind.Reference:
                if (!Widens(n.Operand.Type, n.To)) _il.Emit(IlOp.Castclass, _refs.Type(n.To));
                break;
            case ConversionKind.TryReference:
                _il.Emit(IlOp.Isinst, _refs.Type(n.To));
                break;
            default:
                throw new IlModelException($"the IL emitter emits no {n.Kind} conversion");
        }
        return default;

        static Primitive Kind(EmitType type) => type is PrimitiveType p ? p.Kind
            : throw new IlModelException($"a numeric conversion of the non-primitive {EmitTypeText.Format(type)}");
    }

    /// <summary>Whether a reference conversion from <paramref name="from"/> to <paramref name="to"/> is implicit (to <c>object</c>, or a module type to an interface it lists), and
    /// so no instruction: C# casts only a conversion that may fail.</summary>
    private bool Widens(EmitType from, EmitType to) =>
        EmitTypeText.Is(to, Primitive.Object)
        || EmitTypeText.Same(from, to)
        || (_refs.DeclarationOf(from) is { } decl && to is RuntimeType r && decl.Interfaces.Any(i => EmitTypeText.Same(i, r)));

    /// <summary>A numeric conversion between two of the CLI's numeric types (ECMA-334 clause 10.3.2's table, by the CLI's instructions).</summary>
    private void Numeric(Primitive from, Primitive to, bool @checked)
    {
        bool unsignedFrom = from is Primitive.Byte or Primitive.UInt16 or Primitive.Char or Primitive.UInt32 or Primitive.UInt64;
        bool floatingFrom = from is Primitive.Single or Primitive.Double;
        if (to is Primitive.Single or Primitive.Double)
        {
            if (unsignedFrom) _il.Emit(IlOp.Conv_R_Un);
            _il.Emit(to == Primitive.Single ? IlOp.Conv_R4 : IlOp.Conv_R8);
            return;
        }
        if (!@checked)
        {
            _il.Emit(to switch
            {
                Primitive.SByte => IlOp.Conv_I1,
                Primitive.Byte => IlOp.Conv_U1,
                Primitive.Int16 => IlOp.Conv_I2,
                Primitive.UInt16 or Primitive.Char => IlOp.Conv_U2,
                Primitive.Int32 => IlOp.Conv_I4,
                Primitive.UInt32 => IlOp.Conv_U4,
                Primitive.Int64 => unsignedFrom ? IlOp.Conv_U8 : IlOp.Conv_I8,
                Primitive.UInt64 => unsignedFrom || floatingFrom ? IlOp.Conv_U8 : IlOp.Conv_I8,
                _ => throw new IlModelException($"no numeric conversion to {to}"),
            });
            return;
        }
        bool un = unsignedFrom && !floatingFrom;
        _il.Emit(to switch
        {
            Primitive.SByte => un ? IlOp.Conv_Ovf_I1_Un : IlOp.Conv_Ovf_I1,
            Primitive.Byte => un ? IlOp.Conv_Ovf_U1_Un : IlOp.Conv_Ovf_U1,
            Primitive.Int16 => un ? IlOp.Conv_Ovf_I2_Un : IlOp.Conv_Ovf_I2,
            Primitive.UInt16 or Primitive.Char => un ? IlOp.Conv_Ovf_U2_Un : IlOp.Conv_Ovf_U2,
            Primitive.Int32 => un ? IlOp.Conv_Ovf_I4_Un : IlOp.Conv_Ovf_I4,
            Primitive.UInt32 => un ? IlOp.Conv_Ovf_U4_Un : IlOp.Conv_Ovf_U4,
            Primitive.Int64 => un ? IlOp.Conv_Ovf_I8_Un : IlOp.Conv_Ovf_I8,
            Primitive.UInt64 => un ? IlOp.Conv_Ovf_U8_Un : IlOp.Conv_Ovf_U8,
            _ => throw new IlModelException($"no checked numeric conversion to {to}"),
        });
    }

    public Unit Visit(Unary n)
    {
        Emit(n.Operand);
        switch (n.Op)
        {
            case UnaryOp.Negate: _il.Emit(IlOp.Neg); break;
            case UnaryOp.BitwiseNot: _il.Emit(IlOp.Not); break;
            case UnaryOp.Not:
                _il.Emit(IlOp.Ldc_I4, 0);
                _il.Emit(IlOp.Ceq);
                break;
            default: throw new IlModelException($"the IL emitter emits no {n.Op}");
        }
        return default;
    }

    /// <summary>A binary operator on two operands of one promoted primitive type, or <c>==</c>/<c>!=</c> of two references (ECMA-335 III.3 and III.1.5's comparison table;
    /// a float's <c>&lt;=</c> is the negation of an unordered <c>&gt;</c>, so it is false when an operand is NaN, as C#'s).</summary>
    public Unit Visit(Binary n)
    {
        Emit(n.Left);
        Emit(n.Right);
        EmitBinaryOperator(n);
        return default;
    }

    /// <summary>The operator of <paramref name="n"/>, its two operands on the stack.</summary>
    private void EmitBinaryOperator(Binary n) => EmitBinaryOperator(n.Op, n.Left.Type, n.Checked);

    /// <summary>The operator <paramref name="op"/> over two operands of <paramref name="operand"/>'s type, on the stack.</summary>
    private void EmitBinaryOperator(BinaryOp op, EmitType operand, bool @checked)
    {
        Primitive? kind = operand is PrimitiveType p ? EmitOperators.Promoted(p.Kind) : null;
        bool unsigned = kind is Primitive.UInt32 or Primitive.UInt64;
        bool floating = kind is Primitive.Single or Primitive.Double;
        switch (op)
        {
            case BinaryOp.Add: _il.Emit(@checked && !floating ? (unsigned ? IlOp.Add_Ovf_Un : IlOp.Add_Ovf) : IlOp.Add); break;
            case BinaryOp.Subtract: _il.Emit(@checked && !floating ? (unsigned ? IlOp.Sub_Ovf_Un : IlOp.Sub_Ovf) : IlOp.Sub); break;
            case BinaryOp.Multiply: _il.Emit(@checked && !floating ? (unsigned ? IlOp.Mul_Ovf_Un : IlOp.Mul_Ovf) : IlOp.Mul); break;
            case BinaryOp.Divide: _il.Emit(unsigned ? IlOp.Div_Un : IlOp.Div); break;
            case BinaryOp.Remainder: _il.Emit(unsigned ? IlOp.Rem_Un : IlOp.Rem); break;
            case BinaryOp.And: _il.Emit(IlOp.And); break;
            case BinaryOp.Or: _il.Emit(IlOp.Or); break;
            case BinaryOp.Xor: _il.Emit(IlOp.Xor); break;
            case BinaryOp.ShiftLeft: _il.Emit(IlOp.Shl); break;
            case BinaryOp.ShiftRight: _il.Emit(unsigned ? IlOp.Shr_Un : IlOp.Shr); break;
            case BinaryOp.Equal: _il.Emit(IlOp.Ceq); break;
            case BinaryOp.NotEqual: _il.Emit(IlOp.Ceq); Negate(); break;
            case BinaryOp.Less: _il.Emit(unsigned ? IlOp.Clt_Un : IlOp.Clt); break;
            case BinaryOp.Greater: _il.Emit(unsigned ? IlOp.Cgt_Un : IlOp.Cgt); break;
            case BinaryOp.LessOrEqual: _il.Emit(unsigned || floating ? IlOp.Cgt_Un : IlOp.Cgt); Negate(); break;
            case BinaryOp.GreaterOrEqual: _il.Emit(unsigned || floating ? IlOp.Clt_Un : IlOp.Clt); Negate(); break;
            default: throw new IlModelException($"the IL emitter emits no {op}");
        }
        return;

        void Negate()
        {
            _il.Emit(IlOp.Ldc_I4, 0);
            _il.Emit(IlOp.Ceq);
        }
    }

    public Unit Visit(Logical n)
    {
        // each operand but the last decides the chain when it is false (&&) or true (||); the last one's value is the chain's
        IlLabel shortCut = _il.DefineLabel(), end = _il.DefineLabel();
        for (int i = 0; i < n.Operands.Length - 1; i++)
        {
            Emit(n.Operands[i]);
            _il.Branch(n.Op == LogicalOp.AndAlso ? IlOp.Brfalse : IlOp.Brtrue, shortCut);
        }
        Emit(n.Operands[^1]);
        _il.Branch(IlOp.Br, end);
        _il.MarkLabel(shortCut);
        _il.Emit(IlOp.Ldc_I4, n.Op == LogicalOp.AndAlso ? 0 : 1);
        _il.MarkLabel(end);
        return default;
    }

    public Unit Visit(Conditional n)
    {
        // a var pattern's test always holds (B16), and so does a chain of them: each subject is stored into its designation and the true arm follows, as Roslyn drops the branch
        // of a constant condition
        if (Captures(n.Condition) is { } captures)
        {
            foreach (var capture in captures) Capture((IsPattern)capture);
            Emit(n.WhenTrue);
            return default;
        }
        IlLabel otherwise = _il.DefineLabel(), end = _il.DefineLabel();
        Emit(n.Condition);
        _il.Branch(IlOp.Brfalse, otherwise);
        Emit(n.WhenTrue);
        if (n.WhenTrue is not ThrowExpr) _il.Branch(IlOp.Br, end);
        _il.MarkLabel(otherwise);
        Emit(n.WhenFalse);
        _il.MarkLabel(end);
        return default;
    }

    /// <summary>The var patterns that are the whole of <paramref name="condition"/>, one or an AND of several; null for any other condition.</summary>
    private static ImmutableArray<EmitExpr>? Captures(EmitExpr condition) => condition switch
    {
        IsPattern { Pattern: VarPattern } => [condition],
        Logical { Op: LogicalOp.AndAlso } all when all.Operands.All(static o => o is IsPattern { Pattern: VarPattern }) => all.Operands,
        _ => null,
    };

    public Unit Visit(ArrayLength n)
    {
        Emit(n.Array);
        _il.Emit(IlOp.Ldlen);
        _il.Emit(IlOp.Conv_I4);
        return default;
    }

    /// <summary><c>receiver[index] op= value</c> as Roslyn writes it: the receiver and the index each held in a temporary, then the setter's call on them of the getter's
    /// call combined with the value.</summary>
    public Unit Visit(IndexerCompound n)
    {
        if (_frame.IsValueType(n.Receiver.Type) || n.Receiver.Type is ByRefType) throw Unprinted(n);   // a struct receiver's element is reached by its address: no family builds one
        IlLocal receiver = _il.DeclareLocal(_refs.Type(n.Receiver.Type)), index = _il.DeclareLocal(_refs.Type(n.Index.Type));
        Emit(n.Receiver);
        _il.Emit(IlOp.Stloc, receiver);
        Emit(n.Index);
        _il.Emit(IlOp.Stloc, index);
        _il.Emit(IlOp.Ldloc, receiver);
        _il.Emit(IlOp.Ldloc, index);
        _il.Emit(IlOp.Ldloc, receiver);
        _il.Emit(IlOp.Ldloc, index);
        _il.Emit(IlOp.Callvirt, _refs.Method(n.Getter));
        var combined = n.Expansion().Args[1];
        Emit(n.Value);
        EmitBinaryOperator((Binary)combined);
        _il.Emit(IlOp.Callvirt, _refs.Method(n.Setter));
        return default;
    }

    public Unit Visit(PostIncrement n)
    {
        _places.Increment(n, keep: true);
        return default;
    }

    public Unit Visit(Coalesce n)
    {
        IlLabel end = _il.DefineLabel();
        Emit(n.Left);
        _il.Emit(IlOp.Dup);
        _il.Branch(IlOp.Brtrue, end);
        _il.Emit(IlOp.Pop);
        Emit(n.Right);
        _il.MarkLabel(end);
        return default;
    }

    public Unit Visit(ThrowExpr n)
    {
        Emit(n.Exception);
        _il.Emit(IlOp.Throw);
        return default;
    }

    public Unit Visit(IsNull n)
    {
        Emit(n.Operand);
        _il.Emit(IlOp.Ldnull);
        _il.Emit(n.Negated ? IlOp.Cgt_Un : IlOp.Ceq);
        return default;
    }

    /// <summary>"Concatenate these strings, in order": none is the empty string, one is itself, two to four are <c>string.Concat</c> of that many, more are <c>string.Concat</c>
    /// of an array of them.</summary>
    public Unit Visit(StringConcat n)
    {
        var text = new PrimitiveType(Primitive.String);
        switch (n.Parts.Length)
        {
            case 0:
                _il.Emit(IlOp.Ldstr, "");
                break;
            case 1:
                Emit(n.Parts[0]);
                break;
            case <= 4:
                foreach (EmitExpr part in n.Parts) Emit(part);
                _il.Emit(IlOp.Call, _refs.Method(new MethodRef(text, "Concat", [.. Enumerable.Repeat<EmitType>(text, n.Parts.Length)], text, true, 0)));
                break;
            default:
                Visit(new ArrayInit(text, n.Parts));
                _il.Emit(IlOp.Call, _refs.Method(new MethodRef(text, "Concat", [new ArrayType(text)], text, true, 0)));
                break;
        }
        return default;
    }

    /// <summary>⛔ A PATTERN TEST, <c>x is pattern d</c>, as C# compiles it (ECMA-334 12.12.12, 11): the subject is evaluated once, into a temporary, and tested by
    /// <see cref="Test"/>; on a match the designation receives it (a <c>Nullable&lt;T&gt;</c>'s, tested by <c>{ }</c>, receives the <c>T</c> it holds, through
    /// <c>GetValueOrDefault</c>) and the test is <c>true</c>, else <c>false</c>. A designation is definitely assigned only where the test is true (CS0165), so assigning it only
    /// on the match is the same program as Roslyn's assigning it before the test. A var pattern matches always: the subject is stored into its designation (rule B16).</summary>
    public Unit Visit(IsPattern n)
    {
        if (n.Pattern is VarPattern)
        {
            Capture(n);
            _il.Emit(IlOp.Ldc_I4, 1);
            return default;
        }
        EmitType type = n.Operand.Type;
        IlLocal subject = Hold(n.Operand);
        IlLabel fail = _il.DefineLabel(), end = _il.DefineLabel();
        Test(n.Pattern, subject, type, fail);
        if (n.Designation is { } designation)
        {
            if (EmitBodyChecker.NullableValue(type) is { } held)
            {
                _il.Emit(IlOp.Ldloca, subject);
                _il.Emit(IlOp.Call, _refs.Method(RuntimeRefs.Nullable_1.GetValueOrDefault.On(held)));
            }
            else _il.Emit(IlOp.Ldloc, subject);
            _places.StoreTop(designation);
        }
        _il.Emit(IlOp.Ldc_I4, 1);
        _il.Branch(IlOp.Br, end);
        _il.MarkLabel(fail);
        _il.Emit(IlOp.Ldc_I4, 0);
        _il.MarkLabel(end);
        return default;
    }

    /// <summary>⛔ A SWITCH EXPRESSION as C# compiles it (ECMA-334 12.11): the subject is evaluated once, into a temporary; each arm's pattern is tested in the order written
    /// (<see cref="Test"/>), and the first that matches gives the value; when none does, the discard arm's <see cref="SwitchExpr.Default"/> does. The node's discard arm makes the
    /// switch total, so no subject reaches the <c>SwitchExpressionException</c> Roslyn throws from a switch that is not exhaustive. Roslyn may test the arms' constants in
    /// another order (its decision DAG), which no program observes: a pattern over an integer subject (the checker's rule for the node) reads only the subject.</summary>
    public Unit Visit(SwitchExpr n)
    {
        EmitType type = n.Subject.Type;
        IlLocal subject = Hold(n.Subject);
        IlLabel end = _il.DefineLabel();
        foreach (SwitchArm arm in n.Arms)
        {
            IlLabel next = _il.DefineLabel();
            Test(arm.Pattern, subject, type, next);
            Emit(arm.Value);
            if (arm.Value is not ThrowExpr) _il.Branch(IlOp.Br, end);
            _il.MarkLabel(next);
        }
        Emit(n.Default);
        _il.MarkLabel(end);
        return default;
    }

    /// <summary>The value of <paramref name="value"/>, evaluated once into a temporary of its type, which a pattern test reads.</summary>
    private IlLocal Hold(EmitExpr value)
    {
        IlLocal temporary = _il.DeclareLocal(_refs.Type(value.Type));
        Emit(value);
        _il.Emit(IlOp.Stloc, temporary);
        return temporary;
    }

    /// <summary>⛔ THE ONE PATTERN TEST (ECMA-334 11, the C# 9 patterns the tree holds, <see cref="EmitPattern"/>): falls through when the value <paramref name="subject"/> holds, of
    /// <paramref name="type"/>, matches <paramref name="pattern"/>, and jumps to <paramref name="fail"/> when it does not. Nothing it tests has an effect but a property pattern's
    /// getter, called once per subpattern in the order written, after the subject's null test, as C# calls it.</summary>
    private void Test(EmitPattern pattern, IlLocal subject, EmitType type, IlLabel fail) => pattern.Accept(new PatternTest(this, subject, type, fail));

    /// <summary>The arms of <see cref="Test"/>, one per pattern kind.</summary>
    private sealed class PatternTest(IlBodyEmitter e, IlLocal subject, EmitType type, IlLabel fail) : IEmitPatternVisitor<Unit>
    {
        private IlBodyBuilder Il => e._il;

        /// <summary>A constant: <c>null</c> of a reference is the null test, of a <c>Nullable&lt;T&gt;</c> its <c>HasValue</c>; a string is equal by <c>string.op_Equality</c>, as C#
        /// compares one; a primitive by <c>ceq</c>, except a float NaN, which C# tests as the value unequal to itself (a constant pattern of NaN matches NaN, ECMA-334 11).</summary>
        public Unit Visit(ConstantPattern n)
        {
            object? value = n.Value.Value;
            if (value is null)
            {
                if (EmitBodyChecker.NullableValue(type) is { } held) HasValue(held, IlOp.Brtrue);
                else if (!e._frame.IsValueType(type))
                {
                    Il.Emit(IlOp.Ldloc, subject);
                    Il.Branch(IlOp.Brtrue, fail);
                }
                else throw new IlModelException($"a null constant pattern over the value type {EmitTypeText.Format(type)}");
                return default;
            }
            if (value is double.NaN or float.NaN)
            {
                Il.Emit(IlOp.Ldloc, subject);
                Il.Emit(IlOp.Ldloc, subject);
                Il.Emit(IlOp.Ceq);
                Il.Branch(IlOp.Brtrue, fail);
                return default;
            }
            if (EmitTypeText.Is(type, Primitive.String))
            {
                Il.Emit(IlOp.Ldloc, subject);
                e.Emit(n.Value);
                Il.Emit(IlOp.Call, e._refs.Method(new MethodRef(new PrimitiveType(Primitive.String), "op_Equality",
                    [new PrimitiveType(Primitive.String), new PrimitiveType(Primitive.String)], new PrimitiveType(Primitive.Boolean), true, 0)));
                Il.Branch(IlOp.Brfalse, fail);
                return default;
            }
            Compare(BinaryOp.Equal, n.Value, "a constant pattern");
            return default;
        }

        /// <summary>A relational bound: the primitive comparison <c>subject op bound</c>, false when either is NaN (ECMA-335 III.1.5's table, as <see cref="Binary"/> compares).</summary>
        public Unit Visit(RelationalPattern n)
        {
            Compare(n.Op, n.Bound, "a relational pattern");
            return default;
        }

        /// <summary>The subject compared with <paramref name="operand"/> by <paramref name="op"/>; a mismatch jumps to the failure.</summary>
        private void Compare(BinaryOp op, Constant operand, string what)
        {
            if (type is not PrimitiveType { Kind: var kind } || (EmitOperators.Promoted(kind) is null && kind != Primitive.Boolean))
                throw new IlModelException($"{what} over a subject of type {EmitTypeText.Format(type)}, which no CLI comparison instruction compares");
            Il.Emit(IlOp.Ldloc, subject);
            e.Emit(operand);
            e.EmitBinaryOperator(op, type, @checked: false);
            Il.Branch(IlOp.Brfalse, fail);
        }

        /// <summary>Both: the left, then the right, each failing to the same place.</summary>
        public Unit Visit(AndPattern n)
        {
            n.Left.Accept(this);
            n.Right.Accept(this);
            return default;
        }

        /// <summary>Either, tried left to right: the left's failure tries the right; the left's match skips it.</summary>
        public Unit Visit(OrPattern n)
        {
            IlLabel matched = Il.DefineLabel(), right = Il.DefineLabel();
            n.Left.Accept(new PatternTest(e, subject, type, right));
            Il.Branch(IlOp.Br, matched);
            Il.MarkLabel(right);
            n.Right.Accept(this);
            Il.MarkLabel(matched);
            return default;
        }

        /// <summary>A type: <c>isinst</c>, null (no match) for a null subject or one of another type (rule B13).</summary>
        public Unit Visit(TypePattern n)
        {
            Il.Emit(IlOp.Ldloc, subject);
            Il.Emit(IlOp.Isinst, e._refs.Type(n.Tested));
            Il.Branch(IlOp.Brfalse, fail);
            return default;
        }

        /// <summary><c>{ }</c>: the subject is not null (a reference by its value, a <c>Nullable&lt;T&gt;</c> by <c>HasValue</c>; any other value is never null).</summary>
        public Unit Visit(PropertyPattern n)
        {
            if (EmitBodyChecker.NullableValue(type) is { } held)
            {
                HasValue(held, IlOp.Brfalse);
                return default;
            }
            if (!e._frame.IsValueType(type))
            {
                Il.Emit(IlOp.Ldloc, subject);
                Il.Branch(IlOp.Brfalse, fail);
            }
            return default;
        }

        /// <summary>A var pattern stands only as the whole pattern of a designated test (rule B16), which <see cref="Visit(IsPattern)"/> stores.</summary>
        public Unit Visit(VarPattern n) => throw new IlModelException("a var pattern stands other than as the whole pattern of a designated pattern test (rule B16)");

        /// <summary>The <c>Nullable&lt;T&gt;</c> subject's <c>HasValue</c>, by its address, then <paramref name="jump"/> to the failure.</summary>
        private void HasValue(EmitType held, IlOp jump)
        {
            Il.Emit(IlOp.Ldloca, subject);
            Il.Emit(IlOp.Call, e._refs.Method(RuntimeRefs.Nullable_1.get_HasValue.On(held)));
            Il.Branch(jump, fail);
        }
    }

    /// <summary>The store of a var pattern's subject into its designation.</summary>
    private void Capture(IsPattern n)
    {
        Emit(n.Operand);
        _places.StoreTop(n.Designation!);
    }

    /// <summary>A lambda: a method the printer adds to the type that holds the body (<see cref="IlLambdaHost"/>), made a delegate by <c>ldftn</c> and the delegate's constructor
    /// (ECMA-335 II.14.6). A static lambda's delegate is made once and cached in a static field, as C# caches it.</summary>
    public Unit Visit(Lambda n)
    {
        if (_closures.EnvironmentOf(n) is { } environment) _lambdas.Emit(_il, n, environment, () => _closures.PushEnvironment(environment.Id));
        else _lambdas.Emit(_il, n, !n.IsStatic && EmitWalk.Find<ThisPlace>(n.Body).Count > 0 ? _closures.PushThis : null);
        return default;
    }

    /// <summary>A method as a delegate (ECMA-335 II.14.6, III.4.21): the object it binds (null for a static method), <c>ldftn</c> of the method, and the delegate's constructor.
    /// An instance method is a non-virtual method of a module type (rule B5), so <c>ldftn</c> names it directly, as C# does for a method group of its own class.</summary>
    public Unit Visit(MethodGroup n)
    {
        if (n.Method.IsStatic != (n.Receiver is null))
            throw new IlModelException(n.Method.IsStatic ? $"a receiver for the static method group {n.Method.Name}" : $"no receiver for the instance method group {n.Method.Name}");
        if (n.Receiver is { } receiver) Emit(receiver);
        else _il.Emit(IlOp.Ldnull);
        _il.Emit(IlOp.Ldftn, _refs.Method(n.Method));
        _il.Emit(IlOp.Newobj, _refs.DelegateConstructor(n.DelegateType));
        return default;
    }

    private IlLabel LabelOf(LabelRef label)
    {
        if (!_labels.TryGetValue(label.Id, out IlLabel made)) _labels.Add(label.Id, made = _il.DefineLabel());
        return made;
    }

    private static bool IsTrue(EmitExpr condition) => condition is Constant { Value: true };

    private static IlModelException Unprinted(EmitNode node) =>
        new($"the IL emitter emits no {node.GetType().Name} yet: the family package that first admits one to an IL writer adds its arm (kb/Work PB6838 plan section 4.3)");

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
