// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ §2023:14.9.18.2's GENERAL FORMAT, READ FROM THE PRINTED FIGURE — the spellings the grammar owes, and the two
/// controls that prove the relaxation did not simply open the rule up (kb/Work PB407).
///
/// <para><b>The three facts, measured on the page</b> (PDF page 661 / printed folio 631 and PDF page 653 /
/// printed folio 623, rendered at 300 dpi):
/// <list type="number">
///   <item>The tail bracket carries CHOICE INDICATORS — the `|` bars just inside `⎡ … ⎤`. §2023:5.2.6.4: "When
///         enclosed by brackets, zero or more of the alternatives contained within the choice indicators shall
///         be specified, but any single alternative may be specified only once", and "The alternatives may be
///         specified in any order." The grammar said <c>(raisingPhrase | statusPhrase)?</c> — an ORDERED
///         at-most-one stack — so BOTH phrases together was a syntax error in either order.</item>
///   <item>`STATUS` is NOT underlined, so §2023:5.2.3 makes it an OPTIONAL word; the grammar required it before an
///         operand, and `GOBACK WITH ERROR 5.` was <c>COBOL0001: no viable alternative at input '5'</c>. The
///         rule is SHARED with STOP (§2023:14.9.42.2 prints the same underlining), so the defect was two verbs
///         wide.</item>
///   <item>In `LAST EXCEPTION` only `LAST` is underlined, so the trailing `EXCEPTION` is an optional word too —
///         on the GOBACK figure AND on EXIT Format 2, which shares the grammar's one <c>raisingPhrase</c> rule.
///         §2023:7.3.21.4 GR2 writes the phrase back as "as though a GOBACK RAISING LAST statement were
///         executed", which is the standard citing itself.</item>
/// </list></para>
///
/// <para>The "only once" half of §2023:5.2.6.4 cannot be a parser rule without enumerating the orderings, so it is a
/// bind-time screen (COBOL2104) and is asserted here beside the spellings it bounds.</para>
/// </summary>
public sealed class GobackGeneralFormatTests
{
    private const string ChoiceRepeated = "COBOL2104";

    /// <summary>A main program whose one paragraph is <paramref name="body"/>. The PD header carries
    /// RAISING EC-USER-X so an `EXCEPTION EC-USER-X` operand satisfies §2023:14.9.18.3 SR2's second sentence.</summary>
    private static string Prog(string pid, string body) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {pid}.
        PROCEDURE DIVISION RAISING EC-USER-X.
        MAIN-PARA.
            {body}.

        """;

    /// <summary>A program whose declarative paragraph is <paramref name="body"/> — §2023:14.9.18.3 SR5 / §2023:14.9.14.3
    /// SR6 admit the LAST phrase there, so a RAISING LAST spelling can be tested for its SYNTAX alone.</summary>
    private static string InDeclarative(string pid, string body) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {pid}.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D-SEC SECTION. USE AFTER EXCEPTION CONDITION EC-SIZE.
        D-PARA.
            {body}.
        END DECLARATIVES.
        MAIN-SEC SECTION.
        MAIN-PARA.
            STOP RUN.

        """;

    /// <summary>Fact 1 — both phrases, in EITHER order, and each alone; plus the two spellings that were already
    /// accepted, so a later "simplify the tail" edit that re-collapses the alternation fails here.</summary>
    [Theory]
    [InlineData("PBFM01", "GOBACK RAISING EXCEPTION EC-USER-X WITH ERROR STATUS 5")]
    [InlineData("PBFM02", "GOBACK WITH ERROR STATUS 5 RAISING EXCEPTION EC-USER-X")]
    [InlineData("PBFM03", "GOBACK RAISING EXCEPTION EC-USER-X")]
    [InlineData("PBFM04", "GOBACK WITH ERROR STATUS 5")]
    [InlineData("PBFM05", "GOBACK")]
    // Fact 2 — STATUS omitted before the operand, and the already-legal bare keyword control beside it.
    [InlineData("PBFM06", "GOBACK WITH ERROR 5")]
    [InlineData("PBFM07", "GOBACK NORMAL 7")]
    [InlineData("PBFM08", "GOBACK ERROR")]
    public void EverySpellingTheFormatAdmits_Compiles(string pid, string body)
    {
        var (ok, diagnostics) = EditionHarness.Compile(Prog(pid, body), 2023);
        Assert.True(ok, string.Join("\n", diagnostics));
    }

    /// <summary>Fact 2, THE OTHER VERB. <c>statusPhrase</c> is ONE grammar rule shared by GOBACK and STOP
    /// (§2023:14.9.42.2 / §2023:14.9.18.2 print the same un-underlined WITH and STATUS), so the required-STATUS defect was
    /// two verbs wide and the repair is inherited rather than repeated — this row is what holds that true.</summary>
    [Theory]
    [InlineData("PBFM09", "STOP RUN WITH ERROR 5")]
    [InlineData("PBFM10", "STOP RUN WITH ERROR STATUS 5")]
    [InlineData("PBFM11", "STOP RUN ERROR")]
    [InlineData("PBFM12", "STOP RUN")]
    public void TheSharedStatusPhrase_ReadsTheSameOnStopRun(string pid, string body)
    {
        var (ok, diagnostics) = EditionHarness.Compile(Prog(pid, body), 2023);
        Assert.True(ok, string.Join("\n", diagnostics));
    }

