// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The <c>&gt;&gt;FLAG-02</c> / <c>&gt;&gt;FLAG-14</c> migration-flagging subsystem (ISO §2023:7.3.14 / §2023:7.3.15;
/// Increment 0 — the core + the two syntactic detectors READ-PREVIOUS and I-O-STATUS-07/CLOSE). Covers the ONE
/// directive-line parser (<see cref="FlagDirectiveLine"/>), the per-option source-line fold
/// (<see cref="FlagState"/>), and the end-to-end warning emission through <see cref="CompilerDriver"/>. Design
/// SSOT: <c>docs/rearchitecture/DESIGN-flag-directives.md</c>.
/// </summary>
public sealed class FlagDirectiveTests
{
    // ── The directive-line parser (§2023:7.3.14.2 / §2023:7.3.15.2) ───────────────────────────────────────────────────

    [Fact]
    public void Parse_Flag14_SingleOption_On()
    {
        Assert.True(FlagDirectiveLine.TryParse(FlagDirective.Flag14, "READ-PREVIOUS ON",
            out var options, out bool on, out string? error));
        Assert.Null(error);
        Assert.True(on);
        Assert.Equal([FlagOption.Flag14ReadPrevious], options);
    }

    [Fact]
    public void Parse_Flag14_MultipleOptions_AnyOrder_Off()
    {
        Assert.True(FlagDirectiveLine.TryParse(FlagDirective.Flag14, "EVALUATE READ-PREVIOUS OFF",
            out var options, out bool on, out _));
        Assert.False(on);
        Assert.Contains(FlagOption.Flag14ReadPrevious, options);
        Assert.Contains(FlagOption.Flag14Evaluate, options);
    }

    [Fact]
    public void Parse_All_YieldsEmptyOptionSet_TheFanOutMarker()
    {
        Assert.True(FlagDirectiveLine.TryParse(FlagDirective.Flag14, "ALL ON", out var options, out bool on, out _));
        Assert.True(on);
        Assert.Empty(options);   // empty ⇒ ALL fan-out at fold time
    }

    [Fact]
    public void Parse_Flag02_OnIsImplicit_WhenOnOffOmitted()
    {
        Assert.True(FlagDirectiveLine.TryParse(FlagDirective.Flag02, "I-O-STATUS-07",
            out var options, out bool on, out _));
        Assert.True(on);   // ON is not underlined: the implicit default (§2023:5.2.6.3, §2023:7.3.14.2)
        Assert.Equal([FlagOption.Flag02IoStatus07], options);
    }

    // §2023:7.3.14.2 / §2023:7.3.15.2 print ALL and ON NOT underlined: optional words (§2023:5.2.3), so §2023:5.2.6.3 makes each the
    // DEFAULT of its braces. The rendered pages (ISO PDF p.100 / p.102), not the OCR, decide the underlining.
    [Theory]
    [InlineData(FlagDirective.Flag14, "READ-PREVIOUS", "READ-PREVIOUS", true)]    // ON omitted  -> ON
    [InlineData(FlagDirective.Flag02, "I-O-STATUS-07", "I-O-STATUS-07", true)]
    [InlineData(FlagDirective.Flag14, "ALL", "", true)]                              // ON omitted  -> ON
    [InlineData(FlagDirective.Flag02, "ALL", "", true)]
    [InlineData(FlagDirective.Flag14, "OFF", "", false)]                             // ALL omitted -> ALL
    [InlineData(FlagDirective.Flag02, "OFF", "", false)]
    [InlineData(FlagDirective.Flag14, "ON", "", true)]
    [InlineData(FlagDirective.Flag02, "ON", "", true)]
    [InlineData(FlagDirective.Flag14, "", "", true)]                                 // both omitted -> ALL ON
    [InlineData(FlagDirective.Flag02, "", "", true)]
    [InlineData(FlagDirective.Flag14, "   ", "", true)]
    public void Parse_AllAndOn_AreTheDefaults_WhenOmitted(FlagDirective directive, string operand, string expectedWord, bool expectedOn)
    {
        Assert.True(FlagDirectiveLine.TryParse(directive, operand, out var options, out bool on, out string? error), error);
        Assert.Equal(expectedOn, on);
        if (expectedWord.Length == 0) Assert.Empty(options);   // empty => the ALL fan-out
        else Assert.Equal([FlagOptions.TryOption(directive, expectedWord)!.Value], options);
    }

    // §2023:5.2.6.4: within choice indicators enclosed by braces "any single alternative shall be specified only once"
    // — a repeat is a syntax error, never a silent merge; ALL is one alternative of the outer braces.
    [Theory]
    [InlineData(FlagDirective.Flag14, "VALUE-ZERO VALUE-ZERO ON")]
    [InlineData(FlagDirective.Flag14, "EVALUATE READ-PREVIOUS evaluate")]
    [InlineData(FlagDirective.Flag02, "I-O-STATUS-07 I-O-STATUS-07")]
    [InlineData(FlagDirective.Flag02, "ALL ALL ON")]
    [InlineData(FlagDirective.Flag14, "ALL ALL")]
    public void Parse_RepeatedAlternative_IsError(FlagDirective directive, string operand)
    {
        Assert.False(FlagDirectiveLine.TryParse(directive, operand, out _, out _, out string? error));
        Assert.Contains("more than once", error, StringComparison.Ordinal);
    }

    // ON / OFF is the second pair of braces: one alternative, written last. A mid-list or doubled one is an
    // error, and an option list is never confused with it.
    [Theory]
    [InlineData(FlagDirective.Flag14, "ON READ-PREVIOUS")]
    [InlineData(FlagDirective.Flag14, "READ-PREVIOUS OFF ON")]
    [InlineData(FlagDirective.Flag02, "ALL ON OFF")]
    [InlineData(FlagDirective.Flag02, "OFF OFF")]
    public void Parse_OnOffNotLast_IsError(FlagDirective directive, string operand)
    {
        Assert.False(FlagDirectiveLine.TryParse(directive, operand, out _, out _, out string? error));
        Assert.Contains("last word", error, StringComparison.Ordinal);
    }

    [Fact]
    public void Parse_UnknownOption_IsError()
    {
        Assert.False(FlagDirectiveLine.TryParse(FlagDirective.Flag14, "BOGUS ON", out _, out _, out string? error));
        Assert.NotNull(error);
    }

    [Fact]
    public void Parse_AllCombinedWithOption_IsError()
    {
        Assert.False(FlagDirectiveLine.TryParse(FlagDirective.Flag14, "ALL READ-PREVIOUS ON", out _, out _, out string? error));
        Assert.NotNull(error);
    }

    [Fact]
    public void Parse_SameWord_ResolvesPerDirective()
    {
        // I-O-STATUS-07 is a valid option of BOTH directives, with different meanings — the parse is scoped.
        Assert.True(FlagDirectiveLine.TryParse(FlagDirective.Flag14, "I-O-STATUS-07 ON", out var f14, out _, out _));
        Assert.Equal([FlagOption.Flag14IoStatus07], f14);
        Assert.True(FlagDirectiveLine.TryParse(FlagDirective.Flag02, "I-O-STATUS-07 ON", out var f02, out _, out _));
        Assert.Equal([FlagOption.Flag02IoStatus07], f02);
    }

