// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// How far the parse of one long statement, sentence or entry reads ahead: the terms of a sum are read once and not once for each sign, a list with a fault is read once and not once for each item, and a
/// text past a limit of the compiler (COBOL9743) is refused where it passes the limit, whatever follows. The measure is the count of tokens the prediction consumes, never a time.
/// </summary>
public sealed class StatementReadingCostTests
{
    /// <summary>A token stream that counts how far it is read: the prediction reads ahead by consuming.</summary>
    private sealed class CountingStream(ITokenSource source) : CommonTokenStream(source)
    {
        public int Consumed { get; private set; }
        public override void Consume() { Consumed++; base.Consume(); }
    }

    private sealed class Witness : IAntlrErrorListener<IToken>
    {
        public List<string> Messages { get; } = [];
        public void SyntaxError(TextWriter output, IRecognizer recognizer, IToken offendingSymbol, int line, int charPositionInLine, string msg, RecognitionException e) => Messages.Add(msg);
    }

    private static (int Consumed, int Tokens, List<string> Messages, int NameReadings, long Walked) Parse(string statement, string before = "")
    {
        var lexer = new CobolLexer(new AntlrInputStream($"IDENTIFICATION DIVISION. PROGRAM-ID. P. {before} PROCEDURE DIVISION. P-1. {statement}. STOP RUN."));
        lexer.RemoveErrorListeners();
        var tokens = new CountingStream(lexer);
        var parser = CobolTokenStream.Parser(tokens, EditionInfo.Of(2023), CobolWordsMap.Empty);
        var witness = new Witness();
        DeepStack.Run(() => CobolTokenStream.ParseWithinLimits(parser, tokens, null, witness));
        return (tokens.Consumed, tokens.Size, witness.Messages, parser.ProcedureNames.ProcedureNameReadsMade, parser.WalkWork.Steps);
    }

    private static string Sum(int terms) => "COMPUTE R = A " + string.Concat(Enumerable.Range(1, terms - 1).Select(i => i % 2 == 0 ? "+ A " : "- 3 "));

    [Fact]
    public void ASum_IsReadOnce_NotOncePerSign()
    {
        var (few, many) = (Parse(Sum(500)), Parse(Sum(4_000)));
        Assert.Empty(few.Messages);
        Assert.Empty(many.Messages);
        Assert.True(many.Consumed < 10 * few.Consumed, $"500 terms read {few.Consumed} tokens and 4,000 read {many.Consumed}");
        Assert.True(many.Consumed < 10 * many.Tokens, $"{many.Tokens} tokens were read as {many.Consumed}");
    }

    /// <summary>An entry is read as far as the entry after it, and not to the end of the data division: a name after an index-name, a key or a usage is that clause's operand or a word no clause has, and
    /// nothing after the entry tells the two apart.</summary>
    [Theory]
    [InlineData("01 G. 05 E OCCURS 3 INDEXED BY I J PIC 99.")]
    [InlineData("01 G. 05 E PIC 99 OCCURS 3 INDEXED BY I J.")]
    [InlineData("01 G. 05 E PIC 99 OCCURS 3 INDEXED I, J.")]
    [InlineData("01 G. 05 E OCCURS 3 ASCENDING KEY K L. 10 K PIC 9. 10 L PIC 9.")]
    [InlineData("01 G. 05 E PIC 9 OCCURS DYNAMIC CAPACITY IN C FROM 1.")]
    [InlineData("01 G USAGE OBJECT REFERENCE.")]
    [InlineData("01 G USAGE OBJECT REFERENCE M.")]
    [InlineData("01 G USAGE POINTER TO M.")]
    [InlineData("01 G USAGE FUNCTION-POINTER M.")]
    [InlineData("01 G USAGE PROGRAM-POINTER TO M.")]
    [InlineData("01 G PIC X. 88 E VALUE KA KB.")]
    [InlineData("01 G PIC X. 88 VALUE \"X\" INVALID WHEN A = 1.")]
    public void EachEntry_IsReadOnce_NotOncePerEntryBeforeIt(string entry)
    {
        static string Data(string entries) => "DATA DIVISION. WORKING-STORAGE SECTION. " + entries;
        var (few, many) = (Parse("CONTINUE", Data(string.Concat(Enumerable.Repeat(entry + " ", 50)))), Parse("CONTINUE", Data(string.Concat(Enumerable.Repeat(entry + " ", 400)))));
        Assert.Empty(many.Messages);
        Assert.True(many.Consumed < 10 * few.Consumed, $"50 entries read {few.Consumed} tokens and 400 read {many.Consumed}");
    }

