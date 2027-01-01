// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A DIAGNOSTIC AT <c>--std 85</c> CITES THE 1985 RULE (kb/Work PB4950: "a
/// diagnostic cite the rule of the edition the program was compiled under"). Asked of the RENDERED text of every
/// diagnostic, error or warning, of every refusal the wiseowl manifest runs at 85: a diagnostic that cites a rule of a
/// later edition (<c>§2002:</c>, <c>§2014:</c>, <c>§2023:</c> or the prose <c>ISO/IEC 1989:2002</c>) and no 1985 rule
/// fails here, unless
/// <list type="bullet">
/// <item>it is an EDITION GATE, the refusal of a construct the 1985 standard does not have, whose message says so by
/// naming the edition it targets ("... requires COBOL-2002 (targeting COBOL-85)", the one phrase of
/// <c>ConstructRegistry.Check</c>, the intrinsic and exception-name gates, the digit-capacity gate, and a rule of a
/// construct COBOL-2002 introduced that still fires at 85). A construct 1985 lacks has no 1985 rule, so the message cites
/// the edition where it begins (the PB4950 design's edition-gate arm), or</item>
/// <item>its descriptor records that the rule has no 1985 counterpart (<see cref="DiagnosticDescriptor.No1985Rule"/>,
/// the reason written in the catalog).</item>
/// </list>
/// <para>There is no allowance list: so a later-edition-only citation under ANY code, in any refusal, fails.</para>
/// <para>At every edition a diagnostic also CITES a rule, and one of the edition in force (<see cref="UncitedAt"/>): a message that names no
/// rule cites no later edition either, so the arms above let it through.</para>
/// A 1985 citation is <c>§1985:</c> (the 1985 standard) or <c>§1989:</c> (its 1989 intrinsic-function amendment).
/// </summary>
public static class EditionCitationNet
{
    /// <summary>A citation of a rule of a later edition than 1985, in the edition form or the prose form.</summary>
    private static readonly Regex LaterEditionCitation =
        new(@"§(2002|2014|2023):|ISO/IEC 1989:(2002|2014|2023)\b", RegexOptions.Compiled);

    /// <summary>A citation of the 1985 standard or its 1989 amendment.</summary>
    private static readonly Regex Cobol85Citation = new(@"§(1985|1989):", RegexOptions.Compiled);

    /// <summary>The edition gate's own words: the refusal names the edition it targets.</summary>
    private static readonly Regex EditionGate = new(@"\(targeting COBOL-85\)", RegexOptions.Compiled);

    /// <summary>The emitted code of a rendered diagnostic line.</summary>
    private static readonly Regex Code = new(@"\b(?:error|warning) (COBOL\d{4}):", RegexOptions.Compiled);

    /// <summary>The codes whose every descriptor records that its rule has no 1985 counterpart.</summary>
    public static IReadOnlySet<string> Exempt { get; } = DiagnosticCatalog.All
        .GroupBy(d => d.Code, StringComparer.Ordinal)
        .Where(g => g.All(d => d.No1985Rule is not null))
        .Select(g => g.Key)
        .ToHashSet(StringComparer.Ordinal);

    /// <summary>The 1985 clauses of each code whose every descriptor records the 1985 rule its message cites at 85
    /// (<see cref="DiagnosticDescriptor.Rule1985"/>, several joined by <c> / </c>): asked at the clause, so a family
    /// descriptor whose message names another rule of a clause it records is not mis-recorded.</summary>
    public static IReadOnlyDictionary<string, string[]> Rules1985 { get; } = DiagnosticCatalog.All
        .GroupBy(d => d.Code, StringComparer.Ordinal)
        .Where(g => g.All(d => d.Rule1985 is not null))
        .ToDictionary(g => g.Key,
            g => g.SelectMany(d => d.Rule1985!.Split(" / ", StringSplitOptions.TrimEntries)).Select(r => r.Split(' ')[0])
                .Distinct(StringComparer.Ordinal).ToArray(),
            StringComparer.Ordinal);

