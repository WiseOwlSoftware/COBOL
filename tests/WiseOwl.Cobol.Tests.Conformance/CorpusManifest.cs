// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>One row of <c>tests/nist/corpus.tsv</c>.</summary>
/// <param name="Name">The NIST program name (e.g. <c>NC101A</c>).</param>
/// <param name="Suite">The suite prefix (<c>NC</c>/<c>ST</c>/<c>IX</c>/…).</param>
/// <param name="Status"><c>green</c> | <c>divergent</c> | <c>pending</c>.</param>
/// <param name="ChainPreds">Producer predecessors to run first (in order); empty for a standalone program.</param>
/// <param name="HasGolden">True iff a <c>tests/nist/valid/&lt;name&gt;.txt</c> golden exists.</param>
/// <param name="Note">A free-text note; for a <c>divergent</c> row this carries the ISO § citation.</param>
public sealed record CorpusRow(string Name, string Suite, string Status, string[] ChainPreds, bool HasGolden, string Note)
{
    /// <summary>The TERMINATES marker's grammar, written down ONCE for C#. <c>scripts/guard-population.sh</c>'s
    /// <c>GUARD_TERMINATES_MARKER</c> is the same grammar for the shell guards, and
    /// <c>CorpusManifestTests.TerminatesMarker_IsOneGrammarForBothReaders</c> holds the two equal.</summary>
    public const string TerminatesMarkerPattern = @"^TERMINATES (EC-[A-Z0-9-]+)";

    private static readonly System.Text.RegularExpressions.Regex TerminatesMarker =
        new(TerminatesMarkerPattern, System.Text.RegularExpressions.RegexOptions.CultureInvariant);

    /// <summary>The exception-name a <c>divergent</c> row declares its program TERMINATES on: a note beginning
    /// <c>TERMINATES EC-…</c> (the marker, like <c>CCVS-DEFECT</c>, is a token of the note, and the row's ISO §
    /// citation is still enforced). The program depends on an implementor-defined continuation after a fatal I-O
    /// status (§2023:9.1.13.1: "The implementor may either continue or terminate the execution of the run unit"; Annex A.1
    /// item 103 is Wise Owl COBOL's documented choice), so its golden records a run that continued and the run
    /// unit now ends abnormally instead. <c>null</c> for every other row.</summary>
    public string? ExpectedTermination =>
        Status == "divergent" && TerminatesMarker.Match(Note) is { Success: true } m ? m.Groups[1].Value : null;

    /// <summary>The BEHAVIOR marker's grammar: a note beginning <c>BEHAVIOR &lt;id&gt;[,&lt;id&gt;…]:</c>, each id a
    /// <see cref="DialectBehaviors.Row.Id"/>.</summary>
    public const string BehaviorMarkerPattern = @"^BEHAVIOR ([a-z0-9-]+(?:,[a-z0-9-]+)*):";

    private static readonly System.Text.RegularExpressions.Regex BehaviorMarker =
        new(BehaviorMarkerPattern, System.Text.RegularExpressions.RegexOptions.CultureInvariant);

    /// <summary>The <see cref="DialectBehaviors"/> ids whose per-edition behaviour changes this program's output after
    /// COBOL-85: the row's golden is then per edition (<see cref="CorpusManifest.GoldenPath"/>). Empty
    /// for every other row.</summary>
    public IReadOnlyList<string> Behaviors =>
        BehaviorMarker.Match(Note) is { Success: true } m ? m.Groups[1].Value.Split(',') : [];
}

/// <summary>
/// Loads <c>tests/nist/corpus.tsv</c> — the source of the green NIST set + producer/consumer chains for the tests and
/// of the CLI guard's population (<c>scripts/guard-population.sh</c>). A green program is a manifest
/// ROW, not a code edit.
/// </summary>
public static class CorpusManifest
{
    /// <summary>The NIST tree every NIST compile reads from (the manifest and the programs): the one spelling of the
    /// path.</summary>
    internal static string Root { get; } = TestRepo.Nist();

    private static string ManifestPath => Path.Combine(Root, "corpus.tsv");

    /// <summary>Every manifest row (comment/blank lines skipped).</summary>
    public static IReadOnlyList<CorpusRow> Rows { get; } = Load();

