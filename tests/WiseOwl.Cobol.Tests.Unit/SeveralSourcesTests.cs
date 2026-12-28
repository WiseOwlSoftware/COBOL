// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections;
using System.Diagnostics;
using System.Text.Json;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The command given several sources: one assembly with the programs of them all, each source read as though it were compiled alone
/// (docs/rearchitecture/DESIGN-USER-DOCUMENTATION.md §6.2), and the options that go with it.</summary>
public sealed class SeveralSourcesTests : IDisposable
{
    private readonly string _work = ScratchDirectory.Create("cobol-several-");

    public void Dispose() => ScratchDirectory.Remove(_work);

    private string File(string name, params string[] lines)
    {
        string path = Path.Combine(_work, name);
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        System.IO.File.WriteAllText(path, string.Join("\n", lines) + "\n");
        return name;
    }

    private ProcessObservation Cobol(params string[] arguments)
    {
        var psi = new ProcessStartInfo(TestRepo.CobolCommand) { WorkingDirectory = _work };
        foreach (string argument in arguments) psi.ArgumentList.Add(argument);
        return ProcessObserver.ObserveOrThrow(psi);
    }

    private static string[] Lines(string text) => text.ReplaceLineEndings("\n").TrimEnd('\n').Split('\n');

    /// <summary>A program in free form that displays <paramref name="text"/>, with no end marker.</summary>
    private string Shows(string file, string program, string text, params string[] first) =>
        File(file, [">>SOURCE FORMAT FREE", .. first, "identification division.", $"program-id. {program}.", "procedure division.", $"display \"{text}\"."]);

    /// <summary>A fixed-form main program, a free-form one in a subfolder and a function given last, which the main program's REPOSITORY names:
    /// a call by name and a function reference reach them in the one assembly, and the copybook both copy is found for each.</summary>
    [Fact]
    public void TheSources_MakeOneAssembly_WhateverTheirOrderAndForm()
    {
        File("books/item.cpy", "       01 N PIC 9(4).");
        File("main.cob",
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. MAINP.", "       ENVIRONMENT DIVISION.", "       CONFIGURATION SECTION.",
            "       REPOSITORY.", "           FUNCTION TWICE.", "       DATA DIVISION.", "       WORKING-STORAGE SECTION.", "       COPY \"item.cpy\".",
            "       PROCEDURE DIVISION.", "           MOVE TWICE(21) TO N.", "           DISPLAY \"MAIN \" N.", "           CALL \"HELPER\" USING N.",
            "           DISPLAY \"BACK \" N.", "           STOP RUN.");
        File("sub/helper.cob",
            ">>SOURCE FORMAT FREE", "identification division.", "program-id. helper.", "data division.", "linkage section.", "copy \"item.cpy\".",
            "procedure division using n.", "add 1 to n", "display \"HELPER \" n.");
        File("twice.cob",
            "       IDENTIFICATION DIVISION.", "       FUNCTION-ID. TWICE.", "       DATA DIVISION.", "       LINKAGE SECTION.", "       01 X PIC 9(4).",
            "       01 R PIC 9(4).", "       PROCEDURE DIVISION USING X RETURNING R.", "           COMPUTE R = X * 2.", "       END FUNCTION TWICE.");

        var run = Cobol("main.cob", "sub/helper.cob", "twice.cob", "--copy", "books", "-o", "out/app.dll", "--run");

        Assert.Equal("", run.Stderr);
        Assert.Equal(["MAIN 0042", "HELPER 0043", "BACK 0043"], Lines(run.Stdout));
        Assert.Equal(["WiseOwl.Cobol.Runtime.dll", "app.dll"], Directory.GetFiles(Path.Combine(_work, "out"), "*.dll").Select(Path.GetFileName).Order(StringComparer.Ordinal));
    }