    /// <summary>The lines whose code's descriptors record their 1985 rule and that cite a 1985 rule but none of those: the catalog
    /// says one rule and the message another.</summary>
    public static IReadOnlyList<string> MisRecorded(IEnumerable<string> diagnostics) =>
        [.. diagnostics.Where(d => Cobol85Citation.IsMatch(d) && CodeOf(d) is { } code
            && Rules1985.TryGetValue(code, out var rules) && !rules.Any(r => d.Contains(r, StringComparison.Ordinal)))];

    /// <summary>A clause of the 2023 standard, cited or recorded in the edition form.</summary>
    private static readonly Regex Clause2023 = new(@"§2023:((?:\d+|[A-H])(?:\.\d+)*)", RegexOptions.Compiled);

    /// <summary>The 2023 clauses that the descriptors of each code name, in the title and in the rule field
    /// (<see cref="DiagnosticDescriptor.IsoSection"/>): what the page of the code prints.</summary>
    public static IReadOnlyDictionary<string, string[]> Clauses2023 { get; } = DiagnosticCatalog.All
        .GroupBy(d => d.Code, StringComparer.Ordinal)
        .ToDictionary(g => g.Key, g => g.SelectMany(d => ClausesOf($"{d.Title} {d.IsoSection}")).Distinct(StringComparer.Ordinal).ToArray(),
            StringComparer.Ordinal);

    private static IEnumerable<string> ClausesOf(string text) => Clause2023.Matches(text).Select(m => m.Groups[1].Value);

    /// <summary>The 2023 twin of <see cref="MisRecorded"/>: the lines that cite 2023 clauses, none of which the code's
    /// descriptors name, so the page of the code and the message name different rules. A clause stands for its subdivisions, on either side: a
    /// family whose rules are one for each function records §2023:15. A code that no rule stands behind (<see cref="NoRule"/>) is not asked.</summary>
    public static IReadOnlyList<string> MisRecordedAt2023(IEnumerable<string> diagnostics) =>
        [.. diagnostics.Where(d => ClausesOf(d).ToList() is { Count: > 0 } cited && CodeOf(d) is { } code && !NoRule.ContainsKey(code)
            && Clauses2023.TryGetValue(code, out var recorded)
            && !cited.Exists(c => recorded.Any(r => $"{c}.".StartsWith($"{r}.", StringComparison.Ordinal) || $"{r}.".StartsWith($"{c}.", StringComparison.Ordinal))))];

    /// <summary>The lines whose code's every descriptor records that 1985 has no such rule (<see cref="Exempt"/>) and that cite a
    /// 1985 rule all the same: the catalog says one thing and the message another (e.g. COBOL2159 at
    /// 85 citing §1985:X.4.5.3 SR2 under a descriptor that says the 1985 text has no rule of it). The fix is the descriptor's
    /// <see cref="DiagnosticDescriptor.Rule1985"/>, never a message that drops its 1985 rule.</summary>
    public static IReadOnlyList<string> Contradicted(IEnumerable<string> diagnostics) =>
        [.. diagnostics.Where(d => Cobol85Citation.IsMatch(d) && CodeOf(d) is { } code && Exempt.Contains(code))];

    /// <summary>Whether a rendered diagnostic cites a later edition's rule and no 1985 rule.</summary>
    public static bool CitesOnlyALaterEdition(string diagnostic) =>
        LaterEditionCitation.IsMatch(diagnostic) && !Cobol85Citation.IsMatch(diagnostic) && !EditionGate.IsMatch(diagnostic);

    /// <summary>The code of a rendered diagnostic, or <see langword="null"/> when the line carries none.</summary>
    public static string? CodeOf(string diagnostic) => Code.Match(diagnostic) is { Success: true } m ? m.Groups[1].Value : null;

    /// <summary>The lines of <paramref name="diagnostics"/> that cite only a later edition's rule under a code whose descriptor
    /// records no reason 1985 has none: the offences, empty when every line cites the edition in force.</summary>
    public static IReadOnlyList<string> Offences(IEnumerable<string> diagnostics) =>
        [.. diagnostics.Where(CitesOnlyALaterEdition).Where(d => CodeOf(d) is not { } code || !Exempt.Contains(code))];

