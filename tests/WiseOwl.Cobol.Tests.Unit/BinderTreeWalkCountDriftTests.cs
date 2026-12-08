// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Validation;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE BINDER WALKS A TEXT'S PARSE TREE A BOUNDED NUMBER OF TIMES (kb/Work PB6816). Each walk of the generated visitor costs a
/// generic-virtual <c>Accept</c>, a base <c>VisitXxx</c> virtual and the diagnostic cursor's push and pop per rule node; the binder
/// made seven or more per text, one per raw-tree screen. The independent screens now share two fused walks (<c>FusedRuleWalk</c>:
/// pre-bind and post-bind), and this guard pins the count so a new screen joins a walk instead of starting another:
/// (1) a compile of one text starts exactly TWO fused walks, at every edition; (2) the only rule-visitor classes in the compiler and the
/// front end are the ones named below, each with the reason it is a walk of its own.
/// </summary>
public sealed class BinderTreeWalkCountDriftTests
{
    private const string Program =
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. WALKCNT.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
        + "       01 A PIC 9 VALUE 1.\n       PROCEDURE DIVISION.\n       MAIN-PARA.\n           DISPLAY A.\n           STOP RUN.\n";

    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2023)]
    public void ACompileOfOneTextStartsExactlyTwoFusedRuleWalks(int edition)
    {
        string dir = ScratchDirectory.Create("walkcount");
        try
        {
            string src = Path.Combine(dir, "WALKCNT.cob");
            File.WriteAllText(src, Program);
            int before = FusedRuleWalk.WalksStarted;
            var result = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), CheckOnly: true,
                SourceFormat: InitialReferenceFormat.Fixed), new RoslynBackend());
            Assert.True(result.Success, string.Join("\n", result.Errors));
            Assert.Equal(2, FusedRuleWalk.WalksStarted - before);   // the pre-bind screens, then the post-bind screens of the one text
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Every concrete parse-tree rule visitor in the compiler and the front end, with why it is not part of a fused walk.</summary>
    private static readonly Dictionary<string, string> WalksOfTheirOwn = new(StringComparer.Ordinal)
    {
        ["ParseArm"] = "VersionConformancePass's parse arm: the group tail's terminal pass, ordered after every other tail pass and reading the bound model",
        ["FlagConformancePass"] = "follows the tail, and a no-op without a >>FLAG directive",
        ["Collector"] = "ExceptionPerformDirectiveScope.Collector, the front end's directive scope over one exception-checking PERFORM's subtree, not the whole tree",
    };

    [Fact]
    public void TheOnlyRuleVisitorsAreTheNamedWalksOfTheirOwn()
    {
        var found = new SortedSet<string>(StringComparer.Ordinal);
        foreach (var assembly in new[] { typeof(CompilerDriver).Assembly, typeof(CobolParserCore).Assembly })
            foreach (var type in assembly.GetTypes())
            {
                if (type.IsAbstract || type.IsInterface) continue;
                for (var b = type.BaseType; b is not null; b = b.BaseType)
                    if (b.IsGenericType && b.GetGenericTypeDefinition().Name.StartsWith("CobolParserCoreBaseVisitor", StringComparison.Ordinal))
                    { found.Add(type.Name); break; }
            }
        Assert.Equal(WalksOfTheirOwn.Keys.Order(StringComparer.Ordinal), found);
    }
}