    private static IReadOnlyList<CorpusRow> Load()
    {
        var rows = new List<CorpusRow>();
        foreach (string raw in File.ReadLines(ManifestPath))
        {
            if (string.IsNullOrWhiteSpace(raw) || raw[0] == '#') continue;
            string[] f = raw.Split('\t');
            string[] preds = f[3] == "-" ? [] : f[3].Split(' ', StringSplitOptions.RemoveEmptyEntries);
            rows.Add(new CorpusRow(f[0], f[1], f[2], preds, f[4] == "valid", f.Length > 5 ? f[5] : ""));
        }
        return rows;
    }

    /// <summary>The green ∪ divergent set — the programs <c>NistDifferentialTests</c> asserts. A <c>divergent</c>
    /// program matches its golden like a green one; the flag records that the golden departs from the output first
    /// recorded for it (a re-baseline to the conforming run, a CCVS defect, or a declared termination), and the
    /// note cites the ISO § that makes the golden right.</summary>
    public static IEnumerable<CorpusRow> Green() => Rows.Where(r => r.Status is "green" or "divergent");

    /// <summary>name → chain predecessors (in run order), from the manifest's <c>chain-preds</c> column.</summary>
    public static IReadOnlyDictionary<string, string[]> Chains { get; } =
        Rows.Where(r => r.ChainPreds.Length > 0)
            .ToDictionary(r => r.Name, r => r.ChainPreds, StringComparer.OrdinalIgnoreCase);

    /// <summary>xunit <c>[MemberData]</c> source: the green∪divergent names (the NistDifferentialTests theory rows).</summary>
    public static IEnumerable<object[]> GreenData() => Green().Select(r => new object[] { r.Name });

    /// <summary>The per-edition override for the INV-1-STRONG behavioral leg (the roadmap's fatal-challenge fix,
    /// attached to the P2.7 flip; promoted to a G7 exit criterion at Phase 8): <c>WISEOWL_COBOL_NIST_STD</c>
    /// (85|2002|2014|2023, default 85) + <c>WISEOWL_COBOL_NIST_PERMISSIVE=1</c> re-target the WHOLE golden run — e.g.
    /// <c>WISEOWL_COBOL_NIST_STD=2023 WISEOWL_COBOL_NIST_PERMISSIVE=1</c> compiles AND RUNS all 318 goldens at the
    /// shipping default edition in migration mode, asserting byte-identical output against each program's golden
    /// at that edition (<see cref="GoldenPath"/>: <c>valid/</c>, or a declared behaviour change's per-edition one).</summary>
    internal static int GoldenRunEdition { get; } =
        int.TryParse(Environment.GetEnvironmentVariable("WISEOWL_COBOL_NIST_STD"), out int v) ? v : 85;

    /// <summary>THE ONE READING OF A TERMINATES ROW'S ABNORMAL-END REPORT: the run unit must end naming the
    /// declared exception-name from COBOL-2002 on, and at COBOL-85 (<see cref="GoldenRunEdition"/>), which has no exception
    /// conditions, on the fatal I-O status alone (§1985:VII.1.3.5 p3: "the implementor determines what action is taken") with
    /// no <c>EC-</c> name in the report. The 85 status must be of the declared condition's class
    /// (<see cref="Cobol85StatusClass"/>), so NC401M (a 3x) and ST146A (a 4x) still pin WHICH fatal status ended the run.</summary>
    internal static void AssertAbnormalEndNames(string ec, string detail) => AssertAbnormalEndNames(ec, detail, GoldenRunEdition);

    /// <summary><see cref="AssertAbnormalEndNames(string, string)"/> at an explicit edition, so both arms are witnessed
    /// whatever <c>WISEOWL_COBOL_NIST_STD</c> selects.</summary>
    internal static void AssertAbnormalEndNames(string ec, string detail, int edition)
    {
        if (edition == 85)
        {
            Xunit.Assert.Matches(Cobol85StatusPattern(ec), detail);
            Xunit.Assert.DoesNotContain("EC-", detail);
        }
        else Xunit.Assert.Contains(ec, detail);
    }