    /// <summary>A citation of a rule of an edition later than COBOL-2002, edition form or prose form.</summary>
    private static readonly Regex After2002Citation = new(@"§(2014|2023):|ISO/IEC 1989:(2014|2023)\b", RegexOptions.Compiled);

    /// <summary>A citation of a rule of an edition later than COBOL-2014.</summary>
    private static readonly Regex After2014Citation = new(@"§(2023):|ISO/IEC 1989:(2023)\b", RegexOptions.Compiled);

    /// <summary>Whether a rendered diagnostic compiled at <paramref name="edition"/> (2002 or 2014) cites a later edition's rule at
    /// all, beside its own edition's or alone (the 2002 and 2014 directions of the PB4950 rule: P2.3a's "never
    /// half in one edition's numbers"). An edition gate names the edition it targets ("(targeting COBOL-2002)") and is not
    /// asked.</summary>
    public static bool CitesALaterEditionAt(string diagnostic, string edition) => edition switch
    {
        "2002" => After2002Citation.IsMatch(diagnostic)
            && !diagnostic.Contains("(targeting COBOL-2002)", StringComparison.Ordinal),
        "2014" => After2014Citation.IsMatch(diagnostic)
            && !diagnostic.Contains("(targeting COBOL-2014)", StringComparison.Ordinal),
        _ => throw new ArgumentOutOfRangeException(nameof(edition), edition, "the net's 2002 and 2014 arm asks only those editions"),
    };

    /// <summary>Whether a rendered diagnostic cites a rule of <paramref name="edition"/>, in the edition form.</summary>
    public static bool CitesARuleOf(string diagnostic, string edition) =>
        edition == "85" ? Cobol85Citation.IsMatch(diagnostic) : diagnostic.Contains($"§{edition}:", StringComparison.Ordinal);

    /// <summary>⛔ THE LINES THAT CITE NO RULE OF THE EDITION IN FORCE, asked at every edition. Four answers let a line pass: it is an edition
    /// gate, which names the edition it targets; at 85, its descriptor records that 1985 has no such rule (<see cref="Exempt"/>); its code has a
    /// recorded reason at the edition to cite another (<see cref="Recorded"/>); or its code is one that no rule stands behind
    /// (<see cref="NoRule"/>).</summary>
    public static IReadOnlyList<string> UncitedAt(IEnumerable<string> diagnostics, string edition) =>
        [.. diagnostics.Where(d => !CitesARuleOf(d, edition) && !d.Contains($"(targeting COBOL-{edition})", StringComparison.Ordinal))
            .Where(d => CodeOf(d) is not { } code
                || !(NoRule.ContainsKey(code) || (edition == "85" && Exempt.Contains(code))
                    || (Recorded.TryGetValue(edition, out var reasons) && reasons.ContainsKey(code))))];

    /// <summary>Why a code's message at an edition cites another edition and is right as it stands, and one refusal of the
    /// wiseowl manifest that draws such a message (<c>EditionCitationNetDriftTests</c> compiles it, so a reason no message
    /// needs any more fails).</summary>
    public sealed record RecordedReason(string Reason, string Witness);

    /// <summary>Why no rule stands behind a code's message, and one refusal of the wiseowl manifest that draws it, with the edition it is
    /// compiled at.</summary>
    public sealed record NoRuleReason(string Reason, string Edition, string Witness);

    private static readonly (IReadOnlyDictionary<string, IReadOnlySet<string>> Open,
        IReadOnlyDictionary<string, IReadOnlyDictionary<string, RecordedReason>> Recorded,
        IReadOnlyDictionary<string, NoRuleReason> NoRule) Data = LoadData();

    /// <summary>⛔ THE OPEN SWEEP AT 2002 AND 2014: the codes whose message, at that edition, still cites a later edition's rule in
    /// some refusal of the wiseowl manifest. A RATCHET, never an allowance: a code leaves when its sites cite their edition's
    /// rule, and no code joins. Read from <c>tests/WiseOwl.Cobol.Tests.Conformance/edition-citation-sweep.json</c>,
    /// <c>"open"</c>.</summary>
    public static IReadOnlyDictionary<string, IReadOnlySet<string>> OpenSweep => Data.Open;

