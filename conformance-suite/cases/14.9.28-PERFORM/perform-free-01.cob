*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3961-varying-by-all-zero-expression
*> rules: [FMT-14.9.28.2]
*> portable: unverified
*>---
      *> kb/Work PB3961 - the 14.9.28.2 varying-phrase prints BY { identifier-4
      *> | literal-2 }; ALL ZERO + 1 is an arithmetic expression whose first
      *> operand is the figurative ZERO with its optional word ALL (8.3.3.6.2
      *> Format 1). The refusal quotes the operand as written: it used to
      *> print 'ALL0+1' (the rewritten token's text, no separators). Fails if
      *> the message spells anything but the source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3961ZV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING X FROM 1 BY ALL ZERO + 1 UNTIL X > 2
               DISPLAY X
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb3961-varying-by-zero-expression
*> rules: [FMT-14.9.28.2]
*> portable: unverified
*>---
      *> kb/Work PB3961 - the 14.9.28.2 varying-phrase prints a BRACE GROUP in
      *> each operand slot: BY { identifier-4 | literal-2 }. An arithmetic
      *> expression is not one of them, and ZERO + 1 is one. The refusal
      *> quotes the operand AS THE PROGRAMMER WROTE IT: the token rewriter
      *> gives the ZERO the text "0" (it is the numeric zero there), and the
      *> message used to print '0+1'. Fails if the message spells the
      *> rewritten token instead of the source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3961YV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING X FROM 1 BY ZERO + 1 UNTIL X > 2
               DISPLAY X
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb431-format3-control-phrase
*> rules: [FMT-14.9.28.2]
*> portable: unverified
*>---
      *> kb/Work PB431 — ISO §2023:14.9.28.2 Format 3 (exception-checking PERFORM) prints NO loop-control phrase:
      *> its head is [ WITH LOCATION ] and nothing else, followed by imperative-statement-1 and the WHEN
      *> phrases (rendered from the printed page 682 / PDF 712). Formats 2 and 3 share one grammar
      *> alternative here, so a times-phrase can be written before the WHEN — and the Format-3 binder never
      *> asked for a control phrase, so EVERY one written was dropped and the body ran exactly ONCE.
      *> reject-at names 2023 alone because Format 3 itself is COBOL-2023: below it the WHEN phrase is
      *> refused first by the introduction gate (COBOL0900), which is a different diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB431NEGF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM 3 TIMES
               ADD 1 TO X
             WHEN EC-ALL
               DISPLAY "CAUGHT"
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb431-inline-head-two-control-phrases
*> rules: [FMT-14.9.28.2]
*> portable: unverified
*>---
      *> kb/Work PB431 — ISO §2023:14.9.28.2 Format 2 prints ONE pair of square brackets over three STACKED
      *> alternatives: PERFORM [ times-phrase | until-phrase | varying-phrase ] imperative-statement-1
      *> END-PERFORM. At most one loop-control phrase may be written (rendered from the printed page 682 /
      *> PDF 712). This program writes two, and used to COMPILE AND RUN with the UNTIL silently deleted from
      *> the bound tree — X ended at 0003, and no diagnostic was issued at any --std.
      *> Refused at every edition: the format did not change shape across 1985/2002/2014/2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB431NEGTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM 3 TIMES UNTIL X > 100
               ADD 1 TO X
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb432-varying-operand-expression
*> rules: [FMT-14.9.28.2]
*> portable: unverified
*>---
      *> kb/Work PB432 — the §2023:14.9.28.2 varying-phrase prints a BRACE GROUP in each operand slot:
      *> FROM { identifier-3 | index-name-2 | literal-1 }, BY { identifier-4 | literal-2 } (rendered from the
      *> printed page 683 / PDF 713). An arithmetic expression is not one of them. Both slots used to be typed
      *> `arithmeticExpression`, so this program compiled and ran at every --std with no diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB432NEGEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 2.
       01 B PIC 9(4) VALUE 3.
       01 I PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING I FROM A + B BY B * 2 UNTIL I > 20
               CONTINUE
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb442_f3_when_activation_scope
*> rules: [GR-14.9.28.4-1, GR-14.9.28.4-17]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB442 - the scope of an exception-checking PERFORM's WHEN phrase: DYNAMIC within the
      *> activation, and bounded by it (docs/CONFORMANCE.md §3 D-F3S).
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.28.4 GR17 - "If during the execution of imperative-statement-1 an exception condition
      *>    associated with a WHEN phrase is raised", imperative-statement-2 is executed; GR1 puts every
      *>    statement executed as a result of a transfer of control in the range of the PERFORM (Q1).
      *>  14.9.28.4 GR20 - a nonfatal condition continues "with an implicit CONTINUE statement immediately
      *>    following the statement in imperative-statement-1 in which the exception condition occurred":
      *>    in Q1 the RAISE in Q1-SUB (the statement that raised it, as 14.9.33.4 GR2 a) 1. says for RESUME
      *>    NEXT STATEMENT), so Q1-SUB-AFTER follows Q1-WHEN; in Q3 the CALL statement.
      *>  14.6.13.1.1 - an exception status indicator "exists for each function, method, or program", so a
      *>    condition raised in the CALLED program is processed there (14.6.13.1.4: no conditional phrase,
      *>    no PERFORM of ITS OWN whose imperative-statement-1 is executing, no USE statement, so 4)
      *>    execution continues). The caller's WHEN never runs for it (Q2), even though the callee holds an
      *>    exception-checking PERFORM of its own.
      *>  14.9.18.4 GR1 b) - GOBACK ... RAISING raises the condition "in the activating runtime element if
      *>    checking for that exception condition is enabled in the activating runtime element" - here by
      *>    GR14's implicit TURN and the leading >>TURN - at the CALL statement (14.9.33.4 GR2 a) 2.), which
      *>    is in imperative-statement-1, so the caller's WHEN runs (Q3). EC-USER conditions are nonfatal
      *>    (14.6.13.1.1), so execution continues after the CALL.
      *>
      *> WHY EACH LEG CAN FAIL: Q1 fails if the WHEN reached only statements written inside the PERFORM; Q2
      *> fails if the caller's WHEN runs inside the callee (it did, before kb/Work PB442, whenever the
      *> callee contained an exception-checking PERFORM); Q3 fails if propagation skipped the activator's
      *> WHEN or resumed anywhere but after the CALL.
      *>
      *> EDITIONS: 2023 only - the exception-checking PERFORM is a 2023 facility; the edition gate is
      *> negative/pb441-f3-perform-below-2023.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB442MAIN.
       PROCEDURE DIVISION.
       M-Q1.
           PERFORM
               DISPLAY "Q1-HEAD"
               PERFORM Q1-SUB
               DISPLAY "Q1-TAIL"
           WHEN EC-USER-PBFOURA
               DISPLAY "Q1-WHEN"
           END-PERFORM.
       M-Q2.
           PERFORM
               CALL "PB442CEE"
               DISPLAY "Q2-AFTER-CALL"
           WHEN EC-USER-PBFOURA
               DISPLAY "Q2-WHEN-WRONG"
           END-PERFORM.
       M-Q3.
           PERFORM
               CALL "PB442RSE"
               DISPLAY "Q3-AFTER-CALL"
           WHEN EC-USER-PBFOURA
               DISPLAY "Q3-WHEN"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
       Q1-SUB.
           DISPLAY "Q1-SUB"
           RAISE EXCEPTION EC-USER-PBFOURA
           DISPLAY "Q1-SUB-AFTER".
       END PROGRAM PB442MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB442CEE.
       PROCEDURE DIVISION.
       C-MAIN.
           DISPLAY "CEE-RAISE"
           RAISE EXCEPTION EC-USER-PBFOURA
           DISPLAY "CEE-AFTER"
           PERFORM
               DISPLAY "CEE-F3"
           WHEN EC-USER-PBFOURB
               DISPLAY "CEE-WHEN"
           END-PERFORM
           GOBACK.
       END PROGRAM PB442CEE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB442RSE.
       PROCEDURE DIVISION RAISING EC-USER-PBFOURA.
       R-MAIN.
           DISPLAY "RSE-IN"
           GOBACK RAISING EXCEPTION EC-USER-PBFOURA.
       END PROGRAM PB442RSE.
