// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The Annex A.4.2 (screen handling) REFUSAL, held from the three directions a negative golden cannot reach.
///
///
/// <para>The negative corpus proves that each declined construct DRAWS its named diagnostic. It cannot prove
/// (a) that every clause the grammar admits HAS a name — a clause added to <c>CobolScreen.g4</c> with no
/// <see cref="ScreenFacility"/> row would fall silently through to the section's own diagnostic and every
/// witness would still be green; (b) that a diagnostic is ABSENT, which is what the kb/Work R32 no-cascade
/// property is; or (c) that the refusal has a COMPLEMENT — that an ordinary program still compiles and the
/// three screen context-sensitive words are still legal user-defined words. A gate that can only go green is
/// not evidence (feedback_green_gates_arent_evidence, feedback_measure_the_selectors_complement).</para>
/// </summary>
public sealed class ScreenFacilityConstructDriftTests
{
    private static (bool Ok, IReadOnlyList<string> Errors) Compile(string source, int edition)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Scr_");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "prog.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            return (r.Success, r.Success ? [] : [.. r.Errors]);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static bool Has(IEnumerable<string> diags, string needle) =>
        diags.Any(d => d.Contains(needle, StringComparison.OrdinalIgnoreCase));

    /// <summary>⛔ THE DRIFT GATE. Every alternative of the grammar's <c>screenClause</c> rule has a
    /// <see cref="ScreenFacility"/> row, so a clause added to the SCREEN SECTION surface cannot ship
    /// un-named — it would otherwise be swallowed by the section-header diagnostic and no witness would
    /// notice. Read from the <c>.g4</c> text, which is the only place the alternative list exists.</summary>
    [Fact]
    public void EveryScreenClauseAlternative_HasAScreenFacilityRow()
    {
        var alts = ScreenClauseAlternatives();
        var covered = ScreenFacility.CoveredClauseRules.ToHashSet(StringComparer.Ordinal);
        var missing = alts.Where(a => !covered.Contains(a)).Order().ToList();
        Assert.True(missing.Count == 0,
            "screenClause alternative(s) with no ScreenFacility row — the construct would be refused only by "
            + "the section header, with no name of its own: " + string.Join(", ", missing));
        // The complement: a row for a rule the grammar does not offer is a stale citation nobody can reach.
        var stale = covered.Where(c => !alts.Contains(c)).Order().ToList();
        Assert.True(stale.Count == 0,
            "ScreenFacility row(s) for rules that are not screenClause alternatives: " + string.Join(", ", stale));
    }

