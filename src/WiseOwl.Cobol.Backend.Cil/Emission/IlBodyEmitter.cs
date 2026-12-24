// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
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
internal sealed class IlBodyEmitter : IEmitStmtVisitor<bool>, IEmitExprVisitor<IlBodyEmitter.Unit>
{
    /// <summary>The value an expression arm returns: none (it pushed its value).</summary>
    internal readonly struct Unit;

    private readonly IlReferences _refs;
    private readonly IlBodyBuilder _il = new();
    private readonly bool _isStatic;
    private readonly ImmutableArray<ParameterDecl> _parameters;
    private readonly EmitType _returns;
    private readonly IlLambdaHost _lambdas;
    private readonly Func<string, IlDocument> _document;
    private readonly Dictionary<int, IlLocal> _locals = [];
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
    private readonly IlEnvironment? _self;                          // the environment whose lambda this body is (its instance is argument 0), or null
    private readonly Dictionary<int, IlEnvironment> _environments = [];   // the closure environments in scope, by id
    private readonly Dictionary<int, IlLocal> _environmentLocals = [];    // the instance of each environment this body made, by id
    private readonly List<IlEnvironment> _environmentScope = [];          // the environments in scope, innermost last
    private IlLambdaHost.FrameLayout? _layout;   // the local functions this body calls and the frame of the locals they capture (LocalFunctionFrames)
    private readonly IlLambdaHost.FrameLayout? _outerLayout;   // the class frame a lambda this body is reaches through its environment, or null
    private (IlFieldDef Field, IlEnvironment Environment)? _declarationScope;   // in a local function's body: the innermost environment around its declaration it reads
    private int? _frameArgument;                 // in a local function's body: the argument that holds the frame by reference; else the frame is a local of this body
    private IlLocal? _frameLocal;
    private bool _inFunction;                    // the body is a local function's: a ParamPlace is its own parameter, an EnclosingParamPlace the method's in the frame
    private int _displayLocals;                  // the display-class instances this body has named (DisplayLocalName)

    private IlBodyEmitter(IlReferences refs, bool isStatic, ImmutableArray<ParameterDecl> parameters, EmitType returns, IlLambdaHost lambdas,
        Func<string, IlDocument> document, Block body, IlEnvironment? environment)
    {
        _self = environment;
        // a lambda of an environment reaches that environment and every one enclosing it, through argument 0 and the chain of enclosing-environment fields
        for (var e = environment; e is not null; e = e.Enclosing)
        {
            _environments.Add(e.Id, e);
            _environmentScope.Insert(0, e);
            _outerLayout ??= lambdas.ClassFrame(e);
        }
        _refs = refs;
        _isStatic = isStatic;
        _parameters = parameters;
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
        LocalFunctionFrames.Frame frame = LocalFunctionFrames.Of(body);
        if (!frame.Functions.IsEmpty)
        {
            IlLambdaHost.FrameLayout layout = printer._layout = lambdas.Lay(frame, isStatic, printer.InnermostEnvironment);
            // a class frame is an environment made at the body's entry, before any statement reads it
            if (layout.Environment is { } classFrame) printer.Enter(classFrame);
            // a function that reads a closure environment of the body is printed after the body, which makes the environment's class where it opens it
            if (frame.Environments.IsEmpty) PrintFunctions(refs, lambdas, document, isStatic, layout);
        }
        printer.HoistCapturedParameters();
        prologue?.Invoke(printer);
        IlBody printed = printer.Finish(body, returns, signature);
        if (printer._layout is { Frame.Environments.IsEmpty: false } held) PrintFunctions(refs, lambdas, document, isStatic, held);
        return printed;
    }

