// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ WHICH BOUND STATEMENTS ARE LAYERS OF ONE WRITTEN STATEMENT IS A FACT OF THE NODE TYPES (<see cref="IStatementLayer"/>,
/// DESIGN-architecture-review.md §8.5), never a hand list a walk keeps. Every statement node that carries another statement is
/// either a layer or an owner of nested statements listed here with its reason, so a new wrapper cannot compile clean while the
/// walks that ask what one written statement is made of treat it as a leaf.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class StatementLayerDriftTests
{
    /// <summary>The statement nodes that carry statements which are statements of their own (a branch, a loop body, a phrase's
    /// imperative statements, a declarative's body), each with why it is no layer.</summary>
    private static readonly Dictionary<string, string> NestedStatementOwners = new(StringComparer.Ordinal)
    {
        ["BoundAccept"] = "Store, the verb's own store of the accepted value",
        ["BoundCallProgram"] = "its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundCommunicationStatement"] = "its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundCorresponding"] = "PairIdentification, the identification of each pair's operands, the verb's own work",
        ["BoundDeferredToExpansion"] = "Bound, the statement the verb binder built, kept for the skeleton's walk and never emitted",
        ["BoundEvaluate"] = "its WHEN OTHER branch",
        ["BoundExceptionPerform"] = "its body and its FINALLY body",
        ["BoundGoback"] = "the verb's own implicit MOVE (ReturningMove), which the statement's walks plan on their own",
        ["BoundHoldTableAll"] = "Copy, the copy of one element, the verb's own work run once per element",
        ["BoundIf"] = "its THEN and ELSE branches",
        ["BoundInlinePerform"] = "its loop body",
        ["BoundKeyedDeleteFile"] = "its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundKeyedRead"] = "the verb's own implicit MOVE (IntoMove), which the statement's walks plan on their own; and its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundKeyedRewrite"] = "the verb's own implicit MOVE (FromMove), which the statement's walks plan on their own",
        ["BoundKeyedWrite"] = "the verb's own implicit MOVE (FromMove), which the statement's walks plan on their own",
        ["BoundRead"] = "the verb's own implicit MOVE (IntoMove), which the statement's walks plan on their own; and its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundReceiveMessage"] = "its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundRelease"] = "the verb's own implicit MOVE (FromMove), which the statement's walks plan on their own",
        ["BoundReturn"] = "the verb's own implicit MOVE (IntoMove), which the statement's walks plan on their own; and its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundRewrite"] = "the verb's own implicit MOVE (FromMove), which the statement's walks plan on their own",
        ["BoundSearch"] = "its AT END branch",
        ["BoundSendResponse"] = "its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundSendToServer"] = "its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundStringStmt"] = "its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundUnstringStmt"] = "its conditional phrases' imperative statements, statements of their own run when the phrase is",
        ["BoundWrite"] = "the verb's own implicit MOVE (FromMove), which the statement's walks plan on their own; and its conditional phrases' imperative statements, statements of their own run when the phrase is",
    };

    private static bool CarriesStatement(Type t)
    {
        if (typeof(BoundStatement).IsAssignableFrom(t)) return true;
        if (t.IsGenericType && t.GetGenericArguments().Any(CarriesStatement)) return true;
        return t.IsArray && CarriesStatement(t.GetElementType()!);
    }

    private static IEnumerable<Type> StatementNodes() =>
        typeof(BoundStatement).Assembly.GetTypes()
            .Where(t => t.IsClass && !t.IsAbstract && typeof(BoundStatement).IsAssignableFrom(t) && t != typeof(BoundStatement));

    private static bool HoldsAStatement(Type t) =>
        t.GetProperties(BindingFlags.Instance | BindingFlags.Public).Any(p => CarriesStatement(p.PropertyType));

    [Fact]
    public void EveryStatementThatCarriesAStatement_IsALayerOrAListedOwner()
    {
        var carriers = StatementNodes().Where(HoldsAStatement).ToList();
        Assert.NotEmpty(carriers);
        var unclassified = carriers
            .Where(t => !typeof(IStatementLayer).IsAssignableFrom(t) && !NestedStatementOwners.ContainsKey(t.Name))
            .Select(t => t.Name).Order(StringComparer.Ordinal).ToList();
        Assert.True(unclassified.Count == 0,
            "A bound statement that carries a statement is a layer of the written statement (implement IStatementLayer) or owns "
            + "nested statements of their own (list it with its reason): " + string.Join(", ", unclassified));
        var stale = NestedStatementOwners.Keys.Where(k => !carriers.Any(t => t.Name == k)).ToList();
        Assert.True(stale.Count == 0, "listed but no longer a statement carrying a statement: " + string.Join(", ", stale));
    }

    /// <summary>A layer is a layer and not also an owner; and the six the binder makes are layers.</summary>
    [Fact]
    public void TheLayers_AreTheWrappersTheBinderMakes()
    {
        var layers = StatementNodes().Where(t => typeof(IStatementLayer).IsAssignableFrom(t)).Select(t => t.Name).Order(StringComparer.Ordinal);
        Assert.Equal(
            [nameof(BoundActivationSite), nameof(BoundDebugTriggered), nameof(BoundEcChecked), nameof(BoundImplicitSeries),
             nameof(BoundReceiverBrackets), nameof(BoundSequence)],
            layers);
        Assert.Empty(NestedStatementOwners.Keys.Intersect(layers));
    }
}