    [Fact]
    public void TheOperatorPastTheLimit_IsRefused_WhateverFollowsIt()
    {
        var (just, far) = (Parse(Sum(SourceLimits.Operators + 100)), Parse(Sum(4 * SourceLimits.Operators)));
        Assert.Contains(SourceLimits.Operators.ToString(CultureInfo.InvariantCulture), Assert.Single(just.Messages), StringComparison.Ordinal);
        Assert.Equal(just.Messages, far.Messages);
        // what follows the limit is read only by the decisions that read the statement to its end
        Assert.True(far.Consumed - just.Consumed < 6 * (far.Tokens - just.Tokens), $"{far.Tokens - just.Tokens} tokens after the limit were read as {far.Consumed - just.Consumed}");
    }

    [Fact]
    public void AParenthesisPastTheLimit_IsRefused_BeforeTheParse()
    {
        int depth = SourceLimits.Nesting * 3;
        var refused = Parse("COMPUTE R = " + new string('(', depth) + "1" + new string(')', depth));
        Assert.Contains("nested more than", Assert.Single(refused.Messages), StringComparison.Ordinal);
        Assert.True(refused.Consumed <= 2 * refused.Tokens, $"{refused.Tokens} tokens were read as {refused.Consumed}");
    }

    /// <summary>A closed parenthesis is not open, and the count starts again at a period.</summary>
    [Fact]
    public void ClosedParentheses_AreNotCounted()
    {
        Assert.Empty(Parse("COMPUTE R = 0 " + string.Concat(Enumerable.Repeat("+ (1) ", SourceLimits.Nesting + 10))).Messages);
        Assert.Empty(Parse(string.Concat(Enumerable.Repeat("COMPUTE R = ((1)) . ", SourceLimits.Nesting)) + "COMPUTE R = 1").Messages);
    }

    /// <summary>Each operator between two operands counts once, of whatever kind, and the limit itself is accepted.</summary>
    [Theory]
    [InlineData("COMPUTE R = A", "+ A", "")]
    [InlineData("COMPUTE R = A", "- A", "")]
    [InlineData("COMPUTE R = A", "* A", "")]
    [InlineData("COMPUTE R = A", "/ A", "")]
    [InlineData("COMPUTE R = A", "** A", "")]
    [InlineData("COMPUTE R = E(A", "+ A", ")")]
    [InlineData("IF A = B", "AND A = B", "CONTINUE")]
    [InlineData("IF A = B", "OR A = B", "CONTINUE")]
    [InlineData("IF A = B", "XOR A = B", "CONTINUE")]
    [InlineData("COMPUTE R = A", "B-AND A", "")]
    [InlineData("COMPUTE R = A", "B-OR A", "")]
    [InlineData("COMPUTE R = A", "B-XOR A", "")]
    [InlineData("COMPUTE R = A", "B-SHIFT-L 1", "")]
    [InlineData("COMPUTE R = A", "B-SHIFT-R 1", "")]
    [InlineData("COMPUTE R = A", "B-SHIFT-LC 1", "")]
    [InlineData("COMPUTE R = A", "B-SHIFT-RC 1", "")]
    public void EachOperator_CountsOnce(string start, string operation, string end)
    {
        string Text(int count) => start + " " + string.Concat(Enumerable.Repeat(operation + " ", count)) + end;
        Assert.Empty(Parse(Text(SourceLimits.Operators)).Messages);
        Assert.Contains("operators", Assert.Single(Parse(Text(SourceLimits.Operators + 1)).Messages), StringComparison.Ordinal);
    }

    /// <summary>Each operand written in an ADD or SUBTRACT counts once, the receiving ones too and no other word, and the limit itself is accepted.</summary>
    [Theory]
    [InlineData("ADD", "GIVING R", 1)]
    [InlineData("ADD", "TO R ROUNDED ON SIZE ERROR CONTINUE END-ADD", 1)]
    [InlineData("SUBTRACT", "FROM R GIVING R R", 3)]
    public void EachOperand_CountsOnce(string verb, string rest, int others)
    {
        string Text(int count) => verb + " " + string.Concat(Enumerable.Repeat("A ", count - others)) + rest;
        Assert.Empty(Parse(Text(SourceLimits.Operators)).Messages);
        Assert.Contains("operands", Assert.Single(Parse(Text(SourceLimits.Operators + 1)).Messages), StringComparison.Ordinal);
    }

