// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using static WiseOwl.Cobol.Tests.Conformance.Interruption.Step;

namespace WiseOwl.Cobol.Tests.Conformance.Interruption;

/// <summary>
/// The statement forms of the matrix. Each form's step list is written from the rules its steps name and never from what a compiler does; <c>TR (n)</c> displays <c>fn</c> and returns n.
/// </summary>
internal static class StatementForms
{
    /// <summary>The handlers of the series that the standard does not allow inside an exception-checking PERFORM (§2023:14.9.20.3 SR2, §2023:14.9.27.3 SR3, §2023:14.9.6.3 SR3).</summary>
    private static readonly Handler[] s_noSeriesInPerform = [Handler.When, Handler.WhenResumes];

    /// <summary>The handlers of a statement that is executed inside a sort or merge: checking is a property of the procedure that every cell shares; a WHEN phrase contains only the statements written in its PERFORM, and a RESUME statement that leaves
    /// the procedure leaves the sort in the middle.</summary>
    private static readonly Handler[] s_insideSort = [Handler.Unchecked, Handler.UseResumesAt, Handler.When, Handler.WhenResumes];

    private static readonly OpenResult s_moveOfFrom = new(
        c => c.Point.Kind == PointKind.OutOfRange || c.Handler is Handler.UseResumesNext or Handler.UseResumesAt or Handler.When || c is { Edition: >= 2023, Handler: Handler.UseCompletes, Point.Kind: PointKind.Raises },
        "the FROM phrase is executed as a MOVE statement and a statement without the phrase, and no rule says which of the two, or whether both, a handler that leaves the statement leaves",
        ["OUT", "FS", "HS", "REC"]);

    /// <summary>The sending item differs between the cells of the overflow forms, so it is put back before it is shown.</summary>
    private static readonly (string, Action<World>) s_unstrung = ("MOVE \"ab,cd,ef\" TO U", static _ => { });

    /// <summary>Every form, in the order of the test list.</summary>
    public static readonly IReadOnlyList<StatementForm> All =
    [
        .. Moves(), .. Arithmetic(), .. SizeErrors(), .. Strings(), .. Sets(), .. Control(), .. Arguments(), .. ArgumentContents(), .. Activations(), .. Storage(), .. SequentialFiles(), .. RelativeFiles(), .. OpenAndClose(),
        .. Sorts(), .. Reports(),
    ];

    private static Step F(int position, Rule rule) => new Identify(position, Subscript: false, rule);

    private static Step Sub(int position, Rule rule) => new Identify(position, Subscript: true, rule);

    private static Step Arg(int position) => new Identify(position, Subscript: false, Rules.LeftToRight, Argument: true);

    private static Step Set(string item, string value) => new Do(w => w[item] = value);

    private static Step Num(string item, int value) => new Do(w => w.Store(item, value));

    private static Step Add(string item, int value) => new Do(w => w.Store(item, w.Number(item) + value));

    private static Step Shows(string text) => new Say(_ => text);

    private static IEnumerable<StatementForm> Moves() =>
    [
        new("MOVE", "MOVE TR(1) TO A B(TR(2)) C",
            F(1, Rules.MoveSender), Num("A", 1), Sub(2, Rules.MoveReceiver), Num("B2", 1), Num("C", 1)) { EveryEnd = true },
        new("MOVE-THREE-RECEIVERS", "MOVE 5 TO B(TR(1)) B(TR(2)) B(TR(3))",
            Sub(1, Rules.MoveReceiver), Num("B1", 5), Sub(2, Rules.MoveReceiver), Num("B2", 5), Sub(3, Rules.MoveReceiver), Num("B3", 5)),
        new("INITIALIZE", "INITIALIZE B(TR(1)) B(TR(2)) B(TR(3))",
            new Separate([Sub(1, Rules.InitializeSeries), Num("B1", 0)], Rules.InitializeResume),
            new Separate([Sub(2, Rules.InitializeSeries), Num("B2", 0)], Rules.InitializeResume),
            new Separate([Sub(3, Rules.InitializeSeries), Num("B3", 0)], Rules.InitializeResume)) { Without = s_noSeriesInPerform },
        new("ACCEPT", "ACCEPT B(TR(1)) FROM DAY-OF-WEEK", Sub(1, Rules.LeftToRight), Num("B1", 77))
        {
            // The day is 1 to 7, and no test may depend on which.
            Settle = ("IF B(1) > 0 AND B(1) < 8 MOVE 77 TO B(1) END-IF", static _ => { }),
        },
        new("DISPLAY", "DISPLAY \"d\" TR(1) TR(2) TR(3)", F(1, Rules.LeftToRight), F(2, Rules.LeftToRight), F(3, Rules.LeftToRight), Shows("d123")),
    ];