    /// <summary>The COBOL-85 abnormal-end report's I-O status phrase for a declared condition: <c>I-O status</c>, then a
    /// two-character status of <see cref="Cobol85StatusClass"/>'s class (the text <c>CobolFile.TerminateOnUncoveredFatalStatus</c>
    /// prints). <c>scripts/guard-verdict.sh</c>'s termination arm matches the same phrase.</summary>
    internal static string Cobol85StatusPattern(string ec) => $@"I-O status {Cobol85StatusClass(ec)}[0-9](?![0-9])";

    /// <summary>The I-O status classes COBOL-85 calls critical, the only ones on which the run unit can end: "any that begin
    /// with the digit 3 or 4, and any that begin with the digit 9 that the implementor defines as critical" (§1985:VII.1.3.5 p3,
    /// §1985:VIII.1.3.4 p3, §1985:IX.1.3.4 p3).</summary>
    internal const string Cobol85CriticalStatusClasses = "349";

    /// <summary>⛔ THE ONE RULE FROM A TERMINATES ROW'S DECLARED CONDITION TO THE COBOL-85 I-O STATUS CLASS THAT PINS IT.
    /// The row declares an exception-name, the run's ending from COBOL-2002 on; COBOL-85 has none, and its report names the
    /// status alone. The condition's class is the first status digit that §2023:9.1.13.1 corresponds to it ("The exception
    /// condition depends on the first character of the I-O status value"; <see cref="ExceptionCatalog.IoEcOfStatus"/>, the
    /// runtime's one copy of that table), taken among 1985's critical classes (<see cref="Cobol85CriticalStatusClasses"/>),
    /// whose meanings are the same conditions: '3' is "Permanent Error Condition With Unsuccessful Completion"
    /// (§1985:VII.1.3.5 GRL2.3), '4' "Logic Error Condition With Unsuccessful Completion" (GRL2.4). So
    /// EC-I-O-PERMANENT-ERROR is the 3x class and EC-I-O-LOGIC-ERROR the 4x class. A condition with no such class cannot be
    /// a COBOL-85 ending and fails loudly. <c>scripts/guard-population.sh</c>'s <c>GUARD_TERMINATES_CLASS_85</c> is this
    /// rule tabulated for the shell guard (<see cref="Cobol85StatusClassTable"/>; <c>CorpusManifestTests</c> holds them equal).</summary>
    internal static char Cobol85StatusClass(string ec)
    {
        foreach (char d in Cobol85CriticalStatusClasses)
        {
            if (ExceptionCatalog.IoEcOfStatus($"{d}0") == ec) return d;
        }
        throw new InvalidOperationException(
            $"{ec} corresponds to no critical COBOL-85 I-O status class ({Cobol85CriticalStatusClasses}; §1985:VII.1.3.5 p3), so a COBOL-85 run cannot end on it (kb/Work PB6787)");
    }

    /// <summary><see cref="Cobol85StatusClass"/> over every condition it is defined on, in the shell guard's
    /// <c>NAME=DIGIT</c> form: the exact value of <c>GUARD_TERMINATES_CLASS_85</c> in <c>scripts/guard-population.sh</c>.</summary>
    internal static string Cobol85StatusClassTable()
    {
        var pairs = new List<string>();
        foreach (char d in Cobol85CriticalStatusClasses)
        {
            pairs.Add($"{ExceptionCatalog.IoEcOfStatus($"{d}0")}={d}");
        }
        return string.Join(' ', pairs);
    }

    /// <summary>The directory of the per-edition report goldens: <c>tests/nist/valid-editions/&lt;E&gt;/&lt;name&gt;.txt</c>
    /// is the report of a program whose output a <see cref="DialectBehaviors"/> row changes at edition E.</summary>
    internal static string EditionGoldenRoot { get; } = Path.Combine(Root, "valid-editions");

