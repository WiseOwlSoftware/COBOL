// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A LOUD ABORT WITH CHECKING OFF RAISES NO CONDITION, SO IT NAMES NONE TO A STATEMENT GUARD (kb/Work PB6298).
///
/// <para><b>The rule.</b> §2023:14.6.13.1.1: "If no exception is detected during the execution of a statement or if checking for
/// an exception that occurs is not enabled, no exception condition is raised", and §2023:14.9.18.4 GR1b raises a condition in the
/// activating element only "if checking for that exception condition is enabled in the activating runtime element". Where the
/// standard names no outcome for the unchecked violation (a reference modification outside its item, a dereference of NULL or of
/// an invalid address, an ALL subscript over no occurrence) the run unit is terminated (the implementor-defined result, NOTE 3
/// of §2023:14.6.13.1.1). The termination cannot be a <see cref="CobolFatalException"/>: the emitted guard of an ENCLOSING or
/// ACTIVATING statement that enables the name catches it by name, sets the last exception status and runs the USE declarative
/// for a condition that was never raised anywhere.</para>
///
/// <para><b>What this pins.</b> Each of the four sites ends an unchecked violation with <see cref="CobolImplementorFatalException"/>
/// and leaves the last exception status alone; with checking on, the same site records the condition and throws the named
/// <see cref="CobolFatalException"/>. And no runtime source throws a condition-naming exception except through
/// <c>ExceptionEngine.FatalIfEnabled</c> or a site whose own gate is listed, with its reason, in <see cref="AllowedRaiseSites"/>.</para>
/// </summary>
public sealed class UncheckedAbortNamesNoConditionTests : WiseOwlCobolTestBase
{
    private const string RefMod = "EC-BOUND-REF-MOD";
    private const string DataPtrNull = "EC-DATA-PTR-NULL";
    private const string BoundPtr = "EC-BOUND-PTR";
    private const string ArgumentFunction = "EC-ARGUMENT-FUNCTION";

    /// <summary>Run <paramref name="violation"/> on a fresh run unit with the flag for <paramref name="ec"/> off, then on.</summary>
    private static void AssertTheTwoArms(string ec, Action<ExceptionEngine> enable, Action<ExceptionEngine> violation)
    {
        var off = new ExceptionEngine(new ModuleStack());
        var stop = Assert.Throws<CobolImplementorFatalException>(() => violation(off));
        Assert.Contains(ec, stop.Message);
        Assert.Contains("no exception condition is raised", stop.Message);
        Assert.Null(off.LastName);   // nothing recorded: the condition does not exist

        var on = new ExceptionEngine(new ModuleStack());
        enable(on);
        var raised = Assert.Throws<CobolFatalException>(() => violation(on));
        Assert.Equal(ec, raised.EcName);
        Assert.Equal(ec, on.LastName);
        Assert.True(on.LastFatal);
    }

    [Fact]
    public void RefModViolation_UncheckedNamesNoCondition_CheckedRaisesIt() =>
        AssertTheTwoArms(RefMod, e => e.BoundRefModChecking = true, e => e.RefModViolation("reference modification (0:1) out of range"));

    [Fact]
    public void DataPtrNullViolation_UncheckedNamesNoCondition_CheckedRaisesIt() =>
        AssertTheTwoArms(DataPtrNull, e => e.DataPtrNullChecking = true, e => throw e.DataPtrNullViolation("NULL dereference"));

    [Fact]
    public void BoundPtrViolation_UncheckedNamesNoCondition_CheckedRaisesIt() =>
        AssertTheTwoArms(BoundPtr, e => e.BoundPtrChecking = true, e => throw e.BoundPtrViolation("invalid address"));

    [Fact]
    public void ArgumentFunctionViolation_UncheckedNamesNoCondition_CheckedRaisesIt() =>
        AssertTheTwoArms(ArgumentFunction, e => e.ArgumentFunctionChecking = true,
            e => throw e.ArgumentFunctionViolation("empty argument list"));

