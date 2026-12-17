// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>Closure conversion of a scope's locals. A lambda that reads a local of the scope it is made in reads that variable itself, not a copy (ECMA-334 §12.21.6.2,
/// captured outer variables), so the tree states it: the variable becomes a captured variable of an environment, read and stored through <see cref="CapturedPlace"/> wherever the
/// scope names it, and a lambda that reads it names its environment (DESIGN-emit-tree.md, closures). An emitter builds the scope with ordinary locals, as the rule's own text
/// reads, and hands it here; a scope no lambda captures from comes back as it was.
/// <para>The environments are C#'s scopes. A local the scope declares at its top level by a <see cref="LocalDecl"/> is captured in one environment opened over the scope
/// (<see cref="DisplayClassDecl"/>), its declaration's value a store of the captured variable. The variables of a top-level <see cref="For"/> are one variable for the whole loop
/// (ECMA-334 §13.9.4), captured in an environment of the for's own, opened at its entry (<see cref="For.Environment"/>), so a lambda made in the loop's body is made once per pass
/// over the same environment, as C# makes it.</para>
/// <para>A lambda's own parameters are variables of its body's scope (ECMA-334 §12.21.6.2): <see cref="Lambda"/> builds a lambda whose body names them as ordinary locals, and a
/// parameter a lambda nested in it reads is captured in the body's environment (<see cref="CapturedParameter"/>, rule B21), copied in at the lambda's entry as C# copies it; the
/// others are read as the parameters they are (<see cref="ParamPlace"/>).</para></summary>
internal static class Closures
{
    /// <summary><paramref name="scope"/> with each top-level local a lambda inside it reads converted to a captured variable: the statements as they were when there is none;
    /// else a for's variables captured in the for's environment, and the scope's own locals in the one <see cref="DisplayClassDecl"/> the result then is. The caller places a
    /// <see cref="DisplayClassDecl"/> in a block of its own where names declared after it reuse the variables' names (<see cref="NeedsBlock"/>).</summary>
    public static ImmutableArray<EmitStmt> Convert(EmitBuilder b, ImmutableArray<EmitStmt> scope) => Convert(b, scope, []);

    /// <summary>A lambda of <paramref name="delegateType"/> whose <paramref name="body"/> reads and stores its parameters as the locals <paramref name="parameters"/>, one per
    /// parameter in order, under the parameter's name and type: the body converted as <see cref="Convert(EmitBuilder, ImmutableArray{EmitStmt})"/> converts a scope, with each
    /// parameter a lambda inside it reads captured in the body's environment, and every other read of a parameter a read of the parameter itself. The lambda states no
    /// environment of its own; the scope it is made in states the one it reads, when that scope is converted in turn.</summary>
    public static Lambda Lambda(EmitBuilder b, ImmutableArray<Local> parameters, ImmutableArray<EmitStmt> body, EmitType delegateType, bool isStatic) =>
        b.Lambda(null, [.. parameters.Select(p => b.Stamp(new ParameterDecl(p.Name, p.Type, Nullability.Oblivious, null)))], b.Block(Body(b, parameters, body)), delegateType, isStatic);