    /// <summary>⛔ THE ONE SELECTION OF A NIST REPORT GOLDEN. A COBOL-85 program's report is the same
    /// at every edition unless a gated behaviour change reaches it; such a row declares the change
    /// (<see cref="CorpusRow.Behaviors"/>), and at <paramref name="edition"/> its golden is the one of the greatest
    /// declared <see cref="DialectBehaviors.Row.ChangedIn"/> not above it, else <c>valid/</c>. So the INV-1-strong
    /// run at 2023 asserts the 2023 behaviour byte for byte instead of turning red on it, and the 85 run the 1985
    /// one. <c>CorpusManifestTests.EditionGoldens_AreExactlyTheDeclaredBehaviorEditions</c> holds the files on disk
    /// equal to the declarations.</summary>
    internal static string GoldenPath(string testName, int edition)
    {
        CorpusRow row = Rows.First(r => string.Equals(r.Name, testName, StringComparison.OrdinalIgnoreCase));
        int? from = BehaviorEditions(row).Where(e => e <= edition).Select(e => (int?)e).Max();
        return from is { } e
            ? Path.Combine(EditionGoldenRoot, e.ToString(System.Globalization.CultureInfo.InvariantCulture), testName + ".txt")
            : Path.Combine(Root, "valid", testName + ".txt");
    }

    /// <summary>The editions at which <paramref name="row"/>'s declared behaviours change, read from the one
    /// <see cref="DialectBehaviors"/> table (an unknown id throws: the drift test names it).</summary>
    internal static IEnumerable<int> BehaviorEditions(CorpusRow row)
    {
        var editions = new List<int>();
        foreach (string id in row.Behaviors)
        {
            int? changedIn = null;
            foreach (DialectBehaviors.Row b in DialectBehaviors.All)
                if (b.Id == id) changedIn = b.ChangedIn;
            editions.Add(changedIn ?? throw new InvalidOperationException(
                $"tests/nist/corpus.tsv {row.Name}: BEHAVIOR `{id}` is not a DialectBehaviors Id"));
        }
        return editions.Distinct();
    }

    /// <summary>The nonstandard uses of each program that has one, by edition and program (<c>tests/nist/nonstandard-uses.tsv</c>).</summary>
    private static readonly Lazy<Dictionary<(int Edition, string Program), string[]>> s_nonstandardUses = new(() =>
        File.ReadLines(TestRepo.Nist("nonstandard-uses.tsv")).Where(l => l.Length > 0 && l[0] != '#').Select(l => l.Split('\t'))
            .ToDictionary(f => (int.Parse(f[0], System.Globalization.CultureInfo.InvariantCulture), f[1]), f => f[2].Split(',')));

    /// <summary>What <c>--strict</c> would refuse of <paramref name="testName"/> at <paramref name="edition"/>, by the names the compiler's registers give it, in
    /// ordinal order; empty for a program of the standard alone.</summary>
    internal static IReadOnlyList<string> NonstandardUsesOf(string testName, int edition) => s_nonstandardUses.Value.GetValueOrDefault((edition, testName), []);

    /// <summary>The golden run's severity axis (<c>WISEOWL_COBOL_NIST_PERMISSIVE=1</c>; see <see cref="GoldenRunEdition"/>).</summary>
    internal static bool GoldenRunPermissive { get; } =
        Environment.GetEnvironmentVariable("WISEOWL_COBOL_NIST_PERMISSIVE") == "1";

    /// <summary>The compile options of the golden run (<c>NistDifferentialTests</c>, chain predecessors included) —
    /// <see cref="GoldenRunEdition"/> on <see cref="GoldenRunPermissive"/>'s axis.</summary>
    internal static CompilerDriver.Options CompileOptions(string testName, string dll) =>
        CompileOptions(testName, dll, GoldenRunEdition, GoldenRunPermissive, checkOnly: false);

    /// <summary>THE compile options of a NIST CCVS program — the X-card preprocessing its name switches on, its
    /// edition and severity axis, and whether the Roslyn backend runs — written once, so the golden run, the
    /// per-edition harness (<see cref="EditionHarness.CompileNist"/>) and the architecture review's oracle
    /// (<see cref="ArchOracle"/>) compile a NIST program identically.</summary>
    internal static CompilerDriver.Options CompileOptions(
        string testName, string dll, int edition, bool permissive, bool checkOnly) =>
        new(Path.Combine(Root, "programs", testName + ".cob"), EditionInfo.Of(edition, permissive), dll, NistTestName: testName, CheckOnly: checkOnly);
}
