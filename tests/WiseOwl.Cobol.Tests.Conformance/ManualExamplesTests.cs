// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ EVERY EXAMPLE THE USER GUIDE PRINTS DOES WHAT THE PAGE SAYS IT DOES. <c>scripts/docchecks/manual.py</c> extracts the examples of the
/// hand-written pages to <c>tests/doc-facts/manual-examples.json</c> and holds the file to the pages; this test compiles and runs them
/// (<see cref="ManualExamples"/>). No compiler test opens the Markdown.
/// <para>One row is one section of a page. Its files and programs share a directory, as they do for the reader who saves them: a program finds
/// its data file, its copybook, its <c>mcs.json</c> and the program it calls there, and a C# host references the section's COBOL programs. A
/// program with no output on its page is compiled only. A section that continues an earlier one, as the steps of the tutorial do, runs in
/// the directory that section left.</para>
/// </summary>
/// <typeparam name="TSlot">This partition's slot.</typeparam>
public abstract class ManualExamplesTestsBase<TSlot>
    where TSlot : ITestPartitionSlot
{
    /// <summary>Partition count: xUnit runs one class serially, and each section compiles and runs a few programs.</summary>
    public const int Partitions = 8;

    /// <summary>Every section that prints a program.</summary>
    [PartitionedRowSource(nameof(Sections))]
    public static IEnumerable<object[]> AllSections() => ManualExamples.SectionNames();

    /// <summary>This partition's share of the sections.</summary>
    public static IEnumerable<object[]> Sections() => TestPartitioning.SliceRows<TSlot>(AllSections(), Partitions);

    [Theory]
    [MemberData(nameof(Sections))]
    public void AManualSectionsPrograms_CompileAndPrintWhatThePageShows(string section) => ManualExamples.Verify(ManualExamples.Section(section));
}

/// <summary>The examples that are no whole program: each is completed here, or named with the reason it does not run.</summary>
public sealed class ManualFragmentTests
{
    private const string CompilerMessage = "getting-started.md#read-a-compiler-message";
    private const string LocaleRuns = "user-guide/locale-and-collation.md#which-locale-is-current";
    private const string EnvironmentValue = "user-guide/run-units.md#the-environment-and-the-command-line";
    private const string ParallelHost = "user-guide/run-units.md#a-program-called-from-a-net-host";

    /// <summary>Every fragment the pages print, and the test that completes it or the reason it does not run.</summary>
    private static readonly Dictionary<string, string> Accounted = new()
    {
        [CompilerMessage] = nameof(TheGettingStartedMessage_IsTheCompilersMessage),
        [LocaleRuns] = nameof(TheLocaleRuns_PrintWhatThePageShows),
        [ParallelHost] = nameof(TheParallelHost_PricesEveryOrder),
        [EnvironmentValue] = nameof(TheEnvironmentValue_IsTheVariablesOrThePagesDefault),
        ["user-guide/listing.md#the-json-listing"] = "not run: an outline of the JSON listing with values left out; the listing tests hold the document to its schema",
    };

    [Fact]
    public void EveryFragment_IsCompletedByATest_OrNamedWithAReason() =>
        Assert.Equal(Accounted.Keys.Order(StringComparer.Ordinal), ManualExamples.Fragments().Select(f => f.Section).Order(StringComparer.Ordinal));

    /// <summary>The page has the reader write GREETINGS for GREETING in the program of its first section.</summary>
    [Fact]
    public void TheGettingStartedMessage_IsTheCompilersMessage()
    {
        string source = ManualExamples.Section("getting-started.md#write-a-program").GetProperty("programs")[0].GetProperty("source").GetString()!;
        string wrong = source.Replace("DISPLAY GREETING\n", "DISPLAY GREETINGS\n", StringComparison.Ordinal);
        Assert.NotEqual(source, wrong);
        ManualExamples.InDirectory(dir =>
        {
            var compiled = ManualExamples.Compile(dir, "hello.cob", wrong, 2023, "fixed");
            Assert.False(compiled.Success);
            ManualExamples.AssertMessages(CompilerMessage, ManualExamples.Fragment(CompilerMessage), dir, compiled);
        });
    }

    /// <summary>The runs of <c>loc.dll</c> that set the user default locale. The page's run with no variable shows the culture of the
    /// machine, which a test does not know.</summary>
    [Fact]
    public void TheLocaleRuns_PrintWhatThePageShows()
    {
        var program = ManualExamples.Section("user-guide/locale-and-collation.md#ordering-by-locale").GetProperty("programs")[0];
        var runs = Regex.Matches(ManualExamples.Fragment(LocaleRuns), @"^\$ (?<variable>\w+)=(?<value>\S+) dotnet loc\.dll\n(?<output>.*)$", RegexOptions.Multiline);
        Assert.Equal(2, runs.Count);
        ManualExamples.InDirectory(dir =>
        {
            Assert.True(ManualExamples.Compile(dir, program).Success);
            foreach (Match run in runs)
            {
                var (ok, stdout, detail) = CutRunner.Run(Path.Combine(dir, "loc.dll"), dir, null,
                    new Dictionary<string, string?> { [run.Groups["variable"].Value] = run.Groups["value"].Value });
                Assert.True(ok, detail);
                Assert.Equal(run.Groups["output"].Value, stdout);
            }
        });
    }