    /// <summary>A syntax error before the sentence that passes the limit is reported, and nothing the cut makes: the program round the statement has no end marker yet.</summary>
    [Fact]
    public void AnErrorBeforeTheLimit_IsReported()
    {
        string deep = "COMPUTE R = " + new string('(', SourceLimits.Nesting + 1) + "1" + new string(')', SourceLimits.Nesting + 1);
        var messages = Parse("MOVE TO A. " + deep + ". MOVE TO B").Messages;
        Assert.Equal(2, messages.Count);
        Assert.Contains("nested more than", messages[1], StringComparison.Ordinal);
        const string contained = "CONTINUE. IDENTIFICATION DIVISION. PROGRAM-ID. Q. PROCEDURE DIVISION. Q-1. ";
        Assert.Single(Parse(contained + deep + ". END PROGRAM Q. END PROGRAM P").Messages);
        Assert.Equal(2, Parse(contained + "MOVE TO A. " + deep + ". END PROGRAM Q. END PROGRAM P").Messages.Count);
    }

    // ── a nest ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private static string Nest(int depth, string open, string inner, string close) =>
        string.Concat(Enumerable.Repeat(open + " ", depth)) + inner + string.Concat(Enumerable.Repeat(" " + close, depth));

    /// <summary>A nest is read once and not once for each of its levels: a statement that a phrase holds may end without a scope terminator, so the verb after it could be the next statement of any
    /// block round it, and a subscript or an argument could be a reference modification, a boolean expression or the object of an invocation up to its last parenthesis.</summary>
    [Theory]
    [InlineData("ADD 1 TO A NOT ON SIZE ERROR ADD 2 TO A", "CONTINUE", "END-ADD")]
    [InlineData("ADD 1 TO A NOT ON SIZE ERROR PERFORM UNTIL A = 1 ADD 2 TO B", "CONTINUE", "END-PERFORM END-ADD")]
    [InlineData("IF A = 1 ADD 1 TO A NOT ON SIZE ERROR ADD 2 TO A", "CONTINUE", "END-ADD ELSE ADD 3 TO A END-IF")]
    [InlineData("EVALUATE TRUE WHEN A = 1 ADD 1 TO A NOT ON SIZE ERROR ADD 2 TO A", "CONTINUE", "END-ADD WHEN OTHER ADD 3 TO A END-EVALUATE")]
    [InlineData("E (", "1", ")")]
    [InlineData("FUNCTION ABS (", "1", ")")]
    [InlineData("FUNCTION MAX (A E (", "1", "))")]
    [InlineData("(", "A = 1", "AND A = 2)")]
    [InlineData("(NOT", "A > 1", "OR B)")]
    public void ANest_IsReadOnce_NotOncePerLevel(string open, string inner, string close)
    {
        (string start, string end) = close.StartsWith(')') ? ("COMPUTE R = ", "") : close.EndsWith(')') ? ("IF ", " CONTINUE") : ("", "");
        var (few, many) = (Parse(start + Nest(50, open, inner, close) + end), Parse(start + Nest(400, open, inner, close) + end));
        Assert.Empty(few.Messages);
        Assert.Empty(many.Messages);
        Assert.True(many.Consumed < 4 * many.Tokens, $"{many.Tokens} tokens of a nest of 400 were read as {many.Consumed}, {few.Tokens} of one of 50 as {few.Consumed}");
    }

    /// <summary>The same for blocks of several kinds in no regular order. Levels that are all alike read the same after the verb and are told apart at once, so only a mixed nest is read to its end at each of
    /// its levels where the verb does not settle the block.</summary>
    [Fact]
    public void ANestOfSeveralKindsOfBlock_IsReadOnce_NotOncePerLevel()
    {
        (string Open, string Close)[] kinds =
        [
            ("ADD 1 TO A NOT ON SIZE ERROR", "END-ADD"),
            ("PERFORM WITH TEST AFTER UNTIL A > 0 ADD 1 TO A", "END-PERFORM"),
            ("EVALUATE TRUE WHEN A < 9 ADD 1 TO A", "END-EVALUATE"),
            ("IF A < 7", "END-IF"),
            ("PERFORM 1 TIMES", "END-PERFORM"),
        ];
        (int Consumed, int Tokens, List<string> Messages, int NameReadings, long Walked) Mixed(int depth)
        {
            var order = new Random(4);
            var levels = Enumerable.Range(0, depth).Select(_ => kinds[order.Next(kinds.Length)]).ToList();
            return Parse(string.Join(" ", levels.Select(l => l.Open)) + " CONTINUE " + string.Join(" ", Enumerable.Reverse(levels).Select(l => l.Close)));
        }
        var (few, many) = (Mixed(50), Mixed(400));
        Assert.Empty(few.Messages);
        Assert.Empty(many.Messages);
        Assert.True(many.Consumed < 4 * many.Tokens, $"{many.Tokens} tokens of a nest of 400 were read as {many.Consumed}, {few.Tokens} of one of 50 as {few.Consumed}");
    }

