// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.Diagnostics;
using WiseOwl.Cobol.Analyzers;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary><see cref="DroppedStatementsAnalyzer"/> (WOCA0009) refuses a lowering's statements thrown away: a call whose value is <c>ImmutableArray&lt;EmitStmt&gt;</c> or
/// <c>Lowered</c>, written as a statement of its own (DESIGN-emit-tree.md section 4, "How a lowering hands back its statements").</summary>
public sealed class DroppedStatementsAnalyzerTests
{
    private const string Tree = """
        using System.Collections.Immutable;
        namespace WiseOwl.Cobol.Lowering.Tree
        {
            public abstract record EmitStmt;
            public abstract record EmitMember;
        }
        namespace WiseOwl.Cobol.Lowering
        {
            public readonly record struct Lowered(ImmutableArray<WiseOwl.Cobol.Lowering.Tree.EmitStmt> Statements, bool Transfers);
        }
        namespace Elsewhere
        {
            public readonly record struct Lowered(int Value);
            public abstract record EmitStmt;
        }
        """;

    private const string Caller = """
        using System.Collections.Immutable;
        using WiseOwl.Cobol.Lowering;
        using WiseOwl.Cobol.Lowering.Tree;
        class Move
        {
            ImmutableArray<EmitStmt> Statements() => [];
            Lowered Statement() => new([], false);
            ImmutableArray<EmitMember> Members() => [];
            Elsewhere.Lowered Other() => new(1);
            ImmutableArray<Elsewhere.EmitStmt> OtherStatements() => [];
            ImmutableArray<EmitStmt> Emit()
            {
                Statements();
                Statement();
                Members();
                Other();
                OtherStatements();
                _ = Statements();
                var kept = Statement();
                return [.. Statements(), .. kept.Statements];
            }
        }
        """;

    /// <summary>The diagnostics over the planted caller, as "line: id 'method'".</summary>
    private static IReadOnlyList<string> Analyze()
    {
        var compilation = CSharpCompilation.Create("WiseOwl.Cobol.Lowering",
            [CSharpSyntaxTree.ParseText(Tree, EditionCiteAnalyzerTests.Parse, path: "/repo/Tree.cs"), CSharpSyntaxTree.ParseText(Caller, EditionCiteAnalyzerTests.Parse, path: "/repo/Move.cs")],
            EditionCiteAnalyzerTests.Framework, new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Enable));
        var errors = compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).ToList();
        Assert.True(errors.Count == 0, "the planted source does not bind:\n" + string.Join("\n", errors.Take(20)));
        return [.. compilation.WithAnalyzers([new DroppedStatementsAnalyzer()]).GetAnalyzerDiagnosticsAsync().GetAwaiter().GetResult()
            .OrderBy(d => d.Location.GetLineSpan().StartLinePosition)
            .Select(d => $"{d.Location.GetLineSpan().StartLinePosition.Line + 1}: {d.Id} {d.GetMessage(System.Globalization.CultureInfo.InvariantCulture)}")];
    }

    private static string Dropped(int line, string method) =>
        $"{line}: WOCA0009 The statements '{method}' returns are discarded; place them in the body being built, or discard them explicitly with '_ ='";

    /// <summary>A dropped statement array and a dropped <c>Lowered</c> are refused; members, a same-named type of another namespace, an explicit discard and a value the caller
    /// places are not.</summary>
    [Fact]
    public void DroppedStatements_AreRefused_AndPlacedOrDiscardedOnesAreNot() =>
        Assert.Equal([Dropped(13, "Statements"), Dropped(14, "Statement")], Analyze());

    /// <summary>The rule is an error that no configuration lowers.</summary>
    [Fact]
    public void TheRule_IsAnUnconfigurableError() =>
        Assert.All(new DroppedStatementsAnalyzer().SupportedDiagnostics, d =>
        {
            Assert.Equal(DiagnosticSeverity.Error, d.DefaultSeverity);
            Assert.Contains(WellKnownDiagnosticTags.NotConfigurable, d.CustomTags);
        });
}
