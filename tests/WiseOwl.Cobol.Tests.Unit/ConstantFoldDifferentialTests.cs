// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE COMPILE-TIME FOLD OF AN INTRINSIC-FUNCTION CALL CHANGES NO OUTPUT (the compiler folds anything it can
/// at compile time, rather than at run time; docs/INTRINSICS_DESIGN.md, "Compile-time fold").
/// </summary>
/// <remarks>
/// <para>The fold changes the generated program on purpose, so the proof is the program's behaviour: every call of
/// <c>TestData/intrinsic-fold-corpus.tsv</c> (a constant-argument call of every catalogued function that has a constant call, boundaries and
/// argument errors among them, at each edition that has the function) is compiled once with the fold and once without it
/// (<see cref="ConstantFold.Disabled"/>, the baseline), both programs are run, and the standard output and the exit code must be identical byte for
/// byte. A call that raises, or answers an argument error, under some edition is a program of its own at COBOL-85 (where the body terminates the
/// run unit) and at COBOL-2023 (where it answers the default), so one call's termination hides no other's output.</para>
/// <para>The corpus is held to the catalog: a function the catalog gains fails <see cref="EveryCataloguedFunction_HasACallInTheCorpus_OrIsExempt"/> until
/// it has a call (which then runs both ways) or an exemption that says why none can.</para>
/// </remarks>
public sealed class ConstantFoldDifferentialTests : WiseOwlCobolTestBase
{
    private sealed record Sample(string Function, int From, int To, string Kind, string Call)
    {
        public bool Raises => Kind is "R" or "RV";
        public bool Numeric => Kind is "N" or "IN" or "R";
        public bool Impure => Kind is "I" or "IN";
        public bool IsIn(int edition) => edition >= From && (To == 0 || edition <= To);
    }

    private static readonly Lazy<IReadOnlyList<Sample>> Corpus = new(() =>
        File.ReadAllLines(TestRepo.At("tests", "WiseOwl.Cobol.Tests.Unit", "TestData", "intrinsic-fold-corpus.tsv"))
            .Where(l => l.Length > 0 && l[0] != '#')
            .Select(l => l.Split('\t'))
            .Select(c => new Sample(c[0], int.Parse(c[1], CultureInfo.InvariantCulture), int.Parse(c[2], CultureInfo.InvariantCulture), c[3], c[4]))
            .ToList());

    /// <summary>The functions with no call in the corpus, and why none can be written there.</summary>
    private static readonly Dictionary<string, string> Exempt = new(StringComparer.Ordinal)
    {
        ["HIGHEST-ALGEBRAIC"] = "its argument is a data item; the binder folds it from the PICTURE (AlgebraicFoldContainerAgreementTests)",
        ["LOWEST-ALGEBRAIC"] = "its argument is a data item; the binder folds it from the PICTURE",
        ["SMALLEST-ALGEBRAIC"] = "its argument is a data item; the binder folds it from the PICTURE",
        ["LOCALE-COMPARE"] = "the host's locale and collation data: never folded",
        ["LOCALE-DATE"] = "the host's locale data: never folded",
        ["LOCALE-TIME"] = "the host's locale data: never folded",
        ["LOCALE-TIME-FROM-SECONDS"] = "the host's locale data: never folded",
        ["EXCEPTION-FILE"] = "the run unit's last exception; EXCEPTION-STATUS stands for the family",
        ["EXCEPTION-FILE-N"] = "the run unit's last exception; EXCEPTION-STATUS stands for the family",
        ["EXCEPTION-LOCATION-N"] = "the run unit's last exception; EXCEPTION-STATUS stands for the family",
        ["MODULE-NAME"] = "the run unit's call stack",
        ["SECONDS-PAST-MIDNIGHT"] = "the clock: its value differs between the two runs",
        ["FORMATTED-CURRENT-DATE"] = "the clock: its value differs between the two runs",
        ["INTEGER-OF-FORMATTED-DATE"] = "argument-2 shall be a data item (ISO 15.48.3 AR3), so no call of it is constant",
    };

