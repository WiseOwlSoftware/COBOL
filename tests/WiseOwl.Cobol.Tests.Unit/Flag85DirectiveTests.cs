// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The <c>&gt;&gt;FLAG-85</c> (§2002:7.2.11) and <c>&gt;&gt;FLAG-NATIVE-ARITHMETIC</c> (§2002:7.2.12)
/// directives: the operand parse (<see cref="FlagDirectiveLine"/>), the per-option fold (<see cref="FlagState"/>), and one
/// positive and one negative witness per GR4 sub-rule through <see cref="CompilerDriver"/> at <c>--std 2002</c>, where the
/// warning mechanism of §2002:7.2.11.3 GR1 / §2002:7.2.12.3 GR1 is required. Each expected verdict is the printed rule's.
/// </summary>
public sealed class Flag85DirectiveTests
{
    // ── The rule each message cites (kb/Work PB7766) ────────────────────────────────────────────────────────────────────

    /// <summary>Each edition that has a directive prints the option's rule under its own clause: the lettered items of GR4 are the
    /// same in both, and GR2 of FLAG-NATIVE-ARITHMETIC too.</summary>
    [Theory]
    [InlineData(FlagDirective.Flag85, 2002, "ISO §2002:7.2.11.3 GR4 ")]
    [InlineData(FlagDirective.Flag85, 2014, "ISO §2014:7.3.12.3 GR4 ")]
    [InlineData(FlagDirective.FlagNativeArithmetic, 2002, "ISO §2002:7.2.12.3 GR2")]
    [InlineData(FlagDirective.FlagNativeArithmetic, 2014, "ISO §2014:7.3.13.3 GR2")]
    [InlineData(FlagDirective.Flag02, 2014, "ISO §2014:7.3.11.3 GR4 ")]
    [InlineData(FlagDirective.Flag02, 2023, "ISO §2023:7.3.14.4 GR4 ")]
    [InlineData(FlagDirective.Flag14, 2023, "ISO §2023:7.3.15.4 GR4 ")]
    public void EachOptionsWarning_CitesTheRuleOfTheEdition(FlagDirective directive, int year, string rule)
    {
        int options = 0;
        foreach (var info in FlagOptions.All.Where(o => o.Directive == directive))
        {
            string cited = FlagOptions.Warning(info.Option, "", EditionInfo.Of(year)).Citation;
            Assert.StartsWith(rule, cited, StringComparison.Ordinal);
            Assert.DoesNotContain(new[] { 2002, 2014, 2023 }, y => y != year && cited.Contains($"§{y}", StringComparison.Ordinal));
            // The letter is the option's own at every edition.
            if (rule.EndsWith(' ')) Assert.Equal(info.Citation.Split(" GR4 ")[1][0], cited.Split(" GR4 ")[1][0]);
            options++;
        }
        Assert.NotEqual(0, options);
    }

