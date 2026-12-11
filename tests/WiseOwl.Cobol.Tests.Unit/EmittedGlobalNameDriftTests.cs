// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY NAMESPACE-QUALIFIED NAME THE CODE GENERATOR WRITES IS global::-ROOTED (docs/rearchitecture/
/// DESIGN-external-repository.md §4.5). Every emitted type lives in the module's namespace
/// <c>Cobol.&lt;S&gt;</c>, <c>&lt;S&gt;</c> the assembly simple name, so the namespace <c>Cobol.System</c> of an assembly
/// named <c>System</c> (or <c>Cobol.WiseOwl</c>, <c>Cobol.Microsoft</c>) is a member of the enclosing <c>Cobol</c>
/// namespace, and C# resolves a written <c>System.Math.Max</c> to <c>Cobol.System.Math</c> before it reaches the
/// global namespace: CS0234 on legal source. The generated file's using directives sit inside the module's namespace
/// and name their namespaces from <c>global::</c>, which roots every SIMPLE name; this test roots every QUALIFIED one.
/// It reads every string the compiler's code generator and binder hold (literal and interpolated text, through the
/// Roslyn syntax tree, so the code between an interpolation's braces is not read as text) and is red when one spells
/// <c>System.</c>, <c>WiseOwl.</c> (the first segment of the compiler's and the runtime's namespaces, kb/Work PB3837) or
/// <c>Microsoft.</c> without <c>global::</c> in front.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class EmittedGlobalNameDriftTests
{
    /// <summary>A root namespace at the start of a qualified name: not preceded by a name character, a member dot, the
    /// <c>::</c> of <c>global::</c>, or a verbatim <c>@</c>.</summary>
    private static readonly Regex UnrootedQualifiedName = new(@"(?<![\w.:@])(System|WiseOwl|Microsoft)\.[A-Za-z_]",
        RegexOptions.Compiled);

    /// <summary>Strings the compiler holds that are NOT C# it emits, with the reason: each is matched by file and by a
    /// fragment of the string, so a new emitted string in the same file is still read.</summary>
    private static readonly (string File, string Fragment, string Why)[] NotEmittedCSharp =
    [
        ("Backend/AssemblyPackager.cs", "Microsoft.NETCore.App", "the runtimeconfig JSON names the shared framework"),
        ("Backend/AssemblyPackager.cs", "WiseOwl.Cobol.Runtime.dll", "the runtime's FILE name, copied beside the program"),
        ("Backend/AssemblyPackager.cs", "System.Diagnostics.Tracing.EventSource.IsSupported", "the runtimeconfig JSON's switch name for the shared framework"),
        ("Binding/PictureAnalyzer.cs", "System.Decimal is a different", "a diagnostic message a user reads"),
        ("Printing/CSharpTypeText.cs", "WiseOwl.Cobol.Runtime", "the namespace the generated file imports, compared with a type's metadata namespace, never written into a program"),
        ("Printing/CallStyle.cs", "WiseOwl.Cobol.Runtime", "a runtime type's metadata namespace, compared with a call target's, never written into a program"),
        ("Tree/EmitExpressions.cs", "System.Runtime", "a TypeRef's assembly name (metadata identity); the C# printer spells the type global::System.ReadOnlySpan<T>"),
        ("Tree/EmitTreeChecker.cs", "WiseOwl.Cobol.Lowering.CheckEmitTree", "an AppContext switch name the test hosts set, never written into a program"),
        ("Tree/EmitFamilies.cs", "src/WiseOwl.Cobol.Lowering/", "a family source's repository path, a line of Tree/ConvertedFamilySources.txt (FamilySource.TableEntry, kb/Work PB6954); never written into a program"),
        ("Printing/CSharpTypeText.cs", "WiseOwl.Cobol.Runtime", "the namespace a runtime type's TypeRef is compared with, whose types the generated file names unqualified (its using); never written"),
    ];

    private static IEnumerable<(string Rel, string Text)> CompilerStrings()
    {
        foreach (string root in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") })
        foreach (string f in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
        {
            string rel = Path.GetRelativePath(root, f).Replace('\\', '/');
            if (rel.StartsWith("Generated/", StringComparison.Ordinal) || rel.Contains("/obj/") || rel.StartsWith("obj/", StringComparison.Ordinal)
                || rel.StartsWith("bin/", StringComparison.Ordinal))
                continue;
            var tree = CSharpSyntaxTree.ParseText(File.ReadAllText(f));
            foreach (var token in tree.GetRoot().DescendantTokens())
                if (token.Kind() is SyntaxKind.StringLiteralToken or SyntaxKind.InterpolatedStringTextToken
                    or SyntaxKind.SingleLineRawStringLiteralToken or SyntaxKind.MultiLineRawStringLiteralToken
                    or SyntaxKind.Utf8StringLiteralToken)
                    yield return (rel, token.ValueText);
        }
    }

    [Fact]
    public void EveryQualifiedNameTheCompilerWrites_IsGlobalRooted()
    {
        var strings = CompilerStrings().ToList();
        // The scan reads the strings it guards: the using directive the C# printer writes for each of the module's imports.
        Assert.Contains(strings, s => s.Rel == "CSharpPrinter.cs" && s.Text == "global::");
        var unrooted = strings
            .Where(s => UnrootedQualifiedName.IsMatch(s.Text))
            .Where(s => !NotEmittedCSharp.Any(n => n.File == s.Rel && s.Text.Contains(n.Fragment, StringComparison.Ordinal)))
            .Select(s => $"{s.Rel}: \"{s.Text.Trim()}\"")
            .Distinct()
            .ToList();
        Assert.True(unrooted.Count == 0,
            "the compiler writes these qualified names without global::, so an assembly named System, WiseOwl or Microsoft "
            + "captures them inside its namespace Cobol.<S> (CS0234 on legal source; DESIGN-external-repository §4.5) — write "
            + "each as global::System.… (or, when the string is not emitted C#, list it in NotEmittedCSharp with why):\n  "
            + string.Join("\n  ", unrooted));
    }

    [Fact]
    public void EveryNotEmittedEntry_StillNamesAString()
    {
        var strings = CompilerStrings().ToList();
        var stale = NotEmittedCSharp
            .Where(n => !strings.Any(s => s.Rel == n.File && s.Text.Contains(n.Fragment, StringComparison.Ordinal)))
            .Select(n => $"{n.File}: {n.Fragment}")
            .ToList();
        Assert.True(stale.Count == 0, "these NotEmittedCSharp entries match no string any more; delete them: " + string.Join(", ", stale));
    }

    [Theory]
    [InlineData("PAY", "Cobol.PAY", "Cobol.PAY")]
    [InlineData("PAY.V2", "Cobol.PAY_u002E_V2", "Cobol.PAY_u002E_V2")]   // never Cobol.PAY's type V2 (design §4.5)
    [InlineData("char-call", "Cobol.char_call", "Cobol.char_call")]
    [InlineData("1PAY", "Cobol._1PAY", "Cobol._1PAY")]                   // an identifier cannot start with a digit
    [InlineData("class", "Cobol.@class", "Cobol.class")]                 // a keyword is escaped in C#, not in metadata
    public void ModuleNamespace_IsOneIdentifierUnderCobol(string assembly, string cs, string clr)
    {
        var ns = CsNames.ModuleNamespaceOf(assembly);
        Assert.Equal(cs, CsNames.CSharpNamespace(ns));   // the C# spelling
        Assert.Equal(clr, ns.ClrName);
        Assert.Equal($"{clr}.__CobolModule", ns.RegistrarClrName);
    }
}