    private static IEnumerable<IntrinsicSig> Catalog() =>
        IntrinsicCatalog.All.OrderBy(s => s.Name, StringComparer.Ordinal);

    [Fact]
    public void EveryCataloguedFunction_HasACallInTheCorpus_OrIsExempt()
    {
        var inCorpus = Corpus.Value.Select(s => s.Function).ToHashSet(StringComparer.Ordinal);
        var wrong = new List<string>();
        foreach (var sig in Catalog())
        {
            bool exempt = Exempt.ContainsKey(sig.Name);
            if (!inCorpus.Contains(sig.Name) && !exempt)
                wrong.Add($"{sig.Name}: no call in TestData/intrinsic-fold-corpus.tsv and no entry in Exempt");
            if (inCorpus.Contains(sig.Name) && exempt)
                wrong.Add($"{sig.Name}: has a call in the corpus and an entry in Exempt");
        }
        foreach (var name in Corpus.Value.Select(s => s.Function).Concat(Exempt.Keys).Distinct())
            if (!IntrinsicCatalog.TryGet(name, out _)) wrong.Add($"{name}: the catalog has no such function");
        foreach (var s in Corpus.Value)
            if (IntrinsicCatalog.TryGet(s.Function, out var sig) && s.From < sig.IntroducedIn)
                wrong.Add($"{s.Call}: written from edition {s.From}, the function is from {sig.IntroducedIn}");
        Assert.True(wrong.Count == 0, "the fold's differential corpus and the catalog disagree (kb/Work PB6898):\n  " + string.Join("\n  ", wrong));
    }

    public static TheoryData<int> Editions() => new() { 85, 2002, 2014, 2023 };

    /// <summary>Every call that does not raise, at one edition: one program, both ways.</summary>
    [Theory]
    [MemberData(nameof(Editions))]
    public void TheCallsOfTheCorpus_PrintTheSameFoldedAsUnfolded(int edition)
    {
        var samples = Corpus.Value.Where(s => !s.Raises && s.IsIn(edition)).ToList();
        string source = Program(samples, edition);
        long foldedBefore = ConstantFold.Folded;
        var folded = CompileAndRunAs(source, edition, "folded", fold: true);
        long foldedHere = ConstantFold.Folded - foldedBefore;
        var baseline = CompileAndRunAs(source, edition, "baseline", fold: false);

        Assert.True(folded.Ok && baseline.Ok, $"edition {edition}: the corpus program did not compile or run\n  folded: {folded.Detail}\n  baseline: {baseline.Detail}");
        Assert.Equal(baseline.Stdout, folded.Stdout);
        Assert.Equal(baseline.Exit, folded.Exit);
        Assert.True(foldedHere > 0, $"edition {edition}: the compile folded no call at all");
        // The generated source is what the fold changes: the baseline names a runtime body for a call the fold removed.
        Assert.NotEqual(File.ReadAllText(baseline.GeneratedCs), File.ReadAllText(folded.GeneratedCs));
    }

    /// <summary>The same corpus under each standard arithmetic: the float-family functions are SDIDI bodies there (<c>CobolDec</c>, software decimal), which
    /// fold, and the integer-valued ones return through the same carrier as before.</summary>
    [Theory]
    [InlineData(2002, "STANDARD")]
    [InlineData(2014, "STANDARD")]
    [InlineData(2014, "STANDARD-DECIMAL")]
    [InlineData(2023, "STANDARD-DECIMAL")]
    public void TheCallsOfTheCorpus_PrintTheSameFoldedAsUnfolded_UnderAStandardArithmetic(int edition, string arithmetic)
    {
        var samples = Corpus.Value.Where(s => !s.Raises && s.IsIn(edition)).ToList();
        string source = Program(samples, edition, arithmetic);
        var folded = CompileAndRunAs(source, edition, "folded", fold: true);
        var baseline = CompileAndRunAs(source, edition, "baseline", fold: false);
        Assert.True(folded.Ok && baseline.Ok, $"edition {edition} ARITHMETIC IS {arithmetic}: the corpus program did not compile or run\n  folded: {folded.Detail}\n  baseline: {baseline.Detail}");
        Assert.Equal(baseline.Stdout, folded.Stdout);
        Assert.NotEqual(File.ReadAllText(baseline.GeneratedCs), File.ReadAllText(folded.GeneratedCs));
    }

