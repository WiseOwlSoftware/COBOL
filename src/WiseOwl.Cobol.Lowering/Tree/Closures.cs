// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE CLOSURE CONVERSION: every variable a lambda names and does not declare is a captured variable of a closure environment, for every back end (kb/Work PB8590). A lambda that names a local or a
/// parameter of a function around it names that variable itself, not a copy (ECMA-334 §12.21.6.2, captured outer variables). An emitter states such a use as the ordinary place the variable is, wherever
/// it stands, and never asks whether a lambda captures: <see cref="Convert(EmitModule)"/> is the one pass over the finished module (<see cref="Lowerer"/>) that finds each such variable, makes it a
/// captured variable, read and stored through a <see cref="CapturedPlace"/> wherever it is named, and states the environment of each lambda (DESIGN-emit-tree.md, closures). A variable of another method
/// left as it is in a lambda would print as C# that captures it and as IL that gives the lambda a variable nothing stores, so the conversion is of the module, not of the statements that expect a lambda.
/// <para>The environments are C#'s scopes. The captured locals a block declares are the variables of one environment over the block (<see cref="DisplayClassDecl"/>), a declaration's value a store of the
/// captured variable. The variables of a <see cref="For"/> are one variable for the whole loop (ECMA-334 §13.9.4), captured in an environment of the for's own, opened at its entry
/// (<see cref="For.Environment"/>), so a lambda made in the loop's body is made once per pass over the same environment, as C# makes it. A variable an expression, a pattern or a catch declares has no
/// statement an environment stands over: a lambda that names one is refused here, and its emitter declares a local for it.</para>
/// <para>A parameter a lambda inside its function names is captured in an environment over the function's body, copied in at the entry as C# copies it (<see cref="CapturedParameter"/>, rule B21). An emitter
/// names it as in the function's own body: a <see cref="ParamPlace"/>, or an <see cref="EnclosingParamPlace"/> in a local function. A name is that of one variable where it stands (rule B22), so the index
/// and the name say which function's parameter is meant. An emitter that builds a body before its parameters are declared names them as locals, and <see cref="Lambda"/> or <see cref="Body"/> makes each
/// the parameter.</para>
/// </summary>
internal static class Closures
{
    /// <summary>A lambda of <paramref name="delegateType"/> whose <paramref name="body"/> names its parameters as the locals <paramref name="parameters"/>, one per parameter in order, under the
    /// parameter's name and type (<see cref="Body"/>).</summary>
    public static Lambda Lambda(EmitBuilder b, ImmutableArray<Local> parameters, ImmutableArray<EmitStmt> body, EmitType delegateType, bool isStatic) =>
        b.Lambda(null, [.. parameters.Select(p => b.Stamp(new ParameterDecl(p.Name, p.Type, Nullability.Oblivious, null)))], b.Block(Body(parameters, body)), delegateType, isStatic);

    /// <summary>The statements of a method's or a lambda's <paramref name="body"/> that names its parameters as the locals <paramref name="parameters"/>, one per parameter in order, under the
    /// parameter's name and type, with each the parameter itself: a <see cref="ParamPlace"/>, and in the body of one of its local functions an <see cref="EnclosingParamPlace"/> (rule B19).</summary>
    public static ImmutableArray<EmitStmt> Body(ImmutableArray<Local> parameters, ImmutableArray<EmitStmt> body)
    {
        var index = new Dictionary<int, int>();
        for (int i = 0; i < parameters.Length; i++) index.Add(parameters[i].Id, i);
        object? InBody(object node) => node switch
        {
            LocalPlace { Local: var local } place when index.TryGetValue(local.Id, out int i) => new ParamPlace(i, local.Name, local.Type) { Origin = place.Origin },
            LocalFunctionDecl function => function with { Body = EmitRewrite.Rewrite(function.Body, InFunction) },
            Lambda lambda => Unshadowed(lambda),
            _ => null,
        };
        object? InFunction(object node) => node switch
        {
            LocalPlace { Local: var local } place when index.TryGetValue(local.Id, out int i) => new EnclosingParamPlace(i, local.Name, local.Type) { Origin = place.Origin },
            Lambda lambda => Unshadowed(lambda),
            _ => null,
        };
        // a lambda whose own parameter has the name of one of these may stand here when it does not name this one: the name is its own there (rule B22)
        object? Unshadowed(Lambda lambda) =>
            parameters.FirstOrDefault(p => lambda.Parameters.Any(own => own.Name == p.Name) && EmitWalk.Find<LocalPlace>(lambda.Body).Exists(named => named.Local.Id == p.Id)) is { } hidden
                ? throw new InvalidOperationException($"Closures: a lambda names the parameter '{hidden.Name}' of the function around it, which a parameter of its own hides (rule B22)") : null;
        return parameters.IsEmpty ? body : [.. body.Select(s => EmitRewrite.Rewrite(s, InBody))];
    }

