// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// ⛔ THE NAME TABLES ANSWER AND A PASS REPORTS, WITH NO EXCEPTION (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10)
/// step 7; kb/Work PB6479, PB6476 decision 8). Until step 7 the store worded six diagnostics in five members (the REPOSITORY
/// prototype resolutions, the §2023:12.3.8.3 SR1 difference, the object-class-name refusals, the COBOL-85 sum-counter ambiguity and
/// the constant cycle); each became a fact its reporter outside the namespace words. Read by symbol through the semantic model of
/// the compiler's own sources, with NO classification file: no code of a type of the namespace
/// <list type="number">
/// <item>invokes a method of a diagnostic sink (<c>EditionContext</c>: <c>Error</c>, <c>Warning</c>, <c>At</c>,
/// <c>NoteCauseReportedEarlier</c> and every other; or a <c>DiagnosticBag</c>), a property read being a fact;</item>
/// <item>hands a sink on: an argument, a method group of a sink method, a field, a local or a return; or</item>
/// <item>makes a sink of its own.</item>
/// </list>
/// Recording a word's USE in the element's §2023:8.3.2.2 census is no report and is not seen here: the census's owner, outside the
/// namespace, reports a conflict. A report reached INDIRECTLY, through a binder the table holds, is closed structurally from step 8
/// on, where no class table takes the <c>DataBinder</c>.
/// </summary>
public sealed class NameTablesReportNothingDriftTests
{
    private const string Store = "WiseOwl.Cobol.Compiler.Binding.NameTables";

    private static readonly string[] Sinks = ["WiseOwl.Cobol.Compiler.Binding.EditionContext", "WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticBag"];

    [Fact]
    public void NoTypeOfTheNameTables_ReportsOrHandsOnADiagnosticSink()
    {
        var compilation = NameTableOwnershipDriftTests.ProductCompilation;
        // Population: both sink types and the namespace resolve, so a rename fails loudly instead of measuring nothing.
        foreach (string sink in Sinks)
            Assert.True(compilation.GetTypeByMetadataName(sink) is not null, $"{sink} does not resolve: the rule reads the wrong type");
        string[] findings = [.. Findings(compilation, Store, Sinks)];
        Assert.True(findings.Length == 0, $"{findings.Length} site(s) of {Store} report or hand on a diagnostic sink — make the member answer a fact "
            + "and word its diagnostic in a binder outside the namespace:\n  " + string.Join("\n  ", findings));
    }