*>--- test
*> id: perform_until_exit
*> rules: [GR-14.9.28.4-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> PERFORM … UNTIL EXIT (ISO §2023:14.9.28.4 GR11, COBOL-2023): an unconditional infinite loop. The inline loop is
      *> escaped by EXIT PERFORM (NOTE 4). Iterates ADD/DISPLAY until WS-N = 3, then EXIT PERFORM → falls to DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNTILEXIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM UNTIL EXIT
               ADD 1 TO WS-N
               DISPLAY WS-N
               IF WS-N = 3
                   EXIT PERFORM
               END-IF
           END-PERFORM
           DISPLAY "DONE"
           GOBACK.
END PROGRAM UNTILEXIT.
*>--- test
*> id: pb2282-perform-varying-by-omitted-below-2002
*> rules: [GR-14.9.28.4-12]
*> portable: unverified
*>---
      *> kb/Work PB2282 - COBOL-85's PERFORM writes BY in its VARYING phrase and in every AFTER phrase; the
      *> omission ISO §2023:14.9.28.4 GR12 permits ("For any BY phrase that is omitted, the augment value is 1") is a
      *> later form, stated in the 2002 text (VCR row 7.42 records the derived 1985 edge). The VARYING phrase writes
      *> BY and only the AFTER phrase omits it, which is where the gate reports (the constructs.json row's own
      *> source witnesses the VARYING site).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2282N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 M PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SHOW-PARA VARYING N FROM 1 BY 1 UNTIL N > 2
               AFTER M FROM 1 UNTIL M > 2
           STOP RUN.
       SHOW-PARA.
           DISPLAY N " " M.
*>--- test
*> id: pb2282_perform_varying_by_omitted
*> rules: [GR-14.9.28.4-12]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2282 - a PERFORM VARYING phrase and an AFTER phrase with their BY phrases omitted, at the
      *> introducing edition COBOL-2002 (VCR row 7.42; constructs.json perform-varying-by-omitted-2002; below
      *> 2002 it is COBOL0900, negative pb2282-perform-varying-by-omitted-below-2002).
      *>   cite.py --check 14.9.28.4 "For any BY phrase that is omitted, the augment value is 1" -> OK §2023:14.9.28.4 GR12
      *>   cite.py --check 14.9.28.4 "the induction variable is incremented by the augment value, and condition-1
      *>     is evaluated again" -> OK §2023:14.9.28.4 GR13d
      *>   cite.py --check 14.9.28.4 "the induction variable associated with the current condition is set to its
      *>     initialization value" -> OK §2023:14.9.28.4 GR13
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES:
      *>   N=1 N=2 N=3   the inline VARYING has no BY, so N is augmented by 1 (GR12) until N > 3.
      *>   END1 N=4      13) d): condition-1 is tested after each augment; N = 4 makes it true and ends the loop.
      *>   1 7 / 1 8 / 3 7 / 3 8
      *>                 the out-of-line PERFORM: N BY 2, the AFTER phrase M FROM 7 with no BY (augment 1).
      *>   END2 N=5 M=7  13) e): when M > 8 is true, M is set to its initialization value 7 and N is augmented
      *>                 to 5, which makes N > 3 true and ends the PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2282S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 M PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING N FROM 1 UNTIL N > 3
               DISPLAY "N=" N
           END-PERFORM
           DISPLAY "END1 N=" N
           PERFORM SHOW-PARA VARYING N FROM 1 BY 2 UNTIL N > 3
               AFTER M FROM 7 UNTIL M > 8
           DISPLAY "END2 N=" N " M=" M
           GOBACK.
       SHOW-PARA.
           DISPLAY N " " M.