    // ── The per-option source-line fold (§2023:7.3.14.4 / §2023:7.3.15.4 GR2/GR3/GR5) ─────────────────────────────────

    [Fact]
    public void Fold_DefaultsOff_AndIsStickyForwardStrictlyAfterTheDirective()
    {
        var state = FlagState.Build([new FlagEvent(5, FlagDirective.Flag14, true, [FlagOption.Flag14ReadPrevious])]);
        Assert.False(state.IsOnAt(4, FlagOption.Flag14ReadPrevious));   // before the directive
        Assert.False(state.IsOnAt(5, FlagOption.Flag14ReadPrevious));   // ON the directive line — strict < (applies to FOLLOWING text)
        Assert.True(state.IsOnAt(6, FlagOption.Flag14ReadPrevious));    // after
    }

    [Fact]
    public void Fold_All_FansOutToEveryOptionOfThatDirectiveOnly()
    {
        var state = FlagState.Build([new FlagEvent(3, FlagDirective.Flag14, true, [])]);   // ALL ON
        Assert.True(state.IsOnAt(5, FlagOption.Flag14ReadPrevious));
        Assert.True(state.IsOnAt(5, FlagOption.Flag14ValueZero));
        Assert.False(state.IsOnAt(5, FlagOption.Flag02IoStatus07));   // the OTHER directive is untouched
    }

    [Fact]
    public void Fold_AllOff_ResetsAPreviouslyEnabledOption()
    {
        var state = FlagState.Build(
        [
            new FlagEvent(2, FlagDirective.Flag14, true, [FlagOption.Flag14ReadPrevious]),
            new FlagEvent(4, FlagDirective.Flag14, false, []),   // ALL OFF — the GR2 reset
        ]);
        Assert.True(state.IsOnAt(3, FlagOption.Flag14ReadPrevious));
        Assert.False(state.IsOnAt(5, FlagOption.Flag14ReadPrevious));
    }

    [Fact]
    public void Fold_OtherDirectiveEvent_DoesNotAffectThisOption()
    {
        var state = FlagState.Build([new FlagEvent(3, FlagDirective.Flag02, true, [])]);   // FLAG-02 ALL ON
        Assert.False(state.IsOnAt(5, FlagOption.Flag14ReadPrevious));
    }

    // ── End-to-end: the warning emits through the compiler (Increment 0 detectors) ──────────────────────────

    private const string ReadPreviousProgram =
        "       IDENTIFICATION DIVISION.\n" +
        "       PROGRAM-ID. FLAGRP.\n" +
        "       ENVIRONMENT DIVISION.\n" +
        "       INPUT-OUTPUT SECTION.\n" +
        "       FILE-CONTROL.\n" +
        "           SELECT F ASSIGN TO \"f.dat\"\n" +
        "               ORGANIZATION IS INDEXED\n" +
        "               ACCESS MODE IS DYNAMIC\n" +
        "               RECORD KEY IS F-KEY.\n" +
        "       DATA DIVISION.\n" +
        "       FILE SECTION.\n" +
        "       FD F.\n" +
        "       01 F-REC.\n" +
        "          05 F-KEY PIC X(4).\n" +
        "       PROCEDURE DIVISION.\n" +
        "       MAIN.\n" +
        "           OPEN INPUT F.\n" +
        "{DIRECTIVE}" +
        "           READ F PREVIOUS RECORD\n" +
        "               AT END CONTINUE\n" +
        "           END-READ.\n" +
        "           CLOSE F.\n" +
        "           STOP RUN.\n";

