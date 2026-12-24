// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The per-body half of <see cref="EmitTreeChecker"/> (kb/Work PB6848): types, places, branch targets and definite assignment over ONE method body, a unit's statements or a
/// lambda's body (which is its own body: a label and a local do not cross it). It is exhaustive by construction: it is a visitor over the generated statement, expression and place
/// roots, so a node kind added to the tree fails to compile here until the checker has an arm for it.
/// </summary>
internal sealed class EmitBodyChecker : IEmitStmtVisitor<EmitBodyChecker.Unit>, IEmitExprVisitor<EmitType>, IEmitPlaceVisitor<EmitType>, IMemberInitVisitor<EmitBodyChecker.Unit>
{
    /// <summary>The result of a statement's visit, which has none.</summary>
    internal readonly record struct Unit;

    /// <summary>The locals definitely assigned at a point; <see cref="Dead"/> after a jump, a return or a throw (where every local counts as assigned).</summary>
    private sealed class Flow
    {
        public HashSet<int> Assigned = [];
        public bool Dead;

        public Flow Copy() => new() { Assigned = [.. Assigned], Dead = Dead };

        public static Flow Join(Flow a, Flow b)
        {
            if (a.Dead) return b.Copy();
            if (b.Dead) return a.Copy();
            var joined = a.Copy();
            joined.Assigned.IntersectWith(b.Assigned);
            return joined;
        }
    }

    private readonly DeclaredTypes _types;
    private readonly IReadOnlySet<string> _ooTypes;                   // the object types the module does not declare (EmitModule.OoTypes): references a null test may test (B9)
    private readonly List<EmitTreeFinding> _findings;
    private readonly string _where;
    private readonly string? _selfType;
    private readonly MethodDecl? _method;
    private readonly bool _isLambda;
    private readonly ImmutableArray<ParameterDecl> _parameters;
    private readonly EmitType? _returns;
    private readonly string? _lambdaReturn;                             // a lambda's: its delegate's Invoke return as a signature shape (TypeTextParts.Shape, B4), null when the delegate is unknown

    private readonly HashSet<int> _declared = [];                       // every local declared so far in this body (a second declaration is a defect)
    private readonly List<HashSet<int>> _localScopes = [];              // the locals each open block declares, outermost first (a local ends with its block)
    private readonly Stack<bool> _scopeIsSpace = new();                 // for each open scope of locals, whether it opened a declaration space (B22)
    private readonly DeclarationSpaces _spaces;                         // B22: the names declared in the open declaration spaces, shared with the bodies nested in this one
    private readonly int _enclosingBodySpace;                           // B22: in a local function's body, the declaration space of the enclosing method's body (its parameters')
    private int _bodySpace;                                             // B22: the declaration space of this body, its parameters'
    private readonly HashSet<int> _labelsSeen = [];                     // every label whose position has been passed
    private readonly HashSet<int> _labelsDeclared = [];                 // every label of the body (duplicates)
    private readonly HashSet<string> _labelNames = new(StringComparer.Ordinal);   // every label name of the body (B8: C# names a label, so two of one name are one)
    private readonly Dictionary<Logical, Flow> _assignedWhenTrue = new(ReferenceEqualityComparer.Instance);   // each AND visited, the flow where it is true (WhenTrue)
    private readonly Dictionary<int, Flow> _forward = [];               // the flow into a label from the gotos that precede it
    private readonly List<HashSet<int>> _blockLabels = [];              // the labels of each enclosing block, outermost first
    private readonly Dictionary<int, ImmutableArray<Local>> _environments;   // the closure environments in scope, each its captured variables (shared with the lambdas inside)
    private readonly Dictionary<int, int> _capturedParameters = [];      // B21: a parameter of this body an environment in scope captured, by index, to the environment's id
    private readonly Stack<int> _finallyDepthMarks = new();             // block-label depth at each enclosing finally entry
    private readonly Stack<bool> _handlers = new();                     // the enclosing handler bodies, innermost on top: true a catch, false a finally (B6)
    private Flow _flow = new();

    // ⛔ THE LOCAL FUNCTIONS (kb/Work PB6907, rule B15): each open block's declarations, outermost first, shared by reference with the bodies of the local functions and lambdas
    // inside (a call may name a function an enclosing block declares, before or after the call); the function whose body this checker checks, if any; the enclosing body's
    // locals its body may read; and this body's calls, held to definite assignment of what each callee reads once every body of the declaring blocks has been checked
    private readonly List<Dictionary<int, LocalFunctionInfo>> _functionScopes;
    private readonly LocalFunctionInfo? _inFunction;
    private readonly HashSet<int> _capturable;
    private readonly ImmutableArray<ParameterDecl> _enclosingParameters;   // in a local function's body: the enclosing method's parameters (B19)
    private readonly List<(LocalFunctionCall Call, LocalFunctionInfo Callee, HashSet<int> Assigned)> _calls = [];

    /// <summary>A local function in scope (rule B15): its declaration, the enclosing locals its body reads and the local functions its body calls.</summary>
    private sealed class LocalFunctionInfo(LocalFunctionDecl decl)
    {
        public LocalFunctionDecl Decl { get; } = decl;
        public Dictionary<int, string> Reads { get; } = [];   // by id, with the local's name
        public HashSet<LocalFunctionInfo> Calls { get; } = [];
    }
    private StatementSpan? _span;
    private EmitFamily _family;
    private EmitExpr? _throwSite;                                       // the throw expression that stands where C# admits one (a conditional's arm, the right of ??)
    private EmitExpr? _target;                                          // the value now checked at a typed target, the one place an implicit conversion may stand (B2)

    public EmitBodyChecker(DeclaredTypes types, List<EmitTreeFinding> findings, string where, string? selfType, MethodDecl? method, IReadOnlySet<string>? ooTypes = null)
        : this(types, findings, where, selfType, method, isLambda: false, method?.Parameters ?? [], method?.Return, [], ooTypes: ooTypes) { }

    private EmitBodyChecker(DeclaredTypes types, List<EmitTreeFinding> findings, string where, string? selfType, MethodDecl? method, bool isLambda,
        ImmutableArray<ParameterDecl> parameters, EmitType? returns, Dictionary<int, ImmutableArray<Local>> environments, string? lambdaReturn = null,
        IReadOnlySet<string>? ooTypes = null, List<Dictionary<int, LocalFunctionInfo>>? functionScopes = null, LocalFunctionInfo? inFunction = null,
        HashSet<int>? capturable = null, ImmutableArray<ParameterDecl> enclosingParameters = default, DeclarationSpaces? spaces = null, int enclosingBodySpace = -1)
    {
        (_spaces, _enclosingBodySpace) = (spaces ?? new DeclarationSpaces(), enclosingBodySpace);
        _enclosingParameters = enclosingParameters.IsDefault ? [] : enclosingParameters;
        (_types, _findings, _where, _selfType, _method, _isLambda, _parameters, _returns, _environments, _lambdaReturn) =
            (types, findings, where, selfType, method, isLambda, parameters, returns, environments, lambdaReturn);
        _ooTypes = ooTypes ?? EmptyNames;
        (_functionScopes, _inFunction, _capturable) = (functionScopes ?? [], inFunction, capturable ?? []);
    }

    private static readonly IReadOnlySet<string> EmptyNames = new HashSet<string>(StringComparer.Ordinal);

    /// <summary>⛔ D18 (kb/Work PB6879): check the initializer of <paramref name="field"/>, made by a checker that has no method (so no <c>this</c>, parameter or local): its value is
    /// the field's type at a typed target, where an implicit conversion may stand (B2), as a local's initializer.</summary>
    public void CheckInitializer(FieldDecl field, EmitExpr initializer)
    {
        OpenScope();
        _family = field.Origin;
        Same(field, TargetValue(initializer), field.Type, $"the initializer of field '{field.Name}'");
        CloseScope();
    }

    /// <summary>Check <paramref name="body"/> as this checker's whole body.</summary>
    public void CheckBody(EmitStmt body)
    {
        OpenScope(function: true);     // the body's own scope, for a body that is not a block
        _bodySpace = _spaces.Current;
        for (int i = 0; i < _parameters.Length; i++) DeclareName(body, _parameters[i].Name, DeclarationSpaces.ParameterIdentity(_bodySpace, i), "parameter");
        Statement(body);
        CloseScope();
        if (!_isLambda) OutAssigned(body, "the end of the body");
        CallsAssigned();
    }

    /// <summary>⛔ B15 (kb/Work PB6907; C# CS0165): every local of this body a called local function reads, directly or through the local functions it calls, is definitely
    /// assigned at the call. Asked when the body is done, so every function's body, declared before or after its calls, has been read; a call inside a local function's body is
    /// an edge of the caller (<see cref="LocalFunctionInfo.Calls"/>) instead, the obligation of its own callers.</summary>
    private void CallsAssigned()
    {
        foreach (var (call, callee, assigned) in _calls)
        {
            var reads = new Dictionary<int, string>();
            var seen = new HashSet<LocalFunctionInfo>();
            var pending = new Stack<LocalFunctionInfo>([callee]);
            while (pending.TryPop(out var function))
                if (seen.Add(function))
                {
                    foreach (var (id, name) in function.Reads) reads.TryAdd(id, name);
                    foreach (var next in function.Calls) pending.Push(next);
                }
            foreach (var (id, name) in reads.Where(r => _declared.Contains(r.Key) && !assigned.Contains(r.Key)).OrderBy(r => r.Key))
                Report(call, $"B15: the local function '{callee.Decl.Function.Name}' is called where the local '{name}' it reads is not definitely assigned");
        }
    }

    /// <summary>The flow id of the variable an <c>out</c> parameter names (kb/Work PB6912): a local's id is never negative, so parameter <c>i</c> is <c>-1 - i</c>.</summary>
    private static int OutParameterId(int index) => -1 - index;

    /// <summary>The flow id of the variable <paramref name="place"/> names when the checker holds it to definite assignment: a local, a captured variable, or a method's
    /// <c>out</c> parameter; null for every other place.</summary>
    private int? AssignedId(EmitPlace place) => place switch
    {
        LocalPlace local => local.Local.Id,
        CapturedPlace captured => captured.Variable.Id,
        ParamPlace param when !_isLambda && param.Index >= 0 && param.Index < _parameters.Length && _parameters[param.Index].RefKind == EmitRefKind.Out => OutParameterId(param.Index),
        _ => null,
    };

    /// <summary>⛔ AN OUT PARAMETER IS ASSIGNED WHEN THE METHOD RETURNS (C# CS0177; kb/Work PB6912): at a <c>return</c>, and where a body of no return value falls off its end,
    /// every <c>out</c> parameter is definitely assigned, as the caller reads it next.</summary>
    private void OutAssigned(EmitNode at, string where)
    {
        if (_flow.Dead) return;
        for (int i = 0; i < _parameters.Length; i++)
            if (_parameters[i].RefKind == EmitRefKind.Out && !_flow.Assigned.Contains(OutParameterId(i)))
                Report(at, $"the out parameter '{_parameters[i].Name}' is not definitely assigned at {where}");
    }

    private void Report(EmitNode node, string message) => _findings.Add(new(node.Origin, _span, _where, message));

    private static string T(EmitType type) => EmitTypeText.Format(type);

    // ── statements ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private void Statement(EmitStmt statement)
    {
        var (family, span) = (_family, _span);
        _family = statement.Origin;
        statement.Accept(this);
        (_family, _span) = (family, span);
    }

    /// <param name="declarationSpace">Whether the block is a declaration space of its own (B22): false for a block the C# printer writes among the enclosing block's statements.</param>
    private void BlockBody(Block block, bool declarationSpace = true)
    {
        var here = new HashSet<int>();
        foreach (var statement in block.Statements)
            if (statement is Label label)
            {
                if (!_labelsDeclared.Add(label.Target.Id)) Report(label, $"label '{label.Target.Name}' is declared twice in this body");
                // B8 (kb/Work PB6906): the C# printer writes a label by its name, so the name is an identifier and no other label of the body has it (CS0140 in one block, CS0158 nested)
                else if (!_labelNames.Add(label.Target.Name)) Report(label, $"B8: two labels of this body are named '{label.Target.Name}'");
                if (!EmitDeclarationChecker.IsIdentifier(label.Target.Name)) Report(label, $"B8: the label name '{label.Target.Name}' is no C# identifier");
                here.Add(label.Target.Id);
            }
        // a local function is in scope in the whole block that declares it, so a call may precede it (B15)
        var functions = new Dictionary<int, LocalFunctionInfo>();
        var functionNames = new HashSet<string>(StringComparer.Ordinal);
        foreach (var declaration in block.Statements.OfType<LocalFunctionDecl>())
        {
            if (!functions.TryAdd(declaration.Function.Id, new LocalFunctionInfo(declaration)))
                Report(declaration, $"B15: the local function '{declaration.Function.Name}' is declared twice");
            else if (!functionNames.Add(declaration.Function.Name)) Report(declaration, $"B15: two local functions of one block are named '{declaration.Function.Name}'");
            if (!EmitDeclarationChecker.IsIdentifier(declaration.Function.Name)) Report(declaration, $"B15: the local function name '{declaration.Function.Name}' is no C# identifier");
        }
        _functionScopes.Add(functions);
        _blockLabels.Add(here);
        OpenScope(declarationSpace);
        foreach (var statement in block.Statements) Statement(statement);
        CloseScope();
        _blockLabels.RemoveAt(_blockLabels.Count - 1);
        _functionScopes.RemoveAt(_functionScopes.Count - 1);
    }

