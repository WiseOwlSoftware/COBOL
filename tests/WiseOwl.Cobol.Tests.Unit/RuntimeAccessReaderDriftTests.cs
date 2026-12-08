// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY <c>RuntimeApi.Access</c> CONSTANT HAS A READER IN <c>src/</c> (kb/Work PB6928). An <c>Access</c> constant is
/// the text an emitter writes for a runtime member (kb/Work PB6373). When an emitter converts to emit-tree nodes, the
/// nodes name the member through <c>RuntimeRefs</c> and the constant loses its last reader. PB6912 step 4b left 14 such
/// names behind and 11 more had accumulated before it, because nothing refused them. This class reads the
/// <c>Access</c> class's declarations and every reference in <c>src/</c> from Roslyn syntax, and is red on a constant
/// nothing reads, so the change that orphans a name deletes it.
/// A reference is <c>Access.Name</c> (any qualifier ending in the identifier <c>Access</c>) anywhere in <c>src/</c>, or
/// a bare <c>Name</c> inside <c>RuntimeApi.cs</c>. A test reading a constant does not count: a name only a test reads
/// is not emitted.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RuntimeAccessReaderDriftTests
{
    private static readonly string RuntimeApiFile = TestRepo.Src("WiseOwl.Cobol.Lowering", "Roslyn", "RuntimeApi.cs");

    private static SyntaxNode Parse(string path) => CSharpSyntaxTree.ParseText(File.ReadAllText(path), path: path).GetRoot();

    /// <summary>The constants the <c>Access</c> class declares.</summary>
    private static IReadOnlyList<string> Declared()
    {
        ClassDeclarationSyntax access = Parse(RuntimeApiFile).DescendantNodes().OfType<ClassDeclarationSyntax>()
            .Single(c => c.Identifier.Text == "Access");
        return access.Members.OfType<FieldDeclarationSyntax>()
            .Where(f => f.Modifiers.Any(SyntaxKind.ConstKeyword))
            .SelectMany(f => f.Declaration.Variables)
            .Select(v => v.Identifier.Text)
            .ToList();
    }

    /// <summary>The names read through <c>Access.</c> anywhere in <c>src/</c>, and the bare names read in <c>RuntimeApi.cs</c>.</summary>
    private static HashSet<string> Read()
    {
        var read = new HashSet<string>(StringComparer.Ordinal);
        foreach (string f in Directory.EnumerateFiles(TestRepo.Src(), "*.cs", SearchOption.AllDirectories))
        {
            if (f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)) continue;
            bool own = Path.GetFullPath(f) == Path.GetFullPath(RuntimeApiFile);
            foreach (SimpleNameSyntax name in Parse(f).DescendantNodes().OfType<IdentifierNameSyntax>())
            {
                if (name.Parent is MemberAccessExpressionSyntax m && m.Name == name)
                {
                    if (RightmostIdentifier(m.Expression) == "Access") read.Add(name.Identifier.Text);
                }
                else if (own) read.Add(name.Identifier.Text);
            }
        }
        return read;
    }

    private static string? RightmostIdentifier(ExpressionSyntax e) => e switch
    {
        IdentifierNameSyntax i => i.Identifier.Text,
        MemberAccessExpressionSyntax m => m.Name.Identifier.Text,
        _ => null,
    };

    [Fact]
    public void EveryAccessConstant_HasAReaderInSrc()
    {
        IReadOnlyList<string> declared = Declared();
        // The readers are proved by one constant both must find, never by a count the deletions this test asks for would cross.
        Assert.Contains("ExceptionStateSet", declared);
        HashSet<string> read = Read();
        Assert.Contains("ExceptionStateSet", read);
        string[] unread = declared.Where(d => !read.Contains(d)).ToArray();
        Assert.True(unread.Length == 0,
            $"{unread.Length} RuntimeApi.Access constant(s) no source in src/ reads: {string.Join(", ", unread)}. Delete each in the " +
            "change that removed its last reader (kb/Work PB6928).");
    }
}
