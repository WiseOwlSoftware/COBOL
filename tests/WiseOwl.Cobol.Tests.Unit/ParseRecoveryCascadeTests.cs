// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONE FAULT, ONE DIAGNOSTIC, AND EVERY LATER FAULT STILL REPORTED (<c>CobolErrorStrategy</c>).
/// Three ways the recovery after a syntax error can cost the user a true diagnostic or add a false one:
/// <list type="bullet">
/// <item>a user-defined word in the faulted sentence's tail, not followed by a period, stops the resynchronization as
/// a possible paragraph header (ISO §2023:14.4.3: "A paragraph consists of a paragraph-name followed by a separator period"),
/// and the procedure division's own recovery then swallows every later sentence, its faults with it;</item>
/// <item>a fault caught by the rule of a statement an explicit scope terminator closes ends that rule, and its END-x
/// meets no open statement, a false COBOL0306 for a statement the source holds (§2023:14.5.3.2);</item>
/// <item>a WHEN OTHER phrase written in its place draws COBOL2073 "at most once, and only after every WHEN phrase" where
/// the fault was before it: a statement missing its operand, or a WHEN group with no statement (§2023:14.9.13.2).</item>
/// </list>
/// Each row asserts the WHOLE list of diagnostics, in order: its code and the word it names.
/// </summary>
public sealed class ParseRecoveryCascadeTests
{
    private static void AssertDiagnostics(string statements, params string[] codeAtWord)
    {
        var errors = RecoverySources.Errors(RecoverySources.Program(statements));
        Assert.True(errors.Count == codeAtWord.Length,
            $"expected {codeAtWord.Length} diagnostic(s) ({string.Join(", ", codeAtWord)}), got:\n{string.Join("\n", errors)}");
        for (int i = 0; i < codeAtWord.Length; i++)
        {
            var (code, word) = (codeAtWord[i].Split('@')[0], codeAtWord[i].Split('@')[1]);
            Assert.True(errors[i].Code == code && errors[i].Message.Contains($"'{word}'", StringComparison.Ordinal),
                $"diagnostic {i + 1} should be {code} at '{word}', got:\n{string.Join("\n", errors)}");
        }
    }

    /// <summary>The faulted sentence's tail holds a user-defined word that no period follows; the sentences after
    /// it are parsed afresh, so the MOVE that omits its TO (ISO §2023:14.9.25.2) is the second diagnostic.</summary>
    [Theory]
    [InlineData("IF W-N = 1 THEN ADD TO W-N END-IF. MOVE 1 W-N.")]                       // G4/V2
    [InlineData("IF W-N = 1 THEN ADD TO W-N END-IF. DISPLAY \"X\" \"Y\". MOVE 1 W-N.")]  // G4/V18: a clean sentence between
    [InlineData("IF W-N = 1 THEN ADD TO W-N END-IF. DISPLAY W-K. MOVE 1 W-N.")]          // G4/V19, G4-refute/R3
    [InlineData("ADD TO W-N W-K. MOVE 1 W-N.")]                                            // G4-refute/R14: `W-K.` is no header
    [InlineData("IF W-N = 1 THEN ADD TO \"X\" END-IF. MOVE 1 W-N.")]                     // G4-refute/R15: no word in the tail
    public void AWordInTheFaultsTail_IsNoParagraphHeader_AndTheNextFaultIsReported(string statements)
        => AssertDiagnostics(statements, "COBOL5506@TO", "COBOL5506@W-N");