    private static IEnumerable<StatementForm> Arithmetic() =>
    [
        new("COMPUTE", "COMPUTE A B(TR(2)) C = TR(1) + 4",
            F(1, Rules.InitialEvaluation), Num("A", 5), Sub(2, Rules.ArithmeticReceiver), Num("B2", 5), Num("C", 5)),
        new("COMPUTE-SIZE-ERROR", "COMPUTE A B(TR(2)) C = TR(1) + 4 ON SIZE ERROR DISPLAY \"SE\" NOT ON SIZE ERROR DISPLAY \"NSE\" END-COMPUTE",
            F(1, Rules.InitialEvaluation), Num("A", 5), Sub(2, Rules.ArithmeticReceiver), Num("B2", 5), Num("C", 5), new NotPhrase("NSE")) { Rule = StatementRule.SizeErrorPhrase },
        new("ADD", "ADD TR(1) TO A B(TR(2)) C",
            F(1, Rules.InitialEvaluation), Add("A", 1), Sub(2, Rules.ArithmeticReceiver), Add("B2", 1), Add("C", 1)),
        new("ADD-GIVING", "ADD 1 TR(1) GIVING A B(TR(2)) C",
            F(1, Rules.InitialEvaluation), Num("A", 2), Sub(2, Rules.ArithmeticReceiver), Num("B2", 2), Num("C", 2)),
        new("ADD-CORRESPONDING", "ADD CORRESPONDING G1(TR(1)) TO G2(TR(2))",
            Sub(1, Rules.LeftToRight), Sub(2, Rules.LeftToRight), Set("G2", "101011111010")),
        new("SUBTRACT-SIZE-ERROR", "SUBTRACT TR(1) FROM A B(TR(2)) C ON SIZE ERROR DISPLAY \"SE\" NOT ON SIZE ERROR DISPLAY \"NSE\" END-SUBTRACT",
            F(1, Rules.InitialEvaluation), Add("A", -1), Sub(2, Rules.ArithmeticReceiver), Add("B2", -1), Add("C", -1), new NotPhrase("NSE")) { Rule = StatementRule.SizeErrorPhrase },
        new("MULTIPLY", "MULTIPLY TR(2) BY A B(TR(3)) C",
            F(2, Rules.InitialEvaluation), Num("A", 20), Sub(3, Rules.ArithmeticReceiver), Num("B3", 20), Num("C", 20)),
        new("DIVIDE-REMAINDER", "DIVIDE 7 BY 2 GIVING B(TR(1)) REMAINDER B(TR(2))",
            Sub(1, Rules.ArithmeticReceiver), Num("B1", 3), Sub(2, Rules.ArithmeticReceiver), Num("B2", 1)),
    ];

    private static OperationCondition ZeroDivide(string? phrase) => new("EC-SIZE-ZERO-DIVIDE", Fatal: true, Rules.ZeroDivide)
    { Effect = Rules.SizeErrorInInitialEvaluation, Phrase = phrase, PhraseRule = Rules.SizeErrorPhrase };

    /// <summary>The size error condition of the operation itself. The initial evaluation divides by <c>Z</c>, which is zero in the operation's cells.</summary>
    private static IEnumerable<StatementForm> SizeErrors()
    {
        const string phrases = " ON SIZE ERROR DISPLAY \"SE\" NOT ON SIZE ERROR DISPLAY \"NSE\"";
        const string zero = "MOVE 0 TO Z";
        return
        [
            new("COMPUTE-ZERO-DIVIDE", "COMPUTE A B(TR(2)) = 100 / Z",
                new Meets(ZeroDivide(null), static _ => { }), Num("A", 20), Sub(2, Rules.ArithmeticReceiver), Num("B2", 20)) { Provoke = zero },
            new("COMPUTE-ZERO-DIVIDE-SIZE-ERROR", $"COMPUTE A B(TR(2)) = 100 / Z{phrases} END-COMPUTE",
                new Meets(ZeroDivide("SE"), static _ => { }), Num("A", 20), Sub(2, Rules.ArithmeticReceiver), Num("B2", 20), new NotPhrase("NSE")) { Provoke = zero, Rule = StatementRule.SizeErrorPhrase },
            new("COMPUTE-ZERO-DIVIDE-ONE-RECEIVER", $"COMPUTE B(TR(2)) = 100 / Z{phrases} END-COMPUTE",
                new Meets(ZeroDivide("SE"), static _ => { }), Sub(2, Rules.ArithmeticReceiver), Num("B2", 20), new NotPhrase("NSE")) { Provoke = zero, Rule = StatementRule.SizeErrorPhrase },
            new("DIVIDE-ZERO-DIVIDE-SIZE-ERROR", $"DIVIDE 100 BY Z GIVING A B(TR(2)){phrases} END-DIVIDE",
                new Meets(ZeroDivide("SE"), static _ => { }), Num("A", 20), Sub(2, Rules.ArithmeticReceiver), Num("B2", 20), new NotPhrase("NSE")) { Provoke = zero, Rule = StatementRule.SizeErrorPhrase },
            // The value 100 fits C3 and no other receiver: each store that fails leaves its receiver, the others are made, and the phrase runs once, after the last.
            new("COMPUTE-TRUNCATION-SIZE-ERROR", $"COMPUTE A C3 B(TR(2)) = V{phrases} END-COMPUTE",
                new Provoked(
                    [Num("C3", 100), Sub(2, Rules.ArithmeticReceiver), new Meets(new("EC-SIZE-TRUNCATION", Fatal: true, Rules.SizeErrorInStore) { Phrase = "SE", PhraseRule = Rules.SizeErrorPhrase }, static _ => { })],
                    [Num("A", 50), Num("C3", 50), Sub(2, Rules.ArithmeticReceiver), Num("B2", 50), new NotPhrase("NSE")]))
            {
                Provoke = "MOVE 100 TO V", Rule = StatementRule.SizeErrorPhrase,
            },
        ];
    }