    /// <summary>The state a source's directives set ends with the source: neither the reference format, a compilation variable, a REPLACE nor
    /// a TURN of the first reaches the second, which is written in fixed form and would read otherwise under each.</summary>
    [Fact]
    public void NoDirective_ReachesAnotherSource()
    {
        File("first.cob",
            ">>SOURCE FORMAT FREE", ">>DEFINE LEAKS AS 1", ">>TURN EC-SIZE CHECKING ON", "replace ==SHOWN== by ==\"REPLACED\"==.",
            "identification division.", "program-id. first1.", "procedure division.", "call \"SECOND1\".");
        File("second.cob",
            "       IDENTIFICATION DIVISION.", "       PROGRAM-ID. SECOND1.", "       DATA DIVISION.", "       WORKING-STORAGE SECTION.",
            "       01 SHOWN PIC X(3) VALUE \"OWN\".", "       01 N PIC 9 VALUE 9.", "       PROCEDURE DIVISION.",
            "      * With checking on for EC-SIZE the ADD would end the run unit.", "           ADD 1 TO N.", "       >>IF LEAKS IS DEFINED",
            "           DISPLAY \"LEAK\".", "       >>ELSE", "           DISPLAY SHOWN.", "       >>END-IF");

        var run = Cobol("first.cob", "second.cob", "-o", "app.dll", "--run");

        Assert.Equal((0, ""), (run.ExitCode, run.Stderr));
        Assert.Equal(["OWN"], Lines(run.Stdout));
    }

    /// <summary>Only the format of a program definition brackets its end marker (§2023:10.6.1; §2023:10.7.3 SR1), so a function or a program
    /// prototype that ends its source without one is refused, with the one error it has alone, wherever its source stands.</summary>
    [Theory]
    [InlineData("function-id. f1.", "procedure division returning r.", "END FUNCTION")]
    [InlineData("program-id. f1 is prototype.", "procedure division using r.", "END PROGRAM")]
    public void AFunctionOrPrototypeWithoutItsEndMarker_IsRefusedInEveryPlace(string id, string header, string marker)
    {
        File("f.cob", ">>SOURCE FORMAT FREE", "identification division.", id, "data division.", "linkage section.", "01 r pic 9.", header);
        Shows("m.cob", "m1", "M");

        foreach (string[] sources in (string[][])[["f.cob"], ["f.cob", "m.cob"], ["m.cob", "f.cob"]])
        {
            var run = Cobol([.. sources, "-o", "app.dll"]);
            string said = run.Stdout + run.Stderr;
            Assert.True(run.ExitCode == 65, $"{string.Join(' ', sources)}: {run.ExitCode} {said}");
            string error = Assert.Single(Lines(said), l => l.Contains("error COBOL", StringComparison.Ordinal));
            Assert.Contains(marker, error, StringComparison.Ordinal);
            Assert.Contains("f.cob", error, StringComparison.Ordinal);
        }
    }

    /// <summary>The main program is the first program of the first source given that has one, even where that source holds a function too;
    /// <c>--main</c> names another, in any case of letters.</summary>
    [Fact]
    public void TheMainProgram_IsTheFirstGiven_OrTheOneNamed()
    {
        File("f.cob",
            ">>SOURCE FORMAT FREE", "identification division.", "function-id. f1.", "data division.", "linkage section.", "01 r pic 9.",
            "procedure division returning r.", "move 7 to r.", "end function f1.", "identification division.", "program-id. infile.",
            "procedure division.", "display \"INFILE\".", "end program infile.");
        File("a.cob",
            ">>SOURCE FORMAT FREE", "identification division.", "program-id. a1.", "environment division.", "configuration section.", "repository.",
            "function f1.", "procedure division.", "display \"A\" f1.");

        Assert.Equal("A7", Lines(Cobol("a.cob", "f.cob", "-o", "o1/app.dll", "--run").Stdout)[0]);
        Assert.Equal("INFILE", Lines(Cobol("f.cob", "a.cob", "-o", "o2/app.dll", "--run").Stdout)[0]);
        Assert.Equal("INFILE", Lines(Cobol("a.cob", "f.cob", "--main", "InFile", "-o", "o3/app.dll", "--run").Stdout)[0]);
    }

