// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONLY THE ROSLYN BACKEND REFERENCES ROSLYN (DESIGN-backend-abstraction §2.1, §3.4). The Roslyn backend
/// is its own assembly (<c>src/WiseOwl.Cobol.Backend.CSharp</c>); every source of the compiler, the backend
/// seam (<c>Backend/CodeGenBackend.cs</c>), the model, the binders and the driver included, names no <c>Microsoft.CodeAnalysis</c> type,
/// so a direct-IL backend derives from <see cref="WiseOwl.Cobol.Compiler.Backend.CodeGenBackend"/> without loading Roslyn, and the model assembly can
/// be built with no Roslyn package. The model states the facts it would otherwise ASK Roslyn for — which characters an identifier may hold, and
/// the C# reserved keywords (<see cref="CsNameReservationDriftTests"/>) — itself, and this class pins each
/// statement to the Roslyn the compiler builds against, as it pins the Roslyn backend's translation of its diagnostics
/// into the seam's <see cref="WiseOwl.Cobol.Frontend.Diagnostics.Diagnostic"/> to the text Roslyn itself renders, so the restructuring changes no
/// byte a user sees.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RoslynFreeSeamDriftTests
{
    /// <summary>The model's identifier character classes are Roslyn's, for every UTF-16 code unit: a name
    /// <see cref="DataItem.Sanitize"/> builds is the one it built when it asked <c>SyntaxFacts</c>.</summary>
    [Fact]
    public void TheIdentifierCharacterClasses_AreRoslyns_ForEveryCodeUnit()
    {
        var bad = new List<string>();
        for (int i = char.MinValue; i <= char.MaxValue; i++)
        {
            char c = (char)i;
            if (CsNames.IsIdentifierStartCharacter(c) != SyntaxFacts.IsIdentifierStartCharacter(c))
                bad.Add($"start U+{i:X4}");
            if (CsNames.IsIdentifierPartCharacter(c) != SyntaxFacts.IsIdentifierPartCharacter(c))
                bad.Add($"part U+{i:X4}");
        }
        Assert.True(bad.Count == 0, $"{bad.Count} code unit(s) differ from Roslyn's identifier rule: " + string.Join(", ", bad.Take(40)));
        Assert.True(CsNames.IsIdentifierStartCharacter('_') && !CsNames.IsIdentifierStartCharacter('1')
            && CsNames.IsIdentifierPartCharacter('1') && !CsNames.IsIdentifierPartCharacter('-'));   // the probe sees what it guards
    }

    /// <summary>Each Roslyn diagnostic crosses the seam as a <see cref="WiseOwl.Cobol.Frontend.Diagnostics.Diagnostic"/> that renders Roslyn's own line:
    /// an error and a warning in the source (the generated C# is parsed without a path, so the line begins
    /// <c>(line,col)</c>), and an error that names no position. A hidden diagnostic is not carried.</summary>
    [Fact]
    public void TheNeutralDiagnostics_RenderRoslynsText()
    {
        var tree = CSharpSyntaxTree.ParseText("""
            using System.Text;
            class C
            {
                void M() { int unused; }
                int y = z;
            }
            """);
        var compilation = CSharpCompilation.Create("probe", [tree],
            [MetadataReference.CreateFromFile(typeof(object).Assembly.Location)],
            new CSharpCompilationOptions(OutputKind.ConsoleApplication));
        var roslyn = compilation.GetDiagnostics();
        Assert.Contains(roslyn, d => d.Id == "CS0103" && d.Location.IsInSource);    // error in the source
        Assert.Contains(roslyn, d => d.Id == "CS0168" && d.Severity == DiagnosticSeverity.Warning);
        Assert.Contains(roslyn, d => d.Id == "CS5001" && !d.Location.IsInSource);   // no Main: no position
        Assert.Contains(roslyn, d => d.Severity == DiagnosticSeverity.Hidden);      // the unnecessary using

        var carried = roslyn.Where(d => d.Severity != DiagnosticSeverity.Hidden).ToList();
        var neutral = RoslynBackend.Neutral(roslyn, documentRoot: null);
        Assert.Equal(carried.Select(d => d.ToString()), neutral.Select(d => d.ToString()));
        Assert.Equal(carried.Select(d => d.Severity == DiagnosticSeverity.Error), neutral.Select(d => d.IsError));
        Assert.Equal(carried.Select(d => d.Id), neutral.Select(d => d.Code));
        Assert.Null(neutral.Single(d => d.Code == "CS5001").Location);
        Assert.StartsWith("(5,13): error CS0103: ", neutral.Single(d => d.Code == "CS0103").ToString(), StringComparison.Ordinal);
    }
}