    /// <summary>One theory row per call that raises or answers an argument error: COBOL-85 terminates the run unit, a later edition answers the
    /// default result, and the unfolded call must still do exactly that.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void TheCallsThatRaise_KeepTheirRunTimeBehaviour(int edition)
    {
        var failures = new List<string>();
        int n = 0;
        foreach (var s in Corpus.Value.Where(s => s.Raises && s.IsIn(edition)))
        {
            string source = Program([s], edition);
            var folded = CompileAndRunAs(source, edition, $"r{n}f", fold: true);
            var baseline = CompileAndRunAs(source, edition, $"r{n}b", fold: false);
            n++;
            if (!folded.Compiled || !baseline.Compiled) { failures.Add($"{s.Call}: does not compile at {edition}: {folded.Detail}"); continue; }
            if (folded.Stdout != baseline.Stdout || folded.Exit != baseline.Exit || FirstLine(folded.Stderr) != FirstLine(baseline.Stderr))
                failures.Add($"{s.Call} at {edition}: folded exit {folded.Exit} '{folded.Stdout}' '{FirstLine(folded.Stderr)}' / baseline exit {baseline.Exit} '{baseline.Stdout}' '{FirstLine(baseline.Stderr)}'");
        }
        Assert.True(n > 0 && failures.Count == 0, string.Join("\n", failures));
    }

    /// <summary>The calls this change exists for leave no runtime body behind: the generated C# of each carries no call of a function family
    /// (<c>…Functions</c>) or of <c>FunctionValueField</c>, while the baseline's does (the test would otherwise pass over a fold that never ran).</summary>
    [Theory]
    [InlineData(2023, "FUNCTION ABS(-5)")]
    [InlineData(2023, "FUNCTION MOD(17, 5)")]
    [InlineData(2023, "FUNCTION UPPER-CASE(\"abc\")")]
    [InlineData(2023, "FUNCTION REVERSE(FUNCTION LOWER-CASE(\"ABC\"))")]
    [InlineData(2023, "FUNCTION MAX(3, 7, 5)")]
    [InlineData(2023, "FUNCTION SUM(1, 2, 3.5)")]
    [InlineData(2023, "FUNCTION MEAN(1, 2, 4)")]
    [InlineData(2023, "FUNCTION FACTORIAL(5)")]
    [InlineData(2023, "FUNCTION INTEGER-OF-DATE(20240229)")]
    [InlineData(2023, "FUNCTION NUMVAL(\"12.5\")")]
    [InlineData(2023, "FUNCTION CONCAT(\"ab\", \"cd\")")]
    [InlineData(2023, "FUNCTION TRIM(FUNCTION LOWER-CASE(\"  ab  \"))")]
    [InlineData(2023, "FUNCTION SUBSTITUTE(\"abcabc\", \"b\", \"XX\")")]
    [InlineData(2023, "FUNCTION ORD(\"A\")")]
    [InlineData(2023, "FUNCTION DATE-TO-YYYYMMDD(240229, 50, 2024)")]
    [InlineData(2023, "FUNCTION SQRT(2)")]
    [InlineData(2023, "FUNCTION PI")]
    [InlineData(2023, "FUNCTION E")]
    [InlineData(2023, "FUNCTION SQRT(2.0E0)")]
    [InlineData(2023, "FUNCTION MAX(FUNCTION PI, FUNCTION E)")]
    [InlineData(2023, "FUNCTION REM(FUNCTION PI, FUNCTION E)")]
    [InlineData(2023, "FUNCTION ABS(FUNCTION SQRT(2))")]
    [InlineData(2023, "FUNCTION SUM(FUNCTION PI, FUNCTION E)")]
    [InlineData(2023, "FUNCTION MEDIAN(FUNCTION PI, FUNCTION E, FUNCTION SQRT(2))")]
    [InlineData(2023, "FUNCTION VARIANCE(1, 2, 4)")]
    [InlineData(2023, "FUNCTION STANDARD-DEVIATION(1, 2, 4)")]
    [InlineData(2023, "FUNCTION ORD-MAX(FUNCTION PI, FUNCTION E)")]
    [InlineData(2023, "FUNCTION SQRT(1.0E-646)")]
    [InlineData(2023, "FUNCTION INTEGER-PART(-2.5E0)")]
    [InlineData(2023, "FUNCTION REM(7.5E0, 2.0E0)")]
    [InlineData(2002, "FUNCTION SIGN(-3)")]
    [InlineData(2002, "FUNCTION LENGTH(FUNCTION UPPER-CASE(\"abcd\"))")]
    public void AConstantCall_LeavesNoRuntimeBodyInTheGeneratedSource(int edition, string call)
    {
        string source = Program([new Sample("-", 85, 0, "V", call)], edition);
        var folded = CompileAndRunAs(source, edition, "folded", fold: true);
        var baseline = CompileAndRunAs(source, edition, "baseline", fold: false);
        Assert.True(folded.Ok && baseline.Ok, $"{call}: {folded.Detail} / {baseline.Detail}");
        Assert.Equal(baseline.Stdout, folded.Stdout);
        string[] bodies = ["Functions.", "FunctionValueField."];
        string foldedCs = File.ReadAllText(folded.GeneratedCs), baselineCs = File.ReadAllText(baseline.GeneratedCs);
        Assert.Contains(bodies, b => baselineCs.Contains(b, StringComparison.Ordinal));
        Assert.DoesNotContain(bodies, b => foldedCs.Contains(b, StringComparison.Ordinal));
    }