    /// <summary>The statements of a method's or a lambda's <paramref name="body"/> that reads and stores its parameters as the locals <paramref name="parameters"/>, one per parameter
    /// in order, under the parameter's name and type: the body converted as <see cref="Convert(EmitBuilder, ImmutableArray{EmitStmt})"/> converts a scope, with each parameter a lambda
    /// inside it reads captured in the body's environment (<see cref="CapturedParameter"/>, rule B21), and every other read of a parameter a read of the parameter itself
    /// (<see cref="ParamPlace"/>; in the body of one of its local functions, <see cref="EnclosingParamPlace"/>, rule B19). A by-reference parameter is never captured (CS1628): the
    /// body's lambdas read none.</summary>
    public static ImmutableArray<EmitStmt> Body(EmitBuilder b, ImmutableArray<Local> parameters, ImmutableArray<EmitStmt> body)
    {
        var converted = Convert(b, body, parameters);
        var index = new Dictionary<int, int>();
        for (int i = 0; i < parameters.Length; i++) index.Add(parameters[i].Id, i);
        object? Parameter(object node) => node switch
        {
            LocalPlace l when index.TryGetValue(l.Local.Id, out int i) => new ParamPlace(i, l.Local.Name, l.Local.Type) { Origin = l.Origin },
            LocalFunctionDecl function => function with { Body = EmitRewrite.Rewrite(function.Body, Enclosing) },
            _ => null,
        };
        object? Enclosing(object node) =>
            node is LocalPlace l && index.TryGetValue(l.Local.Id, out int i) ? new EnclosingParamPlace(i, l.Local.Name, l.Local.Type) { Origin = l.Origin } : null;
        return [.. converted.Select(s => EmitRewrite.Rewrite(s, Parameter))];
    }

    private static ImmutableArray<EmitStmt> Convert(EmitBuilder b, ImmutableArray<EmitStmt> scope, ImmutableArray<Local> parameters)
    {
        if (!scope.Any(s => s is LocalDecl or For) && parameters.IsEmpty) return scope;
        // what each lambda of the scope reads: the locals, and whether it reads this
        var lambdas = scope.SelectMany(Find<Lambda>).Select(lambda =>
        {
            var places = Find<EmitPlace>(lambda.Body);
            return (Locals: places.OfType<LocalPlace>().Select(l => l.Local.Id).ToHashSet(), This: places.Any(p => p is ThisPlace));
        }).ToList();
        var read = lambdas.SelectMany(l => l.Locals).ToHashSet();
        // the environment of each captured variable: one per for that declares one, and one for the scope's own declarations
        var environmentOf = new Dictionary<int, int>();
        var forEnvironments = new Dictionary<For, int>(ReferenceEqualityComparer.Instance);
        var blockCaptured = ImmutableArray.CreateBuilder<Local>();
        var capturedParameters = ImmutableArray.CreateBuilder<CapturedParameter>();
        int? blockEnvironment = null;
        for (int i = 0; i < parameters.Length; i++)
            if (read.Contains(parameters[i].Id))
            {
                blockEnvironment ??= b.NewEnvironment();
                environmentOf[parameters[i].Id] = blockEnvironment.Value;
                capturedParameters.Add(b.Stamp(new CapturedParameter(i, parameters[i])));
            }
        foreach (var statement in scope)
            switch (statement)
            {
                case LocalDecl d when read.Contains(d.Local.Id):
                    blockEnvironment ??= b.NewEnvironment();
                    environmentOf[d.Local.Id] = blockEnvironment.Value;
                    blockCaptured.Add(d.Local);
                    break;
                case For f when f.Init.Any(i => read.Contains(i.Local.Id)):
                    int environment = b.NewEnvironment();
                    forEnvironments[f] = environment;
                    foreach (var init in f.Init) environmentOf[init.Local.Id] = environment;
                    break;
            }
        if (environmentOf.Count == 0) return scope;
        var forEnvironmentIds = forEnvironments.Values.ToHashSet();

        object? Map(object node) => node switch
        {
            LocalPlace l when environmentOf.TryGetValue(l.Local.Id, out int environment) => new CapturedPlace(environment, l.Local) { Origin = l.Origin },
            Lambda lambda => Captures(lambda),
            _ => null,
        };
        Lambda Captures(Lambda lambda)
        {
            var body = EmitRewrite.Rewrite(lambda.Body, Map);
            if (ReferenceEquals(body, lambda.Body) || lambda.EnvironmentId is not null) return ReferenceEquals(body, lambda.Body) ? lambda : lambda with { Body = body };
            // the lambda names the innermost environment it reads: a for's, inside the scope's own
            var environments = Find<CapturedPlace>(body).Select(p => p.EnvironmentId).Where(forEnvironmentIds.Contains).ToList();
            return lambda with { Body = body, EnvironmentId = environments.Count > 0 ? environments[0] : blockEnvironment };
        }

        var converted = ImmutableArray.CreateBuilder<EmitStmt>(scope.Length);
        foreach (var statement in scope)
            switch (statement)
            {
                case LocalDecl d when environmentOf.ContainsKey(d.Local.Id):
                    if (d.Init is { } value)
                        converted.Add(new ExprStmt(new Store(new CapturedPlace(blockEnvironment!.Value, d.Local) { Origin = d.Origin }, EmitRewrite.Rewrite(value, Map)) { Origin = d.Origin })
                            { Origin = d.Origin, Comments = d.Comments });
                    else if (!d.Comments.IsEmpty)
                        throw new InvalidOperationException($"Closures: the captured local '{d.Local.Name}' is declared with a comment and no value, which no statement keeps");
                    break;
                case For f when forEnvironments.TryGetValue(f, out int environment):
                    // the variables' declarations stay the for's; every read and store of them in the loop is the environment's
                    converted.Add(f with
                    {
                        Init = [.. f.Init.Select(i => i.Init is { } value ? i with { Init = EmitRewrite.Rewrite(value, Map) } : i)],
                        Condition = EmitRewrite.Rewrite(f.Condition, Map),
                        Step = EmitRewrite.Rewrite(f.Step, Map),
                        Body = EmitRewrite.Rewrite(f.Body, Map),
                        Environment = environment,
                    });
                    break;
                default:
                    converted.Add(EmitRewrite.Rewrite(statement, Map));
                    break;
            }
        var statements = converted.ToImmutable();
        if (blockEnvironment is not { } opened) return statements;
        // the environment holds this when a lambda that captures from it reads this
        var fields = blockCaptured.ToImmutable();
        var held = capturedParameters.ToImmutable();
        bool capturesThis = lambdas.Any(l => l.This && (fields.Any(f => l.Locals.Contains(f.Id)) || held.Any(p => l.Locals.Contains(p.Variable.Id))));
        return [b.DisplayClass(opened, fields, capturesThis, b.Block(statements), held)];
    }