    /// <summary>The local function <paramref name="function"/> names, from the innermost open block that declares it, or null.</summary>
    private LocalFunctionInfo? FunctionInScope(LocalFunction function)
    {
        for (int i = _functionScopes.Count - 1; i >= 0; i--)
            if (_functionScopes[i].TryGetValue(function.Id, out var info)) return info;
        return null;
    }

    /// <summary>⛔ B15 (kb/Work PB6907): a local function's body is checked as a body of its own: its parameters are the ones a <see cref="ParamPlace"/> names, its returns are
    /// of its return type, its labels are its own (a goto leaves no function, CS0159), and it reads the enclosing body's locals declared before it (CS0841 after), which
    /// count as assigned inside it: C# holds each to definite assignment at the calls (<see cref="CallsAssigned"/>). It has an instance where the enclosing body has one.</summary>
    Unit IEmitStmtVisitor<Unit>.Visit(LocalFunctionDecl n)
    {
        var info = FunctionInScope(n.Function);
        EmitDeclarationChecker.Parameters(_types, n.Parameters, _findings, _where + $" (local function {n.Function.Name})");
        var capturable = new HashSet<int>(_capturable);
        foreach (var scope in _localScopes) capturable.UnionWith(scope);
        var body = new EmitBodyChecker(_types, _findings, _where + $" (local function {n.Function.Name})", _selfType, _method, isLambda: false, n.Parameters, n.Function.Return,
            _environments, ooTypes: _ooTypes, functionScopes: _functionScopes, inFunction: info, capturable: capturable, enclosingParameters: _parameters, spaces: _spaces, enclosingBodySpace: _bodySpace);
        // a captured variable of an environment in scope is read by the function as the lambda reads it: definitely assigned where the function is declared (its calls follow)
        foreach (var captures in _environments.Values)
            foreach (var field in captures.Where(f => _flow.Dead || _flow.Assigned.Contains(f.Id))) body._flow.Assigned.Add(field.Id);
        body.CheckBody(n.Body);
        return default;
    }

    /// <summary>Whether <paramref name="local"/> is declared by an open block.</summary>
    private bool InScope(Local local) => _localScopes.Exists(scope => scope.Contains(local.Id));

    /// <summary>Open a scope of locals; <paramref name="declarationSpace"/> says whether it is a declaration space of its own as well (B22, <see cref="DeclarationSpaces"/>).</summary>
    private void OpenScope(bool declarationSpace = true, bool function = false)
    {
        _localScopes.Add([]);
        _scopeIsSpace.Push(declarationSpace);
        if (declarationSpace) _spaces.Open(function);
    }

    /// <summary>Close the innermost open scope of locals, and its declaration space if it opened one.</summary>
    private void CloseScope()
    {
        _localScopes.RemoveAt(_localScopes.Count - 1);
        if (_scopeIsSpace.Pop()) _spaces.Close();
    }

    /// <summary>⛔ B22: declare the variable <paramref name="name"/> (a <paramref name="kind"/> of <paramref name="identity"/>) in the innermost open declaration space; a variable of
    /// that name whose scope overlaps its own is refused at <paramref name="at"/>.</summary>
    private void DeclareName(EmitNode at, string name, string identity, string kind)
    {
        if (_spaces.Declare(name, identity, $"{kind} '{name}'") is { } broken) Report(at, broken);
    }

    /// <summary>⛔ B22: declare the local <paramref name="local"/> (a <paramref name="kind"/>) in the innermost open declaration space.</summary>
    private void DeclareName(EmitNode at, Local local, string kind) => DeclareName(at, local.Name, _spaces.IdentityOf(local), kind);

    /// <summary>⛔ B22: the variable <paramref name="name"/> of <paramref name="identity"/> is named at <paramref name="at"/>; the name in scope there is that variable's.</summary>
    private void NameUse(EmitNode at, string name, string identity, string kind)
    {
        if (_spaces.Name(name, identity, $"{kind} '{name}'") is { } broken) Report(at, broken);
    }

    Unit IEmitStmtVisitor<Unit>.Visit(Block n) { BlockBody(n); return default; }