    /// <summary>The same for a whole compilation group, read as the compiler reads it: every token retyped before the parse, and the source parsed until no reading is left to revise.</summary>
    private static (int Consumed, int Tokens, List<string> Messages) Group(string statement, string before = "")
    {
        var edition = EditionInfo.Of(2023);
        var (prepared, _) = CobolTokenStream.Prepare($"IDENTIFICATION DIVISION. PROGRAM-ID. P. {before} PROCEDURE DIVISION. P-1. {statement}. STOP RUN.", edition, TokenRetypes.None,
            () => new Witness2(), CobolTokenStream.NoDebuggingLines, rewriteZero: true, CobolTokenStream.Retype.WholeText);
        var tokens = new CountingStream(new ListTokenSource(prepared.GetTokens()));
        tokens.Fill();
        tokens.Seek(0);
        int filled = tokens.Consumed;
        var parser = CobolTokenStream.Parser(tokens, edition, TokenRetypes.None.CobolWords);
        var witness = new Witness();
        DeepStack.Run(() => ReservationGateRewriter.ParseToFixpoint(parser, tokens, TokenRetypes.None, new DiagnosticBag(), _ => witness));
        return (tokens.Consumed - filled, tokens.Size, witness.Messages);
    }

    private sealed class Witness2 : IAntlrErrorListener<int>
    {
        public void SyntaxError(TextWriter output, IRecognizer recognizer, int offendingSymbol, int line, int charPositionInLine, string msg, RecognitionException e) => Assert.Fail(msg);
    }

    /// <summary>The statements that hold statements, each with a phrase another of them prints too, and the statements whose last word may be the first of a phrase or of a statement. Whose word it is, is
    /// settled by the words after it (§2023:14.5.3.3), and not by a reading of what follows to its end in each statement around it: with two readings at each level a nest of n levels has 2ⁿ.</summary>
    [Theory]
    [InlineData("CALL \"X\" USING A ON EXCEPTION STRING B DELIMITED SIZE INTO B NOT OVERFLOW", "END-STRING END-CALL")]
    [InlineData("STRING B DELIMITED SIZE INTO B ON OVERFLOW CALL \"X\" ON OVERFLOW", "END-CALL NOT ON OVERFLOW CONTINUE END-STRING")]
    [InlineData("READ F AT END READ G NEXT AT END", "END-READ NOT AT END CONTINUE END-READ")]
    [InlineData("CALL \"X\" ON EXCEPTION STOP RUN CALL \"Y\" ON EXCEPTION", "END-CALL NOT ON EXCEPTION CONTINUE END-CALL")]
    [InlineData("ADD 1 TO A ON SIZE ERROR COMPUTE A = A + 1 NOT ON SIZE ERROR", "END-COMPUTE NOT SIZE ERROR CONTINUE END-ADD")]
    [InlineData("WRITE R INVALID KEY WRITE R AFTER 1 LINE AT EOP", "NOT AT EOP CONTINUE END-WRITE END-WRITE")]
    [InlineData("COMPUTE A = A + 1 ON SIZE ERROR CALL \"Y\" USING A RETURNING C PERFORM LOCATION", "WHEN EC-SIZE CONTINUE END-PERFORM END-COMPUTE")]
    [InlineData("PERFORM GOBACK PERFORM 2 TIMES", "END-PERFORM END-PERFORM")]
    [InlineData("CALL \"X\" ON EXCEPTION EXIT PROGRAM RAISING LAST EXCEPTION IF A = 1", "END-IF END-CALL")]
    [InlineData("CALL \"X\" ON EXCEPTION GOBACK RAISING LAST CALL \"Y\" ON EXCEPTION", "END-CALL NOT ON EXCEPTION CONTINUE END-CALL")]
    [InlineData("IF A = 1 EXIT PERFORM PERFORM", "END-PERFORM ELSE CONTINUE END-IF")]
    [InlineData("PERFORM UNTIL A = 1 EXIT PERFORM CYCLE PERFORM A TIMES", "END-PERFORM END-PERFORM")]
    [InlineData("PERFORM P-1 PERFORM", "END-PERFORM")]
    [InlineData("SEARCH E AT END IF A = 1", "ELSE CONTINUE END-IF WHEN E(I) = 1 CONTINUE END-SEARCH")]
    [InlineData("EVALUATE A WHEN 1 SEARCH E WHEN E(I) = 1", "END-SEARCH WHEN OTHER CONTINUE END-EVALUATE")]
    [InlineData("PERFORM CONTINUE WHEN EC-SIZE EVALUATE A WHEN 1", "END-EVALUATE WHEN OTHER CONTINUE FINALLY CONTINUE END-PERFORM")]
    public void AWordOfSeveralStatements_IsSettledWhereItStands(string open, string close)
    {
        foreach (string fault in (string[])["CONTINUE", "MOVE A TO", "COMPUTE A = A +"])
        {
            var (few, many) = (Group(Nest(10, open, fault, close)), Group(Nest(60, open, fault, close)));
            Assert.Equal(fault == "CONTINUE", few.Messages.Count == 0);
            Assert.Equal(few.Messages, many.Messages);
            Assert.True(many.Consumed < 7 * many.Tokens, $"{fault}: {many.Tokens} tokens of a nest of 60 were read as {many.Consumed}, {few.Tokens} of one of 10 as {few.Consumed}");
        }
    }