    private static IEnumerable<StatementForm> Strings()
    {
        static OperationCondition StringOverflow(string? phrase) => new("EC-OVERFLOW-STRING", Fatal: false, Rules.StringOverflow)
        { Phrase = phrase, PhraseRule = Rules.StringOverflowPhrase, EndRule = Rules.StringOverflowNotPhrase };
        static OperationCondition UnstringOverflow(string? phrase) => new("EC-OVERFLOW-UNSTRING", Fatal: false, Rules.UnstringOverflow)
        { Phrase = phrase, PhraseRule = Rules.UnstringOverflowPhrase, EndRule = Rules.UnstringOverflowNotPhrase };
        static void Strung(World w) { w["S"] = "---abcde"; w["P"] = "09"; }
        static void Unstrung(World w) { w["X1"] = "ab"; w["X2"] = "cd"; w["P"] = "07"; w["T"] = "02"; }
        const string on = " ON OVERFLOW DISPLAY \"OV\"";
        const string not = " NOT ON OVERFLOW DISPLAY \"NOV\"";
        const string unstring = "UNSTRING U DELIMITED BY \",\" INTO X(1) X(2) WITH POINTER P TALLYING IN T";
        return
        [
            new("STRING", $"STRING X(TR(1)) X(TR(2)) DELIMITED BY SIZE INTO S WITH POINTER P{on}{not} END-STRING",
                Sub(1, Rules.LeftToRight), Sub(2, Rules.LeftToRight), Set("S", "x1x2----"), Num("P", 5), new NotPhrase("NOV")),
            new("STRING-RECEIVERS", "STRING \"q\" \"z\" DELIMITED BY SIZE INTO X(TR(1)) WITH POINTER B(TR(2)) END-STRING",
                Sub(1, Rules.LeftToRight), Sub(2, Rules.LeftToRight), Set("X1", "qz"), Num("B2", 3)) { Arrange = ("MOVE 1 TO B(2)", w => w.Store("B2", 1)) },
            new("STRING-OVERFLOW-PHRASES", $"STRING \"abcdefgh\" DELIMITED BY SIZE INTO S WITH POINTER P{on}{not} END-STRING",
                new Meets(StringOverflow("OV"), Strung), Set("S", "abcdefgh"), Num("P", 9), new NotPhrase("NOV")) { Provoke = "MOVE 4 TO P" },
            new("STRING-OVERFLOW-NOT-PHRASE", $"STRING \"abcdefgh\" DELIMITED BY SIZE INTO S WITH POINTER P{not} END-STRING",
                new Meets(StringOverflow(null), Strung), Set("S", "abcdefgh"), Num("P", 9), new NotPhrase("NOV")) { Provoke = "MOVE 4 TO P" },
            new("UNSTRING", $"UNSTRING U DELIMITED BY \",\" INTO X(TR(1)) X(TR(2)) X(TR(3)) WITH POINTER P TALLYING IN T{on}{not} END-UNSTRING",
                Sub(1, Rules.LeftToRight), Sub(2, Rules.LeftToRight), Sub(3, Rules.LeftToRight),
                Set("X1", "ab"), Set("X2", "cd"), Set("X3", "ef"), Num("P", 9), Num("T", 3), new NotPhrase("NOV")),
            new("UNSTRING-DELIMITER-COUNT", "UNSTRING U DELIMITED BY \",\" INTO X(1) COUNT IN B(TR(1)) X(2) DELIMITER IN X(TR(3)) COUNT IN B(TR(2)) S END-UNSTRING",
                Sub(1, Rules.LeftToRight), Sub(3, Rules.LeftToRight), Sub(2, Rules.LeftToRight),
                Set("X1", "ab"), Num("B1", 2), Set("X2", "cd"), Set("X3", ","), Num("B2", 2), Set("S", "ef")),
            new("UNSTRING-OVERFLOW-PHRASES", $"{unstring}{on}{not} END-UNSTRING",
                new Meets(UnstringOverflow("OV"), Unstrung), Set("X1", "ab"), Set("X2", "cd"), Num("P", 9), Num("T", 2), new NotPhrase("NOV")) { Ordinary = "MOVE \"ab,cd\" TO U", Settle = s_unstrung },
            new("UNSTRING-OVERFLOW-NOT-PHRASE", $"{unstring}{not} END-UNSTRING",
                new Meets(UnstringOverflow(null), Unstrung), Set("X1", "ab"), Set("X2", "cd"), Num("P", 9), Num("T", 2), new NotPhrase("NOV")) { Ordinary = "MOVE \"ab,cd\" TO U", Settle = s_unstrung },
            new("INSPECT-TALLYING", "INSPECT U TALLYING B(TR(1)) FOR ALL \"a\" B(TR(2)) FOR ALL \"c\"",
                Sub(1, Rules.InspectIdentifiers), Sub(2, Rules.InspectIdentifiers), Num("B1", 11), Num("B2", 11)),
            new("INSPECT-REPLACING", "INSPECT U REPLACING ALL \"a\" BY Y(TR(1)) ALL \"c\" BY Y(TR(2))",
                Sub(1, Rules.InspectIdentifiers), Sub(2, Rules.InspectIdentifiers), Set("U", "pb,qd,ef")),
        ];
    }

