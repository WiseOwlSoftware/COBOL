// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The check of each parse-tree context that has one. A context type has at most one check, its fragment's gate's; the walk
/// goes through a context that has none.</summary>
internal sealed class ConstructGateMap
{
    private readonly Dictionary<Type, Func<ParserRuleContext, Descent>> _checks = [];

    /// <summary>The context types that have a check.</summary>
    public IEnumerable<Type> Contexts => _checks.Keys;

    /// <summary><paramref name="check"/> is asked of each <typeparamref name="T"/>, and the walk then visits its children.</summary>
    public void On<T>(Action<T> check) where T : ParserRuleContext => _checks.Add(typeof(T), ctx =>
    {
        check((T)ctx);
        return Descent.Children;
    });

    /// <summary><paramref name="check"/> is asked of each <typeparamref name="T"/> and decides whether the walk visits its
    /// children.</summary>
    public void On<T>(Func<T, Descent> check) where T : ParserRuleContext => _checks.Add(typeof(T), ctx => check((T)ctx));

    /// <summary>Check <paramref name="ctx"/>.</summary>
    public Descent Check(ParserRuleContext ctx) =>
        _checks.TryGetValue(ctx.GetType(), out var check) ? check(ctx) : Descent.Children;
}
