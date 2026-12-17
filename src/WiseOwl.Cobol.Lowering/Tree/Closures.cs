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
/// over the same environment, as C# makes it.</para></summary>
internal static class Closures
{
    /// <summary><paramref name="scope"/> with each top-level local a lambda inside it reads converted to a captured variable: the statements as they were when there is none;
    /// else a for's variables captured in the for's environment, and the scope's own locals in the one <see cref="DisplayClassDecl"/> the result then is. The caller places a
    /// <see cref="DisplayClassDecl"/> in a block of its own where names declared after it reuse the variables' names (<see cref="NeedsBlock"/>).</summary>
    public static ImmutableArray<EmitStmt> Convert(EmitBuilder b, ImmutableArray<EmitStmt> scope)
    {
        if (!scope.Any(s => s is LocalDecl or For)) return scope;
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
        int? blockEnvironment = null;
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
        bool capturesThis = lambdas.Any(l => l.This && fields.Any(f => l.Locals.Contains(f.Id)));
        return [b.DisplayClass(opened, fields, capturesThis, b.Block(statements))];
    }

    /// <summary>Whether <see cref="Convert"/>'s result opens an environment over the scope's own locals, which then need a block of their own so that a later declaration of the same
    /// names is no redeclaration (the C# printer writes a <see cref="DisplayClassDecl"/>'s variables where it stands).</summary>
    public static bool NeedsBlock(ImmutableArray<EmitStmt> converted) => converted is [DisplayClassDecl];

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
