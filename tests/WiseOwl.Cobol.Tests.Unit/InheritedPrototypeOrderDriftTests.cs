// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE §2023:11.6.3 SR5 PRESENTED PROTOTYPE IS RESOLVED ONCE, BEFORE EVERY READER (kb/Work PB6252). An interface that inherits one
/// method-name from several interfaces presents the prototype every other one conforms to, and <c>ObjectClassNames.AllPrototypes</c>
/// answers that choice once it is made; before it, the nearest inherited one. The IMPLEMENTS check, the class bodies' INVOKE binding
/// and <c>StorageFormPass</c> read it, so a reader that ran first compared a class with the prototype it need not conform to
/// (a spurious COBOL0841), or bound an INVOKE to the less specific RETURNING type. The choice was once written by a validation
/// (<c>OoConformance.ValidateInterfaceInheritance</c>) and its readers were right only by the text order of four statements. It is now
/// <c>OoClassTable.ResolveInheritedPrototypes</c>, the one caller of <c>ChooseInheritedPrototype</c>, and this test pins that its
/// top-level statement in <c>BinderDriver.Bind</c> precedes each reader's (the pointer-restriction order is
/// <c>PrototypePointerTypeDriftTests</c>').
/// </summary>
[Trait("Sweep", "tree")]
public sealed class InheritedPrototypeOrderDriftTests
{
    private static readonly Lazy<SyntaxTree[]> Compiler = new(() =>
        new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains(Path.DirectorySeparatorChar + "obj" + Path.DirectorySeparatorChar)
                        && !f.Contains(Path.DirectorySeparatorChar + "bin" + Path.DirectorySeparatorChar))
            .Select(f => File.ReadAllText(f))
            .Where(t => t.Contains("InheritedPrototype", StringComparison.Ordinal) || t.Contains("class BinderDriver", StringComparison.Ordinal))
            .Select(t => CSharpSyntaxTree.ParseText(t))
            .ToArray());

    private static IEnumerable<InvocationExpressionSyntax> Calls(string method) =>
        Compiler.Value.SelectMany(t => t.GetRoot().DescendantNodes().OfType<InvocationExpressionSyntax>())
            .Where(i => i.Expression switch
            {
                IdentifierNameSyntax id => id.Identifier.Text == method,
                MemberAccessExpressionSyntax member => member.Name.Identifier.Text == method,
                _ => false,
            });

    private static BlockSyntax BindBody() =>
        Compiler.Value.SelectMany(t => t.GetRoot().DescendantNodes().OfType<MethodDeclarationSyntax>())
            .Single(m => m.Identifier.Text == "Bind" && m.Parent is ClassDeclarationSyntax { Identifier.Text: "BinderDriver" }).Body!;

    /// <summary>The index of the first top-level statement of <c>Bind</c> that invokes <paramref name="method"/>, anywhere inside it.</summary>
    private static int StatementOf(BlockSyntax body, string method)
    {
        var call = Calls(method).FirstOrDefault(c => c.Ancestors().Contains(body));
        Assert.True(call is not null, $"BinderDriver.Bind invokes no '{method}': the pin measured nothing");
        return body.Statements.IndexOf(call!.Ancestors().OfType<StatementSyntax>().First(s => s.Parent == body));
    }

    [Fact]
    public void TheChoiceHasOneWriter_TheResolver()
    {
        var writers = Calls("ChooseInheritedPrototype")
            .Select(c => c.Ancestors().OfType<MethodDeclarationSyntax>().FirstOrDefault()?.Identifier.Text).ToList();
        Assert.Equal(["ResolveInheritedPrototypes"], writers);
        Assert.Single(Calls("ResolveInheritedPrototypes"));
    }

    [Theory]
    [InlineData("ValidateInterfaceInheritance")]
    [InlineData("ValidateImplements")]
    [InlineData("BindClassBody")]
    [InlineData("GroupTail")]
    public void TheChoiceResolvesBeforeEachReader(string reader)
    {
        var body = BindBody();
        int resolved = StatementOf(body, "ResolveInheritedPrototypes");
        int read = StatementOf(body, reader);
        Assert.True(resolved < read, $"'{reader}' runs before OoClassTable.ResolveInheritedPrototypes in BinderDriver.Bind, so it reads an "
            + "interface's nearest inherited prototype instead of the one §2023:11.6.3 SR5 makes it present (kb/Work PB6252)");
    }
}