    /// <summary>The rules over a planted compilation: a call of each sink's method (an extension over a sink included), a sink method
    /// named as a method group, a sink handed to a callee, kept in a field or returned, and a sink made, each reported; a property
    /// read of a sink, and every kind of use from a type of another namespace, not.</summary>
    [Fact]
    public void TheRules_ReportEachPlantedViolation()
    {
        const string Source = """
            namespace P.Sinks
            {
                public sealed class Context { public int Level => 1; public void Error(string m) { } public System.IDisposable? At(int p) => null; }
                public sealed class Bag { public void Add(string m) { } }
                public static class SinkExtensions { public static void ReportX(this Context c, string m) => c.Error(m); }
            }
            namespace P.Names
            {
                using P.Sinks;
                internal sealed class Table(Context edition, Bag bag)
                {
                    internal int Fact() => edition.Level;
                    internal void Reports() => edition.Error("x");
                    internal void Positions() { using var _ = edition.At(1); }
                    internal void Bags() => bag.Add("x");
                    internal void HandsOn() => Helper.Take(edition);
                    internal Context Makes() => new Context();
                    internal void Lambda() { System.Action a = () => edition.Error("y"); a(); }
                    internal object Wraps() => new Holder(edition);
                    internal System.Action<string> Group() => edition.Error;
                    internal void Extended() => edition.ReportX("x");
                    private Context? _kept;
                    internal void Keeps() { _kept = edition; }
                    internal Context Gives() { return edition; }
                    internal Context? Kept => _kept;
                }
                internal static class Helper { internal static void Take(Context c) { } }
                internal sealed class Holder(Context c) { internal int Level => c.Level; }
            }
            namespace P.Binder
            {
                using P.Sinks;
                internal sealed class Pass(Context edition)
                {
                    internal void Reports() { edition.Error("z"); P.Names.Helper.Take(edition); _ = new Context(); }
                }
            }
            """;
        var compilation = CSharpCompilation.Create("Planted", [CSharpSyntaxTree.ParseText(Source, path: "Planted.cs")],
            NameTableOwnership.FrameworkReferences(), new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary,
                nullableContextOptions: NullableContextOptions.Enable));
        Assert.Empty(compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error));
        Assert.Equal(
            [
                "Planted.cs:13 P.Names.Table invokes Context.Error",
                "Planted.cs:14 P.Names.Table invokes Context.At",
                "Planted.cs:15 P.Names.Table invokes Bag.Add",
                "Planted.cs:16 P.Names.Table hands a Context to Helper.Take",
                "Planted.cs:17 P.Names.Table makes a Context",
                "Planted.cs:18 P.Names.Table invokes Context.Error",
                "Planted.cs:19 P.Names.Table hands a Context to Holder.new",
                "Planted.cs:20 P.Names.Table names Context.Error as a method group",
                "Planted.cs:21 P.Names.Table invokes SinkExtensions.ReportX on a Context",
                "Planted.cs:23 P.Names.Table keeps or returns a Context",
                "Planted.cs:24 P.Names.Table keeps or returns a Context",
                "Planted.cs:25 P.Names.Table keeps or returns a Context",
            ],
            Findings(compilation, "P.Names", ["P.Sinks.Context", "P.Sinks.Bag"]).Order(StringComparer.Ordinal));
    }

    // ---- the rules ------------------------------------------------------------------------------------------------------------

    private static IEnumerable<string> Findings(Compilation compilation, string store, IReadOnlyList<string> sinkNames)
    {
        INamedTypeSymbol[] sinks = [.. sinkNames.Select(compilation.GetTypeByMetadataName).OfType<INamedTypeSymbol>()];
        bool IsSink(ITypeSymbol? type) => type is not null && sinks.Any(s => SymbolEqualityComparer.Default.Equals(s, type));
        foreach (SyntaxTree tree in compilation.SyntaxTrees)
        {
            SemanticModel model = compilation.GetSemanticModel(tree);
            // The outermost type declarations of the store's namespace: their nested types and local functions are inside them.
            foreach (TypeDeclarationSyntax type in tree.GetRoot().DescendantNodes(n => n is not TypeDeclarationSyntax)
                         .OfType<TypeDeclarationSyntax>())
            {
                if (model.GetDeclaredSymbol(type) is not { } declared || declared.ContainingNamespace.ToDisplayString() != store)
                    continue;
                string owner = declared.ToDisplayString();
                foreach (SyntaxNode node in type.DescendantNodes())
                {
                    string at = $"{Path.GetFileName(tree.FilePath)}:{node.GetLocation().GetLineSpan().StartLinePosition.Line + 1} {owner}";
                    switch (node)
                    {
                        case InvocationExpressionSyntax call when model.GetSymbolInfo(call).Symbol is IMethodSymbol { ContainingType: var callee } m
                                                                 && IsSink(callee):
                            yield return $"{at} invokes {callee.Name}.{m.Name}";
                            break;
                        // An extension method over a sink is the sink's method too.
                        case InvocationExpressionSyntax call when model.GetSymbolInfo(call).Symbol is IMethodSymbol { ReducedFrom: { } extension } m
                                                                 && IsSink(extension.Parameters[0].Type):
                            yield return $"{at} invokes {m.ContainingType.Name}.{m.Name} on a {extension.Parameters[0].Type.Name}";
                            break;
                        // A sink's method named as a method group (a delegate a callee may invoke): every name of a sink method that is
                        // not the callee of an invocation the arm above reports.
                        case SimpleNameSyntax name when (model.GetSymbolInfo(name) is var info ? info.Symbol ?? info.CandidateSymbols.FirstOrDefault() : null)
                                                            is IMethodSymbol { ContainingType: var owner2 } m
                                                        && IsSink(owner2)
                                                        && (name.Parent is MemberAccessExpressionSyntax access && access.Name == name ? access : (ExpressionSyntax)name)
                                                            is var named && named.Parent is not InvocationExpressionSyntax:
                            yield return $"{at} names {owner2.Name}.{m.Name} as a method group";
                            break;
                        // A sink kept or handed back (stored in a field or a local, returned, or put in an initializer): it escapes to
                        // whatever reads it next.
                        case ExpressionSyntax kept when kept is not BaseObjectCreationExpressionSyntax
                                                        && IsSink(model.GetTypeInfo(kept).Type)
                                                        && (kept.Parent is EqualsValueClauseSyntax or ReturnStatementSyntax or ArrowExpressionClauseSyntax
                                                                or InitializerExpressionSyntax
                                                            || kept.Parent is AssignmentExpressionSyntax assignment && assignment.Right == kept):
                            yield return $"{at} keeps or returns a {model.GetTypeInfo(kept).Type!.Name}";
                            break;
                        case ArgumentSyntax argument when IsSink(model.GetTypeInfo(argument.Expression).Type)
                                                          && argument.Parent?.Parent is { } site:
                            string to = model.GetSymbolInfo(site).Symbol is IMethodSymbol target
                                ? $"{target.ContainingType.Name}.{(target.MethodKind == MethodKind.Constructor ? "new" : target.Name)}"
                                : site.Kind().ToString();
                            yield return $"{at} hands a {model.GetTypeInfo(argument.Expression).Type!.Name} to {to}";
                            break;
                        case BaseObjectCreationExpressionSyntax made when IsSink(model.GetTypeInfo(made).Type):
                            yield return $"{at} makes a {model.GetTypeInfo(made).Type!.Name}";
                            break;
                    }
                }
            }
        }
    }
}