    /// <summary><paramref name="module"/> with the variables its lambdas capture converted, in every body it holds.</summary>
    public static EmitModule Convert(EmitModule module)
    {
        return DeepStack.Run(() => module with
        {
            Units = [.. module.Units.Select(unit => unit with { Body = Convert(unit.Body) })],
            Declaration = module.Declaration with { Types = Each(module.Declaration.Types, Type) },
        });

        static TypeDecl Type(TypeDecl type) =>
            Each(type.Members, static member => member is TypeDecl nested ? Type(nested) : Convert(member)) is var members && members == type.Members ? type : type with { Members = members };
    }

    /// <summary>The list with each item replaced by what <paramref name="map"/> returns for it; the very same list when every item comes back as it was.</summary>
    private static ImmutableArray<T> Each<T>(ImmutableArray<T> items, Func<T, T> map) where T : class
    {
        if (items.IsDefault) return items;
        ImmutableArray<T>.Builder? changed = null;
        for (int i = 0; i < items.Length; i++)
            if (map(items[i]) is var mapped && !ReferenceEquals(mapped, items[i])) (changed ??= items.ToBuilder())[i] = mapped;
        return changed is null ? items : changed.ToImmutable();
    }

    /// <summary><paramref name="body"/>, a member or a whole body of one, with the variables its lambdas capture converted; <paramref name="body"/> itself when no lambda captures one.</summary>
    /// <exception cref="InvalidOperationException">A lambda names a variable that an expression, a pattern or a catch declares, or a by-reference parameter.</exception>
    public static T Convert<T>(T body) where T : EmitNode => new Conversion().Of(body);

    /// <summary>Whether a lambda of the environment <paramref name="environment"/> under <paramref name="scope"/> reads <c>this</c>: the environment then holds it, so the lambda's method reaches the
    /// instance. A <see cref="DisplayClassDecl"/> states the answer; a for's environment (<see cref="For.Environment"/>) has none to state it, and the IL emitter asks.</summary>
    public static bool CapturesThis(int environment, EmitNode scope) =>
        EmitWalk.Find<Lambda>(scope).Any(l => l.EnvironmentId == environment && EmitWalk.Find<ThisPlace>(l.Body).Count > 0);

    /// <summary>A function whose body holds a node: a method, a constructor, a lambda or a local function.</summary>
    private sealed record Function(EmitNode Node, ImmutableArray<ParameterDecl> Parameters, Block Body)
    {
        public static Function? Of(EmitNode node) => node switch
        {
            Lambda l => new(l, l.Parameters, l.Body),
            LocalFunctionDecl f => new(f, f.Parameters, f.Body),
            MethodDecl m => new(m, m.Parameters, m.Body),
            ConstructorDecl c => new(c, c.Parameters, c.Body),
            _ => null,
        };

        public bool Has(int index, string name) => index >= 0 && index < Parameters.Length && Parameters[index].Name == name;
    }

    /// <summary>The conversion of one body: a walk that finds what its lambdas capture, and a rewrite when they capture anything.</summary>
    private sealed class Conversion
    {
        private readonly List<Function> _functions = [];               // the functions around the node, outermost first
        private readonly HashSet<int> _captured = [];                  // the locals a lambda names and does not declare
        private readonly Dictionary<int, EmitNode?> _declaredIn = [];  // the innermost lambda around each local's declaration, null for none
        private readonly Dictionary<int, string> _inExpression = [];   // the locals no statement of a block or a for declares, with what does
        private readonly Dictionary<EmitNode, SortedDictionary<int, Local?>> _parameters =
            new(ReferenceEqualityComparer.Instance);                   // each function's parameters a lambda inside it names, by index, and the captured variable of each once its environment is open
        private readonly Dictionary<int, int> _environmentOf = [];     // the environment of each captured variable, by the variable's id, once it is open
        private readonly List<int> _open = [];                         // the environments open where the rewrite stands, outermost first
        private int _environments;                                     // how many environments the body has: their ids are of one body
        private int _nextLocal;                                        // an id no local the body names has

        public T Of<T>(T body) where T : EmitNode
        {
            EmitWalk.Walk(body, Enter);
            if (_captured.Count == 0 && _parameters.Count == 0) return body;
            foreach (int id in _captured)
                if (_inExpression.TryGetValue(id, out string? declared))
                    throw new InvalidOperationException($"Closures: a lambda names {declared}, over which no environment can stand: its emitter declares a local for it");
            return Rewrite(body);
        }