    /// <summary>Both faults of one sentence and the next sentence's are reported, and no END-x is orphaned.</summary>
    [Theory]
    // G4-refute/R10: the ADD's own fault, then the ELSE branch's MOVE, then the next sentence's; the END-IF is the IF's.
    [InlineData("IF W-N = 1 THEN ADD TO \"X\" ELSE MOVE 1 W-N END-IF. MOVE 2 W-N.", "COBOL5506@TO", "COBOL5506@W-N", "COBOL5506@W-N")]
    // G4-refute/R11: two faults of one sentence (cobc reports both).
    [InlineData("ADD TO \"X\" MOVE 1 W-N. MOVE 2 W-N.", "COBOL5506@TO", "COBOL5506@W-N", "COBOL5506@W-N")]
    // A fault in an IF's condition ends the IF's rule; its END-IF is still the IF's own.
    [InlineData("IF W-N NOT <> 1 DISPLAY \"C\" END-IF. MOVE 1 W-N.", "COBOL0001@<>", "COBOL5506@W-N")]
    // A terminator an open statement owns is never taken for the left one's: the second IF's empty block is its own fault.
    [InlineData("IF W-N NOT <> 1 DISPLAY \"C\" END-IF IF W-K = 1 END-IF. MOVE 1 W-N.", "COBOL0001@<>", "COBOL2072@END-IF", "COBOL5506@W-N")]
    // Two IFs left by two faults: both END-IFs are theirs, and the third IF's empty block is still its own fault.
    [InlineData("IF W-N NOT <> 1 IF W-K NOT <> 2 DISPLAY \"C\" END-IF END-IF IF W-K = 1 END-IF. MOVE 1 W-N.",
                "COBOL0001@<>", "COBOL0001@<>", "COBOL2072@END-IF", "COBOL5506@W-N")]
    public void ATerminatorOfAStatementTheRecoveryLeft_IsThatStatementsOwn(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A branch with no statement is one COBOL2072 naming that branch's statement, and the construct's
    /// terminator is its own.</summary>
    [Theory]
    [InlineData("IF W-N = 1 ELSE DISPLAY W-A END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]          // e1.cob
    [InlineData("IF W-N = 1 THEN ELSE DISPLAY W-A END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-K = 1 ELSE DISPLAY W-A END-IF END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("PERFORM WHEN EC-ALL DISPLAY \"B\" END-PERFORM. MOVE 1 W-N.", "COBOL2072@WHEN", "COBOL5506@W-N")]
    // e2.cob: WHEN 1 has no statement; the WHEN OTHER after it is in its place.
    [InlineData("EVALUATE W-N WHEN 1 WHEN OTHER DISPLAY W-A END-EVALUATE. MOVE 1 W-N.", "COBOL2072@OTHER", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY W-A WHEN 2 EVALUATE W-K WHEN 1 WHEN OTHER DISPLAY W-A END-EVALUATE "
                + "WHEN OTHER DISPLAY W-B END-EVALUATE. MOVE 1 W-N.", "COBOL2072@OTHER", "COBOL5506@W-N")]
    public void ABranchWithNoStatement_IsOneCOBOL2072_AndItsConstructCloses(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A fault reported AT a statement's own terminator (the empty block it ends) leaves no
    /// record of that statement, so a terminator met later in the sentence is a stray one (ISO §2023:14.5.3.2 GR1): COBOL0306.</summary>
    [Theory]
    [InlineData("IF W-N = 1 END-IF DISPLAY \"X\" END-IF. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 END-IF IF W-K = 2 DISPLAY \"X\" END-IF END-IF. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    public void ATerminatorAfterTheFaultAtTheStatementsOwn_IsStray(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>An empty IF inside another statement faults at its own END-IF, which the IF takes
    /// (ISO §2023:14.5.3.2 GR1); the ENCLOSING statement's own terminator is its own, not a stray one. The enclosing IF is left
    /// too (the prediction ended its block before the malformed one), so a terminator beyond it is the stray.</summary>
    [Theory]
    [InlineData("IF W-N = 1 IF W-K = 2 END-IF END-IF.", "COBOL2072@END-IF")]
    [InlineData("IF W-N = 1 DISPLAY \"A\" IF W-K = 2 END-IF DISPLAY \"B\" END-IF. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-K = 2 END-IF DISPLAY \"Y\" END-IF DISPLAY \"X\" END-IF. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-K = 2 IF W-N = 3 END-IF END-IF END-IF END-IF. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"A\" ELSE IF W-K = 2 END-IF DISPLAY \"B\" END-IF DISPLAY \"C\". MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL5506@W-N")]
    public void AnEmptyIfInsideAnotherStatement_TakesItsOwnTerminator(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A statement the recovery left is terminated with the statement ENCLOSING it, by that
    /// statement's terminator (ISO §2023:14.5.3.2 GR2), so a terminator of its kind met after that is a stray one: COBOL0306.</summary>
    [Theory]
    [InlineData("PERFORM UNTIL W-N = 2 IF W-N = 1 END-PERFORM DISPLAY \"X\" END-IF. MOVE 1 W-N.", "COBOL2072@END-PERFORM", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 IF W-N = 1 END-EVALUATE DISPLAY \"X\" END-IF. MOVE 1 W-N.", "COBOL2072@END-EVALUATE", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("PERFORM UNTIL W-N = 2 IF W-N = 1 ELSE DISPLAY \"A\" END-PERFORM DISPLAY \"X\" END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL0306@END-IF", "COBOL5506@W-N")]
    // The enclosing statement's end does not end an IF that encloses IT.
    [InlineData("IF W-N = 1 PERFORM UNTIL W-N = 2 IF W-K = 3 END-PERFORM DISPLAY \"X\" END-IF. MOVE 1 W-N.", "COBOL2072@END-PERFORM", "COBOL5506@W-N")]
    public void AStatementTheEnclosingTerminatorEnded_IsNotLeftForALaterTerminator(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>The terminator a recovery consumed as a left statement's own ends the recovery, so a stray
    /// terminator written directly after it is met by the parse and drawn COBOL0306 (ISO §2023:14.5.3.2 GR1), and the
    /// statement enclosing an empty IF takes its own END-IF without the recovery swallowing it, so the true stray later in
    /// the sentence is drawn too.</summary>
    [Theory]
    // The empty IF's own END-IF, then a stray one directly after it.
    [InlineData("IF W-N = 1 END-IF END-IF. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"A\". IF W-N = 2 END-IF END-IF. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("PERFORM UNTIL W-N = 2 END-PERFORM END-PERFORM. MOVE 1 W-N.", "COBOL2072@END-PERFORM", "COBOL0306@END-PERFORM", "COBOL5506@W-N")]
    // The same through the loop recovery: a fault in the condition leaves the IF, whose END-IF the recovery takes.
    [InlineData("IF W-N NOT <> 1 DISPLAY \"C\" END-IF END-IF. MOVE 1 W-N.", "COBOL0001@<>", "COBOL0306@END-IF", "COBOL5506@W-N")]
    // The empty inner IF takes its own END-IF, the enclosing IF's follows directly, and the stray one is last.
    [InlineData("IF W-N = 1 DISPLAY \"A\" IF W-K = 2 END-IF END-IF DISPLAY \"X\" END-IF. MOVE 1 W-N.",
                "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"A\" IF W-K = 2 END-IF END-IF END-IF. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    public void ATerminatorDirectlyAfterOneTheRecoveryTook_IsStray_AndTheNextFaultIsReported(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A statement that begins the next statement of a block and whose own parse dies later (an IF whose
    /// statement-1 is missing) is refused where it dies, COBOL2072 (ISO §2023:5.2.6.3: "the syntax element contained within
    /// the braces or one of the alternatives contained within the braces shall be explicitly specified"), never at its
    /// first token as a word "not expected here": the IF begins a statement where the block stands, so the block of an
    /// inline PERFORM, the one that ENDS the construct before it, is not the place that refuses it.</summary>
    [Theory]
    [InlineData("PERFORM UNTIL W-N = 2 DISPLAY \"A\" IF W-K = 2 END-IF END-IF END-PERFORM. MOVE 1 W-N.",
                "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("PERFORM UNTIL W-N = 2 DISPLAY \"A\" IF W-K = 2 END-IF END-PERFORM. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL5506@W-N")]
    [InlineData("PERFORM 3 TIMES DISPLAY \"A\" IF W-K = 2 END-IF END-PERFORM. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"B\" IF W-K = 2 END-IF END-PERFORM. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL5506@W-N")]
    [InlineData("PERFORM UNTIL W-N = 2 DISPLAY \"A\" EVALUATE W-N WHEN 1 END-EVALUATE END-PERFORM. MOVE 1 W-N.",
                "COBOL2072@END-EVALUATE", "COBOL5506@W-N")]
    [InlineData("PERFORM UNTIL W-N = 2 DISPLAY \"A\" IF W-K = 2 ELSE DISPLAY \"B\" END-IF END-PERFORM. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    public void AStatementThatDiesAfterAnotherInABlock_IsRefusedWhereItDies(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>An IF that is the first statement of a WHEN group (EVALUATE, SEARCH) and faults at its ELSE is left
    /// by the recovery, and the EVALUATE or SEARCH ends before the statement after it. The IF's own END-IF, and the
    /// EVALUATE's or SEARCH's END-x after the statements the group's block could not take, are theirs (ISO §2023:14.5.3.2 GR1):
    /// not COBOL0306. A terminator beyond them is the stray one.</summary>
    [Theory]
    [InlineData("EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("SEARCH W-A WHEN W-N = 1 IF W-K = 1 ELSE DISPLAY W-A END-IF END-SEARCH. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"Q\" WHEN 2 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF END-IF DISPLAY \"X\" END-EVALUATE. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE END-IF. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE END-EVALUATE. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL0306@END-EVALUATE", "COBOL5506@W-N")]
    public void AnIfFirstInAWhenGroupFaultingAtElse_KeepsItsOwnEndIf(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A statement whose own optional terminator would match the one a left statement is due (an outer IF's
    /// END-IF, which every statement inside it may be followed by) never takes it: the END-IF belongs to "the
    /// most-recently preceding unterminated statement" with that name (ISO §2023:14.5.3.2 GR1), the left inner IF, which began
    /// after the open one. The statements between go on as the source wrote them: the EVALUATE (or SEARCH, or ADD with
    /// an ON SIZE ERROR phrase) whose block the IF began holds the DISPLAY after it and ends in its own terminator, so that
    /// terminator is no stray one, and the END-IF after it is the outer IF's. The ELSE of the left IF is its own phrase
    /// word (§2023:14.5.3.3 GR4), never the outer IF's: the nearest unterminated IF it may be associated with is the left one.</summary>
    [Theory]
    [InlineData("IF W-N = 1 EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE END-IF. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 SEARCH W-A WHEN W-N = 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-SEARCH END-IF. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 ADD 1 TO W-K ON SIZE ERROR IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-ADD END-IF. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"Q\" ELSE EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE END-IF. "
                + "MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-K = 2 EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE END-IF END-IF. "
                + "MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    // The true strays are still drawn, after the statements that own their terminators.
    [InlineData("IF W-N = 1 EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE END-EVALUATE END-IF. "
                + "MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL0306@END-EVALUATE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE END-IF END-IF. "
                + "MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL0306@END-IF", "COBOL5506@W-N")]
    // The left IF's ELSE phrase is its own, not the outer IF's, whose ELSE then follows its own block.
    [InlineData("IF W-N = 1 IF W-K = 1 ELSE DISPLAY W-A END-IF ELSE DISPLAY \"X\" END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    public void ATerminatorAnOlderOpenStatementCouldTake_IsTheLeftStatementsOwn(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>"The next phrase of any containing statement" implicitly terminates a conditional statement
    /// contained within it (ISO §2023:14.5.3.3 GR4b), so the statement the recovery left, which has taken the one phrase its
    /// format permits, is ended by the next phrase of the open statement around it: the END-IF after that phrase is the
    /// open statement's own, never the left statement's, and a second END-IF is the true stray (COBOL0306), as it is where
    /// the parse did not leave the inner IF. The phrase the left statement's format still permits is its own, and its
    /// END-IF is its own.</summary>
    [Theory]
    // The inner IF has its ELSE; the second ELSE is the outer IF's, and the second END-IF the stray one.
    [InlineData("IF W-N = 1 IF W-K = 2 ELSE DISPLAY 'X' ELSE DISPLAY 'Y' END-IF END-IF. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL0306@END-IF", "COBOL5506@W-N")]
    // The WHEN of the open EVALUATE ends the left IF.
    [InlineData("IF W-N = 1 EVALUATE W-N WHEN 1 IF W-K = 2 ELSE DISPLAY 'X' WHEN 2 DISPLAY 'Y' END-IF END-IF. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL0306@END-IF", "COBOL5506@W-N")]
    // Whole programs: the left IF's END-IF is the left IF's, and the outer statements end in their own terminators.
    [InlineData("IF W-N = 1 IF W-K = 2 ELSE DISPLAY 'X' ELSE DISPLAY 'Y' END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 EVALUATE W-N WHEN 1 IF W-K = 2 ELSE DISPLAY 'X' WHEN 2 DISPLAY 'Y' END-EVALUATE END-IF. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    // The condition's fault leaves the inner IF with no phrase yet: the ELSE is its own (the nearest IF it may be associated
    // with, §2023:14.5.3.3 GR4), so both END-IFs are written for the two IFs.
    [InlineData("IF W-N = 1 IF W-K NOT <> 1 DISPLAY 'C' ELSE DISPLAY 'D' END-IF END-IF. MOVE 1 W-N.", "COBOL0001@<>", "COBOL5506@W-N")]
    public void TheNextPhraseOfAContainingStatement_EndsTheStatementTheRecoveryLeft(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>Only a PHRASE of a containing statement ends the statement the recovery left (ISO §2023:14.5.3.3 GR4)
    /// b)), never the START of the next statement of a containing block. A synchronization point inside the statement before
    /// the word (a MOVE or ADD receiving list, a DISPLAY operand list) meets the next statement's first word (DISPLAY) where the
    /// enclosing block takes it; that word is no phrase of the open IF or PERFORM, so the left IF stays due its own END-IF and
    /// the outer IF the one after it: no COBOL0306 where the source writes one END-IF for each IF.</summary>
    [Theory]
    [InlineData("IF W-N = 1 IF W-K NOT <> 1 MOVE 1 TO W-N DISPLAY 'C' END-IF END-IF. MOVE 1 W-N.", "COBOL0001@<>", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-K NOT <> 1 ADD 1 TO W-N DISPLAY 'C' END-IF END-IF. MOVE 1 W-N.", "COBOL0001@<>", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-K NOT <> 1 DISPLAY 'C' DISPLAY 'E' ELSE DISPLAY 'D' END-IF END-IF. MOVE 1 W-N.",
                "COBOL0001@<>", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-K NOT <> 1 MOVE 1 TO W-N DISPLAY 'C' ELSE DISPLAY 'D' END-IF END-IF. MOVE 1 W-N.",
                "COBOL0001@<>", "COBOL5506@W-N")]
    [InlineData("PERFORM UNTIL W-N > 3 IF W-K NOT <> 1 MOVE 1 TO W-N DISPLAY 'C' END-IF END-PERFORM. MOVE 1 W-N.",
                "COBOL0001@<>", "COBOL5506@W-N")]
    public void TheStartOfTheNextStatement_EndsNoStatementTheRecoveryLeft(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A fault deep inside a statement ends the lists around it early, not only the nearest
    /// one. The prediction that died inside the IF C ended the IF A before the IF B that holds it, so the IF A is left too
    /// (ISO §2023:14.5.3.2 GR1): its ELSE phrase and its END-IF are its own (§2023:14.5.3.3 GR4), where they drew a COBOL0001 and a
    /// false COBOL0306.</summary>
    [Theory]
    [InlineData("IF W-N = 1 DISPLAY \"Z\" IF W-K = 2 IF W-K = 1 ELSE DISPLAY W-A END-IF END-IF ELSE DISPLAY \"Y\" END-IF. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"Z\" IF W-K = 2 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"Q\" END-IF ELSE DISPLAY \"Y\" END-IF. "
                + "MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"Z\" IF W-K = 2 PERFORM UNTIL W-N = 2 IF W-K = 1 ELSE DISPLAY W-A END-IF END-PERFORM END-IF "
                + "ELSE DISPLAY \"Y\" END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"Z\" IF W-K = 2 EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF DISPLAY \"X\" END-EVALUATE "
                + "END-IF ELSE DISPLAY \"Y\" END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    public void AFaultDeepInsideAStatement_LeavesEveryStatementItEndedEarly(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>The ELSE, WHEN or WHEN OTHER that follows the terminator a recovery consumed belongs to the
    /// statement the recovery left, whose block the prediction ended before the malformed IF (ISO §2023:14.5.3.3 GR4): "Any phrase
    /// encountered is the next phrase of the most-recently preceding unterminated statement with which that phrase may be
    /// syntactically associated"; the IF's statement-1 and statement-2, the WHEN groups of one EVALUATE or SEARCH, are the
    /// phrases of one statement). The one fault was reported; the word draws no COBOL0001 or COBOL2073 of its own, and a
    /// stray terminator after the statement is still drawn COBOL0306.</summary>
    [Theory]
    [InlineData("IF W-N = 1 DISPLAY \"Q\" IF W-K = 1 END-IF ELSE DISPLAY \"Z\" END-IF. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"Q\" IF W-K = 1 ELSE DISPLAY W-A END-IF ELSE DISPLAY \"Z\" END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"Q\" IF W-K = 1 END-IF ELSE DISPLAY \"Z\" END-IF END-IF. MOVE 1 W-N.",
                "COBOL2072@END-IF", "COBOL0306@END-IF", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"Q\" IF W-K = 1 END-IF WHEN 2 DISPLAY \"Y\" END-EVALUATE. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"Q\" IF W-K = 1 END-IF WHEN OTHER DISPLAY \"Y\" END-EVALUATE. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"Q\" IF W-K = 1 ELSE DISPLAY W-A END-IF WHEN 2 DISPLAY \"Y\" END-EVALUATE. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 IF W-K = 1 ELSE DISPLAY W-A END-IF WHEN 2 DISPLAY \"Y\" END-EVALUATE. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"Q\" IF W-K = 1 END-IF WHEN 2 DISPLAY \"Y\" END-EVALUATE END-EVALUATE. MOVE 1 W-N.",
                "COBOL2072@END-IF", "COBOL0306@END-EVALUATE", "COBOL5506@W-N")]
    [InlineData("SEARCH W-A WHEN W-N = 1 DISPLAY \"Q\" IF W-K = 1 ELSE DISPLAY W-A END-IF WHEN W-N = 2 DISPLAY \"Y\" END-SEARCH. MOVE 1 W-N.",
                "COBOL2072@ELSE", "COBOL5506@W-N")]
    // The condition's fault leaves the IF; the WHEN after its END-IF is the EVALUATE's.
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"Q\" IF W-K NOT <> 1 DISPLAY \"C\" END-IF WHEN 2 DISPLAY \"Y\" END-EVALUATE. MOVE 1 W-N.",
                "COBOL0001@<>", "COBOL5506@W-N")]
    // A statement still short of its operand is refused at the word by its own fault, not taken for the left IF's phrase.
    [InlineData("IF W-N = 1 DISPLAY \"Q\" IF W-K = 1 END-IF ADD 1 TO ELSE DISPLAY \"Z\".", "COBOL2072@END-IF", "COBOL5506@ELSE")]
    // A phrase word met after the sentence's period is the next sentence's: no left statement awaits it.
    [InlineData("IF W-N = 1 DISPLAY \"Q\" IF W-K = 1 END-IF. ELSE DISPLAY \"Z\".", "COBOL2072@END-IF", "COBOL9642@ELSE")]
    public void APhraseWordOfAStatementTheRecoveryLeft_IsItsOwn_AndDrawsNoSecondReport(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>"If all permitted occurrences of a phrase have already been specified for a given statement, a
    /// subsequent occurrence of that phrase is not syntactically associated with that statement" (ISO §2023:14.5.3.3 GR4), so
    /// the second ELSE of the IF the recovery left, and a WHEN OTHER after its WHEN OTHER, are no phrases of it: each is
    /// reported as the same word is after a statement the parse did not leave (COBOL2269, COBOL2073). A WHEN after any
    /// number of WHENs, and the first WHEN OTHER, are still the statement's own.</summary>
    [Theory]
    [InlineData("IF W-N = 1 DISPLAY \"Q\" IF W-K = 1 END-IF ELSE DISPLAY \"Z\" ELSE DISPLAY \"Y\" END-IF. MOVE 1 W-N.",
                "COBOL2072@END-IF", "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"Q\" IF W-K = 1 END-IF WHEN OTHER DISPLAY \"Y\" WHEN OTHER DISPLAY \"Z\" END-EVALUATE. MOVE 1 W-N.",
                "COBOL2072@END-IF", "COBOL2073@WHEN", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"Q\" IF W-K = 1 END-IF WHEN OTHER DISPLAY \"Y\" WHEN 3 DISPLAY \"Z\" END-EVALUATE. MOVE 1 W-N.",
                "COBOL2072@END-IF", "COBOL2269@WHEN", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"B\" IF W-K = 1 END-IF WHEN OTHER DISPLAY \"C\" WHEN OTHER DISPLAY \"D\" END-PERFORM. "
                + "MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL2073@OTHER", "COBOL5506@W-N")]
    // The occurrences before the repeat are the statement's own: each WHEN, then the one WHEN OTHER.
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"Q\" IF W-K = 1 END-IF WHEN 2 WHEN 3 DISPLAY \"Y\" WHEN 4 DISPLAY \"X\" WHEN OTHER DISPLAY \"Z\" "
                + "END-EVALUATE. MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL5506@W-N")]
    // The faulted statement stands first in its list, or last before the repeat, or has a phrase of its own.
    [InlineData("IF W-N = 1 IF W-K = 1 END-IF ELSE DISPLAY \"Z\" ELSE DISPLAY \"Y\" END-IF. MOVE 1 W-N.",
        "COBOL2072@END-IF", "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"Q\" ELSE IF W-K = 1 END-IF ELSE DISPLAY \"Y\" END-IF. MOVE 1 W-N.",
        "COBOL2072@END-IF", "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"B\" FINALLY DISPLAY \"Q\" IF W-K = 1 END-IF FINALLY DISPLAY \"Z\" END-PERFORM. MOVE 1 W-N.",
        "COBOL2072@END-IF", "COBOL2269@FINALLY", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"Q\" ELSE DISPLAY \"Z\" ADD TO W-N ON SIZE ERROR DISPLAY \"A\" END-ADD ELSE DISPLAY \"Y\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@ELSE", "COBOL5506@W-N")]
    // An IF whose own ELSE was the fault takes no second one, and an outer IF's ELSE after it is the outer IF's.
    [InlineData("IF W-N = 1 IF W-K = 1 ELSE DISPLAY W-A END-IF ELSE DISPLAY \"X\" END-IF. MOVE 1 W-N.", "COBOL2072@ELSE", "COBOL5506@W-N")]
    // The paired conditional phrases: one occurrence of each, whether the parse read the first (it stands before the fault) or the recovery did.
    [InlineData("ADD 1 TO W-N NOT ON SIZE ERROR DISPLAY \"Q\" IF W-K = 1 END-IF NOT ON SIZE ERROR DISPLAY \"Z\". MOVE 1 W-N.",
        "COBOL2072@END-IF", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("ADD 1 TO W-N ON SIZE ERROR DISPLAY \"Q\" IF W-K = 1 END-IF NOT ON SIZE ERROR DISPLAY \"Y\" NOT ON SIZE ERROR DISPLAY \"Z\". "
                + "MOVE 1 W-N.", "COBOL2072@END-IF", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("ADD 1 TO W-N ON SIZE ERROR DISPLAY \"Q\" IF W-K = 1 END-IF NOT ON SIZE ERROR DISPLAY \"Z\" END-ADD. MOVE 1 W-N.",
        "COBOL2072@END-IF", "COBOL5506@W-N")]
    // The ELSE the parse read before the fault is the IF's one ELSE.
    [InlineData("IF W-N = 1 DISPLAY \"Q\" ELSE DISPLAY \"Z\" IF W-K = 1 END-IF ELSE DISPLAY \"Y\" END-IF. MOVE 1 W-N.",
        "COBOL2072@END-IF", "COBOL2269@ELSE", "COBOL5506@W-N")]
    public void ASecondOccurrenceOfAPhraseIsNoPhraseOfTheStatementTheRecoveryLeft(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>The word is named by the statement whose format prints it after a statement it holds, here the IF
    /// the recovery left, not by the DISPLAY before it (hint 0h's statement).</summary>
    [Fact]
    public void TheRepeatedElse_NamesTheIfTheRecoveryLeft()
    {
        var errors = RecoverySources.Errors(RecoverySources.Program(
            "IF W-N = 1 DISPLAY \"Q\" IF W-K = 1 END-IF ELSE DISPLAY \"Z\" ELSE DISPLAY \"Y\" END-IF."));
        Assert.Contains(errors, e => e.Code == "COBOL2269"
                                     && e.Message.Contains("The IF statement ends before this token", StringComparison.Ordinal));
    }

    /// <summary>COBOL2073 is drawn by a WHEN OTHER phrase that repeats one or stands before every WHEN group,
    /// never by the one phrase written in its place after an incomplete statement.</summary>
    [Theory]
    // G4/i14, G4/S10: the statement before the only WHEN OTHER misses its operand; no misplaced phrase is named.
    [InlineData("EVALUATE TRUE WHEN W-N = 2 DISPLAY WHEN OTHER DISPLAY \"O\" END-EVALUATE. MOVE 1 W-N.", "COBOL5506@WHEN", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 MOVE 1 TO WHEN OTHER DISPLAY \"Y\" END-EVALUATE. MOVE 1 W-N.", "COBOL5506@WHEN", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY WHEN OTHER DISPLAY \"C\" END-PERFORM. MOVE 1 W-N.", "COBOL5506@WHEN", "COBOL5506@W-N")]
    // A missing operand inside a nested EVALUATE that stands in the outer one's WHEN OTHER: the inner phrase is in place.
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY W-A WHEN OTHER EVALUATE W-K WHEN 1 DISPLAY WHEN OTHER DISPLAY \"Y\" END-EVALUATE "
                + "END-EVALUATE. MOVE 1 W-N.", "COBOL5506@WHEN", "COBOL5506@W-N")]
    public void TheOnlyWhenOther_AfterAnIncompleteStatement_IsNoRepeat(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A true repeat and a phrase before every WHEN group draw COBOL2073, whatever the line layout (the
    /// G4/S11 and W2 probes that drew COBOL2269 ran past column 72 of fixed form, where `WHEN OTHER` was cut to `WHEN
    /// OTH`: the layout dependence was the probes').</summary>
    [Theory]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"X\" WHEN OTHER DISPLAY \"Y\" WHEN OTHER DISPLAY \"Z\" END-EVALUATE. MOVE 1 W-N.", "WHEN")]
    [InlineData("EVALUATE W-N WHEN OTHER DISPLAY \"Y\" WHEN 1 DISPLAY \"Z\" END-EVALUATE. MOVE 1 W-N.", "OTHER")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"B\" WHEN OTHER DISPLAY \"C\" WHEN OTHER DISPLAY \"D\" END-PERFORM. "
                + "MOVE 1 W-N.", "OTHER")]
    public void ARepeatedOrLeadingWhenOther_IsCOBOL2073(string statements, string word)
        => AssertDiagnostics(statements, $"COBOL2073@{word}", "COBOL5506@W-N");

    /// <summary>A phrase the statement does not print is one report: the recovery takes the whole phrase, its imperative statement
    /// included, and the statement goes on after it (§2023:14.9.37.2, §2023:14.9.17.2).</summary>
    [Theory]
    [InlineData("SEARCH W-A AT END DISPLAY \"E\" NOT AT END DISPLAY \"N\" WHEN W-N = 1 DISPLAY \"A\" END-SEARCH. MOVE 1 W-N.", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("GO TO P-1 ON W-N. MOVE 1 W-N.", "COBOL2269@ON", "COBOL5506@W-N")]
    [InlineData("GO TO P-1, P-1. MOVE 1 W-N.", "COBOL2172@.", "COBOL5506@W-N")]
    public void APhraseTheStatementDoesNotPrint_IsOneReport(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A conditional phrase written again after a statement that failed is a fault of its own (§2023:14.5.3.3 GR4: "If all
    /// permitted occurrences of a phrase have already been specified for a given statement, a subsequent occurrence of that phrase
    /// is not syntactically associated with that statement"), and the terminators of the statements around it are not.</summary>
    [Theory]
    [InlineData("IF W-N = 1 ADD 1 TO W-N NOT ON SIZE ERROR MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 ADD 1 TO W-N ON SIZE ERROR MOVE TO W-N ON SIZE ERROR DISPLAY \"B\" END-ADD END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@ON", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 STRING W-A DELIMITED BY SIZE INTO W-A NOT ON OVERFLOW MOVE TO W-N NOT ON OVERFLOW DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 CALL \"Z\" NOT ON EXCEPTION MOVE TO W-N NOT ON EXCEPTION DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 READ F1 NEXT AT END MOVE TO W-N AT END DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@AT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 READ F1 NEXT NOT AT END MOVE TO W-N NOT AT END DISPLAY \"B\" END-READ END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 READ F1 INVALID KEY MOVE TO W-N INVALID KEY DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@INVALID", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 READ F1 NOT INVALID KEY MOVE TO W-N NOT INVALID KEY DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("PERFORM UNTIL W-N = 1 ADD 1 TO W-N NOT ON SIZE ERROR MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"B\" END-PERFORM. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 ADD 1 TO W-N NOT ON SIZE ERROR MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"B\" WHEN 2 DISPLAY \"C\" END-EVALUATE. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 ADD 1 TO W-N NOT ON SIZE ERROR MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"B\" ELSE DISPLAY \"C\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-K = 2 ADD 1 TO W-N NOT ON SIZE ERROR MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"B\" END-IF END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 READ F1 AT END ADD 1 TO W-N NOT ON SIZE ERROR MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"B\" END-ADD END-READ END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("ADD 1 TO W-N NOT ON SIZE ERROR MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"B\". MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 ADD 1 TO W-N NOT ON SIZE ERROR DISPLAY \"Q\" MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 READ F1 AT END ADD 1 TO W-N NOT ON SIZE ERROR IF W-K = 2 MOVE TO W-N ELSE DISPLAY \"Q\" END-IF NOT ON SIZE ERROR DISPLAY \"B\" END-ADD END-READ END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@NOT", "COBOL5506@W-N")]
    public void AConditionalPhraseRepeatedAfterAFaultedStatement_IsReported_AndNoTerminatorIs(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A faulted statement anywhere in a sentence is one report, however deep the statements around it are nested: every
    /// phrase and every terminator after it is that of the statement the source gives it (§2023:14.5.3.3 GR4 and §2023:14.5.3.2), as if
    /// the statement stood there without its fault.</summary>
    [Theory]
    [InlineData("READ F1 NEXT AT END READ F1 NOT INVALID KEY SUBTRACT 1 FROM W-N ON SIZE ERROR MOVE TO W-N END-SUBTRACT END-READ NOT AT END DISPLAY \"A\" END-READ. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("ADD 1 TO W-N ON SIZE ERROR SUBTRACT 1 FROM W-N ON SIZE ERROR MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"A\" END-SUBTRACT NOT ON SIZE ERROR DISPLAY \"A\" END-ADD. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("PERFORM UNTIL W-N = 1 READ F1 NEXT AT END EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER MOVE TO W-N END-EVALUATE NOT AT END DISPLAY \"A\" END-READ END-PERFORM. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 EVALUATE W-N WHEN 1 DISPLAY \"A\" END-EVALUATE MOVE TO W-N WHEN OTHER DISPLAY \"A\" END-EVALUATE. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-N = 1 DISPLAY \"A\" ELSE MOVE TO W-N DISPLAY \"A\" END-IF ELSE DISPLAY \"A\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER READ F1 NOT INVALID KEY MOVE TO W-N END-READ END-EVALUATE WHEN OTHER DISPLAY \"A\" END-EVALUATE. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("READ F1 NEXT AT END READ F1 NEXT NOT AT END MOVE TO W-N DISPLAY \"A\" END-READ NOT AT END DISPLAY \"A\" END-READ. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER CALL \"Z\" NOT ON EXCEPTION MOVE TO W-N END-CALL END-EVALUATE WHEN OTHER DISPLAY \"A\" END-EVALUATE. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("PERFORM UNTIL W-N = 1 IF W-N = 1 DISPLAY \"A\" ELSE EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER MOVE TO W-N END-EVALUATE DISPLAY \"A\" END-IF END-PERFORM. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"A\" ELSE IF W-N = 1 DISPLAY \"A\" END-IF IF W-N = 1 MOVE TO W-N END-IF END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("SUBTRACT 1 FROM W-N ON SIZE ERROR PERFORM UNTIL W-N = 1 ADD 1 TO W-N ON SIZE ERROR DISPLAY \"A\" MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"A\" END-ADD DISPLAY \"A\" END-PERFORM NOT ON SIZE ERROR DISPLAY \"A\" END-SUBTRACT. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 SEARCH T-E WHEN W-N = 1 DISPLAY \"A\" WHEN W-N = 2 MOVE TO W-N DISPLAY \"A\" END-SEARCH WHEN OTHER DISPLAY \"A\" END-EVALUATE. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"A\" WHEN OTHER SEARCH T-E WHEN W-N = 1 DISPLAY \"A\" WHEN W-N = 2 MOVE TO W-N END-SEARCH FINALLY DISPLAY \"A\" END-PERFORM. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("SEARCH T-E AT END STRING \"Z\" DELIMITED BY SIZE INTO W-A ON OVERFLOW MOVE TO W-N ADD 1 TO W-N NOT ON OVERFLOW DISPLAY \"A\" END-STRING WHEN W-N = 1 DISPLAY \"A\" END-SEARCH. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 READ F1 NEXT AT END MOVE TO W-N NOT AT END MOVE TO W-N END-READ ELSE MOVE TO W-N END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@TO", "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("READ F1 NEXT AT END IF W-N = 1 DISPLAY \"A\" ELSE MOVE FREE W-K TO W-N END-IF NOT AT END DISPLAY \"A\" END-READ. MOVE 1 W-N.",
        "COBOL0901@FREE", "COBOL5506@W-N")]
    public void AFaultedStatementAmongNestedStatements_IsOneReport(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A fault whose statement the prediction of a statement around it dies in, or whose operand stands before a phrase or a terminator of a statement around it, is one
    /// report, and the statements around it keep their words: the MOVE after them is the second.</summary>
    [Theory]
    [InlineData("IF W-N = 1 UNSTRING W-A DELIMITED INTO W-B ELSE DISPLAY W-N END-IF. MOVE 1 W-N.")]
    [InlineData("READ F1 NEXT AT END EXIT PERFORM PERFORM NOT AT END DISPLAY \"X\" END-READ. MOVE 1 W-N.")]
    [InlineData("CALL \"X\" ON EXCEPTION DISPLAY \"E\" NOT ON EXCEPTION PERFORM P9 TIMES END-CALL. MOVE 1 W-N.")]
    [InlineData("CALL \"X\" ON EXCEPTION ADD 1 TO W-N NOT ON SIZE ERROR IF W-N = 1 AND END-ADD NOT ON EXCEPTION DISPLAY \"Y\" END-CALL. MOVE 1 W-N.")]
    [InlineData("IF W-N = 1 UNSTRING W-A DELIMITED INTO W-B END-UNSTRING ELSE DISPLAY W-N END-IF. MOVE 1 W-N.")]
    [InlineData("IF W-N = 1 STRING W-A DELIMITED INTO W-B ON OVERFLOW DISPLAY \"Z\" ELSE DISPLAY W-N END-IF. MOVE 1 W-N.")]
    [InlineData("PERFORM 2 TIMES MOV 1 TO W-N DISPLAY W-N END-PERFORM. MOVE 1 W-N.")]
    [InlineData("PERFORM 2 TIMES MOV 1 TO W-N END-PERFORM. MOVE 1 W-N.")]
    [InlineData("PERFORM UNTIL W-N = 1 MOV 1 TO W-N END-PERFORM. MOVE 1 W-N.")]
    [InlineData("PERFORM MOV 1 TO W-N END-PERFORM. MOVE 1 W-N.")]
    public void AFaultInsideTheStatementsOfAnother_IsOneReport(string statements)
    {
        var errors = RecoverySources.Errors(RecoverySources.Program(statements));
        Assert.True(errors.Count == 2 && errors[1].Message.Contains("'W-N'", StringComparison.Ordinal), string.Join("\n", errors));
    }

    /// <summary>The IF prints one ELSE (§2023:14.9.19.2), the EVALUATE one WHEN OTHER (§2023:14.9.13.2) and the PERFORM one FINALLY
    /// (§2023:14.9.28.2). A second one is a fault of its own, reported beside that of the statement before it.</summary>
    [Theory]
    [InlineData("IF W-N = 1 DISPLAY \"A\" ELSE MOVE TO W-N ELSE DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 MOVE TO W-N ELSE DISPLAY \"A\" ELSE DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER MOVE TO W-N WHEN OTHER DISPLAY \"B\" END-EVALUATE. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2073@WHEN", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"A\" FINALLY MOVE TO W-N FINALLY DISPLAY \"B\" END-PERFORM. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@FINALLY", "COBOL5506@W-N")]
    public void ASinglePhraseRepeatedAfterAFaultedStatement_IsReported(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A statement that lacks its operand, or whose words go on too long, is one report where it stands last before a terminator
    /// or a phrase of the statements around it, although the format of the statement itself has a scope terminator (DISPLAY).</summary>
    [Theory]
    [InlineData("STRING W-A DELIMITED BY SIZE INTO W-A ON OVERFLOW IF W-N = 1 IF W-N = 1 DISPLAY \"A\" ELSE DISPLAY \"A\" DISPLAY END-IF END-IF END-STRING. MOVE 1 W-N.",
        "COBOL0001@END-IF", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"A\" DISPLAY END-IF. MOVE 1 W-N.", "COBOL0001@END-IF", "COBOL5506@W-N")]
    [InlineData("CALL \"Z\" NOT ON EXCEPTION READ F1 INVALID KEY DISPLAY \"A\" NOT INVALID KEY CALL \"Z\" ON EXCEPTION DISPLAY \"A\" GO TO 5 5 END-CALL END-READ END-CALL. MOVE 1 W-N.",
        "COBOL2172@END-CALL", "COBOL5506@W-N")]
    [InlineData("READ F1 NOT INVALID KEY EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER FROB W-N DISPLAY \"A\" END-EVALUATE END-READ. MOVE 1 W-N.",
        "COBOL5506@FROB", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER END-EVALUATE ELSE DISPLAY \"B\" END-IF. MOVE 1 W-N.", "COBOL2072@END-EVALUATE", "COBOL5506@W-N")]
    public void AStatementCutShort_IsOneReport_AmongNestedStatements(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A phrase its format prints once (the ELSE, the WHEN OTHER and what precedes it, the FINALLY, a conditional phrase), written
    /// after its last permitted place, is named the same way whatever number of statements stands before it: the statement ends there
    /// (§2023:5.2.1). A FINALLY where the DISPLAY still requires its first operand is that operand, a reserved word used as a name.</summary>
    [Theory]
    [InlineData("IF W-N = 1 DISPLAY \"A\" ELSE DISPLAY \"B\" ELSE DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"A\" ELSE DISPLAY \"A\" DISPLAY \"B\" ELSE DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"A\" ELSE ADD 1 TO W-N END-ADD DISPLAY \"A\" DISPLAY \"B\" ELSE DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-N = 2 DISPLAY \"A\" ELSE DISPLAY \"A\" DISPLAY \"B\" END-IF ELSE DISPLAY \"A\" DISPLAY \"B\" ELSE DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER DISPLAY \"B\" WHEN 2 DISPLAY \"B\" END-EVALUATE. MOVE 1 W-N.",
        "COBOL2269@WHEN", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER DISPLAY \"A\" DISPLAY \"B\" WHEN 2 DISPLAY \"B\" END-EVALUATE. MOVE 1 W-N.",
        "COBOL2269@WHEN", "COBOL5506@W-N")]
    [InlineData("EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER DISPLAY \"A\" DISPLAY \"B\" WHEN OTHER DISPLAY \"B\" END-EVALUATE. MOVE 1 W-N.",
        "COBOL2073@WHEN", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"A\" FINALLY DISPLAY \"B\" FINALLY DISPLAY \"B\" END-PERFORM. MOVE 1 W-N.",
        "COBOL2269@FINALLY", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"A\" FINALLY DISPLAY \"A\" DISPLAY \"B\" FINALLY DISPLAY \"B\" END-PERFORM. MOVE 1 W-N.",
        "COBOL2269@FINALLY", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"A\" FINALLY DISPLAY \"A\" CONTINUE FINALLY DISPLAY \"B\" END-PERFORM. MOVE 1 W-N.",
        "COBOL2269@FINALLY", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"A\" WHEN OTHER DISPLAY \"A\" DISPLAY \"B\" WHEN OTHER DISPLAY \"B\" END-PERFORM. MOVE 1 W-N.",
        "COBOL2073@OTHER", "COBOL5506@W-N")]
    [InlineData("SEARCH T-E AT END DISPLAY \"A\" DISPLAY \"B\" AT END DISPLAY \"B\" WHEN W-N = 1 DISPLAY \"A\" END-SEARCH. MOVE 1 W-N.",
        "COBOL2269@AT", "COBOL5506@W-N")]
    [InlineData("ADD 1 TO W-N ON SIZE ERROR DISPLAY \"A\" DISPLAY \"B\" ON SIZE ERROR DISPLAY \"B\" END-ADD. MOVE 1 W-N.",
        "COBOL2269@ON", "COBOL5506@W-N")]
    [InlineData("READ F1 NEXT NOT AT END DISPLAY \"A\" DISPLAY \"B\" NOT AT END DISPLAY \"B\" END-READ. MOVE 1 W-N.",
        "COBOL2269@NOT", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 DISPLAY \"A\" ELSE DISPLAY \"A\" MOVE TO W-N ELSE DISPLAY \"B\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL2269@ELSE", "COBOL5506@W-N")]
    [InlineData("PERFORM DISPLAY \"A\" WHEN EC-ALL DISPLAY \"A\" FINALLY DISPLAY FINALLY END-PERFORM. MOVE 1 W-N.",
        "COBOL0901@FINALLY", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 IF W-N = 2 ADD TO W-N NOT ON SIZE ERROR DISPLAY \"A\" END-ADD ELSE DISPLAY \"B\" END-IF ELSE DISPLAY \"A\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    public void APhraseWrittenOnceTooOften_IsNamedTheSame_WhateverTheBlockBeforeIt(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A phrase its statement may still take is no second fault, whether the statement is open or is the faulted one
    /// ("Any phrase encountered is the next phrase of the most-recently preceding unterminated statement with which that phrase may be
    /// syntactically associated", §2023:14.5.3.3 GR4), nor is a word of the faulted statement's tail that looks like a phrase. The
    /// terminators after it are the statements' own.</summary>
    [Theory]
    [InlineData("IF W-N = 1 ADD 1 TO W-N ON SIZE ERROR MOVE TO W-N NOT ON SIZE ERROR DISPLAY \"B\" END-ADD END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 READ F1 AT END ADD 1 TO W-N NOT ON SIZE ERROR MOVE TO W-N DISPLAY \"B\" END-ADD END-READ END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("SUBTRACT 1 FROM W-N ON SIZE ERROR ADD TO W-N ON SIZE ERROR DISPLAY \"B\" END-ADD NOT ON SIZE ERROR DISPLAY \"C\" END-SUBTRACT. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 SUBTRACT 1 FROM W-N ON SIZE ERROR ADD TO W-N ON SIZE ERROR DISPLAY \"B\" END-ADD END-SUBTRACT END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 READ F1 AT END ADD TO W-N ON SIZE ERROR DISPLAY \"B\" NOT ON SIZE ERROR DISPLAY \"D\" END-ADD NOT AT END DISPLAY \"C\" END-READ END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 ADD 1 TO W-N ON SIZE ERROR MOVE TO W-N ON W-A NOT ON SIZE ERROR DISPLAY \"C\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 ADD 1 TO W-N NOT ON SIZE ERROR MOVE TO W-N AT END DISPLAY \"C\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    // The EVALUATE the parse ended before its WHEN OTHER, whose statement fails, still takes its END-EVALUATE.
    [InlineData("READ F1 INVALID KEY SUBTRACT 1 FROM W-N NOT ON SIZE ERROR EVALUATE W-N WHEN 1 DISPLAY \"A\" WHEN OTHER MOVE TO W-N DISPLAY \"B\" END-EVALUATE END-SUBTRACT END-READ. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL5506@W-N")]
    public void APermittedPhraseAfterAFaultedStatement_IsNoSecondFault(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);

    /// <summary>A word after a whole statement that nothing around it takes is one fault, and each statement around it keeps its phrases and its scope terminator.</summary>
    [Theory]
    [InlineData("PERFORM 2 TIMES EVALUATE W-N WHEN 1 CONTINUE 5 WHEN OTHER CONTINUE END-EVALUATE END-PERFORM. MOVE 1 W-N.")]
    [InlineData("PERFORM 2 TIMES EVALUATE TRUE WHEN W-N = 1 CONTINUE 5 WHEN W-N = 2 CONTINUE END-EVALUATE END-PERFORM. MOVE 1 W-N.")]
    [InlineData("PERFORM 2 TIMES IF W-N = 1 CONTINUE 5 ELSE CONTINUE END-IF END-PERFORM. MOVE 1 W-N.")]
    [InlineData("PERFORM 2 TIMES ADD 1 TO W-N SIZE ERROR CONTINUE 5 NOT SIZE ERROR CONTINUE END-ADD END-PERFORM. MOVE 1 W-N.")]
    [InlineData("ADD 1 TO W-N SIZE ERROR EVALUATE W-N WHEN 1 EXIT PARAGRAPH 5 WHEN OTHER CONTINUE END-EVALUATE NOT SIZE ERROR CONTINUE END-ADD. MOVE 1 W-N.")]
    public void AWordNoOpenStatementTakes_IsOneReport(string statements)
        => AssertDiagnostics(statements, "COBOL2269@5", "COBOL5506@W-N");

    /// <summary>A terminator more than the statements written is still a stray one (§2023:14.5.3.2 GR1).</summary>
    [Theory]
    [InlineData("IF W-N = 1 READ F1 AT END ADD TO W-N ON SIZE ERROR DISPLAY \"B\" NOT ON SIZE ERROR DISPLAY \"D\" END-ADD NOT AT END DISPLAY \"C\" END-READ END-READ END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL0306@END-READ", "COBOL5506@W-N")]
    [InlineData("IF W-N = 1 ADD TO W-N NOT ON SIZE ERROR DISPLAY \"B\" END-ADD END-ADD DISPLAY \"C\" END-IF. MOVE 1 W-N.",
        "COBOL5506@TO", "COBOL0306@END-ADD", "COBOL5506@W-N")]
    public void ATerminatorTooManyAfterAPhraseTheRecoveryTook_IsStray(string statements, params string[] diagnostics)
        => AssertDiagnostics(statements, diagnostics);
}
