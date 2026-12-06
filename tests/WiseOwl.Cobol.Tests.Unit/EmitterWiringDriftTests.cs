// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE PER-UNIT EMITTER GRAPH HAS ONE WIRING RULE (kb/Work PB6264; DESIGN-architecture-review §8.3). Every collaborator of an
/// emitter or renderer of the C# back end (<c>src/WiseOwl.Cobol.Backend.CSharp</c>) is a constructor parameter, built before its consumer by <c>UnitEmitters</c>; the one
/// cycle, nested statement emission, crosses the <c>IStatementSink</c> seam, which every consumer also takes at construction. Before
/// PB6264 the graph was wired by two mechanisms, 26 settable <c>null!</c> back-references beside the constructors, and only 16 of
/// them closed a real cycle; one (<c>ConditionRenderer.Calls</c>) was written and never read. This test refuses the second mechanism:
/// no property of the C# back end that another type can set is initialized to <c>null!</c>, and none holds an emitter, a renderer or
/// the statement seam.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class EmitterWiringDriftTests
{
    private static IEnumerable<(string Path, PropertyDeclarationSyntax Property)> CodeGenProperties()
    {
        string dir = TestRepo.Src("WiseOwl.Cobol.Backend.CSharp");
        return Directory.GetFiles(dir, "*.cs", SearchOption.AllDirectories)
            .Order(StringComparer.Ordinal)
            .SelectMany(f => CSharpSyntaxTree.ParseText(File.ReadAllText(f)).GetRoot().DescendantNodes().OfType<PropertyDeclarationSyntax>()
                .Select(p => (Path.GetRelativePath(dir, f).Replace('\\', '/'), p)));
    }

    /// <summary>Whether another type can set the property: a set accessor that is not <c>private</c>. A <c>private set</c> is the type's own
    /// state (<c>ProgramEmitter.Current</c>, re-created at each unit switch), never a wiring edge.</summary>
    private static bool Settable(PropertyDeclarationSyntax p) =>
        p.AccessorList?.Accessors.Any(a => a.IsKind(SyntaxKind.SetAccessorDeclaration) && !a.Modifiers.Any(SyntaxKind.PrivateKeyword)) == true;

    private static string Where(string path, PropertyDeclarationSyntax p) =>
        $"{path}:{p.GetLocation().GetLineSpan().StartLinePosition.Line + 1}: {p.Type} {p.Identifier}";

    [Fact]
    public void NoCodeGenProperty_IsALateBoundNullForgivingReference()
    {
        var properties = CodeGenProperties().ToList();
        Assert.True(properties.Count > 100, $"The sweep found only {properties.Count} properties in the C# back end: the directory moved, and this test no longer measures anything.");
        var late = properties
            .Where(p => Settable(p.Property) && p.Property.Initializer?.Value is PostfixUnaryExpressionSyntax { RawKind: (int)SyntaxKind.SuppressNullableWarningExpression })
            .Select(p => Where(p.Path, p.Property)).ToList();
        Assert.True(late.Count == 0, "A settable '= null!' back-reference in the C# back end (kb/Work PB6264): take the collaborator as a constructor "
            + "parameter, or, for nested statement emission, the IStatementSink at construction:\n  " + string.Join("\n  ", late));
    }

    [Fact]
    public void NoSettableCodeGenProperty_HoldsACollaborator()
    {
        var wired = CodeGenProperties()
            .Where(p => Settable(p.Property) && p.Property.Type.ToString().TrimEnd('?') is var t
                && (t.EndsWith("Emitter", StringComparison.Ordinal) || t.EndsWith("Renderer", StringComparison.Ordinal) || t == "IStatementSink"))
            .Select(p => Where(p.Path, p.Property)).ToList();
        Assert.True(wired.Count == 0, "A settable collaborator in the C# back end (kb/Work PB6264): the per-unit graph is wired by constructors only:\n  "
            + string.Join("\n  ", wired));
    }
}
