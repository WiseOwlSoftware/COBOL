// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Repository;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// A repository attribute as a node (kb/Work PB6912 step 2; <see cref="RepositoryAttributeNodes"/>) is the attribute the text renderer writes
/// (<see cref="RepositoryAttributeRenderer"/>): for every application of every encoding fixture of <see cref="RepositoryReaderTests"/> (a unit's record, its tables,
/// its formals, its returning item, the module record), the node passes the checker (D15: its constructor from the runtime catalogue, every argument of the parameter's
/// type) and the C# printer's attribute is, character for character, the renderer's. So the host entry's declarations can carry the nodes with no C# text moved.
/// </summary>
public sealed class RepositoryAttributeNodesTests
{
    public static TheoryData<string> Fixtures => [.. RepositoryReaderTests.Fixtures.Keys];

    [Theory]
    [MemberData(nameof(Fixtures))]
    public void EveryApplicationOfARecord_AsANode_IsClean_AndPrintsAsTheRendererWritesIt(string fixture)
    {
        var record = RepositoryReaderTests.Fixtures[fixture];
        List<AttributeApplication> applications =
        [
            RepositoryAttributes.ModuleAttribute("R", [new RepositoryUnitRow(record.Kind, record.Name, record.ExternalizedName)], 2023, hasSignatures: true),
            RepositoryAttributes.UnitAttribute(record.Kind, record.Name, record.ExternalizedName, record),
            .. RepositoryAttributes.TableAttributes(record),
            .. record.Formals.SelectMany(RepositoryAttributes.FormalAttributes),
            .. record.Returning is { } returning ? RepositoryAttributes.ReturningAttributes(returning) : [],
        ];
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M",
            [TypeOf(b, "C", attributes: [.. applications.Select(a => RepositoryAttributeNodes.Node(b, a))])], [])));
        Assert.Empty(EmitTreeChecker.Check(module));
        string printed = PrintDeclared(module);
        var lines = printed.Split('\n').Select(l => l.Trim()).Where(l => l.StartsWith('[')).Select(Tokens).ToHashSet(StringComparer.Ordinal);
        var missing = applications.Select(a => $"[{RepositoryAttributeRenderer.CSharp(a)}]").Where(text => !lines.Contains(Tokens(text))).ToList();
        Assert.True(missing.Count == 0, "no printed attribute is the renderer's:\n" + string.Join("\n", missing));
    }

    /// <summary>The C# tokens of <paramref name="text"/> by kind and value: a character the renderer escapes (<c>'\u002B'</c>) and the printer writes plain (<c>'+'</c>)
    /// is one token of one value, so of one metadata blob (ECMA-335 II.23.3).</summary>
    private static string Tokens(string text) =>
        string.Join("\u0001", Microsoft.CodeAnalysis.CSharp.SyntaxFactory.ParseTokens(text).Select(t => $"{t.RawKind}:{t.Value ?? t.ValueText}"));
}