    private const string Phrases = "ADD 1 TO A ON SIZE ERROR PERFORM 2 TIMES CALL \"Q\" ON EXCEPTION IF A = 1", PhrasesEnd = "END-IF END-CALL END-PERFORM END-ADD";

    /// <summary>A nest with a typing error in its innermost statement: the phrases and the statements around the fault are decided without each of them reading to it, and the sentence is not read again for each
    /// open statement to ask whether its verb is meant as a procedure-name.</summary>
    [Theory]
    [InlineData(Phrases, "MOVE TO A", PhrasesEnd)]                       // set aside, a statement without a scope terminator
    [InlineData(Phrases, "COMPUTE A = A +", PhrasesEnd)]                 // not set aside
    [InlineData(Phrases, "ADD 1 TO A ON SIZE ERROR ELSE", PhrasesEnd)]
    [InlineData("IF A = 1", "MOVE A TO", "ELSE CONTINUE END-IF")]
    [InlineData("IF A = 1", "COMPUTE A = A +", "ELSE CONTINUE END-IF")]
    // A phrase neither statement may take, at each level: A names no screen (§2023:14.9.11.2 format 2), and the CALL has its phrase.
    [InlineData("CALL \"X\" ON EXCEPTION DISPLAY A ON EXCEPTION", "CONTINUE", "END-DISPLAY END-CALL")]
    [InlineData("CALL \"X\" ON EXCEPTION STOP RUN ACCEPT A ON EXCEPTION", "CONTINUE", "END-ACCEPT END-CALL")]
    // The CALL prints no ON OVERFLOW at this edition (§2023:14.9.4.2), so the phrase is that of the STRING around it.
    [InlineData("CALL \"X\" USING A ON OVERFLOW STRING B DELIMITED SIZE INTO B NOT OVERFLOW", "CONTINUE", "END-STRING END-CALL")]
    public void ANestWithAFault_IsReadOnce_NotOncePerLevel(string open, string fault, string close)
    {
        var (few, many) = (Parse(Nest(10, open, fault, close)), Parse(Nest(80, open, fault, close)));
        Assert.NotEmpty(few.Messages);
        Assert.Equal(few.Messages, many.Messages);
        Assert.True(many.Consumed < 6 * many.Tokens, $"{many.Tokens} tokens of a nest of 80 were read as {many.Consumed}, {few.Tokens} of one of 10 as {few.Consumed}");
        Assert.Equal(few.NameReadings, many.NameReadings);
    }