END PROGRAM PB2282S.
*>--- test
*> id: pb437_varying_operand_windows
*> rules: [GR-14.9.28.4-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB437 — the §2023:14.9.28.4 GR12 evaluation WINDOW of a varying-phrase operand, proved by
      *> CARDINALITY: "Item identification for identifier-3, identifier-4, identifier-6, identifier-7,
      *> index-name-2, and index-name-4 is done each time the content of the data item referenced by the
      *> identifier or the index referenced by the index-name is used in a SETTING or AUGMENTING operation."
      *> Each operand below carries a FUNCTION reference in its SUBSCRIPT (§2023:15.4 — the temporary store is a
      *> pre-op registered exactly like a user-function activation), so an operand read once per STATEMENT and
      *> one read once per OPERATION give DIFFERENT answers, which is what makes this a test.
      *>
      *> Both statements were REJECTED outright before PB437 (COBOL1509), in slots the compiler accepted one
      *> operand position over.
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULES AND NOT FROM A RUN. W-E holds 1,2,3,4,5.
      *>
      *> LEG 1 — the BY operand, per AUGMENT. K starts at 1 and the body adds 1 to it; GR13's closing paragraph
      *>   gives that change immediate effect, and GR12 re-identifies the BY operand at every augment.
      *>     I=1 (GR13 a)   test 1>6 false  body: N=1, K=2   augment BY W-E(2)=2  -> I=3
      *>     test 3>6 false  body: N=2, K=3  augment BY W-E(3)=3  -> I=6
      *>     test 6>6 false  body: N=3, K=4  augment BY W-E(4)=4  -> I=10
      *>     test 10>6 TRUE -> N=0003, and I holds 0010 (captured into I1 before LEG 2 reuses I).
      *>   A once-per-statement read would hold BY at W-E(1)=1 forever and give N=0006.
      *>
      *> LEG 2 — an AFTER level's FROM operand, per outer AUGMENT. GR13 e) 2's TRUE arm re-initializes the inner
      *>   variable from its FROM operand a. BEFORE b./c. augment the outer one, so the reset reads the
      *>   PRE-augment I (GR12 re-identifies the FROM operand at every setting operation).
      *>     GR13 a): I=1, J=W-E(1)=1
      *>     I=1: J=1,2,3 -> M=3;  reset J=W-E(1)=1;  I=2
      *>     I=2: J=1,2,3 -> M=6;  reset J=W-E(2)=2;  I=3
      *>     I=3: J=2,3   -> M=8;  reset J=W-E(3)=3;  I=4
      *>     test 4>3 TRUE -> M=0008.
      *>   A once-per-statement read would hold the AFTER FROM at W-E(1)=1 and give M=0009.
      *>
      *>   N=0003 I=0010 M=0008
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB437WINDOWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
          05 W-E PIC 9(2) OCCURS 5 TIMES.
       01 K PIC 9(2) VALUE 1.
       01 I PIC 9(4).
       01 I1 PIC 9(4).
       01 J PIC 9(4).
       01 N PIC 9(4) VALUE 0.
       01 M PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO W-E (1).
           MOVE 2 TO W-E (2).
           MOVE 3 TO W-E (3).
           MOVE 4 TO W-E (4).
           MOVE 5 TO W-E (5).
           PERFORM VARYING I FROM 1 BY W-E (FUNCTION INTEGER(K)) UNTIL I > 6
               ADD 1 TO N
               ADD 1 TO K
           END-PERFORM.
           MOVE I TO I1.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
                   AFTER J FROM W-E (FUNCTION INTEGER(I)) BY 1 UNTIL J > 3
               ADD 1 TO M
           END-PERFORM.
           DISPLAY "N=" N " I=" I1 " M=" M.
           GOBACK.