    /// <summary>Two sources may name each other: for each, the other's definition is a unit compiled apart, whose information the external
    /// repository holds (§2023:12.3.8.3 SR10, SR14; §2023:8.13). FEVEN and FODD ask each other down to 0, and PB and PC call each other.</summary>
    [Theory]
    [InlineData("csharp")]
    [InlineData("cecil")]
    [InlineData("srm")]
    public void SourcesThatNameEachOther_FindEachOther(string backend)
    {
        string[] Function(string name, string other, int atZero) => [">>SOURCE FORMAT FREE", "identification division.", $"function-id. {name}.",
            "environment division.", "configuration section.", "repository.", $"function {other}.", "data division.", "linkage section.", "01 n pic 9(4).", "01 r pic 9.",
            "procedure division using n returning r.", $"if n = 0 move {atZero} to r else move {other}(n - 1) to r end-if.", $"end function {name}."];
        string[] Called(string name, string other, string step) => [">>SOURCE FORMAT FREE", "identification division.", $"program-id. {name} recursive.",
            "environment division.", "configuration section.", "repository.", $"program {other}.", "data division.", "linkage section.", "01 n pic 9(4).",
            "procedure division using n.", $"display \"{name} \" n.", $"{step} if n > 0 call {other} using n end-if."];
        File("feven.cob", Function("feven", "fodd", 1));
        File("fodd.cob", Function("fodd", "feven", 0));
        File("pb.cob", Called("pb", "pc", ""));
        File("pc.cob", Called("pc", "pb", "subtract 1 from n"));
        File("main.cob", ">>SOURCE FORMAT FREE", "identification division.", "program-id. main1.", "environment division.", "configuration section.", "repository.",
            "function feven", "program pb.", "data division.", "working-storage section.", "01 n pic 9(4) value 2.", "procedure division.",
            "display feven(4) feven(7)", "call pb using n.");

        foreach (string[] order in (string[][])[["main.cob", "feven.cob", "fodd.cob", "pb.cob", "pc.cob"], ["main.cob", "pc.cob", "pb.cob", "fodd.cob", "feven.cob"]])
        {
            var run = Cobol([.. order, "--backend", backend, "-o", "app.dll", "--run"]);
            Assert.Equal("", run.Stderr);
            Assert.Equal(["10", "pb 0002", "pc 0002", "pb 0001", "pc 0001"], Lines(run.Stdout));
        }
    }

    /// <summary>A definition of a later source is one of the external repository, which is there only when it is updated (§2023:8.4.6.7): with
    /// <c>--repository-update off</c> a source names what the command gives before it, as §2023:12.3.8.4 GR10 a) has it.</summary>
    [Theory]
    [InlineData("on", 0, 0)]
    [InlineData("off", 65, 0)]
    public void ALaterSource_IsFoundOnlyWhenTheRepositoryIsUpdated(string update, int askedFirst, int askedLast)
    {
        File("asks.cob", ">>SOURCE FORMAT FREE", "identification division.", "program-id. asks1.", "environment division.", "configuration section.", "repository.",
            "program given1.", "procedure division.", "call given1.");
        Shows("given.cob", "given1", "GIVEN");

        var first = Cobol("asks.cob", "given.cob", "--repository-update", update, "-o", "first.dll");
        Assert.Equal(askedFirst, first.ExitCode);
        Assert.Equal(askedFirst != 0, first.Stderr.Contains("asks.cob(7,1): error COBOL5962", StringComparison.Ordinal));
        Assert.Equal(askedLast, Cobol("given.cob", "asks.cob", "--main", "asks1", "--repository-update", update, "-o", "last.dll").ExitCode);
    }

    /// <summary>Within one source a specifier still names a program specified before it, a prototype, or one of the external repository (§2023:12.3.8.3 SR14).</summary>
    [Fact]
    public void AProgramSpecifiedLaterInTheSameSource_IsNotFound()
    {
        File("a.cob", ">>SOURCE FORMAT FREE", "identification division.", "program-id. a1.", "environment division.", "configuration section.", "repository.",
            "program late1.", "procedure division.", "call late1.", "end program a1.",
            "identification division.", "program-id. late1.", "procedure division.", "continue.", "end program late1.");
        Shows("b.cob", "b1", "B");

        Assert.Contains("a.cob(7,1): error COBOL5962", Cobol("a.cob", "b.cob", "-o", "app.dll").Stderr, StringComparison.Ordinal);
    }

    [Fact]
    public void AMainProgramNoSourceDefines_IsRefused_WithTheProgramsThereAre()
    {
        Shows("a.cob", "a1", "A");
        Shows("b.cob", "b1", "B");

        var run = Cobol("a.cob", "b.cob", "--main", "C1", "-o", "app.dll");

        Assert.Equal(65, run.ExitCode);
        Assert.Contains("no program 'C1' to start (--main): the sources define a1, b1", run.Stderr, StringComparison.Ordinal);
        Assert.False(System.IO.File.Exists(Path.Combine(_work, "app.dll")));
    }