    /// <summary>SR1 of both directives, "may be specified only between clauses in divisions other than the procedure division and
    /// only between statements in the procedure division", is §2002:7.2.11.2 and §2002:7.2.12.2, and §2014:7.3.12.2 and
    /// §2014:7.3.13.2.</summary>
    [Theory]
    [InlineData("FLAG-85", 2002, "(ISO §2002:7.2.11.2 SR1)")]
    [InlineData("FLAG-85", 2014, "(ISO §2014:7.3.12.2 SR1)")]
    [InlineData("FLAG-NATIVE-ARITHMETIC", 2002, "(ISO §2002:7.2.12.2 SR1)")]
    [InlineData("FLAG-NATIVE-ARITHMETIC", 2014, "(ISO §2014:7.3.13.2 SR1)")]
    public void ADirectiveInsideAStatement_IsToldThePlacementRuleOfTheEdition(string word, int year, string cite)
    {
        string dir = ScratchDirectory.Create("cobol-flag85-place");
        try
        {
            string src = Path.Combine(dir, "f.cob");
            File.WriteAllText(src, "IDENTIFICATION DIVISION.\nPROGRAM-ID. FPLACE.\nPROCEDURE DIVISION.\n    DISPLAY\n>>"
                + word + " ON\n    \"A\"\n    STOP RUN.\n");
            var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(year), Path.Combine(dir, "f.dll"),
                CheckOnly: true, SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            var line = Assert.Single(r.Diagnostics.Warnings(), w => w.Message.Contains("between statements in the procedure division", StringComparison.Ordinal));
            Assert.Contains(cite, line.ToString(), StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    // ── The operand (§2002:7.2.11.1: { ALL | |option ...| } { ON | OFF }; §2002:7.2.12.1: { ON | OFF }) ─────────────────

    [Theory]
    [InlineData("", true, 0)]                       // bare: ALL ON (both un-underlined, §2002:5.1.5.2)
    [InlineData("ALL", true, 0)]
    [InlineData("OFF", false, 0)]                   // a lone OFF is ALL OFF
    [InlineData("NUMVAL", true, 1)]                 // an option list with ON omitted
    [InlineData("NUMVAL OFF", false, 1)]
    [InlineData("MOVE SET zero-length ON", true, 3)] // any order, Annex C case fold
    [InlineData("CORRESPONDING DE-EDITING DIVIDE FUNCTION-ARGUMENT MOVE NUMVAL SET STANDARD-1 STANDARD-2 ZERO-LENGTH", true, 10)]
    public void Flag85_Operand_Parses(string operand, bool on, int optionCount)
    {
        Assert.True(FlagDirectiveLine.TryParse(FlagDirective.Flag85, operand, out var options, out bool parsedOn, out string? error, out _), error);
        Assert.Equal(on, parsedOn);
        Assert.Equal(optionCount, options.Count);
    }

    [Theory]
    [InlineData("ALL ON JUNK")]
    [InlineData("NUMVAL NUMVAL")]
    [InlineData("ALL NUMVAL")]
    [InlineData("BOGUS")]
    [InlineData("ON NUMVAL")]
    [InlineData("ZERO-LENGTHS")]
    public void Flag85_Operand_IsRefused(string operand) =>
        Assert.False(FlagDirectiveLine.TryParse(FlagDirective.Flag85, operand, out _, out _, out string? error, out _) || error is null);

    [Theory]
    [InlineData("", true)]
    [InlineData("ON", true)]
    [InlineData("OFF", false)]
    public void FlagNativeArithmetic_Operand_Parses(string operand, bool on)
    {
        Assert.True(FlagDirectiveLine.TryParse(FlagDirective.FlagNativeArithmetic, operand, out var options, out bool parsedOn, out _, out _));
        Assert.Equal(on, parsedOn);
        Assert.Empty(options);
    }

    [Theory]
    [InlineData("ALL ON")]
    [InlineData("ALL")]
    [InlineData("NUMVAL")]
    [InlineData("FLAG-NATIVE-ARITHMETIC")]
    [InlineData("ON JUNK")]
    public void FlagNativeArithmetic_Operand_IsRefused(string operand) =>
        Assert.False(FlagDirectiveLine.TryParse(FlagDirective.FlagNativeArithmetic, operand, out _, out _, out string? error, out _) || error is null);

    private static List<FlagOption> OptionsOf(FlagDirective directive) =>
        [.. FlagOptions.All.Where(o => o.Directive == directive).Select(o => o.Option)];

    [Fact]
    public void TheFourDirectiveWords_ResolveToTheirDirective_AndRows()
    {
        foreach (var d in Enum.GetValues<FlagDirective>())
        {
            Assert.Equal(d, FlagDirectiveLine.OfWord(FlagDirectiveLine.DirectiveWord(d).ToLowerInvariant()));
            Assert.NotNull(WiseOwl.Cobol.Editions.ConstructRegistry.Find(FlagDirectiveLine.Row(d)));
            Assert.NotEmpty(OptionsOf(d));
        }
        Assert.Null(FlagDirectiveLine.OfWord("FLAG-86"));
    }

    // ── The fold (§2002:7.2.11.3 GR2, GR3, GR5; §2002:7.2.12.3 GR2, GR3, GR5) ──────────────────────────────────────────

    [Fact]
    public void Fold_OffByDefault_OnAfterTheDirective_AllOffResets()
    {
        var s = FlagState.Build([
            new FlagEvent(2, FlagDirective.Flag85, true, [FlagOption.Flag85Numval]),
            new FlagEvent(6, FlagDirective.Flag85, false, [])]);   // ALL OFF: "turns off all flagging options"
        Assert.False(s.IsOnAt(1, FlagOption.Flag85Numval));        // GR5: the default is off
        Assert.False(s.IsOnAt(2, FlagOption.Flag85Numval));        // the directive's own line is not text that follows it
        Assert.True(s.IsOnAt(3, FlagOption.Flag85Numval));
        Assert.False(s.IsOnAt(3, FlagOption.Flag85Move));          // only the named option
        Assert.False(s.IsOnAt(7, FlagOption.Flag85Numval));
    }

    [Fact]
    public void Fold_TheFourDirectivesDoNotShareOptions()
    {
        var s = FlagState.Build([new FlagEvent(1, FlagDirective.FlagNativeArithmetic, true, [])]);
        Assert.True(s.IsOnAt(2, FlagOption.FlagNativeArithmeticOperation));
        Assert.All(OptionsOf(FlagDirective.Flag85), o => Assert.False(s.IsOnAt(2, o)));
        Assert.All(OptionsOf(FlagDirective.Flag14), o => Assert.False(s.IsOnAt(2, o)));
    }

    // ── The warning mechanism, end to end at --std 2002 (§2002:7.2.11.3 GR1, GR4; §2002:7.2.12.3 GR1, GR2) ──────────────

    private const string Data =
        "       01 N PIC 9(5).\n" +
        "       01 S PIC S9(5).\n" +
        "       01 US PIC 9(5).\n" +
        "       01 ED PIC ZZ,ZZ9.\n" +
        "       01 LONGA PIC X(40).\n" +
        "       01 SHORTA PIC X(31).\n" +
        "       01 T1.\n" +
        "          05 R1 OCCURS 3.\n" +
        "             10 TA PIC 9.\n" +
        "             10 TB1 PIC 9.\n" +
        "       01 T2.\n" +
        "          05 R2 OCCURS 3.\n" +
        "             10 TA PIC 9.\n" +
        "             10 TB1 PIC 9.\n" +
        "       01 I PIC 9 VALUE 1.\n" +
        "       01 FLG PIC X.\n" +
        "          88 FLG-ON VALUE \"A\".\n" +
        "       01 VFLG.\n" +
        "          88 VF-OK VALUE \"A\".\n" +
        "          05 VF-CNT PIC 9.\n" +
        "          05 VF-ITEM PIC X OCCURS 0 TO 5 DEPENDING ON VF-CNT.\n" +
        "       01 ZN PIC 9.\n" +
        "       01 ZG.\n" +
        "          05 ZT PIC X OCCURS 0 TO 3 DEPENDING ON ZN.\n" +
        "       01 NG.\n" +
        "          05 NT PIC X OCCURS 1 TO 3 DEPENDING ON ZN.\n" +
        "       01 B1 USAGE BINARY-LONG.\n" +
        "       01 F1 USAGE FLOAT-LONG.\n" +
        "       01 K2 CONSTANT AS 2.\n" +
        "       01 ZC.\n" +
        "          88 ZC-OK VALUE \"A\".\n" +
        "          05 ZCT PIC X OCCURS 0 TO 3 DEPENDING ON ZN.\n" +
        "       01 GE.\n          05 CE PIC Z9.\n" +
        "       01 GN.\n          05 CE PIC 99.\n" +
        "       01 GL.\n          05 CL PIC X(40).\n" +
        "       01 GM.\n          05 CL PIC 9(5).\n" +
        "       01 GB.\n          05 CB USAGE BINARY-LONG.\n" +
        "       01 GD.\n          05 CB PIC 9(5).\n" +
        "       01 T3.\n          05 R3 OCCURS 2.\n             10 AE PIC XX/XX.\n";

    private static string Program(string directive, string body, bool standard = false, string mode = "STANDARD", bool intrinsics = false) =>
        "       IDENTIFICATION DIVISION.\n" +
        "       PROGRAM-ID. PB5600T.\n" +
        (standard ? "       OPTIONS.\n           ARITHMETIC IS " + mode + ".\n" : "") +
        (intrinsics ? "       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       REPOSITORY.\n           FUNCTION ALL INTRINSIC.\n" : "") +
        "       DATA DIVISION.\n" +
        "       WORKING-STORAGE SECTION.\n" + Data +
        "       PROCEDURE DIVISION.\n" +
        "       MAIN.\n" +
        (directive.Length == 0 ? "" : "       " + directive + "\n") +
        "           " + body + "\n" +
        "           STOP RUN.\n";

    private static IReadOnlyList<Diagnostic> Compile(string source, int dialect = 2002)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Flag85_");
        try
        {
            string src = Path.Combine(dir, "flag85.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(dialect), Path.Combine(dir, "flag85.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            return r.Diagnostics.Warnings();
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>§2002:7.2.2 SR3: in fixed form "a compiler directive shall be written in the program-text area and may be
    /// followed only by space characters and an optional inline comment" — the same line in the area is accepted, a directive
    /// from column 1 (the sequence number and indicator areas) and a directive with a word after its format are refused.</summary>
    [Theory]
    [InlineData("       >>FLAG-85 ALL ON  *> an inline comment", true)]
    [InlineData(">>FLAG-85 ALL ON", false)]
    [InlineData("       >>FLAG-85 ALL ON JUNK", false)]
    [InlineData("       >>FLAG-NATIVE-ARITHMETIC ON JUNK", false)]
    public void FixedForm_DirectiveLine_FollowsSr3(string line, bool accepted)
    {
        string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB5600F.\n       PROCEDURE DIVISION.\n"
            + line + "\n           STOP RUN.\n";
        string dir = ScratchDirectory.Create("WiseOwlCobol_Flag85_");
        try
        {
            string src = Path.Combine(dir, "flag85.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2002), Path.Combine(dir, "flag85.dll"), CheckOnly: true, SourceFormat: InitialReferenceFormat.Fixed), new RoslynBackend());
            Assert.Equal(accepted, r.Success);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static int Flags(string code, IReadOnlyList<Diagnostic> warnings) =>
        warnings.Count(w => w.Code == code);

    /// <summary>One GR4 sub-rule: the option's flagged statement draws exactly one COBOL7390 with the option's word and its
    /// GR4 citation under <c>&gt;&gt;FLAG-85 option</c>, none under OFF, none without the directive, and the control
    /// statement (what the sub-rule does NOT cover) none under ALL.</summary>
    [Theory]
    [InlineData("CORRESPONDING", "ADD CORRESPONDING R1 (I) TO R2 (2).", "ADD CORRESPONDING R1 (1) TO R2 (2).")]
    [InlineData("CORRESPONDING", "SUBTRACT CORR R1 (I) FROM R2 (2).", "SUBTRACT CORR R1 (1) FROM R2 (2).")]
    [InlineData("CORRESPONDING", "MOVE CORRESPONDING R1 (I) TO R2 (2).", "MOVE CORRESPONDING R1 (3) TO R2 (2).")]
    [InlineData("CORRESPONDING", "MOVE CORRESPONDING R1 (I) TO R2 (2).", "MOVE CORRESPONDING R1 (K2) TO R2 (2).")]   // §2002:13.9.2 SR2: a constant-name is a constant
    [InlineData("CORRESPONDING", "ADD CORRESPONDING R1 (K2) TO R2 (I).", "ADD CORRESPONDING R1 (K2) TO R2 (K2).")]
    [InlineData("DE-EDITING", "MOVE ED TO N.", "MOVE N TO ED.")]
    [InlineData("DIVIDE", "DIVIDE S BY 3 GIVING US REMAINDER N.", "DIVIDE US BY 3 GIVING S REMAINDER N.")]
    [InlineData("DIVIDE", "DIVIDE 3 INTO S GIVING US REMAINDER N.", "DIVIDE US BY 3 GIVING US REMAINDER N.")]
    [InlineData("FUNCTION-ARGUMENT", "COMPUTE N = FUNCTION MAX(1 FUNCTION RANDOM (2)).", "COMPUTE N = FUNCTION RANDOM (2).")]
    [InlineData("FUNCTION-ARGUMENT", "COMPUTE N = FUNCTION MAX(1 FUNCTION RANDOM (2)).", "COMPUTE N = FUNCTION ABS(FUNCTION RANDOM (2)).")]
    [InlineData("MOVE", "MOVE LONGA TO N.", "MOVE SHORTA TO N.")]
    [InlineData("MOVE", "MOVE \"12345678901234567890123456789012\" TO N.", "MOVE \"1234567890123456789012345678901\" TO N.")]
    [InlineData("NUMVAL", "COMPUTE N = FUNCTION NUMVAL(SHORTA).", "COMPUTE N = FUNCTION MAX(1 2).")]
    [InlineData("NUMVAL", "COMPUTE N = FUNCTION NUMVAL-C(SHORTA).", "COMPUTE N = FUNCTION ABS(-3).")]
    [InlineData("SET", "SET VF-OK TO TRUE.", "SET FLG-ON TO TRUE.")]
    [InlineData("ZERO-LENGTH", "DISPLAY ZG.", "DISPLAY NG.")]
    [InlineData("ZERO-LENGTH", "DISPLAY ZG ZG.", "DISPLAY N.")]
    public void Flag85_EachOption_FlagsItsConstruct_AndOnlyThat(string option, string flagged, string control)
    {
        var on = Compile(Program($">>FLAG-85 {option} ON", flagged));
        Assert.Equal(1, Flags("COBOL7390", on));   // once per statement
        Assert.Contains(on, w => w.Message.Contains($">>FLAG-85 {option}", StringComparison.Ordinal));
        Assert.Contains(on, w => w.Message.Contains("ISO §2002:7.2.11.3 GR4", StringComparison.Ordinal) || w.Message.Contains("(1985↔2002)", StringComparison.Ordinal));

        Assert.Equal(0, Flags("COBOL7390", Compile(Program($">>FLAG-85 {option} OFF", flagged))));   // GR3
        Assert.Equal(0, Flags("COBOL7390", Compile(Program("", flagged))));                           // GR5: off by default
        Assert.Equal(0, Flags("COBOL7390", Compile(Program(">>FLAG-85 ALL ON", control))));          // not what GR4 covers
        Assert.Equal(1, Flags("COBOL7390", Compile(Program(">>FLAG-85 ALL ON", flagged))));          // GR4 a: ALL applies every option

        // §2002:8.4.2.2.2 SR2: the word FUNCTION "may be omitted", and the reference is the same function-identifier.
        Assert.Equal(1, Flags("COBOL7390", Compile(Program($">>FLAG-85 {option} ON", WithoutFunction(flagged), intrinsics: true))));
        Assert.Equal(0, Flags("COBOL7390", Compile(Program(">>FLAG-85 ALL ON", WithoutFunction(control), intrinsics: true))));
    }

    private static string WithoutFunction(string statement) => statement.Replace("FUNCTION ", "", StringComparison.Ordinal);

    /// <summary>What each option's rule names, whatever shape the reference has (kb/Work PB7820): a function-identifier references a data
    /// item (§2002:8.4.2.2.3 GR1) with its own length and category, a reference-modified operand is the item the modification
    /// creates (§2002:8.4.2.3.3 GR5 and GR6), and a statement with the CORRESPONDING phrase is one statement for each pair
    /// (§2002:14.8.24.3 GR6).</summary>
    [Theory]
    // f: "the number of characters in the sending operand is greater than 31"
    [InlineData(2002, "MOVE", "MOVE UPPER-CASE (LONGA) TO N.", 1)]
    [InlineData(2002, "MOVE", "MOVE FUNCTION UPPER-CASE (SHORTA) TO N.", 0)]
    [InlineData(2002, "MOVE", "MOVE FUNCTION MAX (SHORTA LONGA) TO N.", 1)]
    [InlineData(2002, "MOVE", "MOVE CURRENT-DATE TO N.", 0)]
    [InlineData(2002, "MOVE", "MOVE FUNCTION UPPER-CASE (LONGA) (1:31) TO N.", 0)]
    [InlineData(2002, "MOVE", "MOVE LONGA (1:5) TO N.", 0)]
    [InlineData(2002, "MOVE", "MOVE LONGA (1:32) TO N.", 1)]
    [InlineData(2002, "MOVE", "MOVE LONGA (9:) TO N.", 1)]                    // 32 positions left
    [InlineData(2002, "MOVE", "MOVE LONGA (10:) TO N.", 0)]                   // 31
    [InlineData(2002, "MOVE", "MOVE LONGA (I:) TO N.", 1)]                    // up to 40
    [InlineData(2002, "MOVE", "MOVE LONGA (10:I) TO N.", 0)]                  // at most 31
    [InlineData(2002, "MOVE", "MOVE LONGA TO N (1:2).", 0)]                   // the receiver is alphanumeric (GR6 c)
    [InlineData(2002, "MOVE", "MOVE CORRESPONDING GL TO GM.", 1)]
    [InlineData(2002, "MOVE", "MOVE CORRESPONDING GE TO GN.", 0)]
    [InlineData(2014, "MOVE", "MOVE FUNCTION TRIM (LONGA) TO N.", 1)]
    [InlineData(2014, "MOVE", "MOVE TRIM (SHORTA) TO N.", 0)]
    // c: "A de-editing MOVE statement"
    [InlineData(2002, "DE-EDITING", "MOVE CORRESPONDING GE TO GN.", 1)]
    [InlineData(2002, "DE-EDITING", "MOVE CORRESPONDING GL TO GM.", 0)]
    [InlineData(2002, "DE-EDITING", "MOVE ED (4:3) TO N.", 0)]                // an alphanumeric sender (GR6 c)
    // d: "either the divisor or dividend is described with a sign"; "A numeric function has an operational sign" (§2002:15.1 GR4)
    [InlineData(2002, "DIVIDE", "DIVIDE FUNCTION ABS (US) BY 3 GIVING US REMAINDER N.", 1)]
    [InlineData(2002, "DIVIDE", "DIVIDE ABS (US) INTO US GIVING US REMAINDER N.", 1)]
    // e: an argument of the function, not of a table that is one
    [InlineData(2002, "FUNCTION-ARGUMENT", "COMPUTE N = MAX (RANDOM (2) 1).", 1)]
    [InlineData(2002, "FUNCTION-ARGUMENT", "COMPUTE N = MAX (RANDOM 1).", 0)]
    [InlineData(2002, "FUNCTION-ARGUMENT", "COMPUTE N = MAX (INTEGER (RANDOM (2)) 1).", 0)]
    // k: "any statement that references a data item that could be a zero-length item" (§2014:7.3.12.3 GR4k; §2014:8.5.4 GR6; TRIM, §2014:15.89.3 RV4)
    [InlineData(2014, "ZERO-LENGTH", "DISPLAY FUNCTION TRIM (SHORTA).", 1)]
    [InlineData(2014, "ZERO-LENGTH", "DISPLAY TRIM (SHORTA) TRIM (LONGA).", 1)]
    [InlineData(2014, "ZERO-LENGTH", "MOVE REVERSE (TRIM (SHORTA)) TO LONGA.", 1)]
    [InlineData(2014, "ZERO-LENGTH", "DISPLAY FUNCTION UPPER-CASE (SHORTA).", 0)]
    [InlineData(2002, "ZERO-LENGTH", "DISPLAY CURRENT-DATE.", 0)]
    [InlineData(2002, "ZERO-LENGTH", "IF ZC-OK DISPLAY \"X\" END-IF.", 1)]   // the condition-name's variable
    [InlineData(2002, "ZERO-LENGTH", "IF FLG-ON DISPLAY \"X\" END-IF.", 0)]
    public void Flag85_ReadsTheOperandWhateverItsShape(int edition, string option, string statement, int expected) =>
        Assert.Equal(expected, Flags("COBOL7390", Compile(Program($">>FLAG-85 {option} ON", statement, intrinsics: true), edition)));

    /// <summary>§2014:7.3.11.3 GR4 d of a MOVE CORRESPONDING: each pair is a MOVE (§2014:14.9.24.3 GR11), here of an alphanumeric-edited
    /// item to another occurrence described by the same entry.</summary>
    [Theory]
    [InlineData("MOVE CORRESPONDING R3 (1) TO R3 (2).", 1)]
    [InlineData("MOVE AE (1) TO AE (2).", 1)]
    [InlineData("MOVE AE (1) (1:2) TO AE (2).", 0)]
    [InlineData("MOVE CORRESPONDING R1 (1) TO R1 (2).", 0)]
    public void Flag02_MoveToSameName_ReadsEachCorrespondingPair(string statement, int expected) =>
        Assert.Equal(expected, Flags("COBOL1620", Compile(Program(">>FLAG-02 MOVE-TO-SAME-NAME ON", statement), 2014)));

    /// <summary>A user-defined function the REPOSITORY gives an intrinsic function's name is not that intrinsic (§2002:12.2.7.3 GR12).</summary>
    [Fact]
    public void Flag85_Numval_IsTheIntrinsicFunction()
    {
        const string function =
            "       IDENTIFICATION DIVISION.\n       FUNCTION-ID. NUMVAL.\n       DATA DIVISION.\n       LINKAGE SECTION.\n" +
            "       01 A PIC X(3).\n       01 R PIC 99.\n       PROCEDURE DIVISION USING A RETURNING R.\n       MAIN.\n" +
            "           MOVE 1 TO R\n           GOBACK.\n       END FUNCTION NUMVAL.\n";
        static string Caller(string repository) =>
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB7820T.\n       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n" +
            "       REPOSITORY.\n           " + repository + ".\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 N PIC 99.\n" +
            "       PROCEDURE DIVISION.\n       MAIN.\n       >>FLAG-85 NUMVAL ON\n           COMPUTE N = FUNCTION NUMVAL (\"123\")\n" +
            "           STOP RUN.\n";
        Assert.Equal(0, Flags("COBOL7390", Compile(function + Caller("FUNCTION NUMVAL"))));
        Assert.Equal(1, Flags("COBOL7390", Compile(Caller("FUNCTION NUMVAL INTRINSIC"))));
    }

    [Fact]
    public void Flag85_AnotherOptionDoesNotFlag()
    {
        Assert.Equal(0, Flags("COBOL7390", Compile(Program(">>FLAG-85 MOVE ON", "COMPUTE N = FUNCTION NUMVAL(SHORTA)."))));
    }

    [Fact]
    public void Flag85_AllOff_TurnsEveryOptionOff_GR2()
    {
        string source = Program(">>FLAG-85 ALL ON\n       >>FLAG-85 ALL OFF", "COMPUTE N = FUNCTION NUMVAL(SHORTA).");
        Assert.Equal(0, Flags("COBOL7390", Compile(source)));
    }

    [Fact]
    public void Flag85_OneOptionOff_LeavesTheOthersOn_GR2()
    {
        string directives = ">>FLAG-85 ALL ON\n       >>FLAG-85 NUMVAL OFF";
        Assert.Equal(0, Flags("COBOL7390", Compile(Program(directives, "COMPUTE N = FUNCTION NUMVAL(SHORTA)."))));
        Assert.Equal(1, Flags("COBOL7390", Compile(Program(directives, "DIVIDE S BY 3 GIVING US REMAINDER N."))));
    }

    /// <summary>§2002:7.2.11.2 SR1 and §2002:7.2.12.2 SR1: the directive "may be specified only between clauses in divisions
    /// other than the procedure division and only between statements in the procedure division". Inside a statement it draws
    /// one COBOL2344 warning; between two clauses of an entry and between two statements it draws none.</summary>
    [Theory]
    [InlineData(">>FLAG-85 ALL OFF", "§2002:7.2.11.2 SR1")]
    [InlineData(">>FLAG-NATIVE-ARITHMETIC OFF", "§2002:7.2.12.2 SR1")]
    public void FlagDirectives_InsideAStatementWarn_BetweenClausesAndStatementsDoNot(string directive, string rule)
    {
        string Source(bool inside) =>
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB5600P.\n       DATA DIVISION.\n" +
            "       WORKING-STORAGE SECTION.\n       01 A PIC 99\n       " + directive + "\n           VALUE 1.\n" +
            "       PROCEDURE DIVISION.\n       MAIN.\n           DISPLAY \"OK\"\n       " + directive + "\n" +
            "           DISPLAY\n" + (inside ? "       " + directive + "\n" : "") +
            "             \"OK\"\n           STOP RUN.\n";
        var warned = Compile(Source(inside: true)).Where(w => w.Code == "COBOL2344").ToList();
        var only = Assert.Single(warned);
        Assert.Contains(rule, only.ToString(), StringComparison.Ordinal);
        Assert.Contains("DISPLAY statement", only.Message, StringComparison.Ordinal);
        Assert.DoesNotContain(Compile(Source(inside: false)), w => w.Code == "COBOL2344");
    }

    [Fact]
    public void Flag85_Standard1AndStandard2_FlagTheirAlphabetClause()   // GR4 i, j
    {
        static string Source(string directive, string clause) =>
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB5600A.\n       ENVIRONMENT DIVISION.\n" +
            "       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n" +
            (directive.Length == 0 ? "" : "       " + directive + "\n") +
            "           " + clause + ".\n" +
            "       PROCEDURE DIVISION.\n       MAIN.\n           STOP RUN.\n";
        var one = Compile(Source(">>FLAG-85 STANDARD-1 ON", "ALPHABET A1 IS STANDARD-1"));
        Assert.Equal(1, Flags("COBOL7390", one));
        Assert.Contains(one, w => w.Message.Contains(">>FLAG-85 STANDARD-1", StringComparison.Ordinal));
        var two = Compile(Source(">>FLAG-85 STANDARD-2 ON", "ALPHABET A2 IS STANDARD-2"));
        Assert.Equal(1, Flags("COBOL7390", two));
        Assert.Contains(two, w => w.Message.Contains(">>FLAG-85 STANDARD-2", StringComparison.Ordinal));
        Assert.Equal(0, Flags("COBOL7390", Compile(Source(">>FLAG-85 STANDARD-2 ON", "ALPHABET A1 IS STANDARD-1"))));
        Assert.Equal(0, Flags("COBOL7390", Compile(Source(">>FLAG-85 ALL ON", "ALPHABET A1 IS NATIVE"))));
        Assert.Equal(0, Flags("COBOL7390", Compile(Source(">>FLAG-85 ALL OFF", "ALPHABET A1 IS STANDARD-1"))));
    }

    [Fact]
    public void Flag85_ZeroLength_FlagsAReadThatCouldReturnAZeroLengthItem()   // GR4 k
    {
        static string Source(string varying) =>
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB5600R.\n       ENVIRONMENT DIVISION.\n" +
            "       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n           SELECT F ASSIGN TO \"zl.dat\".\n" +
            "       DATA DIVISION.\n       FILE SECTION.\n" +
            $"       FD F RECORD VARYING FROM {varying} TO 10 DEPENDING ON RL.\n" +
            "       01 FR PIC X(10).\n       WORKING-STORAGE SECTION.\n       01 RL PIC 99.\n" +
            "       PROCEDURE DIVISION.\n       MAIN.\n           OPEN INPUT F.\n" +
            "       >>FLAG-85 ZERO-LENGTH ON\n" +
            "           READ F.\n           STOP RUN.\n";
        Assert.Equal(1, Flags("COBOL7390", Compile(Source("0"))));
        Assert.Equal(0, Flags("COBOL7390", Compile(Source("1"))));
    }

    /// <summary>§2002:7.2.12.3 GR2: ON, standard arithmetic in effect, an operation with an operand of a usage that
    /// takes native arithmetic (§2002:8.8.1.3) is flagged (COBOL7391); GR3: OFF flags nothing; GR4: under native
    /// arithmetic nothing is flagged; an operation with no such operand is not flagged.</summary>
    [Theory]
    [InlineData("ADD B1 TO N.")]
    [InlineData("SUBTRACT B1 FROM N.")]
    [InlineData("MULTIPLY B1 BY N.")]
    [InlineData("DIVIDE B1 INTO N.")]
    [InlineData("COMPUTE N = B1 + 1.")]
    [InlineData("COMPUTE N = F1 * 2.")]
    [InlineData("IF N > B1 + 2 DISPLAY \"X\" END-IF.")]
    [InlineData("IF B1 = 1 DISPLAY \"X\" END-IF.")]                          // a compared sole operand: §2002:8.8.1.3.1, the NOTE of its first rule
    [InlineData("IF 1 = F1 DISPLAY \"X\" END-IF.")]
    [InlineData("EVALUATE B1 WHEN 1 DISPLAY \"X\" END-EVALUATE.")]
    [InlineData("IF FUNCTION ABS(F1) > 0 DISPLAY \"X\" END-IF.")]            // a numeric function with a native argument
    [InlineData("DISPLAY FUNCTION ABS(B1).")]
    [InlineData("MOVE FUNCTION MAX(B1 N) TO N.")]
    [InlineData("MOVE FUNCTION INTEGER(F1 + 1) TO N.")]
    [InlineData("MOVE FUNCTION CHAR(B1) TO FLG.")]                         // an integer ARGUMENT is an arithmetic expression whatever the result
    [InlineData("MOVE FUNCTION SUM(B1 N) TO N.")]                          // the reserved-word forms: arguments through the subscript list
    [InlineData("MOVE FUNCTION RANDOM(B1) TO N.")]
    [InlineData("IF N = 1 OR B1 DISPLAY \"X\" END-IF.")]                 // the bare object of an abbreviated combined relation is compared (§2002:8.8.4.2.4 SR2, §2002:8.8.4.2.4.3 GR1)
    [InlineData("IF B1 IS POSITIVE DISPLAY \"X\" END-IF.")]                 // a sign condition compares the operand with zero (§2002:8.8.4.1.6)
    [InlineData("DISPLAY FUNCTION LENGTH(TB1 OF R1 OF T1 (B1 + 1)).")]      // an expression in the subscript of an argument no operation asks
    [InlineData("DISPLAY TB1 OF R1 OF T1 (FUNCTION ABS(B1)).")]              // a function in a subscript
    [InlineData("ADD CORRESPONDING GB TO GD.")]                              // each pair is an ADD (§2002:14.6.5)
    [InlineData("SUBTRACT CORRESPONDING GD FROM GB.")]
    public void FlagNativeArithmetic_FlagsAnOperationUsingNativeArithmetic_UnderStandardArithmetic(string operation)
    {
        Assert.Equal(1, Flags("COBOL7391", Compile(Program(">>FLAG-NATIVE-ARITHMETIC ON", operation, standard: true))));
        Assert.Equal(1, Flags("COBOL7391", Compile(Program(">>FLAG-NATIVE-ARITHMETIC", operation, standard: true))));   // ON is the default
        Assert.Equal(0, Flags("COBOL7391", Compile(Program(">>FLAG-NATIVE-ARITHMETIC OFF", operation, standard: true))));   // GR3
        Assert.Equal(0, Flags("COBOL7391", Compile(Program("", operation, standard: true))));                                // GR5
        Assert.Equal(0, Flags("COBOL7391", Compile(Program(">>FLAG-NATIVE-ARITHMETIC ON", operation, standard: false))));   // GR4: native is in effect
        // §2002:8.4.2.2.2 SR2: the word FUNCTION omitted, the same operation.
        Assert.Equal(1, Flags("COBOL7391", Compile(Program(">>FLAG-NATIVE-ARITHMETIC ON", WithoutFunction(operation), standard: true, intrinsics: true))));
    }

    [Theory]
    [InlineData("ADD 1 TO N.")]
    [InlineData("COMPUTE N = N + 1.")]
    [InlineData("ADD US TO N.")]
    [InlineData("MOVE B1 TO N.")]          // a MOVE is no arithmetic operation
    [InlineData("IF N = 1 DISPLAY \"X\" END-IF.")]
    [InlineData("DISPLAY FUNCTION LENGTH(B1).")]            // a function argument that is no arithmetic expression (§2023:15.3 kind s)
    [InlineData("DISPLAY FUNCTION ABS(N).")]
    [InlineData("DISPLAY FUNCTION HIGHEST-ALGEBRAIC(B1).")]   // reads only the PICTURE: no operation on the value (§2002:15.33.3 RV1)
    [InlineData("DISPLAY FUNCTION LOWEST-ALGEBRAIC(F1).")]
    [InlineData("IF B1 IS NUMERIC DISPLAY \"X\" END-IF.")]                  // a class condition compares nothing
    [InlineData("DISPLAY TB1 OF R1 OF T1 (B1).")]            // a sole subscript operand selects an occurrence: no arithmetic
    [InlineData("ADD 1 TO TB1 OF R1 OF T1 (B1).")]
    [InlineData("PERFORM VARYING N FROM B1 BY 1 UNTIL N > 2 CONTINUE END-PERFORM.")]   // FROM assigns: not a comparison of B1
    [InlineData("ADD CORRESPONDING GN TO GD.")]
    public void FlagNativeArithmetic_DoesNotFlagAnOperationWithNoNativeOperand(string operation)
    {
        Assert.Equal(0, Flags("COBOL7391", Compile(Program(">>FLAG-NATIVE-ARITHMETIC ON", operation, standard: true))));
        Assert.Equal(0, Flags("COBOL7391", Compile(Program(">>FLAG-NATIVE-ARITHMETIC ON", WithoutFunction(operation), standard: true, intrinsics: true))));
    }

    /// <summary>§2002:7.2.12.3 GR2 over an operand that is a returned value: a function-identifier references a temporary data item
    /// with the description of the RETURNING item (§2002:8.4.2.2.3 GR1), so one of a native usage is a native operand, and a native
    /// ARGUMENT of a function that returns a decimal item is an operand of no arithmetic here.</summary>
    [Theory]
    [InlineData("COMPUTE N = FUNCTION FNAT + 1.", 1)]
    [InlineData("COMPUTE N = FNAT + 1.", 1)]
    [InlineData("IF FUNCTION FNAT = 1 DISPLAY \"X\" END-IF.", 1)]
    [InlineData("COMPUTE N = ABS (B1) + 1.", 1)]                          // an intrinsic written without the word FUNCTION
    [InlineData("COMPUTE N = FUNCTION FDEC (B1) + 1.", 0)]
    [InlineData("COMPUTE N = FDEC (B1) + 1.", 0)]
    [InlineData("MOVE FUNCTION FNAT TO N.", 0)]
    public void FlagNativeArithmetic_ReadsTheDescriptionOfAReturnedValue(string operation, int expected)
    {
        static string Function(string name, string usingPhrase, string returning) =>
            $"       IDENTIFICATION DIVISION.\n       FUNCTION-ID. {name}.\n       DATA DIVISION.\n       LINKAGE SECTION.\n" +
            "       01 A USAGE BINARY-LONG.\n" + $"       01 R {returning}.\n" +
            $"       PROCEDURE DIVISION {usingPhrase}RETURNING R.\n       MAIN.\n           MOVE 1 TO R\n           GOBACK.\n" +
            $"       END FUNCTION {name}.\n";
        string source = Function("FNAT", "", "USAGE BINARY-LONG") + Function("FDEC", "USING A ", "PIC 99") +
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB7741T.\n       OPTIONS.\n           ARITHMETIC IS STANDARD.\n" +
            "       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       REPOSITORY.\n" +
            "           FUNCTION FNAT\n           FUNCTION FDEC\n           FUNCTION ABS INTRINSIC.\n" +
            "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 B1 USAGE BINARY-LONG VALUE 1.\n       01 N PIC 99 VALUE 0.\n" +
            "       PROCEDURE DIVISION.\n       MAIN.\n       >>FLAG-NATIVE-ARITHMETIC ON\n           " + operation + "\n           STOP RUN.\n";
        Assert.Equal(expected, Flags("COBOL7391", Compile(source)));
    }

    [Fact]
    public void FlagNativeArithmetic_IsASeparateDirective_FromFlag85_And_NamesOnlyItsDirective()
    {
        Assert.Equal(0, Flags("COBOL7391", Compile(Program(">>FLAG-85 ALL ON", "ADD B1 TO N.", standard: true))));
        Assert.Equal(0, Flags("COBOL7390", Compile(Program(">>FLAG-NATIVE-ARITHMETIC ON", "ADD B1 TO N.", standard: true))));
        // The message names the directive only: the format admits no operand word.
        Assert.DoesNotContain("FLAG-NATIVE-ARITHMETIC FLAG-NATIVE-ARITHMETIC", string.Join("\n",
            Compile(Program(">>FLAG-NATIVE-ARITHMETIC ON", "ADD B1 TO N.", standard: true))));
    }

    /// <summary>§2014:7.3.13.3 GR2 enables flagging only "If ARITHMETIC IS STANDARD has been specified or implied": under
    /// STANDARD-DECIMAL (STANDARD-BINARY is declined at bind, COBOL0806) no operation uses native arithmetic (§2014:8.8.1.2), so nothing is flagged at
    /// --std 2014.</summary>
    [Theory]
    [InlineData("STANDARD-DECIMAL", 0)]
    [InlineData("STANDARD", 1)]
    public void FlagNativeArithmetic_At2014_FlagsOnlyUnderArithmeticIsStandard(string mode, int expected) =>
        Assert.Equal(expected, Flags("COBOL7391", Compile(
            Program(">>FLAG-NATIVE-ARITHMETIC ON", "COMPUTE N = B1 + 1.", standard: true, mode: mode), 2014)));
}