    /// <summary>The three callers of the shared path outside the engine, through the ambient run unit: the reference-modification
    /// evaluator (<c>CobolString.RefMod</c>), the table(ALL) enumeration (<c>CobolTable.RequireOccurrences</c>) and the variadic
    /// intrinsic bodies (<c>CobolIntrinsics.RequireArguments</c>). Unchecked, none names a condition; the status stays unset.</summary>
    [Fact]
    public void TheCallersOfTheSharedPath_AreUncheckedByDefault_AndSetNothing()
    {
        Assert.Contains(RefMod, Assert.Throws<CobolImplementorFatalException>(() => CobolString.RefMod("AB", 1, 5)).Message);
        Assert.Contains(ArgumentFunction, Assert.Throws<CobolImplementorFatalException>(() => CobolTable.RequireOccurrences(0)).Message);
        Assert.Contains(ArgumentFunction, Assert.Throws<CobolImplementorFatalException>(() => CobolIntrinsics.RequireArguments(0, "SUM")).Message);
        Assert.Null(ExceptionState.LastName);

        ExceptionState.ArgumentFunctionChecking = true;
        try
        {
            Assert.Equal(ArgumentFunction, Assert.Throws<CobolFatalException>(() => CobolTable.RequireOccurrences(0)).EcName);
            Assert.Equal(ArgumentFunction, Assert.Throws<CobolFatalException>(() => CobolIntrinsics.RequireArguments(0, "SUM")).EcName);
            Assert.Equal(ArgumentFunction, ExceptionState.LastName);
        }
        finally { ExceptionState.ArgumentFunctionChecking = false; }
    }

    /// <summary>Every runtime site that constructs a <see cref="CobolFatalException"/> directly, by file, with the number of sites and
    /// why each is not an unchecked abort. A new site makes this test red: it goes through <c>ExceptionEngine.FatalIfEnabled</c> (a
    /// checking-gated condition whose unchecked arm is the shared abort path, <c>UncheckedAbort</c>), or it is listed here with the
    /// rule that makes the condition exist without a checking gate. A site that raises a condition when its checking is off is
    /// the defect of kb/Work PB6298, wherever it is.</summary>
    private static readonly Dictionary<string, (int Count, string Why)> AllowedRaiseSites = new()
    {
        ["Exceptions/ExceptionState.cs"] = (1, "ExceptionEngine.FatalIfEnabled: the one raise, taken only when the checking flag is on"),
        ["Control/CobolObject.cs"] = (3, "EC-OO-UNIVERSAL x3, each behind OoUniversalChecking / the both-elements gate (§2023:14.9.23.4 GR7c)"),
        ["Control/ProgramRegistry.cs"] = (1, "EC-PROGRAM-NOT-FOUND of a program-address operand, behind the carrying statement's checkNotFound"),
        ["Control/ExternalStore.cs"] = (1, "re-throws a CobolCallException's own condition name at a method activation"),
        ["IO/CobolFile.cs"] = (1, "the I-O condition of a fatal file status nothing covers (§2023:9.1.13.1), Dispatched = true"),
    };

    /// <summary>The same census over the code GENERATOR (kb/Work PB6298 review R1-1): an emitted <c>throw new CobolFatalException(…)</c> is
    /// a raise site of the compiled program, and a RAISE of a fatal name with checking off once emitted one that named the condition.
    /// Each listed site is either pre-marked <c>Dispatched</c> (the selection already ran, so no guard selects it again) or behind its
    /// own gate.</summary>
    private static readonly Dictionary<string, (int Count, string Why)> AllowedEmittedRaiseSites = new()
    {
        ["EcEmitter.cs"] = (2, "FatalTermination and the fatal I-O status arm of __IoCheckEc (behind __en): both Dispatched = true, "
            + "after the selection of an enabled condition (§2023:14.6.13.1.3 GR5/GR7)"),
        ["Verbs/OoEmitter.cs"] = (1, "OoUnivThrow, behind the GR7c both-elements gate (§2023:14.9.23.4 GR7c)"),
    };