    /// <summary><c>--library</c> makes an assembly with no entry point of a source whose first unit is a program, and a runtimeconfig.json, which
    /// only a program that starts needs, is not written.</summary>
    [Fact]
    public void ALibrary_StartsNoProgram()
    {
        Shows("a.cob", "a1", "A");

        var run = Cobol("a.cob", "--library", "-o", "app.dll", "--run");

        Assert.Equal(64, run.ExitCode);   // --run of a library: a usage error (the manual's exit-status table)
        Assert.True(System.IO.File.Exists(Path.Combine(_work, "app.dll")));
        Assert.False(System.IO.File.Exists(Path.Combine(_work, "app.runtimeconfig.json")));
        Assert.Equal(1, Cobol("a.cob", "--library", "--main", "a1").ExitCode);   // the two exclude each other: a command line the parser refuses
    }

    /// <summary>Each source's faults are reported at its own file and line, those of every source in one run, and a source that is missing is named.</summary>
    [Fact]
    public void AFault_NamesItsOwnSource()
    {
        File("a.cob", ">>SOURCE FORMAT FREE", "identification division.", "program-id. a1.", "procedure division.", "move 1 to nope.");
        File("b.cob", ">>SOURCE FORMAT FREE", "identification division.", "program-id. b1.", "procedure division.", "continue.", "move 1 to nada.");

        var run = Cobol("a.cob", "b.cob", "-o", "app.dll");
        Assert.Equal(65, run.ExitCode);
        Assert.Contains("a.cob(5,11): error COBOL1639", run.Stderr, StringComparison.Ordinal);
        Assert.Contains("b.cob(6,11): error COBOL1639", run.Stderr, StringComparison.Ordinal);

        var missing = Cobol("a.cob", "gone.cob", "-o", "app.dll");
        Assert.Equal(66, missing.ExitCode);
        Assert.Contains("source file not found: gone.cob", missing.Stderr, StringComparison.Ordinal);
    }

    /// <summary>A program that does not parse is refused at its own line, and the source after it is checked too.</summary>
    [Fact]
    public void ASyntaxError_NamesItsOwnSource()
    {
        Shows("a.cob", "a1", "A");
        File("b.cob", ">>SOURCE FORMAT FREE", "identification division.", "program-id. b1.", "procedure division.", "move to to.");

        var run = Cobol("a.cob", "b.cob", "-o", "app.dll");

        Assert.Equal(65, run.ExitCode);
        Assert.All(Lines(run.Stderr), line => Assert.StartsWith("  b.cob(5,", line, StringComparison.Ordinal));
    }

    /// <summary>§2023:7.3.10: COBOL-WORDS changes the words of the compilation group, so the sources of one state the same change or are refused.</summary>
    [Fact]
    public void TheCobolWordsDirectives_OfTheSources_AgreeOrAreRefused()
    {
        const string show = ">>COBOL-WORDS EQUATE \"DISPLAY\" WITH \"SHOW\"";
        File("a.cob", ">>SOURCE FORMAT FREE", show, "identification division.", "program-id. a1.", "procedure division.", "show \"A\" call \"B1\".");
        File("b.cob", ">>SOURCE FORMAT FREE", show, "identification division.", "program-id. b1.", "procedure division.", "show \"B\".");
        Shows("c.cob", "c1", "C");

        Assert.Equal(["A", "B"], Lines(Cobol("a.cob", "b.cob", "-o", "app.dll", "--run").Stdout));
        var refused = Cobol("a.cob", "c.cob", "-o", "no.dll");
        Assert.Equal(65, refused.ExitCode);
        Assert.Contains("'c.cob' and 'a.cob' have different >>COBOL-WORDS directives", refused.Stderr, StringComparison.Ordinal);
    }

    /// <summary>§2023:10.6.2 SR1, prototypes precede the other units, is asked of each source; within one it still holds.</summary>
    [Fact]
    public void Prototypes_PrecedeTheOtherUnitsOfTheirOwnSource()
    {
        string[] prototype = ["identification division.", "program-id. p1 is prototype.", "end program p1."];
        string[] Caller(string name, string then) => ["identification division.", $"program-id. {name}.", "environment division.", "configuration section.",
            "repository.", "program p1.", "procedure division.", "call p1", $"{then}.", $"end program {name}."];
        File("a.cob", [">>SOURCE FORMAT FREE", .. prototype, .. Caller("a1", "call \"B1\"")]);
        File("b.cob", [">>SOURCE FORMAT FREE", .. prototype, .. Caller("b1", "continue")]);
        Shows("p.cob", "p1", "P");
        File("late.cob", [">>SOURCE FORMAT FREE", .. Caller("late1", "continue"), .. prototype]);

        var run = Cobol("a.cob", "b.cob", "p.cob", "-o", "app.dll", "--run");
        Assert.Equal("", run.Stderr);
        Assert.Equal(["P", "P"], Lines(run.Stdout));
        Assert.Contains("late.cob(13,", Cobol("p.cob", "late.cob", "-o", "no.dll").Stderr, StringComparison.Ordinal);
    }