    private static IEnumerable<StatementForm> Sets() =>
    [
        new("SET-CONDITION-NAMES", "SET CN(TR(1)) CN(TR(2)) CN(TR(3)) TO TRUE",
            new Separate([Sub(1, Rules.SetConditionSeries), new Do(w => w["FL"] = "Y" + w["FL"][1..])]),
            new Separate([Sub(2, Rules.SetConditionSeries), new Do(w => w["FL"] = w["FL"][..1] + "Y" + w["FL"][2..])]),
            new Separate([Sub(3, Rules.SetConditionSeries), new Do(w => w["FL"] = w["FL"][..2] + "Y")]))
        {
            Open = [new(c => c.Point.Kind == PointKind.OutOfRange || c.Handler is Handler.UseResumesNext or Handler.When || c is { Edition: >= 2023, Handler: Handler.UseCompletes, Point.Kind: PointKind.Raises },
                "several condition-names are as if separate SET statements were written, but the rule has no sentence, as the rules of INITIALIZE, FREE, OPEN and CLOSE have, that execution resumes at the next of them")],
        },
        new("SET-INDEX-DATA-ITEMS", "SET ID1(TR(1)) ID1(TR(2)) ID1(TR(3)) TO IX",
            Sub(1, Rules.SetReceiver), new Do(w => w["ID"] = "2" + w["ID"][1..]),
            Sub(2, Rules.SetReceiver), new Do(w => w["ID"] = w["ID"][..1] + "2" + w["ID"][2..]),
            Sub(3, Rules.SetReceiver), new Do(w => w["ID"] = w["ID"][..2] + "2")) { Arrange = ("SET IX TO 2", static _ => { }) },
    ];

    private static IEnumerable<StatementForm> Control() =>
    [
        new("IF", "IF TR(1) = 1 AND TR(2) = 2 DISPLAY \"THEN\" ELSE DISPLAY \"ELSE\" END-IF", F(1, Rules.ConnectedConditions), F(2, Rules.ConnectedConditions), Shows("THEN")),
        new("EVALUATE-SUBJECTS", "EVALUATE TR(1) ALSO TR(2) WHEN 1 ALSO 2 DISPLAY \"W12\" WHEN OTHER DISPLAY \"WO\" END-EVALUATE",
            F(1, Rules.EvaluateSubjects), F(2, Rules.EvaluateSubjects), Shows("W12")),
        new("EVALUATE-OBJECTS", "EVALUATE TRUE WHEN TR(1) = 9 DISPLAY \"W1\" WHEN TR(2) = 2 DISPLAY \"W2\" WHEN OTHER DISPLAY \"WO\" END-EVALUATE",
            F(1, Rules.EvaluateObjects), F(2, Rules.EvaluateObjects), Shows("W2")),
        new("PERFORM-VARYING", "PERFORM VARYING A FROM TR(1) BY TR(2) UNTIL A > TR(3) DISPLAY \"body\" A END-PERFORM",
            F(1, Rules.PerformAugment), Num("A", 1),
            new Until([F(3, Rules.PerformCondition)], w => w.Number("A") > 3, [new Say(w => "body" + w["A"]), F(2, Rules.PerformAugment), Add("A", 2)])),
        new("PERFORM-TIMES", "PERFORM TR(2) TIMES DISPLAY \"body\" END-PERFORM", F(2, Rules.PerformTimes), Shows("body"), Shows("body")),
        new("SEARCH", "SEARCH E AT END DISPLAY \"AE\" WHEN E(IX) = TR(2) DISPLAY \"found\" END-SEARCH",
            F(2, Rules.SearchCondition), F(2, Rules.SearchCondition), Shows("found")),   // E holds 1, 2, 3 and the search begins at the first
    ];

    /// <summary>The statements that reference a function, or a method in line, whose argument references one. A condition in the inner one, a <see cref="Arg"/>, leaves the outer one
    /// without a value; a condition the outer one propagates is one of the statement's operand.</summary>
    private static IEnumerable<StatementForm> Arguments() =>
    [
        new("MOVE-ARGUMENT", "MOVE TR(TR(1) + 1) TO A B(TR(3))", Arg(1), F(2, Rules.MoveSender), Num("A", 2), Sub(3, Rules.MoveReceiver), Num("B3", 2)),
        new("MOVE-ARGUMENT-NESTED", "MOVE TR(TR(TR(1) + 1) + 1) TO A", Arg(1), Arg(2), F(3, Rules.MoveSender), Num("A", 3)),
        new("COMPUTE-ARGUMENT-INTRINSIC", "COMPUTE A = FUNCTION ABS(TR(1)) + TR(2)", Arg(1), F(2, Rules.InitialEvaluation), Num("A", 3)),
        new("DISPLAY-ARGUMENT", "DISPLAY \"d\" TR(TR(1) + 1)", Arg(1), F(2, Rules.LeftToRight), Shows("d2")),
        new("IF-ARGUMENT", "IF TR(TR(1) + 1) = 2 AND TR(3) = 3 DISPLAY \"THEN\" ELSE DISPLAY \"ELSE\" END-IF",
            Arg(1), F(2, Rules.ConnectedConditions), F(3, Rules.ConnectedConditions), Shows("THEN")),
        new("EVALUATE-ARGUMENT", "EVALUATE TRUE WHEN TR(TR(1) + 1) = 2 DISPLAY \"W1\" WHEN OTHER DISPLAY \"WO\" END-EVALUATE", Arg(1), F(2, Rules.EvaluateObjects), Shows("W1")),
        new("PERFORM-UNTIL-ARGUMENT", "PERFORM UNTIL TR(TR(1) + 1) > A DISPLAY \"body\" MOVE 1 TO A END-PERFORM",
            new Until([Arg(1), F(2, Rules.PerformCondition)], w => w.Number("A") < 2, [Shows("body"), Num("A", 1)])),
        new("INVOKE-IN-LINE", "MOVE CLS :: \"N\" (TR(1)) TO A", Arg(1), Shows("in-N1"), Num("A", 1)),
    ];