    /// <summary>The citations of another edition that are right as they stand, per edition and code (the same file,
    /// <c>"recorded"</c>): the edition which removed an element, or the last one that has it.</summary>
    public static IReadOnlyDictionary<string, IReadOnlyDictionary<string, RecordedReason>> Recorded => Data.Recorded;

    /// <summary>The codes whose message states no rule of the standard (the same file, <c>"no-rule"</c>): the parser's report of a token it
    /// did not expect, where the message names the token and no one rule, a limit of this compiler, and a form it does not implement yet.</summary>
    public static IReadOnlyDictionary<string, NoRuleReason> NoRule => Data.NoRule;

    private static (Dictionary<string, IReadOnlySet<string>>, Dictionary<string, IReadOnlyDictionary<string, RecordedReason>>,
        Dictionary<string, NoRuleReason>) LoadData()
    {
        using var doc = System.Text.Json.JsonDocument.Parse(File.ReadAllText(SweepFile));
        var open = doc.RootElement.GetProperty("open").EnumerateObject().ToDictionary(e => e.Name,
            e => (IReadOnlySet<string>)e.Value.EnumerateArray().Select(c => c.GetString()!).ToHashSet(StringComparer.Ordinal),
            StringComparer.Ordinal);
        var recorded = doc.RootElement.GetProperty("recorded").EnumerateObject().ToDictionary(e => e.Name,
            e => (IReadOnlyDictionary<string, RecordedReason>)e.Value.EnumerateObject().ToDictionary(c => c.Name,
                c => new RecordedReason(c.Value.GetProperty("reason").GetString()!, c.Value.GetProperty("witness").GetString()!),
                StringComparer.Ordinal),
            StringComparer.Ordinal);
        var noRule = doc.RootElement.GetProperty("no-rule").EnumerateObject().ToDictionary(c => c.Name,
            c => new NoRuleReason(c.Value.GetProperty("reason").GetString()!, c.Value.GetProperty("edition").GetString()!,
                c.Value.GetProperty("witness").GetString()!),
            StringComparer.Ordinal);
        return (open, recorded, noRule);
    }

    /// <summary>The MEASURE of the open sweep: with this variable naming a directory, the net writes each line
    /// that cites a later edition at 2002 or 2014 under a code with no recorded reason, each that cites no rule of the edition in force, and each at 2023 whose clause its descriptor does not name, to <c>&lt;directory&gt;/&lt;edition&gt;.txt</c> (the refusal, a tab,
    /// the line) and asserts nothing, so one run of the manifest's refusals lists every site the sweep has left. Never set in
    /// a gate.</summary>
    public const string RecordVariable = "WISEOWL_COBOL_RECORD_CITATION_SWEEP";

    private static readonly Lock RecordLock = new();

    /// <summary>The file of the open sweep and of the recorded reasons.</summary>
    public static string SweepFile => TestRepo.At("tests", "WiseOwl.Cobol.Tests.Conformance", "edition-citation-sweep.json");

    /// <summary>The lines of <paramref name="diagnostics"/>, compiled at 2002 or 2014, that cite a later edition's rule under a
    /// code with no recorded reason.</summary>
    private static IEnumerable<string> Unreasoned(IEnumerable<string> diagnostics, string edition) =>
        diagnostics.Where(d => CitesALaterEditionAt(d, edition))
            .Where(d => CodeOf(d) is not { } code || !Recorded.TryGetValue(edition, out var reasons) || !reasons.ContainsKey(code));

    /// <summary>The offences at 2002 or 2014: the lines that cite a later edition's rule under a code that has no recorded
    /// reason and that the open sweep does not hold.</summary>
    public static IReadOnlyList<string> OffencesAt(IEnumerable<string> diagnostics, string edition) =>
        [.. Unreasoned(diagnostics, edition)
            .Where(d => CodeOf(d) is not { } code || !OpenSweep.TryGetValue(edition, out var open) || !open.Contains(code))];