    /// <summary>A warning named by <c>--warning-as-error</c>, or every one under <c>all</c>, is an error that leaves no assembly; one that
    /// <c>--warning-not-as-error</c> names stays a warning. COBOL2297 is §2023:7.3.20.4 GR2's, a POP that restores nothing.</summary>
    [Theory]
    [InlineData(65, "error", "--warning-as-error", "COBOL2297")]
    [InlineData(65, "error", "--warning-as-error", "all")]
    [InlineData(0, "warning", "--warning-as-error", "COBOL2894")]
    [InlineData(0, "warning", "--warning-as-error", "all", "--warning-not-as-error", "cobol2297")]
    public void AWarning_IsAnError_WhenTheCommandSaysSo(int status, string severity, params string[] options)
    {
        Shows("a.cob", "a1", "A", ">>POP TURN");

        var run = Cobol(["a.cob", "-o", "app.dll", .. options]);

        Assert.Equal(status, run.ExitCode);
        Assert.Contains($"a.cob(2,1): {severity} COBOL2297", run.Stderr, StringComparison.Ordinal);
        Assert.Equal(status == 0, System.IO.File.Exists(Path.Combine(_work, "app.dll")));
    }

    /// <summary>The build report names what a build tool compares and shows: each file read, each place looked in vain, each environment
    /// variable read, each file written, and each diagnostic with its file, line, column and page.</summary>
    [Fact]
    public void TheBuildReport_SaysWhatTheCompilationReadWroteAndFound()
    {
        File("books/item.cpy", "01 n pic 9.");
        Shows("a.cob", "a1", "A", ">>POP TURN");
        File("b.cob", ">>SOURCE FORMAT FREE", ">>DEFINE SEVERAL-SOURCES AS PARAMETER", "identification division.", "program-id. b1.", "data division.",
            "working-storage section.", "copy item.", "procedure division.", "continue.");

        Assert.Equal(0, Cobol("a.cob", "b.cob", "--copy", "books", "-o", "out/app.dll", "--build-report", "obj/report.json").ExitCode);
        using var report = JsonDocument.Parse(System.IO.File.ReadAllText(Path.Combine(_work, "obj", "report.json")));
        var root = report.RootElement;
        string[] Paths(string name) => [.. root.GetProperty(name).EnumerateArray().Select(e => Path.GetRelativePath(_work, e.GetString()!).Replace('\\', '/'))];

        Assert.Equal((0, false), (root.GetProperty("exitCode").GetInt32(), root.GetProperty("library").GetBoolean()));
        Assert.Equal(["a.cob", "b.cob", "books/item.cpy"], Paths("filesRead"));
        Assert.Contains("books/item", Paths("notFound"), StringComparer.OrdinalIgnoreCase);
        Assert.Equal("SEVERAL-SOURCES", root.GetProperty("environment")[0].GetProperty("name").GetString(), ignoreCase: true);
        Assert.Contains("out/app.dll", Paths("outputs"));
        Assert.All(Paths("outputs"), output => Assert.True(System.IO.File.Exists(Path.Combine(_work, output)), output));
        var warning = root.GetProperty("diagnostics")[0];
        Assert.Equal(("warning", "COBOL2297", 2, 1), (warning.GetProperty("severity").GetString(), warning.GetProperty("code").GetString(),
            warning.GetProperty("line").GetInt32(), warning.GetProperty("column").GetInt32()));
        Assert.Equal(Path.Combine(_work, "a.cob"), warning.GetProperty("file").GetString());
        Assert.EndsWith("/cobol2297/", warning.GetProperty("help").GetString(), StringComparison.Ordinal);
    }