    /// <summary>An argument whose own content meets the condition: <c>BN</c> is the byte of a character that has none in the operation's cells, and 2 in the others. No function is in the
    /// argument, so the run time alone knows the condition.</summary>
    private static IEnumerable<StatementForm> ArgumentContents()
    {
        static Step Content(StatementRule own) => new Meets(new("EC-DATA-CONVERSION", Fatal: false, Rules.DataConversion) { Own = own }, static _ => { });
        Step content = Content(StatementRule.Argument);
        const string provoke = "MOVE \"€\" TO BX";
        return
        [
            new("MOVE-CONTENT-ARGUMENT", "MOVE TR(BN + 1) TO A B(TR(1))", content, F(3, Rules.MoveSender), Num("A", 3), Sub(1, Rules.MoveReceiver), Num("B1", 3)) { Provoke = provoke },
            new("COMPUTE-CONTENT-ARGUMENT-INTRINSIC", "COMPUTE A = FUNCTION ABS(BN) + TR(1)", content, F(1, Rules.InitialEvaluation), Num("A", 3)) { Provoke = provoke },
            new("COMPUTE-CONTENT-ARGUMENT-SIZE-ERROR", "COMPUTE A = FUNCTION ABS(BN) + 1 ON SIZE ERROR DISPLAY \"SE\" NOT ON SIZE ERROR DISPLAY \"NSE\" END-COMPUTE",
                content, Num("A", 3), new NotPhrase("NSE")) { Provoke = provoke, Rule = StatementRule.SizeErrorPhrase },
            new("STRING-CONTENT-ARGUMENT", "STRING \"s\" FUNCTION CHAR(BN + 64) DELIMITED BY SIZE INTO S ON OVERFLOW DISPLAY \"OV\" NOT ON OVERFLOW DISPLAY \"NOV\" END-STRING",
                content, Set("S", "sA------"), new NotPhrase("NOV")) { Provoke = provoke },
            new("DISPLAY-CONTENT-ARGUMENT", "DISPLAY \"d\" FUNCTION CHAR(BN + 64)", content, Shows("dA")) { Provoke = provoke },
            new("IF-CONTENT-ARGUMENT", "IF FUNCTION ABS(BN) = 2 DISPLAY \"THEN\" ELSE DISPLAY \"ELSE\" END-IF", content, Shows("THEN")) { Provoke = provoke },
            new("EVALUATE-CONTENT-ARGUMENT", "EVALUATE FUNCTION ABS(BN) WHEN 2 DISPLAY \"W2\" WHEN OTHER DISPLAY \"WO\" END-EVALUATE", content, Shows("W2")) { Provoke = provoke },
            new("PERFORM-UNTIL-CONTENT-ARGUMENT", "PERFORM UNTIL FUNCTION ABS(BN) > A DISPLAY \"body\" MOVE 1 TO A END-PERFORM",
                new Until([content], w => w.Number("A") < 2, [Shows("body"), Num("A", 1)])) { Provoke = provoke },
            new("INVOKE-IN-LINE-CONTENT", "MOVE CLS :: \"N\" (BN + 1) TO A", content, Shows("in-N3"), Num("A", 3)) { Provoke = provoke },
            new("CALL-CONTENT", "CALL \"SUBP\" USING BY CONTENT E(BN) BY REFERENCE B(TR(2)) NOT ON EXCEPTION DISPLAY \"NOE\" END-CALL",
                Content(StatementRule.Call), Sub(2, Rules.CallArguments), Shows("in-SUBP2"), Add("B2", 1), new NotPhrase("NOE")) { Rule = StatementRule.Call, Provoke = provoke },
            new("INVOKE-CONTENT", "INVOKE CLS \"M\" USING E(BN) B(TR(2))",
                Content(StatementRule.Invoke), Sub(2, Rules.InvokeArguments), Shows("in-M2"), Add("B2", 1)) { Rule = StatementRule.Invoke, Provoke = provoke },
        ];
    }