END PROGRAM PB437WINDOWS.
*>--- test
*> id: pb1066-perform-when-define-below-2023
*> rules: [GR-14.9.28.4-14]
*> portable: unverified
*>---
      *> kb/Work PB1066 - the negative half of
      *> conformance:cases/14.9.28-PERFORM/pb1066_gr14_implicit_pop_all_define. The implicit
      *> PUSH ALL / POP ALL of ISO 14.9.28.4 GR14 belongs to the exception-
      *> checking (Format 3) PERFORM, which is new in COBOL-2023, so below
      *> 2023 the PERFORM ... WHEN statement that brackets the >>DEFINE is
      *> rejected (COBOL0900, the edition gate); at 85 the >>DEFINE
      *> directive itself is also unintroduced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1066N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(3).
       PROCEDURE DIVISION.
           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
       >>DEFINE ZZ AS 1
               DISPLAY "H1"
           END-PERFORM
       >>IF ZZ IS DEFINED
           DISPLAY "ZZ-DEFINED"
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1066_gr14_implicit_pop_all_define
*> rules: [GR-14.9.28.4-14]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1066 - the implicit PUSH ALL / POP ALL that 14.9.28.4 GR14
      *> places around an exception-checking PERFORM's handlers also saves
      *> and restores the compilation-variable table. Before PB1066 the two
      *> implicit ops reached only the directive states held after the
      *> parse, so a >>DEFINE written in a WHEN phrase outlived END-PERFORM
      *> (L1 printed ZZ-DEFINED, L2 YY-UNDEFINED).
      *>
      *> THE RULES:
      *>   14.9.28.4 GR14 - "An implicit PUSH ALL followed by TURN OFF ALL is
      *>     assumed at the end of imperative-statement-1. Immediately
      *>     preceding the END PERFORM phrase, there is an implicit POP ALL"
      *>   7.3.22.4 GR2 - "If ALL is specified, the state of all of the
      *>     directives other than EVALUATE, IF, PAGE, POP, or PUSH are saved."
      *>   7.3.22.4 GR3 - "... such as a DEFINE directive, all instances of
      *>     that directive are pushed."
      *>   7.3.20.4 GR3 - "... all instances of that directive that were
      *>     pushed and not popped are restored."
      *>   7.3.8.4.4 GR1 - "A defined condition using the IS DEFINED syntax
      *>     evaluates TRUE if compilation-variable-name-1 is currently
      *>     defined."
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES (each handler runs: the
      *> STRING into a 3-character item overflows):
      *>   H1           the first handler runs.
      *>   L1 ZZ-UNDEFINED  >>DEFINE ZZ is written in a WHEN phrase, after
      *>                the implicit PUSH ALL; the implicit POP ALL before
      *>                END-PERFORM restores the table in which ZZ is not
      *>                defined.
      *>   H2           the second handler runs.
      *>   L2 YY-DEFINED    >>DEFINE YY OFF in a FINALLY phrase is undone the
      *>                same way: YY, defined before the PERFORM, is defined
      *>                again after END-PERFORM.
      *>   L3 WW-DEFINED    CONTROL: >>DEFINE WW written in imperative-
      *>                statement-1 is BEFORE the PUSH ALL, so it is part of
      *>                the saved table and survives the POP ALL.
      *> Directives sit at COLUMN 8 (column 7 is the fixed-form indicator area).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1066G14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(3).
       PROCEDURE DIVISION.
       M-1.
           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
       >>DEFINE ZZ AS 1
               DISPLAY "H1"
           END-PERFORM
       >>IF ZZ IS DEFINED
           DISPLAY "L1 ZZ-DEFINED"
       >>ELSE
           DISPLAY "L1 ZZ-UNDEFINED"
       >>END-IF

       >>DEFINE YY AS 1
           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
               DISPLAY "H2"
           FINALLY
       >>DEFINE YY OFF
               CONTINUE
           END-PERFORM
       >>IF YY IS DEFINED
           DISPLAY "L2 YY-DEFINED"
       >>ELSE
           DISPLAY "L2 YY-UNDEFINED"
       >>END-IF

           PERFORM
       >>DEFINE WW AS 1
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
               CONTINUE
           END-PERFORM
       >>IF WW IS DEFINED
           DISPLAY "L3 WW-DEFINED"
       >>ELSE
           DISPLAY "L3 WW-UNDEFINED"
       >>END-IF
           STOP RUN.
