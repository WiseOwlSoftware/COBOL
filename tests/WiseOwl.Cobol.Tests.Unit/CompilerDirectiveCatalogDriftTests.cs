// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The compiler-directive roster is derived, not hand-kept — these tests are what keeps
/// "derived" true.
///
/// <para>The defect they close: <c>ConditionalCompilationProcessor</c> carried a flat
/// <c>KnownIgnoredDirectives</c> HashSet of directive NAMES with no edition column, so eleven ISO §2023:7.3
/// directives — <c>&gt;&gt;PUSH</c>, <c>&gt;&gt;POP</c> and <c>&gt;&gt;DISPLAY</c> among them — compiled clean at
/// <c>--std 85</c>, an edition that has no compiler directives at all, while their siblings from the same
/// Annex E.2 item 5 list drew COBOL0900. A name set cannot be wrong about an edition it does not record, and
/// nothing could have failed. Now the roster IS the <c>directiveWords</c> column of
/// <c>tests/version-matrix/constructs/</c>, and <see cref="Roster_Matches_TheSpecSection"/> re-derives it
/// from §2023:7.3 itself, so a directive added to the standard's clause list without a row is a red test rather than
/// a silent under-rejection.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class CompilerDirectiveCatalogDriftTests
{
    /// <summary>Every clause under ISO §2023:7.3 whose heading names a directive — the spec's own roster.</summary>
    private static Dictionary<string, string> SpecDirectives()
    {
        string path = TestRepo.Specs("ISO_COBOL_2023.md");
        Assert.True(File.Exists(path),
            $"the ISO transcription is missing: {path} — run `git submodule update --init --recursive`");
        var found = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (Match m in Regex.Matches(File.ReadAllText(path),
                     @"^#{4}\s+(7\.3\.\d+)\s+(.+?)\s+directive\s*$", RegexOptions.Multiline))
        {
            // "SOURCE FORMAT directive" — the directive is headed by its FIRST word (§2023:7.3.3 SR6: compiler-
            // instruction opens with ONE compiler-directive word; FORMAT and IS are optional words in the
            // §2023:7.3.24.2 general format).
            string word = m.Groups[2].Value.Split(' ')[0].Trim();
            found[word] = m.Groups[1].Value;
        }

        return found;
    }

    /// <summary>
    /// THE spec-derived check: every §2023:7.3.x directive the standard defines has a catalog row, and every row
    /// the catalog claims is a §2023:7.3 directive is one — except the two Annex E.2 item 21 directives the 2023
    /// text REMOVED, which by construction have no §2023:7.3 clause to be found in and are named here so the
    /// exemption is explicit rather than a silently loose comparison.
    /// </summary>
    [Fact]
    public void Roster_Matches_TheSpecSection()
    {
        var spec = SpecDirectives();
        var catalog = CompilerDirectiveCatalog.Words.ToHashSet(StringComparer.Ordinal);

        // Removed in 2023 (Annex E.2 item 21): still recognized, and still gated, at the editions that HAD them,
        // so they are catalog rows with no 2023 clause. Every other exemption is a bug.
        string[] removedIn2023 = ["FLAG-85", "FLAG-NATIVE-ARITHMETIC"];
        foreach (string w in removedIn2023)
            Assert.True(CompilerDirectiveCatalog.Find(w)?.RemovedIn == 2023,
                $"{w} is exempted from the §2023:7.3 roster check because Annex E.2 item 21 removed it in 2023 — "
                + "its row must say so");

        var missing = spec.Keys.Where(w => !catalog.Contains(w)).Order(StringComparer.Ordinal).ToList();
        Assert.True(missing.Count == 0,
            $"ISO §2023:7.3 defines {spec.Count} directives; these have NO the construct catalogue row and are therefore "
            + $"ungated at every edition: [{string.Join(", ", missing)}] — add a row with directiveWords and "
            + "re-run scripts/gen-constructs.ps1");

        // The reverse direction is asked PER ROW, not per word: §2023:7.3.16's construct is spelled
        // >>IF / >>ELSE / >>END-IF and §2023:7.3.13's is >>EVALUATE / >>WHEN / >>END-EVALUATE, so the companion words
        // have no clause heading of their own and must not be — a bare >>ELSE is not a directive. What must
        // hold is that every ROW is anchored: at least one of its words heads a §2023:7.3 clause.
        var unanchored = ConstructRegistry.Entries
            .Where(e => e.DirectiveWords.Count > 0 && e.RemovedIn != 2023
                        && !e.DirectiveWords.Any(spec.ContainsKey))
            .Select(e => $"{e.Id} [{string.Join("/", e.DirectiveWords)}]").Order(StringComparer.Ordinal).ToList();
        Assert.True(unanchored.Count == 0,
            $"these rows claim directive words that head NO ISO §2023:7.3 clause: [{string.Join(", ", unanchored)}] "
            + "— §2023:7.3.3 SR9 reserves >>IMP for implementor directives, so a non-standard word needs either a "
            + "clause or a written exemption here");
    }

    /// <summary>
    /// The clause a row cites is the clause the spec puts the directive in. The PUSH/POP pairing is the reason
    /// this is a test and not a reading: §2023:7.3.20 is POP and §2023:7.3.22 is PUSH, the reverse of the order the old
    /// code comment listed them in.
    /// </summary>
    [Fact]
    public void EveryRow_CitesItsOwnClause()
    {
        var wrong = new List<string>();
        foreach (var (word, clause) in SpecDirectives())
            // The clause number stands whole: §2023:7.3.1 is not cited by §2023:7.3.10.
            if (CompilerDirectiveCatalog.Find(word) is { } row
                && !System.Text.RegularExpressions.Regex.IsMatch(row.Citation, "§2023:" + System.Text.RegularExpressions.Regex.Escape(clause) + @"(?![\d.]*\d)"))
                wrong.Add($"{word} is §2023:{clause} but its row cites \"{row.Citation}\"");

        Assert.True(wrong.Count == 0, string.Join("\n", wrong));
    }

    /// <summary>Structural sanity: a directive word heads at most one row, and every row that claims words
    /// gates them with the edition band the registry funnel emits.</summary>
    [Fact]
    public void Structural_Sanity()
    {
        var words = CompilerDirectiveCatalog.Words.ToList();
        Assert.True(words.Count >= 17, $"only {words.Count} directive words — §2023:7.3 defines 17 directives");
        Assert.All(words, w => Assert.Matches("^[A-Z][A-Z0-9-]*$", w));
        Assert.Equal(words.Count, words.Distinct(StringComparer.Ordinal).Count());
        Assert.All(words, w =>
        {
            var row = CompilerDirectiveCatalog.Find(w)!;
            Assert.Contains(row.DiagnosticCode, new[] { "COBOL0900", "COBOL0902" });
            Assert.InRange(row.IntroducedIn, 2002, 2023);   // COBOL-85 has no compiler directives at all
        });
        Assert.True(CompilerDirectiveCatalog.IsDirective("push"));   // case-insensitive (§2023:8.3.1: words fold)
        Assert.Null(CompilerDirectiveCatalog.Find("IFF"));           // a typo is NOT a directive
    }

    /// <summary>
    /// <c>TextStages.LeftDirectives</c> answers WHICH STAGE OWNS THE LINE; the catalog answers WHETHER THE WORD
    /// MAY APPEAR. They are different questions, but a word left for a downstream stage that has no
    /// catalog row would sail past the gate — so the subset relation is asserted, not assumed.
    /// </summary>
    [Fact]
    public void LeftDirectives_AreAllCatalogRows()
    {
        var orphans = WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives
            .Where(w => !CompilerDirectiveCatalog.IsDirective(w)).Order(StringComparer.Ordinal).ToList();
        Assert.True(orphans.Count == 0,
            $"TextStages.LeftDirectives holds [{string.Join(", ", orphans)}] with no catalog row — those lines "
            + "would reach their stage with no edition gate");
    }

    /// <summary>
    /// The behavioural proof, and the one that fails if the table is ignored: at <c>--std 85</c> EVERY
    /// recognized directive word is rejected, because COBOL-85 has no compiler directives. A green gate that
    /// never looked at what changed proves nothing (feedback_green_gates_arent_evidence), so this drives the
    /// real text-manipulation stage rather than inspecting the table.
    /// </summary>
    [Fact]
    public void EveryDirective_IsRejectedAt85()
    {
        var silent = new List<string>();
        foreach (string word in CompilerDirectiveCatalog.Words)
        {
            var bag = new DiagnosticBag();
            ConditionalCompilationProcessor.Process(
                $">>{word} ALL\nIDENTIFICATION DIVISION.\n", WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives,
                bag, "t.cob", dialectLevel: 85);
            if (!bag.Diagnostics.Any(d => d.Code == "COBOL0900")) silent.Add(word);
        }

        Assert.True(silent.Count == 0,
            $"[{string.Join(", ", silent)}] compile clean at --std 85, an edition with no compiler directives "
            + "(ISO §2023:7.3 is a COBOL-2002 introduction) — the PB725 under-rejection has returned");
    }

    /// <summary>At COBOL-85 the reference-format stage does not consume a <c>&gt;&gt;SOURCE FORMAT</c> line: COBOL-85 has no
    /// compiler directive lines, so the line is text where COPY or REPLACE pseudo-text holds it, and the
    /// conditional-compilation driver gates it — COBOL0900 — like every sibling directive. At 2002 the stage consumes it
    /// and the driver never sees it.</summary>
    [Fact]
    public void SourceFormatDirective_IsKeptByTheNormalizerAt85AndGatedByTheDriver()
    {
        const string text = "       >>SOURCE FORMAT IS FREE\n       IDENTIFICATION DIVISION.\n";   // fixed form: in the program-text area
        var kept = new DiagnosticBag();
        string normalized = LogicalLineConverter.NormalizeToFreeForm(text, new ReferenceFormatDiagnostics(85, false, kept), "t.cob");
        Assert.Contains(">>SOURCE", normalized);
        Assert.DoesNotContain(kept.Diagnostics, d => d.Code == "COBOL0900");

        var gated = new DiagnosticBag();
        ConditionalCompilationProcessor.Process(text, WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, gated, "t.cob", dialectLevel: 85);
        Assert.Contains(gated.Diagnostics, d => d.Code == "COBOL0900");

        var ok = new DiagnosticBag();
        string consumed = LogicalLineConverter.NormalizeToFreeForm(text, new ReferenceFormatDiagnostics(2002, false, ok), "t.cob");
        Assert.DoesNotContain(">>SOURCE", consumed);
        Assert.DoesNotContain(ok.Diagnostics, d => d.Code == "COBOL0900");
    }

    // ── The OPERAND column ───────────────────────────────────────────────────────────────────
    //
    // The defect these close: the recognition point had an EDITION column and no OPERAND column, so SEVEN
    // directive lines that violate their own printed general format compiled in silence (>>SOURCE FORMAT
    // UNKNOWN, >>LISTING GARBAGE, >>PUSH/>>POP GARBAGE, >>DISPLAY and >>CALL-CONVENTION with no operand) while
    // six other stages each wrote the same rule again with a diagnostic code of its own. The check is now data
    // on the row; these tests are what keeps it honest — a partition assertion, a WITNESS that the rule really
    // fires through the real stage, and its complement, because a checker that rejects everything would pass a
    // witness-only test (feedback_measure_the_selectors_complement).

    /// <summary>Every directive row declares HOW its operand is checked, and there is no fourth state. A row
    /// that says a stage owns the operand names a stage that exists; a row that says the content is unchecked
    /// says WHY, in a citation — an unchecked operand is a decision on the record, never a silence.</summary>
    [Fact]
    public void EveryDirectiveRow_DeclaresItsOperandSyntax()
    {
        var bad = new List<string>();
        foreach (var row in ConstructRegistry.Entries.Where(e => e.DirectiveWords.Count > 0))
        {
            if (row.DirectiveOperand is not { } s) { bad.Add($"{row.Id}: no directiveOperand"); continue; }
            if (string.IsNullOrWhiteSpace(s.Citation)) bad.Add($"{row.Id}: directiveOperand has no citation");
            switch (s.Form)
            {
                case DirectiveOperandForm.Words when s.Choice.Count == 0 && !s.DirectiveName:
                    bad.Add($"{row.Id}: a words operand admits nothing"); break;
                case DirectiveOperandForm.Stage when
                    typeof(ConditionalCompilationProcessor).Assembly.GetTypes()
                        .All(t => t.Name != s.Owner):
                    bad.Add($"{row.Id}: operand owner '{s.Owner}' is not a type in WiseOwl.Cobol.Frontend"); break;
            }
        }

        Assert.True(bad.Count == 0, string.Join("\n", bad));
    }

    /// <summary>
    /// THE witness, derived from the catalog rather than listed: for every directive whose operand the row
    /// declares as a closed word set, a malformed operand DRIVEN THROUGH THE REAL STAGE draws COBOL1911.
    /// The malformed spelling is derived too — a word the set does not admit, or a literal where the format
    /// writes a name, or nothing where the format requires an operand — so the next directive gets its witness
    /// from its row, with no test edit.
    /// </summary>
    [Fact]
    public void EveryClosedOperandDirective_DiagnosesAMalformedOperand()
    {
        var silent = new List<string>();
        var exempt = new List<string>();
        // Stage-owned operands are a different mechanism with their own per-stage codes (0718 TURN, 1622 FLAG,
        // 1623 COBOL-WORDS, 1619 the conditional-compilation expressions) — not this producer's subject, EXCEPT for
        // PRESENCE: a row that requires an operand (DISPLAY's, §2023:7.3.12.2) has it checked here whoever reads the
        // content.
        foreach (var row in ConstructRegistry.Entries
                     .Where(e => e.DirectiveOperand is { } o && (o.Form != DirectiveOperandForm.Stage || o.OperandRequired)))
        {
            string? malformed = MalformedOperandOf(row.DirectiveOperand!);
            if (malformed is null) { exempt.Add(row.Id); continue; }
            if (!Diagnose(row.DirectiveWords[0], malformed, row.IntroducedIn)
                    .Any(d => d.Code == "COBOL1911"))
                silent.Add($"{row.DirectiveWords[0]} {malformed}".Trim());
        }

        Assert.True(silent.Count == 0,
            $"these directive lines violate their own general format and are accepted in silence: "
            + $"[{string.Join(", ", silent)}] — the PB794 under-rejection has returned");
        // The exemptions are NAMED, so growing the set is a visible edit rather than a quiet one.
        Assert.Equal(["page-directive-2002"], exempt.Order(StringComparer.Ordinal));
    }

    /// <summary>The operand spelling a row's general format does not admit, derived from the row: a word the closed
    /// set does not admit, or nothing where the format requires an operand; null when no malformed operand exists
    /// (PAGE's comment-text-1, §2023:7.3.19.3 SR2).</summary>
    private static string? MalformedOperandOf(DirectiveOperandSyntax s) => s.Form switch
    {
        // A word the set does not admit — for >>CALL-CONVENTION that is an undefined call-convention-name,
        // which names no convention WiseOwl COBOL defines (DOC-A.1-68).
        DirectiveOperandForm.Words => "ZZBOGUS",
        _ when s.OperandRequired => "",
        _ => null,
    };

    /// <summary>ISO §2023:7.2.1: "compiler directives" shall be "syntactically correct in the initial source
    /// text and library text", and the false path of an IF directive is part of it — so the operand column is a
    /// property of the directive line, not of the branch the line is in. Derived from the same rows as the test above:
    /// each malformed operand, written inside an OMITTED branch, still draws COBOL1911, and each conforming one
    /// there still draws nothing.</summary>
    [Fact]
    public void EveryClosedOperandDirective_IsCheckedInAnOmittedBranchToo()
    {
        var silent = new List<string>();
        var rejected = new List<string>();
        foreach (var row in ConstructRegistry.Entries
                     .Where(e => e.DirectiveOperand is { } o && (o.Form != DirectiveOperandForm.Stage || o.OperandRequired)))
        {
            var s = row.DirectiveOperand!;
            string word = row.DirectiveWords[0];
            if (MalformedOperandOf(s) is { } malformed
                && !Diagnose(word, malformed, row.IntroducedIn, omittedBranch: true).Any(d => d.Code == "COBOL1911"))
                silent.Add($"{word} {malformed}".Trim());
            string conforming = s.Form switch
            {
                DirectiveOperandForm.Words when s.Choice.Count > 0 => s.Choice[0],
                DirectiveOperandForm.Words when s.DirectiveName => "LISTING",
                DirectiveOperandForm.Text when s.OperandRequired => "\"x\"",
                _ => "",
            };
            if (s.Form != DirectiveOperandForm.Stage
                && Diagnose(word, conforming, row.IntroducedIn, omittedBranch: true).Any(d => d.Code == "COBOL1911"))
                rejected.Add($"{word} {conforming}".Trim());
        }

        Assert.True(silent.Count == 0,
            $"these directive lines are accepted in silence inside an omitted branch: [{string.Join(", ", silent)}] (ISO §2023:7.2.1)");
        Assert.True(rejected.Count == 0,
            $"these conforming directive lines are rejected inside an omitted branch: [{string.Join(", ", rejected)}]");
    }

    /// <summary>What each STAGE-owned operand's stage reports for a malformed operand, and one operand it accepts — the
    /// two facts the omitted-branch witness below cannot derive from a row (a Stage row's grammar is the stage's own).
    /// A new owner is one entry here and one in <see cref="StageOperandChecks"/>; the test that reads this fails, naming
    /// the owner, until both exist.</summary>
    private static readonly Dictionary<string, (string Code, string Conforming)> StageOwners = new()
    {
        [nameof(TurnDirectiveProcessor)] = ("COBOL0718", "EC-ALL CHECKING ON"),
        [nameof(FlagDirectiveProcessor)] = ("COBOL1622", "ON"),   // "ON" is conforming to all four FLAG directives (ALL, the default, is optional)
        [nameof(CobolWordsDirectiveProcessor)] = ("COBOL1623", "RESERVE \"ZQXWORD\""),
    };

    /// <summary>ISO §2023:7.2.1: every directive row whose operand a DOWNSTREAM stage parses is owned by the
    /// conditional-compilation driver itself (which evaluates it in every branch) or by a stage with a check-only entry
    /// the driver asks in an omitted branch (<see cref="StageOperandChecks"/>). A row whose owner is neither is a
    /// directive whose false-path lines are accepted in silence, found here instead of by a user.</summary>
    [Fact]
    public void EveryStageOwner_HasACheckOnlyEntryOrIsTheDriver()
    {
        var missing = ConstructRegistry.Entries
            .Where(e => e.DirectiveOperand is { Form: DirectiveOperandForm.Stage } o && o.Owner != StageOperandChecks.Driver)
            .Select(e => e.DirectiveOperand!.Owner!)
            .Distinct()
            .Where(owner => !StageOperandChecks.Owners.Contains(owner) || !StageOwners.ContainsKey(owner))
            .ToList();
        Assert.True(missing.Count == 0,
            $"these stages own a directive operand but have no check-only entry (StageOperandChecks) or no witness "
            + $"(StageOwners in this test): [{string.Join(", ", missing)}]");
        Assert.All(StageOperandChecks.Owners, owner => Assert.Contains(owner,
            ConstructRegistry.Entries.Where(e => e.DirectiveOperand is { Form: DirectiveOperandForm.Stage })
                .Select(e => e.DirectiveOperand!.Owner)));
    }

    /// <summary>The witness: for every stage-owned directive row, a malformed operand written inside an OMITTED branch
    /// draws the owning stage's own diagnostic — the one the same line draws compiled — and the stage's conforming
    /// operand there draws no error (a checker that rejected everything would satisfy the first half and reject legal
    /// source, which is the worse defect). Derived from the rows, so a new stage row is witnessed with no edit here beyond
    /// <see cref="StageOwners"/>.</summary>
    [Fact]
    public void EveryStageOwnedOperand_IsSyntaxCheckedInAnOmittedBranchToo()
    {
        var silent = new List<string>();
        var rejected = new List<string>();
        foreach (var row in ConstructRegistry.Entries.Where(e =>
                     e.DirectiveOperand is { Form: DirectiveOperandForm.Stage } o && o.Owner != StageOperandChecks.Driver))
        {
            var (code, conforming) = StageOwners[row.DirectiveOperand!.Owner!];
            string word = row.DirectiveWords[0];
            if (!Diagnose(word, "GARBAGE", row.IntroducedIn, omittedBranch: true).Any(d => d.Code == code))
                silent.Add($"{word} GARBAGE (expected {code})");
            if (Diagnose(word, conforming, row.IntroducedIn, omittedBranch: true).Any(d => d.Severity == DiagnosticSeverity.Error))
                rejected.Add($"{word} {conforming}");
        }

        Assert.True(silent.Count == 0, $"these directive lines are accepted in silence inside an omitted branch: [{string.Join(", ", silent)}] (ISO §2023:7.2.1)");
        Assert.True(rejected.Count == 0, $"these conforming directive lines are rejected inside an omitted branch: [{string.Join(", ", rejected)}]");
    }

    /// <summary>The complement: every directive's own CONFORMING operand — the first alternative its general
    /// format admits — passes. A checker that rejected everything would satisfy the witness test above and
    /// reject legal source everywhere, which is the worse defect of the two.</summary>
    [Fact]
    public void EveryClosedOperandDirective_AcceptsAConformingOperand()
    {
        var rejected = new List<string>();
        foreach (var row in ConstructRegistry.Entries
                     .Where(e => e.DirectiveOperand is { Form: not DirectiveOperandForm.Stage }))
        {
            var s = row.DirectiveOperand!;
            string operand = s.Form switch
            {
                DirectiveOperandForm.Words when s.Choice.Count > 0 => s.Choice[0],
                DirectiveOperandForm.Words when s.DirectiveName => "LISTING",
                DirectiveOperandForm.Text when s.OperandRequired => "\"x\"",
                _ => "",
            };
            foreach (var d in Diagnose(row.DirectiveWords[0], operand, row.IntroducedIn))
                if (d.Code == "COBOL1911")
                    rejected.Add($"{row.DirectiveWords[0]} {operand}".Trim() + $" → {d.Message}");

            // And the omissible half, from the same column: where the printed format leaves an alternative
            // un-underlined (§2023:5.2.3), writing nothing selects it and shall not be diagnosed.
            if (s is { Form: DirectiveOperandForm.Words, ChoiceOmissible: true }
                && Diagnose(row.DirectiveWords[0], "", row.IntroducedIn).Any(d => d.Code == "COBOL1911"))
                rejected.Add($">>{row.DirectiveWords[0]} with the omitted phrase implied");
        }

        Assert.True(rejected.Count == 0, string.Join("\n", rejected));
    }

    /// <summary>A row is a directive FAMILY, and a word of it that writes no operand
    /// (<see cref="DirectiveOperandSyntax.NoOperandWords"/>) is checked centrally whatever the row's Form says about
    /// its other words. Derived from the rows, so the next multi-word directive that declares an operand-less word is
    /// witnessed with no test edit: the word is a word OF ITS ROW, an operand after it draws COBOL1911 through the
    /// real stage, and its complement (the bare word, and the word with an inline comment) does not.</summary>
    [Fact]
    public void EveryNoOperandWord_RejectsAnOperandAndAcceptsTheBareWord()
    {
        var bad = new List<string>();
        int checkedWords = 0;
        foreach (var row in ConstructRegistry.Entries.Where(e => e.DirectiveOperand is { NoOperandWords.Count: > 0 }))
            foreach (string word in row.DirectiveOperand!.NoOperandWords)
            {
                checkedWords++;
                if (!row.DirectiveWords.Contains(word, StringComparer.OrdinalIgnoreCase))
                    bad.Add($"{row.Id}: noOperandWords names '{word}', which is not one of the row's directive words");
                if (!Diagnose(word, "ZZJUNK", row.IntroducedIn).Any(d => d.Code == "COBOL1911"))
                    bad.Add($">>{word} ZZJUNK is accepted in silence (ISO §2023:7.3.3 SR3/SR4)");
                if (Diagnose(word, "", row.IntroducedIn).Any(d => d.Code == "COBOL1911")
                    || Diagnose(word, "*> why", row.IntroducedIn).Any(d => d.Code == "COBOL1911"))
                    bad.Add($">>{word} bare, or with an inline comment, is rejected — §2023:7.3.3 SR3/SR4 allow both");
            }

        Assert.True(checkedWords >= 3, "the IF and EVALUATE rows declare ELSE, END-IF and END-EVALUATE operand-less");
        Assert.True(bad.Count == 0, string.Join("\n", bad));
    }

    /// <summary>§2023:7.3.3 SR3/SR4 — a directive "may be followed only by space characters and an optional inline
    /// comment". Six stages sliced their own operand and none of them knew that, so <c>&gt;&gt;PROPAGATE ON
    /// *&gt; on</c> was REJECTED and <c>&gt;&gt;SOURCE FORMAT FIXED *&gt; switch</c> was not recognized at all —
    /// the following segment was then read in the wrong reference format.</summary>
    [Fact]
    public void InlineComment_IsNotPartOfTheOperand()
    {
        foreach (string line in (string[])["LISTING ON", "PROPAGATE ON", "LEAP-SECOND ON",
                                           "REF-MOD-ZERO-LENGTH ON", "PUSH ALL", "CALL-CONVENTION COBOL"])
        {
            string word = line.Split(' ')[0];
            var diags = Diagnose(word, line[(word.Length + 1)..] + "   *> why", 2023);
            Assert.DoesNotContain(diags, d => d.Code == "COBOL1911");
        }

        // The reference-format stage is the one that consumes its own line, so it is checked through its own
        // stage: the directive is RECOGNIZED with a comment on it, and the following segment switches.
        var bag = new DiagnosticBag();
        string free = LogicalLineConverter.NormalizeToFreeForm(
            ">>SOURCE FORMAT IS FREE *> switch\nIDENTIFICATION DIVISION.\n", new ReferenceFormatDiagnostics(2023, false, bag), "t.cob");
        Assert.DoesNotContain(bag.Diagnostics, d => d.Code == "COBOL1911");
        Assert.DoesNotContain(">>SOURCE", free);   // consumed, so the parser never sees it

        // …and the quote-aware half: the *> inside a literal is data (§2023:8.3.3.1), not a comment.
        Assert.True(CompilerDirectiveLine.TryParse(">>DISPLAY \"a *> b\"", out var d2));
        Assert.Equal("\"a *> b\"", d2.Operand);
        Assert.Equal("DISPLAY", d2.Word);
        // §2023:7.3.3 SR5: the space after the indicator is optional, and its absence is treated as though present.
        Assert.True(CompilerDirectiveLine.TryParse(">> SOURCE FORMAT IS FIXED", "SOURCE", out string op));
        Assert.Equal("FORMAT IS FIXED", op);
    }

    /// <summary>A malformed <c>&gt;&gt;SOURCE FORMAT</c> is diagnosed AND consumed: the line is a directive line
    /// by its word, so leaving it in the text (which would produce <c>COBOL0001: unexpected '&gt;'</c>)
    /// is not the recovery. The reference format in effect is carried on unchanged, because the
    /// directive selected none.</summary>
    [Fact]
    public void MalformedSourceFormat_IsDiagnosedAndConsumed()
    {
        foreach (string operand in (string[])["UNKNOWN", "\"literal\"", "", "FORMAT"])
        {
            var bag = new DiagnosticBag();
            string outp = LogicalLineConverter.NormalizeToFreeForm(
                $">>SOURCE FORMAT {operand}\nIDENTIFICATION DIVISION.\n", new ReferenceFormatDiagnostics(2023, false, bag), "t.cob");
            Assert.Contains(bag.Diagnostics, d => d.Code == "COBOL1911");
            Assert.DoesNotContain(">>SOURCE", outp);
        }
    }

    /// <summary>Drive the REAL text-manipulation stage with one directive line and return what it reported.
    /// The edition is the directive's own introducing one, so the introduction gate never fires and what is
    /// measured is the operand check alone.</summary>
    private static IReadOnlyList<Diagnostic> Diagnose(string word, string operand, int edition, bool omittedBranch = false)
    {
        var bag = new DiagnosticBag();
        string line = $">>{word} {operand}".TrimEnd();
        // The line is in the false path of an IF directive (ISO §2023:7.2.1). The reference-format stage reads every branch
        // (§2023:7.2.1 Step 1: SOURCE FORMAT in a false path is processed) and is fixed form until a directive
        // says otherwise, so its case first switches to free form to make the wrapper's own `>>` lines recognizable.
        if (omittedBranch)
            line = (word == "SOURCE" ? ">>SOURCE FORMAT IS FREE\n" : "") + $">>IF 1 = 2\n{line}\n>>END-IF";
        if (word == "SOURCE")
            LogicalLineConverter.NormalizeToFreeForm(
                line + "\nIDENTIFICATION DIVISION.\n", new ReferenceFormatDiagnostics(edition, false, bag), "t.cob");
        else
            ConditionalCompilationProcessor.Process(
                line + "\nIDENTIFICATION DIVISION.\n", WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, bag, "t.cob",
                dialectLevel: edition);
        return bag.Diagnostics;
    }

    /// <summary>A <c>&gt;&gt;</c> word that is no directive's is refused by name (COBOL9509), which is what catches a typo like
    /// <c>&gt;&gt;IFF</c>, and its line is consumed, so the parser adds no error of its own. In an omitted branch, which is initial
    /// source text (§2023:7.2.1), it is refused alike; <c>&gt;&gt;IMP</c>, whose syntax is the implementor's (§2023:7.3.3 SR9), is
    /// accepted there.</summary>
    [Theory]
    [InlineData(">>IFF X", ">>IFF is not a compiler directive")]
    [InlineData(">>IMP X", "WiseOwl COBOL defines none")]
    [InlineData(">>", "followed by no directive word")]
    public void UnknownDirective_IsRefusedByName(string line, string message)
    {
        var bag = new DiagnosticBag();
        string outp = ConditionalCompilationProcessor.Process(
            line + "\nIDENTIFICATION DIVISION.\n", WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, bag, "t.cob",
            dialectLevel: 2023);
        Assert.DoesNotContain(">>", outp);
        var only = Assert.Single(bag.Diagnostics);
        Assert.Equal("COBOL9509", only.Code);
        Assert.Contains(message, only.Message);

        foreach (int edition in (int[])[2002, 2014, 2023])
        {
            var omitted = DiagnoseOmitted(line, edition);
            if (line.StartsWith(">>IMP", StringComparison.Ordinal)) Assert.Empty(omitted);
            else
            {
                var refused = Assert.Single(omitted);
                Assert.Equal("COBOL9509", refused.Code);
                Assert.Contains(message, refused.Message);
                Assert.Equal(1, refused.Location?.Line);   // the directive's own line, the second, counted from 0
            }
        }

        // COBOL-85 has no compiler directives: the line is program text (§1985:III.2 GRL4.3), left as written.
        var at85 = new DiagnosticBag();
        Assert.Contains(line, ConditionalCompilationProcessor.Process(
            line + "\nIDENTIFICATION DIVISION.\n", WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, at85, "t.cob", dialectLevel: 85));
        Assert.Empty(at85.Diagnostics);
        // …and in a branch the >>IF line leaves out it stays unexamined: the refusal of that line is the only one.
        Assert.Equal("COBOL0900", Assert.Single(DiagnoseOmitted(line, 85)).Code);
    }

    /// <summary>A directive the edition does not have is refused in an omitted branch by the code a compiled branch gives it, and one
    /// it has is accepted there, an obsolete one without its COBOL0903: for every directive word of the catalog and every
    /// edition with directives (§2023:7.2.1, §2002:7.1, §2014:7.2 with the edition's own clause 8.12).</summary>
    [Fact]
    public void DirectiveOfAnotherEdition_IsRefusedInAnOmittedBranch()
    {
        string[] structural = ["IF", "ELSE", "END-IF", "EVALUATE", "WHEN", "END-EVALUATE", "SOURCE"];   // the frame's own, and the reference-format stage's
        var bad = new List<string>();
        int refused = 0;
        foreach (string word in CompilerDirectiveCatalog.Words.Except(structural))
            foreach (int edition in (int[])[2002, 2014, 2023])
            {
                var gate = new[] { "COBOL0900", "COBOL0902" };
                string[] compiled = [.. Diagnose(word, "", edition).Select(d => d.Code).Where(gate.Contains)];
                string[] omitted = [.. DiagnoseOmitted(">>" + word, edition).Select(d => d.Code).Where(c => c is "COBOL0900" or "COBOL0902" or "COBOL0903")];
                refused += omitted.Length;
                if (!compiled.SequenceEqual(omitted)) bad.Add($"{word} at {edition}: compiled [{string.Join(' ', compiled)}], omitted [{string.Join(' ', omitted)}]");
            }
        Assert.True(bad.Count == 0, string.Join('\n', bad));
        // Six words are 2023's alone (COBOL-WORDS, DISPLAY, FLAG-14, POP, PUSH, REF-MOD-ZERO-LENGTH), refused at two editions each;
        // FLAG-02 is refused at 2002, and FLAG-85 and FLAG-NATIVE-ARITHMETIC at 2023.
        Assert.Equal(6 * 2 + 1 + 2, refused);
    }

    /// <summary>An operator or a literal of another edition in the operand of a directive is refused in an omitted branch by the
    /// codes a compiled branch gives it, strict and permissive, and an operand the edition has is refused in neither (kb/Work PB8236;
    /// §2023:7.2.1, §2014:7.2, §2002:7.1). The directive is the same text in both branches.</summary>
    [Fact]
    public void OperandOfAnotherEdition_IsRefusedInAnOmittedBranchAsInACompiledOne()
    {
        // Each operand with the first edition whose text has it (§2023 and §2014:8.7.5, §2023:8.7.2, 8.7.6; a literal of no characters: 2014).
        (string Text, int Since)[] conditions =
        [
            ("1 = 1 XOR 1 = 2", 2023), ("1 = 1 EXCLUSIVE-OR 1 = 2", 2023), ("B\"01\" B-SHIFT-L 1 = B\"10\"", 2023), ("1 <> 2", 2014),
            ("\"\" = \"A\"", 2014), ("N\"\" = N\"A\"", 2014), ("1 = 1 AND NOT 1 = 2", 2002), ("B\"01\" B-AND B\"11\" = B\"01\"", 2002), ("1 <= 2", 2002),
        ];
        (string Text, int Since, int SinceInDefine)[] operands =
        [
            ("B\"01\" B-SHIFT-L 1", 2023, 2023), ("B\"01\" B-SHIFT-RC 1", 2023, 2023), ("B\"01\" B-AND B\"11\"", 2002, 2023), ("(B\"1\")", 2002, 2023),
            ("\"\"", 2014, 2014), ("N\"\"", 2014, 2014), ("B\"1\"", 2002, 2002), ("X\"41\"", 2002, 2002), ("(1 + 2) * 3", 2002, 2002),
        ];
        var lines = new List<(string Text, int Since)>();
        foreach (var (c, since) in conditions)
        {
            lines.Add(($">>IF {c}\n>>END-IF", since));
            lines.Add(($">>EVALUATE TRUE\n>>WHEN {c}\n>>END-EVALUATE", since));
        }
        foreach (var (o, since, sinceInDefine) in operands)
        {
            lines.Add(($">>EVALUATE {o}\n>>WHEN {o}\n>>END-EVALUATE", since));
            lines.Add(($">>DEFINE VV AS {o}", sinceInDefine));
            lines.Add(($">>DEFINE VV AS {o} OVERRIDE", sinceInDefine));
        }
        var bad = new List<string>();
        foreach (var (line, since) in lines)
            foreach (int edition in (int[])[2002, 2014, 2023])
                foreach (bool permissive in (bool[])[false, true])
                {
                    (string, DiagnosticSeverity)[] compiled = [.. DiagnoseIn("1 = 1", line, edition, permissive).Select(d => (d.Code, d.Severity))];
                    (string, DiagnosticSeverity)[] omitted = [.. DiagnoseIn("1 = 2", line, edition, permissive).Select(d => (d.Code, d.Severity))];
                    bool asWritten = edition >= since ? omitted.Length == 0 : omitted.Length > 0 && omitted.All(d => d.Item1 == "COBOL0900");
                    if (!asWritten || !compiled.SequenceEqual(omitted))
                        bad.Add($"{line.ReplaceLineEndings(" / ")} at {edition}{(permissive ? " permissive" : "")}: compiled [{string.Join(' ', compiled)}], omitted [{string.Join(' ', omitted)}]");
                }
        Assert.True(bad.Count == 0, string.Join('\n', bad));
        // COBOL-85 has no directives: the refused >>IF line is the whole report of its omitted branch.
        Assert.All(lines, l => Assert.Equal("COBOL0900", Assert.Single(DiagnoseOmitted(l.Text, 85)).Code));
    }

    /// <summary>A directive whose operand breaks a rule of the directive's own clause is refused in an omitted branch by the codes a
    /// compiled branch gives it (kb/Work PB8237; §2023:7.2.1, §2014:7.2, §2002:7.1): the rules of literals (§2023:7.3.3 SR10), of compile-time
    /// arithmetic and boolean expressions (§2023:7.3.6.2, §2023:7.3.7.2), of constant conditional expressions (§2023:7.3.8.2), of EVALUATE
    /// (§2023:7.3.13.3 SR11, SR12) and of DISPLAY (§2023:7.3.12). ZN is a numeric compilation variable of the text around, whose value an
    /// omitted branch does not read.</summary>
    [Fact]
    public void OperandThatBreaksARuleOfItsDirective_IsRefusedInAnOmittedBranchAsInACompiledOne()
    {
        string[] conditions =
        [
            "1.5E1 + 1 = 1", "SPACE = \"A\"", "\"A\" & \"B\" = \"AB\"", "ZERO + 1 = 1", "2 ** 2 = 4", "ZN + 2 ** 2 = 5", "1 / 0 = 1", "ZN / 0 = 1",
            "1 / (1 - 1) = 1", "ZN + 1 / 0 = 1", "- - 1 = 1", "1,5 = 1", "ZN OF ZM = 1", "ZN(1) = 1", "1 < B\"1\"", "N\"A\" = \"A\"", "ZN + 1 = \"A\"",
            "ZN > \"A\"", "\"A\" > \"B\"", "B\"1\" > B\"0\"", "1 = 2 OR 3", "ZN + 1", "1", "\"A\"", "B\"10\"", "B\"1\" B-AND \"A\" = B\"1\"",
            "B\"1\" B-AND ZERO = B\"1\"", "B\"1\" B-AND ZN = \"A\"", "BN B-AND B\"10\"", "BN B-OR B\"1\" = 1",
        ];
        (string Text, int Since)[] others =
        [
            (">>IF B\"01\" B-SHIFT-L -1 = B\"1\"\n>>END-IF", 2023), (">>IF BN B-SHIFT-L 1.5 = B\"1\"\n>>END-IF", 2023), (">>IF BN B-SHIFT-L ZN = 1\n>>END-IF", 2023),
            (">>EVALUATE 1\n>>WHEN \"A\"\n>>END-EVALUATE", 2002), (">>EVALUATE ZN + 1\n>>WHEN \"A\"\n>>END-EVALUATE", 2002),
            (">>EVALUATE ZN\n>>WHEN 1\n>>WHEN \"A\"\n>>END-EVALUATE", 2002), (">>EVALUATE ZN\n>>WHEN \"A\" THRU \"B\"\n>>END-EVALUATE", 2002),
            (">>EVALUATE 1\n>>WHEN 1 THRU \"A\"\n>>END-EVALUATE", 2002), (">>EVALUATE SPACE\n>>WHEN 1\n>>END-EVALUATE", 2002),
            (">>EVALUATE TRUE\n>>WHEN 1\n>>END-EVALUATE", 2002), (">>EVALUATE ZN\n>>WHEN ZN THRU ZN\n>>WHEN \"A\"\n>>END-EVALUATE", 2002),
            (">>DEFINE VV AS SPACE", 2002), (">>DEFINE VV AS 1 / 0", 2002), (">>DEFINE VV AS ZN ** 2", 2002), (">>DEFINE VV AS \"A\" & \"B\"", 2002),
            (">>DISPLAY SPACE", 2023), (">>DISPLAY \"A\" (1 / 0)", 2023), (">>DISPLAY ZN + 2 ** 2", 2023), (">>DISPLAY \"A\" UPON WIBBLE", 2023),
            (">>DISPLAY \"A\" UPON LISTING LISTING", 2023),
            (">>COBOL-WORDS UNDEFINE \"\"", 2023), (">>COBOL-WORDS RESERVE \"A B\"", 2023),
        ];
        const string Definitions = ">>DEFINE ZN AS 1\n>>DEFINE BN AS B\"1\"\n";
        var bad = new List<string>();
        IEnumerable<(string Text, int Since)> broken = conditions.SelectMany(c =>
            ((string, int)[])[($">>IF {c}\n>>END-IF", 2002), ($">>EVALUATE TRUE\n>>WHEN {c}\n>>END-EVALUATE", 2002)]).Concat(others);
        foreach (var (line, since) in broken)
            foreach (int edition in ((int[])[2002, 2014, 2023]).Where(e => e >= since))
            {
                bool stage = line.StartsWith(">>COBOL-WORDS", StringComparison.Ordinal);   // a later stage reads a compiled one
                string[] compiled = [.. DiagnoseIn("1 = 1", line, edition, permissive: false, Definitions).Select(d => d.Code)];
                string[] omitted = [.. DiagnoseIn("1 = 2", line, edition, permissive: false, Definitions).Select(d => d.Code)];
                if (omitted.Length == 0 || (!stage && !compiled.SequenceEqual(omitted)))
                    bad.Add($"{line.ReplaceLineEndings(" / ")} at {edition}: compiled [{string.Join(' ', compiled)}], omitted [{string.Join(' ', omitted)}]");
            }

        // What a name decides, and what no rule refuses, is refused in no omitted branch. UU is defined nowhere.
        string[] legal =
        [
            "UU = 1", "UU = \"A\"", "UU", "UU + 1 = 2", "1 / UU = 1", "1 / (UU - 1) = 1", "(UU) = B\"1\"", "UU B-AND B\"1\"", "NOT UU AND 1 = 1", "UU IS DEFINED",
            "UU > 1", "B-NOT UU = B\"10\"", "\"A\" = \"AB\"", "1 = 1.5", "12345678901234567890123456789012345678901234567890 = 1",
            "1 + 12345678901234567890123456789012345678901234567890 = 1",
        ];
        IEnumerable<string> legalLines = legal.Select(c => $">>IF {c}\n>>END-IF").Concat(
        [
            ">>EVALUATE UU\n>>WHEN 1\n>>WHEN 2 THRU UU\n>>WHEN OTHER\n>>END-EVALUATE", ">>EVALUATE UU\n>>WHEN \"A\"\n>>WHEN \"B\"\n>>END-EVALUATE",
            ">>DEFINE VV AS UU", ">>DEFINE VV AS UU + 1", ">>DEFINE VV AS (UU)", ">>DEFINE VV AS PARAMETER",
        ]);
        foreach (string line in legalLines)
            foreach (int edition in (int[])[2002, 2014, 2023])
                if (DiagnoseIn("1 = 2", line, edition, permissive: false) is { Count: > 0 } reported)
                    bad.Add($"{line.ReplaceLineEndings(" / ")} at {edition} is legal: [{string.Join(' ', reported)}]");
        Assert.True(bad.Count == 0, string.Join('\n', bad));
    }

    private static IReadOnlyList<Diagnostic> DiagnoseIn(string condition, string line, int edition, bool permissive, string before = "")
    {
        var bag = new DiagnosticBag();
        ConditionalCompilationProcessor.Process(
            $"{before}>>IF {condition}\n{line}\n>>END-IF\nIDENTIFICATION DIVISION.\n", WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, bag, "t.cob",
            dialectLevel: edition, permissive: permissive);
        return bag.Diagnostics;
    }

    private static IReadOnlyList<Diagnostic> DiagnoseOmitted(string line, int edition)
    {
        var bag = new DiagnosticBag();
        ConditionalCompilationProcessor.Process(
            $">>IF 1 = 2\n{line}\n>>END-IF\nIDENTIFICATION DIVISION.\n", WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, bag, "t.cob",
            dialectLevel: edition);
        return bag.Diagnostics;
    }
}