    /// <summary>Fact 3 — the trailing EXCEPTION is optional, on BOTH statements that share
    /// <c>raisingPhrase</c>, written in a declarative so only the SYNTAX is under test.</summary>
    [Theory]
    [InlineData("PBFM13", "GOBACK RAISING LAST")]
    [InlineData("PBFM14", "GOBACK RAISING LAST EXCEPTION")]
    [InlineData("PBFM15", "EXIT PROGRAM RAISING LAST")]
    [InlineData("PBFM16", "EXIT PROGRAM RAISING LAST EXCEPTION")]
    public void TheWordEXCEPTIONAfterLAST_IsOptionalOnBothVerbs(string pid, string body)
    {
        var (ok, diagnostics) = EditionHarness.Compile(InDeclarative(pid, body), 2023);
        Assert.True(ok, string.Join("\n", diagnostics));
    }

    /// <summary>Fact 3, AT EVERY EDITION THAT HAS THE PHRASE (kb/Work PB402). The RAISING phrase arrives with
    /// the COBOL-2002 exception model, so the terse spelling shall be ACCEPTED at 2002/2014/2023, and at 85 it
    /// shall draw the named introduction diagnostic — COBOL0879, the phrase's own gate — and never a parse
    /// error, which is what a reader gets when a compiler limitation and a syntax mistake look alike. The 2023
    /// row alone could not tell those apart.</summary>
    [Theory]
    [InlineData("PBFM23", "GOBACK RAISING LAST", 2002)]
    [InlineData("PBFM24", "GOBACK RAISING LAST", 2014)]
    [InlineData("PBFM25", "GOBACK RAISING LAST", 2023)]
    [InlineData("PBFM26", "EXIT PROGRAM RAISING LAST", 2002)]
    [InlineData("PBFM27", "EXIT PROGRAM RAISING LAST", 2014)]
    [InlineData("PBFM28", "EXIT PROGRAM RAISING LAST", 2023)]
    public void TheTerseRaisingLast_IsAcceptedAtEveryEditionThatHasThePhrase(string pid, string body, int edition)
    {
        var (ok, diagnostics) = EditionHarness.Compile(InDeclarative(pid + edition, body), edition);
        Assert.True(ok, $"--std {edition}: {string.Join("\n", diagnostics)}");
    }

    /// <summary>…and at COBOL-85 the SAME terse spelling is refused BY NAME, not by the parser.</summary>
    [Theory]
    [InlineData("PBFM29", "GOBACK RAISING LAST")]
    [InlineData("PBFM30", "EXIT PROGRAM RAISING LAST")]
    public void TheTerseRaisingLast_DrawsThePhrasesOwnEditionGateAt85(string pid, string body)
    {
        var diagnostics = EditionHarness.GetDiagnostics(InDeclarative(pid, body), 85);
        EditionHarness.AssertHasDiagnostic(diagnostics, "COBOL0879");
        EditionHarness.AssertNoDiagnostic(diagnostics, "COBOL0001");
    }

    /// <summary>⛔ FACT 3'S THIRD SITE, AND THE ARM PB407's REPAIR DID NOT REACH (kb/Work PB402). §2023:14.9.38.2
    /// Format 2 prints the same <c>RAISING { EXCEPTION exception-name-1 | LAST EXCEPTION }</c> brace, measured
    /// on canonical PDF page 756 / printed folio 726 with LAST underlined and the following EXCEPTION not — a
    /// THIRD page carrying the typesetting. <c>messagingSendStatement</c> spells that brace INLINE (it has two
    /// alternatives where <c>raisingPhrase</c> has three: SEND's format prints no identifier-1 arm), so
    /// relaxing the shared rule left this one requiring the word, and <c>SEND … RAISING LAST</c> was
    /// <c>COBOL0001: missing token before '.'</c> — measured on this tree before the fix.
    /// <para>The contract here is that the program COMPILES with no diagnostic at all: the asynchronous messaging
    /// facility is provided (kb/Work PB4744), so a SEND naming the optional word is a legal statement, not a decline.</para></summary>
    [Theory]
    [InlineData("PBFM31", "SEND TO D-NAME FROM MSG-OUT RAISING LAST END-SEND")]
    [InlineData("PBFM32", "SEND TO D-NAME FROM MSG-OUT RAISING LAST EXCEPTION END-SEND")]
    [InlineData("PBFM33", "SEND D-NAME FROM MSG-OUT RAISING LAST END-SEND")]
    public void TheWordEXCEPTIONAfterLAST_IsOptionalAtTheSendSiteToo(string pid, string body)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {pid}.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 D-NAME USAGE MESSAGE-TAG.
            01 MSG-OUT PIC X(8) VALUE "HELLO".
            PROCEDURE DIVISION.
            MAIN-PARA.
                {body}.
                STOP RUN.