    /// <summary>The walk that explains a fault stands on every rule open around it: a nest eight times as deep takes at most about eight times the steps, whichever statement it is of and wherever the fault stands.</summary>
    [Theory]
    [InlineData("IF A = 1", "MOVE A TO", "END-IF")]
    [InlineData("IF A = 1", "MOV A TO B", "END-IF")]
    [InlineData("IF A = 1", "COMPUTE A = A +", "ELSE CONTINUE END-IF")]
    [InlineData("IF A = 1", "MOVE A TO . CONTINUE", "")]
    [InlineData("IF A = 1 DISPLAY A", "MOV 1 TO B", "")]
    [InlineData("IF A = 1 DISPLAY A", "MOV 1 TO B", "END-IF")]
    [InlineData("PERFORM UNTIL A = 1", "MOV A TO B", "END-PERFORM")]
    [InlineData("PERFORM UNTIL A = 1", "COMPUTE A = A +", "")]
    [InlineData("SEARCH E AT END", "MOV A TO B", "WHEN E(1) = 1 CONTINUE END-SEARCH")]
    [InlineData("SEARCH E AT END SEARCH E WHEN E(1) = 1 CONTINUE", "MOVE A TO", "WHEN E(1) = 1 CONTINUE END-SEARCH")]
    [InlineData("EVALUATE A WHEN 1", "MOVE A TO", "END-EVALUATE")]
    [InlineData("ADD 1 TO A ON SIZE ERROR", "MOV A TO B", "END-ADD")]
    public void AFaultInANest_IsWalkedOnce_NotOncePerLevel(string open, string fault, string close)
    {
        var (few, many) = (Parse(Nest(40, open, fault, close)), Parse(Nest(320, open, fault, close)));
        Assert.NotEmpty(few.Messages);
        Assert.Equal(few.Messages, many.Messages);
        Assert.True(many.Walked < 12 * few.Walked, $"a nest of 40 took {few.Walked} steps, one of 320 {many.Walked}");
    }

    /// <summary>What the rules open around a position ended with is asked of each once, however many of them the same descent meets.</summary>
    [Fact]
    public void WhatTheRulesAroundAPositionEndedWith_IsMetOnce()
    {
        var context = new ParserRuleContext(null, 0);
        var rules = new List<ParserRuleContext>();
        for (int i = 0; i < 100; i++)
        {
            var inner = new ParserRuleContext(context, 0);
            context.AddChild(inner);
            rules.Add(context = inner);
        }
        context.AddChild(new ParserRuleContext(context, 0));   // a rule that wrote nothing is none of them
        Assert.Equal(rules.AsEnumerable().Reverse(), ParseTreeTail.LastWrittenRulesAround(context));
    }

    /// <summary>A program that is right but for one word in or after a long list, a long run of statements or a nest. No decision tells its alternatives apart before the fault, so one that read on to be
    /// certain would read all that stands between, once for each item.</summary>
    [Theory]
    [InlineData("DATA DIVISION. WORKING-STORAGE SECTION. 01 C PIC 9(5). 88 CC VALUES", "1", "MOV 1 TO X .", "CONTINUE", "", "")]
    [InlineData("DATA DIVISION. WORKING-STORAGE SECTION. 01 C PIC 9(5). 88 CC VALUES", "1 THRU 2", "MOV 1 TO X .", "CONTINUE", "", "")]
    [InlineData("DATA DIVISION. WORKING-STORAGE SECTION. 01 T. 05 E PIC 9(5) OCCURS 9 VALUES", "5", "MOV 1 TO X .", "CONTINUE", "", "")]
    [InlineData("ENVIRONMENT DIVISION. CONFIGURATION SECTION. SPECIAL-NAMES. CLASS KL IS", "\"a\"", "THRU .", "CONTINUE", "", "")]
    [InlineData("ENVIRONMENT DIVISION. CONFIGURATION SECTION. SPECIAL-NAMES. ALPHABET ALF IS", "\"a\"", "THRU .", "CONTINUE", "", "")]
    [InlineData("", "", "", "", "IF X = 1 DISPLAY \"a\" END-IF", "MOV 1 TO X")]
    [InlineData("", "", "", "", "IF X = 1 ADD 1 TO X ON SIZE ERROR DISPLAY \"a\" MOVE 1 TO X END-ADD ELSE EVALUATE X WHEN 1 MOVE 2 TO X END-EVALUATE END-IF", "MOV 1 TO X")]
    [InlineData("", "", "", "MOVE 1 TO", "E(X)", "FOO BAR 1")]
    [InlineData("", "", "", "IF X = 1", "OR (X = 2 AND A = \"b\")", "MOV 1 TO X DISPLAY A")]
    [InlineData("", "", "", "EVALUATE X", "WHEN 1", "MOV 1 TO X DISPLAY A END-EVALUATE")]
    public void AListWithAFault_IsReadOnce_NotOncePerItem(string entry, string item, string itemsEnd, string statement, string part, string end)
    {
        (int Consumed, int Tokens, List<string> Messages, int NameReadings, long Walked) Items(int count) => Parse(
            statement + " " + string.Concat(Enumerable.Repeat(part + " ", count)) + end,
            entry + " " + string.Concat(Enumerable.Repeat(item + " ", count)) + itemsEnd);
        var (few, many) = (Items(20), Items(400));
        Assert.NotEmpty(few.Messages);
        Assert.Equal(few.Messages, many.Messages);
        Assert.True(many.Consumed < 12 * many.Tokens, $"{many.Tokens} tokens of 400 items were read as {many.Consumed}, {few.Tokens} of 20 as {few.Consumed}");
    }

