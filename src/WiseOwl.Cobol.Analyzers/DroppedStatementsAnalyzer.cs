// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.Diagnostics;
using Microsoft.CodeAnalysis.Operations;

namespace WiseOwl.Cobol.Analyzers;

/// <summary>⛔ THE STATEMENTS A LOWERING RETURNS ARE PLACED, NEVER DROPPED (WOCA0009; docs/rearchitecture/DESIGN-emit-tree.md section 4, "How a lowering hands back its
/// statements"). A statement's lowering returns its nodes (<c>ImmutableArray&lt;EmitStmt&gt;</c>, or the statement visitor's <c>Lowered</c>), and the caller places them in the body it
/// builds; nothing records them on the side. A call whose result is such a value, written as a statement of its own, throws the statements away: the program would silently lose
/// a store, a raise or a whole nested statement, and nothing else would say so. The rule: an expression statement is not a call whose type is
/// <c>ImmutableArray&lt;EmitStmt&gt;</c> (of the tree's <c>EmitStmt</c>) or <c>Lowered</c> (of the lowering's namespace). A caller that truly has nothing to place says so with a
/// discard (<c>_ = …</c>), which names the decision.</summary>
[DiagnosticAnalyzer(LanguageNames.CSharp)]
public sealed class DroppedStatementsAnalyzer : DiagnosticAnalyzer
{
    /// <summary>A lowering's statements discarded by an expression statement.</summary>
    public const string Id = "WOCA0009";

    /// <summary>The namespace of the emit tree's nodes.</summary>
    private const string TreeNamespace = "WiseOwl.Cobol.Lowering.Tree";

    private static readonly DiagnosticDescriptor Dropped = new(Id,
        "The statements a lowering returns are dropped",
        "The statements '{0}' returns are discarded; place them in the body being built, or discard them explicitly with '_ ='",
        "WiseOwl.Emit", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    public override ImmutableArray<DiagnosticDescriptor> SupportedDiagnostics { get; } = [Dropped];

    public override void Initialize(AnalysisContext context)
    {
        context.ConfigureGeneratedCodeAnalysis(GeneratedCodeAnalysisFlags.None);
        context.EnableConcurrentExecution();
        context.RegisterOperationAction(c =>
        {
            var value = ((IExpressionStatementOperation)c.Operation).Operation;
            if (value is IInvocationOperation invocation && CarriesStatements(invocation.Type))
                c.ReportDiagnostic(Diagnostic.Create(Dropped, value.Syntax.GetLocation(), invocation.TargetMethod.Name));
        }, OperationKind.ExpressionStatement);
    }

    /// <summary>Whether <paramref name="type"/> is a lowering's statements: <c>ImmutableArray&lt;EmitStmt&gt;</c> or the statement visitor's <c>Lowered</c>.</summary>
    private static bool CarriesStatements(ITypeSymbol? type) => type switch
    {
        INamedTypeSymbol { Name: "ImmutableArray", TypeArguments.Length: 1 } array => array.TypeArguments[0] is INamedTypeSymbol element && IsTreeType(element, "EmitStmt"),
        INamedTypeSymbol { Name: "Lowered" } named => named.ContainingNamespace?.ToDisplayString() == "WiseOwl.Cobol.Lowering",
        _ => false,
    };

    private static bool IsTreeType(INamedTypeSymbol type, string name) => type.Name == name && type.ContainingNamespace?.ToDisplayString() == TreeNamespace;
}