    private static IEnumerable<StatementForm> Activations()
    {
        static OperationCondition NotFound(string? phrase) => new("EC-PROGRAM-NOT-FOUND", Fatal: true, Rules.ProgramNotFound) { Phrase = phrase, PhraseRule = Rules.CallExceptionPhrase };
        const string nope = "MOVE \"NOPE\" TO PN";
        return
        [
            new("CALL", "CALL \"SUBP\" USING BY CONTENT E(TR(1)) BY REFERENCE B(TR(2)) ON EXCEPTION DISPLAY \"OE\" NOT ON EXCEPTION DISPLAY \"NOE\" END-CALL",
                Sub(1, Rules.CallArguments), Sub(2, Rules.CallArguments), Shows("in-SUBP1"), Add("B2", 1), new NotPhrase("NOE")) { Rule = StatementRule.Call },
            new("CALL-NOT-FOUND-PHRASES", "CALL PN USING BY CONTENT E(TR(1)) BY REFERENCE B(TR(2)) ON EXCEPTION DISPLAY \"OE\" NOT ON EXCEPTION DISPLAY \"NOE\" END-CALL",
                Sub(1, Rules.CallArguments), Sub(2, Rules.CallArguments), new Meets(NotFound("OE"), static _ => { }), Shows("in-SUBP1"), Add("B2", 1), new NotPhrase("NOE"))
            { Rule = StatementRule.Call, Provoke = nope },
            new("CALL-NOT-FOUND-NOT-PHRASE", "CALL PN USING BY CONTENT E(TR(1)) BY REFERENCE B(TR(2)) NOT ON EXCEPTION DISPLAY \"NOE\" END-CALL",
                Sub(1, Rules.CallArguments), Sub(2, Rules.CallArguments), new Meets(NotFound(null), static _ => { }), Shows("in-SUBP1"), Add("B2", 1), new NotPhrase("NOE"))
            { Rule = StatementRule.Call, Provoke = nope },
            new("INVOKE", "INVOKE CLS \"M\" USING E(TR(1)) B(TR(2))",
                Sub(1, Rules.InvokeArguments), Sub(2, Rules.InvokeArguments), Shows("in-M1"), Add("B2", 1)) { Rule = StatementRule.Invoke },
        ];
    }

    private static IEnumerable<StatementForm> Storage()
    {
        static Step Pointer(int n, string state) => new Do(w => w["Q"] = w["Q"].Remove(n - 1, 1).Insert(n - 1, state));
        return
        [
            new("ALLOCATE", "ALLOCATE TR(1) CHARACTERS RETURNING PT(TR(2))", F(1, Rules.LeftToRight), Sub(2, Rules.LeftToRight), Pointer(2, "S")),
            new("FREE", "FREE PT(TR(1)) PT(TR(2)) PT(TR(3))",
                new Separate([Sub(1, Rules.FreeSeries), Pointer(1, "N")], Rules.FreeResume),
                new Separate([Sub(2, Rules.FreeSeries), Pointer(2, "N")], Rules.FreeResume),
                new Separate([Sub(3, Rules.FreeSeries), Pointer(3, "N")], Rules.FreeResume))
            {
                Arrange = ("ALLOCATE 4 CHARACTERS RETURNING PT(1) ALLOCATE 4 CHARACTERS RETURNING PT(2) ALLOCATE 4 CHARACTERS RETURNING PT(3)", w => w["Q"] = "SSS"),
                Open = [new(c => c is { Edition: >= 2023, Handler: Handler.None },
                    "the FREE statement's rule sends a nonfatal condition to the next implicit FREE statement after any applicable exception processing statements, and does not say so of a condition that none applies to", ["Q"])],
            },
        ];
    }

    private static IEnumerable<StatementForm> SequentialFiles()
    {
        static OperationCondition AtEnd(string? phrase) => new("EC-I-O-AT-END", Fatal: false, Rules.AtEnd)
        { Effect = Rules.InputOutputStatus, Phrase = phrase, PhraseRule = Rules.AtEndPhrase, EndRule = Rules.AtEndNoPhrase };
        static void Ended(World w) => w["FS"] = "10";
        static void Read(World w) { w["FS"] = "00"; w["REC"] = "r1"; }
        const string open = "OPEN INPUT F MOVE \"zz\" TO FS";
        (string, Action<World>) zz = ("", w => w["FS"] = "zz");
        (string, Action<World>) settled = ("MOVE FS TO SS MOVE REC TO SR CLOSE F", static _ => { });
        OpenResult area = new(c => c.Point.Kind == PointKind.Operation, "the content of the record area is undefined after an unsuccessful READ", ["REC"]);
        return
        [
            new("READ-INTO", "READ F INTO X(TR(2)) AT END DISPLAY \"AE \" FS NOT AT END DISPLAY \"NAE \" FS END-READ",
                new Meets(AtEnd("AE 10"), Ended), new Do(Read), Sub(2, Rules.IntoItem), Set("X2", "r1"), new NotPhrase("NAE 00"))
            { Arrange = zz, Ordinary = $"PERFORM MAKE-F {open}", Provoke = $"PERFORM MAKE-EMPTY {open}", Settle = settled, Open = [area] },
            new("READ-AT-END-NOT-PHRASE", "READ F NOT AT END DISPLAY \"NAE \" FS END-READ",
                new Meets(AtEnd(null), Ended), new Do(Read), new NotPhrase("NAE 00"))
            { Arrange = zz, Ordinary = $"PERFORM MAKE-F {open}", Provoke = $"PERFORM MAKE-EMPTY {open}", Settle = settled, Open = [area] },
            new("WRITE-FROM", "WRITE REC FROM X(TR(2))", Sub(2, Rules.WriteFrom), new Do(w => { w["FS"] = "00"; w["OUT"] = "x2"; }))
            { Arrange = ("OPEN OUTPUT F MOVE \"q0\" TO REC MOVE \"zz\" TO FS", w => w["FS"] = "zz"), Settle = ("MOVE FS TO SS CLOSE F PERFORM LIST-F", static _ => { }), Open = [s_moveOfFrom] },
            new("REWRITE-FROM", "REWRITE REC FROM X(TR(2))", Sub(2, Rules.RewriteFrom), new Do(w => { w["FS"] = "00"; w["OUT"] = "x2r2"; }))
            {
                Arrange = ("PERFORM MAKE-F OPEN I-O F READ F END-READ MOVE \"zz\" TO FS", w => { w["FS"] = "zz"; w["OUT"] = "r1r2"; }),
                Settle = ("MOVE FS TO SS CLOSE F PERFORM LIST-F", static _ => { }), Open = [s_moveOfFrom],
            },
        ];
    }

