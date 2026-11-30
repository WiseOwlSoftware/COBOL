// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// ⛔ AN IDENTIFICATION'S ANSWER IS TYPED BY THE CLASS ITS POSITION ASKS FOR (docs/rearchitecture/DESIGN-architecture-review.md
/// section 8.3 (10), "Typed identification is a token, not a union"; kb/Work PB6274). Until the token, <c>IdentifiedName.Symbol</c>
/// was <c>object</c> and every caller restated the type its class answers with <c>is</c> or <c>as</c>: an arm whose answer type
/// changed still compiled, and its callers silently took their not-declared branch. Two rules keep the typing whole, read by
/// symbol through the semantic model of the compiler's own sources:
/// <list type="number">
/// <item>Every member of the enum <c>NameClass</c> is the class of exactly one token of <c>NameClasses</c>, or is named below with
/// the typed funnel that answers it (and that funnel exists), never both: a new class gets a token or a funnel, and a token per
/// class means no two answer types for one class.</item>
/// <item>No member of the store's namespace answers an <c>object</c>: no method's return type and no property's type that is not
/// private is <c>object</c> or holds one in a tuple or type argument (an <c>object</c> parameter is a key the store is handed,
/// never an answer).</item>
/// </list>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class IdentificationAnswerDriftTests
{
    private const string Store = "WiseOwl.Cobol.Compiler.Binding.NameTables";

    /// <summary>The classes with no token, each with the typed funnel that answers it (<c>Type.Member</c> in the store's
    /// namespace) or, for a class no written name is identified as, the reason.</summary>
    private static readonly Dictionary<string, string> Funnels = new(StringComparer.Ordinal)
    {
        ["Data"] = "SymbolTable.IdentifyDataName",
        ["Condition"] = "SymbolTable.IdentifyConditionName",
        ["Index"] = "SymbolTable.IdentifyIndexName",
        ["Procedure"] = "SymbolTable.IdentifyProcedure",
        ["ObjectClass"] = "ObjectClassNames.Lookup",
        ["Interface"] = "ObjectClassNames.Lookup",
        ["ParameterName"] = "ObjectClassNames.Lookup",
        ["Program"] = "no reference identifies it: a program-name is an entry's class (a CALL target resolves through PrototypeNames' declarations)",
        ["ExternalProgram"] = "no reference identifies it: an entry's class for a program outside the group",
    };

    [Fact]
    public void EveryNameClass_HasExactlyOneToken_OrATypedFunnel()
    {
        string[] findings = [.. ClassFindings(NameTableOwnershipDriftTests.ProductCompilation, Store, Funnels)];
        Assert.True(findings.Length == 0, string.Join("\n", findings));
    }

    /// <summary>The members that answer an <c>object</c> and are no identification, each with its reason. Only shrinks: the entry
    /// store keys an entry by its declaration's own object (an identity, never a symbol a reference reads). Step 5 (kb/Work
    /// PB6477) lifted <c>EntryStore</c> with <c>NameEntry</c>, dropped <c>LinkedSince</c> (the pairing check now reads the linked
    /// sites inside the store) and kept the entry's declaration untyped, with the reason below.</summary>
    private static readonly Dictionary<string, string> Unanswering = new(StringComparer.Ordinal)
    {
        ["WiseOwl.Cobol.Compiler.Binding.NameTables.NameEntry.Symbol"] =
            "the declaration object an entry stands for, its identity in the entry store (EntryStore.IdOf); SymbolTableFinish reads it "
            + "to write the entry's attributes. Kept by decision at step 5 (kb/Work PB6477; DESIGN-architecture-review section 8.3 (10)): "
            + "the store is heterogeneous (a FileModel, a DataItem, a NameDeclaration<T>, a fresh object for an external program), "
            + "and typing it would need a base type of every declaration the model has, which no reader would switch over",
    };

    [Fact]
    public void NoMemberOfTheStore_AnswersAnObject()
    {
        string[] all = [.. ObjectAnswers(NameTableOwnershipDriftTests.ProductCompilation, Store)];
        string[] stale = [.. Unanswering.Keys.Where(k => !all.Any(f => f.StartsWith(k + " answers ", StringComparison.Ordinal)))];
        Assert.True(stale.Length == 0, "no longer answers an object; delete its entry: " + string.Join(", ", stale));
        string[] findings = [.. all.Where(f => !Unanswering.Keys.Any(k => f.StartsWith(k + " answers ", StringComparison.Ordinal)))];
        Assert.True(findings.Length == 0, $"{findings.Length} member(s) of {Store} answer an object:\n  " + string.Join("\n  ", findings));
    }

    /// <summary>Both rules over a planted compilation: a class with two tokens, a class with neither a token nor a funnel, a class
    /// with both, a funnel that does not exist, and a member answering an object, each reported; the token and the funnel planted
    /// right are not.</summary>
    [Fact]
    public void TheRules_ReportEachPlantedViolation()
    {
        const string Source = """
            namespace P.Symbols { internal enum NameClass { One, Two, Three, Four, Five, Six } }
            namespace P.Names
            {
                using P.Symbols;
                internal sealed class NameClassOf<T>(NameClass c) where T : class { public NameClass Class { get; } = c; }
                internal static class NameClasses
                {
                    public static readonly NameClassOf<string> One = new(NameClass.One);
                    public static readonly NameClassOf<string> TwoA = new(NameClass.Two);
                    public static readonly NameClassOf<object> TwoB = new(NameClass.Two);
                    public static readonly NameClassOf<string> Five = new(NameClass.Five);
                }
                internal sealed class Table
                {
                    internal string? IdentifyFour(string w) => w;
                    internal string? IdentifyFive(string w) => w;
                    internal object? Untyped(string w) => w;
                    internal (object? Symbol, int Id) Pair(string w) => (w, 0);
                    private object? Hidden(string w) => w;
                    internal void Takes(object symbol) { }
                }
            }
            """;
        var compilation = CSharpCompilation.Create("Planted", [CSharpSyntaxTree.ParseText(Source, path: "Planted.cs")],
            NameTableOwnership.FrameworkReferences(), new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary,
                nullableContextOptions: NullableContextOptions.Enable));
        Assert.Empty(compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error));
        var funnels = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["Four"] = "Table.IdentifyFour", ["Five"] = "Table.IdentifyFive", ["Six"] = "Table.Gone",
        };
        Assert.Equal(
            [
                "NameClass.Five has a token (Five) and a funnel (Table.IdentifyFive): one of them answers it",
                "NameClass.Six names the funnel Table.Gone, which P.Names does not declare",
                "NameClass.Three has no token in NameClasses and no funnel",
                "NameClass.Two has 2 tokens (TwoA, TwoB): one class, one answer type",
            ],
            ClassFindings(compilation, "P.Names", funnels).Order(StringComparer.Ordinal));
        Assert.Equal(["P.Names.Table.Pair(string) answers (object? Symbol, int Id)", "P.Names.Table.Untyped(string) answers object?"],
            ObjectAnswers(compilation, "P.Names").Order(StringComparer.Ordinal));
    }

    // ---- the rules ------------------------------------------------------------------------------------------------------------

    private static INamespaceSymbol? NamespaceNamed(Compilation compilation, string name)
    {
        INamespaceSymbol? ns = compilation.GlobalNamespace;
        foreach (string segment in name.Split('.'))
            ns = ns?.GetNamespaceMembers().FirstOrDefault(n => n.Name == segment);
        return ns;
    }

    /// <summary>Rule (1): each <c>NameClass</c> member's tokens (the <c>NameClasses</c> fields whose initializer's first argument
    /// names it) against <paramref name="funnels"/>.</summary>
    private static IEnumerable<string> ClassFindings(Compilation compilation, string store, IReadOnlyDictionary<string, string> funnels)
    {
        INamespaceSymbol ns = NamespaceNamed(compilation, store) ?? throw new InvalidOperationException($"{store} does not resolve");
        INamedTypeSymbol tokens = ns.GetTypeMembers("NameClasses").SingleOrDefault()
            ?? throw new InvalidOperationException($"{store}.NameClasses does not exist");
        INamedTypeSymbol nameClass = compilation.GetSymbolsWithName("NameClass", SymbolFilter.Type).OfType<INamedTypeSymbol>()
            .Single(t => t.TypeKind == TypeKind.Enum);
        var byClass = new Dictionary<string, List<string>>(StringComparer.Ordinal);
        foreach (IFieldSymbol token in tokens.GetMembers().OfType<IFieldSymbol>().Where(f => f.IsStatic && f.Type.Name == "NameClassOf"))
        {
            var declarator = (VariableDeclaratorSyntax)token.DeclaringSyntaxReferences.Single().GetSyntax();
            SemanticModel model = compilation.GetSemanticModel(declarator.SyntaxTree);
            ArgumentSyntax first = ((BaseObjectCreationExpressionSyntax)declarator.Initializer!.Value).ArgumentList!.Arguments[0];
            if (model.GetSymbolInfo(first.Expression).Symbol is IFieldSymbol { ContainingType: var owner } member
                && SymbolEqualityComparer.Default.Equals(owner, nameClass))
                (byClass.TryGetValue(member.Name, out var list) ? list : byClass[member.Name] = []).Add(token.Name);
        }
        foreach (IFieldSymbol member in nameClass.GetMembers().OfType<IFieldSymbol>().Where(f => f.HasConstantValue))
        {
            List<string> found = byClass.GetValueOrDefault(member.Name) ?? [];
            bool funnel = funnels.TryGetValue(member.Name, out string? named);
            if (found.Count > 1)
                yield return $"NameClass.{member.Name} has {found.Count} tokens ({string.Join(", ", found)}): one class, one answer type";
            else if (found.Count == 1 && funnel)
                yield return $"NameClass.{member.Name} has a token ({found[0]}) and a funnel ({named}): one of them answers it";
            else if (found.Count == 0 && !funnel)
                yield return $"NameClass.{member.Name} has no token in NameClasses and no funnel";
            else if (funnel && !named!.Contains(' ', StringComparison.Ordinal) && !Declares(ns, named))
                yield return $"NameClass.{member.Name} names the funnel {named}, which {store} does not declare";
        }
    }

    private static bool Declares(INamespaceSymbol ns, string typeDotMember)
    {
        string[] parts = typeDotMember.Split('.');
        return parts.Length == 2 && ns.GetTypeMembers(parts[0]).Any(t => !t.GetMembers(parts[1]).IsEmpty);
    }

    /// <summary>Rule (2): the store's non-private methods and properties whose answer is or holds <c>object</c>.</summary>
    private static IEnumerable<string> ObjectAnswers(Compilation compilation, string store)
    {
        INamespaceSymbol ns = NamespaceNamed(compilation, store) ?? throw new InvalidOperationException($"{store} does not resolve");
        var types = new Stack<INamedTypeSymbol>(ns.GetTypeMembers());
        while (types.Count > 0)
        {
            INamedTypeSymbol type = types.Pop();
            foreach (INamedTypeSymbol nested in type.GetTypeMembers())
                types.Push(nested);
            foreach (ISymbol member in type.GetMembers())
            {
                if (member.IsImplicitlyDeclared || member.DeclaredAccessibility == Accessibility.Private || member.IsOverride)
                    continue;
                ITypeSymbol? answer = member switch
                {
                    IMethodSymbol { MethodKind: MethodKind.Ordinary, ReturnsVoid: false } m => m.ReturnType,
                    IPropertySymbol p => p.Type,
                    _ => null,
                };
                if (answer is not null && HoldsObject(answer, 0))
                    yield return $"{member.ToDisplayString(SymbolDisplayFormat.CSharpErrorMessageFormat)} answers {answer.ToDisplayString()}";
            }
        }
    }

    private static bool HoldsObject(ITypeSymbol type, int depth) =>
        depth <= 6 && (type.SpecialType == SpecialType.System_Object
            || (type is INamedTypeSymbol named && (named.TypeArguments.Any(a => HoldsObject(a, depth + 1))
                || (named.IsTupleType && named.TupleElements.Any(e => HoldsObject(e.Type, depth + 1)))))
            || (type is IArrayTypeSymbol array && HoldsObject(array.ElementType, depth + 1)));
}