    /// <summary>A listing holds every source, each under a heading, its copybook lines within it, and a LISTING OFF of one ends with it.</summary>
    [Fact]
    public void TheListing_HoldsEverySource()
    {
        File("item.cpy", "01 n pic 9.");
        File("a.cob", ">>SOURCE FORMAT FREE", "identification division.", "program-id. a1.", ">>LISTING OFF", "procedure division.", "continue.");
        File("b.cob", ">>SOURCE FORMAT FREE", "identification division.", "program-id. b1.", "data division.", "working-storage section.", "copy item.",
            "procedure division.", "move 1 to n.");

        Assert.Equal(0, Cobol("a.cob", "b.cob", "-o", "app.dll", "--listing-format", "text", "--listing-format", "json", "--listing-sections", "all").ExitCode);

        string[] text = Lines(System.IO.File.ReadAllText(Path.Combine(_work, "app.lst")));
        int IndexOf(string part) => Array.FindIndex(text, line => line.Contains(part, StringComparison.Ordinal));
        Assert.True(IndexOf("SOURCE a.cob") < IndexOf("program-id. a1.") && IndexOf("program-id. a1.") < IndexOf("SOURCE b.cob"));
        Assert.True(IndexOf("SOURCE b.cob") < IndexOf("program-id. b1.") && IndexOf("program-id. b1.") < IndexOf("01 n pic 9."));
        Assert.True(IndexOf("01 n pic 9.") < IndexOf("move 1 to n."));
        Assert.Equal(-1, IndexOf("continue."));
        using var json = JsonDocument.Parse(System.IO.File.ReadAllText(Path.Combine(_work, "app.lst.json")));
        Assert.Equal(["a.cob:source", "b.cob:source", "item.cpy:library"],
            json.RootElement.GetProperty("files").EnumerateArray().Select(f => $"{Path.GetFileName(f.GetProperty("path").GetString())}:{f.GetProperty("role").GetString()}")
                .Order(StringComparer.Ordinal), StringComparer.OrdinalIgnoreCase);
    }

    /// <summary>The joined directive results hold every event of every source: each member of <see cref="DirectiveResults"/> has what the sources
    /// have together, and none of one source is in force in the text of another.</summary>
    [Fact]
    public void TheJoinedDirectives_AreThoseOfEverySource()
    {
        string[] directives = [">>TURN EC-ALL CHECKING ON", ">>REF-MOD-ZERO-LENGTH ON", ">>FLAG-02 ON", ">>PROPAGATE ON", ">>LEAP-SECOND ON",
            ">>DEFINE V AS 1", ">>PUSH TURN"];
        const string words = ">>COBOL-WORDS RESERVE \"FIDDLE\"";
        string[] sources = [Path.Combine(_work, Shows("a.cob", "a1", "A", [words, .. directives])), Path.Combine(_work, Shows("b.cob", "b1", "B", [words, .. directives]))];
        var driver = new FrontendDriver(new FrontendOptions { Edition = EditionInfo.Of(2023) });
        var bag = new DiagnosticBag();

        var joined = driver.Parse(sources, bag);
        var alone = sources.Select(s => driver.Parse(s, new DiagnosticBag()).Directives).ToList();

        Assert.False(bag.HasErrors, string.Join("\n", bag.Diagnostics));
        Assert.Equal(alone[0].CobolWordsMap.DirectiveText, joined.Directives.CobolWordsMap.DirectiveText);
        foreach (var member in typeof(DirectiveResults).GetProperties().Where(p => p.PropertyType != typeof(CobolWordsMap)))
        {
            int Count(DirectiveResults of) => ((IEnumerable)member.GetValue(of)!).Cast<object>().Count();
            Assert.True(Count(alone[0]) > 0, $"the sources state nothing for {member.Name}");
            Assert.Equal(alone.Sum(Count), Count(joined.Directives));
        }
        int second = joined.Sources[1].FirstLine;
        var turns = joined.Directives.TurnEvents;
        Assert.True(turns[1].Line >= second);
        Assert.False(turns.InEffectAt(0, second));
        Assert.True(turns.InEffectAt(0, second - 1) && turns.InEffectAt(1, turns[1].Line + 1));
    }

    /// <summary>The documents of a module of several sources are named from the deepest directory that holds them all.</summary>
    [Fact]
    public void TheDocumentRoot_HoldsEverySource()
    {
        string At(string path) => Path.Combine(_work, path);
        Assert.Equal(At("src"), SourceDocuments.RootOf([At("src/a.cob")]));
        Assert.Equal(At("src"), SourceDocuments.RootOf([At("src/x/a.cob"), At("src/b.cob")]));
        Assert.Equal(At("src"), SourceDocuments.RootOf([At("src/x/a.cob"), At("src/xy/b.cob")]));
    }
}