        // ── what the lambdas capture ─────────────────────────────────────────────────────────────────────────────────────────────────────────

        private bool Enter(EmitNode node)
        {
            if (Function.Of(node) is { } function)
            {
                if (node is Lambda { EnvironmentId: not null }) throw Stated(node);
                _functions.Add(function);
                EmitWalk.Walk(function.Body, Enter);
                _functions.RemoveAt(_functions.Count - 1);
                return false;
            }
            switch (node)
            {
                case LocalDecl d: Declared(d.Local); break;
                case CatchClause { Variable: { } v }: InExpression(v, "a catch declares"); break;
                case IsPattern { Designation: { } v }: InExpression(v, "a pattern declares"); break;
                case AddressOf { Declares: true, Place: LocalPlace { Local: var v } }: InExpression(v, "an out argument declares"); break;
                case DisplayClassDecl or CapturedPlace or For { Environment: not null }:
                    throw Stated(node);
                case LocalPlace p:
                    Named(p.Local);
                    if (_declaredIn.TryGetValue(p.Local.Id, out var declaring) && !ReferenceEquals(declaring, InnermostLambda)) _captured.Add(p.Local.Id);
                    break;
                case ParamPlace or EnclosingParamPlace when Parameter((EmitPlace)node) is { FromLambda: true } named:
                    if (named.Owner.Parameters[named.Index] is { RefKind: not EmitRefKind.None } byReference)
                        throw new InvalidOperationException($"Closures: a lambda names the by-reference parameter '{byReference.Name}', which none captures (C# CS1628)");
                    if (!_parameters.TryGetValue(named.Owner.Node, out var captured)) _parameters.Add(named.Owner.Node, captured = []);
                    captured.TryAdd(named.Index, null);
                    break;
            }
            return true;
        }

        private static InvalidOperationException Stated(EmitNode node) =>
            new($"Closures: an emitter built a {node.GetType().Name} of a closure environment, which this pass alone opens");

        private EmitNode? InnermostLambda => _functions.FindLast(static f => f.Node is Lambda)?.Node;

        /// <summary>The function whose parameter <paramref name="place"/> names, the parameter's index, and whether a lambda inside that function names it. A <see cref="ParamPlace"/> is a parameter of the
        /// innermost function, or of one around it that only lambdas separate it from; an <see cref="EnclosingParamPlace"/> is one of the function around the local function it stands in. Null when no
        /// such function has the parameter, which the checker reports.</summary>
        private (Function Owner, int Index, bool FromLambda)? Parameter(EmitPlace place)
        {
            var (index, name) = place switch { ParamPlace p => (p.Index, p.Name), EnclosingParamPlace e => (e.Index, e.Name), _ => throw new ArgumentException("no parameter", nameof(place)) };
            int at = _functions.Count - 1;
            bool fromLambda = false;
            if (place is EnclosingParamPlace)
            {
                for (; at >= 0 && _functions[at].Node is not LocalFunctionDecl; at--) fromLambda = true;
                at--;
            }
            else
                for (; at >= 0 && _functions[at].Node is Lambda && !_functions[at].Has(index, name); at--) fromLambda = true;
            return at >= 0 && _functions[at].Has(index, name) ? (_functions[at], index, fromLambda) : null;
        }

        private void Named(Local local) => _nextLocal = Math.Max(_nextLocal, local.Id + 1);

        private void Declared(Local local)
        {
            Named(local);
            _declaredIn[local.Id] = InnermostLambda;
        }

        private void InExpression(Local local, string declares)
        {
            Declared(local);
            _inExpression[local.Id] = $"the variable '{local.Name}' that {declares}";
        }

        // ── the rewrite ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

        private T Rewrite<T>(T node) where T : class => EmitRewrite.Rewrite(node, Map);

        private bool Captured(LocalDecl declaration) => _captured.Contains(declaration.Local.Id);

        private object? Map(object node) => node switch
        {
            EmitValue => node,
            LocalPlace l => Variable(l, l.Local),
            ParamPlace or EnclosingParamPlace => Parameter((EmitPlace)node) is { } named && _parameters.TryGetValue(named.Owner.Node, out var captured)
                ? Variable((EmitPlace)node, captured.GetValueOrDefault(named.Index)) : null,
            Lambda l => BodyOf(l) is var body && ReferenceEquals(body, l.Body) ? l : OfItsEnvironment(l with { Body = body }),
            LocalFunctionDecl f => f with { Body = BodyOf(f) },
            MethodDecl m => m with { Body = BodyOf(m) },
            ConstructorDecl c => c with { Body = BodyOf(c) },
            Block b when b.Statements.Any(s => s is LocalDecl d && Captured(d)) => Opened(b, []),
            For f when f.Init.Any(Captured) => Over(f),
            LocalDecl d when Captured(d) => throw new InvalidOperationException($"Closures: the captured local '{d.Local.Name}' is declared by no statement of a block"),
            _ => null,
        };