    /// <summary>Print the body of each local function <paramref name="layout"/> lays out into its method.</summary>
    private static void PrintFunctions(IlReferences refs, IlLambdaHost lambdas, Func<string, IlDocument> document, bool isStatic, IlLambdaHost.FrameLayout layout)
    {
        foreach (LocalFunctionDecl function in layout.Frame.Functions)
        {
            IlMethodDef method = layout.Methods[function.Function.Id];
            // a function of a class frame is an instance method of the frame's class, whose instance is argument 0
            bool onClass = layout.Environment is not null;
            var functionPrinter = new IlBodyEmitter(refs, isStatic && !onClass, function.Parameters, function.Function.Return, lambdas, document, function.Body,
                environment: layout.Environment)
            {
                _layout = layout,
                _frameArgument = onClass || layout.Type is null ? null : function.Parameters.Length + (isStatic ? 0 : 1),
                _inFunction = true,
            };
            functionPrinter.EnterDeclarationScope(function);
            method.Body = functionPrinter.Finish(function.Body, function.Function.Return, method.Signature);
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
        if (Held(n.Local) is { } held)
        {
            if (n.Init is not { } value) return true;
            PushFrame(held.Layout);
            Emit(value);
            _il.Emit(IlOp.Stfld, held.Field);
            return true;
        }
        // declared here, with or without a value, so the debugger lists it in the scope of the block that declares it and not of the first block that uses it
        IlLocal local = DeclareLocal(n.Local);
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
        foreach (Local declared in OutDeclarations(n.Condition)) DeclareLocal(declared);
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

    /// <summary>The locals <paramref name="condition"/> declares (<see cref="AddressOf.Declares"/>), in the order written, a lambda's own excepted; none held by a frame.</summary>
    private List<Local> OutDeclarations(EmitExpr condition)
    {
        var declared = new List<Local>();
        EmitRewrite.Rewrite(condition, node =>
        {
            switch (node)
            {
                case Lambda:
                    return node;   // its body is a method of its own
                case AddressOf { Declares: true, Place: LocalPlace { Local: var local } } when Held(local) is null:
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
            IlEnvironment environment = OpenEnvironment(id, n.Init.Select(i => i.Local), !_isStatic && Closures.CapturesThis(id, n));
            foreach (var init in n.Init)
                if (init.Init is { } value)
                {
                    PushEnvironment(id);
                    Emit(value);
                    _il.Emit(IlOp.Stfld, environment.Fields[init.Local.Id]);
                }
            loops = ForLoop(n, header);
            CloseEnvironment(id);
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
            if (c.Variable is { } declared && Held(declared) is null) DeclareLocal(declared);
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
                if (c.Variable is { } variable) StoreTop(variable);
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
        if (clause.Variable is { } variable) StoreTop(variable);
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
        IlEnvironment environment = OpenEnvironment(n.Id, [.. n.Fields, .. n.Parameters.Select(p => p.Variable)], n.CapturesThis);
        foreach (CapturedParameter parameter in n.Parameters)
        {
            PushEnvironment(n.Id);
            _il.EmitArgument(IlOp.Ldarg, parameter.Index + (_isStatic ? 0 : 1));
            _il.Emit(IlOp.Stfld, environment.Fields[parameter.Variable.Id]);
        }
        Preamble(n.Scope);
        bool completes = Statements(n.Scope);
        CloseEnvironment(n.Id);
        return completes;
    }

    /// <summary>Make the instance of the environment <paramref name="id"/> where the statement that opens it stands, hold it in a local, and fill in the environment it was made in
    /// and <c>this</c> when its lambdas capture it; the environment is in scope until <see cref="CloseEnvironment"/>.</summary>
    private IlEnvironment OpenEnvironment(int id, IEnumerable<Local> variables, bool capturesThis)
    {
        IlEnvironment environment = _lambdas.DefineEnvironment(id, variables, capturesThis, InnermostEnvironment);
        IlLocal instance = Enter(environment);
        // a local function of this body reads the environment: the frame holds its instance (LocalFunctionFrames), from where it is made
        if (_layout is { Type: { } frameType } layout && layout.Frame.HoldsEnvironment(id))
        {
            IlFieldDef held = frameType.DefineField($"<>8__env{id}", FieldAttributes.Public, environment.Type);
            layout.HeldEnvironments.Add(id, (held, environment));
            FrameAddress();
            _il.Emit(IlOp.Ldloc, instance);
            _il.Emit(IlOp.Stfld, held);
        }
        return environment;
    }

    /// <summary>⛔ THE NAME OF A LOCAL THAT HOLDS A DISPLAY CLASS'S INSTANCE (kb/Work PB7250): <c>CS$&lt;&gt;8__locals</c> and this body's count of them, as the C# compiler names
    /// the local of an environment or a local functions' frame and lists it in the PDB. A C# expression evaluator recognizes the prefix and shows the instance's fields, the
    /// captured variables, as the locals they are, so a variable a lambda captures is watched by its name in the IL image as in the C# one.</summary>
    private string DisplayLocalName() => "CS$<>8__locals" + _displayLocals++;

    /// <summary>The innermost environment in scope, which an environment made here is made in; null outside every one.</summary>
    private IlEnvironment? InnermostEnvironment => _environmentScope.Count == 0 ? null : _environmentScope[^1];

    /// <summary>Make the instance of <paramref name="environment"/> (a closure environment's, or a class frame's at the body's entry) where the code stands, hold it in a local,
    /// and fill in the environment it was made in and <c>this</c> when its lambdas capture it; it is in scope until <see cref="CloseEnvironment"/>.</summary>
    private IlLocal Enter(IlEnvironment environment)
    {
        IlLocal instance = _il.DeclareLocal(environment.Type, DisplayLocalName());
        _il.Emit(IlOp.Newobj, environment.Constructor);
        _il.Emit(IlOp.Stloc, instance);
        if (environment.Outer is { } outer)
        {
            _il.Emit(IlOp.Ldloc, instance);
            PushEnvironment(environment.Enclosing!.Id);
            _il.Emit(IlOp.Stfld, outer);
        }
        if (environment.This is { } self)
        {
            _il.Emit(IlOp.Ldloc, instance);
            PushThis();
            _il.Emit(IlOp.Stfld, self);
        }
        _environments.Add(environment.Id, environment);
        _environmentLocals.Add(environment.Id, instance);
        _environmentScope.Add(environment);
        return instance;
    }

    /// <summary>In a local function's body: the environments around the function's declaration that it reads are in scope, as they were where the body declared it, reached
    /// through the innermost one, which the frame holds (<see cref="IlLambdaHost.FrameLayout.HeldEnvironments"/>), and its chain of enclosing environments; an environment the
    /// function makes is made in that one.</summary>
    private void EnterDeclarationScope(LocalFunctionDecl function)
    {
        var held = _layout!.HeldEnvironments;
        var read = EmitWalk.Find<CapturedPlace>(function.Body).Select(p => p.EnvironmentId).Distinct().Where(held.ContainsKey).Select(id => held[id]).ToList();
        if (read.Count == 0) return;
        var innermost = read.MaxBy(h => h.Environment.Depth);
        var chain = new List<IlEnvironment>();
        for (IlEnvironment? e = innermost.Environment; e is not null; e = e.Enclosing) chain.Insert(0, e);
        // every environment the function reads encloses its declaration, so each is on the innermost one's chain, which passes through a class frame
        if (read.FirstOrDefault(h => !chain.Contains(h.Environment)) is { Environment: { } apart })
            throw new IlModelException($"the local function '{function.Function.Name}' reads closure environments {apart.Id} and {innermost.Environment.Id}, neither of which encloses the other");
        if (_self is not null && !Encloses(_self, innermost.Environment))
            throw new IlModelException($"the local function '{function.Function.Name}' reads closure environment {innermost.Environment.Id}, which is not made in its class frame");
        _declarationScope = innermost;
        _environmentScope.Clear();
        foreach (IlEnvironment e in chain)
        {
            _environments.TryAdd(e.Id, e);
            _environmentScope.Add(e);
        }
    }

    private void CloseEnvironment(int id)
    {
        _environmentScope.RemoveAt(_environmentScope.Count - 1);
        _environmentLocals.Remove(id);
        _environments.Remove(id);
    }

    /// <summary>Push the instance of the environment <paramref name="id"/>: the local this body made it in, or argument 0 (the environment whose lambda this body is) followed
    /// along the chain of enclosing-environment fields.</summary>
    private void PushEnvironment(int id)
    {
        if (_environmentLocals.TryGetValue(id, out IlLocal? local))
        {
            _il.Emit(IlOp.Ldloc, local);
            return;
        }
        if (_inFunction && _layout is { } layout && layout.HeldEnvironments.TryGetValue(id, out var held))
        {
            FrameAddress();
            _il.Emit(IlOp.Ldfld, held.Field);
            return;
        }
        // in a local function: an environment around its declaration, along the chain of the innermost one it reads (EnterDeclarationScope)
        if (_declarationScope is { } root && _environments.TryGetValue(id, out IlEnvironment? target) && (_self is null || !Encloses(target, _self))
            && Encloses(target, root.Environment))
        {
            FrameAddress();
            _il.Emit(IlOp.Ldfld, root.Field);
            for (IlEnvironment e = root.Environment; e.Id != id; e = e.Enclosing!) _il.Emit(IlOp.Ldfld, e.Outer!);
            return;
        }
        if (_self is null) throw new IlModelException($"closure environment {id} is not in scope");
        _il.EmitArgument(IlOp.Ldarg, 0);
        for (var e = _self; e.Id != id; e = e.Enclosing)
        {
            if (e.Outer is not { } outer || e.Enclosing is null) throw new IlModelException($"closure environment {id} does not enclose environment {_self.Id}");
            _il.Emit(IlOp.Ldfld, outer);
        }
    }

    /// <summary>Push <c>this</c>: argument 0, or, in a lambda of an environment, the <c>&lt;&gt;4__this</c> of the nearest environment along its chain that captured it.</summary>
    private void PushThis()
    {
        if (_self is null)
        {
            _il.EmitArgument(IlOp.Ldarg, 0);
            return;
        }
        _il.EmitArgument(IlOp.Ldarg, 0);
        for (var e = _self; ; e = e.Enclosing)
        {
            if (e.This is { } self)
            {
                _il.Emit(IlOp.Ldfld, self);
                return;
            }
            if (e.Outer is not { } outer || e.Enclosing is null) throw new IlModelException($"a lambda of closure environment {_self.Id} reads `this`, which no environment along its chain captured");
            _il.Emit(IlOp.Ldfld, outer);
        }
    }

    /// <summary>The closure environment <paramref name="id"/> in scope here: one this body or an environment it is a lambda of made, or, in a local function, one the body that
    /// declares it made and the frame holds (<see cref="IlLambdaHost.FrameLayout.HeldEnvironments"/>).</summary>
    private bool TryEnvironment(int id, [System.Diagnostics.CodeAnalysis.NotNullWhen(true)] out IlEnvironment? environment)
    {
        if (_environments.TryGetValue(id, out environment)) return true;
        if (_inFunction && _layout is { } layout && layout.HeldEnvironments.TryGetValue(id, out var held)) { environment = held.Environment; return true; }
        return false;
    }

    /// <summary>The field of the captured variable <paramref name="place"/> names.</summary>
    private IlFieldDef CapturedField(CapturedPlace place) =>
        TryEnvironment(place.EnvironmentId, out IlEnvironment? environment) && environment.Fields.TryGetValue(place.Variable.Id, out IlFieldDef? field)
            ? field
            : throw new IlModelException($"closure environment {place.EnvironmentId} holds no variable '{place.Variable.Name}' here");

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
            StoreTo(store.Place, store.Value, keep: false);
            return;
        }
        if (expression is PostIncrement increment)
        {
            Increment(increment, keep: false);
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
        LoadFrom(n.Place);
        return default;
    }

    public Unit Visit(AddressOf n)
    {
        if (n is { Declares: true, Place: LocalPlace { Local: var declared } } && Held(declared) is null) DeclareLocal(declared);
        AddressOfPlace(n.Place);
        return default;
    }

    public Unit Visit(Store n)
    {
        StoreTo(n.Place, n.Value, keep: true);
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
            if (receiver.Type is ByRefType { Element: var referenced } && !IsValueType(referenced))
            {
                // a by-ref to a reference is read through (ldind.ref) to the object the method runs on, as C# calls through a ref or in variable of a class type
                Emit(receiver);
                _il.Emit(IlOp.Ldind_Ref);
            }
            else if (IsValueType(receiver.Type) || receiver.Type is ByRefType)
            {
                EmitAddress(receiver);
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
            StoreElement(n.Element);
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
        IlLambdaHost.FrameLayout layout = _layout is { } own && own.Methods.ContainsKey(n.Function.Id) ? own
            : _outerLayout is { } outer && outer.Methods.ContainsKey(n.Function.Id) ? outer
            : throw new IlModelException($"a call of the local function '{n.Function.Name}', which no enclosing body declares (rule B15)");
        IlMethodDef method = layout.Methods[n.Function.Id];
        if (layout.Environment is not null)
        {
            PushFrame(layout);
            foreach (EmitExpr argument in n.Args) Emit(argument);
            _il.Emit(IlOp.Call, method);
            return default;
        }
        if (_self is not null) throw new IlModelException($"a lambda calls the local function '{n.Function.Name}' of a frame no class holds");
        if (!_isStatic) _il.EmitArgument(IlOp.Ldarg, 0);
        foreach (EmitExpr argument in n.Args) Emit(argument);
        if (layout.Type is not null) FrameAddress();
        _il.Emit(IlOp.Call, method);
        return default;
    }

    /// <summary>Copy each parameter of the method a local function of its body captures (<see cref="EnclosingParamPlace"/>) into its field of the frame, at the method's entry and
    /// before any statement, as the C# compiler does: from then on the method and its local functions read and write the one variable the frame holds.</summary>
    private void HoistCapturedParameters()
    {
        if (_layout is not { } layout) return;
        foreach (var (index, field) in layout.ParameterFields.OrderBy(p => p.Key))
        {
            if (index < 0 || index >= _parameters.Length || _parameters[index].RefKind != EmitRefKind.None)
                throw new IlModelException($"a local function captures parameter {index} of the method, which the method does not pass by value (rule B19)");
            FrameAddress();
            _il.EmitArgument(IlOp.Ldarg, index + (_isStatic ? 0 : 1));
            _il.Emit(IlOp.Stfld, field);
        }
    }

    /// <summary>The frame's field that holds the method's parameter <paramref name="index"/>: of a <see cref="ParamPlace"/> in the method's own body when a local function captures
    /// it, and of every <see cref="EnclosingParamPlace"/> of a local function's body (which the frame always holds).</summary>
    private IlFieldDef? HeldParameter(EmitPlace place) => place switch
    {
        ParamPlace p when !_inFunction && _layout is { } layout && layout.ParameterFields.TryGetValue(p.Index, out IlFieldDef? field) => field,
        EnclosingParamPlace p => _inFunction && _layout is { } layout && layout.ParameterFields.TryGetValue(p.Index, out IlFieldDef? field) ? field
            : throw new IlModelException($"the enclosing method's parameter '{p.Name}' is named outside a local function's body (rule B19)"),
        _ => null,
    };

    /// <summary>The frame that holds <paramref name="local"/> and its field, when a local function captures it (<see cref="LocalFunctionFrames"/>): the frame of this body's
    /// functions, or the class frame a lambda of it reaches through its environment.</summary>
    private (IlLambdaHost.FrameLayout Layout, IlFieldDef Field)? Held(Local local)
    {
        if (_layout is { } layout && layout.Fields.TryGetValue(local.Id, out IlFieldDef? field)) return (layout, field);
        if (_outerLayout is { } outer && outer.Fields.TryGetValue(local.Id, out IlFieldDef? outerField)) return (outer, outerField);
        return null;
    }

    /// <summary>Push the frame of this body's local functions (<see cref="PushFrame"/>).</summary>
    private void FrameAddress() => PushFrame(_layout ?? throw new IlModelException("a frame access in a body that declares no local function"));

    /// <summary>Push the frame <paramref name="layout"/> lays out: a class frame's instance, as an environment's (<see cref="PushEnvironment"/>); else the address of a frame
    /// the functions take by reference, a local function's frame argument or the body's own frame local.</summary>
    private void PushFrame(IlLambdaHost.FrameLayout layout)
    {
        if (layout.Environment is { } environment)
        {
            PushEnvironment(environment.Id);
            return;
        }
        if (!ReferenceEquals(layout, _layout)) throw new IlModelException("a frame the local functions take by reference, reached from outside the body that declares them");
        if (_frameArgument is int argument) { _il.EmitArgument(IlOp.Ldarg, argument); return; }
        _frameLocal ??= _il.DeclareLocal(_layout.Type!, DisplayLocalName());
        _il.Emit(IlOp.Ldloca, _frameLocal);
    }

    /// <summary>Store the value on the stack into <paramref name="local"/>, the variable a catch or a pattern declares: its IL local, or its field of the frame (through a temporary, since the frame's address comes first).</summary>
    private void StoreTop(Local local)
    {
        if (Held(local) is not { } held)
        {
            _il.Emit(IlOp.Stloc, DeclareLocal(local));
            return;
        }
        IlLocal temporary = _il.DeclareLocal(_refs.Type(local.Type));
        _il.Emit(IlOp.Stloc, temporary);
        PushFrame(held.Layout);
        _il.Emit(IlOp.Ldloc, temporary);
        _il.Emit(IlOp.Stfld, held.Field);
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
        if (IsValueType(n.Receiver.Type) || n.Receiver.Type is ByRefType) throw Unprinted(n);   // a struct receiver's element is reached by its address: no family builds one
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
        Increment(n, keep: true);
        return default;
    }

    /// <summary><c>variable++</c> (ECMA-334 12.8.16), its old value kept on the stack (<paramref name="keep"/>) or, as a statement, not kept, as Roslyn writes a discarded increment.
    /// The variable is read once and written once: a local of this body by <c>ldloc</c> and <c>stloc</c>, a parameter by its argument or through its address; a variable that is a field (a captured variable of a closure environment,
    /// <see cref="CapturedPlace"/>, or a local a local function's frame holds, this body's or the class frame a lambda reaches) through its instance, pushed once and <c>dup</c>ed for the <c>ldfld</c> and the <c>stfld</c>. The
    /// addition is unchecked, C#'s default context, which the C# back end compiles under.</summary>
    private void Increment(PostIncrement n, bool keep)
    {
        if (n.Place is LocalPlace place && Held(place.Local) is null)
        {
            IlLocal local = LocalOf(place.Local);
            _il.Emit(IlOp.Ldloc, local);
            if (keep) _il.Emit(IlOp.Dup);
            AddOne();
            _il.Emit(IlOp.Stloc, local);
            return;
        }
        IlLocal? old = null;
        if (n.Place is ParamPlace parameter && HeldParameter(parameter) is null)
        {
            // a by-reference parameter is written through the address pushed first, so the old value waits in a temporary; a by-value one is as a local is
            bool byRef = IsByRef(parameter);
            _il.EmitArgument(IlOp.Ldarg, Argument(parameter));
            if (byRef)
            {
                _il.Emit(IlOp.Dup);
                LoadIndirect(parameter.Type);
                KeepOld();
            }
            else if (keep) _il.Emit(IlOp.Dup);
            AddOne();
            if (byRef) StoreIndirect(parameter.Type);
            else _il.EmitArgument(IlOp.Starg, Argument(parameter));
            if (old is not null) _il.Emit(IlOp.Ldloc, old);
            return;
        }
        IlFieldDef field;
        switch (n.Place)
        {
            case LocalPlace held:
                var (layout, heldField) = Held(held.Local)!.Value;
                PushFrame(layout);
                field = heldField;
                break;
            case CapturedPlace captured:
                PushEnvironment(captured.EnvironmentId);
                field = CapturedField(captured);
                break;
            case ParamPlace when HeldParameter(n.Place) is { } inFrame:
                FrameAddress();
                field = inFrame;
                break;
            default:
                throw new IlModelException($"an increment of a {n.Place.GetType().Name}, which is no local, parameter or captured variable");
        }
        _il.Emit(IlOp.Dup);
        _il.Emit(IlOp.Ldfld, field);
        KeepOld();
        AddOne();
        _il.Emit(IlOp.Stfld, field);
        if (old is not null) _il.Emit(IlOp.Ldloc, old);

        void KeepOld()
        {
            if (!keep) return;
            old = _il.DeclareLocal(_refs.Type(n.Type));
            _il.Emit(IlOp.Dup);
            _il.Emit(IlOp.Stloc, old);
        }

        void AddOne()
        {
            _il.Emit(IlOp.Ldc_I4, 1);
            if (EmitTypeText.Is(n.Type, Primitive.Int64)) _il.Emit(IlOp.Conv_I8);
            _il.Emit(IlOp.Add);
        }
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

    public Unit Visit(IsType n)
    {
        Emit(n.Operand);
        _il.Emit(IlOp.Isinst, _refs.Type(n.Tested));
        _il.Emit(IlOp.Ldnull);
        _il.Emit(IlOp.Cgt_Un);
        return default;
    }

    public Unit Visit(IsNull n)
    {
        Emit(n.Operand);
        _il.Emit(IlOp.Ldnull);
        _il.Emit(n.Negated ? IlOp.Cgt_Un : IlOp.Ceq);
        return default;
    }

    public Unit Visit(AsType n)
    {
        Emit(n.Operand);
        _il.Emit(IlOp.Isinst, _refs.Type(n.Target));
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
            StoreTop(designation);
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
                else if (!e.IsValueType(type))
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

        /// <summary><c>{ P: pattern, … }</c>: the subject is not null (a reference by its value, a <c>Nullable&lt;T&gt;</c> by <c>HasValue</c>; any other value is never null),
        /// then each property, read through its getter once, matches its pattern. An array's <c>Length</c> is <c>ldlen</c>, as C# reads it.</summary>
        public Unit Visit(PropertyPattern n)
        {
            if (EmitBodyChecker.NullableValue(type) is { } held)
            {
                if (!n.Subpatterns.IsEmpty) throw new IlModelException($"a property pattern with subpatterns over the Nullable {EmitTypeText.Format(type)}");
                HasValue(held, IlOp.Brfalse);
                return default;
            }
            bool value = e.IsValueType(type);
            if (!value)
            {
                Il.Emit(IlOp.Ldloc, subject);
                Il.Branch(IlOp.Brfalse, fail);
            }
            foreach (PropertySubpattern sub in n.Subpatterns)
            {
                MethodRef getter = sub.Property.Getter ?? throw new IlModelException($"the property {sub.Property.Name} of a property pattern has no getter");
                if (type is ArrayType && sub.Property.Name == "Length")
                {
                    Il.Emit(IlOp.Ldloc, subject);
                    Il.Emit(IlOp.Ldlen);
                    Il.Emit(IlOp.Conv_I4);
                }
                else
                {
                    Il.Emit(value ? IlOp.Ldloca : IlOp.Ldloc, subject);
                    Il.Emit(value ? IlOp.Call : IlOp.Callvirt, e._refs.Method(getter));
                }
                IlLocal property = Il.DeclareLocal(e._refs.Type(sub.Property.Type));
                Il.Emit(IlOp.Stloc, property);
                sub.Pattern.Accept(new PatternTest(e, property, sub.Property.Type, fail));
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
        StoreTop(n.Designation!);
    }

    public Unit Visit(NullConditionalGet n) => throw Unprinted(n);

    /// <summary>A lambda: a method the printer adds to the type that holds the body (<see cref="IlLambdaHost"/>), made a delegate by <c>ldftn</c> and the delegate's constructor
    /// (ECMA-335 II.14.6). A static lambda's delegate is made once and cached in a static field, as C# caches it.</summary>
    public Unit Visit(Lambda n)
    {
        IlEnvironment? frame = ReachedFrame(n);
        if (n.EnvironmentId is { } id)
        {
            if (!TryEnvironment(id, out IlEnvironment? environment)) throw new IlModelException($"a lambda of closure environment {id}, which is not in scope");
            if (frame is not null && !Encloses(frame, environment))
                throw new IlModelException($"a lambda of closure environment {id} reaches the local functions' frame, which its environment does not hold");
            _lambdas.Emit(_il, n, environment, () => PushEnvironment(id));
        }
        // a lambda that calls a local function or reads a local one captures is a method of the functions' class frame, which its delegate holds
        else if (frame is not null) _lambdas.Emit(_il, n, frame, () => PushEnvironment(frame.Id));
        else _lambdas.Emit(_il, n, !n.IsStatic && EmitWalk.Find<ThisPlace>(n.Body).Count > 0 ? PushThis : null);
        return default;
    }

    /// <summary>The environment of the class frame <paramref name="lambda"/> reaches (<see cref="LocalFunctionFrames.Frame.Reaches"/>): this body's functions', or the one a lambda
    /// this body is reaches through its environment; null when it reaches none.</summary>
    private IlEnvironment? ReachedFrame(Lambda lambda)
    {
        if (_layout is { } own && own.Frame.Reaches(lambda))
            return own.Environment ?? throw new IlModelException("a lambda reaches a frame the local functions take by reference");
        return _outerLayout is { Environment: { } outer } layout && layout.Frame.Reaches(lambda) ? outer : null;
    }

    /// <summary>Whether <paramref name="outer"/> is <paramref name="environment"/> or one along its chain of enclosing environments.</summary>
    private static bool Encloses(IlEnvironment outer, IlEnvironment environment)
    {
        for (IlEnvironment? e = environment; e is not null; e = e.Enclosing)
            if (e.Id == outer.Id) return true;
        return false;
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

    // ── places ───────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Push the value at <paramref name="place"/>.</summary>
    private void LoadFrom(EmitPlace place)
    {
        switch (place)
        {
            case LocalPlace l when Held(l.Local) is { } held:
                PushFrame(held.Layout);
                _il.Emit(IlOp.Ldfld, held.Field);
                return;
            case LocalPlace l:
                _il.Emit(IlOp.Ldloc, LocalOf(l.Local));
                return;
            case ParamPlace or EnclosingParamPlace when HeldParameter(place) is { } held:
                FrameAddress();
                _il.Emit(IlOp.Ldfld, held);
                return;
            case ParamPlace p:
                _il.EmitArgument(IlOp.Ldarg, Argument(p));
                if (IsByRef(p)) LoadIndirect(p.Type);
                return;
            case ThisPlace t:
                PushThis();
                if (IsValueType(t.SelfType)) _il.Emit(IlOp.Ldobj, _refs.Type(t.SelfType));
                return;
            case CapturedPlace c:
                PushEnvironment(c.EnvironmentId);
                _il.Emit(IlOp.Ldfld, CapturedField(c));
                return;
            case FieldPlace { Instance: null } f:
                _il.Emit(IlOp.Ldsfld, _refs.Field(f.Field));
                return;
            case FieldPlace f:
                Instance(f.Instance!);
                _il.Emit(IlOp.Ldfld, _refs.Field(f.Field));
                return;
            case ElementPlace e:
                Emit(e.Array);
                Emit(e.Index);
                LoadElement(e.Type);
                return;
            case DerefPlace d:
                Emit(d.ByRef);
                LoadIndirect(d.Type);
                return;
            default:
                throw new IlModelException($"the IL emitter reads no {place.GetType().Name}");
        }
    }

    /// <summary>Push the address of <paramref name="place"/>.</summary>
    private void AddressOfPlace(EmitPlace place)
    {
        switch (place)
        {
            case LocalPlace l when Held(l.Local) is { } held:
                PushFrame(held.Layout);
                _il.Emit(IlOp.Ldflda, held.Field);
                return;
            case LocalPlace l:
                _il.Emit(IlOp.Ldloca, LocalOf(l.Local));
                return;
            case ParamPlace or EnclosingParamPlace when HeldParameter(place) is { } held:
                FrameAddress();
                _il.Emit(IlOp.Ldflda, held);
                return;
            case ParamPlace p:
                _il.EmitArgument(IsByRef(p) ? IlOp.Ldarg : IlOp.Ldarga, Argument(p));
                return;
            case ThisPlace t:
                if (!IsValueType(t.SelfType)) throw new IlModelException("the address of `this` of a class");
                _il.EmitArgument(IlOp.Ldarg, 0);
                return;
            case CapturedPlace c:
                PushEnvironment(c.EnvironmentId);
                _il.Emit(IlOp.Ldflda, CapturedField(c));
                return;
            case FieldPlace { Instance: null } f:
                _il.Emit(IlOp.Ldsflda, _refs.Field(f.Field));
                return;
            case FieldPlace f:
                Instance(f.Instance!);
                _il.Emit(IlOp.Ldflda, _refs.Field(f.Field));
                return;
            case ElementPlace e:
                Emit(e.Array);
                Emit(e.Index);
                _il.Emit(IlOp.Ldelema, _refs.Type(e.Type));
                return;
            case DerefPlace d:
                Emit(d.ByRef);
                return;
            case ValuePlace v:
                // the temporary C# makes for a struct value whose member is accessed (kb/Work PB6907): the value, stored and addressed
                Emit(v.Value);
                var temporary = _il.DeclareLocal(_refs.Type(v.Type));
                _il.Emit(IlOp.Stloc, temporary);
                _il.Emit(IlOp.Ldloca, temporary);
                return;
            default:
                throw new IlModelException($"the IL emitter takes the address of no {place.GetType().Name}");
        }
    }

    /// <summary>Store <paramref name="value"/> at <paramref name="place"/>; with <paramref name="keep"/> the value stored stays on the stack (an assignment expression).</summary>
    private void StoreTo(EmitPlace place, EmitExpr value, bool keep)
    {
        IlLocal? kept = null;
        void Value()
        {
            Emit(value);
            if (!keep) return;
            _il.Emit(IlOp.Dup);
            kept = _il.DeclareLocal(_refs.Type(place.Type));
            _il.Emit(IlOp.Stloc, kept);
        }
        switch (place)
        {
            case LocalPlace l when Held(l.Local) is { } held:
                PushFrame(held.Layout);
                Value();
                _il.Emit(IlOp.Stfld, held.Field);
                break;
            case LocalPlace l:
                Value();
                _il.Emit(IlOp.Stloc, LocalOf(l.Local));
                break;
            case ParamPlace or EnclosingParamPlace when HeldParameter(place) is { } held:
                FrameAddress();
                Value();
                _il.Emit(IlOp.Stfld, held);
                break;
            case ParamPlace p when IsByRef(p):
                _il.EmitArgument(IlOp.Ldarg, Argument(p));
                Value();
                StoreIndirect(p.Type);
                break;
            case ParamPlace p:
                Value();
                _il.EmitArgument(IlOp.Starg, Argument(p));
                break;
            case ThisPlace t:
                if (!IsValueType(t.SelfType)) throw new IlModelException("a store to `this` of a class");
                _il.EmitArgument(IlOp.Ldarg, 0);
                Value();
                _il.Emit(IlOp.Stobj, _refs.Type(t.SelfType));
                break;
            case CapturedPlace c:
                PushEnvironment(c.EnvironmentId);
                Value();
                _il.Emit(IlOp.Stfld, CapturedField(c));
                break;
            case FieldPlace { Instance: null } f:
                Value();
                _il.Emit(IlOp.Stsfld, _refs.Field(f.Field));
                break;
            case FieldPlace f:
                Instance(f.Instance!);
                Value();
                _il.Emit(IlOp.Stfld, _refs.Field(f.Field));
                break;
            case ElementPlace e:
                Emit(e.Array);
                Emit(e.Index);
                Value();
                StoreElement(e.Type);
                break;
            case DerefPlace d:
                Emit(d.ByRef);
                Value();
                StoreIndirect(d.Type);
                break;
            default:
                throw new IlModelException($"the IL emitter stores to no {place.GetType().Name}");
        }
        if (kept is not null) _il.Emit(IlOp.Ldloc, kept);
    }

    /// <summary>Push the instance a field is read through: its address when it is a struct (a field of a struct is reached through the struct's storage, never a copy, so a
    /// store lands in it), its reference otherwise.</summary>
    private void Instance(EmitExpr instance)
    {
        if (IsValueType(instance.Type)) EmitAddress(instance);
        else Emit(instance);
    }

    /// <summary>Push the address of the value <paramref name="expression"/> denotes: of its place when it reads one, else of a temporary holding it.</summary>
    private void EmitAddress(EmitExpr expression)
    {
        switch (expression)
        {
            case Load load:
                AddressOfPlace(load.Place);
                return;
            case AddressOf:
                Emit(expression);
                return;
            case var _ when expression.Type is ByRefType:
                Emit(expression);
                return;
            default:
                IlLocal temp = _il.DeclareLocal(_refs.Type(expression.Type));
                Emit(expression);
                _il.Emit(IlOp.Stloc, temp);
                _il.Emit(IlOp.Ldloca, temp);
                return;
        }
    }

    private void LoadIndirect(EmitType type) => Typed(IndirectOp(type, load: true), IlOp.Ldobj, type);

    private void StoreIndirect(EmitType type) => Typed(IndirectOp(type, load: false), IlOp.Stobj, type);

    private void LoadElement(EmitType type) => Typed(ElementOp(type, load: true), IlOp.Ldelem, type);

    private void StoreElement(EmitType type) => Typed(ElementOp(type, load: false), IlOp.Stelem, type);

    /// <summary>The typed form <paramref name="op"/> when the type has one, else <paramref name="generic"/> with the type as its operand.</summary>
    private void Typed(IlOp? op, IlOp generic, EmitType type)
    {
        if (op is { } typed) _il.Emit(typed);
        else _il.Emit(generic, _refs.Type(type));
    }

    /// <summary>The typed <c>ldind.*</c>/<c>stind.*</c> for a primitive or a reference (ECMA-335 III.3.42, III.3.62); null for a struct, which takes <c>ldobj</c>/<c>stobj</c>.</summary>
    private IlOp? IndirectOp(EmitType type, bool load) => WidthOf(type) is { } width ? load ? s_indirect[(int)width].Load : s_indirect[(int)width].Store : null;

    /// <summary>The typed <c>ldelem.*</c>/<c>stelem.*</c> (ECMA-335 III.4.7, III.4.26); null for a struct, which takes <c>ldelem</c>/<c>stelem</c> with its type.</summary>
    private IlOp? ElementOp(EmitType type, bool load) => WidthOf(type) is { } width ? load ? s_element[(int)width].Load : s_element[(int)width].Store : null;

    /// <summary>The width class a typed indirect or element instruction names for a value of a type (ECMA-335 III.1.1.1: a value narrower than 4 bytes loads sign- or
    /// zero-extended by its signedness, and stores truncated, so signed and unsigned share one store); null for a struct.</summary>
    private enum Width { I1, U1, I2, U2, I4, U4, I8, R4, R8, Ref }

    /// <summary>The width class of <paramref name="type"/>: a primitive's own (<c>bool</c> is an unsigned byte, <c>char</c> an unsigned 2-byte value, and an 8-byte integer has one
    /// form for both signs), <see cref="Width.Ref"/> for any reference, null for a struct.</summary>
    private Width? WidthOf(EmitType type) => type is PrimitiveType p ? p.Kind switch
    {
        Primitive.Boolean or Primitive.Byte => Width.U1,
        Primitive.SByte => Width.I1,
        Primitive.Int16 => Width.I2,
        Primitive.UInt16 or Primitive.Char => Width.U2,
        Primitive.Int32 => Width.I4,
        Primitive.UInt32 => Width.U4,
        Primitive.Int64 or Primitive.UInt64 => Width.I8,
        Primitive.Single => Width.R4,
        Primitive.Double => Width.R8,
        Primitive.String or Primitive.Object => Width.Ref,
        _ => null,
    } : _refs.Type(type).IsValueType ? null : Width.Ref;

    /// <summary>The <c>ldind.*</c> and <c>stind.*</c> of each width class, in <see cref="Width"/> order.</summary>
    private static readonly (IlOp Load, IlOp Store)[] s_indirect =
    [
        (IlOp.Ldind_I1, IlOp.Stind_I1), (IlOp.Ldind_U1, IlOp.Stind_I1), (IlOp.Ldind_I2, IlOp.Stind_I2), (IlOp.Ldind_U2, IlOp.Stind_I2), (IlOp.Ldind_I4, IlOp.Stind_I4),
        (IlOp.Ldind_U4, IlOp.Stind_I4), (IlOp.Ldind_I8, IlOp.Stind_I8), (IlOp.Ldind_R4, IlOp.Stind_R4), (IlOp.Ldind_R8, IlOp.Stind_R8), (IlOp.Ldind_Ref, IlOp.Stind_Ref),
    ];

    /// <summary>The <c>ldelem.*</c> and <c>stelem.*</c> of each width class, in <see cref="Width"/> order.</summary>
    private static readonly (IlOp Load, IlOp Store)[] s_element =
    [
        (IlOp.Ldelem_I1, IlOp.Stelem_I1), (IlOp.Ldelem_U1, IlOp.Stelem_I1), (IlOp.Ldelem_I2, IlOp.Stelem_I2), (IlOp.Ldelem_U2, IlOp.Stelem_I2), (IlOp.Ldelem_I4, IlOp.Stelem_I4),
        (IlOp.Ldelem_U4, IlOp.Stelem_I4), (IlOp.Ldelem_I8, IlOp.Stelem_I8), (IlOp.Ldelem_R4, IlOp.Stelem_R4), (IlOp.Ldelem_R8, IlOp.Stelem_R8), (IlOp.Ldelem_Ref, IlOp.Stelem_Ref),
    ];

    private int Argument(ParamPlace p)
    {
        Parameter(p);
        return p.Index + (_isStatic ? 0 : 1);
    }

    private bool IsByRef(ParamPlace p) => Parameter(p).RefKind != EmitRefKind.None;

    /// <summary>The parameter of this body <paramref name="p"/> names, by its index and its name: another name is another function's parameter, which only a closure environment reaches
    /// (<see cref="LocalOf"/>).</summary>
    private ParameterDecl Parameter(ParamPlace p) =>
        p.Index < _parameters.Length && _parameters[p.Index] is var parameter && parameter.Name == p.Name ? parameter
            : throw new IlModelException($"the parameter '{p.Name}' at {p.Index} is named in a body that does not declare it");

    private bool IsValueType(EmitType type) => type is not ByRefType && _refs.Type(type).IsValueType;

    /// <summary>The IL local of <paramref name="local"/>, made where the tree declares it.</summary>
    private IlLocal DeclareLocal(Local local)
    {
        if (!_locals.TryGetValue(local.Id, out IlLocal? made))
            _locals.Add(local.Id, made = _il.DeclareLocal(_refs.Type(local.Type), local.Name));
        return made;
    }

    /// <summary>⛔ THE IL LOCAL OF A LOCAL THIS BODY DECLARES. A body that names one it does not declare names a variable of another method (a lambda's of the method it is made in, which
    /// <see cref="Closures"/> converts before any back end reads the tree), and a local made for it here would be one nothing stores: refused, in the product as in a test host.</summary>
    private IlLocal LocalOf(Local local) =>
        _locals.TryGetValue(local.Id, out IlLocal? made) ? made : throw new IlModelException($"the local '{local.Name}' is named in a body that does not declare it");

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