            """;
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, 2023);
        Assert.True(ok, string.Join("\n", errors));
        Assert.Empty(warnings);   // the facility is provided (kb/Work PB4744): SEND draws no decline
    }

    /// <summary>§2023:5.2.6.4's "only once" half — the part a parser rule cannot state. Relaxing the tail to a
    /// repetition without this screen would ACCEPT a doubled phrase, which is the opposite error.</summary>
    [Theory]
    [InlineData("PBFM17", "GOBACK RAISING EXCEPTION EC-USER-X RAISING EXCEPTION EC-USER-X")]
    [InlineData("PBFM18", "GOBACK WITH ERROR STATUS 5 WITH NORMAL STATUS 6")]
    public void AnAlternativeWrittenTwice_IsRejected(string pid, string body)
        => EditionHarness.AssertHasDiagnostic(EditionHarness.GetDiagnostics(Prog(pid, body), 2023), ChoiceRepeated);

    /// <summary>⛔ THE EDITION GATE STILL READS THE PHRASE THAT WAS WRITTEN. Turning the tail into a repetition
    /// turns ANTLR's accessor into an ARRAY, which is never null — and the COBOL-2023 status gate tested
    /// <c>is not null</c>, so for one build a BARE <c>GOBACK.</c> at --std 2002 drew COBOL0900 naming a
    /// phrase the program did not contain. A grammar cardinality change is an API change at every reader.</summary>
    [Theory]
    [InlineData("PBFM19", "GOBACK", 2002, true)]
    [InlineData("PBFM20", "GOBACK", 2014, true)]
    [InlineData("PBFM21", "GOBACK WITH ERROR STATUS 5", 2014, false)]
    [InlineData("PBFM22", "GOBACK WITH ERROR 5", 2014, false)]
    public void TheStatusPhrasesEditionGate_FiresOnlyWhenThePhraseIsWritten(
        string pid, string body, int edition, bool expectOk)
    {
        var (ok, diagnostics) = EditionHarness.Compile(Prog(pid, body), edition);
        if (expectOk) Assert.True(ok, string.Join("\n", diagnostics));
        else EditionHarness.AssertHasDiagnostic(diagnostics, "COBOL0900");
    }

    /// <summary>A program of one paragraph, <paramref name="body"/>, with nothing else COBOL-85 lacks (no PROCEDURE DIVISION
    /// RAISING header), so every error it draws at --std 85 is about the construct under test.</summary>
    private static string Plain(string pid, string body) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {pid}.
        PROCEDURE DIVISION.
        MAIN-PARA.
            {body}.

        """;

    /// <summary>kb/Work PB6881 — a repeated alternative COBOL-85 LACKS is the edition gate's to refuse, and the gate's refusal is
    /// the program's one error: §2023:5.2.6.4's "only once" rule is not also applied to a phrase the edition does not have (it drew
    /// a COBOL2104 citing a later standard beside the gate's COBOL0885). RECURSIVE begins in 2002; §1985:X.3.1.2 prints only
    /// COMMON and INITIAL.</summary>
    [Fact]
    public void ARepeatedRecursiveAttribute_At85_DrawsTheEditionGatesErrorAlone()
    {
        var errors = EditionHarness.GetDiagnostics(Plain("PBFM19 RECURSIVE RECURSIVE", "STOP RUN"), 85);
        Assert.DoesNotContain(errors, d => d.Contains(ChoiceRepeated));
        Assert.Contains("COBOL0885", Assert.Single(errors));
    }

    /// <summary>kb/Work PB6444 — an alternative COBOL-85 HAS keeps the repetition rule at 85, and its message cites the 1985
    /// clause (§1985:X.3.1.2 prints INITIAL in choice indicators), never the §2023 one.</summary>
    [Fact]
    public void ARepeatedInitialAttribute_At85_CitesTheClauseOfItsOwnEdition()
    {
        string message = EditionHarness.GetDiagnostics(Plain("PBFM20 INITIAL INITIAL", "STOP RUN"), 85).First(d => d.Contains(ChoiceRepeated));
        Assert.Contains("§1985:X.3.1.2", message);
        Assert.DoesNotContain("§2023:11.10.2", message);
    }

    /// <summary>kb/Work PB6881 — the status phrase begins in 2023 (§2023:14.9.18.2), so at --std 85 a repeated status phrase is
    /// refused by its edition gate alone (one COBOL0900), with no COBOL2104. GOBACK itself begins in 2002, so the statement's own
    /// gate (COBOL0880) is the program's one other error.</summary>
    [Fact]
    public void ARepeatedStatusPhrase_At85_DrawsTheEditionGatesErrorAlone()
    {
        var errors = EditionHarness.GetDiagnostics(Plain("PBFM21", "GOBACK WITH ERROR STATUS 5 WITH NORMAL STATUS 6"), 85);
        Assert.DoesNotContain(errors, d => d.Contains(ChoiceRepeated));
        Assert.Contains("GOBACK WITH NORMAL/ERROR STATUS", Assert.Single(errors, d => d.Contains("COBOL0900")));
        Assert.Single(errors, d => d.Contains("COBOL0880"));
        Assert.Equal(2, errors.Count);
    }
}