    /// <summary>The ACCEPT the page prints, completed as a program: the variable's value where it is set, and the page's own where it is not.</summary>
    [Fact]
    public void TheEnvironmentValue_IsTheVariablesOrThePagesDefault()
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. WORKDIR.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WORK-DIR PIC X(20).
            PROCEDURE DIVISION.
            {ManualExamples.Fragment(EnvironmentValue)}
            DISPLAY WORK-DIR
            STOP RUN.
            """;
        ManualExamples.InDirectory(dir =>
        {
            Assert.True(ManualExamples.Compile(dir, "workdir.cob", source, 2023, "free").Success);
            foreach (var (value, shown) in new[] { ("/data/in", "/data/in"), (null, "/tmp") })
            {
                var (ok, stdout, detail) = CutRunner.Run(Path.Combine(dir, "workdir.dll"), dir, null, new Dictionary<string, string?> { ["WORKDIR"] = value });
                Assert.True(ok, detail);
                Assert.Equal(shown, stdout.TrimEnd());
            }
        });
    }

    /// <summary>The statement the page prints, completed with the PRICING program and the orders it names.</summary>
    [Fact]
    public void TheParallelHost_PricesEveryOrder()
    {
        const string pricing = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PRICING.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01 QUANTITY PIC 9(5).
                   01 TOTAL    PIC 9(7)V99.
                   PROCEDURE DIVISION USING BY VALUE QUANTITY RETURNING TOTAL.
                       COMPUTE TOTAL = QUANTITY * 1.25
                       GOBACK.
            """;
        string host = $$"""
            using System;
            using System.Linq;
            using System.Threading.Tasks;
            using WiseOwl.Cobol.Runtime.Control;

            var orders = Enumerable.Range(1, 8).Select(n => new Order { Quantity = n }).ToArray();
            {{ManualExamples.Fragment(ParallelHost)}}
            Console.WriteLine(string.Join(" ", orders.Select(o => (int)(o.Total * 100))));

            sealed class Order { public long Quantity; public decimal Total; }
            """;
        ManualExamples.InDirectory(dir =>
        {
            Assert.True(ManualExamples.Compile(dir, "pricing.cob", pricing, 2023, "fixed").Success);
            var (exit, stdout, detail) = ManualExamples.RunHost(dir, "Host", host, ["pricing"]);
            Assert.True(exit == 0, detail);
            Assert.Equal("125 250 375 500 625 750 875 1000", stdout);
        });
    }

    /// <summary>The command's own parser takes every <c>cobol</c> command line that a page prints.</summary>
    [Fact]
    public void EveryCommandLineThePagesPrint_IsOneTheCommandTakes()
    {
        var commands = ManualExamples.Commands().ToList();
        Assert.NotEmpty(commands);
        Assert.All(commands, line =>
        {
            string[] words = line.Split(' ', StringSplitOptions.RemoveEmptyEntries)[1..];
            var parser = words[0] == DiagnosticHelp.ExplainName ? DiagnosticHelp.BuildParser() : Program.BuildParser(_ => null).Command;
            var errors = parser.Parse(words).Errors.Select(e => e.Message).ToList();
            Assert.True(errors.Count == 0, $"{line}: {string.Join("; ", errors)}");
        });
    }
}

// The partitions, each its own xUnit collection.

/// <summary>Manual-examples partition 0 of <see cref="ManualExamplesTestsBase{TSlot}.Partitions"/>.</summary>
public sealed class ManualExamplesTests_P0 : ManualExamplesTestsBase<Slot0>;

/// <summary>Manual-examples partition 1.</summary>
public sealed class ManualExamplesTests_P1 : ManualExamplesTestsBase<Slot1>;

/// <summary>Manual-examples partition 2.</summary>
public sealed class ManualExamplesTests_P2 : ManualExamplesTestsBase<Slot2>;

/// <summary>Manual-examples partition 3.</summary>
public sealed class ManualExamplesTests_P3 : ManualExamplesTestsBase<Slot3>;

/// <summary>Manual-examples partition 4.</summary>
public sealed class ManualExamplesTests_P4 : ManualExamplesTestsBase<Slot4>;

/// <summary>Manual-examples partition 5.</summary>
public sealed class ManualExamplesTests_P5 : ManualExamplesTestsBase<Slot5>;

/// <summary>Manual-examples partition 6.</summary>
public sealed class ManualExamplesTests_P6 : ManualExamplesTestsBase<Slot6>;

/// <summary>Manual-examples partition 7.</summary>
public sealed class ManualExamplesTests_P7 : ManualExamplesTestsBase<Slot7>;