    /// <summary>The calls that must not fold, the ones whose value is the run's: they keep their runtime body (the clock, the random sequence, the
    /// last exception) or raise (an argument error), at any value of the constants.</summary>
    [Theory]
    [InlineData(2023, "FUNCTION RANDOM(5)", "NumericFunctions.Random")]
    [InlineData(2023, "FUNCTION LENGTH(FUNCTION CURRENT-DATE)", "DateTimeFunctions.CurrentDate")]
    [InlineData(2023, "FUNCTION EXCEPTION-STATUS", "EcFunctions.Status")]
    [InlineData(2023, "FUNCTION YEAR-TO-YYYY(24)", "DateTimeFunctions.YearToYyyy")]
    [InlineData(2023, "FUNCTION SQRT(-1)", "NumericFunctions.Sqrt")]
    [InlineData(2023, "FUNCTION SIN(1.5)", "TrigonometricFunctions.Sin")]
    [InlineData(2023, "FUNCTION SIN(FUNCTION PI)", "TrigonometricFunctions.Sin")]
    [InlineData(2023, "FUNCTION LOG(2)", "NumericFunctions.Log")]
    [InlineData(2023, "FUNCTION EXP(1.5E0)", "NumericFunctions.Exp")]
    [InlineData(2023, "FUNCTION MOD(5, 0)", "NumericFunctions.Mod")]
    [InlineData(2023, "FUNCTION FACTORIAL(-1)", "NumericFunctions.Factorial")]
    [InlineData(2023, "FUNCTION CHAR(0)", "TextFunctions.Char")]
    [InlineData(2023, "FUNCTION INTEGER-OF-DATE(20230229)", "DateTimeFunctions.IntegerOfDate")]
    public void AValueTheRunFixes_IsNotFolded(int edition, string call, string body)
    {
        string source = Program([new Sample("-", 85, 0, "V", call)], edition);
        var folded = CompileAndRunAs(source, edition, "folded", fold: true);
        Assert.True(folded.Compiled, $"{call}: {folded.Detail}");
        Assert.Contains(body, File.ReadAllText(folded.GeneratedCs), StringComparison.Ordinal);
    }

