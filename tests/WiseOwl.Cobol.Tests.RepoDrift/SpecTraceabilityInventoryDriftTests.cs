// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Globalization;
using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// The battery gate over the PHASE-14 Step-0 spec-traceability inventory — the artifact whose GAP count DEFINES
/// v1.0 (owner decision D13: zero GAP = P14 done).
/// </summary>
/// <remarks>
/// <para>
/// A completion metric that nothing audits is a self-report. Every row of the inventory's view
/// (<see cref="TraceabilityInventory"/>: the catalog joined with <c>tests/version-matrix/inventory/&lt;rule-id&gt;.json</c>, one
/// file per adjudicated rule) claims three things — that a rule was located in the
/// code, that a verdict was reached against the spec text, and that a spec-derived test covers it — and each of
/// those claims is cheap to write and expensive to earn. These tests make the cheap version fail:
/// <c>state</c> is computed here by a second engine and held to the Python view's, a <c>code-location</c> must name a file and a symbol that
/// still exist IN THAT FILE'S CODE (<see cref="SymbolResolves"/>: a comment does not count), a <c>test-ref</c> must
/// resolve to a test that is really on disk, and every <c>path#Symbol</c> a row's <c>notes</c> prose spells must
/// resolve as a <c>code-location</c> does (<c>notes</c> is an adjudicated field, so
/// a rename that re-points the field the gate checks cannot leave the prose narrating the dead name). What it does NOT
/// check is a BARE identifier in prose (<c>ReadLockGovern became ReadKeyedShared</c>): prose also narrates history
/// and the standard's own words, so no resolver can tell a stale name from a deliberate one; the writer's side of
/// the rule (<c>record_verdicts.py</c>: a retirement must restate prose that still names the symbol) is what
/// reaches it. The one bare identifier a gate CAN decide is a grammar rule a retirement mark already records as
/// deleted (<see cref="RetiredGrammarRulesNamedInProse"/>): the writer's rule is per row, a
/// grammar restructure retires only the witnesses of the rows that cited the rule, and every other row that
/// described the mechanism through it kept naming it.
/// </para>
/// <para>
/// ⛔ The referential half is deliberately HERE and nowhere else. <c>record_verdicts.py</c> validates an incoming
/// batch's SHAPE and stops; it does not re-check that references resolve, because that predicate has to keep
/// holding as the tree changes underneath a row recorded sessions ago — which only something running every build
/// can do. One rule, one place (<c>feedback_one_rule_one_place</c>).
/// </para>
/// <para>
/// The vocabulary these tests enforce is not written down here either: verdicts, their <c>resolves</c> flag, their
/// required evidence, the test-ref forms, the per-KIND evidence rules and the anchored-file spaces are read from
/// <c>tests/version-matrix/inventory-schema.json</c>, the same file the Python side reads. What exists twice is
/// the evaluator, not the rule — and <see cref="EveryRuleState_AgreesWithThePythonView"/> is what would catch the two
/// evaluators drifting apart.
/// </para>
/// <para>
/// ⚖ WITHIN this side the predicate exists ONCE. <see cref="AnchorFor"/> and <see cref="IsObservable"/> are the
/// only places that decide what a kind-anchored row's anchor is and whether it names an implementing site;
/// <see cref="DerivedState"/> and <see cref="MisanchoredRows"/> both route through them. Three sites each keying
/// on the same regex independently would have meant that a single typo in <c>implementation-pattern</c> silently
/// reclassified every DOC row while three "independent" assertions stayed green.
/// </para>
/// <para>
/// ⚠ <see cref="TheseChecks_ActuallyFail_OnAFabricatedInventory"/> is not a formality. A gate that has only ever
/// been observed passing is indistinguishable from one that inspects nothing
/// (<c>feedback_green_gates_arent_evidence</c>), and this one will spend most of its life green over rows nobody
/// has touched. It runs every check above against rows built to break it, one defect class at a time.
/// </para>
/// </remarks>
[Trait("Sweep", "tree")]
public sealed class SpecTraceabilityInventoryDriftTests
{
    /// <summary>The test sources a <c>unit:</c>, <c>repo-drift:</c>, <c>conformance-test:</c> or <c>characterization:</c> test-ref resolves
    /// against: the COMMITTED tests, never a walk of <c>tests/</c> from the file system, which enters
    /// every running test host's <c>bin/</c> and <c>obj/</c> and met a delete-pending sidecar-lock directory there.</summary>
    private static readonly TreeScope TestSources = new(Under: ["tests/"], Kinds: [".cs"]);

    /// <summary>The grammar a row's prose describes: every committed <c>.g4</c> of the frontend (the tracked tree, so the
    /// ANTLR task's build copies under <c>obj/</c> are not read twice), and the two recognizers' hand-written superclasses,
    /// which hold the members a grammar's actions and predicates call (a <c>CobolLexer.g4#Member</c> witness names a member
    /// that moved there with the lexer's <c>@members</c>: moved, not deleted).</summary>
    private static readonly TreeScope GrammarSources = new(Under: ["src/WiseOwl.Cobol.Frontend/Grammar/", "src/WiseOwl.Cobol.Frontend/Parsing/CobolLexerBase.cs", "src/WiseOwl.Cobol.Frontend/Parsing/CobolParserCoreBase.cs"], Kinds: [".g4", ".cs"]);

    /// <summary>The compiler's C# sources: the population the two resolvers' declared names are compared over.</summary>
    private static readonly TreeScope CompilerSources = new(Under: ["src/"], Kinds: [".cs"]);

    // ── the artifacts under test ─────────────────────────────────────────────────────────────────────

    /// <summary>A row of the view (<see cref="TraceabilityInventory.Row"/>, the one row type) with <paramref name="State"/>:
    /// the state the OTHER engine computed for it (the Python view's, <c>inventory_view.py --states</c>; a fabricated row's
    /// is what that engine would say). No state is stored anywhere, so this engine's own is always
    /// <see cref="DerivedState"/>.</summary>
    private sealed record Judged(TraceabilityInventory.Row Row, string State);


    private static Judged Says(TraceabilityInventory.Row row, string state) => new(row, state);

    private sealed record Verdict(string Name, bool Resolves, string[] Requires);

    private sealed record TestRefForm(string Scheme, string? PathTemplate, string? TestDir, bool SpecDerived);

    /// <summary>
    /// The per-KIND evidence rules (<c>kinds</c> in the schema): what a row of this kind costs, as opposed to
    /// what its VERDICT costs. <c>AnchorTemplate</c> expands the row's own rule-id into the register anchor it
    /// must carry; <c>Implementation</c> is the predicate that decides, from the row's own locations, whether
    /// there is anything in the compiler to observe; <c>AnchorExemptVerdicts</c> names the verdicts that MAY owe
    /// no anchor — whether one actually does is the REGISTER's call, see <see cref="AnchorObliged"/>.
    /// </summary>
    private sealed record KindRule(string AnchorTemplate, Regex? Implementation, string[] AnchorExemptVerdicts);

    /// <summary>One arm of the <c>derivation</c> rule: the shape its <c>Names</c> cell must have, the check that shape
    /// feeds, and whether it is a reviewed ARGUMENT (<paramref name="Argued"/>) rather than a mechanical check.</summary>
    private sealed record DerivationArm(Regex Names, string Check, bool Argued);

    /// <summary>
    /// One reason a claimed derivation does not stand — a STABLE CODE plus the sentence a reviewer reads. The
    /// twin of Python's <c>inventory_schema.Refusal</c>.
    /// </summary>
    /// <remarks>
    /// The code exists so <see cref="TheDerivationRule_AgreesWithTheFixtureAndWithPython"/> can compare what the
    /// two engines REFUSED, not merely that they refused: two evaluators rejecting one row for two different
    /// reasons look identical under a boolean, and that is precisely the shape in which a writer's and a gate's
    /// disagreement hides.
    /// </remarks>
    private sealed record Refusal(string Code, string Message);

    /// <summary>
    /// <c>derivation</c> in the schema — §1.1's signed ALTERNATIVE to a spec-derived test, for a rule
    /// that carries no observable obligation (owner decision <c>kb/Work/PB386</c>). The twin of
    /// <c>inventory_schema.Derivation</c>.
    /// </summary>
    /// <param name="Field">the inventory field carrying the claim</param>
    /// <param name="AnchorTemplate">the §8 anchor, COMPUTED from the row's own rule-id</param>
    /// <param name="Heading">the §8 register heading, so the section can be renamed in one place</param>
    /// <param name="Signatures">every signature a determination may carry — one per dated decision, <c>&lt;signer&gt;: &lt;date&gt;</c></param>
    /// <param name="RefuterSigners">the signers (the schema's <c>signers</c>) whose ARGUED rows stand only on an UPHELD
    /// refuter record (kb/Work PB5373)</param>
    /// <param name="Arms">the grounds the schema accepts</param>
    /// <param name="Register">docs/CONFORMANCE.md §8, parsed — injectable so the self-test is hermetic</param>
    /// <param name="Undefined">Annex A.2 item → the rule-ids it covers, from the generated artifact</param>
    /// <param name="RefuterRecords">a refuter record file (repository-relative) → its records' rule-id → outcome, or
    /// null when the file does not exist — injectable so the self-test is hermetic</param>
    private sealed record DerivationRule(
        string Field, string AnchorTemplate, string Heading, IReadOnlySet<string> Signatures,
        IReadOnlySet<string> RefuterSigners,
        IReadOnlyDictionary<string, DerivationArm> Arms,
        IReadOnlyDictionary<string, ConformanceRegister.DerivationRow> Register,
        IReadOnlyDictionary<int, IReadOnlySet<string>> Undefined,
        Func<string, IReadOnlyDictionary<string, string>?> RefuterRecords);

    private sealed record Schema(
        IReadOnlyDictionary<string, Verdict> Verdicts,
        //: The editions, ascending: their order IS the order of the `editions` field's one spelling.
        string[] Editions,
        string EditionsSeparator,
        //: The schema's `required` and `band` (kb/Work PB3173): a row names its band, and the band is a run of
        //: `Editions` with no gap ending at the last one, or at the edition its rule id is qualified with (a rule
        //: the newest standard's text lacks).
        bool EditionsRequired,
        bool BandContiguous,
        bool BandEndsAtQualifier,
        //: The schema's `qualifier`: the separator of an edition qualifier in a rule id, and the editions that may qualify.
        string QualifierSeparator,
        string[] QualifierEditions,
        Regex CodeLocationPattern,
        string CodeLocationSeparator,
        //: The schema's `notes.retired-witness-mark`: where a row's PROSE ends and the history the
        //: writer appended begins. The writer (record_verdicts.py) reads the same spelling.
        string RetiredWitnessMark,
        string TestRefSeparator,
        IReadOnlyDictionary<string, TestRefForm> TestRefForms,
        bool SpecDerivedRequired,
        Regex[] DisqualifyingMethods,
        IReadOnlyDictionary<string, KindRule> Kinds,
        IReadOnlyDictionary<string, Regex> AnchoredFiles,
        //: The rule-ids docs/CONFORMANCE.md §7 carries a determination for. Not part of the schema FILE — it is
        //: the register the schema POINTS AT, and `AnchorObliged` needs it to tell a WITHDRAWN A.1 item from a
        //: documented decline. Injectable so the fabricated-inventory self-test drives both arms hermetically.
        IReadOnlySet<string> RegisterItems,
        //: The keys of docs/CONFORMANCE.md's section 3 and 3.1 determinations (`D-<NAME>`), from the same extract: with
        //: `RegisterItems`, the keys an `unfalsifiable-under-determination` derivation may name (kb/Work PB5831). Twin of
        //: `inventory_schema.Schema.determination_keys`; injectable like `RegisterItems`.
        IReadOnlySet<string> DeterminationKeys,
        //: §1.1's signed alternative to §1(c)'s test — `null` when the schema declares none, so removing
        //: the object from the JSON closes the door in both engines at once.
        DerivationRule? Derivation,
        //: Every held edition's catalog, rule-id → (its edition's year, its text): the arms that read a catalog read the
        //: row's OWN edition's. Twin of `inventory_schema.Schema.catalog`.
        IReadOnlyDictionary<string, (int Year, string Text)> Catalog,
        //: The schema's `next` kind whose verdict is its CHAIN's (`chained`: KEPT): an older row of that kind has the state of
        //: the rules it carries into. Twin of `inventory_schema.Schema.next.chained`.
        string ChainedKind);

    private static string Str(JsonElement e, string name) =>
        e.TryGetProperty(name, out var v) && v.ValueKind == JsonValueKind.String ? v.GetString()! : "";

    private static Schema LoadSchema()
    {
        string path = TestRepo.VersionMatrix("inventory-schema.json");
        Assert.True(File.Exists(path), $"inventory schema missing: {path}");
        using var doc = JsonDocument.Parse(File.ReadAllText(path));
        var root = doc.RootElement;

        var verdicts = new Dictionary<string, Verdict>(StringComparer.Ordinal);
        foreach (var p in root.GetProperty("verdicts").EnumerateObject())
        {
            verdicts[p.Name] = new Verdict(
                p.Name,
                p.Value.GetProperty("resolves").GetBoolean(),
                [.. p.Value.GetProperty("requires").EnumerateArray().Select(x => x.GetString()!)]);
        }

        var testRef = root.GetProperty("test-ref");
        var forms = new Dictionary<string, TestRefForm>(StringComparer.Ordinal);
        foreach (var p in testRef.GetProperty("forms").EnumerateObject())
        {
            string tpl = Str(p.Value, "path-template");
            string dir = Str(p.Value, "test-dir");
            forms[p.Name] = new TestRefForm(p.Name, tpl.Length > 0 ? tpl : null, dir.Length > 0 ? dir : null,
                p.Value.GetProperty("spec-derived").GetBoolean());
        }

        var loc = root.GetProperty("code-location");
        var editions = root.GetProperty("editions");

        // `kinds` and `anchored-files` both carry $-prefixed DOCUMENTATION siblings inside the same object, so
        // both readers skip them by prefix rather than by name — a new comment key must never read as a kind.
        var kinds = new Dictionary<string, KindRule>(StringComparer.Ordinal);
        if (root.TryGetProperty("kinds", out var kindsElem))
        {
            foreach (var p in kindsElem.EnumerateObject())
            {
                if (p.Name.StartsWith('$')) continue;
                string impl = Str(p.Value, "implementation-pattern");
                string[] exempt = p.Value.TryGetProperty("anchor-exempt-verdicts", out var ex)
                    ? [.. ex.EnumerateArray().Select(x => x.GetString()!)]
                    : [];
                kinds[p.Name] = new KindRule(
                    Str(p.Value, "anchor-template"),
                    impl.Length > 0 ? new Regex(impl, RegexOptions.Compiled) : null,
                    exempt);
            }
        }

        var anchored = new Dictionary<string, Regex>(StringComparer.Ordinal);
        if (loc.TryGetProperty("anchored-files", out var anchoredElem))
        {
            foreach (var p in anchoredElem.EnumerateObject())
            {
                if (p.Name.StartsWith('$')) continue;
                anchored[p.Name] = new Regex(p.Value.GetString()!, RegexOptions.Compiled);
            }
        }

        return new Schema(
            verdicts,
            [.. editions.GetProperty("of").EnumerateArray().Select(x => x.GetProperty("spelling").GetString()!)],
            editions.GetProperty("separator").GetString()!,
            editions.GetProperty("required").GetBoolean(),
            editions.GetProperty("band").GetProperty("contiguous").GetBoolean(),
            editions.GetProperty("band").GetProperty("ends-at-qualifier").GetBoolean(),
            editions.GetProperty("qualifier").GetProperty("separator").GetString()!,
            [.. editions.GetProperty("qualifier").GetProperty("of").EnumerateArray().Select(x => x.GetString()!)],
            new Regex(loc.GetProperty("pattern").GetString()!, RegexOptions.Compiled),
            loc.GetProperty("separator").GetString()!,
            root.GetProperty("notes").GetProperty("retired-witness-mark").GetString()!,
            testRef.GetProperty("separator").GetString()!,
            forms,
            testRef.GetProperty("spec-derived-required").GetBoolean(),
            [.. testRef.GetProperty("disqualifying-method-patterns").EnumerateArray()
                .Select(x => new Regex(x.GetString()!, RegexOptions.Compiled))],
            kinds,
            anchored,
            ConformanceRegister.Determinations.Keys.ToHashSet(StringComparer.Ordinal),
            ConformanceRegister.DeterminationKeys,
            root.TryGetProperty("derivation", out var derivation) ? LoadDerivation(derivation) : null,
            Catalogs.Value,
            root.GetProperty("next").GetProperty("kinds").EnumerateObject()
                .Single(k => !k.Name.StartsWith('$') && k.Value.GetProperty("chained").GetBoolean()).Name);
    }

    /// <summary>
    /// The <c>derivation</c> rule, with the two artifacts it points at already read: <c>docs/CONFORMANCE.md</c>
    /// §8, and the GENERATED Annex A.2 undefined-element list.
    /// </summary>
    /// <remarks>
    /// ⛔ THE A.2 LIST IS READ FROM DATA, NOT PARSED FROM THE SPEC HERE. <c>scripts/spec/extract_annex_a2.py</c>
    /// owns the extraction and <see cref="AnnexA2UndefinedListDriftTests"/> proves the artifact still equals the
    /// standard; parsing 1.3 MB of spec markdown on this side too would be the second parser this whole schema
    /// exists to avoid, and <see cref="EveryRuleState_AgreesWithThePythonView"/> recomputes 4,311 rows per build.
    /// </remarks>
    private static DerivationRule LoadDerivation(JsonElement d)
    {
        var arms = new Dictionary<string, DerivationArm>(StringComparer.Ordinal);
        foreach (var p in d.GetProperty("arms").EnumerateObject())
        {
            if (p.Name.StartsWith('$')) continue;
            arms[p.Name] = new DerivationArm(
                new Regex(Str(p.Value, "names-pattern"), RegexOptions.Compiled), Str(p.Value, "check"),
                p.Value.GetProperty("argued").GetBoolean());
        }

        string heading = Str(d, "register-heading");
        string listRel = Str(d, "undefined-list");
        string listPath = Path.Combine(TestRepo.Root, listRel.Replace('/', Path.DirectorySeparatorChar));
        Assert.True(File.Exists(listPath),
            $"the Annex A.2 undefined-element list is missing: {listRel} — "
            + "run python scripts/spec/extract_annex_a2.py");
        var undefined = new Dictionary<int, IReadOnlySet<string>>();
        using (var list = JsonDocument.Parse(File.ReadAllText(listPath)))
        {
            foreach (var it in list.RootElement.GetProperty("items").EnumerateArray())
            {
                undefined[it.GetProperty("item").GetInt32()] =
                    it.GetProperty("rule-ids").EnumerateArray().Select(x => x.GetString()!)
                      .ToHashSet(StringComparer.Ordinal);
            }
        }

        var signatures = d.GetProperty("signatures").EnumerateObject()
            .Where(p => !p.Name.StartsWith('$')).Select(p => p.Name).ToHashSet(StringComparer.Ordinal);

        var refuterSigners = d.GetProperty("signers").EnumerateObject()
            .Where(p => !p.Name.StartsWith('$') && p.Value.GetProperty("refuter").GetBoolean())
            .Select(p => p.Name).ToHashSet(StringComparer.Ordinal);

        return new DerivationRule(
            Str(d, "field"), Str(d, "anchor-template"), heading, signatures, refuterSigners, arms,
            ConformanceRegister.Derivations(), undefined, ReadRefuterRecords);
    }

    /// <summary>The refuter record file <paramref name="rel"/> (JSON lines, each with a <c>rule-id</c> and an
    /// <c>outcome</c>) as rule-id → outcome, or null when the tree has no such file. Twin of
    /// <c>inventory_schema.Derivation.refuter_outcome</c>.</summary>
    private static IReadOnlyDictionary<string, string>? ReadRefuterRecords(string rel)
    {
        string path = Path.Combine(TestRepo.Root, rel.Replace('/', Path.DirectorySeparatorChar));
        if (!File.Exists(path)) return null;
        var map = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (string line in File.ReadLines(path))
        {
            if (line.Trim().Length == 0) continue;
            using var rec = JsonDocument.Parse(line);
            if (rec.RootElement.ValueKind == JsonValueKind.Object && rec.RootElement.TryGetProperty("rule-id", out var id))
                map[id.GetString()!] = Str(rec.RootElement, "outcome");
        }
        return map;
    }

    /// <summary>
    /// Every held edition's catalog rules, rule-id → (year, text), read ONCE per test assembly: <c>LoadSchema()</c> runs a
    /// dozen times a gate. A rule-id names one edition (the ids are unique across catalogs; a repeat throws, as it would
    /// make a row's edition ambiguous). Twin of <c>inventory_schema.Schema.catalog</c>.
    /// </summary>
    private static readonly Lazy<IReadOnlyDictionary<string, (int Year, string Text)>> Catalogs = new(() =>
    {
        var map = new Dictionary<string, (int Year, string Text)>(StringComparer.Ordinal);
        foreach (var edition in TraceabilityInventory.Editions)
        {
            using var doc = JsonDocument.Parse(File.ReadAllBytes(
                Path.Combine(TestRepo.Root, edition.Catalog.Replace('/', Path.DirectorySeparatorChar))));
            foreach (var rule in doc.RootElement.GetProperty("rules").EnumerateArray())
            {
                string id = rule.GetProperty("id").GetString()!;
                if (!map.TryAdd(id, (edition.Year, rule.GetProperty("text").GetString()!)))
                    throw new InvalidDataException($"rule-id {id} is in the {map[id].Year} and the {edition.Year} catalogs: "
                        + "a rule-id names one edition");
            }
        }
        return map;
    });

    /// <summary>
    /// The Python view's state of every rule (<c>inventory_view.py --states</c>), run once per test assembly. The run is
    /// also the Python view's refusals: a store record it refuses (a rule the catalog dropped, a copied catalog field or
    /// state, an adjudication decided against other text) fails it, naming the record.
    /// </summary>
    private static readonly Lazy<IReadOnlyDictionary<string, string>> PythonStates = new(() => PythonStatesOf(TraceabilityInventory.Newest));

    /// <summary>The Python view's state of every rule of <paramref name="edition"/> (<c>inventory_view.py --states --edition</c>),
    /// one process per call: a caller that reads one edition more than once holds the result.</summary>
    private static IReadOnlyDictionary<string, string> PythonStatesOf(TraceabilityInventory.Edition edition)
    {
        var run = PythonInstrument.Run(ObservationBudget.OneProcess, TestRepo.Scripts("spec", "inventory_view.py"),
            "--states", "--edition", edition.Year.ToString(System.Globalization.CultureInfo.InvariantCulture));
        string? line = run.Stdout.Split('\n').Select(l => l.Trim())
            .FirstOrDefault(l => l.StartsWith("JSON ", StringComparison.Ordinal));
        Assert.True(run.ExitCode == 0 && line is not null,
            $"inventory_view.py --states --edition {edition.Year} exited {run.ExitCode} with no JSON line:\n{run.Stdout}\n{run.Stderr}");
        return JsonSerializer.Deserialize<Dictionary<string, string>>(line!["JSON ".Length..])!;
    }

    private static IReadOnlyList<TraceabilityInventory.Row> LoadInventory() => TraceabilityInventory.Rows;

    /// <summary>Each row with the state the Python view computes for it.</summary>
    private static List<Judged> Judge(IEnumerable<TraceabilityInventory.Row> rows)
    {
        var theirs = PythonStates.Value;
        return [.. rows.Select(r => Says(r, theirs.GetValueOrDefault(r.RuleId, "")))];
    }

    private static string[] Split(string value, string separator) =>
        [.. value.Split(separator.Trim(), StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries)];

    // ── the checks, as pure functions so the self-test can drive the SAME code ───────────────────────