    /// <summary>The generator's two spellings of a construction: the text an unconverted emitter writes, <c>new CobolFatalException(…)</c>, and the emit-tree node a
    /// converted one builds, <c>b.New(RuntimeRefs.CobolFatalException.New, …)</c> (kb/Work PB6908 moved <c>__IoCheckEc</c> to nodes). A census of the text alone would
    /// lose every site as it converts.</summary>
    private static readonly Regex Construction = new(@"\bnew\s+(Exceptions\.)?CobolFatalException\s*\(|\bRuntimeRefs\.CobolFatalException\.New\b", RegexOptions.Compiled);

    /// <summary>A named raise in the EMITTED C#: the text form only (the printer spells every node construction that way).</summary>
    private static readonly Regex EmittedConstruction = new(@"\bnew\s+(global::)?([\w.]+\.)?CobolFatalException\s*\(", RegexOptions.Compiled);

    /// <summary>The runtime census also counts a TARGET-TYPED construction with a condition name, <c>new("EC-…", …)</c>: a member
    /// typed <see cref="CobolFatalException"/> built one that way and escaped the census until kb/Work PB6353's sweep
    /// (<c>RunUnit.InitializationFailure</c>). The generator is not given this arm: its <c>new("EC-…")</c> are bound declarations.</summary>
    private static readonly Regex RuntimeConstruction = new(@"\bnew\s+(Exceptions\.)?CobolFatalException\s*\(|\bnew\s*\(\s*""EC-",
        RegexOptions.Compiled);

    [Fact]
    public void NoRuntimeSiteThrowsANamedCondition_ExceptThroughFatalIfEnabledOrAListedGate() =>
        AssertConstructionCensus(["WiseOwl.Cobol.Runtime"], RuntimeConstruction, AllowedRaiseSites,
            "A runtime site constructs a named CobolFatalException outside ExceptionEngine.FatalIfEnabled (kb/Work PB6298):",
            "Raise through the engine's …Error / …Violation helper (its unchecked arm is the stop that names no condition), "
            + "or list the site with the rule that makes its condition exist without a checking gate.");

    [Fact]
    public void NoEmittedSiteThrowsANamedCondition_ExceptAfterSelectionOrBehindAListedGate() =>
        AssertConstructionCensus(["WiseOwl.Cobol.Compiler", "WiseOwl.Cobol.Lowering", "WiseOwl.Cobol.Backend.CSharp"], Construction, AllowedEmittedRaiseSites,
            "The code generator emits a named CobolFatalException at an unlisted site (kb/Work PB6298):",
            "A condition whose checking is not enabled is not raised (ISO §2023:14.6.13.1.1): emit the runtime's unchecked abort "
            + "(ExceptionState.RaiseNotEnabled or a …Violation helper), or list the site with the gate that makes the condition exist.");