    /// <summary>Assert the rule for one refusal: at every edition its diagnostics cite a rule of the edition in force, at
    /// <c>--std 85</c> not only a later edition's, and at <c>--std 2002</c> and <c>--std 2014</c> no later edition's at all.</summary>
    public static void AssertCitesTheEditionInForce(IReadOnlyList<string> diagnostics, string edition, string subject)
    {
        var uncited = UncitedAt(diagnostics, edition);
        if (Environment.GetEnvironmentVariable(RecordVariable) is { Length: > 0 } dir)
        {
            // The measure lists every remaining site, the open sweep's codes included: it is how the sweep shrinks.
            var all = uncited.Union(edition is "2002" or "2014" ? Unreasoned(diagnostics, edition)
                : edition == "2023" ? MisRecordedAt2023(diagnostics) : [], StringComparer.Ordinal).ToList();
            if (all.Count > 0)
                lock (RecordLock) File.AppendAllLines(Path.Combine(dir, $"{edition}.txt"), all.Select(l => $"{subject}\t{l}"));
            return;
        }
        Assert.True(uncited.Count == 0,
            $"{subject}: a diagnostic at --std {edition} cites no rule of COBOL-{edition} (kb/Work PB9336): cite it through EditionInfo.Cite in "
            + "the edition form, or record in edition-citation-sweep.json why another edition's rule, or none, is right:\n  "
            + string.Join("\n  ", uncited));
        if (edition is "2002" or "2014")
        {
            var later = OffencesAt(diagnostics, edition);
            Assert.True(later.Count == 0,
                $"{subject}: a diagnostic at --std {edition} cites a later edition's rule (kb/Work PB7540): cite the "
                + $"{edition} rule through EditionInfo.Cite's y{edition} argument, or record in "
                + "edition-citation-sweep.json why the later citation is right:\n  " + string.Join("\n  ", later));
            return;
        }
        if (edition == "2023")
        {
            var unnamed = MisRecordedAt2023(diagnostics);
            Assert.True(unnamed.Count == 0,
                $"{subject}: a diagnostic at --std 2023 cites a clause that its descriptor's IsoSection does not name (kb/Work PB9337): add "
                + "the clause the message cites to the descriptor's rule field:\n  " + string.Join("\n  ", unnamed));
        }
        if (edition != "85") return;
        var offences = Offences(diagnostics);
        Assert.True(offences.Count == 0,
            $"{subject}: a diagnostic at --std 85 cites only a later edition's rule (kb/Work PB4950): cite the 1985 rule through "
            + "EditionInfo.Cite, or record in the descriptor's No1985Rule why 1985 has none:\n  " + string.Join("\n  ", offences));
        var misRecorded = MisRecorded(diagnostics);
        Assert.True(misRecorded.Count == 0,
            $"{subject}: a diagnostic at --std 85 cites a 1985 rule its descriptor's Rule1985 does not record (kb/Work PB5993): make "
            + "the descriptor's Rule1985 the rule the message cites:\n  " + string.Join("\n  ", misRecorded));
        var contradicted = Contradicted(diagnostics);
        Assert.True(contradicted.Count == 0,
            $"{subject}: a diagnostic at --std 85 cites a 1985 rule under a code whose descriptor says 1985 has none (No1985Rule; "
            + "kb/Work PB5993): record the rule in the descriptor's Rule1985 instead:\n  " + string.Join("\n  ", contradicted));
    }