    /// <summary>Whether <see cref="Convert"/>'s result opens an environment over the scope's own locals, which then need a block of their own so that a later declaration of the same
    /// names is no redeclaration (the C# printer writes a <see cref="DisplayClassDecl"/>'s variables where it stands).</summary>
    public static bool NeedsBlock(ImmutableArray<EmitStmt> converted) => converted is [DisplayClassDecl];

    /// <summary>Whether a lambda of the environment <paramref name="environment"/> under <paramref name="scope"/> reads <c>this</c>: a for's environment (<see cref="For.Environment"/>)
    /// then holds it, as a <see cref="DisplayClassDecl"/> states it does, so the lambda's method reaches the instance.</summary>
    public static bool CapturesThis(int environment, EmitNode scope) =>
        Find<Lambda>(scope).Any(l => l.EnvironmentId == environment && Find<ThisPlace>(l.Body).Count > 0);

    /// <summary>Every node of kind <typeparamref name="T"/> at or under <paramref name="root"/>, through the generated walk of each kind's state.</summary>
    private static List<T> Find<T>(object root) where T : class
    {
        var found = new List<T>();
        new Collector<T>(found).Child("", root);
        return found;
    }

    private sealed class Collector<T>(List<T> found) : IEmitShapeSink where T : class
    {
        public void Begin(string kind) { }
        public void End() { }
        public void Scalar(string name, object? value) { }
        public void BeginList(string name, int count) { }
        public void EndList() { }
        public void ScalarItem(object? value) { }
        public void Item(object? node) => Child("", node);

        public void Child(string name, object? node)
        {
            if (node is null) return;
            if (node is T t) found.Add(t);
            EmitShape.Describe(node, this);
        }
    }
}