    Unit IEmitStmtVisitor<Unit>.Visit(LocalDecl n)
    {
        if (!_declared.Add(n.Local.Id)) Report(n, $"local '{n.Local.Name}' is declared twice");
        _localScopes[^1].Add(n.Local.Id);
        DeclareName(n, n.Local, "local");
        if (n.Init is { } init)
        {
            Same(n, TargetValue(init), n.Local.Type, $"the initializer of local '{n.Local.Name}'");
            _flow.Assigned.Add(n.Local.Id);
        }
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(ExprStmt n)
    {
        StatementExpression(n.Expr, "an expression statement");
        TypeArguments(n.Expr, n.Expr.Accept(this));
        return default;
    }

    /// <summary>⛔ B11: C# admits as a statement, and as a <c>for</c>'s step, only an assignment, a call, an increment or decrement, an <c>await</c> and an object
    /// creation (CS0201 otherwise). The tree's nodes that print as one: a <see cref="Store"/>, a <see cref="Call"/> of an ordinary method or a property's setter (a getter prints
    /// as the bare property, an operator as an operator), a <see cref="LocalFunctionCall"/>, a <see cref="New"/> and an <see cref="ObjectInit"/>.
    /// The tree has no increment, decrement or await node.</summary>
    private void StatementExpression(EmitExpr expr, string where)
    {
        bool admitted = expr switch
        {
            Store or New or ObjectInit or LocalFunctionCall or PostIncrement or IndexerCompound => true,
            Call call => call.Target.Definition.Role is MethodRole.Ordinary or MethodRole.Setter,
            _ => false,
        };
        if (!admitted) Report(expr, $"B11: {expr.GetType().Name} stands as {where}, where C# admits only an assignment, a call, an increment or decrement, an await or an object creation");
    }

    Unit IEmitStmtVisitor<Unit>.Visit(If n)
    {
        Boolean(n, Value(n.Condition), "an if's condition");
        var entry = _flow.Copy();
        WhenTrue(n.Condition);
        BlockBody(n.Then);
        var afterThen = _flow;
        _flow = entry;
        if (n.Else is { } otherwise) BlockBody(otherwise);
        _flow = Flow.Join(afterThen, _flow);
        return default;
    }

    /// <summary>A <c>while</c>: a local its condition declares (<see cref="AddressOf.Declares"/>) is in scope in the condition and the body only (ECMA-334 §7.7.1).</summary>
    Unit IEmitStmtVisitor<Unit>.Visit(While n)
    {
        OpenScope();
        Boolean(n, Value(n.Condition), "a while's condition");
        var exit = _flow.Copy();
        WhenTrue(n.Condition);
        BlockBody(n.Body);
        _flow = exit;
        CloseScope();
        return default;
    }

    /// <summary>A <c>for</c> (kb/Work PB6912): its variable is in scope in the condition, the step and the body only; what the body or the step assigns may not have run when the
    /// loop exits, which happens only where the condition fails. Its declaration is one C# declaration: at least one variable, every one of one type (C# states the type
    /// once, <c>for (long v = 1, n = …; …)</c>).</summary>
    Unit IEmitStmtVisitor<Unit>.Visit(For n)
    {
        OpenScope();
        if (n.Init.IsEmpty) Report(n, "a for declares no variable");
        else if (n.Init.FirstOrDefault(d => !EmitTypeText.Same(d.Local.Type, n.Init[0].Local.Type)) is { } other)
            Report(n, $"a for's variable '{other.Local.Name}' is a {EmitTypeText.Format(other.Local.Type)} where its declaration states {EmitTypeText.Format(n.Init[0].Local.Type)}");
        foreach (var init in n.Init) Statement(init);
        // a for whose variables a lambda captures opens their environment at its entry (For.Environment): inside it they are read through CapturedPlace
        if (n.Environment is { } environment && !_environments.TryAdd(environment, [.. n.Init.Select(d => d.Local)])) Report(n, $"closure environment {environment} is declared twice");
        Boolean(n, Value(n.Condition), "a for's condition");
        var exit = _flow.Copy();
        BlockBody(n.Body);
        StatementExpression(n.Step, "a for's step");
        TypeArguments(n.Step, n.Step.Accept(this));       // a statement expression may be void: not a value
        _flow = exit;
        if (n.Environment is { } opened) _environments.Remove(opened);
        CloseScope();
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(DoWhile n)
    {
        BlockBody(n.Body);
        Boolean(n, Value(n.Condition), "a do-while's condition");
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(Loop n)
    {
        BlockBody(n.Body);
        _flow = new Flow { Dead = true };       // it ends only by a jump, a return or a throw
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(Switch n)
    {
        Same(n, Value(n.Value), new PrimitiveType(Primitive.Int32), "a switch's value");
        // B7 (kb/Work PB6906): every section is reached by a case value of its own (C# prints a section by its labels), and no value names two sections (CS0152)
        var seen = new HashSet<int>();
        foreach (var section in n.Sections)
        {
            if (section.Values.IsDefaultOrEmpty) Report(section, "B7: a switch section has no case value");
            foreach (int value in section.Values.IsDefault ? [] : section.Values)
                if (!seen.Add(value)) Report(section, $"B7: case {value} appears in two sections of a switch");
        }
        Sections(n.Sections.Select(s => s.Body), n.Default);
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(StringSwitch n)
    {
        Same(n, Value(n.Value), new PrimitiveType(Primitive.String), "a string switch's value");
        // B7 (kb/Work PB6906): the value is no null literal (CS8119: a switch on null has no type); every section has a case label (CS1513); a constant case is a
        // non-null string (CS0029; the tree's switch is by ordinal equality) and names one section (CS0152); a guard is a bool (CS0029) and no constant expression of C#
        // (ECMA-334 clause 12.23: `true`, `true && true`, `1 == 1`, `"a" == "a"`), since a guard C# folds to true takes every value and it refuses each later case as
        // unreachable (CS8120). Each guard is evaluated in the flow before the switch: a value no earlier label took reaches it.
        if (n.Value is Constant { Value: null }) Report(n, "B7: a string switch's value is the null literal");
        var seen = new HashSet<string>(StringComparer.Ordinal);
        foreach (var section in n.Sections)
        {
            if (section.Cases.IsDefaultOrEmpty) Report(section, "B7: a switch section has no case value");
            foreach (var label in section.Cases.IsDefault ? [] : section.Cases)
                switch (label)
                {
                    case ConstantCase { Value: var c }:
                        var type = Value(c);
                        if (!EmitTypeText.Is(type, Primitive.String) || c.Value is not string value) Report(label, $"B7: a string switch's case is {(c.Value is null ? "null" : T(type))}, not a string");
                        else if (!seen.Add(value)) Report(label, $"B7: case \"{value}\" appears in two sections of a string switch");
                        break;
                    case GuardCase { Guard: var guard }:
                        if (FoldsToConstant(guard)) Report(label, "B7: a case guard is a constant (a true guard takes every later case, CS8120)");
                        var test = Value(guard);
                        if (!EmitTypeText.Is(test, Primitive.Boolean)) Report(label, $"B7: a case guard is {T(test)}, not a bool");
                        break;
                    default:
                        Report(label, $"B7: a case of kind {label.GetType().Name} the checker has no rule for");
                        break;
                }
        }
        Sections(n.Sections.Select(s => s.Body), n.Default);
        return default;
    }

    /// <summary>Every section starts from the flow after the switch value; control leaves the switch when a section completes, and with no default also when none matches.</summary>
    private void Sections(IEnumerable<Block> bodies, Block? otherwise)
    {
        var entry = _flow.Copy();
        Flow? exit = otherwise is null ? entry.Copy() : null;
        foreach (var body in bodies.Concat(otherwise is null ? [] : [otherwise]))
        {
            _flow = entry.Copy();
            BlockBody(body);
            exit = exit is null ? _flow : Flow.Join(exit, _flow);
        }
        _flow = exit ?? entry;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(Label n)
    {
        _labelsSeen.Add(n.Target.Id);
        if (_forward.Remove(n.Target.Id, out var arriving)) _flow = Flow.Join(_flow, arriving);
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(Goto n)
    {
        int depth = -1;
        for (int i = _blockLabels.Count - 1; i >= 0 && depth < 0; i--)
            if (_blockLabels[i].Contains(n.Target.Id)) depth = i;
        if (depth < 0) Report(n, $"goto '{n.Target.Name}' names no label of an enclosing block of this body");
        else if (_finallyDepthMarks.Count > 0 && depth < _finallyDepthMarks.Peek()) Report(n, $"goto '{n.Target.Name}' leaves a finally block");
        if (!_labelsSeen.Contains(n.Target.Id))
            _forward[n.Target.Id] = _forward.TryGetValue(n.Target.Id, out var earlier) ? Flow.Join(earlier, _flow) : _flow.Copy();
        _flow = new Flow { Dead = true };
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(Return n)
    {
        if (_finallyDepthMarks.Count > 0) Report(n, "a return leaves a finally block");
        if (!_isLambda && _returns is { } returns)
        {
            bool isVoid = EmitTypeText.Is(returns, Primitive.Void);
            if (isVoid && n.Value is not null) Report(n, "a return of a void method has a value");
            else if (!isVoid && n.Value is null) Report(n, $"a return of a method returning {T(returns)} has no value");
            else if (n.Value is { } value)
            {
                Same(n, TargetValue(value), returns, "the returned value");
                if (returns is ByRefType && RefReturnProblem(value) is { } problem) Report(n, $"B12: {problem}");
            }
        }
        else if (n.Value is { } lambdaValue)
        {
            var type = Value(lambdaValue);
            // B4: a lambda's value is of its delegate's return type, by the runtime's metadata
            if (_isLambda && _lambdaReturn is { } expected)
            {
                if (expected == "void") Report(n, "B4: a lambda of a void delegate returns a value");
                else if (EmitTypeText.Format(type, TypeTextParts.Shape) != expected) Report(n, $"B4: the lambda's returned value is {T(type)}, its delegate returns {expected}");
            }
        }
        else if (_isLambda && _lambdaReturn is { } expected && expected != "void") Report(n, $"B4: a lambda of a delegate returning {expected} returns no value");
        if (!_isLambda) OutAssigned(n, "a return");
        _flow = new Flow { Dead = true };
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(Throw n)
    {
        Value(n.Exception);
        _flow = new Flow { Dead = true };
        return default;
    }

    /// <summary>B6: <c>throw;</c> stands in a catch body (CS0156; a lambda's body is its own, so a catch around a lambda does not count), and no finally
    /// stands between it and its nearest catch (CS0724).</summary>
    Unit IEmitStmtVisitor<Unit>.Visit(Rethrow n)
    {
        if (_handlers.Count > 0 && !_handlers.Peek()) Report(n, "B6: a rethrow stands in a finally (no catch body is nearer to it)");
        else if (_handlers.Count == 0) Report(n, "B6: a rethrow outside a catch");
        _flow = new Flow { Dead = true };
        return default;
    }

    /// <summary>B6: a try has a catch or a finally (CS1524); each catch type is <c>System.Exception</c> or a class derived from it, by the runtime's
    /// metadata (CS0155); and no catch follows an earlier catch with no filter of its type or a base of it, which would catch everything it does first (CS0160). The catch
    /// variable's type and the filter's are the type rules every value is held to.</summary>
    Unit IEmitStmtVisitor<Unit>.Visit(Try n)
    {
        if (n.Catches.IsDefaultOrEmpty && n.Finally is null) Report(n, "B6: a try with neither a catch nor a finally");
        var classes = new List<(Type Class, bool Filtered)>();
        foreach (var clause in n.Catches.IsDefault ? [] : n.Catches)
        {
            if (RuntimeInterfaceMembers.ExceptionClass(clause.ExceptionType) is not { } caught)
            {
                Report(clause, $"B6: the catch type {T(clause.ExceptionType)} is no class derived from Exception");
                continue;
            }
            if (classes.FirstOrDefault(earlier => !earlier.Filtered && earlier.Class.IsAssignableFrom(caught)) is { Class: { } general })
                Report(clause, $"B6: the catch of {T(clause.ExceptionType)} is unreachable: an earlier catch of {general.FullName} with no filter catches it first");
            classes.Add((caught, clause.Filter is not null));
        }
        var entry = _flow.Copy();
        BlockBody(n.Body);
        var result = _flow;
        foreach (var clause in n.Catches)
        {
            _flow = entry.Copy();
            OpenScope();                   // the catch variable's scope: its filter and its body
            if (clause.Variable is { } variable)
            {
                Same(clause, variable.Type, clause.ExceptionType, $"the variable of a catch of {T(clause.ExceptionType)}");
                if (!_declared.Add(variable.Id)) Report(clause, $"local '{variable.Name}' is declared twice");
                _localScopes[^1].Add(variable.Id);
                DeclareName(clause, variable, "catch variable");
                _flow.Assigned.Add(variable.Id);
            }
            if (clause.Filter is { } filter) Boolean(clause, Value(filter), "a catch filter");
            _handlers.Push(true);
            BlockBody(clause.Body);
            _handlers.Pop();
            CloseScope();
            result = Flow.Join(result, _flow);
        }
        if (n.Finally is { } final)
        {
            _flow = entry.Copy();
            _finallyDepthMarks.Push(_blockLabels.Count);
            _handlers.Push(false);
            BlockBody(final);
            _handlers.Pop();
            _finallyDepthMarks.Pop();
            if (_flow.Dead) result = new Flow { Dead = true };
            else if (!result.Dead) result.Assigned.UnionWith(_flow.Assigned);
        }
        _flow = result;
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(StatementScope n)
    {
        _span = n.Span;
        BlockBody(n.Body, declarationSpace: false);       // a statement's nodes print among the enclosing block's statements (B22)
        return default;
    }

    Unit IEmitStmtVisitor<Unit>.Visit(DisplayClassDecl n)
    {
        if (!_environments.TryAdd(n.Id, [.. n.Fields, .. n.Parameters.Select(p => p.Variable)])) Report(n, $"closure environment {n.Id} is declared twice");
        // ⛔ a captured variable is a variable (kb/Work PB6912): definitely assigned by a store before it is read, as C# holds the local it prints as (CS0165), so the C# printer
        // declares it with no initializer and Roslyn's IL stores nothing the tree does not
        foreach (var field in n.Fields)
        {
            if (!_declared.Add(field.Id)) Report(n, $"captured variable '{field.Name}' is declared twice");
            DeclareName(n, field, "captured variable");
            _flow.Assigned.Remove(field.Id);
        }
        // ⛔ B21: a captured parameter is a parameter of this body, by value, held under its own name and type (C# copies it into the display class at the scope's entry, so it
        // is assigned there); inside the scope it is reached only through the environment
        foreach (var captured in n.Parameters)
        {
            if (!_declared.Add(captured.Variable.Id)) Report(n, $"captured variable '{captured.Variable.Name}' is declared twice");
            _spaces.Alias(captured.Variable, DeclarationSpaces.ParameterIdentity(_bodySpace, captured.Index));
            if (captured.Index < 0 || captured.Index >= _parameters.Length) Report(n, $"B21: the captured parameter {captured.Index} does not exist (the body has {_parameters.Length})");
            else
            {
                var parameter = _parameters[captured.Index];
                Same(n, captured.Variable.Type, parameter.Type, $"B21: the captured parameter {captured.Index}");
                if (captured.Variable.Name != parameter.Name) Report(n, $"B21: the captured parameter {captured.Index} is named '{parameter.Name}', not '{captured.Variable.Name}'");
                if (parameter.RefKind != EmitRefKind.None) Report(n, $"B21: the by-reference parameter '{parameter.Name}' is captured");
                if (!_capturedParameters.TryAdd(captured.Index, n.Id)) Report(n, $"B21: the parameter '{parameter.Name}' is captured twice");
            }
            _flow.Assigned.Add(captured.Variable.Id);
        }
        BlockBody(n.Scope, declarationSpace: false);      // the environment's variables and its scope print among the enclosing block's statements (B22)
        foreach (var captured in n.Parameters)
            if (_capturedParameters.TryGetValue(captured.Index, out int owner) && owner == n.Id) _capturedParameters.Remove(captured.Index);
        _environments.Remove(n.Id);
        return default;
    }

    // ── places ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private EmitType Place(EmitPlace place, bool reading)
    {
        // B22: the name a printer writes for the variable is, where it stands, that variable's
        switch (place)
        {
            case LocalPlace l: NameUse(place, l.Local.Name, _spaces.IdentityOf(l.Local), "local"); break;
            case CapturedPlace c: NameUse(place, c.Variable.Name, _spaces.IdentityOf(c.Variable), "captured variable"); break;
            case ParamPlace p: NameUse(place, p.Name, DeclarationSpaces.ParameterIdentity(_bodySpace, p.Index), "parameter"); break;
            case EnclosingParamPlace e: NameUse(place, e.Name, DeclarationSpaces.ParameterIdentity(_enclosingBodySpace, e.Index), "enclosing method's parameter"); break;
        }
        if (place is CapturedPlace captured)
        {
            var type = place.Accept(this);
            if (reading && !_flow.Dead && !_flow.Assigned.Contains(captured.Variable.Id))
                Report(place, _isLambda ? $"captured variable '{captured.Variable.Name}' is read by a lambda made before it is definitely assigned"
                    : $"captured variable '{captured.Variable.Name}' is read before it is definitely assigned");
            return type;
        }
        if (place is ParamPlace && AssignedId(place) is { } outId)
        {
            var type = place.Accept(this);
            if (reading && !_flow.Dead && !_flow.Assigned.Contains(outId)) Report(place, $"the out parameter '{((ParamPlace)place).Name}' is read before it is definitely assigned");
            return type;
        }
        if (place is LocalPlace local)
        {
            if (!InScope(local.Local) && _capturable.Contains(local.Local.Id))
            {
                // a local of the enclosing body, read or written by a local function's body (B15): its callers owe its definite assignment
                if (reading) _inFunction?.Reads.TryAdd(local.Local.Id, local.Local.Name);
                return local.Type;
            }
            if (!InScope(local.Local) && _inFunction is { } function)
                Report(place, $"B15: the local function '{function.Decl.Function.Name}' uses the local '{local.Local.Name}', which no enclosing block declares before it");
            else if (!InScope(local.Local)) Report(place, $"local '{local.Local.Name}' is used outside the scope that declares it");
            else if (reading && !_flow.Dead && !_flow.Assigned.Contains(local.Local.Id)) Report(place, $"local '{local.Local.Name}' is read before it is definitely assigned");
            return local.Type;
        }
        return place.Accept(this);
    }

    EmitType IEmitPlaceVisitor<EmitType>.Visit(LocalPlace n) => n.Type;

    EmitType IEmitPlaceVisitor<EmitType>.Visit(ParamPlace n)
    {
        if (n.Index < 0 || n.Index >= _parameters.Length) Report(n, $"parameter {n.Index} does not exist (the body has {_parameters.Length})");
        else
        {
            if (_capturedParameters.TryGetValue(n.Index, out int environment))
                Report(n, $"B21: the parameter '{n.Name}' is read where closure environment {environment} holds it, not through that environment");
            Same(n, n.ParameterType, _parameters[n.Index].Type, $"parameter {n.Index}");
            if (n.Name != _parameters[n.Index].Name) Report(n, $"parameter {n.Index} is named '{_parameters[n.Index].Name}', not '{n.Name}'");
        }
        return n.Type;
    }

    /// <summary>⛔ B19: the enclosing method's parameter stands only in the body of one of its local functions (a method names its own as a <see cref="ParamPlace"/>; a lambda reaches
    /// an outer variable through its closure environment), and is the enclosing method's parameter of that index, name and type, passed by value (CS1628: a by-reference
    /// parameter is never captured).</summary>
    EmitType IEmitPlaceVisitor<EmitType>.Visit(EnclosingParamPlace n)
    {
        if (_inFunction is null || _isLambda)
        {
            Report(n, $"B19: the enclosing method's parameter '{n.Name}' is named outside the body of a local function");
            return n.Type;
        }
        if (n.Index < 0 || n.Index >= _enclosingParameters.Length) { Report(n, $"B19: the enclosing method has no parameter {n.Index} (it has {_enclosingParameters.Length})"); return n.Type; }
        var declared = _enclosingParameters[n.Index];
        Same(n, n.ParameterType, declared.Type, $"the enclosing method's parameter {n.Index}");
        if (n.Name != declared.Name) Report(n, $"B19: the enclosing method's parameter {n.Index} is named '{declared.Name}', not '{n.Name}'");
        if (declared.RefKind != EmitRefKind.None) Report(n, $"B19: the enclosing method's parameter '{declared.Name}' is passed by reference, which no local function captures");
        return n.Type;
    }

    EmitType IEmitPlaceVisitor<EmitType>.Visit(ThisPlace n)
    {
        if (_method is null || _method.IsStatic || _selfType is null) Report(n, "this is used where there is no instance");
        else if (_inFunction is not null && _types.TryGetValue(_selfType, out var self) && self.Kind == TypeDeclKind.RecordStruct)
            Report(n, $"B15: the local function '{_inFunction.Decl.Function.Name}' uses this of the record struct {_selfType}");
        else if (n.SelfType is not ModuleType named || _types.KeyOf(named.QualifiedName) != _selfType) Same(n, n.SelfType, new ModuleType(_selfType), "this");
        return n.Type;
    }

    EmitType IEmitPlaceVisitor<EmitType>.Visit(FieldPlace n)
    {
        ModuleField(n, n.Field, writes: false);
        if (n.Field.IsStatic != (n.Instance is null)) Report(n, n.Field.IsStatic ? $"static field '{n.Field.Name}' is accessed through an instance" : $"instance field '{n.Field.Name}' has no instance");
        if (n.Instance is { } instance) Instance(n, Value(instance), n.Field.DeclaringType, $"the instance of field '{n.Field.Name}'");
        return n.Type;
    }

    EmitType IEmitPlaceVisitor<EmitType>.Visit(ElementPlace n)
    {
        var array = Value(n.Array);
        if (array is not ArrayType) Report(n, "an element of a value that is no array");
        Integral(n, Value(n.Index), "an array index");
        return array is ArrayType a ? a.Element : new PrimitiveType(Primitive.Object);
    }

    EmitType IEmitPlaceVisitor<EmitType>.Visit(DerefPlace n)
    {
        if (Value(n.ByRef) is not ByRefType b) { Report(n, "a dereference of a value that is no by-ref"); return new PrimitiveType(Primitive.Object); }
        return b.Element;
    }

    EmitType IEmitPlaceVisitor<EmitType>.Visit(ValuePlace n) => Value(n.Value);

    EmitType IEmitPlaceVisitor<EmitType>.Visit(CapturedPlace n)
    {
        if (!_environments.TryGetValue(n.EnvironmentId, out var environment)) Report(n, $"closure environment {n.EnvironmentId} is not in scope");
        // by its name too: a local of another builder can have the id of the variable held, and would then read that variable
        else if (!environment.Any(f => f.Id == n.Variable.Id && f.Name == n.Variable.Name)) Report(n, $"closure environment {n.EnvironmentId} does not hold variable '{n.Variable.Name}'");
        return n.Type;
    }

    // ── expressions ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>⛔ B2 (kb/Work PB6863, review round 3): <paramref name="expr"/> is the value of a TYPED TARGET (a store, a local's initializer, a method's return, an array
    /// element, a member initializer), whose type the checker holds equal to the target's. There, and only there, C# applies the same implicit conversion the tree states,
    /// so the value may be an implicit <see cref="Conversion"/>, which the C# printer prints as its operand. Anywhere else (an operand, an argument, a receiver, a condition, a hole)
    /// C# would type the operand by its own type (<c>(long)x * (long)y</c> printed <c>x * y</c> multiplies ints; <c>M((double)i)</c> printed <c>M(i)</c> binds <c>M(int)</c>),
    /// so the lowering writes an explicit conversion, which prints as a cast.</summary>
    private EmitType TargetValue(EmitExpr expr)
    {
        var saved = _target;
        _target = expr;
        try { return Value(expr); }
        finally { _target = saved; }
    }

    /// <summary>The type of a value-position expression: a void expression is no value.</summary>
    private EmitType Value(EmitExpr expr)
    {
        var type = expr.Accept(this);
        if (EmitTypeText.Is(type, Primitive.Void)) Report(expr, "a void expression is used as a value");
        TypeArguments(expr, type);
        return type;
    }

    /// <summary>D11 over the type of an expression, a value's or a statement expression's: no type argument annotates a value type.</summary>
    private void TypeArguments(EmitExpr expr, EmitType type)
    {
        if (EmitDeclarationChecker.NullableValueArgument(_types, type) is { } annotated) Report(expr, EmitDeclarationChecker.NullableValueArgumentMessage(annotated, $"the value's type {T(type)}"));
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(Constant n)
    {
        if (ConstantProblem(n, _types) is { } problem) Report(n, problem);
        return n.Type;
    }

    /// <summary>What is wrong with a constant's value for its declared type, or null. A constant holds a boxed primitive of exactly its primitive type, a string, an
    /// integer as the underlying value of a runtime enum type, or null for a reference. Nothing else is a constant: a struct, a record or an
    /// object of any other type would leave each printer to spell it, a boxed value is a <see cref="Conversion"/> of kind Box, and a value type's null is
    /// <c>default(T)</c>, a <see cref="DefaultValue"/>.</summary>
    internal static string? ConstantProblem(Constant n, IReadOnlyDictionary<string, TypeDecl> types)
    {
        var type = n.Type;
        if (type is PrimitiveType { Kind: Primitive.Void }) return "a constant of type void";
        if (n.Value is null)
        {
            bool valueType = type switch
            {
                PrimitiveType p => p.Kind is not (Primitive.String or Primitive.Object),
                ModuleType m => types.TryGetValue(m.QualifiedName, out var decl) && decl.Kind == TypeDeclKind.RecordStruct,
                ByRefType => true,
                _ => false,
            };
            return valueType ? $"a null constant of {T(type)}, a value type (its default is a DefaultValue)" : null;
        }
        bool fits = type switch
        {
            PrimitiveType p => PrimitiveHolds(p.Kind, n.Value),
            RuntimeType => IsEnumUnderlying(n.Value),
            _ => false,
        };
        return fits ? null : $"a constant of type {T(type)} holds a {n.Value.GetType().Name}";
    }

    /// <summary>An integer that can be an enum's underlying value.</summary>
    private static bool IsEnumUnderlying(object value) => value is sbyte or byte or short or ushort or int or uint or long or ulong;

    /// <summary>Whether <paramref name="value"/> is exactly the CLR type of primitive <paramref name="kind"/>; a constant of type object holds no value (null only).</summary>
    private static bool PrimitiveHolds(Primitive kind, object value) => kind switch
    {
        Primitive.Boolean => value is bool,
        Primitive.Char => value is char,
        Primitive.String => value is string,
        Primitive.SByte => value is sbyte,
        Primitive.Byte => value is byte,
        Primitive.Int16 => value is short,
        Primitive.UInt16 => value is ushort,
        Primitive.Int32 => value is int,
        Primitive.UInt32 => value is uint,
        Primitive.Int64 => value is long,
        Primitive.UInt64 => value is ulong,
        Primitive.Int128 => value is Int128,
        Primitive.UInt128 => value is UInt128,
        Primitive.Single => value is float,
        Primitive.Double => value is double,
        Primitive.Decimal => value is decimal,
        _ => false,
    };

    EmitType IEmitExprVisitor<EmitType>.Visit(DefaultValue n) => n.Type;

    EmitType IEmitExprVisitor<EmitType>.Visit(Load n)
    {
        if (n.Place is ValuePlace) Report(n, "B14: the temporary that holds a value is loaded; the value is the expression itself");
        var type = Place(n.Place, reading: true);
        if (type == RuntimeRefs.Types.CharacterArea)
            Report(n, "B24: a character area is loaded as a value; the copy shares the characters a store writes in place, so an area is reached by its address and copied as its image");
        return type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(AddressOf n)
    {
        // an out variable declaration declares its local in the enclosing scope (a while's condition opens the loop's own, Visit(While))
        if (n.Declares)
        {
            if (n is not { Kind: EmitRefKind.Out, Place: LocalPlace { Local: var declared } })
                Report(n, $"a declaring address is an out address of a local, not a {n.Kind} address of a {n.Place.GetType().Name}");
            else
            {
                if (!_declared.Add(declared.Id)) Report(n, $"local '{declared.Name}' is declared twice");
                _localScopes[^1].Add(declared.Id);
                DeclareName(n, declared, "out variable");
            }
        }
        EmitType type = Place(n.Place, reading: n.Kind != EmitRefKind.Out);
        if (AssignedId(n.Place) is { } id) _flow.Assigned.Add(id);     // taking an address to pass as ref or out: the callee assigns, or the variable was already assigned
        if (n.Kind is EmitRefKind.Ref or EmitRefKind.Out) ReadOnlyThisWrite(n, n.Place, "takes the address of");
        if (n.Kind == EmitRefKind.None) Report(n, "the address of a place is not a by-value reference");
        if (n.Place is ValuePlace && n.Kind != EmitRefKind.In)
            Report(n, $"B14: the temporary that holds a value is taken by {n.Kind}; only its read-only address (in) is taken, a receiver C# does not write");
        if (n.Kind is EmitRefKind.Ref or EmitRefKind.Out && n.Place is FieldPlace field) ModuleField(n, field.Field, writes: true);
        return new ByRefType(type, n.Kind);
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(Store n)
    {
        var value = TargetValue(n.Value);
        var place = Place(n.Place, reading: false);
        if (n.Place is ValuePlace) Report(n, "B14: a value is stored to the temporary that holds a value, which C# never names");
        Same(n, value, place, "the value stored");
        if (AssignedId(n.Place) is { } id) _flow.Assigned.Add(id);
        ReadOnlyThisWrite(n, n.Place, "stores to");
        if (n.Place is FieldPlace field) ModuleField(n, field.Field, writes: true, OwnConstructorStore(field));
        return place;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(Call n)
    {
        var method = n.Target.Definition;
        if (method.IsStatic == (n.Receiver is not null)) Report(n, method.IsStatic ? $"static method '{method.Name}' is called on a receiver" : $"instance method '{method.Name}' has no receiver");
        if (n.Target is MethodInstance && n.Target.TypeArguments.Length != method.GenericArity) Report(n, $"'{method.Name}' has {method.GenericArity} type parameter(s), {n.Target.TypeArguments.Length} given");
        if (n.Target is MethodRef && method.GenericArity != 0) Report(n, $"generic method '{method.Name}' is called without its type arguments");
        ModuleMethod(n, method);
        ReadOnlyThisCall(n, method, n.Receiver);
        if (n.IsBaseCall) BaseCall(n, method);
        else if (n.Receiver is { } receiver)
        {
            var actual = Value(receiver);
            Instance(n, actual, method.DeclaringType, $"the receiver of '{method.Name}'");
            // ⛔ B23: a receiver's address is a value type's, whose member C# reaches through its place; a reference type's member is reached through the reference, its value
            if (receiver is AddressOf && EmitTypeText.Unref(actual) is var addressed && addressed is not GenericParameter && !EmitDeclarationChecker.IsValueType(_types, addressed))
                Report(n, $"B23: the receiver of '{method.Name}' is the address of a {T(addressed)}, a reference type, whose member a call reaches through its value");
        }
        Arguments(n, method.Name, method.ParameterTypes, EmitTypeText.ArgumentsOf(method.DeclaringType), n.Target.TypeArguments, n.Args, method.IsParams, method.Defaults);
        return n.Type;
    }

    /// <summary>⛔ B17 (kb/Work PB7251 wave D): a base call (<see cref="Call.IsBaseCall"/>, C# <c>base.M(…)</c>) runs an instance method of a proper base class of the enclosing type on
    /// <c>this</c>, never an abstract one (CS0205), and stands in the method's own body or one of its local functions, which both printers make a method of the same type: in a
    /// lambda C# makes a hidden accessor method of the type for it, which no printer of the tree makes.</summary>
    private void BaseCall(Call n, MethodRef method)
    {
        if (n.Receiver is not { } receiver) return;   // the instance rule above reported it
        Value(receiver);
        if (receiver is not Load { Place: ThisPlace }) Report(n, $"B17: the base call of '{method.Name}' has a receiver other than this");
        if (_isLambda) Report(n, $"B17: the base call of '{method.Name}' stands in a lambda");
        if (_selfType is null || !_types.TryGetValue(_selfType, out var self)) { Report(n, $"B17: the base call of '{method.Name}' stands in no declared type"); return; }
        if (EmitDeclarationChecker.IsProperBase(_types, self, method.DeclaringType) == false)
            Report(n, $"B17: the base call names '{method.Name}' of {T(method.DeclaringType)}, which is no base class of {_selfType}");
        else if (ModuleDeclOf(method.DeclaringType) is { } decl && decl.Methods.Any(m => m.Name == method.Name && m.Slot == MethodSlot.Abstract))
            Report(n, $"B17: the base call names the abstract method '{method.Name}' (CS0205)");
    }

    /// <summary>⛔ B18 (kb/Work PB7251 wave D): a <see cref="TypeOf"/> names a type that has a runtime type object of its own: no by-reference type, no nullable annotation (CS8639)
    /// and no generic parameter, which the node set declares on no method a typeof stands in (<c>typeof(void)</c> is <c>System.Void</c>, as C# and ldtoken both give it).</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(TypeOf n)
    {
        if (n.Operand is ByRefType or NullableType or GenericParameter)
            Report(n, $"B18: typeof names {T(n.Operand)}, which has no runtime type object of its own");
        return n.Type;
    }

    /// <summary>A constructor's base call (<see cref="ConstructorDecl.Base"/>, rule D23): a constructor of the module type it names, or of a runtime class, and arguments positional
    /// against it; this checker is the constructor's parameters' with no instance (a static shape of them), so an argument that reads <c>this</c> is refused (CS0027).</summary>
    public void CheckBaseConstructorCall(BaseConstructorCall call)
    {
        OpenScope();
        _family = call.Origin;
        ModuleCtor(call, call.Ctor);
        Arguments(call, "the base constructor of " + T(call.Ctor.DeclaringType), call.Ctor.ParameterTypes, EmitTypeText.ArgumentsOf(call.Ctor.DeclaringType), [], call.Args, call.Ctor.IsParams);
        CloseScope();
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(New n)
    {
        ModuleCtor(n, n.Ctor);
        Arguments(n, "constructor of " + T(n.Ctor.DeclaringType), n.Ctor.ParameterTypes, EmitTypeText.ArgumentsOf(n.Ctor.DeclaringType), [], n.Args, n.Ctor.IsParams, n.Ctor.Defaults);
        return n.Type;
    }

    /// <summary>Each argument's type equals its parameter's, a by-ref parameter taking a by-ref argument of the same element (an <c>in</c> parameter also takes a <c>ref</c>).</summary>
    private void Arguments(EmitNode node, string callee, ImmutableArray<EmitType> parameters, ImmutableArray<EmitType> typeArgs, ImmutableArray<EmitType> methodArgs, ImmutableArray<EmitExpr> args, bool isParams,
        ImmutableArray<ParameterDefault> defaults = default)
    {
        if (parameters.Length != args.Length) { Report(node, $"'{callee}' takes {parameters.Length} argument(s), {args.Length} given"); foreach (var a in args) Value(a); return; }
        for (int i = 0; i < args.Length; i++)
        {
            var expected = EmitTypeText.Substitute(parameters[i], typeArgs, methodArgs);
            if (args[i] is OmittedArgument omitted)
            {
                // B20: an omitted argument passes its parameter's declared default, so the parameter has one, and the node states the parameter's type
                if (defaults.IsDefaultOrEmpty || !defaults.Any(d => d.Position == i)) Report(omitted, $"B20: argument {i + 1} of '{callee}' is omitted, and its parameter declares no default");
                if (!EmitTypeText.Same(omitted.ParameterType, expected)) Report(omitted, $"B20: the omitted argument {i + 1} of '{callee}' states {T(omitted.ParameterType)}, the parameter is {T(expected)}");
                continue;
            }
            if (isParams && i == args.Length - 1 && args[i] is ArrayInit expanded)
            {
                // B3: the expanded form of a params call: the elements of the last parameter's element type
                Value(expanded);
                if (ParamsElement(expected) is not { } element) Report(expanded, $"B3: the last parameter of '{callee}' is {T(expected)}, which has no params element type");
                else if (!EmitTypeText.Same(expanded.Element, element)) Report(expanded, $"B3: the params elements of '{callee}' are {T(expanded.Element)}, the parameter's are {T(element)}");
                continue;
            }
            var actual = Value(args[i]);
            if (expected is ByRefType want)
            {
                if (actual is not ByRefType got || !EmitTypeText.Same(want.Element, got.Element) || !(want.Kind == got.Kind || (want.Kind == EmitRefKind.In && got.Kind == EmitRefKind.Ref)))
                    Report(args[i], $"argument {i + 1} of '{callee}' is {T(actual)}, the parameter is {T(expected)}");
            }
            else Same(args[i], actual, expected, $"argument {i + 1} of '{callee}'");
        }
    }

    /// <summary>The element type of a params parameter: <c>T</c> of <c>T[]</c>, <c>ReadOnlySpan&lt;T&gt;</c> and <c>Span&lt;T&gt;</c>.</summary>
    private static EmitType? ParamsElement(EmitType parameter) => parameter switch
    {
        ArrayType a => a.Element,
        GenericInstance { Definition: RuntimeType { Type: { Namespace: "System", Name: "ReadOnlySpan`1" or "Span`1" } }, Args: [var element] } => element,
        _ => null,
    };

    EmitType IEmitExprVisitor<EmitType>.Visit(NewArray n)
    {
        Integral(n, Value(n.Length), "an array length");
        return n.Type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(ArrayInit n)
    {
        foreach (var element in n.Elements) Same(element, TargetValue(element), n.Element, "an array element");
        return n.Type;
    }

    /// <summary>B20: an omitted argument is no value of its own; <see cref="Arguments"/> takes it where it stands as an argument of a call, and anywhere else it is refused.</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(OmittedArgument n)
    {
        Report(n, "B20: an omitted argument stands only as an argument of a call whose parameter declares a default");
        return n.Type;
    }

    /// <summary>A collection expression read as a span: each element is a value of the element type (B10, kb/Work PB6912: constants of a primitive integral type in the published record's layout
    /// arguments, whose elements the C# compiler keeps in static data; any value of the element type where the elements are computed, the intrinsic functions' variadic lists, which it keeps on the stack).</summary>

    EmitType IEmitExprVisitor<EmitType>.Visit(SpanInit n)
    {
        foreach (var element in n.Elements) Same(element, TargetValue(element), n.Element, "B10: a span element");
        return n.Type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(ObjectInit n)
    {
        n.New.Accept(this);
        foreach (var init in n.Inits) Init(init);
        return n.Type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(CloneWith n)
    {
        var record = Value(n.Record);
        foreach (var init in n.Inits)
        {
            if (!init.Property.InitOnly) Report(init, $"property '{init.Property.Name}' is set by a clone but is not init-only");
            Init(init);
        }
        return record;
    }

    private void Init(MemberInit init) => init.Accept(this);

    Unit IMemberInitVisitor<Unit>.Visit(PropertyInit n)
    {
        ModuleProperty(n, n.Property);
        if (n.Property.Setter is null) Report(n, $"property '{n.Property.Name}' has no setter");
        Same(n, TargetValue(n.Value), n.Property.Type, $"the value of property '{n.Property.Name}'");
        return default;
    }

    Unit IMemberInitVisitor<Unit>.Visit(FieldInit n)
    {
        ModuleField(n, n.Field, writes: true);
        Same(n, TargetValue(n.Value), n.Field.Type, $"the value of field '{n.Field.Name}'");
        return default;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(Conversion n)
    {
        bool atTarget = ReferenceEquals(n, _target);
        _target = null;
        if (n.Implicit && !atTarget)
            Report(n, $"B2: an implicit conversion to {T(n.To)} stands where C# would not apply it (only the value of a store, a local's initializer, a return, an array element or a member initializer; elsewhere the conversion is explicit)");
        var from = Value(n.Operand);
        bool numeric = from is PrimitiveType f && EmitOperators.IsConvertibleNumeric(f.Kind) && n.To is PrimitiveType t && EmitOperators.IsConvertibleNumeric(t.Kind);
        switch (n.Kind)
        {
            case ConversionKind.Identity: Same(n, from, n.To, "an identity conversion"); break;
            case ConversionKind.NumericWiden or ConversionKind.NumericNarrowChecked or ConversionKind.NumericNarrowUnchecked:
                if (!numeric) Report(n, $"a numeric conversion from {T(from)} to {T(n.To)} (decimal, Int128 and UInt128 convert through their operator methods)");
                else if (n.Kind == ConversionKind.NumericWiden && !EmitOperators.IsWidening(((PrimitiveType)from).Kind, ((PrimitiveType)n.To).Kind))
                    Report(n, $"a widening conversion from {T(from)} to {T(n.To)}, which C# does not convert implicitly: it is a narrowing, checked or not");
                break;
            case ConversionKind.Box:
                if (EmitTypeText.IsKnownReference(from)) Report(n, $"a box of {T(from)}, which is a reference");
                break;
            case ConversionKind.Unbox:
                if (!EmitTypeText.Is(from, Primitive.Object)) Report(n, $"an unbox of {T(from)}, which is not object");
                break;
            case ConversionKind.TryReference:
                if (from is GenericParameter or ByRefType || n.To is GenericParameter or ByRefType || EmitDeclarationChecker.IsValueType(_types, from)
                    || EmitDeclarationChecker.IsValueType(_types, n.To))
                    Report(n, $"an 'as' conversion from {T(from)} to {T(n.To)}: both are references (CS0077)");
                break;
        }
        if (n.Kind == ConversionKind.UserDefined)
        {
            if (n.UserMethod is not { } user) Report(n, "a user-defined conversion names no operator");
            else
            {
                ModuleMethod(n, user);
                if (!user.IsStatic || user.ParameterTypes.Length != 1) Report(n, $"'{user.Name}' is no conversion operator (static, one parameter)");
                else Same(n, from, EmitTypeText.Substitute(user.ParameterTypes[0], EmitTypeText.ArgumentsOf(user.DeclaringType), []), $"the operand of '{user.Name}'");
                Same(n, EmitTypeText.Substitute(user.ReturnType, EmitTypeText.ArgumentsOf(user.DeclaringType), []), n.To, $"the result of '{user.Name}'");
                if (n.Implicit && user.Name == "op_Explicit") Report(n, $"B2: an implicit conversion to {T(n.To)} names the explicit operator '{user.Name}', which C# applies only to a cast (CS0266)");
            }
        }
        else if (n.UserMethod is not null) Report(n, $"a {n.Kind} conversion names an operator");
        if (n.Implicit && n.Kind is ConversionKind.NumericNarrowChecked or ConversionKind.NumericNarrowUnchecked or ConversionKind.Unbox or ConversionKind.TryReference)
            Report(n, $"a {n.Kind} conversion cannot be implicit");
        return n.To;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(Unary n)
    {
        var type = Value(n.Operand);
        if (type is PrimitiveType p && EmitOperators.UnaryResult(n.Op, p.Kind) is { } result) return new PrimitiveType(result);
        Report(n, $"{n.Op} of {T(type)}: no operator of the tree takes it (EmitOperators: the operand is a promoted primitive, a uint is widened to long by a conversion "
            + "before it is negated, and Int128, UInt128 and decimal arithmetic is a call of its operator method)");
        return n.Op == UnaryOp.Not ? new PrimitiveType(Primitive.Boolean) : type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(Binary n)
    {
        var left = Value(n.Left);
        var right = Value(n.Right);
        EmitType fallback = n.Op.IsComparison() ? new PrimitiveType(Primitive.Boolean) : left;
        if (left is not PrimitiveType l || right is not PrimitiveType r || !IsOperand(l.Kind) || !IsOperand(r.Kind))
        {
            if (!(n.Op is BinaryOp.Equal or BinaryOp.NotEqual && EmitTypeText.Same(left, right) && (IsReferenceComparison(left) || IsRuntimeEnum(left))))
                Report(n, $"{n.Op} of {T(left)} and {T(right)}: an operator works on primitives only, and == and != of anything else only on a class compared for identity "
                    + "(object, an array, an interface, a module class with no equality operator); a struct, a record, a delegate, a generic parameter, a runtime type, and "
                    + "Int128, UInt128, decimal and string compare by a call of their operator or Equals method");
            return fallback;
        }
        if (EmitOperators.BinaryResult(n.Op, l.Kind, r.Kind) is not { } result)
        {
            if (n.Op.IsShift()) Report(n, $"{n.Op} needs an integral left operand and an int count, not {T(left)} and {T(right)}");
            else if (EmitOperators.Promoted(l.Kind) != EmitOperators.Promoted(r.Kind) || (l.Kind == Primitive.Boolean) != (r.Kind == Primitive.Boolean))
                Report(n, $"{n.Op} of {T(left)} and {T(right)}: the operands are one type after promotion (the tree has no implicit conversion; EmitOperators)");
            else Report(n, $"{n.Op} of {T(left)}");
            return fallback;
        }
        if (n.Checked && !EmitOperators.HasCheckedForm(n.Op, l.Kind)) Report(n, $"{n.Op} of {T(left)} has no checked form");
        return new PrimitiveType(result);
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(Logical n)
    {
        if (n.Operands.Length < 2) Report(n, $"{n.Op} of {n.Operands.Length} operand(s)");
        Boolean(n, Value(n.Operands[0]), $"the first operand of {n.Op}");
        var entry = _flow.Copy();
        for (int i = 1; i < n.Operands.Length; i++)
        {
            if (n.Op == LogicalOp.AndAlso) WhenTrue(n.Operands[i - 1]);     // the next operand of an AND runs only where this one is true
            Boolean(n, Value(n.Operands[i]), $"operand {i + 1} of {n.Op}");
        }
        if (n.Op == LogicalOp.AndAlso)
        {
            WhenTrue(n.Operands[^1]);
            _assignedWhenTrue[n] = _flow;               // where an AND is true every operand has run
        }
        _flow = entry;                                  // an operand after the first may not run: its assignments do not count
        return n.Type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(Conditional n)
    {
        Boolean(n, Value(n.Condition), "a conditional's condition");
        var entry = _flow.Copy();
        WhenTrue(n.Condition);
        var whenTrue = Operand(n.WhenTrue, throwAllowed: true);
        var afterTrue = _flow;
        _flow = entry;
        Same(n, Operand(n.WhenFalse, throwAllowed: true), whenTrue, "the false arm of a conditional");
        _flow = Flow.Join(afterTrue, _flow);
        return whenTrue;
    }

    /// <summary><c>a ?? b</c> (kb/Work PB6912): the left is a value of a reference type (as B9 holds a null test's operand: C# would lift a value type's <c>??</c> through
    /// <c>Nullable&lt;T&gt;</c>, which the node does not state), and the right, which may not run, is of its type or a throw expression.</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(Coalesce n)
    {
        var left = Value(n.Left);
        if (left is GenericParameter or ByRefType || EmitDeclarationChecker.IsValueType(_types, left) || EmitTypeText.Is(left, Primitive.Void) || n.Left is Constant { Value: null })
            Report(n, $"the left of ?? is a value of type {T(left)}, which is no reference");
        var entry = _flow.Copy();
        Same(n, Operand(n.Right, throwAllowed: true), left, "the right of ??");
        _flow = entry;                                  // the right operand may not run: its assignments do not count
        return left;
    }

    /// <summary>The length of a one-dimensional array (kb/Work PB6912): its operand is an array.</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(ArrayLength n)
    {
        var array = Value(n.Array);
        if (array is not ArrayType) Report(n, $"the length of a value of type {T(array)}, which is no array");
        return n.Type;
    }

    /// <summary><c>local++</c> as a value (<see cref="PostIncrement"/>): the local is read and written, so it is in scope and definitely assigned, and it is an <c>int</c> or a <c>long</c>.</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(IndexerCompound n)
    {
        if (n.Getter.Definition.Role is not MethodRole.Getter) Report(n, $"a compound assignment's getter {n.Getter.Definition.Name} is no getter");
        if (n.Setter.Definition.Role is not MethodRole.Setter) Report(n, $"a compound assignment's setter {n.Setter.Definition.Name} is no setter");
        // typed as what it means: the setter's call of the getter's call combined with the value
        n.Expansion().Accept(this);
        return n.Type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(PostIncrement n)
    {
        if (n.Place is not (LocalPlace or ParamPlace or CapturedPlace)) Report(n, $"an increment of a {n.Place.GetType().Name}, which is no local, parameter or captured variable");
        var type = Place(n.Place, reading: true);
        if (!EmitTypeText.Is(type, Primitive.Int32) && !EmitTypeText.Is(type, Primitive.Int64)) Report(n, $"an increment of a variable of type {T(type)}, which is no int or long");
        return type;
    }

    /// <summary>⛔ A PATTERN TEST (kb/Work PB6912): its subject is held to the pattern; a property pattern tests a reference (as B9 holds a null test's operand). Its designation is
    /// a local declared in the enclosing scope, of the subject's type, assigned only where the test is true (<see cref="WhenTrue"/>; C# CS0165 elsewhere).</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(IsPattern n)
    {
        var subject = Value(n.Operand);
        if (n.Pattern is VarPattern && n.Designation is null) Report(n, "B16: a var pattern has no designation to capture its subject");
        // a Nullable<T> value tested by the empty property pattern is C#'s `x is { } v`: its designation is the T the value holds (kb/Work PB7251, the message length of a RECEIVE)
        var held = n.Pattern is PropertyPattern { Subpatterns.IsEmpty: true } && NullableValue(subject) is { } inner ? inner : null;
        if (n.Pattern is PropertyPattern && held is null && (subject is GenericParameter or ByRefType || EmitDeclarationChecker.IsValueType(_types, subject) || n.Operand is Constant { Value: null }))
            Report(n, $"a property pattern tests a value of type {T(subject)}, which is no reference");
        if (n.Pattern is not VarPattern && held is null) Pattern(n.Pattern, subject);
        if (n.Designation is { } designation)
        {
            if (n.Pattern is not (PropertyPattern or VarPattern)) Report(n, "a designation follows a pattern other than a property pattern or a var pattern");
            if (!_declared.Add(designation.Id)) Report(n, $"local '{designation.Name}' is declared twice");
            _localScopes[^1].Add(designation.Id);
            DeclareName(n, designation, "pattern variable");
            Same(n, designation.Type, held ?? subject, $"the designation '{designation.Name}'");
        }
        return n.Type;
    }

    /// <summary>The <c>T</c> of a <c>Nullable&lt;T&gt;</c> value type, or null for any other type.</summary>
    internal static EmitType? NullableValue(EmitType type) =>
        type is GenericInstance { Definition: RuntimeType { Type: { Namespace: "System", Name: "Nullable`1" } }, Args: [var inner] } ? inner : null;

    /// <summary>The flow where <paramref name="condition"/>, the expression visited last, is true (C#'s "definitely assigned when true", ECMA-334 §9.4.4): a pattern test's designation is
    /// assigned there, and so is what every operand of an AND assigns.</summary>
    private void WhenTrue(EmitExpr condition)
    {
        if (_flow.Dead) return;
        if (condition is IsPattern { Designation: { } designation }) _flow.Assigned.Add(designation.Id);
        else if (condition is Logical conjunction && _assignedWhenTrue.TryGetValue(conjunction, out var all)) _flow.Assigned.UnionWith(all.Assigned);
    }

    /// <summary><c>x?.P</c> (kb/Work PB6912): the receiver is a reference and the getter an instance getter of no parameters of the receiver's type, returning a reference.</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(NullConditionalGet n)
    {
        var receiver = Value(n.Receiver);
        if (receiver is GenericParameter or ByRefType || EmitDeclarationChecker.IsValueType(_types, receiver)) Report(n, $"the receiver of ?. is a value of type {T(receiver)}, which is no reference");
        var getter = n.Getter;
        if (getter.IsStatic || !getter.ParameterTypes.IsEmpty || getter.Role != MethodRole.Getter) Report(n, $"'{getter.Name}' read through ?. is no instance getter of no parameters");
        if (EmitDeclarationChecker.IsValueType(_types, getter.ReturnType) || getter.ReturnType is GenericParameter or ByRefType)
            Report(n, $"the property '{getter.Name}' read through ?. is of a value type {T(getter.ReturnType)}, which C# lifts to Nullable");
        ModuleMethod(n, getter);
        Instance(n, receiver, getter.DeclaringType, $"the receiver of '{getter.Name}'");
        return n.Type;
    }

    /// <summary>A throw expression stands only as an arm of a conditional or the right of <c>??</c> (C# CS8115), which <see cref="Operand"/> marks.</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(ThrowExpr n)
    {
        if (!ReferenceEquals(n, _throwSite)) Report(n, "a throw expression stands where C# admits none (only as an arm of a conditional or the right of ??)");
        _throwSite = null;
        Value(n.Exception);
        _flow = new Flow { Dead = true };
        return n.Type;
    }

    /// <summary>An operand of a conditional's arm or of <c>??</c>'s right: where a <see cref="ThrowExpr"/> may stand.</summary>
    private EmitType Operand(EmitExpr operand, bool throwAllowed)
    {
        if (throwAllowed && operand is ThrowExpr) _throwSite = operand;
        return Value(operand);
    }

    /// <summary>⛔ A SWITCH EXPRESSION (kb/Work PB6882): its subject is an integer, every arm's pattern tests constants of the subject's own type (a relational pattern by an ordering operator only), and every arm's value is
    /// the type of the discard arm. Each arm runs from the flow at the switch, and the flow after it is the join of the arms, as a <see cref="Conditional"/>'s.</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(SwitchExpr n)
    {
        var subject = Value(n.Subject);
        Integral(n, subject, "a switch expression's subject");
        var entry = _flow.Copy();
        Flow? joined = null;
        foreach (var arm in n.Arms)
        {
            _flow = entry.Copy();
            Pattern(arm.Pattern, subject);
            Same(arm, Value(arm.Value), n.Type, "the value of a switch expression arm");
            joined = joined is null ? _flow : Flow.Join(joined, _flow);
        }
        _flow = entry.Copy();
        var result = Value(n.Default);
        _flow = joined is null ? _flow : Flow.Join(joined, _flow);
        return result;
    }

    /// <summary>A pattern over a subject of type <paramref name="subject"/>: its constants are of that type, a relational pattern is one of the four ordering operators, and a type
    /// pattern tests a reference for a reference type (B13).</summary>
    private void Pattern(EmitPattern pattern, EmitType subject)
    {
        switch (pattern)
        {
            case ConstantPattern c:
                Same(c, Value(c.Value), subject, "a constant pattern's value");
                break;
            case RelationalPattern r:
                if (r.Op is not (BinaryOp.Less or BinaryOp.LessOrEqual or BinaryOp.Greater or BinaryOp.GreaterOrEqual)) Report(r, $"a relational pattern by {r.Op}, not an ordering operator");
                Same(r, Value(r.Bound), subject, "a relational pattern's bound");
                break;
            case AndPattern a:
                Pattern(a.Left, subject);
                Pattern(a.Right, subject);
                break;
            case OrPattern o:
                Pattern(o.Left, subject);
                Pattern(o.Right, subject);
                break;
            case TypePattern t:
                // B13 (kb/Work PB6909): an isinst of a reference against a reference type, the one form the exception-object selector states
                if (!IsReference(subject)) Report(t, $"B13: a type pattern tests a value of type {T(subject)}, which is no reference");
                if (!IsReference(t.Tested) || t.Tested is NullableType || t.Tested is ModuleType { QualifiedName: var tested } && _types.TryGetValue(tested, out var decl) && decl.Kind == TypeDeclKind.StaticClass)
                    Report(t, $"B13: a type pattern tests for the type {T(t.Tested)}, which is no reference type an object can be an instance of");
                break;
            case PropertyPattern p:
                foreach (var sub in p.Subpatterns)
                {
                    var property = sub.Property;
                    bool ofSubject = EmitTypeText.Same(property.DeclaringType, subject)
                        || (subject is ArrayType && property.DeclaringType is RuntimeType { Type: { Namespace: "System", Name: "Array" } });
                    if (!ofSubject) Report(sub, $"the property '{property.Name}' of {T(property.DeclaringType)} is no property of the subject's type {T(subject)}");
                    if (property.Getter is not { } getter || getter.IsStatic || !getter.ParameterTypes.IsEmpty || !EmitTypeText.Same(getter.ReturnType, property.Type))
                        Report(sub, $"the property '{property.Name}' of a property pattern has no instance getter of its type");
                    else ModuleMethod(sub, getter);
                    Pattern(sub.Pattern, property.Type);
                }
                break;
            case VarPattern v:
                Report(v, "B16: a var pattern stands other than as the whole pattern of a designated pattern test");
                break;
            default:
                Report(pattern, $"a pattern of kind {pattern.GetType().Name} the checker has no rule for");
                break;
        }
    }

    /// <summary>B9 (kb/Work PB6908): a null test's operand is of a reference type: a value type is never null (CS0037), and a generic parameter or a by-ref is none the tree
    /// can test. <c>Nullable&lt;T&gt;</c>, which C# would test by its <c>HasValue</c>, is refused with the value types: the tree states that call. A module type no
    /// declaration of this module states is refused too: it may be a record struct (CS0037); an object type the module does not declare (<see cref="EmitModule.OoTypes"/>: an object
    /// class or interface, imported) is a reference. The operand is a value: not the null literal (CS8117), and no
    /// lambda or method group, which C# refuses as the operand of <c>is</c> (CS0837).</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(IsNull n)
    {
        var type = Value(n.Operand);
        if (n.Operand is Constant { Value: null }) Report(n, "B9: a null test of the null literal");
        else if (n.Operand is Lambda or MethodGroup) Report(n, $"B9: a null test of a {n.Operand.GetType().Name.ToLowerInvariant()}, which is no value");
        else if (type is GenericParameter or ByRefType || EmitDeclarationChecker.IsValueType(_types, type) || EmitTypeText.Is(type, Primitive.Void))
            Report(n, $"B9: a null test of a value of type {T(type)}, which is no reference");
        else if (type is ModuleType m && !_types.ContainsKey(m.QualifiedName) && !_ooTypes.Contains(m.QualifiedName))
            Report(n, $"B9: a null test of a value of type {T(type)}, which no declaration of the module states a reference");
        return n.Type;
    }

    /// <summary>Whether C# evaluates <paramref name="e"/> at compile time (ECMA-334 clause 12.23, constant expressions), as far as the tree can state one: a constant; a
    /// unary, binary, logical or conditional operator over constant operands; a conversion of one to a primitive type other than object; a concatenation of constant strings; and <c>string</c>'s <c>==</c> and
    /// <c>!=</c> over constant strings, which the C# printer prints as the operators.</summary>
    private static bool FoldsToConstant(EmitExpr e) => e switch
    {
        Constant => true,
        Unary u => FoldsToConstant(u.Operand),
        Binary bin => FoldsToConstant(bin.Left) && FoldsToConstant(bin.Right),
        Logical l => l.Operands.All(FoldsToConstant),
        Conditional c => FoldsToConstant(c.Condition) && FoldsToConstant(c.WhenTrue) && FoldsToConstant(c.WhenFalse),
        Conversion { UserMethod: null, To: PrimitiveType { Kind: not Primitive.Object } } c => FoldsToConstant(c.Operand),   // a boxing is no constant
        StringConcat sc => sc.Parts.All(FoldsToConstant),
        Call { Target: MethodRef { Role: MethodRole.Operator, DeclaringType: PrimitiveType { Kind: Primitive.String } }, Receiver: null } call => call.Args.All(FoldsToConstant),
        _ => false,
    };

    EmitType IEmitExprVisitor<EmitType>.Visit(IsType n)
    {
        Value(n.Operand);
        return n.Type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(AsType n)
    {
        Value(n.Operand);
        return n.Type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(StringConcat n)
    {
        if (n.Parts.IsDefaultOrEmpty) Report(n, "a concatenation of no strings");
        foreach (var part in n.Parts) Same(part, Value(part), new PrimitiveType(Primitive.String), "a concatenated part");
        return n.Type;
    }

    EmitType IEmitExprVisitor<EmitType>.Visit(Lambda n)
    {
        if (n.EnvironmentId is { } id && !_environments.ContainsKey(id)) Report(n, $"closure environment {id} is not in scope");
        if (n.IsStatic && n.EnvironmentId is not null) Report(n, "a static lambda captures an environment");
        EmitDeclarationChecker.Parameters(_types, n.Parameters, _findings, _where + " (lambda)", ofLambda: true);
        // D12: a parameter array is a method's; a lambda's parameters are its delegate's Invoke parameters, which state none
        foreach (var p in n.Parameters.Where(p => p.IsParams)) Report(n, $"D12: the lambda's parameter '{p.Name}' is a parameter array");
        // B4: the lambda is the delegate's Invoke, so its parameters and its returned value are held to the signature the runtime's metadata states
        // the delegate's Invoke and the lambda are compared as signature shapes: the metadata names a type by its implementation assembly, the tree by its reference assembly
        var signature = RuntimeInterfaceMembers.DelegateSignature(n.DelegateType);
        string Shapes(IEnumerable<EmitType> types) => string.Join(", ", types.Select(t => EmitTypeText.Format(t, TypeTextParts.Shape)));
        if (signature is null) Report(n, $"B4: the lambda's delegate type {T(n.DelegateType)} is no runtime delegate");
        else if (Shapes(n.Parameters.Select(p => p.Type)) != Shapes(signature.Value.Parameters))
            Report(n, $"B4: the lambda's parameters ({Shapes(n.Parameters.Select(p => p.Type))}) are not its delegate's ({Shapes(signature.Value.Parameters)})");
        var body = new EmitBodyChecker(_types, _findings, _where + " (lambda)", n.IsStatic ? null : _selfType, n.IsStatic ? null : _method, isLambda: true, n.Parameters, null, _environments,
            lambdaReturn: signature is { } invoke ? EmitTypeText.Format(invoke.Return, TypeTextParts.Shape) : null, ooTypes: _ooTypes, functionScopes: _functionScopes, spaces: _spaces);
        // what the lambda reads of any environment in scope, its own or an enclosing one, is what is definitely assigned where it is made (C#: CS0165 at the lambda;
        // a lambda of an inner environment reads an outer one's variable)
        foreach (var captures in _environments.Values)
            foreach (var field in captures.Where(f => _flow.Dead || _flow.Assigned.Contains(f.Id))) body._flow.Assigned.Add(field.Id);
        body.CheckBody(n.Body);
        return n.Type;
    }

    /// <summary>B5 (kb/Work PB6902, PB6977): a method group is a static method with no receiver, or an instance method of a module type with a receiver of that type (the
    /// object the delegate binds; a module type declares no virtual method, so <c>ldftn</c> binds it, and an object type the module does not declare is refused), whose parameters and return are its delegate's Invoke signature, by the runtime's metadata; a module method is held to its declaration (B1).</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(MethodGroup n)
    {
        ModuleMethod(n, n.Method);
        if (n.Method.IsStatic && n.Receiver is not null) Report(n, $"B5: the method group {n.Method.Name} is a static method bound to a receiver");
        if (!n.Method.IsStatic)
        {
            if (n.Receiver is not { } receiver) Report(n, $"B5: the method group {n.Method.Name} is an instance method with no receiver to bind");
            else if (n.Method.DeclaringType is not ModuleType declaring) Report(n, $"B5: the method group {n.Method.Name} is an instance method of {T(n.Method.DeclaringType)}, not of a module type");
            // an object class the OO emitter writes as text may declare the method virtual, which a delegate binds by ldvirtftn: the node binds by ldftn
            else if (_ooTypes.Contains(declaring.QualifiedName)) Report(n, $"B5: the method group {n.Method.Name} is an instance method of the object type {T(declaring)}, which may be virtual");
            else if (ModuleDeclOf(declaring) is { } decl && decl.Methods.Any(m => m.Name == n.Method.Name && m.Slot != MethodSlot.Direct))
                Report(n, $"B5: the method group {n.Method.Name} is a virtual slot of {T(declaring)}, which a delegate binds by ldvirtftn");
            else Instance(n, Value(receiver), n.Method.DeclaringType, $"the receiver of the method group {n.Method.Name}");
        }
        if (n.Method.GenericArity != 0) Report(n, $"B5: the method group {n.Method.Name} is generic");
        // compared as signature shapes, as B4 compares a lambda
        var signature = RuntimeInterfaceMembers.DelegateSignature(n.DelegateType);
        static string Shape(EmitType t) => EmitTypeText.Format(t, TypeTextParts.Shape);
        if (signature is null) Report(n, $"B5: the method group's delegate type {T(n.DelegateType)} is no runtime delegate");
        else if (!n.Method.ParameterTypes.Select(Shape).SequenceEqual(signature.Value.Parameters.Select(Shape)) || Shape(n.Method.ReturnType) != Shape(signature.Value.Return))
            Report(n, $"B5: the method {EmitDeclarationChecker.Signature(n.Method.Name, n.Method.ParameterTypes)}:{T(n.Method.ReturnType)} does not fit its delegate's "
                + $"({string.Join(", ", signature.Value.Parameters.Select(Shape))}):{Shape(signature.Value.Return)}");
        return n.Type;
    }

    /// <summary>⛔ B15 (kb/Work PB6907): a call names a local function an open block declares (CS0103 otherwise), of its return type, with every argument of its parameter's
    /// type. A call in a body is held to definite assignment of what the callee reads (<see cref="CallsAssigned"/>); a call in a local function's body is that function's
    /// edge, which its own callers answer for.</summary>
    EmitType IEmitExprVisitor<EmitType>.Visit(LocalFunctionCall n)
    {
        var callee = FunctionInScope(n.Function);
        if (callee is null)
        {
            Report(n, $"B15: the local function '{n.Function.Name}' is declared in no enclosing block");
            foreach (var a in n.Args) Value(a);
            return n.Type;
        }
        if (!EmitTypeText.Same(callee.Decl.Function.Return, n.Function.Return) || callee.Decl.Function.Name != n.Function.Name)
            Report(n, $"B15: the call names the local function {n.Function.Id} as '{n.Function.Name}':{T(n.Function.Return)}, declared '{callee.Decl.Function.Name}':{T(callee.Decl.Function.Return)}");
        Arguments(n, n.Function.Name, [.. callee.Decl.Parameters.Select(p => p.SignatureType)], [], [], n.Args, isParams: false);
        if (_inFunction is { } caller && caller != callee) caller.Calls.Add(callee);
        else if (_inFunction is null) _calls.Add((n, callee, _flow.Dead ? [.. _declared] : [.. _flow.Assigned]));
        return n.Type;
    }

    // ── rules ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A receiver or a field's instance (or a by-ref to one) is a value of the member's declaring type (the module declares no base class, so no member is
    /// inherited from one).</summary>
    private void Instance(EmitNode at, EmitType actual, EmitType declaring, string what)
    {
        // an array is a System.Array (ECMA-335 I.8.9.1): its Clone, Length and the like are the base class's
        if (EmitTypeText.Unref(actual) is ArrayType && declaring is RuntimeType { Type: { Namespace: "System", Name: "Array" } }) return;
        // a module class's instance is an instance of each class it derives from and each interface it implements (kb/Work PB7251 wave D: an OO class half calls the
        // members it inherits, ECMA-335 III.4.2 callvirt on an object of a derived type); a class the module only names is Roslyn's to read
        if (EmitTypeText.Unref(actual) is ModuleType && EmitDeclarationChecker.ConvertsByReference(_types, EmitTypeText.Unref(actual), declaring) != false) return;
        if (!EmitTypeText.Same(EmitTypeText.Unref(actual), declaring)) Report(at, $"{what} is {T(actual)}, expected {T(declaring)}");
    }

    // ── B1: a body names a module member as the module declares it ─────────────────────────────────────────────────────────────────────────────

    /// <summary>The declaration B1 holds a reference into <paramref name="declaring"/> to, or null when it names no module type.</summary>
    private TypeDecl? ModuleDeclOf(EmitType declaring) =>
        declaring is ModuleType m && _types.TryGetValue(m.QualifiedName, out var decl) ? decl : null;

    /// <summary>Whether <paramref name="field"/> is an instance field of the type whose constructor this body is, stored through <c>this</c> (kb/Work PB6902): the one store to a
    /// readonly field C# and the CLI allow (CS0191; ECMA-335 II.16.1.2, <c>initonly</c>). A lambda inside the constructor is another method, and may not.</summary>
    private bool OwnConstructorStore(FieldPlace field) =>
        _method is { Name: ConstructorDecl.MetadataName } && !_isLambda && !field.Field.IsStatic && field.Instance is Load { Place: ThisPlace }
        && field.Field.DeclaringType is ModuleType m && _types.KeyOf(m.QualifiedName) == _selfType;

    /// <summary>A field reference into a module type names a declared field of its type and staticness, never a constant (a use of a constant is the
    /// <see cref="Constant"/>: a literal field has no storage, ECMA-335 II.16.1.2), and writes no readonly field outside a constructor of its type through <c>this</c>.</summary>
    private void ModuleField(EmitNode at, FieldRef field, bool writes, bool inOwnConstructor = false)
    {
        if (ModuleDeclOf(field.DeclaringType) is not { } decl) return;
        if (decl.Constants.Any(c => c.Name == field.Name)) { Report(at, $"B1: constant '{field.Name}' is read through a field reference (a use of a constant is the Constant)"); return; }
        var declared = decl.Fields.FirstOrDefault(f => f.Name == field.Name);
        if (declared is null) Report(at, $"B1: {T(field.DeclaringType)} declares no field '{field.Name}'");
        else if (!EmitTypeText.Same(declared.Type, field.Type) || declared.IsStatic != field.IsStatic)
            Report(at, $"B1: field '{field.Name}' is declared {Static(declared.IsStatic)}{T(declared.Type)}, referenced as {Static(field.IsStatic)}{T(field.Type)}");
        else if (writes && declared.IsReadOnly && !inOwnConstructor) Report(at, $"B1: readonly field '{field.Name}' is written outside a constructor of its type through this");
    }

    /// <summary>A method reference into a module type names a declared method, or a property's getter, of its exact signature and staticness.</summary>
    private void ModuleMethod(EmitNode at, MethodRef method)
    {
        if (ModuleDeclOf(method.DeclaringType) is not { } decl) return;
        // an explicit implementation is no member a body can name: it is reached through its interface (kb/Work PB6879, rule D16)
        bool declared = method.GenericArity == 0 && decl.Methods.Where(m => m.ExplicitInterface is null).Concat(decl.Properties.Where(p => p.ExplicitInterface is null).Select(EmitDeclarationChecker.Getter))
            .Concat(decl.AutoProperties.SelectMany(EmitDeclarationChecker.Accessors)).Any(m => m.Name == method.Name
            && m.IsStatic == method.IsStatic && EmitTypeText.Same(m.Return, method.ReturnType) && m.Parameters.Length == method.ParameterTypes.Length
            && m.Parameters.Zip(method.ParameterTypes).All(x => EmitTypeText.Same(x.First.SignatureType, x.Second)));
        if (!declared)
            Report(at, $"B1: {T(method.DeclaringType)} declares no {Static(method.IsStatic)}method {EmitDeclarationChecker.Signature(method.Name, method.ParameterTypes)}:{T(method.ReturnType)}"
                + (method.GenericArity == 0 ? "" : $" of {method.GenericArity} type parameter(s)"));
    }

    /// <summary>A property reference into a module type names a declared get-only property of its type, through the getter the property declares.</summary>
    private void ModuleProperty(EmitNode at, PropertyRef property)
    {
        if (ModuleDeclOf(property.DeclaringType) is not { } decl) return;
        if (decl.AutoProperties.FirstOrDefault(p => p.Name == property.Name) is { } auto)
        {
            // an auto-implemented property (kb/Work PB6912): its getter and, when the reference states one, its setter, never an init accessor
            bool Accessor(MethodRef? accessor, MethodDecl declared) => accessor is null || (accessor.Name == declared.Name && EmitTypeText.Same(accessor.DeclaringType, property.DeclaringType)
                && accessor.ParameterTypes.Length == declared.Parameters.Length && accessor.ParameterTypes.Zip(declared.Parameters).All(x => EmitTypeText.Same(x.First, x.Second.Type))
                && EmitTypeText.Same(accessor.ReturnType, declared.Return) && accessor.IsStatic == declared.IsStatic && accessor.GenericArity == 0);
            var accessors = EmitDeclarationChecker.Accessors(auto).ToArray();
            if (!EmitTypeText.Same(auto.Type, property.Type) || property.Getter is null || !Accessor(property.Getter, accessors[0]) || !Accessor(property.Setter, accessors[1]) || property.InitOnly)
                Report(at, $"B1: property '{property.Name}' is declared auto-implemented {Static(auto.IsStatic)}{T(auto.Type)} with {auto.GetterName} and {auto.SetterName}, and referenced otherwise");
            return;
        }
        var declared = decl.Properties.FirstOrDefault(p => p.ExplicitInterface is null && p.Name == property.Name);
        if (declared is null) { Report(at, $"B1: {T(property.DeclaringType)} declares no property '{property.Name}'"); return; }
        bool getterMatches = property.Getter is { } g && g.Name == declared.GetterName && EmitTypeText.Same(g.DeclaringType, property.DeclaringType)
            && g.ParameterTypes.IsEmpty && EmitTypeText.Same(g.ReturnType, declared.Type) && g.IsStatic == declared.IsStatic && g.GenericArity == 0;
        if (!EmitTypeText.Same(declared.Type, property.Type) || !getterMatches || property.Setter is not null || property.InitOnly)
            Report(at, $"B1: property '{property.Name}' is declared get-only {Static(declared.IsStatic)}{T(declared.Type)} with getter {declared.GetterName}, and referenced otherwise");
    }

    /// <summary>⛔ D20, the body half (kb/Work PB6912): a readonly method of a record struct writes nothing through <c>this</c>. A store to (or the address of) <c>this</c> itself,
    /// or an instance field reached from <c>this</c> through instance fields of value type (<c>this.a.b</c> with <c>a</c> a struct), is CS1604 (its address, CS1605); C# reads the
    /// struct's <c>this</c> there as a readonly reference, and a field of a value-typed field is part of that same storage. A field of a reference-typed field is another object's.</summary>
    private void ReadOnlyThisWrite(EmitNode at, EmitPlace place, string what)
    {
        if (_method is not { IsReadOnly: true } || _isLambda) return;
        if (ThroughThis(place) is { } reached) Report(at, $"D20: the readonly method '{_method.Name}' {what} {reached} through this");
    }

    /// <summary>The storage of <c>this</c> a place names, as the message spells it, or null when the place is not <c>this</c>'s own storage (see <see cref="ReadOnlyThisWrite"/>).</summary>
    private string? ThroughThis(EmitPlace place) => place switch
    {
        ThisPlace => "this itself",
        FieldPlace { Field: { IsStatic: false } field, Instance: Load { Place: var inner } }
            when inner is ThisPlace || (inner is FieldPlace outer && EmitDeclarationChecker.IsValueType(_types, outer.Field.Type) && ThroughThis(inner) is not null)
            => $"the instance field '{field.Name}'",
        _ => null,
    };

    /// <summary>D20, the body half: a readonly method calls through <c>this</c> neither the setter of its type's auto-implemented property (CS1604) nor an instance method of its
    /// type that is not readonly (C# would call it on a defensive copy, CS8656, which no printer of the tree makes); an auto-implemented property's getter is readonly.</summary>
    private void ReadOnlyThisCall(EmitNode at, MethodRef method, EmitExpr? receiver)
    {
        if (_method is not { IsReadOnly: true } || _isLambda || receiver is not Load { Place: ThisPlace } || method.IsStatic || ModuleDeclOf(method.DeclaringType) is not { } decl) return;
        if (decl.AutoProperties.Any(p => p.SetterName == method.Name)) Report(at, $"D20: the readonly method '{_method.Name}' calls the setter {method.Name} through this");
        else if (decl.AutoProperties.Any(p => p.GetterName == method.Name)) return;
        // a get-only property's getter is no readonly member either: the node set states none (PropertyDecl), so C# would copy for it too
        else if (decl.Methods.Concat(decl.Properties.Where(p => p.ExplicitInterface is null).Select(EmitDeclarationChecker.Getter)).Any(m => m.Name == method.Name && !m.IsStatic && !m.IsReadOnly && m.Parameters.Length == method.ParameterTypes.Length
            && m.Parameters.Zip(method.ParameterTypes).All(x => EmitTypeText.Same(x.First.SignatureType, x.Second))))
            Report(at, $"D20: the readonly method '{_method.Name}' calls the instance method {method.Name} through this, which is not readonly");
    }

    /// <summary>A constructor of a module type is one it declares (<see cref="ConstructorDecl"/>, by its parameter types), or, when it declares none, the parameterless one C# gives
    /// a sealed class or a record struct; a static class has none (kb/Work PB6902).</summary>
    private void ModuleCtor(EmitNode at, CtorRef ctor)
    {
        if (ModuleDeclOf(ctor.DeclaringType) is not { } decl) return;
        var declared = decl.Constructors;
        bool exists = decl.Kind != TypeDeclKind.StaticClass && (declared.IsEmpty
            ? ctor.ParameterTypes.IsEmpty
            : declared.Any(c => c.Parameters.Length == ctor.ParameterTypes.Length && c.Parameters.Zip(ctor.ParameterTypes).All(x => EmitTypeText.Same(x.First.SignatureType, x.Second))));
        if (!exists)
            Report(at, $"B1: {T(ctor.DeclaringType)} has no constructor ({string.Join(", ", ctor.ParameterTypes.Select(T))}): a type has the constructors it declares, a sealed class or record struct that declares none the parameterless one, a static class none");
    }

    private static string Static(bool isStatic) => isStatic ? "static " : "";

    /// <summary>B12 (kb/Work PB6902): what is wrong with <paramref name="value"/> as the value a by-reference return hands its caller, or null. A by-reference return is
    /// <c>ref</c> of a place that outlives the call (C#'s ref-safety rules; a managed pointer to a local or an argument is invalid once its method returns): a static field, a field of an object (an instance of a reference type), a field of a struct place that itself outlives the call, an element of
    /// an array, or the variable a by-reference call of no by-reference argument returns. A local, a parameter, <c>this</c> and a field of a struct's <c>this</c> end with the
    /// call, so the node set returns none of them (CS8168, CS8166, CS8170); a value that is no <c>ref</c> of a place is no reference at all (CS8156).</summary>
    private string? RefReturnProblem(EmitExpr value) =>
        value is AddressOf { Kind: EmitRefKind.Ref, Place: var place } ? Escapes(place) : $"a by-reference return returns a {value.GetType().Name}, which is no ref of a place";

    private string? Escapes(EmitPlace place) => place switch
    {
        FieldPlace { Instance: null } => null,
        FieldPlace { Instance: AddressOf { Place: var outer } } => Escapes(outer),
        FieldPlace { Instance: { } instance, Field.Name: var name } => instance.Type is ByRefType || EmitDeclarationChecker.IsValueType(_types, instance.Type)
            ? $"the field '{name}' of a value of {T(instance.Type)} ends with the call" : null,
        ElementPlace => null,
        DerefPlace { ByRef: Call call } when !call.Args.Any(a => a is AddressOf) => null,
        DerefPlace => "a by-reference return returns the variable of a by-reference value other than a call of no by-reference argument",
        ThisPlace => "a by-reference return returns this, which ends with the call",
        LocalPlace l => $"a by-reference return returns the local '{l.Local.Name}', which ends with the call",
        ParamPlace p => $"a by-reference return returns the parameter '{p.Name}', which ends with the call",
        CapturedPlace c => $"a by-reference return returns the captured variable '{c.Variable.Name}'",
        _ => $"a by-reference return returns a {place.GetType().Name}",
    };

    private void Same(EmitNode at, EmitType actual, EmitType expected, string what)
    {
        if (!EmitTypeText.Same(actual, expected)) Report(at, $"{what} is {T(actual)}, expected {T(expected)}");
    }

    private void Boolean(EmitNode at, EmitType actual, string what) => Same(at, actual, new PrimitiveType(Primitive.Boolean), what);

    private void Integral(EmitNode at, EmitType actual, string what)
    {
        if (actual is not PrimitiveType { Kind: var kind } || !IsIntegral(kind) || kind is Primitive.Int128 or Primitive.UInt128)
            Report(at, $"{what} is {T(actual)}, expected an integer");
    }

    private static bool IsIntegral(Primitive p) =>
        p is Primitive.SByte or Primitive.Byte or Primitive.Int16 or Primitive.UInt16 or Primitive.Int32 or Primitive.UInt32 or Primitive.Int64 or Primitive.UInt64
            or Primitive.Int128 or Primitive.UInt128 or Primitive.Char;

    private static bool IsNumeric(Primitive p) => IsIntegral(p) || p is Primitive.Single or Primitive.Double or Primitive.Decimal;

    /// <summary>The primitives an operator node may take (<see cref="EmitOperators"/>): <c>bool</c> and the promotable numerics; not Int128, UInt128 or decimal (their
    /// operators are methods), not string or object.</summary>
    private static bool IsOperand(Primitive p) => p == Primitive.Boolean || EmitOperators.Promoted(p) is not null;

    /// <summary>A runtime enum, by the runtime's metadata: its <c>==</c> and <c>!=</c> compare the underlying integers in C# (ECMA-334 clause 12.12.6, the enumeration comparison
    /// operators) and are <c>ceq</c> of them in the CLI (ECMA-335 III.1.5: an enum is its underlying type on the stack), so the two back ends agree (kb/Work PB6906: the debug
    /// runner's <c>__dbgCause == DebugCause.StartProgram</c>).</summary>
    private static bool IsRuntimeEnum(EmitType type) => type is RuntimeType r && RuntimeInterfaceMembers.IsEnum(r.Type);

    /// <summary>Whether a value of <paramref name="type"/> is an object reference as far as the tree states (B13): no value type, generic parameter, by-ref or <c>void</c>, and a
    /// module type only when this module declares it or it is an object type the module does not declare (<see cref="EmitModule.OoTypes"/>), as B9 holds a null test.</summary>
    private bool IsReference(EmitType type) => type switch
    {
        GenericParameter or ByRefType => false,
        PrimitiveType { Kind: Primitive.Void } => false,
        ModuleType m => _ooTypes.Contains(m.QualifiedName) || (_types.TryGetValue(m.QualifiedName, out var decl) && decl.Kind != TypeDeclKind.RecordStruct),
        NullableType n => IsReference(n.Inner),
        _ => !EmitDeclarationChecker.IsValueType(_types, type),
    };

    /// <summary>An identity comparison: <c>==</c> or <c>!=</c> of two references of one type, which C# binds to reference equality and the CLI executes as <c>ceq</c>
    /// on two object references (ECMA-335 III.1.5, Table 4: <c>ceq</c> takes <c>O</c>, never a value type). Only these qualify: <c>object</c>, an array, and a module
    /// sealed class declaring no <c>op_Equality</c> or <c>op_Inequality</c> (it has no base class whose operator C# could bind, ECMA-334 clause 12.4.6).
    /// Everything else is refused: a record struct (C# binds its synthesized <c>op_Equality</c>; <c>ceq</c> has no value-type form), a generic parameter (CS0019 unconstrained), a by-ref, a generic instance or a runtime type other than an enum (whose kind and operators the tree
    /// does not state), and <c>string</c>, <c>Int128</c>, <c>UInt128</c> and <c>decimal</c>, whose equality is a call. Such an equality is an explicit <see cref="Call"/>.</summary>
    private bool IsReferenceComparison(EmitType type) => type switch
    {
        PrimitiveType p => p.Kind == Primitive.Object,
        ArrayType => true,
        ModuleType m => _types.TryGetValue(m.QualifiedName, out var decl) && decl.Kind == TypeDeclKind.SealedClass
            && !decl.Methods.Any(x => x.Name is "op_Equality" or "op_Inequality"),
        _ => false,
    };
}