    /// <summary>The census counts the I-O bridge's site; this checks its GATE on the program the generator emits (kb/Work PB6298, PB6908). The one named raise of
    /// <c>__IoCheckEc</c> is the <c>Dispatched</c> throw, after the selection (the USE tiers' <c>__EcDispatch</c>), behind <c>__en</c>, the statement's checking of the
    /// condition: a condition whose checking is not enabled is not raised (§2023:14.6.13.1.1), and a fatal one no procedure resumed terminates the run unit
    /// (§2023:14.6.13.1.3 GR5/GR7).</summary>
    [Fact]
    public void TheIoBridgesNamedRaise_IsBehindItsCheckingGate_AfterTheSelection()
    {
        const string src = """
            >>TURN EC-I-O CHECKING ON
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB6908IO.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT F1 ASSIGN TO "pb6908io-absent.dat"
                           ORGANIZATION IS SEQUENTIAL
                           FILE STATUS IS FS1.
                   DATA DIVISION.
                   FILE SECTION.
                   FD  F1.
                   01  F1-REC   PIC X(10).
                   WORKING-STORAGE SECTION.
                   01  FS1      PIC XX VALUE "00".
                   PROCEDURE DIVISION.
                   DECLARATIVES.
                   D1 SECTION.
                       USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR.
                   D1-P.
                       DISPLAY "D1".
                   END DECLARATIVES.
                   MAIN SECTION.
                   MAIN-P.
                       OPEN INPUT F1.
                       STOP RUN.

            """;
        string srcPath = Path.Combine(TempDir, "io.cob");
        File.WriteAllText(srcPath, src);
        var r = CompilerDriver.Compile(new CompilerDriver.Options(srcPath, EditionInfo.Of(2002), Path.Combine(TempDir, "io.dll"), SourceFormat: TestSourceFormat.Inline),
            new RoslynBackend());
        Assert.True(r.Success, string.Join("\n", r.Errors));
        string cs = File.ReadAllText(r.GeneratedCsPath!).Replace("\r\n", "\n");
        int head = cs.IndexOf(" int __IoCheckEc(", StringComparison.Ordinal);
        Assert.True(head >= 0, "the program has an EC-I-O name enabled and a file, so the generator emits the I-O bridge __IoCheckEc");
        int next = cs.IndexOf("\n    }\n", head, StringComparison.Ordinal);
        string[] body = cs[head..(next < 0 ? cs.Length : next)].Split('\n').Select(l => l.Trim()).Where(l => l.Length > 0).ToArray();
        int raise = Assert.Single(Enumerable.Range(0, body.Length), i => EmittedConstruction.IsMatch(body[i]));
        Assert.Contains("Dispatched = true", body[raise], StringComparison.Ordinal);
        int gate = Array.FindLastIndex(body, raise, l => l.StartsWith("if (", StringComparison.Ordinal));
        Assert.True(gate >= 0 && Regex.IsMatch(body[gate], @"^if \(+__en && "),   // the conjunction's first operand, however the printer parenthesizes it
            $"the named raise of __IoCheckEc is not behind __en (§2023:14.6.13.1.1):\n  {(gate >= 0 ? body[gate] : "(no if)")}\n  {body[raise]}");
        // the USE tiers' selection stores into __sel; the successful-completion branch's own call (int __w = __EcDispatch(…)) always
        // precedes both, so only the __sel store anchors the order (PB6908 review R2-1)
        int selection = Array.FindIndex(body, l => Regex.IsMatch(l, @"^__sel = (this\.)?__EcDispatch\("));
        Assert.True(selection >= 0 && selection < gate, "the named raise of __IoCheckEc comes after the USE selection (__sel = __EcDispatch), so no guard selects it again:\n"
            + string.Join("\n", body));
    }

    private static void AssertConstructionCensus(string[] projects, Regex construction, Dictionary<string, (int Count, string Why)> allowedSites,
        string headline, string remedy)
    {
        var found = new Dictionary<string, int>(StringComparer.Ordinal);
        foreach (string project in projects)
        foreach (string file in Directory.EnumerateFiles(TestRepo.Src(project), "*.cs", SearchOption.AllDirectories))
        {
            string full = Path.GetFullPath(file);
            if (full.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")
                || full.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}"))
                continue;
            int count = File.ReadAllLines(file)
                .Select(l => l.Trim())
                .Count(t => t.Length > 0 && !t.StartsWith("//", StringComparison.Ordinal) && !t.StartsWith("*", StringComparison.Ordinal)
                            && construction.IsMatch(t));
            if (count > 0)
                found[Path.GetRelativePath(TestRepo.Src(project), file).Replace('\\', '/')] = count;
        }

        var problems = new List<string>();
        foreach (var (path, count) in found)
        {
            if (!allowedSites.TryGetValue(path, out var allowed))
                problems.Add($"{path}: {count} site(s) construct a CobolFatalException and the file is not listed");
            else if (allowed.Count != count)
                problems.Add($"{path}: {count} site(s), the list allows {allowed.Count} ({allowed.Why})");
        }
        problems.AddRange(allowedSites.Keys.Where(k => !found.ContainsKey(k)).Select(k => $"{k}: listed but constructs none"));
        Assert.True(problems.Count == 0,
            headline + Environment.NewLine + string.Join(Environment.NewLine, problems.Select(p => "    " + p))
            + Environment.NewLine + remedy);
    }
}