    /// <summary>
    /// The state a row is ENTITLED to, per the schema. Mirrors <c>Schema.state_for</c> in Python — and
    /// <see cref="EveryRuleState_AgreesWithThePythonView"/> is what catches the two drifting apart.
    /// </summary>
    /// <remarks>
    /// The spec-derived clause is separate from <c>requires</c> on purpose: it is what makes
    /// CONFORMS-but-untested expressible (the rule verified against the code, no test yet pinning it), a category
    /// the design doc §3 Phase C names outright.
    /// </remarks>
    private static string DerivedState(TraceabilityInventory.Row r, Schema s)
    {
        if (!s.Verdicts.TryGetValue(r.Verdict, out var v) || !v.Resolves) return "GAP";
        if (!v.Requires.All(f => r.Field(f).Length > 0)) return "GAP";
        // A kind that declares evidence rules pays them too, and BOTH are extra COSTS rather than an escape: the
        // computed anchor must be present (a determination filed under another item is not evidence for this
        // row), and something in the compiler must implement it. A DOC row whose only location is its own §7
        // anchor therefore stays a GAP — closing it would widen the design doc §1(a) definition of DONE, which
        // is the owner's to widen and not an agent's (kb/Work PB280 Q2: answered NO). ⚠ Both costs
        // are charged only to a row with a determination to point at: a DOC row an A.4 module WITHDREW has no §7
        // row to anchor and nothing implemented to observe (A.1 preamble). It still owes its WITNESS test, which
        // is what keeps such a row a GAP here. A row that is DOCUMENTED-NON-SUPPORT because the OPTIONAL element
        // is not provided (PB280 Q1) is the opposite case — §7 states the non-provision, so it pays both.
        if (AnchorObliged(r, s) && (!IsAnchored(r, s) || !IsObservable(r, s))) return "GAP";
        if (!s.SpecDerivedRequired) return r.TestRef.Length > 0 ? "OK" : "GAP";
        if (Split(r.TestRef, s.TestRefSeparator).Any(x => IsSpecDerived(x, s))) return "OK";
        return DerivationStands(r, s) ? "OK" : "GAP";
    }

    /// <summary>
    /// A row's state at its OWN edition (DESIGN-spec-conformance-review.md §10.2 and §10.6, PB5675, PB5822):
    /// the newest edition's, and an older row not of the chained (KEPT) kind, by <see cref="DerivedState"/>; a KEPT row's is
    /// its chain's (<see cref="ChainClosed"/>) AND its own-edition evidence: a spec-derived test-ref of its own (the LINEAGE
    /// READS audit holds it to a suite case that runs at this edition), or, for a rule no program can witness, a derivation
    /// of its own that stands (<see cref="DerivationRefusalsAt"/>, never its target's). Mirrors <c>lineage.state_of</c> in
    /// Python. <paramref name="next"/> are the next held edition's rows and their states by id.
    /// </summary>
    private static string StateAt(
        TraceabilityInventory.Row r, TraceabilityInventory.Edition edition, Schema s,
        IReadOnlyDictionary<string, (TraceabilityInventory.Row Row, string State)> next)
    {
        if (ChainOf(r, edition, s, next) is not { } chainClosed) return DerivedState(r, s);
        bool ownEvidence = Split(r.TestRef, s.TestRefSeparator).Any(x => IsSpecDerived(x, s))
            || (s.Derivation is not null && r.Derivation.Trim().Length > 0 && DerivationRefusalsAt(r, edition, s, next).Count == 0);
        return chainClosed && ownEvidence ? "OK" : "GAP";
    }

    /// <summary>Is the chain of the chained (KEPT) row <paramref name="r"/> closed at <paramref name="edition"/>: it carries
    /// into at least one rule, and every rule it carries into is OK at the next held edition with an <c>editions</c> band
    /// that names this edition? Twin of <c>lineage.chain_closed</c>.</summary>
    private static bool ChainClosed(
        TraceabilityInventory.Row r, TraceabilityInventory.Edition edition, Schema s,
        IReadOnlyDictionary<string, (TraceabilityInventory.Row Row, string State)> next) =>
        r.Next is { To.Count: > 0 } n && n.To.All(t => next.TryGetValue(t, out var target) && target.State == "OK"
            && Split(target.Row.Editions, s.EditionsSeparator).Contains(edition.Spelling, StringComparer.Ordinal));

    /// <summary>The verdict <paramref name="r"/> is judged under, as <see cref="DerivationRefusals"/> takes it (kb/Work
    /// PB5822): for a chained (KEPT) row of an older edition, whether its chain is closed; null for every other row, which
    /// is judged under a verdict of its own. Twin of <c>lineage.chain_of</c>.</summary>
    private static bool? ChainOf(
        TraceabilityInventory.Row r, TraceabilityInventory.Edition edition, Schema s,
        IReadOnlyDictionary<string, (TraceabilityInventory.Row Row, string State)> next) =>
        edition.IsNewest || r.Next?.Kind != s.ChainedKind ? null : ChainClosed(r, edition, s, next);

    /// <summary>
    /// ⛔ THE ONE PREDICATE of a derivation on a row of <paramref name="edition"/> (kb/Work PB5822): why the row's OWN
    /// derivation does not stand, judged under the verdict the row is judged under (<see cref="ChainOf"/>). Asked by
    /// <see cref="StateAt"/>, <see cref="BadDerivations"/> and the parity fixture. Twin of <c>lineage.derivation_refusals</c>.
    /// </summary>
    private static List<Refusal> DerivationRefusalsAt(
        TraceabilityInventory.Row r, TraceabilityInventory.Edition edition, Schema s,
        IReadOnlyDictionary<string, (TraceabilityInventory.Row Row, string State)> next) =>
        DerivationRefusals(r, s, ChainOf(r, edition, s, next));

    /// <summary>Every rule of <paramref name="edition"/>'s view and its state at that edition: the newest edition's by
    /// <see cref="DerivedState"/>, an older one's through its change records against the next held edition's states.</summary>
    private static Dictionary<string, (TraceabilityInventory.Row Row, string State)> StatesOf(
        TraceabilityInventory.Edition edition, Schema s)
    {
        var next = edition.NextHeld is { } year
            ? StatesOf(TraceabilityInventory.Editions.Single(e => e.Year == year), s)
            : [];
        return TraceabilityInventory.RowsOf(edition)
            .ToDictionary(r => r.RuleId, r => (r, StateAt(r, edition, s, next)), StringComparer.Ordinal);
    }

    /// <summary>
    /// Does this row carry a signed DERIVATION that stands in place of §1(c)'s test? Mirrors
    /// <c>Schema.derivation_stands</c> in Python.
    /// </summary>
    /// <remarks>
    /// ⛔ IT IS CONSULTED HERE AND ONLY HERE — after the verdict, after <c>requires</c>, after a kind's anchor
    /// and observability costs, and exactly where a spec-derived <c>test-ref</c> would have been. That ORDER is
    /// the encoding of how <c>kb/Work/PB386</c> and <c>PB280</c> Q2 coexist: a DOC row with nothing in the
    /// compiler to observe still computes GAP, derivation or no derivation, because it never reaches this line.
    /// Moving the call earlier would silently reverse an owner decision.
    /// </remarks>
    private static bool DerivationStands(TraceabilityInventory.Row r, Schema s) =>
        s.Derivation is { } d && r.Derivation.Trim().Length > 0 && DerivationRefusals(r, s).Count == 0;

    private static string DerivationAnchor(TraceabilityInventory.Row r, Schema s) =>
        s.Derivation!.AnchorTemplate.Replace("{rule-id}", r.RuleId, StringComparison.Ordinal);

    /// <summary>
    /// Why this row's derivation does NOT stand — empty when it does. The twin of
    /// <c>inventory_schema.Derivation.refusals</c>, and the six bounds the owner set on
    /// <c>kb/Work/PB386</c> written as code rather than as prose.
    /// </summary>
    /// <remarks>
    /// ⛔ ONE PREDICATE, TWO CALLERS ON EACH SIDE: <c>record_verdicts.validate</c> prints these reasons at record
    /// time and <see cref="DerivedState"/> asks only whether the list is empty. Writing the bounds twice is how a
    /// writer and a gate come to disagree about one rule.
    /// </remarks>
    /// <param name="r">the row</param>
    /// <param name="s">the schema</param>
    /// <param name="chainClosed">the verdict the row is judged under: null for a row with a verdict of its own; for a
    /// chained (KEPT) row of an older edition, whether its chain is closed (<see cref="ChainOf"/>, kb/Work PB5822)</param>
    private static List<Refusal> DerivationRefusals(TraceabilityInventory.Row r, Schema s, bool? chainClosed = null)
    {
        var bad = new List<Refusal>();
        if (s.Derivation is not { } d) return bad;
        string claimed = r.Derivation.Trim();
        if (claimed.Length == 0) return bad;

        string anchor = DerivationAnchor(r, s);
        if (!string.Equals(claimed, anchor, StringComparison.Ordinal))
        {
            bad.Add(new("not-computed-anchor",
                $"{r.RuleId}: derivation '{claimed}' is not the anchor computed from this row's rule-id "
                + $"('{anchor}') — it is derived, never chosen"));
        }

        // ⛔ REFUSAL 1 — the row demonstrably HAS an observable obligation. A derivation asserts that no
        // spec-derived test can exist; a spec-derived test on the same row refutes that outright.
        if (Split(r.TestRef, s.TestRefSeparator).Any(x => IsSpecDerived(x, s)))
        {
            bad.Add(new("has-spec-derived-test",
                $"{r.RuleId}: already carries a SPEC-DERIVED test-ref, so it has an observable obligation and "
                + "may not close on a derivation (design doc §1.1 refusal 1)"));
        }

        // ⛔ REFUSAL 2 — a derivation explains why no test can exist, never why a non-resolving verdict is fine. A chained
        // row's verdict is its chain's, so for it the refusal reads "its chain is not closed" (kb/Work PB5822).
        if (chainClosed is { } closed)
        {
            if (!closed)
            {
                bad.Add(new("verdict-does-not-resolve",
                    $"{r.RuleId}: its chain is not closed (a rule it carries into is not OK at the next held edition with "
                    + "a band that names this edition) — a derivation stands in for the row's own witness, not for its "
                    + "chain's verdict"));
            }
        }
        else if (!s.Verdicts.TryGetValue(r.Verdict, out var v) || !v.Resolves)
        {
            bad.Add(new("verdict-does-not-resolve",
                $"{r.RuleId}: verdict '{r.Verdict}' does not resolve — a derivation stands in for the covering "
                + "test, not for the verdict"));
        }

        // ⛔ REFUSAL 3 — a kind that owes a register determination must have STATED it first. A DOC row asks the
        // implementor to state a choice, and "nothing to observe" about an unstated choice is unfalsifiable
        // (kb/Work PB280 Q2); DOC-A.1-19 is admitted precisely because §7 states its determination.
        if (AnchorFor(r, s) is not null && !s.RegisterItems.Contains(r.RuleId))
        {
            bad.Add(new("determination-not-stated",
                $"{r.RuleId}: kind {r.Kind} owes a determination in docs/CONFORMANCE.md and none is filed — "
                + "nothing yet for a derivation to be about"));
        }

        string key = anchor[(anchor.IndexOf('#') + 1)..];
        if (!d.Register.TryGetValue(key, out var entry))
        {
            bad.Add(new("no-register-row",
                $"{r.RuleId}: docs/CONFORMANCE.md {d.Heading.Trim('#', ' ')} carries no row keyed '{key}'"));
            return bad;
        }
        bool signed = d.Signatures.Contains(entry.Signature);
        if (!signed)
        {
            bad.Add(new("bad-signature",
                $"{r.RuleId}: determination '{key}' is signed '{entry.Signature}', not one of "
                + $"[{string.Join(", ", d.Signatures.Order(StringComparer.Ordinal))}] — the signature records which "
                + "dated decision read it"));
        }
        if (!d.Arms.TryGetValue(entry.Arm, out var arm))
        {
            bad.Add(new("unknown-arm",
                $"{r.RuleId}: determination '{key}' names arm '{entry.Arm}', not one of "
                + string.Join('/', d.Arms.Keys.Order())));
            return bad;
        }
        // ⛔ REFUSAL 8 — an ARGUED arm signed by a signer that is not its own reader (kb/Work PB5373) stands only on an
        // UPHELD refutation: the refuter tried to write the witness the derivation says cannot exist, and failed.
        if (signed && arm.Argued && d.RefuterSigners.Contains(SignerOf(entry.Signature)))
        {
            string path = entry.Refuter.Trim();
            string? outcome = path is "" or "—" or "-" ? null
                : d.RefuterRecords(path) is { } records && records.TryGetValue(r.RuleId, out var o) ? o : null;
            if (outcome is null)
            {
                bad.Add(new("no-refuter-record",
                    $"{r.RuleId}: determination '{key}' argues arm {entry.Arm} under '{entry.Signature}', whose signer "
                    + $"needs a refuter record, and its Refuted cell '{entry.Refuter}' names no record of the rule"));
            }
            else if (outcome != "UPHELD")
            {
                bad.Add(new("refuter-not-upheld",
                    $"{r.RuleId}: determination '{key}': the refuter record in {path} reads '{outcome}', not UPHELD — "
                    + "an overturned derivation becomes a test"));
            }
        }
        var m = arm.Names.Match(entry.Names);
        if (!m.Success)
        {
            bad.Add(new("names-shape",
                $"{r.RuleId}: determination '{key}' arm {entry.Arm}: 'Names' cell '{entry.Names}' does not "
                + $"match {arm.Names}"));
            return bad;
        }

        switch (arm.Check)
        {
            case "a2-item":
                int item = int.Parse(m.Groups[1].Value);
                if (!d.Undefined.TryGetValue(item, out var covered))
                {
                    bad.Add(new("a2-no-such-item",
                        $"{r.RuleId}: determination '{key}': Annex A.2 has no item {item}"));
                }
                else if (!covered.Contains(r.RuleId))
                {
                    bad.Add(new("a2-does-not-cover",
                        $"{r.RuleId}: determination '{key}': Annex A.2 item {item} does not cover this rule — it "
                        + $"resolves to [{string.Join(", ", covered.Order())}] (design doc §1.1 refusal 4)"));
                }
                break;
            case "stated":
                break;      // the names-pattern IS the shape check for a reviewed argument
            case "rule-exists":
                string named = m.Groups[1].Value;
                if (string.Equals(named, r.RuleId, StringComparison.Ordinal))
                {
                    bad.Add(new("self-indistinguishable",
                        $"{r.RuleId}: determination '{key}': a rule cannot be indistinguishable from itself"));
                }
                else if (!s.Catalog.TryGetValue(named, out var other) || !s.Catalog.TryGetValue(r.RuleId, out var own)
                         || other.Year != own.Year)
                {
                    bad.Add(new("unknown-rule",
                        $"{r.RuleId}: determination '{key}': names '{named}', not a rule of the catalog of its own edition"));
                }
                break;
            case "quoted-in-rule":
                if (d.Undefined.Values.Any(covered => covered.Contains(r.RuleId)))
                {
                    bad.Add(new("a2-lists-rule",
                        $"{r.RuleId}: determination '{key}': Annex A.2 lists this rule, so the row keeps the undefined-A.2 "
                        + "arm (one fact, one arm)"));
                }
                else if (!s.Catalog.TryGetValue(r.RuleId, out var self))
                {
                    bad.Add(new("unknown-rule",
                        $"{r.RuleId}: determination '{key}': the rule is in no held catalog"));
                }
                else if (!Spaced(self.Text).Contains(Spaced(m.Groups[1].Value), StringComparison.Ordinal))
                {
                    bad.Add(new("quote-not-in-rule",
                        $"{r.RuleId}: determination '{key}': the quotation '{m.Groups[1].Value}' is not in the rule's text "
                        + "in its edition's catalog"));
                }
                break;
            case "register-key":
                // kb/Work PB5831: the determination the argument rests on is a row of the conformance register.
                string registerKey = m.Groups[1].Value;
                if (!s.RegisterItems.Contains(registerKey) && !s.DeterminationKeys.Contains(registerKey))
                {
                    bad.Add(new("determination-not-in-register",
                        $"{r.RuleId}: determination '{key}': names '{registerKey}', which is no row of the conformance "
                        + "register (a section 7 item or a section 3 determination)"));
                }
                break;
            case "informs":
                // kb/Work PB6012: the row only INFORMS the reader of the standard. `describes the standard's <what>:
                // "<quotation>"` (groups 1, 2) or `explains <rule-id>: "<quotation>"` (groups 3, 4); the quotation lies
                // inside the row's own catalog text, and an explained rule is another rule of the row's own edition.
                string quote = m.Groups[2].Success ? m.Groups[2].Value : m.Groups[4].Value;
                bool hasOwn = s.Catalog.TryGetValue(r.RuleId, out var ownEntry);
                if (m.Groups[3].Success)
                {
                    string explained = m.Groups[3].Value;
                    if (string.Equals(explained, r.RuleId, StringComparison.Ordinal))
                    {
                        bad.Add(new("explains-itself",
                            $"{r.RuleId}: determination '{key}': a rule cannot explain itself — `explains` names the "
                            + "requirement another rule states"));
                        break;
                    }
                    if (!s.Catalog.TryGetValue(explained, out var explainedEntry) || !hasOwn
                        || explainedEntry.Year != ownEntry.Year)
                    {
                        bad.Add(new("unknown-rule",
                            $"{r.RuleId}: determination '{key}': explains '{explained}', not a rule of the catalog of its "
                            + "own edition"));
                        break;
                    }
                }
                if (!hasOwn)
                {
                    bad.Add(new("unknown-rule",
                        $"{r.RuleId}: determination '{key}': the rule is in no held catalog"));
                }
                else if (!Spaced(ownEntry.Text).Contains(Spaced(quote), StringComparison.Ordinal))
                {
                    bad.Add(new("quote-not-in-rule",
                        $"{r.RuleId}: determination '{key}': the quotation '{quote}' is not in the rule's text in its "
                        + "edition's catalog"));
                }
                break;
            default:
                bad.Add(new("unknown-check",
                    $"{r.RuleId}: determination '{key}': arm {entry.Arm} declares check '{arm.Check}', which "
                    + "this evaluator does not implement — the schema and the gate disagree"));
                break;
        }

        return bad;
    }

    /// <summary>The signer of a signature key <c>&lt;signer&gt;: &lt;date&gt;</c>. Twin of <c>Derivation.signer_of</c>.</summary>
    private static string SignerOf(string signature) => signature.Split(':', 2)[0].Trim();