        /// <summary><paramref name="place"/> as the captured variable <paramref name="variable"/> of its open environment, or null when the variable is none.</summary>
        private CapturedPlace? Variable(EmitPlace place, Local? variable) =>
            variable is not null && _environmentOf.TryGetValue(variable.Id, out int environment) ? new CapturedPlace(environment, variable) { Origin = place.Origin } : null;

        /// <summary>The body of the function <paramref name="node"/>, in an environment that holds the parameters a lambda in it names when one does.</summary>
        private Block BodyOf(EmitNode node)
        {
            var function = Function.Of(node)!;
            _functions.Add(function);
            Block body;
            if (_parameters.TryGetValue(node, out var captured))
            {
                foreach (int index in captured.Keys.ToList()) captured[index] = new Local(_nextLocal++, function.Parameters[index].Name, function.Parameters[index].Type);
                body = Opened(function.Body, [.. captured.Select(p => new CapturedParameter(p.Key, p.Value!) { Origin = function.Body.Origin })]);
            }
            else body = Rewrite(function.Body);
            _functions.RemoveAt(_functions.Count - 1);
            return body;
        }

        /// <summary><paramref name="lambda"/>, its body converted, of the innermost environment open where it is made that it reads, if any.</summary>
        private Lambda OfItsEnvironment(Lambda lambda)
        {
            var read = EmitWalk.Find<CapturedPlace>(lambda.Body).Select(p => p.EnvironmentId).ToHashSet();
            int innermost = _open.FindLastIndex(read.Contains);
            return innermost < 0 ? lambda : lambda with { EnvironmentId = _open[innermost] };
        }

        /// <summary><paramref name="block"/> with its statements in an environment of its own, of the captured parameters <paramref name="parameters"/> and the captured locals the statements declare.</summary>
        private Block Opened(Block block, ImmutableArray<CapturedParameter> parameters)
        {
            int environment = _environments++;
            ImmutableArray<Local> fields = [.. block.Statements.OfType<LocalDecl>().Where(Captured).Select(d => d.Local)];
            if (fields.FirstOrDefault(f => f.Type is ByRefType) is { } reference)
                throw new InvalidOperationException($"Closures: a lambda names the local '{reference.Name}', a reference, which none captures (C# CS8175)");
            foreach (var variable in fields.Concat(parameters.Select(p => p.Variable))) _environmentOf[variable.Id] = environment;
            _open.Add(environment);
            var statements = ImmutableArray.CreateBuilder<EmitStmt>(block.Statements.Length);
            ImmutableArray<Comment> waiting = [];   // the comments of a declaration without a value, which leaves no statement: they go to the next one
            foreach (var statement in block.Statements)
            {
                EmitStmt converted;
                if (statement is not LocalDecl declaration || !Captured(declaration)) converted = Rewrite(statement);
                else if (declaration.Init is { } value)
                    converted = new ExprStmt(new Store(new CapturedPlace(environment, declaration.Local) { Origin = declaration.Origin }, Rewrite(value)) { Origin = declaration.Origin })
                        { Origin = declaration.Origin, Comments = declaration.Comments };
                else
                {
                    waiting = waiting.AddRange(declaration.Comments);
                    continue;
                }
                statements.Add(waiting.IsEmpty ? converted : converted with { Comments = waiting.AddRange(converted.Comments) });
                waiting = [];
            }
            _open.RemoveAt(_open.Count - 1);
            var scope = new Block(statements.ToImmutable()) { Origin = block.Origin };
            return block with { Statements = [new DisplayClassDecl(environment, fields, CapturesThis(environment, scope), scope) { Origin = block.Origin, Parameters = parameters }] };
        }

        /// <summary>The for <paramref name="f"/> with its variables captured in an environment of its own. Their declarations stay the for's; every read and store of them in the loop is the
        /// environment's.</summary>
        private For Over(For f)
        {
            int environment = _environments++;
            foreach (var init in f.Init) _environmentOf[init.Local.Id] = environment;
            _open.Add(environment);
            var converted = f with
            {
                Init = [.. f.Init.Select(i => i.Init is { } value ? i with { Init = Rewrite(value) } : i)],
                Condition = Rewrite(f.Condition),
                Step = Rewrite(f.Step),
                Body = Rewrite(f.Body),
                Environment = environment,
            };
            _open.RemoveAt(_open.Count - 1);
            return converted;
        }
    }
}
