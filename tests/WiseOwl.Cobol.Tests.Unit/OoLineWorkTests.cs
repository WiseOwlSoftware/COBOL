// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// What binding a line of classes costs is counted, not timed. Class k inherits class k-1 and implements interface k, which inherits interface k-1 (§2023:9.3.9, §2023:9.3.10), so it answers for k
/// interfaces and has k superclasses. The binder reads each class of a lineage, and each interface of a closure, a number of times that does not depend on the length: a reader that has many methods to
/// find reads the lineage once and not once for each. What it reads in a line of n is then a polynomial of the second degree in n, the number of pairs, whose third difference is zero.
/// </summary>
public sealed class OoLineWorkTests
{
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ReadingALine_GrowsWithThePairsOfItsClassesAndInterfaces(bool implementing)
    {
        var read = Enumerable.Range(1, 4).Select(i => Read(10 * i, implementing)).ToArray();
        Assert.Equal(0, ThirdDifference(read.Select(r => r.Classes)));
        Assert.Equal(0, ThirdDifference(read.Select(r => r.Interfaces)));
        Assert.True(read[0] is { Classes: > 0, Interfaces: > 0 });

        static int ThirdDifference(IEnumerable<int> values) => values.ToArray() is [var a, var b, var c, var d] ? d - 3 * c + 3 * b - a : throw new ArgumentException("four values", nameof(values));
    }

    /// <summary>How many classes and interfaces the binder reads of the lineages and closures of a line of <paramref name="levels"/> classes and as many interfaces. Each class implements the interface of its
    /// level where <paramref name="implementing"/>, and otherwise the first class implements the last interface.</summary>
    private static (int Classes, int Interfaces) Read(int levels, bool implementing)
    {
        var source = new StringBuilder();
        for (int i = 0; i < levels; i++)
            source.Append($"""
                IDENTIFICATION DIVISION.
                INTERFACE-ID. I{i}{(i == 0 ? "." : $" INHERITS FROM I{i - 1}.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    INTERFACE I{i - 1}.")}
                PROCEDURE DIVISION.
                METHOD-ID. M{i}.
                PROCEDURE DIVISION.
                END METHOD M{i}.
                END INTERFACE I{i}.

                """);
        for (int i = 0; i < levels; i++)
        {
            string parent = i == 0 ? "BASE" : $"K{i - 1}";
            string? implemented = implementing ? $"I{i}" : i == 0 ? $"I{levels - 1}" : null;
            var methods = implementing ? [i] : i == 0 ? Enumerable.Range(0, levels) : [];
            source.Append($"""
                IDENTIFICATION DIVISION.
                CLASS-ID. K{i} INHERITS FROM {parent}.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS {parent}{(implemented is null ? "" : $" INTERFACE {implemented}")}.
                OBJECT.{(implemented is null ? "" : $" IMPLEMENTS {implemented}.")}
                PROCEDURE DIVISION.
                {string.Concat(methods.Select(m => $"METHOD-ID. M{m}.\nPROCEDURE DIVISION.\nEND METHOD M{m}.\n"))}
                END OBJECT.
                END CLASS K{i}.

                """);
        }
        string path = Path.Combine(Path.GetTempPath(), $"oolinework_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source.ToString());
        try
        {
            var diags = new DiagnosticBag();
            var parsed = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2023) }).Parse(path, diags);
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var edition = new EditionContext(EditionInfo.Of(2023));
            var driver = new CompilationGroupBinder();
            driver.Bind(parsed.Tree!, edition, parsed.Directives);
            Assert.True(edition.Diagnostics.Count == 0, string.Join("\n", edition.Diagnostics));
            var table = driver.Session.OoClasses;
            return (table.Classes.Sum(c => c.LineageRead), table.Interfaces.Sum(i => i.ClosureRead));
        }
        finally { FileHarness.TryDelete(path); }
    }
}