    /// <summary><paramref name="text"/> with each whitespace run as one space, the form an <c>undefined-in-rule</c>
    /// quotation is compared in. Twin of <c>inventory_schema.spaced</c>.</summary>
    private static string Spaced(string text) =>
        string.Join(' ', text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));

    /// <summary>Every live row of <paramref name="edition"/> whose <c>derivation</c> claim does not stand — the gate over
    /// §1.1 — each judged at its own edition by the one predicate (<see cref="DerivationRefusalsAt"/>, kb/Work PB5822):
    /// <paramref name="next"/> are the next held edition's rows and states (empty for the newest).</summary>
    private static List<string> BadDerivations(
        IEnumerable<TraceabilityInventory.Row> rows, TraceabilityInventory.Edition edition, Schema s,
        IReadOnlyDictionary<string, (TraceabilityInventory.Row Row, string State)> next) =>
        [.. rows.Where(r => r.Derivation.Trim().Length > 0)
                .SelectMany(r => DerivationRefusalsAt(r, edition, s, next)).Select(x => $"[{x.Code}] {x.Message}")];

    /// <summary>The next held edition's rows and their states for <paramref name="edition"/>'s chains (empty for the
    /// newest), computed once per call by <see cref="StatesOf"/>.</summary>
    private static IReadOnlyDictionary<string, (TraceabilityInventory.Row Row, string State)> NextStates(
        TraceabilityInventory.Edition edition, Schema s) =>
        edition.NextHeld is { } year
            ? StatesOf(TraceabilityInventory.Editions.Single(e => e.Year == year), s)
            : new Dictionary<string, (TraceabilityInventory.Row Row, string State)>(StringComparer.Ordinal);

    /// <summary>
    /// The register anchor this row's KIND obliges, COMPUTED from the row's own rule-id — or <c>null</c> when the
    /// kind declares no rule. Mirrors <c>Schema.anchor_for</c> in Python.
    /// </summary>
    /// <remarks>
    /// ⛔ Written ONCE on this side and read by <see cref="DerivedState"/> and <see cref="MisanchoredRows"/>, so
    /// the two cannot disagree about what a row's anchor is. The anchor being a FUNCTION of the row is the whole
    /// mechanism: a determination cannot be filed under the wrong item the way <c>kb/Work/A11</c> recorded — the
    /// §2023:15.3.3.2 fractional-seconds determination sat under item 87, whose obligation is FORMATTED-CURRENT-DATE's
    /// accuracy, because the NUMBER was inherited and never re-derived.
    /// </remarks>
    private static string? AnchorFor(TraceabilityInventory.Row r, Schema s) =>
        s.Kinds.TryGetValue(r.Kind, out var k) && k.AnchorTemplate.Length > 0
            ? k.AnchorTemplate.Replace("{rule-id}", r.RuleId, StringComparison.Ordinal)
            : null;

    private static bool IsAnchored(TraceabilityInventory.Row r, Schema s) =>
        AnchorFor(r, s) is { } anchor
        && Split(r.CodeLocation, s.CodeLocationSeparator).Contains(anchor, StringComparer.Ordinal);

    /// <summary>
    /// Does this row OWE the anchor <see cref="AnchorFor"/> computes — i.e. is there a determination to point
    /// at? Mirrors <c>Schema.anchor_obliged</c> in Python.
    /// </summary>
    /// <remarks>
    /// <para>
    /// CONFORMS, PARTIAL and DIVERGES each assert something about what the register says, so each owes its own §7
    /// row unconditionally.
    /// </para>
    /// <para>
    /// ⛔ THE EXEMPTION IS KEYED ON "HAS A §7 ROW", NOT ON THE VERDICT (kb/Work PB280 Q1).
    /// DOCUMENTED-NON-SUPPORT has two grounds on a DOC row and they differ exactly here. An item an A.4 module
    /// WITHDREW — the conditioning facility is not implemented, so A.1's preamble makes it "not required if the
    /// optional or processor-dependent feature is not implemented" — has no §7 row, and nothing to anchor. An
    /// OPTIONAL element §7 records as "Not provided." HAS one, because stating the non-provision IS the
    /// determination, and owes its anchor exactly as CONFORMS does. Keyed on the verdict, those rows would be
    /// excused their own determination and the register audit would stop holding their witness in agreement with
    /// §7's <c>Pinned by</c> — silently, at the moment the witness landed. <c>anchor-exempt-verdicts</c>
    /// therefore names the verdicts that MAY be exempt, and the register decides.
    /// </para>
    /// </remarks>
    private static bool AnchorObliged(TraceabilityInventory.Row r, Schema s) =>
        AnchorFor(r, s) is not null
        && s.Kinds.TryGetValue(r.Kind, out var k)
        && (!k.AnchorExemptVerdicts.Contains(r.Verdict, StringComparer.Ordinal)
            || s.RegisterItems.Contains(r.RuleId));

    /// <summary>
    /// Does this row name a site in the compiler through which a program could observe the determination?
    /// </summary>
    /// <remarks>
    /// The predicate is the row's OWN <c>code-location</c> list read through its kind's
    /// <c>implementation-pattern</c> — the greenfield <c>src/WiseOwl.Cobol.*</c> predicate
    /// <c>scripts/spec/audit_annex_a1.py</c>'s source sweep already applies. A PATH is falsifiable by an
    /// independent reader who goes looking for the code; an opinion is not. A kind that declares no pattern is
    /// vacuously observable, so adding a kind never tightens an existing one.
    /// </remarks>
    private static bool IsObservable(TraceabilityInventory.Row r, Schema s)
    {
        if (!s.Kinds.TryGetValue(r.Kind, out var k) || k.Implementation is null) return true;
        string? anchor = AnchorFor(r, s);
        return Split(r.CodeLocation, s.CodeLocationSeparator)
            .Any(x => !string.Equals(x, anchor, StringComparison.Ordinal) && k.Implementation.IsMatch(x));
    }

    /// <summary>
    /// A row whose KIND obliges a register anchor and whose locations do not carry the anchor its own rule-id
    /// computes — either none at all, or, the <c>kb/Work/A11</c> shape, the anchor of a DIFFERENT item.
    /// </summary>
    private static List<string> MisanchoredRows(IEnumerable<TraceabilityInventory.Row> rows, Schema s) =>
        [.. from r in rows
            where (r.Verdict.Length > 0 || r.CodeLocation.Length > 0)
                  && AnchorObliged(r, s) && !IsAnchored(r, s)
            select $"{r.RuleId}: kind {r.Kind} requires the computed register anchor '{AnchorFor(r, s)}' among "
                   + $"its code-location(s) [{r.CodeLocation}] — the anchor is derived from the rule-id, never "
                   + "chosen, so a determination filed under another item cannot be spelled"];

    /// <summary>
    /// Any <c>code-location</c> naming a file whose fragments are a NAMED ANCHOR SPACE, with a fragment outside
    /// that space — or with no fragment at all.
    /// </summary>
    /// <remarks>
    /// ⛔ This is the check that turns <c>docs/CONFORMANCE.md#7</c> red. The resolver below satisfies a (citation-audit: example)
    /// <c>#Symbol</c> by a word search over the file body: exact for a C# identifier, worthless for a number —
    /// <c>#7</c> matches the digit 7 anywhere in a 790-line document, and five live rows were <c>state: OK</c> on
    /// that basis. A BARE citation of an anchored file is the same defect one step weaker, resolving on
    /// <c>File.Exists</c> alone, so it is a violation too; three more live rows were doing it.
    /// </remarks>
    private static List<string> BadAnchorFragments(IEnumerable<TraceabilityInventory.Row> rows, Schema s) =>
        [.. from r in rows
            where r.CodeLocation.Length > 0
            from loc in Split(r.CodeLocation, s.CodeLocationSeparator)
            let parts = loc.Split('#', 2)
            where s.AnchoredFiles.ContainsKey(parts[0])
            let rx = s.AnchoredFiles[parts[0]]
            where parts.Length == 1 || !rx.IsMatch(parts[1])
            select $"{r.RuleId}: code-location '{loc}' — '{parts[0]}' is an anchored file, so its fragment must "
                   + $"match {rx} ({(parts.Length == 1 ? "there is no fragment at all" : $"got '{parts[1]}'")})"];

    private static List<string> BadVerdicts(IEnumerable<TraceabilityInventory.Row> rows, Schema s) =>
        [.. rows.Where(r => r.Verdict.Length > 0 && !s.Verdicts.ContainsKey(r.Verdict))
                .Select(r => $"{r.RuleId}: verdict '{r.Verdict}' is not in the schema vocabulary")];

    private static List<string> BadStates(IEnumerable<Judged> judged, Schema s) =>
        [.. judged.Where(j => j.State != DerivedState(j.Row, s))
                  .Select(j => $"{j.Row.RuleId}: the Python view computes '{j.State}' but this engine derives "
                               + $"'{DerivedState(j.Row, s)}' from verdict '{j.Row.Verdict}'")];

    private static List<string> MissingEvidence(IEnumerable<TraceabilityInventory.Row> rows, Schema s) =>
        [.. from r in rows
            where s.Verdicts.TryGetValue(r.Verdict, out _)
            let v = s.Verdicts[r.Verdict]
            from f in v.Requires
            where r.Field(f).Length == 0
            select $"{r.RuleId}: verdict {r.Verdict} requires a non-empty '{f}'"];

    /// <summary>
    /// Is this one ref an acceptable BASIS for closing a row — spec-derived, not a differential?
    /// </summary>
    /// <remarks>
    /// Two ways to fail. The FORM can be inherently differential (a NIST CCVS golden, a characterization
    /// snapshot). Or the form can be spec-derived-capable while the specific test is not: an xUnit test named
    /// <c>*_MatchesLegacy</c> says in its own name that its expected value came from the former legacy engine, which
    /// CLAUDE.md rule 1 forbids as authority. Keying on the repo's own naming convention is narrow, but it is
    /// exact where it applies, and it fails LOUDLY rather than quietly accepting a differential as coverage.
    /// </remarks>
    private static bool IsSpecDerived(string reference, Schema s)
    {
        int colon = reference.IndexOf(':');
        string scheme = colon < 0 ? reference : reference[..colon];
        if (!s.TestRefForms.TryGetValue(scheme, out var form) || !form.SpecDerived) return false;
        string body = colon < 0 ? "" : reference[(colon + 1)..].Trim();
        string method = body[(body.LastIndexOf('.') + 1)..];
        return !s.DisqualifyingMethods.Any(rx => rx.IsMatch(method));
    }

    /// <summary>
    /// A row that is CLOSED (state OK) but rests only on differential evidence. <see cref="DerivedState"/> already
    /// refuses to close such a row, so in a healthy tree this is unreachable — it is kept as a named, independent
    /// assertion of the RULE, so that a future bug in the derivation cannot quietly close rows on NIST goldens.
    /// </summary>
    private static List<string> DifferentialOnlyCoverage(IEnumerable<Judged> judged, Schema s)
    {
        if (!s.SpecDerivedRequired) return [];
        // ⚠ A row closed on a signed DERIVATION is not "covered by a differential" — it is covered by
        // nothing, on purpose, because §1.1 says no test can exist for it. Excluding it here is the SECOND ARM
        // of the same rule `DerivedState` implements, and forgetting it would have turned every PB386 closure
        // red under a check about NIST goldens (`feedback_two_arm_dispatch`). `DerivationStands` is the same
        // predicate, so the two arms cannot come to disagree.
        return [.. from j in judged
                   where j.State == "OK"   // the Python view closed it
                   let r = j.Row
                   let refs = Split(r.TestRef, s.TestRefSeparator)
                   where !refs.Any(x => IsSpecDerived(x, s)) && !DerivationStands(r, s)
                   select $"{r.RuleId}: state OK but covered ONLY by non-spec-derived test(s) "
                          + $"[{string.Join(", ", refs)}] — a differential cannot close a row (design doc §1c)"];
    }

    private static List<string> BadEditions(IEnumerable<TraceabilityInventory.Row> rows, Schema s) =>
        [.. from r in rows
            let error = EditionsError(r.Editions, r.RuleId, s)
            where error is not null
            select $"{r.RuleId}: {error}"];

    /// <summary>
    /// Why an <c>editions</c> field is not legal for rule <paramref name="ruleId"/>, or <see langword="null"/>: the C#
    /// twin of <c>inventory_schema.Schema.editions_error</c>, read from the same schema entry
    /// (DESIGN-conformance-suite.md section 3.5, §6 step 0). Legal is exactly the editions it names, each once, in the schema's
    /// ascending order, joined by its separator with no spaces; non-empty when the schema's <c>required</c> says
    /// so, and a run of the editions with no gap that ends at the rule's end when <c>band.contiguous</c> says so: the
    /// last edition, or the edition the id is qualified with when <c>band.ends-at-qualifier</c> says so (kb/Work PB3173).
    /// </summary>
    private static string? EditionsError(string value, string ruleId, Schema s)
    {
        if (RuleIdError(ruleId, s) is { } idError) return idError;
        if (value.Length == 0)
            return s.EditionsRequired
                ? "editions is empty — every row names the editions its rule exists at, decided from the "
                  + "standard (kb/Work PB3173; DESIGN-conformance-suite.md §6 step 0)"
                : null;
        string[] given = Split(value, s.EditionsSeparator);
        string[] unknown = [.. given.Where(e => !s.Editions.Contains(e))];
        if (unknown.Length > 0)
            return $"editions names '{string.Join("', '", unknown)}', not one of {string.Join('/', s.Editions)}";
        string[] repeated = [.. s.Editions.Where(e => given.Count(g => g == e) > 1)];
        if (repeated.Length > 0)
            return $"editions names '{string.Join("', '", repeated)}' more than once";
        string spelled = string.Join(s.EditionsSeparator, s.Editions.Where(given.Contains));
        if (value != spelled)
            return $"editions '{value}' is not the one spelling — write '{spelled}' (ascending, "
                   + $"'{s.EditionsSeparator}'-separated, no spaces: DESIGN-conformance-suite.md §6 step 0)";
        if (!s.BandContiguous) return null;
        string first = given[0], end = BandEnd(ruleId, s);
        int from = Array.IndexOf(s.Editions, first), to = Array.IndexOf(s.Editions, end);
        if (from > to) return $"editions '{value}' starts after {end}, where the band of {ruleId} ends";
        string run = string.Join(s.EditionsSeparator, s.Editions[from..(to + 1)]);
        return value == run
            ? null
            : $"editions '{value}' is not a run through {end} — a rule of {end} exists from its "
              + $"introducing edition through {end} with no gap: write '{run}' if {first} introduced it "
              + "(kb/Work PB3173)";
    }

    /// <summary>
    /// The edition a rule id is qualified with (<c>GR-A.2.5.3-4@2002</c> is <c>2002</c>), or <see langword="null"/>: the
    /// twin of <c>Schema.qualifier_of</c>.
    /// </summary>
    private static string? QualifierOf(string ruleId, Schema s)
    {
        int at = ruleId.LastIndexOf(s.QualifierSeparator, StringComparison.Ordinal);
        return at > 0 ? ruleId[(at + s.QualifierSeparator.Length)..] : null;
    }

    /// <summary>The twin of <c>Schema.rule_id_error</c>: a qualifier is one of the schema's qualifier editions, once.</summary>
    private static string? RuleIdError(string ruleId, Schema s)
    {
        if (!ruleId.Contains(s.QualifierSeparator, StringComparison.Ordinal)) return null;
        int at = ruleId.LastIndexOf(s.QualifierSeparator, StringComparison.Ordinal);
        string baseId = ruleId[..at], qualifier = ruleId[(at + s.QualifierSeparator.Length)..];
        if (baseId.Length == 0 || baseId.Contains(s.QualifierSeparator, StringComparison.Ordinal))
            return $"rule id '{ruleId}' holds more than one '{s.QualifierSeparator}' qualifier or none of the id";
        return s.QualifierEditions.Contains(qualifier)
            ? null
            : $"rule id '{ruleId}' is qualified with '{qualifier}': a qualifier names the held older text that "
              + $"prints a rule the {s.Editions[^1]} text lacks, one of {string.Join(", ", s.QualifierEditions)}";
    }

    /// <summary>The twin of <c>Schema.band_end</c>: the rule's qualifier, or the newest edition.</summary>
    private static string BandEnd(string ruleId, Schema s) =>
        (s.BandEndsAtQualifier ? QualifierOf(ruleId, s) : null) ?? s.Editions[^1];

    /// <summary>The function section a clause 15 rule's section lies in: <c>15.7.3</c> → <c>15.7</c>, never
    /// <c>15.70</c>'s.</summary>
    private static readonly Regex FunctionSectionOf = new(@"^(15\.\d+)(?:\.|$)", RegexOptions.Compiled);

    /// <summary>
    /// The rows whose <c>facility</c> (DESIGN-conformance-suite.md section 3.5) names nothing the registers
    /// hold, or whose band lies outside its window: a row exists at an edition its facility does not. The window of
    /// <c>function:ABS</c> is the compiler's own, <see cref="IntrinsicSig.IntroducedIn"/> (the COBOL1502 window), so a rule
    /// of a function that exists from 2014 cannot start at 2002 (kb/Work PB3173: nine rows, ABS's at 2002 and
    /// TEST-NUMVAL's at 85 among them). A band that starts LATER than the window is a reading of the rule's 2023
    /// wording and is not refused here, but <see cref="LateFunctionBands"/> refuses one that starts after an earlier edition
    /// states the rule word for word (docs/VERSION_TEST_MATRIX_DESIGN.md P2.9, kb/Work PB3321).
    /// </summary>
    /// <param name="rows">the inventory rows</param>
    /// <param name="s">the schema, for the editions' separator</param>
    /// <param name="windowOf">facility name → the editions it exists at, or null when no register holds it</param>
    private static List<string> FacilityProblems(
        IEnumerable<TraceabilityInventory.Row> rows, Schema s, Func<string, string[]?> windowOf)
    {
        var bad = new List<string>();
        foreach (var r in rows.Where(r => r.Facility.Length > 0))
        {
            if (windowOf(r.Facility) is not { } window)
            {
                bad.Add($"{r.RuleId}: facility '{r.Facility}' names nothing the registers hold");
                continue;
            }
            string[] outside = [.. Split(r.Editions, s.EditionsSeparator).Where(e => !window.Contains(e))];
            if (outside.Length > 0)
                bad.Add($"{r.RuleId}: editions '{r.Editions}' exist at {string.Join(',', outside)}, where {r.Facility} does not "
                        + $"(its window is {string.Join(',', window)}): the row's band or the facility's window is wrong");
        }
        return bad;
    }

    /// <summary>A clause 15 rule's id: <c>AR-15.22.3-1</c> → rule 1 of clause 15.22.3; its function section is <c>15.22</c>.</summary>
    private static readonly Regex FunctionRuleId = new(@"^(?:AR|RV|SR|GR)-15\.\d+\.\d+-(\d+)$", RegexOptions.Compiled);

    /// <summary>
    /// The rows of a clause 15 function whose band STARTS after an edition that states the rule word for word: the
    /// rule's sentence in <c>specs/ISO_COBOL_2023.md</c> occurs, compared on words, in the same function's text of an
    /// earlier edition at or after the function's window (kb/Work PB3321: <c>BYTE-LENGTH</c>'s DEPENDING rule is
    /// §2002:15.12.3 RV2 and its band began at 2014). A rule's band starts at the first edition whose own text states its
    /// obligation (docs/VERSION_TEST_MATRIX_DESIGN.md P2.9); a verbatim statement is the one case a test can see, and a
    /// rule an earlier edition states in other words stays the adjudicator's reading.
    /// </summary>
    /// <param name="rows">the inventory rows</param>
    /// <param name="s">the schema, for the editions' order and separator</param>
    /// <param name="functionOfSection">clause 15 function section → function name</param>
    /// <param name="introducedIn">function name → its introducing edition</param>
    /// <param name="ruleText">(section, printed rule number) → the rule's sentence in the 2023 text, or null</param>
    /// <param name="functionText">(edition, function name) → the function's whole clause in that edition, or null</param>
    /// <param name="scanned">how many late-starting rows were compared</param>
    private static List<string> LateFunctionBands(
        IEnumerable<TraceabilityInventory.Row> rows, Schema s, IReadOnlyDictionary<string, string> functionOfSection,
        Func<string, int> introducedIn, Func<string, int, string?> ruleText, Func<string, string, string?> functionText,
        out int scanned)
    {
        var bad = new List<string>();
        scanned = 0;
        foreach (var r in rows)
        {
            if (r.Editions.Length == 0 || FunctionSectionOf.Match(r.Section) is not { Success: true } m
                || FunctionRuleId.Match(r.RuleId) is not { Success: true } id
                || !functionOfSection.TryGetValue(m.Groups[1].Value, out string? name))
                continue;
            string[] bands = Split(r.Editions, s.EditionsSeparator);
            int start = Array.IndexOf(s.Editions, bands[0]);
            int window = Array.IndexOf(s.Editions, introducedIn(name).ToString(CultureInfo.InvariantCulture));
            if (start <= window || ruleText(r.Section, int.Parse(id.Groups[1].Value, CultureInfo.InvariantCulture)) is not { } rule)
                continue;
            scanned++;
            string words = SpecClauseText.Norm(rule);
            for (int e = Math.Max(window, 0); e < start; e++)
            {
                if (functionText(s.Editions[e], name) is { } earlier && earlier.Contains(words, StringComparison.Ordinal))
                {
                    bad.Add($"{r.RuleId}: editions '{r.Editions}' starts at {bands[0]}, but the {name} function's {s.Editions[e]} "
                            + $"text states the rule word for word — write the band from {s.Editions[e]} "
                            + "(docs/VERSION_TEST_MATRIX_DESIGN.md P2.9; kb/Work PB3321)");
                    break;
                }
            }
        }
        return bad;
    }

    /// <summary>A function's whole clause in an edition's transcription, normalized to words: from its <c>15.n NAME function</c>
    /// heading to the next function's, or null when the edition has no such clause. The 2002 and 2014 files head a function at
    /// level 4 and keep the clause's rules numbered under it.</summary>
    private static string? FunctionClauseWords(string[] lines, string name)
    {
        var heading = new Regex(@"^#{3,4} 15\.\d+ " + Regex.Escape(name) + @" function\s*$", RegexOptions.IgnoreCase);
        var anyFunction = new Regex(@"^#{3,4} 15\.\d+ [A-Z0-9-]+ function\s*$");
        int from = Array.FindIndex(lines, l => heading.IsMatch(l));
        if (from < 0)
            return null;
        int to = Array.FindIndex(lines, from + 1, l => anyFunction.IsMatch(l));
        return SpecClauseText.Norm(string.Join('\n', lines[from..(to < 0 ? lines.Length : to)]));
    }

    /// <summary>A row that names the screen-handling module, Annex A.4.2 (ACCEPT and DISPLAY screen handling), in its notes.
    /// A module's rows are the rows whose adjudication says they hang off it.</summary>
    private static readonly Regex ScreenModuleNote = new(@"\bA\.4\.2\b", RegexOptions.Compiled);

    /// <summary>
    /// The DOCUMENTED-NON-SUPPORT rows of the screen-handling module (Annex A.4.2) whose band STARTS before the module's
    /// facility exists: the edition <see cref="ReservedWords"/> first reserves SCREEN at, which the standard's own text
    /// ties to the SCREEN SECTION (§2002:F.2 item 1). No rule of the screen section, the screen description entry or the
    /// ACCEPT/DISPLAY/SET screen statements exists at an edition without the facility, so a per-edition suite built from
    /// such a band would include a rule no source of that edition can write.
    /// A CONFORMS row that names A.4.2 states a rule shared with data and report items and is not the module's.
    /// </summary>
    /// <param name="rows">the inventory rows</param>
    /// <param name="s">the schema, for the editions' order and separator</param>
    /// <param name="introducedIn">the edition the screen facility exists from, in the schema's spelling</param>
    private static List<string> EarlyScreenModuleBands(
        IEnumerable<TraceabilityInventory.Row> rows, Schema s, string introducedIn)
    {
        int w = Array.IndexOf(s.Editions, introducedIn);
        if (w < 0)
            return [$"the screen facility is introduced at '{introducedIn}', which is not an edition of the schema"];
        return [.. from r in rows
                   where r.Verdict == "DOCUMENTED-NON-SUPPORT" && r.Editions.Length > 0 && ScreenModuleNote.IsMatch(r.Notes)
                   let first = Split(r.Editions, s.EditionsSeparator)[0]
                   where Array.IndexOf(s.Editions, first) < w
                   select $"{r.RuleId}: editions '{r.Editions}' starts at {first}, but the screen facility (Annex A.4.2) "
                          + $"exists from {introducedIn} — write the band from {introducedIn} (kb/Work PB3319)"];
    }

    /// <summary>
    /// The CODE of a NON-C# file, for symbol resolution (<see cref="SymbolResolves"/>): a grammar file's text with
    /// its <c>//</c> and <c>/* */</c> comments removed; any other file's whole text. Parsed once per file per
    /// process. A C# file has no code TEXT: its symbols are its declarations (<see cref="CSharpSymbolsOf"/>).
    /// </summary>
    private static readonly ConcurrentDictionary<string, string> CodeTexts = new(StringComparer.OrdinalIgnoreCase);

    private static readonly Regex GrammarComments =
        new(@"/\*.*?\*/|//[^\n]*", RegexOptions.Compiled | RegexOptions.Singleline);

    private static string CodeText(string file) => CodeTexts.GetOrAdd(file, f =>
    {
        string body = File.ReadAllText(f);
        return Path.GetExtension(f).ToLowerInvariant() switch
        {
            ".cs" => throw new InvalidOperationException($"{f}: a C# file's symbols are its declarations (CSharpSymbolsOf), not its text"),
            ".g4" => GrammarComments.Replace(body, " "),
            _ => body,
        };
    });

    /// <summary>
    /// What a C# file holds, for symbol resolution: <see cref="Code"/> is its tokens (so a comment, a doc comment
    /// and a disabled region are not code, but a string literal is — a construct id or a diagnostic code is
    /// legitimately anchored in the string that carries it), and <see cref="Paths"/> is every DECLARED name of a
    /// type, namespace or member (method, constructor, property, indexer, event, field, enum member, delegate,
    /// local function, record-positional parameter) in every suffix of its qualified path —
    /// <c>N.Live.Run</c> is <c>Run</c>, <c>Live.Run</c> and <c>N.Live.Run</c>. Built once per file
    /// per process.
    /// </summary>
    private sealed record CSharpSymbols(string Code, HashSet<string> Paths);

    private static readonly ConcurrentDictionary<string, CSharpSymbols> CSharpSymbolTable = new(StringComparer.OrdinalIgnoreCase);

    private static CSharpSymbols CSharpSymbolsOf(string file) => CSharpSymbolTable.GetOrAdd(file, f =>
    {
        SyntaxNode root = CSharpSyntaxTree.ParseText(File.ReadAllText(f)).GetRoot();
        var paths = new HashSet<string>(StringComparer.Ordinal);
        Declare(root, []);
        return new CSharpSymbols(string.Join(' ', root.DescendantTokens().Select(t => t.Text)), paths);

        void Declare(SyntaxNode node, List<string> scope)
        {
            IEnumerable<string> own = DeclaredNames(node);
            List<string> inner = scope;
            foreach (string name in own)
            {
                var path = new List<string>(scope) { name };
                for (int i = 0; i < path.Count; i++)
                    paths.Add(string.Join('.', path.Skip(i)));
            }
            if (node is BaseTypeDeclarationSyntax || node is BaseNamespaceDeclarationSyntax)
                inner = [.. scope, .. own];
            foreach (SyntaxNode child in node.ChildNodes())
                Declare(child, inner);
        }
    });

    /// <summary>The names <paramref name="node"/> itself declares (a dotted namespace name is its segments).</summary>
    private static IEnumerable<string> DeclaredNames(SyntaxNode node) => node switch
    {
        BaseNamespaceDeclarationSyntax ns => ns.Name.ToString().Split('.'),
        BaseTypeDeclarationSyntax t => [t.Identifier.Text],
        DelegateDeclarationSyntax d => [d.Identifier.Text],
        MethodDeclarationSyntax m => [m.Identifier.Text],
        ConstructorDeclarationSyntax c => [c.Identifier.Text],
        PropertyDeclarationSyntax p => [p.Identifier.Text],
        IndexerDeclarationSyntax => ["this"],
        EventDeclarationSyntax e => [e.Identifier.Text],
        EnumMemberDeclarationSyntax em => [em.Identifier.Text],
        LocalFunctionStatementSyntax lf => [lf.Identifier.Text],
        VariableDeclaratorSyntax { Parent.Parent: BaseFieldDeclarationSyntax } v => [v.Identifier.Text],
        ParameterSyntax { Parent.Parent: RecordDeclarationSyntax } rp => [rp.Identifier.Text],
        _ => [],
    };

    /// <summary>
    /// ⛔ THE ONE PREDICATE for "this <c>#Symbol</c> still exists in that file", asked of a row's
    /// <c>code-location</c> and of a <c>path#Symbol</c> spelling in its <c>notes</c> alike. A symbol, not a line
    /// number: it survives every edit that does not delete the thing it names, which is the only event this gate
    /// should go red for. In a C# file a SIMPLE name must be in the file's CODE (<see cref="CSharpSymbols.Code"/>: its
    /// tokens, so a string literal that anchors a construct id counts, and a reference counts because the citing row
    /// names the file that USES it) and not merely in a comment, a doc comment or a disabled region (a word search over the whole body would resolve <c>FileRegistry.cs#ReadLockGovern</c> on a CONFORMS
    /// row for as long as a comment narrated the method's removal). A DOTTED name is a QUALIFIED NAME —
    /// <c>PictureAnalyzer.Analyze</c> is the member <c>Analyze</c> OF <c>PictureAnalyzer</c>, DECLARED in this file
    /// (<see cref="CSharpSymbols.Paths"/>), not two identifiers somewhere in it (a member of ANOTHER
    /// type does not resolve it). In any other file the symbol is a literal anchor (<c>DOC-A.1-19</c>) found in its code
    /// (<see cref="CodeText"/>) and stays whole.
    /// </summary>
    private static bool SymbolResolves(string file, string symbol)
    {
        if (!Path.GetExtension(file).Equals(".cs", StringComparison.OrdinalIgnoreCase))
            return Regex.IsMatch(CodeText(file), WholeWord(symbol));
        CSharpSymbols declared = CSharpSymbolsOf(file);
        return symbol.Contains('.')
            ? declared.Paths.Contains(symbol)
            : Regex.IsMatch(declared.Code, WholeWord(symbol));
    }

    /// <summary>The pattern for <paramref name="name"/> as a whole identifier: no identifier character on either side.</summary>
    private static string WholeWord(string name) => $@"(?<![A-Za-z0-9_]){Regex.Escape(name)}(?![A-Za-z0-9_])";

    /// <summary>The file kinds that are DOCUMENTS (<c>tests/doc-facts/inventory-anchor-kinds.json</c>): an anchor into one
    /// (<c>docs/CONFORMANCE.md#DOC-A.1-n</c>, today) is resolved by <c>scripts/docchecks/inventory.py</c>, because no compiler (citation-audit: example)
    /// test opens a Markdown file. An anchor into any other file is resolved here.</summary>
    private static readonly Lazy<string[]> DocumentKinds = new(() =>
        [.. DocFacts.Load("inventory-anchor-kinds.json").GetProperty("documentKinds").EnumerateArray().Select(e => e.GetString()!)]);

    private static bool ResolvedHere(string file) =>
        !DocumentKinds.Value.Contains(Path.GetExtension(file), StringComparer.OrdinalIgnoreCase);

    private static List<string> UnresolvedCodeLocations(IEnumerable<TraceabilityInventory.Row> rows, Schema s, string root)
    {
        var bad = new List<string>();
        foreach (var r in rows.Where(r => r.CodeLocation.Length > 0))
        {
            foreach (string loc in Split(r.CodeLocation, s.CodeLocationSeparator))
            {
                if (!s.CodeLocationPattern.IsMatch(loc))
                {
                    bad.Add($"{r.RuleId}: code-location '{loc}' is not '<repo-relative-path>[#Symbol]'");
                    continue;
                }

                string[] parts = loc.Split('#', 2);
                string file = Path.Combine(root, parts[0].Replace('/', Path.DirectorySeparatorChar));
                // A DOCUMENT's location, its file included, is docchecks/inventory.py's to resolve: the conformance
                // statement is a rendered view whose file a fresh checkout lacks, and its sources are
                // Markdown no compiler test opens.
                if (!ResolvedHere(file)) continue;
                if (!File.Exists(file))
                {
                    bad.Add($"{r.RuleId}: code-location '{loc}' — no such file");
                    continue;
                }
                if (parts.Length == 1) continue;

                if (!SymbolResolves(file, parts[1]))
                    bad.Add($"{r.RuleId}: code-location '{loc}' — '{parts[1]}' is no longer in that file's code");
            }
        }
        return bad;
    }

    /// <summary>A <c>&lt;repo-relative-path&gt;#&lt;Symbol&gt;</c> spelling inside a row's prose — the form a code-location is written in.</summary>
    private static readonly Regex NotesLocation = new(
        @"(?<![A-Za-z0-9_./-])((?:[A-Za-z0-9_.-]+/)+[A-Za-z0-9_.-]+\.[A-Za-z0-9]+)#([A-Za-z0-9_.<>-]+)",
        RegexOptions.Compiled);

    /// <summary>A row's <c>notes</c> without the retired-witness marks the writer appended — its PROSE.</summary>
    private static string ProseOf(string notes, Schema s)
    {
        int at = notes.IndexOf(s.RetiredWitnessMark, StringComparison.Ordinal);
        return at < 0 ? notes : notes[..at];
    }

    /// <summary>
    /// Every <c>path#Symbol</c> spelling in a row's PROSE that does not resolve. The writer
    /// appends a retired witness to the notes behind a mark (<see cref="ProseOf"/>), and that history may name a
    /// symbol that is gone; the prose above it is what a reader takes for the present state of the code.
    /// </summary>
    private static List<string> UnresolvedNotesLocations(IEnumerable<TraceabilityInventory.Row> rows, Schema s, string root)
    {
        var bad = new List<string>();
        foreach (var r in rows.Where(r => r.Notes.Length > 0))
        {
            var spellings = NotesLocation.Matches(ProseOf(r.Notes, s))
                .Select(m => (Path: m.Groups[1].Value, Symbol: m.Groups[2].Value.TrimEnd('.', '-')))
                .Distinct();
            foreach ((string path, string symbol) in spellings)
            {
                string file = Path.Combine(root, path.Replace('/', Path.DirectorySeparatorChar));
                if (!ResolvedHere(file))
                    continue;   // a document's location is docchecks/inventory.py's (see UnresolvedCodeLocations)
                if (!File.Exists(file))
                    bad.Add($"{r.RuleId}: notes cite '{path}#{symbol}' — no such file");
                else if (!SymbolResolves(file, symbol))
                    bad.Add($"{r.RuleId}: notes cite '{path}#{symbol}' — '{symbol}' is no longer in that file's code "
                            + "(rewrite the sentence, or retire the witness so the history sits behind a retired-witness mark)");
            }
        }
        return bad;
    }

    /// <summary>A grammar-rule witness a retirement mark records: <c>retired-witness: &lt;path&gt;.g4#&lt;rule&gt;</c>.</summary>
    private static Regex RetiredGrammarWitness(Schema s) =>
        new(Regex.Escape(s.RetiredWitnessMark) + @"\s*\S+\.g4#([A-Za-z][A-Za-z0-9_]*)", RegexOptions.CultureInvariant);

    /// <summary>
    /// Every row whose PROSE names a grammar rule that some row's retirement mark records as retired and that
    /// no grammar file declares any more. The writer's side of this rule is per ROW: retiring a
    /// witness obliges the prose of the row that CITED it, and a grammar restructure that deletes a rule retires
    /// the witnesses of the rows that cited the rule and nothing else, so another row's prose that described the
    /// mechanism through the same rule kept naming it — ten rows named the three per-statement phrase rules
    /// kb/Work PB3830 deleted. A mark is the record of what is gone, so the sweep needs no list of its own: a rule
    /// name any mark retires and no grammar file mentions in code (<paramref name="grammarCode"/>, comments
    /// stripped) is dead, and a row's prose (<see cref="ProseOf"/>) may not name it. A name a mark retires that a
    /// grammar file still has (the rule MOVED to another file) is live and exempt.
    /// </summary>
    private static List<string> RetiredGrammarRulesNamedInProse(IEnumerable<TraceabilityInventory.Row> rows, Schema s, IReadOnlyList<string> grammarCode)
    {
        var all = rows as IReadOnlyCollection<TraceabilityInventory.Row> ?? [.. rows];
        Regex witness = RetiredGrammarWitness(s);
        var gone = all.SelectMany(r => witness.Matches(r.Notes).Select(m => m.Groups[1].Value))
            .Where(rule => !grammarCode.Any(code => Regex.IsMatch(code, WholeWord(rule))))
            .ToHashSet(StringComparer.Ordinal);
        var bad = new List<string>();
        if (gone.Count == 0) return bad;
        var named = new Regex($@"(?<![A-Za-z0-9_])({string.Join('|', gone.Select(Regex.Escape))})(?![A-Za-z0-9_])", RegexOptions.CultureInvariant);
        foreach (var r in all.Where(r => r.Notes.Length > 0))
            foreach (string rule in named.Matches(ProseOf(r.Notes, s)).Select(m => m.Groups[1].Value).Distinct())
                bad.Add($"{r.RuleId}: notes name the grammar rule '{rule}', which a retired-witness mark records as deleted "
                        + "(restate the sentence for the mechanism that exists now and leave the dead name to the mark; "
                        + "when the row is changed through record_verdicts.py, restate its whole notes)");
        return bad;
    }

    private static List<string> UnresolvedTestRefs(IEnumerable<TraceabilityInventory.Row> rows, Schema s, string root)
    {
        // Both caches matter at full scale: 3,790 rows will eventually cite a few hundred distinct test classes,
        // and the uncached form re-globs the directory AND re-reads the same .cs file once per citing row.
        var sources = new Dictionary<string, string[]>(StringComparer.OrdinalIgnoreCase);
        var text = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        IReadOnlyList<string> tests = TrackedTree.Files(TestSources);
        var bad = new List<string>();
        foreach (var r in rows.Where(r => r.TestRef.Length > 0))
        {
            foreach (string reference in Split(r.TestRef, s.TestRefSeparator))
            {
                int colon = reference.IndexOf(':');
                string scheme = colon < 0 ? reference : reference[..colon];
                string body = colon < 0 ? "" : reference[(colon + 1)..].Trim();

                if (!s.TestRefForms.TryGetValue(scheme, out var form))
                {
                    bad.Add($"{r.RuleId}: test-ref '{reference}' — unknown form '{scheme}', expected one of "
                            + string.Join('/', s.TestRefForms.Keys.Order()));
                    continue;
                }
                if (body.Length == 0)
                {
                    bad.Add($"{r.RuleId}: test-ref '{reference}' has an empty body");
                    continue;
                }

                if (form.PathTemplate is { } template)
                {
                    string rel = template.Replace("{0}", body);
                    if (!File.Exists(Path.Combine(root, rel.Replace('/', Path.DirectorySeparatorChar))))
                        bad.Add($"{r.RuleId}: test-ref '{reference}' — no such case, expected {rel}");
                    continue;
                }

                int dot = body.LastIndexOf('.');
                if (dot <= 0 || dot == body.Length - 1)
                {
                    bad.Add($"{r.RuleId}: test-ref '{reference}' — expected <Class>.<Method>");
                    continue;
                }
                string cls = body[..dot], method = body[(dot + 1)..];
                string dir = form.TestDir!.TrimEnd('/') + "/";
                if (!sources.TryGetValue(cls + '|' + dir, out string[]? files))
                    sources[cls + '|' + dir] = files =
                    [
                        .. tests
                            .Where(rel => rel.StartsWith(dir, StringComparison.Ordinal)
                                          && rel.EndsWith("/" + cls + ".cs", StringComparison.Ordinal))
                            .Select(rel => Path.Combine(root, rel.Replace('/', Path.DirectorySeparatorChar))),
                    ];

                if (files.Length == 0)
                {
                    bad.Add($"{r.RuleId}: test-ref '{reference}' — no {cls}.cs under {form.TestDir}");
                    continue;
                }
                if (!files.Any(f =>
                {
                    if (!text.TryGetValue(f, out string? src)) text[f] = src = File.ReadAllText(f);
                    return Regex.IsMatch(src, $@"\b{Regex.Escape(method)}\s*\(");
                }))
                {
                    bad.Add($"{r.RuleId}: test-ref '{reference}' — {cls}.cs has no method '{method}'");
                }
            }
        }
        return bad;
    }

    private static string Report(string what, List<string> violations, int scanned)
    {
        string head = $"{violations.Count} {what} over {scanned} inventory row(s):";
        return head + Environment.NewLine
            + string.Join(Environment.NewLine, violations.Take(20).Select(v => "    " + v))
            + (violations.Count > 20 ? $"{Environment.NewLine}    … and {violations.Count - 20} more" : "");
    }

    // ── the gate ─────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Every recorded verdict is one the schema defines.</summary>
    [Fact]
    public void EveryVerdict_IsInTheSchemaVocabulary()
    {
        var rows = LoadInventory();
        var bad = BadVerdicts(rows, LoadSchema());
        Assert.True(bad.Count == 0, Report("unknown verdict(s)", bad, rows.Count));
    }

    /// <summary>
    /// <c>state</c> is DERIVED from the verdict and its evidence, by two engines that read one schema, and stored nowhere:
    /// every rule's state as this engine computes it is the state the Python view computes, and the two
    /// views hold the same rules. This is the test that makes the burn-down honest: an evaluator that drifted from its
    /// twin, or a join that lost a rule, turns it red instead of quietly moving the GAP count.
    /// </summary>
    [Fact]
    public void EveryRuleState_AgreesWithThePythonView()
    {
        var rows = LoadInventory();
        var theirs = PythonStates.Value;
        var onlyOneSide = rows.Select(r => r.RuleId).ToHashSet(StringComparer.Ordinal);
        onlyOneSide.SymmetricExceptWith(theirs.Keys);
        Assert.True(onlyOneSide.Count == 0,
            $"the C# and Python views hold different rules: [{string.Join(", ", onlyOneSide.Order().Take(10))}]");
        var bad = BadStates(Judge(rows), LoadSchema());
        Assert.True(bad.Count == 0, Report("rule(s) whose state the two engines compute differently", bad, rows.Count));
    }

    /// <summary>
    /// An OLDER edition's rule has the state of its KEPT chain, evaluated at its own edition (DESIGN-spec-conformance-review.md
    /// §10.2): every held edition's views hold the same rules in both languages, and each rule's state as
    /// this engine computes it (<see cref="StatesOf"/>) is the state the Python view computes
    /// (<c>inventory_view.py --states --edition</c>). The newest edition's is <see cref="EveryRuleState_AgreesWithThePythonView"/>.
    /// </summary>
    [Fact]
    public void EveryOlderEditionsRuleState_AgreesWithThePythonView()
    {
        var s = LoadSchema();
        var older = TraceabilityInventory.Editions.Where(e => !e.IsNewest).ToList();
        Assert.NotEmpty(older);
        foreach (var edition in older)
        {
            var mine = StatesOf(edition, s);
            var theirs = PythonStatesOf(edition);
            var onlyOneSide = mine.Keys.ToHashSet(StringComparer.Ordinal);
            onlyOneSide.SymmetricExceptWith(theirs.Keys);
            Assert.True(onlyOneSide.Count == 0,
                $"the C# and Python {edition.Year} views hold different rules: [{string.Join(", ", onlyOneSide.Order().Take(10))}]");
            List<string> bad = [.. mine.Where(m => m.Value.State != theirs[m.Key])
                .Select(m => $"{m.Key}: the Python view computes '{theirs[m.Key]}' but this engine derives '{m.Value.State}' "
                             + $"(change record {m.Value.Row.Next?.Kind ?? "none"})")];
            Assert.True(bad.Count == 0, Report($"{edition.Year} rule(s) whose state the two engines compute differently", bad, mine.Count));
        }
    }

    /// <summary>
    /// The C# view reads every field each held edition's store file holds: <c>inventory-schema.json</c>'s
    /// <c>editions.of</c>, the one list, which the Python store and view read too.
    /// A store record carrying a distinct value in each field is joined through the view's own reader
    /// (<see cref="TraceabilityInventory.RowOf"/>), and each field must come back through <c>Row.Field</c>: a field added
    /// to the schema and not to the view throws or comes back empty, so it is never read by one language only.
    /// </summary>
    [Fact]
    public void TheViewsRow_CarriesEveryStoreField()
    {
        foreach (var edition in TraceabilityInventory.Editions)
        {
            var fields = edition.Adjudicated;
            Assert.True(fields.Count >= 5, $"the {edition.Year} edition names {fields.Count} adjudicated field(s): the schema lost its list");
            // The change record is an object, not a string: it is carried as `Next`, and `Field` projects its kind.
            var record = fields.ToDictionary(f => f, f => f == "next" ? (object)new { kind = "KEPT", to = new[] { "X-2" } } : $"value of {f}",
                StringComparer.Ordinal);
            using var ruleDoc = JsonDocument.Parse(JsonSerializer.Serialize(new Dictionary<string, object>
            {
                ["id"] = "X-1", [edition.Locator] = "1.1", ["kind"] = "GR", ["ordinal"] = 1, ["subject"] = "s",
            }));
            using var recordDoc = JsonDocument.Parse(JsonSerializer.Serialize(record));
            var row = TraceabilityInventory.RowOf(ruleDoc.RootElement, recordDoc.RootElement, edition.Locator);
            Assert.Equal(fields.ToDictionary(f => f, f => f == "next" ? "KEPT" : $"value of {f}", StringComparer.Ordinal),
                fields.ToDictionary(f => f, row.Field, StringComparer.Ordinal));
            Assert.Equal("1.1", row.Section);
            string[]? carries = fields.Contains("next") ? ["X-2"] : null;
            Assert.Equal(carries, row.Next?.To.ToArray());
        }
    }

    /// <summary>Each verdict carries the evidence the schema says that verdict requires.</summary>
    [Fact]
    public void EveryVerdict_CarriesTheEvidenceItRequires()
    {
        var rows = LoadInventory();
        var bad = MissingEvidence(rows, LoadSchema());
        Assert.True(bad.Count == 0, Report("verdict(s) missing required evidence", bad, rows.Count));
    }

    /// <summary>
    /// ⛔ A row closes on a SPEC-DERIVED test or it does not close. The definition of DONE
    /// (<c>DESIGN-spec-conformance-review.md</c> §1c) requires the expected value to be computed from the spec,
    /// and CLAUDE.md rule 1 makes NIST, the legacy and GnuCOBOL regression nets rather than authority — a
    /// differential is structurally blind to a violation both sides share, which is exactly the case a
    /// conformance review exists to catch.
    /// </summary>
    [Fact]
    public void EveryResolvedRow_CitesASpecDerivedTest()
    {
        var rows = LoadInventory();
        var bad = DifferentialOnlyCoverage(Judge(rows), LoadSchema());
        Assert.True(bad.Count == 0, Report("row(s) closed on differential evidence alone", bad, rows.Count));
    }

    /// <summary>
    /// Every <c>editions</c> field is its ONE spelling: the editions the compiler implements, each once, ascending,
    /// comma-separated with no spaces (<c>", "</c> or an unsorted list would make
    /// every reader parse the field its own way). It is never empty, and it is a run from the rule's
    /// introducing edition through 2023 (kb/Work PB3173: 148 rows were empty, and 20 wrote a start edition alone,
    /// endpoints or a band stopping at 2014, so no per-edition suite could tell whether a rule belonged to it).
    /// </summary>
    [Fact]
    public void EveryEditionsField_IsTheOneSpelling()
    {
        var rows = LoadInventory();
        var bad = BadEditions(rows, LoadSchema());
        Assert.True(bad.Count == 0, Report("editions field(s) not in the one spelling", bad, rows.Count));
    }

    /// <summary>
    /// Every facility a row names resolves, and its window holds the row's whole band (DESIGN-conformance-suite.md section 3.5): the one
    /// statement of "a rule starts no earlier than the facility it arrived with", for the functions of clause 15, the
    /// constructs and the reserved words alike, read from the compiler's own registers (<see cref="IntrinsicCatalog"/>,
    /// <see cref="ReservedWords"/>, the construct catalogue) so it checks <c>scripts/spec/facility.py</c> against them rather
    /// than against itself. Every row of a clause 15 function section names that function, read from the standard's own
    /// headings, so a new function or a moved window needs no list here.
    /// </summary>
    [Fact]
    public void EveryFacility_ResolvesAndHoldsItsRowsBand()
    {
        var rows = LoadInventory();
        var s = LoadSchema();
        var constructs = TestRepo.ConstructRows().ToDictionary(c => Str(c, "id"), StringComparer.Ordinal);
        string[] Years(Func<int, bool> exists) => [.. s.Editions.Where(e => exists(int.Parse(e, CultureInfo.InvariantCulture)))];
        string[]? WindowOf(string facility)
        {
            int colon = facility.IndexOf(':', StringComparison.Ordinal);
            string form = colon < 0 ? "" : facility[..colon], name = colon < 0 ? "" : facility[(colon + 1)..];
            switch (form)
            {
                case "construct" when constructs.TryGetValue(name, out var c):
                    int from = c.GetProperty("introducedIn").GetInt32();
                    int? to = c.TryGetProperty("removedIn", out var r) && r.ValueKind == JsonValueKind.Number ? r.GetInt32() : null;
                    return Years(y => y >= from && (to is null || y < to));
                case "function" when IntrinsicCatalog.TryGet(name, out var sig):
                    return Years(y => y >= sig.IntroducedIn);
                case "word" when ReservedWords.Find(name) is { } word:
                    return Years(word.IsReservedAt);
                default:
                    return null;
            }
        }
        var named = rows.Where(r => r.Facility.Length > 0).ToList();
        Assert.True(named.Count >= 1000,
            $"only {named.Count} rows name a facility; scripts/spec/facility.py proposes 1,114 and row_fields.py --check holds the store to it.");
        var bad = FacilityProblems(rows, s, WindowOf);
        var functionOfSection = SpecClauseText.FunctionSections(File.ReadAllText(TestRepo.Specs("ISO_COBOL_2023.md")))
            .ToDictionary(f => f.Section, f => f.Name, StringComparer.Ordinal);
        Assert.True(functionOfSection.Count >= 79,
            $"only {functionOfSection.Count} clause 15 function headings found in specs/ISO_COBOL_2023.md — the heading "
            + "shape changed; fix SpecClauseText.FunctionSections, do not lower the floor.");
        int scanned = 0;
        foreach (var r in rows)
        {
            if (FunctionSectionOf.Match(r.Section) is not { Success: true } m || !functionOfSection.TryGetValue(m.Groups[1].Value, out string? name))
                continue;
            scanned++;
            if (r.Facility != $"function:{name}")
                bad.Add($"{r.RuleId}: a rule of the {name} function (§{m.Groups[1].Value}) names facility '{r.Facility}', not function:{name}");
        }
        Assert.True(scanned >= functionOfSection.Count,
            $"only {scanned} inventory rows lie in the {functionOfSection.Count} function sections — every "
            + "function has at least its general-format row, so the section match is broken.");
        Assert.True(bad.Count == 0, Report("facility problem(s)", bad, named.Count));
    }

    /// <summary>
    /// Every rule of a clause 15 function starts no later than the first edition that states it word for word: a
    /// band that starts after the 2002 or 2014 text carrying the same sentence hides the rule from an edition whose own
    /// standard already requires it (kb/Work PB3321; docs/VERSION_TEST_MATRIX_DESIGN.md P2.9). The twin of
    /// <see cref="EveryFacility_ResolvesAndHoldsItsRowsBand"/>, in the other direction.
    /// </summary>
    [Fact]
    public void EveryFunctionRule_StartsNoLaterThanItsFirstVerbatimStatement()
    {
        var rows = LoadInventory();
        string[] spec2023 = SpecClauseText.Lines();
        var functionOfSection = SpecClauseText.FunctionSections(string.Join('\n', spec2023))
            .ToDictionary(f => f.Section, f => f.Name, StringComparer.Ordinal);
        var earlierLines = new Dictionary<string, string[]>(StringComparer.Ordinal)
        {
            ["2002"] = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2002.md")),
            ["2014"] = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2014.md")),
        };
        var rulesOf = new Dictionary<string, Dictionary<int, string>>(StringComparer.Ordinal);
        string? RuleText(string section, int number)
        {
            if (!rulesOf.TryGetValue(section, out var rules))
                rulesOf[section] = rules = SpecClauseText.NumberedRules(SpecClauseText.ClauseRegion(spec2023, section));
            return rules.GetValueOrDefault(number);
        }
        var wordsOf = new Dictionary<(string, string), string?>();
        string? FunctionText(string edition, string name)
        {
            if (!earlierLines.TryGetValue(edition, out var lines))
                return null;
            if (!wordsOf.TryGetValue((edition, name), out var words))
                wordsOf[(edition, name)] = words = FunctionClauseWords(lines, name);
            return words;
        }
        var bad = LateFunctionBands(rows, LoadSchema(), functionOfSection, name =>
        {
            Assert.True(IntrinsicCatalog.TryGet(name, out var sig),
                $"clause 15 defines the {name} function, but IntrinsicCatalog has no row for it");
            return sig.IntroducedIn;
        }, RuleText, FunctionText, out int scanned);
        Assert.True(scanned >= 25,
            $"only {scanned} clause 15 rules start after their function's window — the late starts are the rows this reads; "
            + "if the id or heading shape changed, fix FunctionRuleId or FunctionClauseWords, do not lower the floor.");
        Assert.True(bad.Count == 0, Report("function rule(s) whose band starts after an edition states the rule", bad, scanned));
    }

    /// <summary>
    /// Every rule of the screen-handling module (Annex A.4.2) starts no earlier than the facility: its band's first
    /// edition is at or after the edition that first reserves SCREEN (the twin of
    /// <see cref="EveryFacility_ResolvesAndHoldsItsRowsBand"/>). The edition is read from
    /// <see cref="ReservedWords"/>, so a moved introduction needs no list here.
    /// </summary>
    [Fact]
    public void EveryScreenModuleRule_StartsNoEarlierThanTheScreenFacility()
    {
        var rows = LoadInventory();
        var s = LoadSchema();
        var screen = ReservedWords.Find("SCREEN");
        Assert.True(screen is not null, "ReservedWords has no SCREEN row — the screen facility's edition has no source.");
        string introducedIn = s.Editions.First(e => screen.IsReservedAt(int.Parse(e, CultureInfo.InvariantCulture)));
        int scanned = rows.Count(r => r.Verdict == "DOCUMENTED-NON-SUPPORT" && ScreenModuleNote.IsMatch(r.Notes));
        Assert.True(scanned >= 150,
            $"only {scanned} DOCUMENTED-NON-SUPPORT rows name Annex A.4.2 — the module's rows are named in their notes; "
            + "if the notes' wording changed, fix ScreenModuleNote, do not lower the floor.");
        var bad = EarlyScreenModuleBands(rows, s, introducedIn);
        Assert.True(bad.Count == 0, Report("screen-module rule(s) whose band starts before the screen facility", bad, scanned));
    }

    /// <summary>
    /// ⛔ Every row of a kind that carries a register anchor anchors ITS OWN register entry. The anchor is
    /// computed from the row's rule-id, so this fails on the <c>kb/Work/A11</c> shape — a determination filed
    /// under a neighbouring item — which no amount of reading the prose had caught.
    /// </summary>
    [Fact]
    public void EveryKindAnchoredRow_AnchorsItsOwnRegisterEntry()
    {
        var rows = LoadInventory();
        var s = LoadSchema();
        Assert.True(s.Kinds.Count > 0,
            "inventory-schema.json declares no `kinds` — this gate would then measure nothing, so the schema, "
            + "not the gate, is what changed.");
        var bad = MisanchoredRows(rows, s);
        Assert.True(bad.Count == 0, Report("misanchored row(s)", bad, rows.Count));
    }

    /// <summary>
    /// Every fragment on a file whose fragments are a named anchor space is a legal anchor of that space — and an
    /// anchored file is never cited bare.
    /// </summary>
    [Fact]
    public void EveryRegisterAnchor_IsAWellFormedAnchorOfItsFile()
    {
        var rows = LoadInventory();
        var s = LoadSchema();
        Assert.True(s.AnchoredFiles.Count > 0,
            "inventory-schema.json lists no `anchored-files` — the mechanism that turns `#7` red is gone.");
        var bad = BadAnchorFragments(rows, s);
        Assert.True(bad.Count == 0, Report("ill-formed register anchor(s)", bad, rows.Count));
    }

    /// <summary>
    /// ⛔ Every row that closes on a signed DERIVATION still stands under its own arm. The two mechanical arms are
    /// re-resolved on every build (<c>undefined-A.2</c> against the standard's own undefined-element list,
    /// <c>undefined-in-rule</c> against the row's own catalog text); the three argued arms are re-checked for shape,
    /// for the existence of what they name and, under a refuter-bound signer, for an UPHELD refuter record.
    /// </summary>
    /// <remarks>
    /// A derivation moves the v1.0 burn-down without a test, which is the whole reason <c>kb/Work/PB386</c>'s
    /// second stated cost is that it be CHECKABLE: "or the GAP metric becomes cheaper to move than the work it
    /// stands for". This is where that cost is charged continuously, as the register, the catalog and the spec
    /// change underneath a determination recorded sessions ago.
    /// </remarks>
    /// <para>⛔ EVERY HELD EDITION'S ROWS: each against its own edition's catalog, and a §8 row that no
    /// row of any held edition claims is refused, since a derivation on a row of an edition this test did not open would
    /// otherwise be SKIPPED — never checked, and never reported.</para>
    [Fact]
    public void EveryDerivation_StandsUnderItsOwnArm()
    {
        var rows = TraceabilityInventory.Editions.SelectMany(TraceabilityInventory.RowsOf).ToList();
        var s = LoadSchema();
        Assert.True(s.Derivation is not null,
            "inventory-schema.json declares no `derivation` — §1.1's evidence kind is gone, so this gate would "
            + "measure nothing and the schema, not the gate, is what changed.");
        // Each edition's rows at their own edition (kb/Work PB5822): a chained row's derivation is judged under its chain.
        var bad = TraceabilityInventory.Editions
            .SelectMany(e => BadDerivations(TraceabilityInventory.RowsOf(e), e, s, NextStates(e, s))).ToList();
        var claimed = rows.Where(r => r.Derivation.Trim().Length > 0)
            .Select(r => DerivationAnchor(r, s)[(DerivationAnchor(r, s).IndexOf('#') + 1)..])
            .ToHashSet(StringComparer.Ordinal);
        bad.AddRange(s.Derivation!.Register.Keys.Where(k => !claimed.Contains(k)).Order(StringComparer.Ordinal)
            .Select(k => $"{k}: docs/CONFORMANCE.md §8 carries this row and no row of a held edition claims it, so nothing "
                         + "checked it"));
        Assert.True(bad.Count == 0, Report("row(s) whose derivation does not stand", bad, rows.Count));
    }

    /// <summary>
    /// ⛔ THE POPULATION GUARD. The rows closed on a derivation rather than a test are enumerated HERE, so the
    /// door the owner opened cannot widen by accident.
    /// </summary>
    /// <remarks>
    /// <para>
    /// <c>kb/Work/PB386</c>'s third stated cost: "every existing CONFORMS-but-untested row becomes a candidate
    /// for the escape, so the population must be MEASURED before the door opens, not after." It was — eight
    /// rows, the whole CONFORMS-but-untested band except <c>DOC-A.1-93</c>, which is a real defect.
    /// This list is the measurement, held.
    /// </para>
    /// <para>
    /// ⚖ THIS IS THE ONE HAND LIST IN THE MECHANISM, AND IT IS DELIBERATE. Every CHECKER above is data-driven —
    /// the arms, their shapes, the A.2 resolution and the register are all read rather than typed — precisely so
    /// the next case costs one register row. The guard is the opposite by design: adding a ninth row must be an
    /// EDIT SOMEONE MAKES, in a file a reviewer reads, or "checkable" degrades into "checked once".
    /// </para>
    /// </remarks>
    [Fact]
    public void TheRowsClosedOnADerivation_AreTheEnumeratedPopulation()
    {
        string[] population =
        [
            // ⚙ GR-14.9.30.4-23 is not in this list (kb/Work R43 item 3): the READ reel-swap rule takes
            // its WRITE twin GR-14.9.51.4-24's disposition — DOCUMENTED-NON-SUPPORT, because its trigger exists
            // only for a multi-reel/unit file no connector is — and its §8 derivation was retired with it.
            "DOC-A.1-19", "GR-14.9.11.4-11", "GR-14.9.30.4-20", "GR-14.9.30.4-3",
            "GR-14.9.34.4-2", "GR-14.9.5.4-11", "RV-15.50.4-9",
            // ⚙ GR-14.9.6.4-L2.1 (§2023:14.9.6.4 GR3 symbol e's unit-media
            // branch 1) is not in this list (THE RULE IS THE UNIT): it is a nested sub-item the
            // transcription flattens into a row of its own. Indented at its printed level it is the body of
            // GR-14.9.6.4-3, which closes on its own spec-derived test, and a derivation stands in place of a
            // WHOLE row's test, never beside one; the owner-signed determination (unit media unreachable, forced by
            // §2023:9.1.13.2 GR6) lives in that row's notes, and CloseTable14Tests still reds if the
            // medium placement ever changes.
            // ⚙ Rows added by owner decisions Q25–Q27. GR-14.9.27.4-12: OPEN's rewindable-medium rule, arm
            // unpopulatable-antecedent over the SAME closed medium set as §2023:14.9.6.4 GR3e.1) (§2023:14.9.27.4 GR11 and GR12
            // partition the media; every connector answers non-unit, forced by §2023:9.1.13.2 GR6).
            // GR-14.9.20.4-9 and GR-14.9.28.4-2: the MECHANICAL undefined-A.2 arm — Annex A.2 items 20
            // (INITIALIZE onto overlapping storage) and 37 (overlapping PERFORM ranges) resolve to exactly these
            // rule-ids, so no expected value exists to test for.
            "GR-14.9.27.4-12", "GR-14.9.20.4-9", "GR-14.9.28.4-2",
            // ⚙ A deliberate row, and the first
            // whose vacuity is the STANDARD'S rather than this implementation's. RV-15.4.1-4 is §2023:15.4.1 NOTE 1
            // item 4, "The result is explicitly implementor-defined", whose normative twin is the same clause's
            // rule 2 c). NOTE 1's own lead-in scopes item 4 to *the result of an equivalent arithmetic
            // expression*, so the set it governs is the §15 functions that HAVE one — closed, enumerable, and
            // enumerated MECHANICALLY rather than recalled: the fourteen clauses containing "The equivalent
            // arithmetic expression is as follows" (ABS, ANNUITY, COMBINED-DATETIME, DATE-TO-YYYYMMDD,
            // DAY-TO-YYYYDDD, FACTORIAL, MEAN, PRESENT-VALUE, SECONDS-FROM-FORMATTED-TIME, SIGN,
            // STANDARD-DEVIATION, SUM, VARIANCE, YEAR-TO-YYYY). NOT ONE of those fourteen function clauses
            // contains "implementor-defined", "implementor defines" or "defined by the implementor" anywhere in
            // it, so the antecedent is false for every EAE the standard defines and §1(c)'s covering test is
            // unmeetable rather than unwritten. ⚠ Unlike the medium- and device-set rows above, this one cannot
            // be voided by a later implementation choice — only by a future edition making some EAE-bearing
            // function's returned value explicitly implementor-defined, at which point the rule-digest changes
            // and the row is re-adjudicated by construction. docs/CONFORMANCE.md §8 DRV-RV-15.4.1-4 carries the
            // enumeration itself so the argument is re-checkable rather than believed.
            "RV-15.4.1-4",
            // ⚙ Two deliberate rows (owner decision kb/Work R43 item 4): the first rows of the `definitional` arm. §2023:4.4 1) and 2)
            // DEFINE the conforming run unit, a property of the USER's program: their subject is the run unit,
            // they contain no "shall", and every obligation they allude to is its own inventory row. They are the
            // only such rows in the catalog (§2023:4.3, the conforming compilation group, has none).
            "GR-4.4-1", "GR-4.4-2",
            // ⚙ The golden-lane-2 rows no test can
            // close, each owner-signed after it was drafted and re-probed. By arm — undefined-A.2 (Annex A.2
            // items 39, 52 and 60, item 60 having left, below):
            "GR-14.2.3-7", "GR-14.9.40.4-4",
            // (GR-14.9.43.4-10 LEFT this list with kb/Work PB1908: STRING overlap is documented and pinned by
            // spec-cited goldens like its UNSTRING twin GR-14.9.48.4-18 (D-STR1 to D-STR4), and a derivation stands
            // in place of a WHOLE row's test, never beside one.)
            // indistinguishable-consequent (each names the rule whose consequent it cannot be told from):
            "GR-14.9.35.4-8", "GR-8.5.1.11.3-3", "DOC-A.1-220",
            // definitional, R43's arm EXTENDED by this signing to a user-program constraint no rule gives a
            // consequence (§2023:4.4 GR2 leaves a violation undefined) and to a term definition no other rule reads:
            "GR-13.18.16.4-6", "GR-14.9.24.4-10", "GR-14.9.24.4-11", "GR-12.3.5.4-2", "GR-12.3.5.4-3",
            // (The seven listing-only rows under §2023:7.3.18.3 GR1's "Otherwise", GR-7.2.3.4-4 and -5, GR-7.3.18.3-2 to -5
            // and GR-7.3.19.4-2, LEFT this list with kb/Work PB5925 step 4a: a listing is produced on request, so their
            // antecedent is populated and each is tested by Listing2023Tests, not derived.)
            // …the single-convention rows (>>CALL-CONVENTION and ENTRY-CONVENTION admit only COBOL):
            "GR-7.3.9.3-3", "GR-11.9.7.4-4", "GR-9.3.6-L3.2",
            // …and the rest, each stating its own closed set in its §8 Names cell:
            // (SR-12.4.5.7.3-5 left this list with kb/Work PB1099: the SOURCE phrase made its antecedent populated
            // and the row is now tested, not derived.)
            "GR-13.18.10.4-3", "GR-13.18.10.4-4", "GR-7.3.4-4", "GR-8.1.3.2-5",
            "GR-9.1.13.3-1", "GR-13.18.49.4-4", "DOC-A.1-169", "SR-8.4.2.3.3-7", "GR-8.5.1.11.3-1",
            "GR-14.9.51.4-16",
            // ⚙ GR-12.4.6.4.4-3 (kb/Work PB3539): its
            // owner-signed §8 determination is DRV-GR-12.4.6.4.4-3 in docs/CONFORMANCE.md.
            "GR-12.4.6.4.4-3",
            // ⚙ GR-12.4.5.9.4-2: its
            // owner-signed §8 determination is DRV-GR-12.4.5.9.4-2 in docs/CONFORMANCE.md.
            "GR-12.4.5.9.4-2",
            // ⚙ The first rows of an older edition (kb/Work PB5373 class 1): three 1985 rules whose own text declares the result undefined, each closed on
            // the mechanical arm `undefined-in-rule` (§8 DRV-1985-GR-XIV.2.2.4-7, -29, DRV-1985-GR-XIV.3.6.4-5).
            "1985-GR-XIV.2.2.4-7", "1985-GR-XIV.2.2.4-29", "1985-GR-XIV.3.6.4-5",
            // ⚙ The first ARGUED 1985 rows (kb/Work PB5373 class 2):
            // `unpopulatable-antecedent` (no device superimposes), standing on the UPHELD record of the orchestrator's
            // cobol-refuter pass, tests/version-matrix/derivation-refutations/pb5373-class2.jsonl. (1985-GR-VI.3.4.4-1 is not here: its antecedent,
            // no source listing, is a nonconformance at 1985, not a closed set.)
            "1985-GR-XIV.3.6.4-16",
            // ⚙ Two more, added deliberately (records-85-held, the same signature): GR17 and GR18 restated on GR2 (no WiseOwl
            // device is line-oriented, section 3.3), each on the UPHELD record of
            // tests/version-matrix/derivation-refutations/records-85-held-send-gr17-gr18.jsonl.
            "1985-GR-XIV.3.6.4-17", "1985-GR-XIV.3.6.4-18",
            // ⚙ Twelve rows (kb/Work PB5822): the first derivations on
            // chained rows, each argued one standing on the UPHELD record of an independent cobol-refuter pass,
            // tests/version-matrix/derivation-refutations/pb5822-1985-kept.jsonl (§8 DRV-1985-… and DRV-1989-RV-…).
            // Eleven remain: 1989-RV-A.2.46.3-3 left the list when the listing populated its antecedent and the
            // row took its own witness (kb/Work PB5926, ruling D-B).
            "1985-GR-VI.6.17.4-7", "1985-GR-XI.4.4.4-4", "1985-GR-VI.6.25.4-12", "1985-GR-VI.6.27.4-21",
            "1985-GR-VI.6.10.4-10", "1989-RV-A.2.11.3-2", "1989-RV-A.2.11.3-3", "1989-RV-A.2.22.4-3",
            "1985-GR-XI.4.1.4-10", "1985-GR-XIII.3.21.4-1", "1989-RV-A.2.19.4-3",
            // ⚙ Five rows (kb/Work PB5822): two on
            // `unpopulatable-antecedent` over one physical extent, one on D-MEDIUM-85, and two on the sixth arm
            // `unfalsifiable-under-determination` (DOC-A.1-197), each on the UPHELD record of the second and third refuter passes,
            // tests/version-matrix/derivation-refutations/pb5822-1985-kept-2.jsonl and pb5822-1985-kept-3.jsonl (and, for the first two, pb5822-1985-kept.jsonl).
            "1985-GR-VII.4.3.4-22", "1985-GR-XIII.4.5.4-15", "1985-GR-XIII.4.5.4-9",
            "1985-GR-VI.5.13.4-3", "1985-GR-VI.5.13.4-4",
            // ⚙ Two rows (kb/Work PB5791): 1985-GR-X.2.3.3-3 on
            // `unpopulatable-antecedent` (no program can observe a contained program's object code) and 1985-GR-IV.4.4.2-L2.1 on
            // `definitional`, each standing on the UPHELD record of tests/version-matrix/derivation-refutations/pb5791-pb5792-1985.jsonl.
            "1985-GR-X.2.3.3-3", "1985-GR-IV.4.4.2-L2.1",
            // ⚙ One row (kb/Work PB5822): 1985-GR-XIII.3.14.4-2 on
            // `unpopulatable-antecedent` (no 1985 program can read a report group's area after another group was built), standing on
            // the UPHELD record of tests/version-matrix/derivation-refutations/pb5822-1985-kept-4.jsonl; its chain closes because GR-13.18.33.4-3 is CONFORMS.
            "1985-GR-XIII.3.14.4-2",
            // ⚙ Thirteen rows (kb/Work PB6003): the
            // first derivations from the 1985 reads, each a minted row with no other record, written by
            // `audit_batch.py derivation-batch` on the UPHELD record of its slice's derivation refuter
            // (tests/version-matrix/derivation-refutations/lineage-reads-1985-<slice>.jsonl).
            "1985-GR-IV.4.2.2.1.1-15", "1985-SR-IV.4.2.2.1.1-L2.12", "1985-GR-IV.4.2.2.1.2-3", "1985-GR-IV.4.2.2.1.3.3-1",
            "1985-GR-IV.4.2.2.1.3.3-2", "1985-GR-IV.4.3.7-p3", "1985-GR-IV.6.3.1-p1", "1985-GR-IV.6.4.2-p1",
            "1985-GR-IV.6.4.2-p2", "1985-SR-IV.5.1-p1", "1985-GR-IV.7.4-p5", "1985-GR-VI.2.1-p1", "1985-GR-VII.1.3.3-p1",
            // ⚙ Eleven rows (kb/Work PB6012, the `informative` arm): the
            // s-99 presentation rows read again under the arm (tests/version-matrix/lineage-reads-1985/s-100.json), each
            // written by `audit_batch.py derivation-batch` on the UPHELD record of
            // tests/version-matrix/derivation-refutations/lineage-reads-1985-s-100.jsonl.
            "1985-GR-IV.1-p1", "1985-SR-IV.2.1.1-p1", "1985-GR-IV.2.1.5-p1", "1985-GR-IV.3.1-p1", "1985-GR-IV.3.2-p1",
            "1985-GR-IV.4.3.7-p2", "1985-GR-VI.6.3.4-p2", "1985-GR-VI.6.4-p1", "1985-GR-XIII.3.10.2-p1",
            "1985-GR-XIII.3.10.2-p3", "1985-GR-XIII.3.10.3-p1",
            // ⚙ Two rows (kb/Work PB6003): undefined-in-rule derivations the import refused for an unquoted Names cell and no code
            // location, read again in s-100 (superseding s-12 and s-16) with both; a mechanical arm, its checker the reader.
            "1985-GR-VI.6.4.5-p1", "1985-GR-X.4.1-p6",
            // ⚙ Two rows (kb/Work PB6003):
            // `unpopulatable-antecedent` (every reading SourceTextDecoder.Decode gives a source or library text represents all
            // 78 characters of the 1985 COBOL character set), read in s-101 (superseding s-99 and s-01), standing on the UPHELD
            // records of tests/version-matrix/derivation-refutations/lineage-reads-1985-s-101.jsonl.
            "1985-GR-IV.4.1-p2", "1985-SR-IV.4.1-p3",
            // ⚙ Fifty-nine rows (kb/Work PB6003): the
            // §1985:III.2 glossary rows the 85w mint added, read in slices g-01..g-07 and g-99, each written by
            // `audit_batch.py derivation-batch` on the UPHELD record of its slice's derivation refuter
            // (tests/version-matrix/derivation-refutations/lineage-reads-1985-g-NN.jsonl); five of them (p91, p196, p198, p200, p220) on the informative arm
            // (kb/Work PB6012).
            "1985-GR-III.2-p2", "1985-GR-III.2-p20", "1985-GR-III.2-p21", "1985-GR-III.2-p22", "1985-GR-III.2-p29",
            "1985-GR-III.2-p31", "1985-GR-III.2-p52", "1985-GR-III.2-p56", "1985-GR-III.2-p64", "1985-GR-III.2-p66",
            "1985-GR-III.2-p68", "1985-GR-III.2-p8", "1985-GR-III.2-p101", "1985-GR-III.2-p111", "1985-GR-III.2-p112",
            "1985-GR-III.2-p121", "1985-GR-III.2-p91", "1985-GR-III.2-p93", "1985-GR-III.2-p99", "1985-GR-III.2-p131",
            "1985-GR-III.2-p135", "1985-GR-III.2-p137", "1985-GR-III.2-p147", "1985-GR-III.2-p149",
            "1985-GR-III.2-p150", "1985-GR-III.2-p157", "1985-GR-III.2-p181", "1985-GR-III.2-p182",
            "1985-GR-III.2-p183", "1985-GR-III.2-p185", "1985-GR-III.2-p187", "1985-GR-III.2-p189",
            "1985-GR-III.2-p190", "1985-GR-III.2-p195", "1985-GR-III.2-p196", "1985-GR-III.2-p198",
            "1985-GR-III.2-p200", "1985-GR-III.2-p204", "1985-GR-III.2-p208", "1985-GR-III.2-p220",
            "1985-GR-III.2-p222", "1985-GR-III.2-p225", "1985-GR-III.2-p227", "1985-GR-III.2-p231",
            "1985-GR-III.2-p236", "1985-GR-III.2-p240", "1985-GR-III.2-p241", "1985-GR-III.2-p243",
            "1985-GR-III.2-p252", "1985-GR-III.2-p256", "1985-GR-III.2-p284", "1985-GR-III.2-p301",
            "1985-GR-III.2-p304", "1985-GR-III.2-p305", "1985-GR-III.2-p313", "1985-GR-III.2-p315",
            "1985-GR-III.2-p324", "1985-GR-III.2-p325", "1985-GR-III.2-p326",
            // ⚙ Eighteen rows (kb/Work PB6003): the 85w
            // derivations, each given the member where the compiler gives the defined
            // term its meaning; the three B.2.1 list introductions on the
            // informative arm (kb/Work PB6012); p169 on the second read g-98, whose derivation refuter the controller ran.
            "1985-GR-III.2-p28", "1985-GR-III.2-p40", "1985-GR-III.2-p61", "1985-GR-III.2-p71", "1985-GR-III.2-p85",
            "1985-GR-III.2-p87", "1985-GR-III.2-p88", "1985-GR-III.2-p89", "1985-GR-III.2-p113", "1985-GR-III.2-p166",
            "1985-GR-III.2-p169", "1985-GR-III.2-p178", "1985-GR-III.2-p197", "1985-GR-III.2-p218", "1985-GR-III.2-p248",
            "1985-GR-B.2.1-p1", "1985-GR-B.2.1-p2", "1985-GR-B.2.1-p3",
            // ⚙ One row (kb/Work PB6003): Input-Output
            // Statement, the definitional derivation of read g-03 on its UPHELD refuter record, located at the edition's own
            // set (InputOutputStatementSet), the edition's own fifteen.
            "1985-GR-III.2-p139",
            // ⚙ One row (kb/Work PB6012, the `informative` arm):
            // §1985:VI.6.18.5 p1, the preamble of the INSPECT examples, read in e-01 (tests/version-matrix/lineage-reads-1985/e-01.json)
            // after its refuter OVERTURNED the definitional proposal (derivation-refutations/w20262132a-1985-p1-definitional.jsonl),
            // written by `audit_batch.py derivation-batch` on the UPHELD record of
            // tests/version-matrix/derivation-refutations/lineage-reads-1985-e-01.jsonl.
            "1985-GR-VI.6.18.5-p1",
            // ⚙ One row (kb/Work PB7188): §1985:XIV.2.2.4 GR18, the user's responsibility for a valid destination
            // count, on the argued arm `indistinguishable-consequent` naming GR17 (an invalid count is GR17's error
            // condition, status 30), §8 DRV-1985-GR-XIV.2.2.4-18, standing on the UPHELD record of
            // tests/version-matrix/derivation-refutations/pb7185-1985-xiv-2-2-4-18.jsonl.
            "1985-GR-XIV.2.2.4-18",
        ];

        // Two branches that each list one row merge to a list that names it twice; say so rather than leave the
        // reader to find the one-entry difference between two 170-entry lists.
        var listedTwice = population.GroupBy(id => id, StringComparer.Ordinal).Where(g => g.Count() > 1)
            .Select(g => g.Key).Order(StringComparer.Ordinal).ToList();
        Assert.True(listedTwice.Count == 0,
            $"the population lists {listedTwice.Count} row(s) more than once: [{string.Join(", ", listedTwice)}]; "
            + "keep the one entry whose comment carries the row's signing.");

        var s = LoadSchema();
        // EVERY held edition's rows, each in its state AT its edition (kb/Work PB5822: a chained row closed
        // on a derivation of its own is OK only through its chain, which DerivedState alone never reads).
        var closed = TraceabilityInventory.Editions.SelectMany(e => StatesOf(e, s).Values)
            .Where(x => x.Row.Derivation.Trim().Length > 0 && x.State == "OK")
            .Select(x => x.Row.RuleId).Order(StringComparer.Ordinal).ToList();

        Assert.True(population.Order(StringComparer.Ordinal).SequenceEqual(closed, StringComparer.Ordinal),
            "the set of rows closed on a signed derivation is not the measured population.\n"
            + $"    expected: [{string.Join(", ", population.Order(StringComparer.Ordinal))}]\n"
            + $"    actual  : [{string.Join(", ", closed)}]\n"
            + "    A row added here is a row the burn-down moves without a test. It needs a signed §8 determination "
            + "AND a deliberate edit to this list (kb/Work PB386, PB5373).");
    }

    /// <summary>
    /// ⛔ THE CROSS-LANGUAGE PARITY GATE FOR §1.1. This engine, the Python engine and the recorded expectation
    /// must give the SAME answer — state and refusal codes — for every case in
    /// <c>tests/version-matrix/derivation-parity-cases.json</c>.
    /// </summary>
    /// <remarks>
    /// <para>
    /// The failure guarded against is <c>Schema.state_for</c> and
    /// <see cref="DerivedState"/> reading one rule differently: the disagreement is UNOBSERVABLE until a row
    /// exercises the divergent branch, and it then looks exactly like a correct batch. The owner's first stated
    /// cost for opening this door was that both engines learn the evidence kind in the same change set — this
    /// is what makes that claim falsifiable rather than a sentence in a commit message.
    /// </para>
    /// <para>
    /// ⚠ The fixture's world is FABRICATED on purpose. All eight live determinations are correct, so an arm
    /// cannot be falsified against the real document, and a fixture built from it would pass for the wrong
    /// reason (<c>feedback_probe_the_shape_the_subject_hides</c>).
    /// </para>
    /// </remarks>
    [Fact]
    public void TheDerivationRule_AgreesWithTheFixtureAndWithPython()
    {
        string path = TestRepo.VersionMatrix("derivation-parity-cases.json");
        Assert.True(File.Exists(path), $"the derivation parity fixture is missing: {path}");
        using var doc = JsonDocument.Parse(File.ReadAllText(path));
        var world = doc.RootElement.GetProperty("world");
        var cases = doc.RootElement.GetProperty("cases").EnumerateArray().ToList();
        Assert.True(cases.Count > 10,
            $"the parity fixture carries {cases.Count} case(s) — too few to be measuring the rule");

        var baseSchema = LoadSchema();
        Assert.True(baseSchema.Derivation is not null,
            "inventory-schema.json declares no `derivation` — the schema, not this gate, is what changed.");

        var mine = new List<(string Name, string State, string[] Refusals)>();
        foreach (var c in cases)
        {
            var s = WorldSchema(baseSchema, world, c);
            var r = FixtureRow(c.GetProperty("row"));
            // A case is judged at its `edition` (the newest held one when it names none) against its `next-states`, the
            // next held edition's rules a chained row carries into (kb/Work PB5822).
            var edition = c.TryGetProperty("edition", out var y)
                ? TraceabilityInventory.Editions.Single(e => e.Year == y.GetInt32())
                : TraceabilityInventory.Newest;
            var next = new Dictionary<string, (TraceabilityInventory.Row Row, string State)>(StringComparer.Ordinal);
            if (c.TryGetProperty("next-states", out var states))
            {
                foreach (var t in states.EnumerateObject())
                    next[t.Name] = (FixtureRow(t.Value) with { RuleId = t.Name }, Str(t.Value, "state"));
            }
            mine.Add((c.GetProperty("name").GetString()!, StateAt(r, edition, s, next),
                      [.. DerivationRefusalsAt(r, edition, s, next).Select(x => x.Code).Order(StringComparer.Ordinal)]));
        }

        var bad = new List<string>();
        for (int i = 0; i < cases.Count; i++)
        {
            string want = cases[i].GetProperty("state").GetString()!;
            string[] wantRefusals =
                [.. cases[i].GetProperty("refusals").EnumerateArray().Select(x => x.GetString()!)
                    .Order(StringComparer.Ordinal)];
            if (mine[i].State != want)
                bad.Add($"'{mine[i].Name}': this engine derives {mine[i].State}, the fixture says {want}");
            if (!mine[i].Refusals.SequenceEqual(wantRefusals, StringComparer.Ordinal))
            {
                bad.Add($"'{mine[i].Name}': this engine refuses [{string.Join(", ", mine[i].Refusals)}], the "
                        + $"fixture says [{string.Join(", ", wantRefusals)}]");
            }
        }

        // …and the OTHER engine, run for real rather than assumed. A fixture both sides are compared against is
        // only half the check: this is the half that catches a writer and a gate that disagree.
        var run = PythonInstrument.Run(ObservationBudget.OneProcess, TestRepo.Scripts("spec", "audit_derivations.py"), "--parity", "--json");
        string? line = run.Stdout.Split('\n').Select(l => l.Trim())
            .FirstOrDefault(l => l.StartsWith("JSON ", StringComparison.Ordinal));
        Assert.True(line is not null,
            $"audit_derivations.py --parity --json emitted no JSON line.\n{run.Stdout}\n{run.Stderr}");
        using var py = JsonDocument.Parse(line!["JSON ".Length..]);
        var theirs = py.RootElement.GetProperty("parity").EnumerateArray().ToList();
        Assert.Equal(cases.Count, theirs.Count);
        for (int i = 0; i < cases.Count; i++)
        {
            string state = theirs[i].GetProperty("state").GetString()!;
            string[] refusals =
                [.. theirs[i].GetProperty("refusals").EnumerateArray().Select(x => x.GetString()!)
                    .Order(StringComparer.Ordinal)];
            if (state != mine[i].State)
                bad.Add($"'{mine[i].Name}': Python derives {state}, this engine {mine[i].State}");
            if (!refusals.SequenceEqual(mine[i].Refusals, StringComparer.Ordinal))
            {
                bad.Add($"'{mine[i].Name}': Python refuses [{string.Join(", ", refusals)}], this engine "
                        + $"[{string.Join(", ", mine[i].Refusals)}]");
            }
        }
        Assert.Equal(0, run.ExitCode);

        Assert.True(bad.Count == 0, Report("derivation parity disagreement(s)", bad, cases.Count));
    }

    /// <summary>The schema a parity case is evaluated under — the fabricated world, plus any per-case override.</summary>
    private static Schema WorldSchema(Schema s, JsonElement world, JsonElement c)
    {
        JsonElement Field(string name) =>
            c.TryGetProperty("world-overrides", out var o) && o.TryGetProperty(name, out var v)
                ? v : world.GetProperty(name);

        var register = new Dictionary<string, ConformanceRegister.DerivationRow>(StringComparer.Ordinal);
        foreach (var r in Field("register").EnumerateArray())
        {
            register[Str(r, "key")] = new ConformanceRegister.DerivationRow(
                Str(r, "key"), Str(r, "arm"), Str(r, "names"), Str(r, "argument"), Str(r, "signature"), Str(r, "refuter"));
        }

        var refuters = new Dictionary<string, IReadOnlyDictionary<string, string>>(StringComparer.Ordinal);
        foreach (var f in Field("refuter-records").EnumerateObject())
        {
            if (f.Name.StartsWith('$')) continue;
            refuters[f.Name] = f.Value.EnumerateObject().ToDictionary(x => x.Name, x => x.Value.GetString()!, StringComparer.Ordinal);
        }

        var catalog = new Dictionary<string, (int Year, string Text)>(StringComparer.Ordinal);
        foreach (var year in Field("catalogs").EnumerateObject())
        {
            if (year.Name.StartsWith('$')) continue;
            foreach (var rule in year.Value.EnumerateObject())
                catalog.Add(rule.Name, (int.Parse(year.Name, System.Globalization.CultureInfo.InvariantCulture), rule.Value.GetString()!));
        }

        var undefined = new Dictionary<int, IReadOnlySet<string>>();
        foreach (var p in Field("undefined").EnumerateObject())
        {
            if (p.Name.StartsWith('$')) continue;
            undefined[int.Parse(p.Name)] =
                p.Value.EnumerateArray().Select(x => x.GetString()!).ToHashSet(StringComparer.Ordinal);
        }

        return s with
        {
            Derivation = s.Derivation! with
            {
                Register = register, Undefined = undefined, RefuterRecords = f => refuters.GetValueOrDefault(f),
            },
            Catalog = catalog,
            RegisterItems = Field("register-items").EnumerateArray().Select(x => x.GetString()!)
                .ToHashSet(StringComparer.Ordinal),
            DeterminationKeys = Field("determinations").EnumerateArray().Select(x => x.GetString()!)
                .ToHashSet(StringComparer.Ordinal),
        };
    }

    private static TraceabilityInventory.Row FixtureRow(JsonElement e) => new(
        Str(e, "rule-id"), Str(e, "section"), Str(e, "kind"),
        e.TryGetProperty("ordinal", out var o) ? o.GetInt32() : 0, Str(e, "subject"),
        Str(e, "verdict"), Str(e, "code-location"), Str(e, "test-ref"), Str(e, "derivation"),
        Str(e, "editions"), Str(e, "notes"),
        e.TryGetProperty("next", out var n) && n.ValueKind == JsonValueKind.Object
            ? new TraceabilityInventory.ChangeRecord(Str(n, "kind"),
                n.TryGetProperty("to", out var to) ? [.. to.EnumerateArray().Select(x => x.GetString()!)] : [])
            : null);

    /// <summary>Every traceability link of EVERY edition's store still points at code that exists — the link is the whole point
    /// of it. The 1985 and 2002 stores are rows of the same schema whose code-locations name the same tree, so a member renamed
    /// or moved breaks their links exactly as it breaks the 2023 store's (reading the newest
    /// store alone, a branch that moves the resolver out of DataBinder leaves dead links in older-edition rows green).</summary>
    [Fact]
    public void EveryCodeLocation_ResolvesInTheTree()
    {
        var rows = TraceabilityInventory.Editions.SelectMany(TraceabilityInventory.RowsOf).ToList();
        var bad = UnresolvedCodeLocations(rows, LoadSchema(), TestRepo.Root);
        Assert.True(bad.Count == 0, Report("unresolved code-location(s)", bad, rows.Count));
    }

    /// <summary>A row anchors the member's DECLARATION, not a call of it. <see cref="SymbolResolves"/> accepts any token of the file, so an
    /// anchor into a file that calls a member its sibling declares resolves while it names the caller. An anchor <c>dir/File.cs#Name</c>
    /// whose file does not declare <c>Name</c> while another file of the same directory does is refused; tests/doc-facts/anchored-callers-baseline.json holds the older ones.</summary>
    [Fact]
    public void NoCodeLocation_AnchorsACallOfAMemberDeclaredInASiblingFile()
    {
        var rows = TraceabilityInventory.Editions.SelectMany(TraceabilityInventory.RowsOf).ToList();
        List<string> bad = CallSiteAnchors(rows, LoadSchema(), TestRepo.Root);
        // The baseline is debt that may only shrink: a call-site anchor outside it is red, and so is a baselined entry the detector does not report.
        var baseline = DocFacts.Load("anchored-callers-baseline.json").GetProperty("anchors").EnumerateArray().Select(e => e.GetString()!).ToHashSet(StringComparer.Ordinal);
        var added = bad.Where(b => !baseline.Contains(b)).Select(b => b.Replace("|", ": code-location ") + " names a file that only calls the member; re-site it to the file that declares it").ToList();
        var fixedUp = baseline.Where(b => !bad.Contains(b)).ToList();
        Assert.True(added.Count == 0, Report("code-location(s) anchoring a call of a moved member", added, rows.Count));
        Assert.True(fixedUp.Count == 0, Report("baselined entr(ies) the detector does not report: delete them from tests/doc-facts/anchored-callers-baseline.json", fixedUp, rows.Count));
    }

    /// <summary>The planted cases of <see cref="CallSiteAnchors"/>: an anchor into the file that only calls a member its sibling
    /// declares is caught; the anchor into the declaring file, a member the file declares itself, a name no sibling declares (a
    /// type of another directory) and a qualified name are not.</summary>
    [Fact]
    public void CallSiteAnchors_CatchesAnAnchorIntoTheCallerOfAMovedMember()
    {
        string fixture = ScratchDirectory.Create("pb6321_");
        try
        {
            string dir = Path.Combine(fixture, "src", "Verbs");
            Directory.CreateDirectory(dir);
            File.WriteAllText(Path.Combine(dir, "Home.cs"), "namespace N; static class Home { internal static int Moved() => 1; }");
            File.WriteAllText(Path.Combine(dir, "Caller.cs"),
                "namespace N; static class Caller { internal static int Own() => Home.Moved() + Elsewhere.Value; }");
            string[] locations =
            [
                "src/Verbs/Caller.cs#Moved", "src/Verbs/Home.cs#Moved", "src/Verbs/Caller.cs#Own",
                "src/Verbs/Caller.cs#Elsewhere", "src/Verbs/Caller.cs#Home.Moved",
            ];
            var rows = locations.Select((l, i) => new TraceabilityInventory.Row($"X-PB6321-{i}", "", "", 0, "", "", l, "", "", "", "")).ToList();
            Assert.Equal(["X-PB6321-0|src/Verbs/Caller.cs#Moved"], CallSiteAnchors(rows, LoadSchema(), fixture));
        }
        finally
        {
            ScratchDirectory.Remove(fixture);
        }
    }

    /// <summary>Every <c>rule-id|location</c> of <paramref name="rows"/> whose C# anchor names a simple member its file does not
    /// declare while a sibling file of the same directory does: the anchor names a file that only calls the member.</summary>
    private static List<string> CallSiteAnchors(IEnumerable<TraceabilityInventory.Row> rows, Schema s, string root)
    {
        var bad = new List<string>();
        foreach (var r in rows)
            foreach (string loc in Split(r.CodeLocation, s.CodeLocationSeparator))
            {
                string[] parts = loc.Split('#', 2);
                if (parts.Length != 2 || parts[1].Contains('.') || !parts[0].EndsWith(".cs", StringComparison.OrdinalIgnoreCase)) continue;
                string file = Path.Combine(root, parts[0].Replace('/', Path.DirectorySeparatorChar));
                if (!File.Exists(file) || CSharpSymbolsOf(file).Paths.Contains(parts[1])) continue;
                if (Directory.EnumerateFiles(Path.GetDirectoryName(file)!, "*.cs").Any(f => f != file && CSharpSymbolsOf(f).Paths.Contains(parts[1])))
                    bad.Add($"{r.RuleId}|{loc}");
            }
        return bad;
    }

    /// <summary>
    /// ⛔ THE CROSS-LANGUAGE PARITY GATE OF THE RESOLVER. A code read
    /// (<c>tests/version-matrix/code-reads-&lt;year&gt;/</c>) is evidence AT ITS PIN: <c>scripts/spec/code_reads.py</c>
    /// validates its <c>code-location</c> once, at its import, against the tree of the commit it was read at, and lists a
    /// read whose code has MOVED since as owed a re-read; the tree moving is never a red of this gate. Those questions are
    /// asked in Python (<c>scripts/spec/code_location.py</c>), so the rule <see cref="UnresolvedCodeLocations"/> holds the
    /// inventory's rows to exists twice, and this is what keeps it one rule: this engine, the Python engine and the
    /// recorded answer agree on every planted case of <c>tests/doc-facts/code-location-parity-cases.json</c>.
    /// </summary>
    [Fact]
    public void TheCodeLocationResolver_AgreesWithTheFixtureAndWithPython()
    {
        string path = Path.Combine(TestRepo.Root, "tests", "doc-facts", "code-location-parity-cases.json");
        using var doc = JsonDocument.Parse(File.ReadAllText(path));
        var cases = doc.RootElement.GetProperty("cases").EnumerateArray()
            .Select(c => (Name: c.GetProperty("name").GetString()!, Location: c.GetProperty("location").GetString()!,
                          Resolves: c.GetProperty("resolves").GetBoolean()))
            .ToList();
        Assert.True(cases.Count > 20, $"the resolver's parity fixture carries {cases.Count} case(s): too few to measure the rule");
        Assert.Contains(cases, c => c.Resolves);
        Assert.Contains(cases, c => !c.Resolves);

        var s = LoadSchema();
        string fixture = ScratchDirectory.Create("pb5863_");
        try
        {
            foreach (var f in doc.RootElement.GetProperty("files").EnumerateObject())
            {
                string file = Path.Combine(fixture, f.Name.Replace('/', Path.DirectorySeparatorChar));
                Directory.CreateDirectory(Path.GetDirectoryName(file)!);
                File.WriteAllText(file, f.Value.GetString()!);
            }
            var run = PythonInstrument.Run(ObservationBudget.OneProcess, TestRepo.Scripts("spec", "code_location.py"), "--parity", path);
            string? line = run.Stdout.Split('\n').Select(l => l.Trim()).FirstOrDefault(l => l.StartsWith("JSON ", StringComparison.Ordinal));
            Assert.True(run.ExitCode == 0 && line is not null,
                $"code_location.py --parity exited {run.ExitCode} with no JSON line:\n{run.Stdout}\n{run.Stderr}");
            var python = JsonSerializer.Deserialize<Dictionary<string, bool>>(line!["JSON ".Length..])!;

            List<string> bad = [];
            foreach (var (name, location, resolves) in cases)
            {
                bool mine = UnresolvedCodeLocations(
                    [new TraceabilityInventory.Row("X-PB5863", "", "", 0, "", "", location, "", "", "", "")], s, fixture).Count == 0;
                bool? theirs = python.TryGetValue(name, out bool t) ? t : null;
                if (mine != resolves || theirs != resolves)
                    bad.Add($"{name} ('{location}'): the fixture says {resolves}, this engine {mine}, Python {theirs?.ToString() ?? "no answer"}");
            }
            Assert.True(bad.Count == 0, $"{bad.Count} of {cases.Count} parity case(s) the two resolvers or the fixture disagree on:"
                + Environment.NewLine + string.Join(Environment.NewLine, bad.Select(v => "    " + v)));
        }
        finally
        {
            ScratchDirectory.Remove(fixture);
        }
    }

    /// <summary>
    /// The planted cases above measure the rule; this measures the population: for EVERY tracked C# file
    /// under <c>src/</c>, the names the Python engine finds declared (<c>code_location.csharp_symbols</c>) and the words
    /// of its code are the ones Roslyn gives (<see cref="CSharpSymbolsOf"/>), compared as one digest per file. A C# form
    /// the Python lexer or declaration reader mishandles shows up here on the first file that uses it, never as a code
    /// read refused or accepted for the wrong reason.
    /// </summary>
    [Fact]
    public void EveryCSharpFilesSymbols_AgreeWithThePythonResolver()
    {
        IReadOnlyList<string> files = TrackedTree.Files(CompilerSources);
        Assert.True(files.Count > 100, $"{files.Count} C# file(s) under {CompilerSources.Under[0]}: the scope lost the compiler");
        string scratch = ScratchDirectory.Create("pb5863_digests_");
        try
        {
            string list = Path.Combine(scratch, "files.txt");
            File.WriteAllText(list, string.Join('\n', files) + "\n");
            var run = PythonInstrument.Run(ObservationBudget.OneProcess, TestRepo.Scripts("spec", "code_location.py"), "--digests", list);
            string? line = run.Stdout.Split('\n').Select(l => l.Trim()).FirstOrDefault(l => l.StartsWith("JSON ", StringComparison.Ordinal));
            Assert.True(run.ExitCode == 0 && line is not null,
                $"code_location.py --digests exited {run.ExitCode} with no JSON line:\n{run.Stdout}\n{run.Stderr}");
            var python = JsonSerializer.Deserialize<Dictionary<string, string>>(line!["JSON ".Length..])!;
            var mine = files.ToDictionary(rel => rel, rel =>
            {
                CSharpSymbols symbols = CSharpSymbolsOf(Path.Combine(TestRepo.Root, rel.Replace('/', Path.DirectorySeparatorChar)));
                return (Paths: symbols.Paths.Order(StringComparer.Ordinal).ToList(),
                        Words: Regex.Matches(symbols.Code, "[A-Za-z0-9_]+").Select(m => m.Value).Distinct().Order(StringComparer.Ordinal).ToList());
            }, StringComparer.Ordinal);
            List<string> differ = [.. files.Where(rel => python.GetValueOrDefault(rel) != Convert.ToHexStringLower(
                System.Security.Cryptography.SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(
                    string.Join('\n', mine[rel].Paths) + "\0" + string.Join('\n', mine[rel].Words)))))];
            List<string> bad = [];
            if (differ.Count > 0)
            {
                // The failure names what differs: the Python engine's lists of the first files that disagree, beside Roslyn's.
                var detail = PythonInstrument.Run(ObservationBudget.OneProcess, TestRepo.Scripts("spec", "code_location.py"),
                    ["--symbols", .. differ.Take(10)]);
                using var theirs = JsonDocument.Parse(detail.Stdout);
                foreach (string rel in differ)
                {
                    if (!theirs.RootElement.TryGetProperty(rel, out var t))
                    {
                        bad.Add($"{rel}: the digests differ");
                        continue;
                    }
                    string Diff(string what, List<string> ours, JsonElement other)
                    {
                        var py = other.GetProperty(what).EnumerateArray().Select(e => e.GetString()!).ToHashSet(StringComparer.Ordinal);
                        var only = ours.Where(x => !py.Contains(x)).Take(8).ToList();
                        var extra = py.Where(x => !ours.Contains(x)).Order(StringComparer.Ordinal).Take(8).ToList();
                        return only.Count + extra.Count == 0 ? "" : $" {what}: Roslyn only [{string.Join(", ", only)}], Python only [{string.Join(", ", extra)}];";
                    }
                    bad.Add($"{rel}:{Diff("paths", mine[rel].Paths, t)}{Diff("words", mine[rel].Words, t)}");
                }
            }
            Assert.True(bad.Count == 0, $"{bad.Count} of {files.Count} C# file(s) whose declared names or code words the two resolvers "
                + "disagree on:" + Environment.NewLine + string.Join(Environment.NewLine, bad.Take(20).Select(v => "    " + v)));
        }
        finally
        {
            ScratchDirectory.Remove(scratch);
        }
    }

    /// <summary>
    /// Every <c>path#Symbol</c> spelling in a row's PROSE still resolves. The prose is the field a
    /// reader opens to learn why a row has its verdict, and it was the one adjudicated field no gate ever read, so a
    /// landing that renamed a method re-pointed <c>code-location</c> (a gate makes it) and left the prose narrating
    /// the dead name. A symbol retired on purpose sits behind a retired-witness mark and is exempt. EVERY held edition's
    /// store is read, as <see cref="EveryCodeLocation_ResolvesInTheTree"/> reads them: the older editions'
    /// notes name the same tree, and a rename breaks their spellings exactly as it breaks the 2023 store's.
    /// </summary>
    [Fact]
    public void EveryNotesLocation_ResolvesInTheTree()
    {
        var rows = TraceabilityInventory.Editions.SelectMany(TraceabilityInventory.RowsOf).ToList();
        var bad = UnresolvedNotesLocations(rows, LoadSchema(), TestRepo.Root);
        Assert.True(bad.Count == 0, Report("unresolved path#Symbol spelling(s) in notes", bad, rows.Count));
    }

    /// <summary>
    /// No row's PROSE names a grammar rule that a retirement mark records as deleted: the
    /// cross-row half of the rule <see cref="EveryNotesLocation_ResolvesInTheTree"/> and the writer's retirement
    /// check enforce per row. See <see cref="RetiredGrammarRulesNamedInProse"/>.
    /// </summary>
    [Fact]
    public void NoRowsProse_NamesAGrammarRule_ARetirementRecordsAsDeleted()
    {
        var rows = LoadInventory();
        // A grammar's code is its text without comments; a recognizer superclass's is its C# tokens (CSharpSymbolsOf).
        IReadOnlyList<string> grammar = [.. TrackedTree.Files(GrammarSources)
            .Select(rel => Path.Combine(TestRepo.Root, rel.Replace('/', Path.DirectorySeparatorChar)))
            .Select(path => path.EndsWith(".cs", StringComparison.OrdinalIgnoreCase) ? CSharpSymbolsOf(path).Code : CodeText(path))];
        Assert.True(grammar.Count > 0, "no grammar file under " + GrammarSources.Under[0] + " - the sweep would call every rule deleted");
        var bad = RetiredGrammarRulesNamedInProse(rows, LoadSchema(), grammar);
        Assert.True(bad.Count == 0, Report("row(s) whose notes name a deleted grammar rule", bad, rows.Count));
    }

    /// <summary>Every claimed covering test is really on disk — "tested" is checked, never asserted.</summary>
    [Fact]
    public void EveryTestRef_ResolvesToARealTest()
    {
        var rows = LoadInventory();
        var bad = UnresolvedTestRefs(rows, LoadSchema(), TestRepo.Root);
        Assert.True(bad.Count == 0, Report("unresolved test-ref(s)", bad, rows.Count));
    }

    /// <summary>
    /// ⛔ THE EVIDENCE THAT THIS GATE INSPECTS ANYTHING. Each check above is run against a row built to violate it;
    /// a check that returned clean here would be a check that never looked.
    /// </summary>
    [Fact]
    public void TheseChecks_ActuallyFail_OnAFabricatedInventory()
    {
        var s = LoadSchema();
        string root = TestRepo.Root;

        TraceabilityInventory.Row Base(string id) => new(id, "15.7", "AR", 1, "ABS function", "", "", "", "", "", "");

        // A verdict outside the vocabulary.
        Assert.Single(BadVerdicts([Base("X-1") with { Verdict = "PROBABLY-FINE" }], s));

        // A GAP row hand-promoted to OK with nothing behind it — the cheapest possible way to fake the burn-down.
        Assert.Single(BadStates([Says(Base("X-2") with { Verdict = "CONFORMS" }, "OK")], s));

        // The mirror: a fully-evidenced CONFORMS row left marked GAP, so the metric under-reports.
        Assert.Single(BadStates([Says(Base("X-3") with
        {
            Verdict = "CONFORMS",
            CodeLocation = "scripts/spec/inventory_view.py",
            TestRef = "repo-drift:SpecTraceabilityInventoryDriftTests.EveryRuleState_AgreesWithThePythonView",
        }, "GAP")], s));

        // CONFORMS with no code-location: the one field that verdict requires. (test-ref is NOT required to
        // record a CONFORMS — only to CLOSE the row — which is what makes CONFORMS-but-untested expressible.)
        Assert.Single(MissingEvidence([Base("X-4") with { Verdict = "CONFORMS" }], s));

        // An edition the compiler does not have, and each other shape the one spelling refuses:
        // a spaced list, an out-of-order one, a doubled separator, a repeated edition; and since kb/Work PB3173
        // an empty field and a band that is not a run through 2023 (a gap, an early stop, a start edition
        // written alone). The one spelling of a run through 2023 passes.
        Assert.Contains("editions is empty", Assert.Single(BadEditions([Base("X-5a")], s)));
        Assert.Contains("write '85,2002,2014,2023'",
            Assert.Single(BadEditions([Base("X-5b") with { Editions = "85,2023" }], s)));
        Assert.Contains("write '85,2002,2014,2023'",
            Assert.Single(BadEditions([Base("X-5c") with { Editions = "85,2002,2014" }], s)));
        Assert.Contains("write '2002,2014,2023'",
            Assert.Single(BadEditions([Base("X-5k") with { Editions = "2002" }], s)));
        Assert.Single(BadEditions([Base("X-5") with { Editions = "85,1974" }], s));
        Assert.Contains("write '85,2002,2014,2023'",
            Assert.Single(BadEditions([Base("X-5d") with { Editions = "85, 2002, 2014, 2023" }], s)));
        Assert.Contains("write '85,2002,2014,2023'",
            Assert.Single(BadEditions([Base("X-5e") with { Editions = "2002,2014,2023,85" }], s)));
        Assert.Single(BadEditions([Base("X-5f") with { Editions = "85,,2002" }], s));
        Assert.Single(BadEditions([Base("X-5g") with { Editions = "2023,2023" }], s));
        // A rule the newest text lacks: a qualified id, whose band ends at its qualifier.
        Assert.Empty(BadEditions(
            [Base("GR-A.2.5.3-4@2002") with { Editions = "85,2002" }, Base("GR-A.2.5.3-5@2002") with { Editions = "2002" },
             Base("GR-7.3.12-1@2014") with { Editions = "2002,2014" }], s));
        Assert.Contains("write '85,2002'",
            Assert.Single(BadEditions([Base("GR-A.2.5.3-4@2002") with { Editions = "85,2002,2014,2023" }], s)));
        Assert.Contains("starts after 2002",
            Assert.Single(BadEditions([Base("GR-A.2.5.3-4@2002") with { Editions = "2014" }], s)));
        Assert.Contains("write '85,2002,2014'",
            Assert.Single(BadEditions([Base("GR-7.3.12-1@2014") with { Editions = "85,2014" }], s)));
        Assert.Contains("is qualified with '2023'",
            Assert.Single(BadEditions([Base("GR-14.9.8.4-2@2023") with { Editions = "2023" }], s)));
        Assert.Contains("is qualified with '85'",
            Assert.Single(BadEditions([Base("GR-14.9.8.4-2@85") with { Editions = "85" }], s)));
        Assert.Contains("more than one",
            Assert.Single(BadEditions([Base("GR-1-1@2002@2002") with { Editions = "2002" }], s)));
        Assert.Empty(BadEditions(
            [Base("X-5h") with { Editions = "85,2002,2014,2023" }, Base("X-5i") with { Editions = "2014,2023" },
             Base("X-5j") with { Editions = "2023" }], s));

        // A facility whose window lacks an edition of the row's band (from the early function
        // bands): with ABS existing from 2014, a 2002 start is refused and a 2014 start passes; a facility no register holds is
        // refused; a row that names none is not read.
        string[]? Abs2014(string facility) => facility == "function:ABS" ? ["2014", "2023"] : null;
        Assert.Contains("exist at 2002", Assert.Single(FacilityProblems(
            [Base("X-5l") with { Facility = "function:ABS", Editions = "2002,2014,2023" }], s, Abs2014)));
        Assert.Contains("names nothing", Assert.Single(FacilityProblems(
            [Base("X-5m") with { Facility = "function:NOSUCH", Editions = "2014,2023" }], s, Abs2014)));
        Assert.Empty(FacilityProblems(
            [Base("X-5n") with { Facility = "function:ABS", Editions = "2014,2023" },
             Base("X-5o0") with { Facility = "", Editions = "85,2002,2014,2023" }], s, Abs2014));
        var absOnly = new Dictionary<string, string>(StringComparer.Ordinal) { ["15.7"] = "ABS" };

        // A rule whose band starts after an edition states it word for word (kb/Work PB3321): with ABS introduced at 2002 and its
        // 2002 text carrying the sentence, a 2014 start is refused, a 2002 start passes, and a sentence the 2002 text lacks passes.
        string? Rule(string section, int number) => "Argument-1 shall be class numeric.";
        string? Abs2002(string edition, string name) =>
            edition == "2002" ? SpecClauseText.Norm("1) Argument-1 shall be class numeric. 2) more") : null;
        var late = LateFunctionBands(
            [Base("AR-15.7.3-1") with { Section = "15.7.3", Editions = "2014,2023" }], s, absOnly, _ => 2002, Rule, Abs2002, out int lateScanned);
        Assert.Contains("2002 text states the rule word for word", Assert.Single(late));
        Assert.Equal(1, lateScanned);
        Assert.Empty(LateFunctionBands(
            [Base("AR-15.7.3-2") with { Section = "15.7.3", Editions = "2002,2014,2023" }], s, absOnly, _ => 2002, Rule, Abs2002, out _));
        Assert.Empty(LateFunctionBands(
            [Base("AR-15.7.3-3") with { Section = "15.7.3", Editions = "2014,2023" }], s, absOnly, _ => 2002,
            (_, _) => "Argument-1 shall be class alphabetic.", Abs2002, out _));

        // A screen-module rule whose band starts before the screen facility: refused at 85, passed from
        // 2002; a CONFORMS row naming A.4.2 is a shared rule, and A.4.21 is not A.4.2.
        Assert.Contains("exists from 2002", Assert.Single(EarlyScreenModuleBands(
            [Base("X-5o") with { Verdict = "DOCUMENTED-NON-SUPPORT", Editions = "85,2002,2014,2023", Notes = "Annex A.4.2 is optional" }],
            s, "2002")));
        Assert.Empty(EarlyScreenModuleBands(
            [Base("X-5p") with { Verdict = "DOCUMENTED-NON-SUPPORT", Editions = "2002,2014,2023", Notes = "Annex A.4.2 is optional" },
             Base("X-5q") with { Verdict = "CONFORMS", Editions = "85,2002,2014,2023", Notes = "A.4.2 shared with data items" },
             Base("X-5r") with { Verdict = "DOCUMENTED-NON-SUPPORT", Editions = "85,2002,2014,2023", Notes = "Annex A.4.21" }],
            s, "2002"));

        // ⛔ DIFFERENTIAL-ONLY COVERAGE. A characterization snapshot alone, and a *_MatchesLegacy test alone, are both real
        // shapes — the first Phase-B batch produced seven of them before this rule existed. Neither may close a
        // row, so the derived state is GAP and a row asserting OK on that basis is caught twice over.
        Judged Covered(string id, string testRef) => Says(Base(id) with
        {
            Verdict = "CONFORMS", CodeLocation = "scripts/spec/inventory_schema.py", TestRef = testRef,
        }, "OK");
        Assert.Single(DifferentialOnlyCoverage([Covered("X-5a", "characterization:positive/char_arithmetic")], s));
        Assert.Single(DifferentialOnlyCoverage(
            [Covered("X-5b", "conformance-test:IntrinsicFunctionDifferentialTests.ExactFamily_MatchesLegacy")], s));
        Assert.Single(BadStates([Covered("X-5c", "characterization:positive/char_arithmetic")], s));   // OK asserted; GAP derived

        // …but the SAME row also citing one spec-derived test is fine: corroboration is welcome, it just cannot
        // be the whole basis.
        Assert.Empty(DifferentialOnlyCoverage(
            [Covered("X-5d", "characterization:positive/char_arithmetic; conformance:cases/15.63.4-Returned-value-rules/da2_function_as_text")], s));
        Assert.Empty(BadStates([Covered("X-5e", "characterization:positive/char_arithmetic; conformance:cases/15.63.4-Returned-value-rules/da2_function_as_text")], s));

        // ⛔ A KEPT rule's state is its CHAIN's, evaluated at its own edition: OK only when it carries into
        // a rule, that rule is OK, and its band places the chain's test at the older edition; AND it carries a witness of
        // its own, a spec-derived test-ref (kb/Work PB5675: one rule for every older edition). Each way to fail is a GAP.
        var older = TraceabilityInventory.Editions[0];
        var kept = Base("1985-X-1") with
        {
            Next = new(s.ChainedKind, ["X-6"]), TestRef = "conformance:cases/15.63.4-Returned-value-rules/da2_function_as_text",
        };
        TraceabilityInventory.Row Target(string editions, string verdict = "CONFORMS") => Base("X-6") with
        {
            Verdict = verdict, CodeLocation = "scripts/spec/inventory_schema.py", Editions = editions,
            TestRef = "repo-drift:SpecTraceabilityInventoryDriftTests.EveryRuleState_AgreesWithThePythonView",
        };
        IReadOnlyDictionary<string, (TraceabilityInventory.Row, string)> At(TraceabilityInventory.Row t) =>
            new Dictionary<string, (TraceabilityInventory.Row, string)> { ["X-6"] = (t, DerivedState(t, s)) };
        string older85 = older.Spelling + s.EditionsSeparator + "2023";
        Assert.Equal("OK", StateAt(kept, older, s, At(Target(older85))));
        Assert.Equal("GAP", StateAt(kept with { TestRef = "" }, older, s, At(Target(older85))));  // no witness of its own at its edition
        Assert.Equal("GAP", StateAt(kept with { TestRef = "characterization:positive/char_arithmetic" }, older, s, At(Target(older85))));  // a differential is none
        Assert.Equal("GAP", StateAt(kept, older, s, At(Target("2023"))));                       // the test is not placed at the older edition
        Assert.Equal("GAP", StateAt(kept, older, s, At(Target(older85, verdict: ""))));          // the chain's newest rule is not OK
        Assert.Equal("GAP", StateAt(kept, older, s, new Dictionary<string, (TraceabilityInventory.Row, string)>()));   // it carries into no rule of the next edition
        Assert.Equal("GAP", StateAt(kept with { Next = new(s.ChainedKind, []) }, older, s, At(Target(older85))));
        // a CHANGED row is judged on its own fields, and so is the newest edition's whatever its record says
        var evidenced = Target("2023");
        Assert.Equal("GAP", StateAt(kept with { Next = new("CHANGED", ["X-6"]) }, older, s, At(Target(older85))));
        Assert.Equal("OK", StateAt(evidenced with { Next = new("CHANGED", ["X-6"]) }, older, s, At(evidenced)));
        Assert.Equal("OK", StateAt(evidenced with { Next = kept.Next }, TraceabilityInventory.Newest, s, At(evidenced)));
        Assert.Equal("GAP", StateAt(evidenced with { Next = kept.Next }, older, s, At(evidenced)));

        // CONFORMS-but-untested: verdict recordable, row NOT closed. This is the category the split exists for.
        Assert.Empty(MissingEvidence(
            [Base("X-5f") with { Verdict = "CONFORMS", CodeLocation = "scripts/spec/inventory_schema.py" }], s));
        Assert.Empty(BadStates(
            [Says(Base("X-5g") with { Verdict = "CONFORMS", CodeLocation = "scripts/spec/inventory_schema.py" }, "GAP")], s));

        // A code-location whose FILE is gone, and one whose SYMBOL is gone from a file that still exists.
        Assert.Single(UnresolvedCodeLocations(
            [Base("X-6") with { CodeLocation = "src/WiseOwl.Cobol.Compiler/NoSuchFile.cs" }], s, root));
        Assert.Single(UnresolvedCodeLocations(
            [Base("X-7") with { CodeLocation = "scripts/spec/inventory_view.py#NoSuchSymbolAnywhere" }], s, root));
        // A document's location is the Python audit's, even when its file is not in the tree (a rendered view).
        Assert.Empty(UnresolvedCodeLocations(
            [Base("X-7b") with { CodeLocation = "docs/NoSuchRenderedView.md#DOC-A.1-1" }], s, root));

        // Test refs: an unknown form, a golden that does not exist, and an xUnit method that does not exist.
        Assert.Single(UnresolvedTestRefs([Base("X-8") with { TestRef = "vibes:it-looked-right" }], s, root));
        Assert.Single(UnresolvedTestRefs([Base("X-8n") with { TestRef = "nist:IF128A" }], s, root));   // the crosswalk is the one NIST map
        Assert.Single(UnresolvedTestRefs([Base("X-9") with { TestRef = "conformance:cases/14.9.8-COMPUTE/no_such_case" }], s, root));
        Assert.Single(UnresolvedTestRefs(
            [Base("X-10") with { TestRef = "repo-drift:SpecTraceabilityInventoryDriftTests.NoSuchMethod" }], s, root));

        // And the positive controls — the same checkers must PASS on references that really do resolve, or the
        // failures above would prove only that the checker rejects everything.
        Assert.Empty(UnresolvedCodeLocations(
            [Base("X-11") with { CodeLocation = "scripts/spec/inventory_schema.py#state_for" }], s, root));
        Assert.Empty(UnresolvedTestRefs(
            [Base("X-12") with
            {
                TestRef = "repo-drift:SpecTraceabilityInventoryDriftTests.EveryRuleState_AgreesWithThePythonView",
            }], s, root));

        // ⛔ A SYMBOL IN A COMMENT IS NOT A SYMBOL, and a row's prose is read too. Built in a scratch
        // tree so the fixture cannot rot with production code: `Live.cs` holds the symbols in its code and the same
        // kinds of name where the old whole-body word search would have found them.
        string fixture = ScratchDirectory.Create("pb762_");
        try
        {
            Directory.CreateDirectory(Path.Combine(fixture, "src"));
            File.WriteAllText(Path.Combine(fixture, "src", "Live.cs"),
                "// GoneInLineComment\n"
                + "namespace N;\n"
                + "/// <summary>GoneInDocComment</summary>\n"
                + "public sealed class Live\n"
                + "{\n"
                + "    public const string Id = \"listing-directive-2002\";\n"
                + "    /* GoneInBlockComment */\n"
                + "    public void Run() { }\n"
                + "}\n"
                // Names that are in the file's tokens but are not DECLARED there — a call site, a local, and a
                // member that belongs to the OTHER type.
                + "public sealed class Other\n"
                + "{\n"
                + "    public int Elsewhere() { int onlyLocal = 0; CalledNotDeclared(); return onlyLocal; }\n"
                + "}\n");
            File.WriteAllText(Path.Combine(fixture, "src", "Rules.g4"),
                "// lineRule : 'x' ;\n/* blockRule : 'y' ; */\nliveRule : 'z' ;\n");

            List<string> Locs(params string[] refs) =>
                UnresolvedCodeLocations([Base("X-PB762") with { CodeLocation = string.Join(s.CodeLocationSeparator, refs) }], s, fixture);

            // The negatives: a name that is only a comment (line, doc, block) in C#, only a comment in a grammar,
            // a member of a type that does not have it (never declared, and declared on the OTHER type).
            Assert.Equal(8, Locs("src/Live.cs#GoneInLineComment", "src/Live.cs#GoneInDocComment",
                "src/Live.cs#GoneInBlockComment", "src/Rules.g4#lineRule", "src/Rules.g4#blockRule",
                "src/Live.cs#Live.NoSuchMember", "src/Live.cs#Live.Elsewhere", "src/Live.cs#Other.Run").Count);
            // The positive controls: a member, a qualified member, a fully qualified member, a type, a name the file
            // only uses (a call site cites the file that uses it), a string-literal anchor and a grammar rule.
            Assert.Empty(Locs("src/Live.cs#Run", "src/Live.cs#Live.Run", "src/Live.cs#N.Live.Run",
                "src/Live.cs#Other.Elsewhere", "src/Live.cs#Other", "src/Live.cs#CalledNotDeclared",
                "src/Live.cs#listing-directive-2002", "src/Rules.g4#liveRule"));

            List<string> Notes(string notes) => UnresolvedNotesLocations(
                [Base("X-PB762") with { Notes = notes }], s, fixture);
            string mark = s.RetiredWitnessMark;

            // A stale spelling in the prose, in a file that is gone, and in a comment: three failures.
            Assert.Single(Notes("It is done in src/Live.cs#Absent today."));
            Assert.Single(Notes("It is done in src/Live.cs#GoneInLineComment today."));
            Assert.Single(Notes("It is done in src/Gone.cs#Run today."));
            // A live spelling passes, a bare name is not a location, and a retired symbol behind its mark is history.
            Assert.Empty(Notes("It is done in src/Live.cs#Run, and in src/Live.cs#Live.Run."));
            Assert.Empty(Notes("The old Absent method is gone."));
            Assert.Empty(Notes($"It is done in src/Live.cs#Run. {mark} src/Live.cs#Absent (moved)"));
            // …and only what FOLLOWS the first mark is history: a stale spelling in front of it is still prose.
            Assert.Single(Notes($"Stale src/Live.cs#Absent here. {mark} src/Live.cs#Absent (moved)"));
        }
        finally
        {
            ScratchDirectory.Remove(fixture);
        }

        // ⛔ A DELETED GRAMMAR RULE IS NAMED IN NO ROW'S PROSE. One row's mark records the rule as
        // retired; ANOTHER row's prose still describes the mechanism through it. Built from planted rows and planted
        // grammar text, so the fixture cannot rot with the production grammar.
        {
            string retireMark = s.RetiredWitnessMark;
            TraceabilityInventory.Row Retiring() => Base("X-PB3848-a") with
            {
                Notes = $"Prose. {retireMark} src/Gone/Grammar.g4#goneRule (the rule was deleted)",
            };
            IReadOnlyList<string> liveGrammar = ["liveRule : 'z' ;"];

            // The negative: a second row's prose names the rule the first row's mark retires.
            Assert.Contains("X-PB3848-b", Assert.Single(RetiredGrammarRulesNamedInProse(
                [Retiring(), Base("X-PB3848-b") with { Notes = "The phrase is the goneRule alternative." }], s, liveGrammar)));
            // The retiring row's own prose too: the writer enforces it at record time, the sweep at every build.
            Assert.Single(RetiredGrammarRulesNamedInProse(
                [Base("X-PB3848-a") with { Notes = $"goneRule is described here. {retireMark} a.g4#goneRule (deleted)" }], s, liveGrammar));
            // The positive controls: the same name behind a mark is history; a grammar file that still has the rule
            // (it moved) makes it live; a longer identifier is not the name; a rule no mark retires is not swept.
            Assert.Empty(RetiredGrammarRulesNamedInProse(
                [Retiring(), Base("X-PB3848-c") with { Notes = $"Fine. {retireMark} b.g4#other (moved) and goneRule is history here" }], s, liveGrammar));
            Assert.Empty(RetiredGrammarRulesNamedInProse(
                [Retiring(), Base("X-PB3848-d") with { Notes = "The goneRule alternative." }], s, ["goneRule : 'x' ;"]));
            Assert.Empty(RetiredGrammarRulesNamedInProse(
                [Retiring(), Base("X-PB3848-e") with { Notes = "goneRuleTwo and prefixgoneRule are other names." }], s, liveGrammar));
            Assert.Empty(RetiredGrammarRulesNamedInProse(
                [Base("X-PB3848-f") with { Notes = "The unretiredRule alternative." }], s, liveGrammar));
        }

        // ── kind-DOC rows: the register anchor, and what a DOC row costs ─────────────────────────────
        //
        // A DOC row is an obligation to DOCUMENT an implementor-defined element (ISO §2023:4.2.5), so its evidence is
        // a §7 determination filed under its own item PLUS a site in the compiler PLUS a spec-derived test. Each
        // of the three is driven separately below, and each positive control shows the checker discriminating.
        const string Anchor = "docs/CONFORMANCE.md#DOC-A.1-19";
        const string Src = "src/WiseOwl.Cobol.Runtime/Control/ProgramTable.cs#CancelNode";
        TraceabilityInventory.Row Doc(string id) => new(id, "A.1", "DOC", 19,
            "CANCEL statement (result of canceling a non-COBOL program)", "CONFORMS", "", "", "", "", "");

        // A src site and no register anchor at all: the determination is unlocatable.
        Assert.Single(MisanchoredRows([Doc("DOC-A.1-19") with { CodeLocation = Src }], s));
        // ⛔ THE A11 SHAPE — the anchor of a DIFFERENT item. `#DOC-A.1-18` is a real anchor of a real row, so
        // nothing about it is malformed; it is simply not THIS row's, and only a COMPUTED anchor can see that.
        Assert.Single(MisanchoredRows(
            [Doc("DOC-A.1-19") with { CodeLocation = $"docs/CONFORMANCE.md#DOC-A.1-18; {Src}" }], s));
        // …and the control: its own anchor passes, so the two failures above are not blanket rejection.
        Assert.Empty(MisanchoredRows([Doc("DOC-A.1-19") with { CodeLocation = $"{Anchor}; {Src}" }], s));
        // A non-DOC row is untouched by the anchor rule — adding a kind must not retroactively bind 4,089 others.
        Assert.Empty(MisanchoredRows([Base("X-13") with { Verdict = "CONFORMS", CodeLocation = Src }], s));

        // ⛔ `#7`: the fragment five live rows carried, which the resolver satisfies against the digit 7 anywhere
        // in the file. And the bare path, which is the same defect resolving on File.Exists alone.
        Assert.Single(BadAnchorFragments([Doc("DOC-A.1-19") with { CodeLocation = "docs/CONFORMANCE.md#7" }], s));  // citation-audit: example
        Assert.Single(BadAnchorFragments([Doc("DOC-A.1-19") with { CodeLocation = Anchor[..Anchor.IndexOf('#')] }], s));
        // The controls: every anchor space the document really has stays legal — §7's item rows, §1's §2023:4.2.16
        // summary, §5's Annex A.4 rows — and a file that is not anchored is not policed.
        Assert.Empty(BadAnchorFragments([Doc("DOC-A.1-19") with { CodeLocation = Anchor }], s));
        Assert.Empty(BadAnchorFragments(
            [Base("X-14") with { CodeLocation = "docs/CONFORMANCE.md#4.2.16" }], s));  // citation-audit: example
        Assert.Empty(BadAnchorFragments(
            [Base("X-15") with { CodeLocation = "docs/CONFORMANCE.md#A.4.9" }], s));
        Assert.Empty(BadAnchorFragments([Base("X-16") with { CodeLocation = Src }], s));

        // OBSERVABLE but untested, asserted OK — the ordinary §1(c) failure, on a DOC row.
        Assert.Single(BadStates(
            [Says(Doc("DOC-A.1-19") with { CodeLocation = $"{Anchor}; {Src}" }, "OK")], s));
        // ⛔ NO POLICY ARM. A row whose ONLY location is its register anchor does not close — not with no test,
        // and not with a spec-derived one either. Closing it would widen the design doc §1(a) definition of DONE
        // (a traceability link into src/WiseOwl.Cobol.*, or a recorded owner non-support decision), and that is the
        // owner's completion metric, not an agent's (kb/Work PB280 Q2). Both arms are driven, because the
        // second is the one a future "it has a test, surely it closes" reading would break.
        Assert.Single(BadStates([Says(Doc("DOC-A.1-19") with { CodeLocation = Anchor }, "OK")], s));
        Assert.Single(BadStates(
            [Says(Doc("DOC-A.1-19") with
            {
                CodeLocation = Anchor, TestRef = "conformance:cases/14.9.5-CANCEL/pb154_cancel_active",
            }, "OK")], s));
        // A code location outside src/WiseOwl.Cobol.* is not an implementing site: tooling, scripts and test harness
        // code are not the compiler, so a row resting on one is as unobservable as one resting on nothing.
        Assert.Single(BadStates(
            [Says(Doc("DOC-A.1-19") with
            {
                CodeLocation = $"{Anchor}; tools/ArchCensus/Program.cs#Main",
                TestRef = "conformance:cases/14.9.5-CANCEL/pb154_cancel_active",
            }, "OK")], s));
        // ✔ And the shape that DOES close: own anchor + a greenfield site + a spec-derived test.
        Assert.Empty(BadStates(
            [Says(Doc("DOC-A.1-19") with
            {
                CodeLocation = $"{Anchor}; {Src}", TestRef = "conformance:cases/14.9.5-CANCEL/pb154_cancel_active",
            }, "OK")], s));
        // …which is also the row `DifferentialOnlyCoverage` must leave alone — no kind exemption exists there,
        // and none is needed, because every closing DOC row carries a spec-derived test like every other row.
        Assert.Empty(DifferentialOnlyCoverage(
            [Says(Doc("DOC-A.1-19") with
            {
                CodeLocation = $"{Anchor}; {Src}", TestRef = "conformance:cases/14.9.5-CANCEL/pb154_cancel_active",
            }, "OK")], s));

        // ── the anchor is owed by the rows with a determination to point at, and the REGISTER decides ──
        //
        // ⛔ A DOC row a DECLINED module WITHDRAWS has no determination to anchor and nothing implemented to
        // observe: A.1's own preamble makes the item "not required if the optional or processor-dependent
        // feature is not implemented". An anchor rule written where every DOC row is a determination would refuse a batch in which the derived
        // lane stamps items 84, 85, 173 and 86 DOCUMENTED-NON-SUPPORT.
        //
        // ⛔ AND THE DISCRIMINATOR IS THE §7 ROW, NOT THE VERDICT (kb/Work PB280 Q1). Both cases below carry
        // DOCUMENTED-NON-SUPPORT and differ ONLY in whether the register documents the item, so a predicate
        // keyed on the verdict passes the first and silently excuses the second. The fabricated register is two
        // literal ids, because the pair has to be driven in one place to be a pair at all.
        var reg = s with { RegisterItems = new HashSet<string>(StringComparer.Ordinal) { "DOC-A.1-127" } };
        TraceabilityInventory.Row Declined(string id) => Doc(id) with
        {
            Verdict = "DOCUMENTED-NON-SUPPORT",
            Notes = "the conditioning module is Not claimed (docs/CONFORMANCE.md §5)",
            CodeLocation = "",
        };
        Assert.Empty(MisanchoredRows([Declined("DOC-A.1-19")], reg));
        // …AND THE EXEMPTION IS NOT AN ESCAPE. Without its module's WITNESS the row still does not close, so a
        // module cannot move the burn-down by being declined — the §1(c) rule survives the carve-out intact.
        Assert.Single(BadStates([Says(Declined("DOC-A.1-19"), "OK")], reg));
        // The pairing that proves the exemption DISCRIMINATES rather than blanket-disabling the check: the same
        // absent anchor on a CONFORMS row is still caught (driven above), and the declined row closes exactly
        // when its witness arrives.
        Assert.Single(MisanchoredRows([Doc("DOC-A.1-19") with { CodeLocation = "" }], reg));
        Assert.Empty(BadStates(
            [Says(Declined("DOC-A.1-19") with
            {
                TestRef = "conformance:cases/14.9.5-CANCEL/pb154_cancel_active",
            }, "OK")], reg));

        // ⛔ THE DOCUMENTED DECLINE — same verdict, and §7 DOES carry the row. Item 127 is A.1-optional and its
        // determination opens "Not provided.", so the non-provision IS the determination: the row owes its
        // anchor, and must name a site to observe, exactly as a CONFORMS row does. Under a verdict-keyed
        // predicate every assertion below passes vacuously.
        const string Anchor127 = "docs/CONFORMANCE.md#DOC-A.1-127";
        TraceabilityInventory.Row Documented(string loc) => Doc("DOC-A.1-127") with
        {
            Verdict = "DOCUMENTED-NON-SUPPORT",
            Notes = "kb/Work PB280 Q1 — the OPTIONAL element is not provided; §7 records it",
            CodeLocation = loc,
        };
        Assert.Single(MisanchoredRows([Documented("")], reg));
        Assert.Single(MisanchoredRows([Documented($"docs/CONFORMANCE.md#DOC-A.1-19; {Src}")], reg));
        Assert.Empty(MisanchoredRows([Documented($"{Anchor127}; {Src}")], reg));
        // The anchor alone does not close it — PB280 Q2, answered NO: a row with nothing observable stays a GAP
        // whatever its test-ref, and that is the same rule the CONFORMS arm pays above.
        Assert.Single(BadStates(
            [Says(Documented(Anchor127) with { TestRef = "conformance:cases/14.9.5-CANCEL/pb154_cancel_active" }, "OK")], reg));
        // ✔ And the shape that DOES close: its own computed anchor, a greenfield site, and a witness.
        Assert.Empty(BadStates(
            [Says(Documented($"{Anchor127}; {Src}") with
            {
                TestRef = "conformance:cases/14.9.5-CANCEL/pb154_cancel_active",
            }, "OK")], reg));

        // ── the DERIVATION: §1.1's signed alternative to a test, and every bound set on it ──
        //
        // ⛔ THE ARMS CANNOT BE FALSIFIED AGAINST TODAY'S DOCUMENT, where every determination is correct.
        // So the register and the Annex A.2 list are FABRICATED here, and every refusal is driven with a
        // positive control beside it — a checker that rejected everything would satisfy the negatives alone.
        var d = s.Derivation!;
        // An OWNER-read signature (no refuter needed): the argued arms below close on the signature alone.
        string signed = d.Signatures.Order(StringComparer.Ordinal).First(k => !d.RefuterSigners.Contains(SignerOf(k)));
        var fakeRegister = new Dictionary<string, ConformanceRegister.DerivationRow>(StringComparer.Ordinal)
        {
            ["DRV-GR-14.9.5.4-11"] = new("DRV-GR-14.9.5.4-11", "undefined-A.2", "A.2 item 4", "…", signed, "—"),
            ["DRV-GR-14.9.5.4-12"] = new("DRV-GR-14.9.5.4-12", "undefined-A.2", "A.2 item 41", "…", signed, "—"),
            ["DRV-GR-14.9.5.4-13"] = new("DRV-GR-14.9.5.4-13", "undefined-A.2", "A.2 item 999", "…", signed, "—"),
            ["DRV-GR-14.9.5.4-14"] = new("DRV-GR-14.9.5.4-14", "unpopulatable-antecedent",
                                         "the two-valued DISPLAY device set", "…", signed, "—"),
            ["DRV-GR-14.9.5.4-15"] = new("DRV-GR-14.9.5.4-15", "unpopulatable-antecedent", "—", "…", signed, "—"),
            ["DRV-GR-14.9.5.4-16"] = new("DRV-GR-14.9.5.4-16", "indistinguishable-consequent",
                                         "GR-14.9.5.4-7", "…", signed, "—"),
            ["DRV-GR-14.9.5.4-17"] = new("DRV-GR-14.9.5.4-17", "indistinguishable-consequent",
                                         "GR-99.99.99.4-1", "…", signed, "—"),
            ["DRV-GR-14.9.5.4-18"] = new("DRV-GR-14.9.5.4-18", "undefined-A.2", "A.2 item 4", "…", "owner: 1999", "—"),
            ["DRV-GR-14.9.5.4-19"] = new("DRV-GR-14.9.5.4-19", "made-it-up", "A.2 item 4", "…", signed, "—"),
        };
        var fakeA2 = new Dictionary<int, IReadOnlySet<string>>
        {
            // -18 is covered so the bad-signature row fails for the SIGNATURE alone: a case with two causes
            // cannot show which check fired.
            [4] = new HashSet<string>(StringComparer.Ordinal) { "GR-14.9.5.4-11", "GR-14.9.5.4-18" },
            [41] = new HashSet<string>(StringComparer.Ordinal) { "GR-14.9.30.4-3" },
        };
        var ds = s with
        {
            Derivation = d with { Register = fakeRegister, Undefined = fakeA2 },
            Catalog = new Dictionary<string, (int Year, string Text)>(StringComparer.Ordinal)
            {
                ["GR-14.9.5.4-7"] = (2023, "…"), ["GR-14.9.5.4-16"] = (2023, "…"), ["GR-14.9.5.4-17"] = (2023, "…"),
                ["DOC-A.1-19"] = (2023, "…"),
            },
        };
        TraceabilityInventory.Row Derived(string id, string subject = "CANCEL statement") => new(
            id, "14.9.5.4", "GR", 11, subject, "CONFORMS",
            "src/WiseOwl.Cobol.Runtime/Control/ProgramTable.cs#CallPointer", "",
            $"docs/CONFORMANCE.md#DRV-{id}", "85,2002,2014,2023", "");

        // ✔ THE SHAPE THAT CLOSES: a resolving verdict, its evidence, and an A.2 arm that mechanically covers
        // this very rule. Driven FIRST, so every refusal below is a discrimination and not a blanket no.
        Assert.Empty(DerivationRefusals(Derived("GR-14.9.5.4-11"), ds));
        Assert.Empty(BadStates([Says(Derived("GR-14.9.5.4-11"), "OK")], ds));
        // …and the two argument arms, likewise accepted when their shape holds.
        Assert.Empty(BadStates([Says(Derived("GR-14.9.5.4-14"), "OK")], ds));
        Assert.Empty(BadStates([Says(Derived("GR-14.9.5.4-16"), "OK")], ds));

        static string[] Codes(List<Refusal> rs) => [.. rs.Select(x => x.Code).Order(StringComparer.Ordinal)];

        // ⛔ DRIFT (ii) — AN A.2 ARM NAMING AN ITEM THAT DOES NOT COVER THIS ROW. Item 41 is a real A.2 item
        // about a real undefined rule; it is simply not THIS one, which only a mechanical resolution can see.
        Assert.Equal(["a2-does-not-cover"], Codes(DerivationRefusals(Derived("GR-14.9.5.4-12"), ds)));
        Assert.Equal(["a2-no-such-item"], Codes(DerivationRefusals(Derived("GR-14.9.5.4-13"), ds)));
        Assert.Single(BadStates([Says(Derived("GR-14.9.5.4-12"), "OK")], ds));

        // ⛔ DRIFT (i) — A DERIVATION ON A ROW WITH AN OBSERVABLE OBLIGATION IS REFUSED. This is the owner's
        // explicit bound: a spec-derived test on the same row REFUTES the claim that none can exist. ⚠ The row
        // still computes OK — on the TEST — so the refusal is only visible in the predicate, which is exactly
        // why `record_verdicts` asks it rather than inferring the bound from the state.
        var tested = Derived("GR-14.9.5.4-11") with { TestRef = "conformance:cases/14.9.5-CANCEL/pb154_cancel_scope" };
        Assert.Equal(["has-spec-derived-test"], Codes(DerivationRefusals(tested, ds)));
        // …and a NON-spec-derived ref does not trip it: a NIST golden is corroboration, not an obligation met.
        Assert.Empty(DerivationRefusals(Derived("GR-14.9.5.4-11") with { TestRef = "characterization:positive/char_arithmetic" }, ds));

        // The remaining four bounds, one row each.
        Assert.Equal(["verdict-does-not-resolve"],
            Codes(DerivationRefusals(Derived("GR-14.9.5.4-11") with { Verdict = "PARTIAL", Notes = "n" }, ds)));
        // ⚙ …and the register is looked up by the COMPUTED key, never by the claimed string — so citing another
        // row's determination is caught as a wrong ANCHOR and cannot smuggle in that row's arm.
        Assert.Equal(["not-computed-anchor"], Codes(DerivationRefusals(
            Derived("GR-14.9.5.4-11") with { Derivation = "docs/CONFORMANCE.md#DRV-GR-14.9.5.4-14" }, ds)));  // citation-audit: example
        Assert.Equal(["bad-signature"], Codes(DerivationRefusals(Derived("GR-14.9.5.4-18"), ds)));
        // ✔ …and EVERY signature the schema lists is accepted (one owner decision each), so
        // a check that compared against one literal would fail here on the later batch's rows.
        foreach (string signature in d.Signatures)
        {
            var oneSigned = ds with
            {
                Derivation = ds.Derivation! with
                {
                    Register = new Dictionary<string, ConformanceRegister.DerivationRow>(StringComparer.Ordinal)
                    {
                        ["DRV-GR-14.9.5.4-11"] = new("DRV-GR-14.9.5.4-11", "undefined-A.2", "A.2 item 4", "…",
                                                     signature, "—"),
                    },
                },
            };
            Assert.Empty(DerivationRefusals(Derived("GR-14.9.5.4-11"), oneSigned));
        }
        Assert.True(d.Signatures.Count >= 2, "the schema lists every owner decision that signed a §8 row");
        Assert.Equal(["unknown-arm"], Codes(DerivationRefusals(Derived("GR-14.9.5.4-19"), ds)));
        Assert.Equal(["names-shape"], Codes(DerivationRefusals(Derived("GR-14.9.5.4-15"), ds)));
        Assert.Equal(["unknown-rule"], Codes(DerivationRefusals(Derived("GR-14.9.5.4-17"), ds)));
        Assert.Equal(["no-register-row"], Codes(DerivationRefusals(Derived("GR-14.9.5.4-99"), ds)));

        // ⛔ AND THE ORDER THAT KEEPS PB280 Q2 ANSWERED. A kind-DOC row pays its anchor and its observability
        // BEFORE a derivation is consulted, so a row whose only location is its §7 anchor stays a GAP with a
        // perfectly valid derivation attached — the escape cannot be routed around the owner's earlier "no".
        var docReg = new Dictionary<string, ConformanceRegister.DerivationRow>(StringComparer.Ordinal)
        {
            ["DRV-DOC-A.1-19"] = new("DRV-DOC-A.1-19", "indistinguishable-consequent", "GR-14.9.5.4-7", "…",
                                     signed, "—"),
        };
        var docS = s with
        {
            Derivation = d with { Register = docReg, Undefined = fakeA2 },
            Catalog = new Dictionary<string, (int Year, string Text)>(StringComparer.Ordinal)
            {
                ["GR-14.9.5.4-7"] = (2023, "…"), ["GR-14.9.5.4-16"] = (2023, "…"), ["GR-14.9.5.4-17"] = (2023, "…"),
                ["DOC-A.1-19"] = (2023, "…"),
            },
            RegisterItems = new HashSet<string>(StringComparer.Ordinal) { "DOC-A.1-19" },
        };
        const string Drv19 = "docs/CONFORMANCE.md#DRV-DOC-A.1-19";
        Assert.Single(BadStates(
            [Says(Doc("DOC-A.1-19") with { CodeLocation = Anchor, Derivation = Drv19 }, "OK")], docS));
        // ✔ …and the shape that DOES close on a derivation: its own §7 anchor, a greenfield site, no test.
        Assert.Empty(BadStates(
            [Says(Doc("DOC-A.1-19") with { CodeLocation = $"{Anchor}; {Src}", Derivation = Drv19 }, "OK")],
            docS));
        // ⛔ REFUSAL 3 — the same row where §7 does NOT document the item: the documentation obligation is not
        // yet STATED, so there is nothing for a derivation to be about (PB280 Q2's unfalsifiable shape).
        Assert.Equal(["determination-not-stated"], Codes(DerivationRefusals(
            Doc("DOC-A.1-19") with { CodeLocation = $"{Anchor}; {Src}", Derivation = Drv19 },
            docS with { RegisterItems = new HashSet<string>(StringComparer.Ordinal) })));

        // ⛔ A CHAINED (KEPT) ROW CLOSES ON A DERIVATION OF ITS OWN (kb/Work PB5822), judged under its chain and against
        // its OWN edition's catalog, and never on the derivation of the rule it carries into.
        DerivationRule Quoting(string quote) => d with
        {
            Register = new Dictionary<string, ConformanceRegister.DerivationRow>(StringComparer.Ordinal)
            {
                ["DRV-1985-X-1"] = new("DRV-1985-X-1", "undefined-in-rule", $"\"{quote}\"", "…", signed, "—"),
                ["DRV-X-6"] = new("DRV-X-6", "undefined-in-rule", "\"the content is undefined when the operands overlap\"",
                                  "…", signed, "—"),
            },
            Undefined = new Dictionary<int, IReadOnlySet<string>>(),
        };
        var cs = s with
        {
            Derivation = Quoting("the result of the transfer is undefined"),
            Catalog = new Dictionary<string, (int Year, string Text)>(StringComparer.Ordinal)
            {
                ["1985-X-1"] = (1985, "If the operands overlap, the result of the transfer is undefined."),
                ["X-6"] = (2023, "After the move the content is undefined when the operands overlap."),
            },
        };
        var derivedKept = kept with { TestRef = "", Derivation = DerivationAnchor(kept, cs) };   // computed, never typed
        var closedChain = new Dictionary<string, (TraceabilityInventory.Row, string)> { ["X-6"] = (Target(older85), "OK") };
        var openChain = new Dictionary<string, (TraceabilityInventory.Row, string)> { ["X-6"] = (Target(older85), "GAP") };
        Assert.Equal("OK", StateAt(derivedKept, older, cs, closedChain));
        Assert.Empty(DerivationRefusalsAt(derivedKept, older, cs, closedChain));
        // …its chain not closed: GAP, under the stable code, read as "its chain is not closed"
        Assert.Equal("GAP", StateAt(derivedKept, older, cs, openChain));
        var open = DerivationRefusalsAt(derivedKept, older, cs, openChain);
        Assert.Equal(["verdict-does-not-resolve"], Codes(open));
        Assert.Contains("its chain is not closed", open[0].Message, StringComparison.Ordinal);
        // …an arm true only of the 2023 rule it carries into: refused against the row's OWN catalog text
        var targetsQuote = cs with { Derivation = Quoting("the content is undefined when the operands overlap") };
        Assert.Equal(["quote-not-in-rule"], Codes(DerivationRefusalsAt(derivedKept, older, targetsQuote, closedChain)));
        Assert.Equal("GAP", StateAt(derivedKept, older, targetsQuote, closedChain));
        // …beside a spec-derived test-ref of its own: refused (refusal 1); the row closes on the test
        var tested85 = derivedKept with { TestRef = kept.TestRef };
        Assert.Equal(["has-spec-derived-test"], Codes(DerivationRefusalsAt(tested85, older, cs, closedChain)));
        Assert.Equal("OK", StateAt(tested85, older, cs, closedChain));
        // …and never inherited: a target closed on a derivation of its own does not close the row that carries into it
        var derivedTarget = new Dictionary<string, (TraceabilityInventory.Row, string)>
        {
            ["X-6"] = (Target(older85) with { Derivation = DerivationAnchor(Target(older85), cs) }, "OK"),
        };
        Assert.Equal("GAP", StateAt(kept with { TestRef = "" }, older, cs, derivedTarget));
        // …and the newest edition's row, whatever its record says, is judged under a verdict of its own
        Assert.Null(ChainOf(derivedKept, TraceabilityInventory.Newest, cs, closedChain));

        // ⛔ THE SIXTH ARM, `unfalsifiable-under-determination` (kb/Work PB5831): the Names cell is a register key, the arm is
        // argued, so a refuter-bound signature stands only on an UPHELD refuter record of the row.
        string deciding = d.Signatures.Order(StringComparer.Ordinal).First(k => d.RefuterSigners.Contains(SignerOf(k)));
        Schema Under(string names, string refuter = "refute.jsonl") => cs with
        {
            Derivation = cs.Derivation! with
            {
                Register = new Dictionary<string, ConformanceRegister.DerivationRow>(StringComparer.Ordinal)
                {
                    ["DRV-1985-X-1"] = new("DRV-1985-X-1", "unfalsifiable-under-determination", names, "…", deciding, refuter),
                },
                RefuterRecords = f => f == "refute.jsonl"
                    ? new Dictionary<string, string>(StringComparer.Ordinal) { ["1985-X-1"] = "UPHELD" }
                    : null,
            },
            RegisterItems = new HashSet<string>(StringComparer.Ordinal) { "DOC-A.1-197" },
            DeterminationKeys = new HashSet<string>(StringComparer.Ordinal) { "D-NATURAL-BOUNDARY" },
        };
        var ownVerdict = derivedKept with { Next = null, Verdict = "CONFORMS", CodeLocation = "scripts/spec/inventory_schema.py" };
        foreach (string names in new[] { "DOC-A.1-197", "D-NATURAL-BOUNDARY" })
        {
            Assert.Equal("OK", StateAt(derivedKept, older, Under(names), closedChain));      // a chained row
            Assert.Equal("OK", StateAt(ownVerdict, older, Under(names), closedChain));       // an own-verdict row
        }
        Assert.Equal(["determination-not-in-register"], Codes(DerivationRefusalsAt(derivedKept, older, Under("D-NOWHERE"), closedChain)));
        Assert.Equal(["determination-not-in-register"], Codes(DerivationRefusalsAt(ownVerdict, older, Under("D-NOWHERE"), closedChain)));
        Assert.Equal(["no-refuter-record"], Codes(DerivationRefusalsAt(derivedKept, older, Under("DOC-A.1-197", "—"), closedChain)));
        Assert.Equal(["no-refuter-record"], Codes(DerivationRefusalsAt(ownVerdict, older, Under("DOC-A.1-197", "—"), closedChain)));
        Assert.Equal(["names-shape"], Codes(DerivationRefusalsAt(ownVerdict, older, Under("DOC-A.1-197 and the rest"), closedChain)));

        // ⛔ THE SEVENTH ARM, `informative` (kb/Work PB6012): the Names cell describes the standard's own text or explains
        // another rule of the row's edition, ending in a quotation of the row's OWN text; argued, so a refuter-bound
        // signature stands only on an UPHELD refuter record of the row.
        Schema Informing(string names, string refuter = "refute.jsonl") => Under("D-NATURAL-BOUNDARY", refuter) with
        {
            Derivation = Under("D-NATURAL-BOUNDARY", refuter).Derivation! with
            {
                Register = new Dictionary<string, ConformanceRegister.DerivationRow>(StringComparer.Ordinal)
                {
                    ["DRV-1985-X-1"] = new("DRV-1985-X-1", "informative", names, "…", deciding, refuter),
                },
            },
            Catalog = new Dictionary<string, (int Year, string Text)>(cs.Catalog, StringComparer.Ordinal)
            {
                ["1985-GR-X.1-2"] = (1985, "An item is aligned on the boundary the implementor specifies."),
                ["GR-14.9.5.4-7"] = (2023, "If the program to be canceled is not located, no action is taken."),
            },
        };
        // The fabricated row's id, 1985-X-1, is not of the rule-id shape an `explains` takes, so the row that explains
        // itself (`explains-itself`) is the parity fixture's case, which both engines evaluate.
        const string Describes = "describes the standard's kinds of overlap: \"the result of the transfer is undefined\"";
        const string Explains = "explains 1985-GR-X.1-2: \"If the operands overlap, the result\"";
        foreach (string names in new[] { Describes, Explains })
        {
            Assert.Equal("OK", StateAt(derivedKept, older, Informing(names), closedChain));    // a chained row
            Assert.Equal("OK", StateAt(ownVerdict, older, Informing(names), closedChain));     // an own-verdict row
        }
        Assert.Equal(["quote-not-in-rule"], Codes(DerivationRefusalsAt(ownVerdict, older,
            Informing("describes the standard's kinds of overlap: \"the content is undefined when\""), closedChain)));
        Assert.Equal(["unknown-rule"], Codes(DerivationRefusalsAt(ownVerdict, older,
            Informing("explains 1985-GR-X.1-9: \"If the operands overlap, the result\""), closedChain)));
        Assert.Equal(["unknown-rule"], Codes(DerivationRefusalsAt(ownVerdict, older,
            Informing("explains GR-14.9.5.4-7: \"If the operands overlap, the result\""), closedChain)));       // another edition's
        Assert.Equal(["no-refuter-record"], Codes(DerivationRefusalsAt(derivedKept, older, Informing(Describes, "—"), closedChain)));
        Assert.Equal(["names-shape"], Codes(DerivationRefusalsAt(ownVerdict, older,
            Informing("describes the standard's text: \"the result of the transfer is undefined\""), closedChain)));
    }
}