    /// <summary>A text with a fault that is repaired before the source is parsed again, many times: one more parse repairs all of them, and not one each.</summary>
    [Theory]
    [InlineData("DATA DIVISION. WORKING-STORAGE SECTION. 01 G. 05 D0 PIC 9.", "D{0} PIC 9(3). ", "")]
    [InlineData("DATA DIVISION. WORKING-STORAGE SECTION. 01 G.", "05 D{0} PIC 9(3). E{0} PIC X. ", "")]
    [InlineData("ENVIRONMENT DIVISION. INPUT-OUTPUT SECTION. FILE-CONTROL. SELECT F ASSIGN TO \"f\". SELECT G ASSIGN TO \"g\". I-O-CONTROL. SAME AREA FOR F", ". G", ".")]
    public void AFaultManyTimes_IsRepairedInOneRound(string head, string item, string end)
    {
        (int Consumed, int Tokens, List<string> Messages) Items(int count) => Group("CONTINUE", head + " "
            + string.Concat(Enumerable.Range(1, count).Select(i => item.Replace("{0}", i.ToString(CultureInfo.InvariantCulture), StringComparison.Ordinal))) + end);
        var (few, many) = (Items(20), Items(400));
        Assert.True(many.Consumed * (long)few.Tokens < 2L * few.Consumed * many.Tokens, $"{many.Tokens} tokens of 400 items were read as {many.Consumed}, {few.Tokens} of 20 as {few.Consumed}");
    }

    /// <summary>The walk that says which token no reading of a list takes: the items after the first few stand where those stood, so they ask for no memory of their own.
    /// The bytes allocated count the work, whatever else the machine does.</summary>
    [Theory]
    [InlineData(CobolParserCore.RULE_dataDescriptionEntry, "88 CC VALUES", "1")]
    [InlineData(CobolParserCore.RULE_dataDescriptionEntry, "88 CC VALUES", "1 THRU 2")]
    [InlineData(CobolParserCore.RULE_sentence, "MOVE 1 TO", "X")]
    [InlineData(CobolParserCore.RULE_sentence, "CONTINUE", "IF X = 1 DISPLAY X END-IF")]
    public void AWalkOverAList_StandsOnTheFramesOfOneItem(int rule, string head, string item)
    {
        var tokens = new CommonTokenStream(new CobolLexer(CharStreams.fromString($"{head} {string.Concat(Enumerable.Repeat(item + " ", 4000))}")));
        tokens.Fill();
        int[] types = [.. tokens.GetTokens().Where(t => t.Channel == Lexer.DefaultTokenChannel && t.Type != TokenConstants.EOF).Select(t => t.Type)];
        var parser = CobolTokenStream.Parser(tokens, EditionInfo.Of(2023), CobolWordsMap.Empty);
        long Walked(int count)
        {
            long before = GC.GetAllocatedBytesForCurrentThread();
            var walk = new ReadingWalk(parser, CobolParserCore._ATN.ruleToStartState[rule], ParserRuleContext.EmptyContext);
            Assert.All(types.Take(count), type => Assert.True(walk.Over(type)));
            return GC.GetAllocatedBytesForCurrentThread() - before;
        }
        Walked(200);   // what the grammar's states reach is found once in a process
        var (few, many) = (Walked(200), Walked(4000));
        Assert.True(many < 3 * few, $"{many} bytes for 4000 tokens, {few} for 200");
    }
}