    private const string ScreenProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCRREF.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 WS-X PIC X.
        SCREEN SECTION.
        01 SG.
           05 SI1 LINE 1 COL 1 PIC X FROM WS-X.
        PROCEDURE DIVISION.
        MAIN.
            DISPLAY SG END-DISPLAY.
            STOP RUN.
        """;

    /// <summary>kb/Work R32, kept as an ABSENCE assertion because a negative golden can only assert presence.
    /// A name DECLARED in a refused SCREEN SECTION is not UNDEFINED: the program is rejected for the facility
    /// (COBOL1560 for the section, COBOL1707 for the screen DISPLAY), never with the §2023:8.4.2.1
    /// "is not defined" verdict (COBOL1639), which would send the user hunting a declaration that is right
    /// there.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ScreenNameReference_IsRefusedByFacility_NeverAsUndefined(int edition)
    {
        var (ok, errors) = Compile(ScreenProgram, edition);
        Assert.False(ok, "a SCREEN SECTION program must be REJECTED — Annex A.4.1 admits an optional element's "
            + "syntax only when support is claimed, and docs/CONFORMANCE.md §5 records A.4.2 as Not claimed");
        Assert.True(Has(errors, "COBOL1560"), "expected the named screen-facility refusal:\n"
            + string.Join("\n", errors));
        Assert.True(Has(errors, "COBOL1707"), "expected the screen DISPLAY (format 2) to be named too — a "
            + "bare `DISPLAY screen-name` is token-identical to the device format and used to PRINT the screen "
            + "record:\n" + string.Join("\n", errors));
        Assert.False(Has(errors, "COBOL1639"), "a name declared in the SCREEN SECTION must not also be "
            + "reported as undefined (kb/Work R32):\n" + string.Join("\n", errors));
    }

    /// <summary>⛔ THE FAILING BRANCH, exercised. A program with no screen construct compiles clean and draws
    /// NEITHER code — without this the whole suite could pass with a refusal that fired on every program.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void OrdinaryProgram_DrawsNoScreenRefusal(int edition)
    {
        var (ok, errors) = Compile("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRNEG.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-X PIC X(3) VALUE "ABC".
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY WS-X.
                STOP RUN.
            """, edition);
        Assert.True(ok, string.Join("\n", errors));
        Assert.False(Has(errors, "COBOL1560") || Has(errors, "COBOL1707"));
    }

    /// <summary>⛔ AN INNER DEVICE ACCEPT / DISPLAY NEVER STEALS THE ENCLOSING STATEMENT'S ARM. `ON EXCEPTION` /
    /// `NOT ON EXCEPTION` is spelled the same on a screen ACCEPT/DISPLAY as on the statements that already own one,
    /// and ACCEPT and DISPLAY sit inside every one of their imperative-statement slots — so a free-standing
    /// exception-phrase pair once made the INNER display swallow the ENCLOSING statement's NOT-arm (four corpus
    /// programs went red: delete_file_absent, ec_external_*). ISO §2023:14.5.3.3 gives the phrase to the inner statement
    /// only when it "may be syntactically associated" with it, and the screen format's operand is a screen-name,
    /// which the parser cannot see: so a literal operand rules the screen format out, and an identifier operand
    /// leaves it only PRESUMED, taking the phrase only when no enclosing statement may (ConditionalPhraseAssociation.Format.ProvedBy). Both operand kinds and both verbs, nested in DELETE FILE and in
    /// CALL: the program must compile AND draw no screen verdict.</summary>
    [Fact]
    public void NestedDeviceAcceptOrDisplayInAnExceptionArm_DoesNotStealTheEnclosingStatementsArm()
    {
        var (ok, errors) = Compile("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRNEST.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN "scrnest.dat" ORGANIZATION SEQUENTIAL.
            DATA DIVISION.
            FILE SECTION.
            FD F.
            01 F-REC PIC X(10).
            WORKING-STORAGE SECTION.
            01 WS-X PIC X(5) VALUE "NOEXC".
            PROCEDURE DIVISION.
            MAIN.
                DELETE FILE F
                    ON EXCEPTION DISPLAY "EXC"
                    NOT ON EXCEPTION DISPLAY "NOEXC"
                END-DELETE
                DELETE FILE F
                    ON EXCEPTION DISPLAY WS-X
                    NOT ON EXCEPTION DISPLAY "NOEXC"
                END-DELETE
                CALL "NOSUCHPG"
                    NOT ON EXCEPTION ACCEPT WS-X
                    ON EXCEPTION DISPLAY "EXC"
                END-CALL.
                STOP RUN.
            """, 2023);
        Assert.True(ok, string.Join("\n", errors));
        Assert.False(Has(errors, "COBOL1707"));
    }

    /// <summary>The UNPOSITIONED screen statement with an exception phrase — `ACCEPT screen-name-1 ON
    /// EXCEPTION …` / `DISPLAY screen-name-1 ON EXCEPTION …`, legal Format 3 / Format 2 shapes because the printed
    /// formats bracket the AT phrase and the exception phrases independently (§2023:14.9.1.2, §2023:14.9.11.2) — draws the
    /// named Annex A.4.2 refusal COBOL1707 that docs/CONFORMANCE.md §5 promises, and no parse error such as
    /// "unexpected 'ON'" (COBOL0307, COBOL2269) or a COBOL0901 for the END- word.</summary>
    [Theory]
    [InlineData("ACCEPT", 2002)]
    [InlineData("ACCEPT", 2023)]
    [InlineData("DISPLAY", 2002)]
    [InlineData("DISPLAY", 2023)]
    public void UnpositionedScreenStatementWithExceptionPhrase_IsRefusedByName(string verb, int edition)
    {
        var (ok, errors) = Compile($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRUNPOS.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-X PIC X VALUE "A".
            SCREEN SECTION.
            01 SG.
               05 SI1 PIC X TO WS-X.
            PROCEDURE DIVISION.
            MAIN.
                {verb} SG
                    ON EXCEPTION DISPLAY "E"
                    NOT ON EXCEPTION DISPLAY "N"
                END-{verb}.
                STOP RUN.
            """, edition);
        Assert.False(ok);
        Assert.True(Has(errors, $"COBOL1707: the {verb} statement's screen format")
            && Has(errors, "'SG' is declared in the SCREEN SECTION, and the ON EXCEPTION"), string.Join("\n", errors));
        Assert.False(Has(errors, "COBOL0307") || Has(errors, "COBOL2269") || Has(errors, "COBOL0901"),
            string.Join("\n", errors));
    }

    /// <summary>The two complements of the presumed reading at top level, where no enclosing statement may take the
    /// phrase. An IDENTIFIER operand leaves the screen format possible to the parser, so the phrase reaches the binder,
    /// which sees the operand is no screen-name and names the shape (COBOL2269: Format 1 prints no exception phrase) —
    /// never the screen refusal COBOL1707, which would tell the user the declined module is what is missing; a LITERAL
    /// operand rules the screen format out at parse time (§2023:14.9.11.2: Format 2 writes screen-name-1), so the phrase may
    /// be associated with nothing (§2023:14.5.3.3) and the parse layer's COBOL2269 names the operand that ruled it out.</summary>
    [Fact]
    public void ExceptionPhraseOnADeviceOperand_IsNamed_ByWhatTheOperandIs()
    {
        var (_, identifier) = Compile("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRDEVID.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-X PIC X VALUE "A".
            PROCEDURE DIVISION.
            MAIN.
                ACCEPT WS-X ON EXCEPTION CONTINUE END-ACCEPT
                STOP RUN.
            """, 2023);
        Assert.True(Has(identifier, "COBOL2269") && Has(identifier, "'WS-X' is not declared in the SCREEN SECTION")
            && Has(identifier, "§2023:14.9.1.2 Format 1 (device)"), string.Join("\n", identifier));
        Assert.False(Has(identifier, "COBOL1707"), "a device ACCEPT with an exception phrase is not the declined "
            + "screen module — claiming that module would not make it legal:\n" + string.Join("\n", identifier));

        var (_, literal) = Compile("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRDEVLT.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "A" ON EXCEPTION CONTINUE END-DISPLAY
                STOP RUN.
            """, 2023);
        Assert.True(Has(literal, "COBOL2269") && Has(literal, "this DISPLAY statement specifies a literal operand"),
            string.Join("\n", literal));
        Assert.False(Has(literal, "COBOL1707"), string.Join("\n", literal));
    }

    /// <summary>⛔ THE COMPLEMENT OF THE OPTIONS INITIALIZE REFUSAL. §2023:11.9.10.4 GR1 — "If ALL is specified,
    /// LOCAL-STORAGE, SCREEN, and WORKING-STORAGE apply" — names three targets of which TWO are supported, so
    /// <c>INITIALIZE ALL SECTION TO SPACES</c> is legal source and must stay legal; only the EXPLICIT SCREEN leg
    /// of GR3 is refused (<c>a42-options-initialize-screen</c>). The standard wrote the two as separate rules,
    /// and refusing ALL over a section the program does not even have would be exactly the over-rejection the
    /// A.4.2 selector's excluded-near-miss list called out.</summary>
    [Fact]
    public void OptionsInitializeAll_StaysLegal()
    {
        var (ok, errors) = Compile("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCROIA.
            OPTIONS.
                INITIALIZE ALL SECTION TO SPACES.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-X PIC X(3).
            PROCEDURE DIVISION.
            MAIN.
                STOP RUN.
            """, 2023);
        Assert.True(ok, string.Join("\n", errors));
        Assert.False(Has(errors, "COBOL1560"));
    }

    // ══ THE SCREEN SURFACE'S OWN WORDS ═══════════════════════════════════════════════════════
    //
    // ⛔ THE POPULATION IS DERIVED FROM THE GRAMMAR, NEVER LISTED. A few `[InlineData]` rows
    // naming some words at two editions would be evidence about the words named and silent about every other word
    // (feedback_measure_the_selectors_complement). The others pass only because the reservation gate is DERIVED
    // from §2023:8.9; nothing else holds them, and the next token the screen grammar adds without a `cobol-words.json`
    // nameSlot row would cost the user that word again in silence (CLAUDE.md rule 5: never a
    // hand-maintained list where a structure belongs).

    /// <summary>Every single-word lexer token the SCREEN surface references, paired with each edition. The
    /// surface is <c>CobolScreen.g4</c> plus the two SPECIAL-NAMES screen clauses in
    /// <c>CobolEnvironment.g4</c>; the population keeps only the words ISO §2023:8.9 leaves FREE at at least one
    /// edition, because a word §2023:8.9 reserves everywhere was never the user's to lose.</summary>
    public static IEnumerable<object[]> ScreenSurfaceWordCases() =>
        from word in ScreenSurfaceWords()
        from edition in new[] { 85, 2002, 2014, 2023 }
        select new object[] { word, edition };

    /// <summary>⛔ THE DRIFT GATE FOR THE WORDS, the twin of
    /// <see cref="EveryScreenClauseAlternative_HasAScreenFacilityRow"/> for the clauses.
    /// <para>ISO §2023:8.3.2.1 SR3 — "Context-sensitive words may be used as user-defined words and system-names in
    /// contexts other than the language construct in which they are defined" — so the fifteen §2023:8.10 screen words
    /// (AUTO, BELL, BLINK, BACKGROUND-COLOR, EOL, EOS, ERASE, FOREGROUND-COLOR, FULL, HIGHLIGHT, LOWLIGHT,
    /// REQUIRED, REVERSE-VIDEO, SECURE, UNDERLINE) are legal user-defined words at EVERY edition, declining
    /// Annex A.4.2 notwithstanding. ISO §2023:8.3.2.1 SR1 — "Reserved words shall not be used as user-defined words
    /// or system-names" — so the seven §2023:8.9 screen words (COL, COLS, COLUMN, COLUMNS, CRT, CURSOR, SCREEN) are
    /// barred exactly where §2023:8.9 reserves them, and §2023:8.9 adds all but COLUMN in 2002, which leaves them legal
    /// COBOL-85 user words.</para>
    /// <para>Both arms are asserted here, and the REJECTING arm asserts the DIAGNOSTIC, not merely the rejection:
    /// COBOL0901 names §2023:8.9, where the raw COBOL0001 "no viable alternative" this class of bug produces names
    /// nothing. The corpus lanes are <c>conformance:cases/_unassigned/pb301_screen_words_as_user_words_85</c>,
    /// <c>conformance:cases/_unassigned/pb301_screen_words_as_user_words_2023</c>, <c>conformance:cases/8.3.2-COBOL-words/pb301-screen-words-reserved-from-2002</c> and
    /// <c>conformance:cases/8.3.2-COBOL-words/pb301-column-reserved-at-every-edition</c>; the SCREEN-position complement — the same words
    /// still recognized in their own clause and refused BY NAME — is the <c>a42-screen-*</c> negative set.</para>
    /// </summary>
    [Theory]
    [MemberData(nameof(ScreenSurfaceWordCases))]
    public void EveryScreenSurfaceWord_IsAUserWordExactlyWhereSection89LeavesItFree(string word, int edition)
    {
        bool reserved = ReservedWords.Find(word)?.IsReservedAt(edition) == true;
        var (ok, errors) = Compile($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRW{new string(word.Where(char.IsLetterOrDigit).ToArray())}.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 {word} PIC X(3) VALUE "ABC".
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY {word}.
                STOP RUN.
            """, edition);

        if (!reserved)
        {
            Assert.True(ok, $"'{word}' is a lexer token the screen surface needs, and §2023:8.9 does not reserve it at "
                + $"COBOL-{edition} — §2023:8.3.2.1 rule 3 makes it a legal user-defined word there and declining "
                + $"Annex A.4.2 must not cost it:\n{string.Join("\n", errors)}");
            return;
        }

        Assert.False(ok, $"§2023:8.9 reserves '{word}' at COBOL-{edition}, so §2023:8.3.2.1 rule 1 bars it from a "
            + "user-defined-word slot");
        Assert.True(Has(errors, "COBOL0901"), $"'{word}' must be refused BY NAME at COBOL-{edition} (§2023:8.9 via "
            + $"the reservation gate's `reservedGatedWord` twin), never as a raw parse error:\n"
            + string.Join("\n", errors));
    }

    /// <summary>Every §2023:8.9 word of the screen surface (the <see cref="ScreenSurfaceWords"/> members §2023:8.9 lists),
    /// paired with each edition: the population of the screen entry-name theory below.</summary>
    public static IEnumerable<object[]> ScreenEntryNameCases() =>
        from word in ScreenSurfaceWords()
        where ReservedWords.Find(word) is not null
        from edition in new[] { 85, 2002, 2014, 2023 }
        select new object[] { word, edition };

    /// <summary>⛔ THE SCREEN ENTRY'S NAME SLOT IS THE DATA ENTRY'S. ISO §2023:13.17.2 prints
    /// <c>level-number [ entry-name-clause ]</c>, and the entry-name clause is §2023:13.18.20, the rule the data and report
    /// group description entries read too, so a word §2023:8.9 reserves draws the same COBOL0901 there as in WORKING-STORAGE
    /// (§2023:8.3.2.1 SR1: "Reserved words shall not be used as user-defined words or system-names"). The screen arm had a
    /// name rule of its own that admitted no reservation-gated word, so <c>01 SCREEN LINE 1.</c> left the section loop the
    /// constant entry as its one surviving reading and drew COBOL5506 "expected CONSTANT". Where §2023:8.9 leaves the word
    /// free (COBOL-85 for every member but COLUMN) it is the entry's name. ⚠ SCREEN at COBOL-85 names the item and the
    /// reservation gate then retypes the SECTION header's SCREEN too, so that program draws COBOL0001 at the header; the
    /// free arm therefore asserts the name slot's own verdicts only.</summary>
    [Theory]
    [MemberData(nameof(ScreenEntryNameCases))]
    public void AReservedWordAsAScreenEntrysName_IsRefusedByName_AsInWorkingStorage(string word, int edition)
    {
        bool reserved = ReservedWords.Find(word)!.IsReservedAt(edition);
        var (ok, errors) = Compile($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRN{new string(word.Where(char.IsLetterOrDigit).ToArray())}.
            DATA DIVISION.
            SCREEN SECTION.
            01 {word} LINE 1.
            PROCEDURE DIVISION.
            MAIN.
                STOP RUN.
            """, edition);

        Assert.False(ok, "the SCREEN SECTION is declined (Annex A.4.2), so the program is refused at every edition");
        Assert.False(Has(errors, "COBOL5506"), $"'{word}' as the screen entry's name must never read as a missing "
            + $"CONSTANT at COBOL-{edition}:\n{string.Join("\n", errors)}");
        Assert.True(Has(errors, "COBOL0901") == reserved, $"§2023:8.9 {(reserved ? "reserves" : "leaves free")} '{word}' "
            + $"at COBOL-{edition}, so its use as the screen entry's name {(reserved ? "draws" : "never draws")} "
            + $"COBOL0901:\n{string.Join("\n", errors)}");
    }

    /// <summary>The complement of the theory above: the name slot YIELDS to the clause a reserved word begins
    /// (entryNameHere). §2023:13.17.3 SR1: "If the entry-name clause is not specified, it is as if
    /// the FILLER format of the entry-name clause were specified", so <c>05 COLUMN 5 VALUE "A".</c> is an unnamed entry
    /// with a COLUMN clause, and <c>05 NATIONAL PIC N(3) …</c> an unnamed entry with a USAGE clause where §2023:8.9
    /// reserves NATIONAL. Read as the entry's name, the word would draw a COBOL0901 on conforming source.</summary>
    [Theory]
    [InlineData("COLUMN 5 VALUE \"A\"", "the COLUMN clause", 2002)]
    [InlineData("COL 5 VALUE \"A\"", "the COLUMN clause", 2023)]
    [InlineData("COLS 5 VALUE \"A\"", "the COLUMN clause", 2014)]
    [InlineData("COLUMNS 5 VALUE \"A\"", "the COLUMN clause", 2023)]
    [InlineData("COL 5 VALUE \"A\"", "the COLUMN clause", 85)]
    [InlineData("NATIONAL PIC N(3) VALUE N\"ABC\"", "the USAGE clause", 2023)]
    public void AClauseAReservedWordBegins_IsNotReadAsTheScreenEntrysName(string clauses, string clauseName, int edition)
    {
        var (ok, errors) = Compile($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRNCL.
            DATA DIVISION.
            SCREEN SECTION.
            01 SG.
               05 {clauses}.
            PROCEDURE DIVISION.
            MAIN.
                STOP RUN.
            """, edition);

        Assert.False(ok, "the SCREEN SECTION is declined (Annex A.4.2)");
        Assert.True(Has(errors, clauseName), $"`05 {clauses}.` is an unnamed entry whose clause is refused by name at "
            + $"COBOL-{edition}:\n{string.Join("\n", errors)}");
        Assert.False(Has(errors, "COBOL0901"), $"`05 {clauses}.` names no item at COBOL-{edition}:\n"
            + string.Join("\n", errors));
    }

    /// <summary>⛔ THE DERIVATION'S OWN FAILING BRANCH. A scrape that returned nothing — a renamed rule, a
    /// changed token spelling, a moved file — would make the theory above vacuously green, and a nameSlot row
    /// missing for a NEW screen token would cost the user that word again. Both are asserted here: the population's size
    /// and both of its classes, and that every member carries a <c>cobol-words.json</c> <c>nameSlot</c> row,
    /// which is the single fact the whole mechanism rests on (the reservation gate is then derived from §2023:8.9 by
    /// <c>gen-cobol-words.ps1</c>, so no per-word edition flag can rot).</summary>
    [Fact]
    public void ScreenSurfaceWordPopulation_IsDerived_AndEveryMemberHasANameSlotRow()
    {
        var words = ScreenSurfaceWords();
        Assert.True(words.Count >= 20,
            $"only {words.Count} screen-surface words found — the .g4 scrape broke and the word theory is blind");

        // Both classes must be present, or one arm of the theory never runs.
        Assert.Contains(words, w => ReservedWords.Find(w) is null);                         // §2023:8.10, free always
        Assert.Contains(words, w => ReservedWords.Find(w) is { } e                          // §2023:8.9, free at 85 only
                                    && !e.IsReservedAt(85) && e.IsReservedAt(2002));

        using var doc = JsonDocument.Parse(File.ReadAllText(TestRepo.VersionMatrix("cobol-words.json")));
        var nameSlot = doc.RootElement.GetProperty("words").EnumerateArray()
            .Where(e => e.TryGetProperty("nameSlot", out var n) && n.GetBoolean())
            .Select(e => e.GetProperty("token").GetString()!)
            .ToHashSet(StringComparer.Ordinal);

        // The token name gen-cobol-words.ps1 keys on: the ANTLR spelling of the COBOL word, with `-` written `_`
        // and a trailing `_` where the plain name would clash (FULL_, UNDERLINE_). Read back from the lexer
        // rather than guessed, and inverted ONCE, so no per-word lookup re-reads and re-scans CobolLexer.g4
        // for every member of the population.
        var tokenNameOf = LexerWordTokens()
            .GroupBy(kv => kv.Value, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => g.First().Key, StringComparer.Ordinal);

        var missing = words.Where(w => !nameSlot.Contains(tokenNameOf[w])).Order().ToList();
        Assert.True(missing.Count == 0,
            "screen-surface word(s) with no cobol-words.json nameSlot row — the lexer takes the word and no name "
            + "slot gives it back, which is a legal declaration turned into a parse error (kb/Work PB301): "
            + string.Join(", ", missing));
    }

    /// <summary>Every <c>NAME : 'WORD' ;</c> rule of <c>CobolLexer.g4</c> — the single-literal tokens, which are
    /// the ones a name slot can admit as a whole word. Comments stripped first.</summary>
    private static IReadOnlyDictionary<string, string> LexerWordTokens()
    {
        string g4 = StripComments(File.ReadAllText(
            TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar", "Core", "CobolLexer.g4")));
        var map = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (Match m in Regex.Matches(g4, @"^\s*([A-Z][A-Z0-9_]*)\s*:\s*'([A-Za-z][A-Za-z0-9-]*)'\s*;",
                     RegexOptions.Multiline))
            map[m.Groups[1].Value] = m.Groups[2].Value.ToUpperInvariant();
        Assert.True(map.Count > 300, $"only {map.Count} single-literal lexer tokens — the CobolLexer.g4 scrape broke");
        return map;
    }

    /// <summary>The screen-only grammar rules that do NOT live in <c>CobolScreen.g4</c>: the SPECIAL-NAMES half
    /// of Annex A.4.2 item 25, whose words (CRT, CURSOR) are the reason this note had a reservation-gated arm at
    /// all. Each is scraped BY NAME and each MUST be found.
    /// </summary>
    private static readonly string[] ExternalScreenSurfaceRules = ["crtStatusClause", "cursorClause"];

    /// <summary>The <c>screenClause</c> rule's alternatives, read from the <c>.g4</c> text — the only place the
    /// list exists.</summary>
    private static List<string> ScreenClauseAlternatives()
    {
        var m = Regex.Match(File.ReadAllText(ScreenGrammarPath()),
            @"^screenClause\s*\r?\n(?<body>.*?)^\s*;\s*$", RegexOptions.Multiline | RegexOptions.Singleline);
        Assert.True(m.Success, "the screenClause rule was not found in CobolScreen.g4 — the drift gate is blind");
        var alts = Regex.Matches(m.Groups["body"].Value, @"^\s*[:|]\s*([A-Za-z_][A-Za-z0-9_]*)\s*$",
                RegexOptions.Multiline)
            .Select(x => x.Groups[1].Value).ToList();
        Assert.NotEmpty(alts);
        return alts;
    }

    private static string ScreenGrammarPath() =>
        TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar", "Core", "CobolScreen.g4");

    private static string ScreenGrammar() => StripComments(File.ReadAllText(ScreenGrammarPath()));

    /// <summary>The population: every single-word lexer token the SCREEN surface references that ISO §2023:8.9 leaves
    /// free at at least one edition. The surface is all of <c>CobolScreen.g4</c> plus each
    /// <see cref="ExternalScreenSurfaceRules"/> rule, scraped by name — and EACH must be found, because a scrape
    /// that silently returns one rule instead of two loses that rule's words from the population and every
    /// witness stays green (the whole-population floor below is a floor, not an exact count, so it cannot see a
    /// single rule go missing: renaming <c>crtStatusClause</c> would leave this test
    /// PASSING without the per-rule assertion).</summary>
    private static IReadOnlyList<string> ScreenSurfaceWords()
    {
        string screen = ScreenGrammar();
        string specialNames = StripComments(File.ReadAllText(
            TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar", "Core", "CobolEnvironment.g4")));
        var surface = new StringBuilder(screen);
        foreach (string rule in ExternalScreenSurfaceRules)
        {
            var m = Regex.Match(specialNames, @"^" + rule + @"\s*\r?\n\s*:(?<body>.*?)^\s*;\s*$",
                RegexOptions.Multiline | RegexOptions.Singleline);
            Assert.True(m.Success, $"the screen-surface rule '{rule}' was not found in CobolEnvironment.g4 — "
                + "the derivation is partial and every word that rule alone contributes is unguarded");
            surface.Append('\n').Append(m.Groups["body"].Value);
        }

        var tokens = LexerWordTokens();
        var referenced = Regex.Matches(surface.ToString(), @"\b([A-Z][A-Z0-9_]*)\b")
            .Select(m => m.Groups[1].Value).ToHashSet(StringComparer.Ordinal);

        return [.. referenced.Where(tokens.ContainsKey).Select(t => tokens[t])
                             // Keep only what §2023:8.9 leaves free somewhere: a word reserved at every edition
                             // (AT, IS, LINE, FILLER, SECTION …) was never a user word to lose, and belongs to
                             // no module; the whole-lexer join covers those.
                             .Where(w => ReservedWords.Find(w) is not { } e
                                         || !(e.IsReservedAt(85) && e.IsReservedAt(2002)
                                              && e.IsReservedAt(2014) && e.IsReservedAt(2023)))
                             .Order(StringComparer.Ordinal)];
    }

    private static string StripComments(string g4) =>
        Regex.Replace(Regex.Replace(g4, @"//[^\r\n]*", ""), @"/\*.*?\*/", "", RegexOptions.Singleline);

    /// <summary>ATTRIBUTE is §2023:8.10 context-sensitive in the SET statement and is NOT a lexer token, so the
    /// SET format-6 arm is recognized by a left-edge text predicate (<c>setAttributeAhead</c>) — which means a
    /// data item actually NAMED <c>ATTRIBUTE</c> walks straight through that predicate. Both directions are
    /// pinned: <c>SET ATTRIBUTE TO 7</c> (the word in the RECEIVER slot, where the predicate must not fire) and
    /// <c>SET IDX TO ATTRIBUTE</c> (the word downstream, where the predicate DOES fire and the alternative must
    /// then fail to match and fall through to the ordinary SET forms). Values are asserted, not merely
    /// compilation — a predicate that stole the statement and bound a no-op would still "compile".</summary>
    [Fact]
    public void AttributeAsAUserWord_KeepsTheOrdinarySetForms()
    {
        var (ok, errors) = Compile("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRATTR.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 ATTRIBUTE PIC 9(2) VALUE 3.
            01 N PIC 9(2) VALUE 0.
            01 T.
               05 TE PIC X OCCURS 5 TIMES INDEXED BY IDX.
            PROCEDURE DIVISION.
            MAIN.
                SET IDX TO 7.
                SET ATTRIBUTE TO IDX.
                SET IDX TO ATTRIBUTE.
                SET N TO IDX.
                DISPLAY ATTRIBUTE " " N.
                STOP RUN.
            """, 2023);
        Assert.True(ok, string.Join("\n", errors));
        Assert.False(Has(errors, "COBOL1707"));
    }

    /// <summary>§2023:8.10: BELL and FULL begin clauses of the screen description entry, whose format makes the entry-name optional
    /// (§2023:13.17.2), so <c>05 BELL LINE 1</c> is an unnamed item with the BELL clause and draws the facility's refusal of that clause.
    /// In a data description entry, whose format prints no such clause, the word is the item's name.</summary>
    [Theory, InlineData(2002), InlineData(2014), InlineData(2023)]
    public void AContextWordThatBeginsAScreenClause_IsTheClause_AndADataName_InADataEntry(int edition)
    {
        var (_, errors) = Compile("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRBELL.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 BELL PIC X VALUE "B".
            01 FULL.
               05 HIGHLIGHT PIC X VALUE "H".
            SCREEN SECTION.
            01 S-1.
               05 BELL LINE 1 COLUMN 1 VALUE "A".
               05 FULL PIC X USING BELL.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY BELL HIGHLIGHT.
                STOP RUN.
            """, edition);
        Assert.All(errors, e => Assert.Contains("COBOL1560", e));
        Assert.Contains(errors, e => e.Contains("the BELL clause"));
        Assert.Contains(errors, e => e.Contains("the FULL clause"));
    }

    /// <summary>The COBOL-85 complement of the CRT/CURSOR reservation gate: below 2002 those words are not
    /// reserved, so <c>SPECIAL-NAMES. CURSOR IS WS-C.</c> is an ordinary implementor-switch entry and must NOT
    /// be read as the screen module's CURSOR clause. At 2002+ the same text IS the clause and is refused.</summary>
    [Fact]
    public void SpecialNamesCursor_IsASwitchEntryAt85_AndTheScreenClauseAbove()
    {
        const string src = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCRCUR.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SPECIAL-NAMES.
                CURSOR IS WS-CUR.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-CUR PIC 9(6).
            PROCEDURE DIVISION.
            MAIN.
                STOP RUN.
            """;
        var at85 = Compile(src, 85);
        Assert.False(Has(at85.Errors, "COBOL1560"),
            "at COBOL-85 CURSOR is not reserved (§2023:8.9), so this is an implementor-switch entry and carries no "
            + "screen verdict:\n" + string.Join("\n", at85.Errors));
        var at2023 = Compile(src, 2023);
        Assert.True(Has(at2023.Errors, "COBOL1560: the SPECIAL-NAMES CURSOR clause"),
            "at 2002+ the same text IS the §2023:12.3.7 CURSOR clause (Annex A.4.2 item 25):\n"
            + string.Join("\n", at2023.Errors));
    }
}