    /// <summary>A folded call stands where the run-time call stood in every consumer: an IF condition, a reference modification, a MOVE to an alphanumeric, a national and a
    /// numeric item that truncates, a ROUNDED COMPUTE, and a binary64 body folded to a literal ).</summary>
    [Fact]
    public void AFoldedCall_StandsInEveryConsumerOfTheCall()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. FOLDCTX.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 N1 PIC S9(3)V9(2).
                   01 N2 PIC 9(2).
                   01 X1 PIC X(5).
                   01 U1 PIC N(5).
                   01 X2 PIC X(10) VALUE "abcdefghij".
                   PROCEDURE DIVISION.
                       MOVE FUNCTION UPPER-CASE("abcdefg") TO X1
                       DISPLAY "[" X1 "]"
                       MOVE FUNCTION REVERSE("ab") TO X1
                       DISPLAY "[" X1 "]"
                       MOVE FUNCTION NATIONAL-OF("abc") TO U1
                       DISPLAY FUNCTION LENGTH(U1) " " FUNCTION DISPLAY-OF(U1)
                       MOVE FUNCTION FACTORIAL(10) TO N2
                       DISPLAY N2
                       MOVE FUNCTION NUMVAL("-123.456") TO N1
                       DISPLAY N1
                       COMPUTE N1 ROUNDED = FUNCTION NUMVAL("1.235") * 2
                       DISPLAY N1
                       COMPUTE N1 = FUNCTION SQRT(2) * 100
                       DISPLAY N1
                       COMPUTE N1 = FUNCTION PI + FUNCTION E
                       DISPLAY N1
                       IF FUNCTION MOD(17, 5) = 2 DISPLAY "C1 T" ELSE DISPLAY "C1 F" END-IF
                       IF FUNCTION UPPER-CASE("ab") = "AB  " DISPLAY "C2 T" ELSE DISPLAY "C2 F" END-IF
                       IF FUNCTION SUM(1, 2.5) > 3.4 DISPLAY "C3 T" ELSE DISPLAY "C3 F" END-IF
                       IF FUNCTION SQRT(16) = 4 DISPLAY "C4 T" ELSE DISPLAY "C4 F" END-IF
                       IF FUNCTION INTEGER-OF-DATE(20240229) = 738945 DISPLAY "C5 T" ELSE DISPLAY "C5 F" END-IF
                       DISPLAY X2(FUNCTION MOD(7, 4):FUNCTION ABS(-2))
                       DISPLAY FUNCTION LENGTH(FUNCTION TRIM(FUNCTION LOWER-CASE("  ab  ")))
                       DISPLAY FUNCTION MEAN(1, 2, 4)
                       DISPLAY FUNCTION MAX(1.50, 22)
                       DISPLAY FUNCTION MEDIAN(1, 2, 3, 4)
                       DISPLAY FUNCTION SQRT(2) " " FUNCTION PI " " FUNCTION E
                       STOP RUN.
                   """;
        foreach (int edition in new[] { 2014, 2023 })
        {
            var folded = CompileAndRunAs(source, edition, "folded", fold: true);
            var baseline = CompileAndRunAs(source, edition, "baseline", fold: false);
            Assert.True(folded.Ok && baseline.Ok, $"edition {edition}: {folded.Detail} / {baseline.Detail}");
            Assert.Equal(baseline.Stdout, folded.Stdout);
            Assert.NotEqual(File.ReadAllText(baseline.GeneratedCs), File.ReadAllText(folded.GeneratedCs));
        }
    }

    // ── The harness ────────────────────────────────────────────────────────────────────────────────────────────

    private static string FirstLine(string text) => text.Split('\n')[0].Trim();

    private static string Program(IReadOnlyList<Sample> samples, int edition, string? arithmetic = null)
    {
        var sb = new StringBuilder();
        sb.Append("IDENTIFICATION DIVISION.\nPROGRAM-ID. FOLDCORPUS.\n");
        if (arithmetic is not null) sb.Append($"OPTIONS.\nARITHMETIC IS {arithmetic}.\n");
        sb.Append("DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 N1 PIC S9(9)V9(9).\nPROCEDURE DIVISION.\nMAIN.\n");
        int i = 0;
        foreach (var s in samples)
        {
            i++;
            // A numeric function is not an operand of DISPLAY or MOVE at COBOL-85 (it is a COBOL-2002 construct): there it is an arithmetic operand only.
            bool arithmeticOnly = edition == 85 && s.Numeric;
            if (!arithmeticOnly) sb.Append($"DISPLAY \"{i} \" {s.Call}\n");
            if (!s.Numeric) continue;
            if (edition != 85) sb.Append($"MOVE {s.Call} TO N1\nDISPLAY \"{i}m \" N1\n");
            sb.Append($"COMPUTE N1 = {s.Call} + 1\nDISPLAY \"{i}c \" N1\n");
        }
        sb.Append("STOP RUN.\n");
        return sb.ToString();
    }

    /// <summary>A call is evaluated once however many calls stand around it, where its value has a literal (UPPER-CASE, a string) and where it has none (ABS of a fraction, a number of the
    /// exact carrier): a nest of four times the depth is four times the nodes evaluated.</summary>
    [Theory]
    [InlineData("ABS(", "1.5", ")")]
    [InlineData("SUM(", "1.5 2", " 1)")]
    [InlineData("UPPER-CASE(", "\"ab\"", ")")]
    public void ANestOfCalls_IsEvaluatedOncePerCall(string open, string innermost, string close)
    {
        long shallow = Evaluated(50), deep = Evaluated(200);
        Assert.InRange(shallow, 50, long.MaxValue);
        Assert.InRange(deep, 4 * shallow - 3 * 50, 4 * shallow + 200);

        long Evaluated(int depth)
        {
            string nest = string.Concat(Enumerable.Repeat("FUNCTION " + open + "\n", depth)) + innermost + string.Concat(Enumerable.Repeat(close + "\n", depth));
            string src = Path.Combine(TempDir, $"nest{depth}.cob");
            File.WriteAllText(src, "IDENTIFICATION DIVISION.\nPROGRAM-ID. NEST1.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 N PIC 9(6)V9.\nPROCEDURE DIVISION.\nP1.\nCOMPUTE N = FUNCTION MAX(1 " + (innermost[0] == '"' ? $"FUNCTION LENGTH({nest})" : nest) + ").\nSTOP RUN.\n");
            var evaluated = ConstantFold.CountEvaluated();
            var result = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(2023), Path.ChangeExtension(src, ".dll"), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
            return evaluated.Value;
        }
    }

    private sealed record Outcome(bool Compiled, bool Ok, string Stdout, string Stderr, int Exit, string Detail, string GeneratedCs);

    private Outcome CompileAndRunAs(string source, int edition, string name, bool fold)
    {
        string dir = Path.Combine(TempDir, name);
        Directory.CreateDirectory(dir);
        string src = Path.Combine(dir, "prog.cob"), dll = Path.Combine(dir, "prog.dll");
        File.WriteAllText(src, source);
        CompilerDriver.Result result;
        using (fold ? null : ConstantFold.Disabled())
            result = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), dll, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        if (!result.Success) return new Outcome(false, false, "", "", -1, $"{result.Status}: {string.Join("\n", result.Diagnostics.Errors())}", "");
        var psi = new System.Diagnostics.ProcessStartInfo("dotnet", $"\"{dll}\"") { WorkingDirectory = dir };
        var obs = ProcessObserver.ObserveOrThrow(psi, runDirectory: dir);
        return new Outcome(true, obs.ExitCode == 0, obs.Stdout.Replace("\r\n", "\n"), obs.Stderr, obs.ExitCode, obs.Stderr.Trim(), result.GeneratedSourcePath ?? "");
    }
}