    internal static IReadOnlyList<string> CompileWarnings(string source)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Flag_");
        try
        {
            string src = Path.Combine(dir, "flag.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.Combine(dir, "flag.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(r.Success, string.Join("\n", r.Errors));
            return r.Warnings;
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void Compile_Flag14ReadPreviousOn_EmitsCobol1621()
    {
        var warnings = CompileWarnings(ReadPreviousProgram.Replace("{DIRECTIVE}", "       >>FLAG-14 READ-PREVIOUS ON\n"));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_NoDirective_EmitsNoFlagWarning()
    {
        var warnings = CompileWarnings(ReadPreviousProgram.Replace("{DIRECTIVE}", ""));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_Flag14ReadPreviousOff_EmitsNoFlagWarning()
    {
        var warnings = CompileWarnings(ReadPreviousProgram.Replace("{DIRECTIVE}", "       >>FLAG-14 READ-PREVIOUS OFF\n"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // §2023:7.3.14.4 GR4 c flags "the WITH NO REWIND phrase or the UNIT phrase" — and §2023:14.9.6.3 SR2 makes REEL
    // the SAME phrase as UNIT, so all three spellings flag (the REEL arm was deliberately excluded before —
    // kb/Work PB141). The file must be SEQUENTIAL: §2023:14.9.6.3 SR1 restricts the phrases to sequential
    // organization, and PB140's COBOL1693 rejects them elsewhere (this fixture previously rode the
    // INDEXED ReadPreviousProgram).
    [Theory]
    [InlineData("CLOSE F WITH NO REWIND.")]
    [InlineData("CLOSE F UNIT.")]
    [InlineData("CLOSE F REEL.")]
    public void Compile_Flag02IoStatus07On_EmitsCobol1620_OnEachPhraseSpelling(string close)
    {
        string program =
            "       IDENTIFICATION DIVISION.\n" +
            "       PROGRAM-ID. FLAGNR.\n" +
            "       ENVIRONMENT DIVISION.\n" +
            "       INPUT-OUTPUT SECTION.\n" +
            "       FILE-CONTROL.\n" +
            "           SELECT F ASSIGN TO \"f.dat\".\n" +
            "       DATA DIVISION.\n" +
            "       FILE SECTION.\n" +
            "       FD F.\n" +
            "       01 F-REC PIC X(4).\n" +
            "       PROCEDURE DIVISION.\n" +
            "       MAIN.\n" +
            "           OPEN INPUT F.\n" +
            "       >>FLAG-02 I-O-STATUS-07 ON\n" +
            "           " + close + "\n" +
            "           STOP RUN.\n";
        var warnings = CompileWarnings(program);
        Assert.Contains(warnings, w => w.Contains("warning COBOL1620", StringComparison.Ordinal));
    }

    // ── PB1374: the printed defaults, end to end — ALL and ON omitted (§2023:5.2.6.3) ─────────────────────────────

    private static bool FlaggedValueZero(string directives) =>
        CompileWarnings(ValueProgram(directives, "01 NE PIC ZZ9.99 VALUE ZERO."))
            .Any(w => w.Contains("COBOL1621", StringComparison.Ordinal) && w.Contains("VALUE-ZERO", StringComparison.Ordinal));

    [Theory]
    [InlineData("       >>FLAG-14 VALUE-ZERO\n", true)]            // ON omitted: the option list is ON
    [InlineData("       >>FLAG-14 ALL\n", true)]                    // ON omitted: ALL is ON
    [InlineData("       >>FLAG-14 ON\n", true)]                     // ALL omitted: every option
    [InlineData("       >>FLAG-14\n", true)]                        // both omitted: ALL ON
    [InlineData("       >>FLAG-14\n       >>FLAG-14 OFF\n", false)] // OFF with ALL omitted turns every option off (GR2)
    [InlineData("       >>FLAG-14 VALUE-ZERO\n       >>FLAG-14 VALUE-ZERO OFF\n", false)]
    [InlineData("       >>FLAG-14 OFF\n", false)]                   // OFF from the default-off state flags nothing (GR5)
    public void Compile_Flag14_DefaultedBraces_SelectTheRightOptions(string directives, bool flagged) =>
        Assert.Equal(flagged, FlaggedValueZero(directives));

    [Theory]
    [InlineData("       >>FLAG-02 I-O-STATUS-07\n", true)]          // ON omitted
    [InlineData("       >>FLAG-02 ON\n", true)]                     // ALL omitted
    [InlineData("       >>FLAG-02\n", true)]                        // both omitted
    [InlineData("       >>FLAG-02\n       >>FLAG-02 OFF\n", false)]
    [InlineData("       >>FLAG-02 OFF\n", false)]
    public void Compile_Flag02_DefaultedBraces_SelectTheRightOptions(string directive, bool flagged)
    {
        string program =
            "       IDENTIFICATION DIVISION.\n" +
            "       PROGRAM-ID. FLAGDF.\n" +
            "       ENVIRONMENT DIVISION.\n" +
            "       INPUT-OUTPUT SECTION.\n" +
            "       FILE-CONTROL.\n" +
            "           SELECT F ASSIGN TO \"f.dat\".\n" +
            "       DATA DIVISION.\n" +
            "       FILE SECTION.\n" +
            "       FD F.\n" +
            "       01 F-REC PIC X(4).\n" +
            "       PROCEDURE DIVISION.\n" +
            "       MAIN.\n" +
            "           OPEN INPUT F.\n" +
            directive +
            "           CLOSE F UNIT.\n" +
            "           STOP RUN.\n";
        Assert.Equal(flagged, CompileWarnings(program).Any(w => w.Contains("COBOL1620", StringComparison.Ordinal)));
    }

    // ── Incr 1a: the VALUE-clause data options g NUM-ED-ZERO-FIGCONST + l VALUE-ZERO (§2023:7.3.15.4 GR4 g/l) ──

    private static string ValueProgram(string directives, string entry) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGVAL.\n       DATA DIVISION.\n" +
        "       WORKING-STORAGE SECTION.\n" + directives + "       " + entry + "\n" +
        "       PROCEDURE DIVISION.\n       MAIN.\n           STOP RUN.\n";

    [Fact]
    public void Compile_NumEdZeroFigconstOn_Flags_NumericEditedValueZero()
    {
        var warnings = CompileWarnings(ValueProgram(
            "       >>FLAG-14 NUM-ED-ZERO-FIGCONST ON\n", "01 NE PIC ZZ9.99 VALUE ZERO."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("NUM-ED-ZERO-FIGCONST", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_ValueZeroOn_Flags_NumericEditedValueZero()
    {
        var warnings = CompileWarnings(ValueProgram(
            "       >>FLAG-14 VALUE-ZERO ON\n", "01 NE PIC ZZ9.99 VALUE ZERO."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("VALUE-ZERO", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_NumEdZero_NotFlagged_OnPlainNumericItem()
    {
        // PIC 999 is category numeric (NOT numeric-edited) — GR4 g/l do not reach it.
        var warnings = CompileWarnings(ValueProgram(
            "       >>FLAG-14 NUM-ED-ZERO-FIGCONST ON\n", "01 PLAIN PIC 999 VALUE ZERO."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_NumEdZero_NotFlagged_WhenValueIsNumericLiteral()
    {
        // A numeric-edited item whose VALUE is a numeric literal (not the figurative ZERO) is not flagged.
        var warnings = CompileWarnings(ValueProgram(
            "       >>FLAG-14 NUM-ED-ZERO-FIGCONST ON\n", "01 NE PIC ZZ9 VALUE 5."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // ── Incr 3: FLAG-14 i REF-MOD-ZERO-LENGTH (§2023:7.3.15.4 GR4i) — a ref-mod flagged when the >>REF-MOD-ZERO-LENGTH
    //    directive is UNSPECIFIED at the site AND EC-BOUND-REF-MOD checking is on. ──

    private static string RefModProgram(string directives) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGI.\n       DATA DIVISION.\n" +
        "       WORKING-STORAGE SECTION.\n       01 W PIC X(5) VALUE \"HELLO\".\n       01 R PIC X(3).\n" +
        "       PROCEDURE DIVISION.\n       MAIN.\n" + directives + "           MOVE W(2:2) TO R.\n           STOP RUN.\n";

    [Fact]
    public void Compile_RefModZeroLengthOn_Flags_WhenUnspecifiedAndEcOn()
    {
        var warnings = CompileWarnings(RefModProgram(
            "       >>TURN EC-BOUND-REF-MOD CHECKING ON\n       >>FLAG-14 REF-MOD-ZERO-LENGTH ON\n"));
        Assert.Contains(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal)
            && w.Contains("REF-MOD-ZERO-LENGTH", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_RefModZeroLength_NotFlagged_WhenDirectiveExplicitlyOff()
    {
        // >>REF-MOD-ZERO-LENGTH OFF makes the directive explicitly specified — GR4 i requires the UNSPECIFIED state.
        var warnings = CompileWarnings(RefModProgram(
            "       >>TURN EC-BOUND-REF-MOD CHECKING ON\n       >>REF-MOD-ZERO-LENGTH OFF\n       >>FLAG-14 REF-MOD-ZERO-LENGTH ON\n"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_RefModZeroLength_NotFlagged_WhenEcBoundRefModOff()
    {
        var warnings = CompileWarnings(RefModProgram("       >>FLAG-14 REF-MOD-ZERO-LENGTH ON\n"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // ── Incr 2: the frontend-inline options (emitted in ConditionalCompilationProcessor, never reach the bound tree) ──

    // c EVALUATE (§2023:7.3.15.4 GR4c) — a >>EVALUATE directive carrying both a >>WHEN and a >>WHEN OTHER.
    private static string EvaluateDirectiveProgram(string otherArm) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGEV.\n       PROCEDURE DIVISION.\n       MAIN.\n" +
        "       >>DEFINE N AS 1\n       >>FLAG-14 EVALUATE ON\n       >>EVALUATE N\n       >>WHEN 1\n" +
        "           DISPLAY \"ONE\".\n" + otherArm + "       >>END-EVALUATE\n           STOP RUN.\n";

    [Fact]
    public void Compile_EvaluateOn_Flags_DirectiveWithWhenAndWhenOther()
    {
        var warnings = CompileWarnings(EvaluateDirectiveProgram("       >>WHEN OTHER\n           DISPLAY \"OTHER\".\n"));
        // Frontend-inline warnings carry a path(line,col) prefix (unlike the bound-option edition warnings), so match
        // on the code + option rather than a leading "warning".
        Assert.Contains(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal)
            && w.Contains(">>FLAG-14 EVALUATE", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_Evaluate_NotFlagged_WithoutWhenOther()
    {
        var warnings = CompileWarnings(EvaluateDirectiveProgram(""));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // b COMPILE-TIME-ARITHMETIC-EXPRESSIONS (§2023:7.3.15.4 GR4b) — a compile-time arithmetic expression with an operator.
    private static string DefineArithmeticProgram(string expr) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGB.\n       PROCEDURE DIVISION.\n       MAIN.\n" +
        "       >>FLAG-14 COMPILE-TIME-ARITHMETIC-EXPRESSIONS ON\n       >>DEFINE X AS " + expr + "\n           STOP RUN.\n";

    [Fact]
    public void Compile_CompileTimeArithmeticOn_Flags_ExpressionWithOperator()
    {
        var warnings = CompileWarnings(DefineArithmeticProgram("1 + 2"));
        Assert.Contains(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal)
            && w.Contains("COMPILE-TIME-ARITHMETIC-EXPRESSIONS", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_CompileTimeArithmetic_NotFlagged_ForSoleLiteral()
    {
        // A bare single literal is not an arithmetic expression — no operator, nothing to flag.
        var warnings = CompileWarnings(DefineArithmeticProgram("5"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // ── Incr 1b: FLAG-14 j VALUE-EDITING (§2023:7.3.15.4 GR4j) — numeric-edited VALUE literal without editing symbols ──

    [Fact]
    public void Compile_ValueEditingOn_Flags_NumericLiteralOnNumericEdited()
    {
        // A numeric literal on a numeric-edited item carries no editing symbols (editing is now auto-supplied).
        var warnings = CompileWarnings(ValueProgram("       >>FLAG-14 VALUE-EDITING ON\n", "01 A PIC ZZZ9 VALUE 5."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("VALUE-EDITING", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_ValueEditingOn_Flags_NonnumericLiteralWithoutEditingSymbols()
    {
        var warnings = CompileWarnings(ValueProgram("       >>FLAG-14 VALUE-EDITING ON\n", "01 B PIC ZZZ9 VALUE \"0005\"."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("VALUE-EDITING", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_ValueEditing_NotFlagged_WhenLiteralContainsEditingSymbols()
    {
        // "1,234" already carries an editing symbol (the comma) — the edited form, not flagged.
        var warnings = CompileWarnings(ValueProgram("       >>FLAG-14 VALUE-EDITING ON\n", "01 C PIC Z,ZZ9 VALUE \"1,234\"."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_ValueEditing_NotFlagged_OnFigurativeConstant()
    {
        // A figurative constant is not "a literal" for j (it is g/l/k territory).
        var warnings = CompileWarnings(ValueProgram("       >>FLAG-14 VALUE-EDITING ON\n", "01 D PIC ZZZ9 VALUE ZERO."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // ── Incr 1b: FLAG-14 k VALUE-FIG-CON-LENGTH (§2023:7.3.15.4 GR4k) — figurative VALUE on an item with no length ──

    [Fact]
    public void Compile_ValueFigConLengthOn_Flags_FigurativeValueNoPictureNoUsage()
    {
        var warnings = CompileWarnings(ValueProgram("       >>FLAG-14 VALUE-FIG-CON-LENGTH ON\n", "01 A VALUE SPACE."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("VALUE-FIG-CON-LENGTH", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_ValueFigConLengthOn_Flags_UsageDisplayWithoutPicture()
    {
        // USAGE DISPLAY without a PICTURE still has no specified length.
        var warnings = CompileWarnings(ValueProgram("       >>FLAG-14 VALUE-FIG-CON-LENGTH ON\n", "01 E USAGE DISPLAY VALUE SPACE."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("VALUE-FIG-CON-LENGTH", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_ValueFigConLength_NotFlagged_WhenPicturePresent()
    {
        var warnings = CompileWarnings(ValueProgram("       >>FLAG-14 VALUE-FIG-CON-LENGTH ON\n", "01 C PIC XXX VALUE SPACE."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_ValueFigConLength_NotFlagged_OnLengthImplyingUsage()
    {
        // COMP-2 implies a fixed length (8 bytes) — the item's length is specified.
        var warnings = CompileWarnings(ValueProgram("       >>FLAG-14 VALUE-FIG-CON-LENGTH ON\n", "01 D USAGE COMP-2 VALUE ZERO."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_ValueFigConLength_NotFlagged_OnGroupItem()
    {
        // A group's figurative VALUE is filled to the subordinates' length (§2023:13.18.63.3 SR13) — length is specified.
        var warnings = CompileWarnings(ValueProgram("       >>FLAG-14 VALUE-FIG-CON-LENGTH ON\n",
            "01 G VALUE SPACE.\n          05 GA PIC X."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // ── Incr 1c: FLAG-14 m WRITE-END-OF-PAGE (§2023:7.3.15.4 GR4m) — WRITE + file has LINAGE + no AT EOP ──

    private static string WriteProgram(bool linage, string directive, string writeStmt) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGWR.\n       ENVIRONMENT DIVISION.\n" +
        "       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n           SELECT OUTF ASSIGN \"of.txt\".\n" +
        "       DATA DIVISION.\n       FILE SECTION.\n" +
        (linage ? "       FD OUTF\n           LINAGE IS 60 LINES.\n" : "       FD OUTF.\n") +
        "       01 OUT-REC PIC X(80).\n       PROCEDURE DIVISION.\n       MAIN.\n           OPEN OUTPUT OUTF.\n" +
        directive + "           " + writeStmt + "\n           CLOSE OUTF.\n           STOP RUN.\n";

    [Fact]
    public void Compile_WriteEndOfPageOn_Flags_WriteWithoutEopOnLinageFile()
    {
        var warnings = CompileWarnings(WriteProgram(linage: true,
            "       >>FLAG-14 WRITE-END-OF-PAGE ON\n", "WRITE OUT-REC."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("WRITE-END-OF-PAGE", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_WriteEndOfPage_NotFlagged_WhenEopPhraseIsPresent()
    {
        var warnings = CompileWarnings(WriteProgram(linage: true,
            "       >>FLAG-14 WRITE-END-OF-PAGE ON\n", "WRITE OUT-REC AT END-OF-PAGE CONTINUE END-WRITE."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_WriteEndOfPage_NotFlagged_OnNonLinageFile()
    {
        // The file has no LINAGE clause, so a WRITE to it does not "allow" an END-OF-PAGE phrase (§2023:14.9.51).
        var warnings = CompileWarnings(WriteProgram(linage: false,
            "       >>FLAG-14 WRITE-END-OF-PAGE ON\n", "WRITE OUT-REC."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // ── Incr 1c: FLAG-02 f TERMINATE-WITH-VARYING (§2023:7.3.14.4 GR4f) — TERMINATE of a report with a VARYING clause ──

    private static string ReportProgram(bool varying, string directive) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGT.\n       ENVIRONMENT DIVISION.\n" +
        "       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n           SELECT RPT ASSIGN \"r.rpt\".\n" +
        "       DATA DIVISION.\n       FILE SECTION.\n       FD RPT REPORT IS R.\n" +
        "       WORKING-STORAGE SECTION.\n       01 WS-SEQ PIC 9 VALUE 0.\n" +
        "       REPORT SECTION.\n       RD R.\n       01 DET TYPE DE.\n          02 LINE PLUS 1.\n" +
        (varying
            ? "             03 COLUMNS ARE 1 5 PIC Z9 SOURCE IS RV\n                VARYING RV FROM WS-SEQ BY 1.\n"
            : "             03 COLUMN 1 PIC Z9 SOURCE IS WS-SEQ.\n") +
        "       PROCEDURE DIVISION.\n       MAIN.\n           OPEN OUTPUT RPT.\n           INITIATE R.\n" +
        "           GENERATE DET.\n" + directive + "           TERMINATE R.\n           CLOSE RPT.\n           STOP RUN.\n";

    [Fact]
    public void Compile_TerminateWithVaryingOn_Flags_ReportContainingVarying()
    {
        var warnings = CompileWarnings(ReportProgram(varying: true, "       >>FLAG-02 TERMINATE-WITH-VARYING ON\n"));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1620", StringComparison.Ordinal)
            && w.Contains("TERMINATE-WITH-VARYING", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_TerminateWithVarying_NotFlagged_ReportWithoutVarying()
    {
        var warnings = CompileWarnings(ReportProgram(varying: false, "       >>FLAG-02 TERMINATE-WITH-VARYING ON\n"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    // ── Incr 3: FLAG-02 d MOVE-TO-SAME-NAME (§2023:7.3.14.4 GR4d) — a MOVE whose sending and receiving operands are the
    //    SAME data description entry, when that DDE is (1) category alphanumeric-edited, or (2) has a subordinate
    //    OCCURS…DEPENDING whose DEPENDING item is subordinate to it. ──

    private static string MoveProgram(string dataEntries, string directive, string moveStmt) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGMV.\n       DATA DIVISION.\n" +
        "       WORKING-STORAGE SECTION.\n" + dataEntries +
        "       PROCEDURE DIVISION.\n       MAIN.\n" + directive + "           " + moveStmt + "\n           STOP RUN.\n";

    [Fact]
    public void Compile_MoveToSameNameOn_AmbiguousOperand_ReportsCobol1639OncePerOperand_NotAgainAtTheVerb()
    {
        // kb/Work PB4119: the flag pass's declaration lookup is the resolver's silent ProbeDeclaration, so the ambiguous
        // `X` (declared under G1 and G2, §2023:8.4.2.2.1) is COBOL1639's once at each operand and never again at the MOVE.
        string dir = ScratchDirectory.Create("WiseOwlCobol_Flag_");
        try
        {
            string src = Path.Combine(dir, "flag.cob");
            File.WriteAllText(src, MoveProgram(
                "       01 G1.\n          05 X PIC X(3).\n       01 G2.\n          05 X PIC X(3).\n",
                "       >>FLAG-02 MOVE-TO-SAME-NAME ON\n", "MOVE X TO X."));
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023, true), Path.Combine(dir, "flag.dll"), CheckOnly: true,
                SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.Equal(2, r.Warnings.Count(w => w.Contains("COBOL1639", StringComparison.Ordinal)));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void Compile_MoveToSameNameOn_Flags_AlphanumericEditedSelfMove()
    {
        // MOVE AE TO AE where AE is alphanumeric-edited (PIC X(3)BX(3), a 'B' insertion) — GR4 d condition (1).
        var warnings = CompileWarnings(MoveProgram(
            "       01 AE PIC X(3)BX(3).\n", "       >>FLAG-02 MOVE-TO-SAME-NAME ON\n", "MOVE AE TO AE."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1620", StringComparison.Ordinal)
            && w.Contains("MOVE-TO-SAME-NAME", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_MoveToSameNameOn_Flags_SubordinateOdoSelfMove()
    {
        // MOVE G TO G where G has a subordinate OCCURS…DEPENDING ON CNT and CNT is subordinate to G — GR4 d (2).
        var warnings = CompileWarnings(MoveProgram(
            "       01 G.\n          05 CNT PIC 9.\n          05 T OCCURS 1 TO 5 DEPENDING ON CNT PIC X.\n",
            "       >>FLAG-02 MOVE-TO-SAME-NAME ON\n", "MOVE G TO G."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1620", StringComparison.Ordinal)
            && w.Contains("MOVE-TO-SAME-NAME", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_MoveToSameName_NotFlagged_PlainAlphanumericSelfMove()
    {
        // MOVE PL TO PL where PL is a plain alphanumeric item (no edit mask, no subordinate ODO) — neither GR4 d arm.
        var warnings = CompileWarnings(MoveProgram(
            "       01 PL PIC X(7).\n", "       >>FLAG-02 MOVE-TO-SAME-NAME ON\n", "MOVE PL TO PL."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_MoveToSameName_NotFlagged_DifferentDescriptionEntries()
    {
        // MOVE AE TO AF — two DISTINCT (though identically-described) DDEs are not "the same data description entry".
        var warnings = CompileWarnings(MoveProgram(
            "       01 AE PIC X(3)BX(3).\n       01 AF PIC X(3)BX(3).\n",
            "       >>FLAG-02 MOVE-TO-SAME-NAME ON\n", "MOVE AE TO AF."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_MoveToSameName_NotFlagged_OdoDependingItemOutsideTheGroup()
    {
        // The DEPENDING item CNT is declared OUTSIDE G (§2023:13.18.38.3 SR20 permits this), so it is NOT subordinate to
        // the moved DDE — GR4 d (2) requires the DEPENDING item be subordinate to the DDE.
        var warnings = CompileWarnings(MoveProgram(
            "       01 CNT PIC 9.\n       01 G.\n          05 T OCCURS 1 TO 5 DEPENDING ON CNT PIC X.\n",
            "       >>FLAG-02 MOVE-TO-SAME-NAME ON\n", "MOVE G TO G."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    /// <summary>kb/Work PB1952 — §2023:7.3.14.4 GR4 d) and e) are asked of every source element, a METHOD included: its
    /// operands resolve in its own name scope (§2023:11.7.4 GR5) over its class half's forest. The method-local AE and IX
    /// and the object's OAE and OX are each flagged once; before the fix the pass resolved nothing in a method and
    /// none of the four warned.</summary>
    [Fact]
    public void Compile_MethodBody_FlagsMoveToSameNameAndIndexSet()
    {
        const string source =
            "       >>FLAG-02 MOVE-TO-SAME-NAME ON\n" +
            "       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON\n" +
            "       IDENTIFICATION DIVISION.\n       CLASS-ID. FLGMC.\n" +
            "       IDENTIFICATION DIVISION.\n       OBJECT.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n" +
            "       01 OT.\n          05 OTE PIC X OCCURS 3 INDEXED BY OX.\n       01 OAE PIC XX/X.\n" +
            "       PROCEDURE DIVISION.\n" +
            "       IDENTIFICATION DIVISION.\n       METHOD-ID. GO1.\n       DATA DIVISION.\n       LOCAL-STORAGE SECTION.\n" +
            "       01 AE PIC XX/X.\n       01 T.\n          05 TE PIC X OCCURS 3 INDEXED BY IX.\n" +
            "       PROCEDURE DIVISION.\n" +
            "       >>TURN EC-RANGE-INDEX CHECKING ON\n" +
            "           MOVE AE TO AE\n           MOVE OAE TO OAE\n           SET IX TO 2\n           SET OX TO 2\n" +
            "           DISPLAY AE.\n       END METHOD GO1.\n       END OBJECT.\n       END CLASS FLGMC.\n";
        var flagged = CompileWarnings(source).Where(w => w.Contains("COBOL1620", StringComparison.Ordinal)).ToList();
        Assert.Equal(2, flagged.Count(w => w.Contains("MOVE-TO-SAME-NAME", StringComparison.Ordinal)));
        Assert.Equal(2, flagged.Count(w => w.Contains("RANGE-EXCEPTION-FOR-INDEX", StringComparison.Ordinal)));
    }

    /// <summary>kb/Work PB5932 (listing step 6b-close review R1-1) — a FACTORY or OBJECT half declares files too, and every
    /// file question the flag pass asks inside its methods is the method's element's: the record-name and the FILE
    /// file-name forms of one WRITE find the one LINAGE file (§2023:7.3.15.4 GR4m), a relation on the half's FILE STATUS
    /// item tests it (GR4 e), and a method's own open-mode USE declarative governs that method's keyed WRITE (GR4 d) and
    /// no sibling method's. Before the fix the pass looked for files in program units only: WRITE FREC in a method, the
    /// FILE STATUS relation and the method's declarative were all missed.</summary>
    private const string FactoryFilesSource =
        "       >>FLAG-14 WRITE-END-OF-PAGE ON\n" +
        "       >>FLAG-14 I-O-STATUS-04 ON\n" +
        "       >>FLAG-14 I-O-DECLARATIVE ON\n" +
        "       IDENTIFICATION DIVISION.\n       CLASS-ID. FLGFF.\n" +
        "       IDENTIFICATION DIVISION.\n       FACTORY.\n       ENVIRONMENT DIVISION.\n       INPUT-OUTPUT SECTION.\n" +
        "       FILE-CONTROL.\n           SELECT FF ASSIGN TO \"ff.dat\".\n" +
        "           SELECT FI ASSIGN TO \"fi.dat\" ORGANIZATION IS INDEXED\n" +
        "               ACCESS MODE IS DYNAMIC RECORD KEY IS FI-KEY FILE STATUS IS FS.\n" +
        "       DATA DIVISION.\n       FILE SECTION.\n       FD FF LINAGE IS 10 LINES.\n       01 FREC PIC X(10).\n" +
        "       FD FI.\n       01 FI-REC.\n          05 FI-KEY PIC X(4).\n" +
        "       WORKING-STORAGE SECTION.\n       01 X PIC X(10).\n       01 FS PIC XX.\n" +
        "       PROCEDURE DIVISION.\n" +
        "       IDENTIFICATION DIVISION.\n       METHOD-ID. WRA.\n       PROCEDURE DIVISION.\n" +
        "           WRITE FREC.\n       END METHOD WRA.\n" +
        "       IDENTIFICATION DIVISION.\n       METHOD-ID. WRB.\n       PROCEDURE DIVISION.\n" +
        "           WRITE FILE FF FROM X.\n       END METHOD WRB.\n" +
        "       IDENTIFICATION DIVISION.\n       METHOD-ID. STS.\n       PROCEDURE DIVISION.\n" +
        "           IF FS = \"04\"\n               CONTINUE\n           END-IF.\n       END METHOD STS.\n" +
        "       IDENTIFICATION DIVISION.\n       METHOD-ID. DCL.\n       PROCEDURE DIVISION.\n" +
        "       DECLARATIVES.\n       D-SEC SECTION.\n           USE AFTER STANDARD ERROR PROCEDURE ON I-O.\n" +
        "       D-PARA.\n           DISPLAY \"E\".\n       END DECLARATIVES.\n" +
        "       MAIN SECTION.\n       M.\n           WRITE FI-REC.\n       END METHOD DCL.\n" +
        "       IDENTIFICATION DIVISION.\n       METHOD-ID. NDC.\n       PROCEDURE DIVISION.\n" +
        "           WRITE FI-REC.\n       END METHOD NDC.\n" +
        "       END FACTORY.\n       END CLASS FLGFF.\n";

    [Fact]
    public void Compile_MethodBody_FileQuestionsAreTheMethodElements()
    {
        var flagged = CompileWarnings(FactoryFilesSource).Where(w => w.Contains("COBOL1621", StringComparison.Ordinal)).ToList();
        Assert.Equal(2, flagged.Count(w => w.Contains("WRITE-END-OF-PAGE", StringComparison.Ordinal)));   // WRA and WRB
        Assert.Single(flagged, w => w.Contains("I-O-STATUS-04", StringComparison.Ordinal));               // STS
        Assert.Single(flagged, w => w.Contains("I-O-DECLARATIVE", StringComparison.Ordinal));             // DCL, not NDC
    }

    [Fact]
    public void Compile_MoveToSameName_NotFlagged_WhenDirectiveOff()
    {
        var warnings = CompileWarnings(MoveProgram(
            "       01 AE PIC X(3)BX(3).\n", "       >>FLAG-02 MOVE-TO-SAME-NAME OFF\n", "MOVE AE TO AE."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    // ── Incr 3: FLAG-02 e RANGE-EXCEPTION-FOR-INDEX (§2023:7.3.14.4 GR4e) — a Format-1 index-assignment (SET … TO) or
    //    Format-2 index-arithmetic (SET … UP/DOWN BY) whose receiver is an INDEX-NAME, flagged when EC-RANGE-INDEX
    //    checking is enabled. Only index-names range-check (§2023:14.9.39.4 Format-1 GR2b copies a class-index DATA item
    //    unchanged), so a USAGE INDEX data item / plain numeric receiver is NOT flagged. ──

    private static string SetIndexProgram(string extraEntries, string directive, string setStmt) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGSI.\n       DATA DIVISION.\n" +
        "       WORKING-STORAGE SECTION.\n       01 T.\n          05 E OCCURS 5 TIMES INDEXED BY IDX PIC X.\n" +
        extraEntries + "       PROCEDURE DIVISION.\n       MAIN.\n" + directive + "           " + setStmt +
        "\n           STOP RUN.\n";

    [Fact]
    public void Compile_RangeExceptionForIndexOn_Flags_SetIndexNameTo_WhenEcOn()
    {
        var warnings = CompileWarnings(SetIndexProgram("",
            "       >>TURN EC-RANGE-INDEX CHECKING ON\n       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON\n", "SET IDX TO 3."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1620", StringComparison.Ordinal)
            && w.Contains("RANGE-EXCEPTION-FOR-INDEX", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_RangeExceptionForIndexOn_Flags_SetIndexNameUpBy_WhenEcOn()
    {
        var warnings = CompileWarnings(SetIndexProgram("",
            "       >>TURN EC-RANGE-INDEX CHECKING ON\n       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON\n", "SET IDX UP BY 1."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1620", StringComparison.Ordinal)
            && w.Contains("RANGE-EXCEPTION-FOR-INDEX", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_RangeExceptionForIndexOn_Flags_ViaEcAllHierarchy()
    {
        // >>TURN EC-ALL CHECKING ON enables the level-3 EC-RANGE-INDEX through the exception hierarchy.
        var warnings = CompileWarnings(SetIndexProgram("",
            "       >>TURN EC-ALL CHECKING ON\n       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON\n", "SET IDX TO 3."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1620", StringComparison.Ordinal)
            && w.Contains("RANGE-EXCEPTION-FOR-INDEX", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_RangeExceptionForIndex_NotFlagged_WhenEcRangeIndexOff()
    {
        // GR4 e fires only when EC-RANGE-INDEX checking is enabled (default OFF) — no >>TURN, no flag.
        var warnings = CompileWarnings(SetIndexProgram("",
            "       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON\n", "SET IDX TO 3."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_RangeExceptionForIndex_NotFlagged_OnUsageIndexDataItemReceiver()
    {
        // A class-index DATA item (USAGE INDEX) receiver copies its value UNCHANGED (§2023:14.9.39.4 Format-1 GR2b) and
        // never raises EC-RANGE-INDEX, so it is NOT flagged — only an index-NAME receiver range-checks.
        var warnings = CompileWarnings(SetIndexProgram("       01 IXD USAGE INDEX.\n",
            "       >>TURN EC-RANGE-INDEX CHECKING ON\n       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON\n", "SET IXD TO IDX."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_RangeExceptionForIndex_NotFlagged_OnPlainNumericReceiver()
    {
        // SET of a plain numeric item is not an index-assignment into an index — no flag. The sender is
        // index-name-2, the ONLY sender ISO §2023:14.9.39.3 SR4 admits for a numeric receiver ("If identifier-1
        // references a numeric data item, index-name-2 shall be specified"); this fixture used to write
        // `SET N TO 3.`, source SR4 forbids and COBOL2326 now refuses (kb/Work PB212).
        var warnings = CompileWarnings(SetIndexProgram("       01 N PIC 9(4).\n",
            "       >>TURN EC-RANGE-INDEX CHECKING ON\n       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON\n", "SET N TO IDX."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_RangeExceptionForIndex_NotFlagged_WhenDirectiveOff()
    {
        var warnings = CompileWarnings(SetIndexProgram("",
            "       >>TURN EC-RANGE-INDEX CHECKING ON\n       >>FLAG-02 RANGE-EXCEPTION-FOR-INDEX OFF\n", "SET IDX TO 3."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    // ── Incr 4: FLAG-14 e I-O-STATUS-04 / f I-O-STATUS-07 (§2023:7.3.15.4 GR4 e/f) — a reference to a FILE STATUS data
    //    item that tests for '04'/'07': a relation comparing it to the literal, or a level-88 condition-name whose
    //    VALUE is '04'/'07'. ──

    private static string IoStatusProgram(string statusEntry, string directive, string conditions) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGIOS.\n       ENVIRONMENT DIVISION.\n" +
        "       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n" +
        "           SELECT F ASSIGN TO \"f.dat\" ORGANIZATION IS INDEXED\n" +
        "               ACCESS MODE IS DYNAMIC RECORD KEY IS F-KEY FILE STATUS IS FS.\n" +
        "       DATA DIVISION.\n       FILE SECTION.\n       FD F.\n       01 F-REC.\n          05 F-KEY PIC X(4).\n" +
        "       WORKING-STORAGE SECTION.\n" + statusEntry + "       01 WS PIC XX.\n" +
        "       PROCEDURE DIVISION.\n       MAIN.\n" + directive + conditions + "           STOP RUN.\n";

    private const string PlainFs = "       01 FS PIC XX.\n";
    private const string FsWith88 = "       01 FS PIC XX.\n          88 FS-DUP-KEY VALUE \"07\".\n          88 FS-AVAIL VALUE \"04\".\n";

    private static string If(string cond) => "           IF " + cond + "\n               CONTINUE\n           END-IF.\n";

    [Fact]
    public void Compile_IoStatus04On_Flags_RelationTestingFileStatusFor04()
    {
        var warnings = CompileWarnings(IoStatusProgram(PlainFs,
            "       >>FLAG-14 I-O-STATUS-04 ON\n", If("FS = \"04\"")));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("I-O-STATUS-04", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoStatus07On_Flags_ReverseOrderRelation()
    {
        // The FILE-STATUS item may be on EITHER side of the relation ('07' = FS).
        var warnings = CompileWarnings(IoStatusProgram(PlainFs,
            "       >>FLAG-14 I-O-STATUS-07 ON\n", If("\"07\" = FS")));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("I-O-STATUS-07", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoStatus04On_Flags_Level88ConditionNameForFileStatus()
    {
        // A reference to a level-88 condition-name whose VALUE is '04', defined on the FILE-STATUS item.
        var warnings = CompileWarnings(IoStatusProgram(FsWith88,
            "       >>FLAG-14 I-O-STATUS-04 ON\n", If("FS-AVAIL")));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("I-O-STATUS-04", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoStatus_NotFlagged_RelationAgainstADifferentStatusValue()
    {
        var warnings = CompileWarnings(IoStatusProgram(PlainFs,
            "       >>FLAG-14 I-O-STATUS-04 ON\n       >>FLAG-14 I-O-STATUS-07 ON\n", If("FS = \"05\"")));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoStatus_NotFlagged_RelationOnANonFileStatusItem()
    {
        // WS is not named in any FILE STATUS clause — comparing it to '04' is not a FILE-STATUS reference.
        var warnings = CompileWarnings(IoStatusProgram(PlainFs,
            "       >>FLAG-14 I-O-STATUS-04 ON\n", If("WS = \"04\"")));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoStatus_PerOptionGating_Only04On_DoesNotFlag07()
    {
        var warnings = CompileWarnings(IoStatusProgram(PlainFs,
            "       >>FLAG-14 I-O-STATUS-04 ON\n", If("FS = \"07\"")));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoStatus_NotFlagged_WhenDirectiveOff()
    {
        var warnings = CompileWarnings(IoStatusProgram(PlainFs, "", If("FS = \"04\"")));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // ── Incr 4: FLAG-14 d I-O-DECLARATIVE (§2023:7.3.15.4 GR4 d; E.2 item 19) — an INVALID-KEY-capable I-O statement
    //    without INVALID KEY (or an AT-END-capable READ without AT END) while an open-mode USE declarative is
    //    present in the unit (it now executes on the exception at 2023). ──

    private const string IndexedSelect = " ORGANIZATION IS INDEXED\n               ACCESS MODE IS DYNAMIC RECORD KEY IS F-KEY.\n";
    private const string SequentialSelect = " ORGANIZATION IS SEQUENTIAL.\n";

    private static string IoDeclProgram(string selectTail, string? declMode, string directive, string procStmts) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGIOD.\n       ENVIRONMENT DIVISION.\n" +
        "       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n           SELECT F ASSIGN TO \"f.dat\"" + selectTail +
        "       DATA DIVISION.\n       FILE SECTION.\n       FD F.\n       01 F-REC.\n          05 F-KEY PIC X(4).\n" +
        "       PROCEDURE DIVISION.\n" +
        (declMode is null ? "" :
            "       DECLARATIVES.\n       D-SEC SECTION.\n           USE AFTER STANDARD ERROR PROCEDURE ON " + declMode +
            ".\n       D-PARA.\n           DISPLAY \"E\".\n       END DECLARATIVES.\n") +
        "       MAIN SECTION.\n       M.\n" + directive + procStmts + "           CLOSE F.\n           STOP RUN.\n";

    [Fact]
    public void Compile_IoDeclarativeOn_Flags_KeyedWriteWithoutInvalidKey()
    {
        var warnings = CompileWarnings(IoDeclProgram(IndexedSelect, "I-O",
            "       >>FLAG-14 I-O-DECLARATIVE ON\n", "           OPEN I-O F.\n           WRITE F-REC.\n"));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("I-O-DECLARATIVE", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoDeclarativeOn_Flags_SequentialReadWithoutAtEnd()
    {
        // A READ NEXT (sequential retrieval, AT-END-capable) without AT END, with an INPUT declarative present.
        var warnings = CompileWarnings(IoDeclProgram(IndexedSelect, "INPUT",
            "       >>FLAG-14 I-O-DECLARATIVE ON\n", "           OPEN INPUT F.\n           READ F NEXT RECORD.\n"));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1621", StringComparison.Ordinal)
            && w.Contains("I-O-DECLARATIVE", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoDeclarative_NotFlagged_WhenInvalidKeyPhrasePresent()
    {
        var warnings = CompileWarnings(IoDeclProgram(IndexedSelect, "I-O",
            "       >>FLAG-14 I-O-DECLARATIVE ON\n",
            "           OPEN I-O F.\n           WRITE F-REC INVALID KEY CONTINUE END-WRITE.\n"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoDeclarative_NotFlagged_WhenNoDeclarativePresent()
    {
        var warnings = CompileWarnings(IoDeclProgram(IndexedSelect, declMode: null,
            "       >>FLAG-14 I-O-DECLARATIVE ON\n", "           OPEN I-O F.\n           WRITE F-REC.\n"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoDeclarative_NotFlagged_OnSequentialFile_WriteHasNoInvalidKeyCondition()
    {
        // A SEQUENTIAL-organization file never raises an invalid-key condition, so its WRITE is not INVALID-KEY-capable.
        var warnings = CompileWarnings(IoDeclProgram(SequentialSelect, "OUTPUT",
            "       >>FLAG-14 I-O-DECLARATIVE ON\n", "           OPEN OUTPUT F.\n           WRITE F-REC.\n"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoDeclarative_AtEndRule_NotTriggeredByOutputOnlyDeclarative()
    {
        // The AT-END rule requires an INPUT or I-O declarative; a USE ON OUTPUT does not trigger it for a READ NEXT.
        var warnings = CompileWarnings(IoDeclProgram(IndexedSelect, "OUTPUT",
            "       >>FLAG-14 I-O-DECLARATIVE ON\n", "           OPEN INPUT F.\n           READ F NEXT RECORD.\n"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_IoDeclarative_NotFlagged_WhenDirectiveOff()
    {
        var warnings = CompileWarnings(IoDeclProgram(IndexedSelect, "I-O", "", "           OPEN I-O F.\n           WRITE F-REC.\n"));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1621", StringComparison.Ordinal));
    }

    // ── Incr 4: FLAG-02 b EC-PROGRAM-EXCEPTIONS (§2023:7.3.14.4 GR4b) — a >>TURN for an EC-PROGRAM-family exception in a
    //    source element that calls a function or invokes a method. ──

    private static string EcProgramProgram(string directive, string turn, string stmt) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. FLGECP.\n       DATA DIVISION.\n" +
        "       WORKING-STORAGE SECTION.\n       01 N PIC 9(4) VALUE 5.\n       01 R PIC 9(4).\n" +
        "       PROCEDURE DIVISION.\n       MAIN.\n" + directive + turn + "           " + stmt + "\n           STOP RUN.\n";

    [Fact]
    public void Compile_EcProgramExceptionsOn_Flags_TurnForEcProgram_WhenElementCallsAFunction()
    {
        var warnings = CompileWarnings(EcProgramProgram(
            "       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON\n", "       >>TURN EC-PROGRAM CHECKING ON\n",
            "COMPUTE R = FUNCTION MAX(N 3)."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1620", StringComparison.Ordinal)
            && w.Contains("EC-PROGRAM-EXCEPTIONS", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_EcProgramExceptionsOn_Flags_TurnForEcAll_WhenElementCallsAFunction()
    {
        // EC-ALL is in the EC-PROGRAM family (it covers EC-PROGRAM-*).
        var warnings = CompileWarnings(EcProgramProgram(
            "       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON\n", "       >>TURN EC-ALL CHECKING ON\n",
            "COMPUTE R = FUNCTION MAX(N 3)."));
        Assert.Contains(warnings, w => w.Contains("warning COBOL1620", StringComparison.Ordinal)
            && w.Contains("EC-PROGRAM-EXCEPTIONS", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_EcProgramExceptions_NotFlagged_WhenElementHasNoFunctionOrMethod()
    {
        var warnings = CompileWarnings(EcProgramProgram(
            "       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON\n", "       >>TURN EC-PROGRAM CHECKING ON\n", "ADD 1 TO N."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_EcProgramExceptions_NotFlagged_ForANonEcProgramExceptionTurn()
    {
        // A >>TURN for EC-SIZE (not an EC-PROGRAM-family name) is not flagged, even with a function call present.
        var warnings = CompileWarnings(EcProgramProgram(
            "       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON\n", "       >>TURN EC-SIZE CHECKING ON\n",
            "COMPUTE R = FUNCTION MAX(N 3)."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }

    [Fact]
    public void Compile_EcProgramExceptions_NotFlagged_WhenDirectiveOff()
    {
        var warnings = CompileWarnings(EcProgramProgram(
            "       >>FLAG-02 EC-PROGRAM-EXCEPTIONS OFF\n", "       >>TURN EC-PROGRAM CHECKING ON\n",
            "COMPUTE R = FUNCTION MAX(N 3)."));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1620", StringComparison.Ordinal));
    }
}