    /// <summary>The words that name a facility an edition does not have, as a message writes them: COBOL-85 has the three classes alphabetic,
    /// numeric and alphanumeric (§1985:IV.4.3.3), no pointers, objects, constant-names or validation, and an index data item is of no class;
    /// COBOL-2002 has no dynamic-length item, no dynamic-capacity table, no message-tag or function-pointer, no CONSTANT RECORD clause and no
    /// IEEE usage by name (each begins in COBOL-2014 or COBOL-2023).</summary>
    private static readonly Dictionary<string, Regex> LaterWords = new(StringComparer.Ordinal)
    {
        ["85"] = new(@"\bnational\b|\bboolean\b|message-tag|constant-name|dynamic-length|dynamic-capacity|floating-point|object[- ]reference|"
            + @"(function|data|program)-pointer|class index|class pointer|zero-length|validation format|bit item|user-defined function|strongly|"
            + @"float-(short|long|extended|binary|decimal)|binary-(char|short|long|double)|local-storage|concatenation expression",
            RegexOptions.Compiled | RegexOptions.IgnoreCase),
        ["2002"] = new("message-tag|dynamic-length|dynamic-capacity|function-pointer|float-(binary|decimal)|constant record",
            RegexOptions.Compiled | RegexOptions.IgnoreCase),
    };

    /// <summary>The codes whose message names a later facility and is right to, per edition: the program wrote that facility, or the message
    /// says the edition does not have it.</summary>
    public static IReadOnlyDictionary<string, IReadOnlyDictionary<string, string>> NamesALaterFacility { get; } =
        new Dictionary<string, IReadOnlyDictionary<string, string>>(StringComparer.Ordinal)
        {
            ["85"] = new Dictionary<string, string>(StringComparer.Ordinal)
            {
                ["COBOL0869"] = "SET ... TO ADDRESS OF PROGRAM is written, a format of COBOL-2002",
                ["COBOL1544"] = "OMITTED is written as a function argument, a form of COBOL-2002",
                ["COBOL1547"] = "the message says that COBOL-85 has no constant-name, or is about a level-number 78 entry, an extension accepted at every edition",
                ["COBOL1548"] = "the constant-name is that of a level-number 78 entry, an extension accepted at every edition",
                ["COBOL1627"] = "the operand is described with COMP-1 or COMP-2, which the message calls an extension at COBOL-85",
                ["COBOL2685"] = "a national literal is written, a literal of COBOL-2002",
                ["COBOL2894"] = "the message names a nonstandard extension, whose own words may be a later edition's, and the edition that brings its standard form",
            },
            ["2002"] = new Dictionary<string, string>(StringComparer.Ordinal)
            {
                ["COBOL1564"] = "a FLOAT-BINARY or FLOAT-DECIMAL usage is written, a usage of COBOL-2014",
            },
        };

    private static readonly Regex Quoted = new("'[^']*'", RegexOptions.Compiled);

    /// <summary>The source position, severity and code a diagnostic line begins with: the file's name is not the message's word.</summary>
    private static readonly Regex BeforeMessage = new(@"^.*?\bCOBOL\d{4}:", RegexOptions.Compiled);

    /// <summary>The lines that name a facility <paramref name="edition"/> does not have. A compilation in which an edition gate speaks is not
    /// asked, for the program then holds a later facility and a message about it may name it; what the program wrote (between apostrophes)
    /// is not the message's word.</summary>
    public static IReadOnlyList<string> NamesALaterFacilityAt(IReadOnlyList<string> diagnostics, string edition) =>
        !LaterWords.TryGetValue(edition, out var words) || diagnostics.Any(d => d.Contains($"(targeting COBOL-{edition})", StringComparison.Ordinal))
            ? []
            : [.. diagnostics.Where(d => words.IsMatch(Quoted.Replace(BeforeMessage.Replace(d, "", 1), ""))
                && (CodeOf(d) is not { } code || !NamesALaterFacility[edition].ContainsKey(code)))];

    /// <summary>Assert that no diagnostic of one refusal offers or explains a facility the edition in force does not have.</summary>
    public static void AssertNamesOnlyWhatTheEditionHas(IReadOnlyList<string> diagnostics, string edition, string subject)
    {
        var later = NamesALaterFacilityAt(diagnostics, edition);
        Assert.True(later.Count == 0,
            $"{subject}: a diagnostic at --std {edition} names a facility COBOL-{edition} does not have: write the message through "
            + "EditionInfo.Choose with the edition's own words, or record the code in NamesALaterFacility:\n  " + string.Join("\n  ", later));
    }
}