    /// <summary>The statements that can meet the invalid key condition, each with both phrases and with the NOT phrase alone. The statement displays the I-O status in its phrases.</summary>
    private static IEnumerable<StatementForm> RelativeFiles()
    {
        (string Verb, string Statement, string Ordinary, string Provoke, string Status, Rule Rule, string Content)[] verbs =
        [
            ("DELETE", "DELETE RELF RECORD", "MOVE 1 TO RELK", "MOVE 7 TO RELK", "23", Rules.RecordNotFound, "r2"),
            ("READ", "READ RELF", "MOVE 2 TO RELK", "MOVE 7 TO RELK", "23", Rules.RecordNotFound, "r1r2"),
            ("REWRITE", "REWRITE RELREC", "MOVE 1 TO RELK MOVE \"w1\" TO RELREC", "MOVE 7 TO RELK MOVE \"w1\" TO RELREC", "23", Rules.RecordNotFound, "w1r2"),
            ("START", "START RELF KEY IS EQUAL TO RELK", "MOVE 2 TO RELK", "MOVE 7 TO RELK", "23", Rules.StartNotSatisfied, "r1r2"),
            ("WRITE", "WRITE RELREC", "MOVE 3 TO RELK MOVE \"w3\" TO RELREC", "MOVE 1 TO RELK MOVE \"w3\" TO RELREC", "22", Rules.DuplicateKey, "r1r2w3"),
        ];
        foreach (var v in verbs)
            foreach (bool phrase in (bool[])[true, false])
            {
                OperationCondition invalid = new("EC-I-O-INVALID-KEY", Fatal: false, v.Rule)
                { Effect = Rules.InputOutputStatus, Phrase = phrase ? $"IK {v.Status}" : null, PhraseRule = Rules.InvalidKeyPhrase, EndRule = Rules.InvalidKeyNoPhrase };
                yield return new($"{v.Verb}-INVALID-KEY-{(phrase ? "PHRASES" : "NOT-PHRASE")}",
                    $"{v.Statement}{(phrase ? " INVALID KEY DISPLAY \"IK \" FS" : "")} NOT INVALID KEY DISPLAY \"NIK \" FS END-{v.Verb}",
                    new Meets(invalid, w => w["FS"] = v.Status), new Do(w => { w["FS"] = "00"; w["OUT"] = v.Content; }), new NotPhrase("NIK 00"))
                {
                    Arrange = ("PERFORM MAKE-R OPEN I-O RELF MOVE \"zz\" TO FS", w => { w["FS"] = "zz"; w["OUT"] = "r1r2"; }),
                    Ordinary = v.Ordinary, Provoke = v.Provoke, Settle = ("MOVE FS TO SS CLOSE RELF PERFORM LIST-R", static _ => { }),
                };
            }
    }

    /// <summary>The series of OPEN and CLOSE. What follows a fatal I-O status after a procedure that completes normally is the implementor's, so only a RESUME statement is a cell.</summary>
    private static IEnumerable<StatementForm> OpenAndClose()
    {
        static Step Done(string item) => Set(item, "00");
        return
        [
            new("OPEN-SERIES", "OPEN INPUT F M G",
                new Separate([Done("FS")], Rules.OpenResume),
                new Separate([new Meets(new("EC-I-O-PERMANENT-ERROR", Fatal: true, Rules.FileNotPresent) { Effect = Rules.InputOutputStatus }, w => w["MS"] = "35"), Done("MS")], Rules.OpenResume),
                new Separate([Done("GS")], Rules.OpenResume))
            {
                Without = s_noSeriesInPerform,
                Arrange = ("PERFORM MAKE-F PERFORM MAKE-G PERFORM MAKE-M MOVE \"zz\" TO FS GS MS", w => { w["FS"] = w["GS"] = w["MS"] = "zz"; }),
                Provoke = "MOVE \"nofile.dat\" TO MN", Settle = ("MOVE FS TO SS MOVE GS TO SG MOVE MS TO SM CLOSE F CLOSE G CLOSE M", static _ => { }),
            },
            new("CLOSE-SERIES", "CLOSE F M G",
                new Separate([Done("FS")], Rules.CloseResume),
                new Separate([new Meets(new("EC-I-O-LOGIC-ERROR", Fatal: true, Rules.CloseNotOpen) { Effect = Rules.InputOutputStatus }, w => w["MS"] = "42"), Done("MS")], Rules.CloseResume),
                new Separate([Done("GS")], Rules.CloseResume))
            {
                Without = s_noSeriesInPerform,
                Arrange = ("OPEN OUTPUT F OPEN OUTPUT G OPEN OUTPUT M", w => { w["FS"] = w["GS"] = w["MS"] = "zz"; }),
                Ordinary = "MOVE \"zz\" TO FS GS MS", Provoke = "CLOSE M MOVE \"zz\" TO FS GS MS",
                Settle = ("MOVE FS TO SS MOVE GS TO SG MOVE MS TO SM CLOSE F CLOSE G CLOSE M", static _ => { }),
            },
        ];
    }

    private static IEnumerable<StatementForm> Sorts()
    {
        Step[] Returned(string first, string second) =>
        [
            new Separate([Sub(1, Rules.ReturnIntoItem), Set("X1", first), new NotPhrase("NAE")]), Shows("out"), Shows("NAE"), Set("OUT", second),
        ];
        return
        [
            // The rightmost subscript of the table a SORT names stands for all of it.
            new("SORT-TABLE", "SORT CE(TR(2) ALL) ON ASCENDING KEY CE", Sub(2, Rules.LeftToRight), Set("R2", "123")),
            new("SORT-RELEASE-FROM", "SORT SF ON ASCENDING KEY SREC INPUT PROCEDURE IS IN-FROM OUTPUT PROCEDURE IS OUT-LIST",
                new Separate([Sub(1, Rules.ReleaseFrom), Set("OUT", "x1")]), Shows("in")) { Rule = StatementRule.Sort, Without = s_insideSort, Open = [s_moveOfFrom] },
            new("SORT-RETURN-INTO", "SORT SF ON ASCENDING KEY SREC INPUT PROCEDURE IS IN-PLAIN OUTPUT PROCEDURE IS OUT-INTO", Returned("s1", "s2")) { Rule = StatementRule.Sort, Without = s_insideSort },
            new("MERGE-RETURN-INTO", "MERGE MF ON ASCENDING KEY TREC USING F G OUTPUT PROCEDURE IS OUT-MERGED", Returned("g1", "r1"))
            {
                Without = s_insideSort, Arrange = ("PERFORM MAKE-F PERFORM MAKE-G MOVE \"--\" TO FS GS", static _ => { }),
                Open = [new(_ => true, "the status the implicit CLOSE and READ statements of a MERGE leave is not the cell's question", ["FS", "GS", "HS"])],
            },
        ];
    }

    private static IEnumerable<StatementForm> Reports()
    {
        static OpenResult[] Open(string verb) =>
        [
            new(c => c.Point.Kind == PointKind.Raises && c.Handler is Handler.UseResumesNext or Handler.When,
                $"the {verb} statement's rule goes on with the next report item after a nonfatal condition, and the rules of RESUME and of a WHEN phrase leave the statement"),
            new(_ => true, "whether the line of an interrupted item is presented is not said", ["LC"]),
        ];
        // The function whose argument meets the condition has no value, so its item is not presented. Of one that meets a condition itself the value stands, and whether the item is presented is not said.
        static OpenResult Value(int position, string item) => new(c => c.Point == new Point(PointKind.Raises, position), "whether an item is presented whose operand's function met the condition is not said", [item]);
        const string count = "MOVE LINE-COUNTER OF RS TO LC MOVE CNT TO C TERMINATE RS CLOSE RSF";
        (string, Action<World>) sum = ("OPEN OUTPUT RSF INITIATE RS", static w => w["C"] = "00");
        return
        [
            new("GENERATE-ARGUMENTS", "GENERATE DTS",
                new ReportItem([Arg(1), F(2, Rules.PresentWhen), Add("LC", 1)]), Add("LC", 1), new ReportItem([Arg(3), F(4, Rules.LeftToRight)]), new ReportItem([F(5, Rules.LeftToRight)]))
            {
                Rule = StatementRule.Generate, Open = [Open("GENERATE")[0], Value(2, "LC")], Arrange = sum, Settle = (count, static _ => { }),
            },
            new("GENERATE-SUM-ARGUMENT", "GENERATE DTT",
                new ReportItem([Arg(1), F(2, Rules.SumAddends), Add("C", 2)]), Add("C", 10), Add("LC", 1))
            {
                Rule = StatementRule.Generate, Open = [Open("GENERATE")[0], Value(2, "C")], Arrange = sum, Settle = (count, static _ => { }),
            },
            new("GENERATE", "GENERATE DTL", new ReportItem([Sub(1, Rules.LeftToRight)]), new ReportItem([Sub(2, Rules.LeftToRight)]))
            {
                Rule = StatementRule.Generate, Open = Open("GENERATE"), Arrange = ("OPEN OUTPUT RPF INITIATE RP", static _ => { }), Settle = ("TERMINATE RP CLOSE RPF", static _ => { }),
            },
            new("TERMINATE", "TERMINATE RQ", new ReportItem([Sub(1, Rules.LeftToRight)]), new ReportItem([Sub(2, Rules.LeftToRight)]))
            {
                Rule = StatementRule.Terminate, Open = Open("TERMINATE"), Arrange = ("OPEN OUTPUT RQF INITIATE RQ GENERATE DTQ", static _ => { }), Settle = ("CLOSE RQF", static _ => { }),
            },
        ];
    }
}
