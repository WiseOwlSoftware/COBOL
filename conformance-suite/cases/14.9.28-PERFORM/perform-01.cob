      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1154-perform-f3-no-when
      *> rules: [FMT-14.9.28.2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.2 Format 3 — the WHEN phrase is a required group of the
      *> exception-checking PERFORM general format; a PERFORM that carries only
      *> FINALLY is not a Format-3 PERFORM and has no meaning to compile.
      *>   cite.py: OK  §2023:14.9.28.2   (General formats)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1597, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           FINALLY
               DISPLAY "F"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: pb4305-inline-perform-after-at-85
      *> rules: [FMT-14.9.28.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_inline_perform_after_2002. COBOL-85 allowed no AFTER
      *>   phrase in an inline PERFORM (2002 Annex F.2 item 91).
      *>   Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NIP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 J PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
                   AFTER J FROM 1 BY 1 UNTIL J > 2
               DISPLAY I J
           END-PERFORM
           STOP RUN.
      *>--- test
      *> id: pb4305_inline_perform_after_2002
      *> rules: [FMT-14.9.28.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - The inline PERFORM format takes the
      *>   varying-phrase whole, AFTER phrases included (2002 Annex F.2
      *>   item 91). I runs 1 to 2 and, for each, J runs 1 to 2.
      *>   Expected: "11", "12", "21", "22". It fails if the AFTER
      *>   phrase is refused or varied in the wrong order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305IP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 J PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
                   AFTER J FROM 1 BY 1 UNTIL J > 2
               DISPLAY I J
           END-PERFORM
           GOBACK.
       END PROGRAM PB4305IP.
      *>--- test
      *> id: pb5177-varying-by-index-name
      *> rules: [FMT-14.9.28.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5177 - an index-name in the BY phrase of PERFORM VARYING. §2023:14.9.28.2's varying-phrase prints
      *> FROM { identifier-3 | index-name-2 | literal-1 } but BY { identifier-4 | literal-2 }, and §1985:VI.6.21.2
      *> prints the same two braces, so at every edition IX in the BY slot is not an operand the format admits.
      *> Expected: COBOL2119 at every edition (it compiled and augmented by the index's occurrence number, 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5177BY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  I   PIC 9 VALUE 0.
       01  TBL.
           05  ELEM PIC X OCCURS 10 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 2.
           PERFORM PA VARYING I FROM 1 BY IX UNTIL I > 5.
           STOP RUN.
       PA.
           DISPLAY "A" I.
      *>--- test
      *> id: pb911-perform-f3-empty-imperative-1
      *> rules: [FMT-14.9.28.2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.2 Format 3 (the exception-checking PERFORM) prints
      *> imperative-statement-1 WITHOUT brackets, ahead of the WHEN group.
      *>   cite.py: OK  §2023:14.9.28.2   (General formats)
      *> ISO §2023:5.2.6.2 licenses an omission only for a BRACKETED portion and
      *> §2023:5.2.6.3 requires one alternative of a brace group to be specified,
      *> so a Format-3 PERFORM whose WHEN follows PERFORM directly omits a
      *> required statement.
      *>   cite.py: OK  §2023:5.2.6.2   (Brackets)
      *>   cite.py: OK  §2023:5.2.6.3   (Braces)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL2072 at the WHEN, the one diagnostic the Format-2
      *> spelling of the same omission draws (kb/Work PB911); the recovery
      *> draws no second one. ONLY 2023 is named: the exception-checking
      *> PERFORM is new in COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB911A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
           WHEN EC-ALL
               ADD 1 TO N
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1_perform_until_semantics
      *> rules: [GR-14.9.28.4-10]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.28.4 GR10 — the until-phrase's four sentences, one
      *> leg each. (FORMATS 1 AND 2.)
      *>
      *> S1 "the specified set of statements is performed until the
      *>    condition specified by the UNTIL phrase is true. When the
      *>    condition is true, control is transferred to the end of the
      *>    PERFORM statement." LOOPN counts up to 3 and the body runs
      *>    exactly 3 times — not 2 (an off-by-one exit) and not 4 (a
      *>    test that ran after the condition already held).
      *>
      *> S2 "If the condition is true when the PERFORM statement is
      *>    entered, and the TEST BEFORE phrase is specified or
      *>    implied, no transfer to the specified set of statements
      *>    takes place, and control is passed to the end of the
      *>    PERFORM statement." GUARD is 1 and nothing changes it, so
      *>    the body must run ZERO times — asserted inline AND
      *>    out-of-line, the two carriers of the same phrase.
      *>
      *> S3 "If the TEST AFTER phrase is specified, the PERFORM
      *>    statement functions as if the TEST BEFORE phrase were
      *>    specified except that the condition is tested after the
      *>    specified set of statements has been executed." Same
      *>    already-true condition, so the body must run EXACTLY ONCE —
      *>    again on both carriers. S2 and S3 together are what make
      *>    each other non-vacuous.
      *>
      *> S4 "Item identification associated with the operands specified
      *>    in condition-1 is done each time the condition is tested."
      *>    The condition is WE (WK) = 9 and the BODY advances WK, so
      *>    a subscript resolved once at entry would read WE (1) = 0
      *>    for ever and never terminate. WE (3) is the only 9, so the
      *>    identification-per-test reading gives exactly 2 passes and
      *>    leaves WK at 3.
      *>
      *> The rule is worded identically in COBOL-85/2002/2014/2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFG10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GUARD  PIC 9 VALUE 1.
       01 LOOPN  PIC 9 VALUE 0.
       01 A-CNT  PIC 9 VALUE 0.
       01 B-CNT  PIC 9 VALUE 0.
       01 C-CNT  PIC 9 VALUE 0.
       01 D-CNT  PIC 9 VALUE 0.
       01 E-CNT  PIC 9 VALUE 0.
       01 F-CNT  PIC 9 VALUE 0.
       01 T-TAB.
          05 WE PIC 9 OCCURS 5 TIMES.
       01 WK     PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
      *> S1 — the loop stops the first time the condition is true.
           PERFORM UNTIL LOOPN = 3
               ADD 1 TO A-CNT
               ADD 1 TO LOOPN
           END-PERFORM.
           DISPLAY "GR10-S1 COUNT=" A-CNT " LOOPN=" LOOPN.
      *> S2 — condition already true at entry, TEST BEFORE implied.
           PERFORM UNTIL GUARD = 1
               ADD 1 TO B-CNT
           END-PERFORM.
           PERFORM BUMP-C UNTIL GUARD = 1.
           DISPLAY "GR10-S2 INLINE=" B-CNT " OUTLINE=" C-CNT.
      *> S3 — the same condition with TEST AFTER: tested AFTER the set
      *> of statements has been executed, so exactly one execution.
           PERFORM WITH TEST AFTER UNTIL GUARD = 1
               ADD 1 TO D-CNT
           END-PERFORM.
           PERFORM BUMP-E WITH TEST AFTER UNTIL GUARD = 1.
           DISPLAY "GR10-S3 INLINE=" D-CNT " OUTLINE=" E-CNT.
      *> S4 — item identification is redone at every test. WE (3) is
      *> the only element holding 9.
           MOVE 0 TO WE (1).
           MOVE 0 TO WE (2).
           MOVE 9 TO WE (3).
           MOVE 0 TO WE (4).
           MOVE 0 TO WE (5).
           MOVE 1 TO WK.
           PERFORM UNTIL WE (WK) = 9
               ADD 1 TO F-CNT
               ADD 1 TO WK
           END-PERFORM.
           DISPLAY "GR10-S4 COUNT=" F-CNT " WK=" WK.
           GOBACK.

       BUMP-C.
           ADD 1 TO C-CNT.
       BUMP-E.
           ADD 1 TO E-CNT.
       END PROGRAM L1PFG10.
      *>--- test
      *> id: pb5386_perform_varying_identified_as_set
      *> rules: [GR-14.9.28.4-12]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5386. "Item identification for identifier-2 ... is
      *> done each time the content of the data item referenced by the
      *> identifier ... is set or augmented" (ISO 14.9.28.4 GR12). I
      *> is in a record a REDEFINES shares, the subscript form that
      *> was evaluated once before the statement ran (every operation
      *> went to WE (1), WT[300]). The induction variable WE (I) is
      *> set as WE (1), and the body advances I before each augment,
      *> so the augments reach WE (2) and WE (3): each becomes 0 + 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5386PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 I PIC 9 VALUE 1.
       01  B REDEFINES A PIC X.
       01  N PIC 9 VALUE 0.
       01  WT.
           05 WE PIC 9 OCCURS 3 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           PERFORM P2 VARYING WE (I) FROM 1 BY 1 UNTIL N = 2.
           DISPLAY "WT[" WT "] I=" A.
           EXIT PROGRAM.
       P2.
           ADD 1 TO N.
           ADD 1 TO I.
       END PROGRAM PB5386PV.
      *>--- test
      *> id: pb436_varying_after_from_outer
      *> rules: [GR-14.9.28.4-13]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB436 - PERFORM VARYING ... AFTER, the ORDER of ISO 14.9.28.4 GR13 e) 2's two operations.
      *>
      *> The order is INVISIBLE whenever an AFTER level's FROM operand is a literal or an independent item, and
      *> it decides the WHOLE iteration set the moment the FROM reads the level to its left - the ordinary
      *> triangular `AFTER B FROM A` idiom. Every pre-existing VARYING golden used literal FROM operands, so
      *> none of them could see it. This one is written so that it can.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULE AND NOT FROM A RUN.
      *>
      *> 14.9.28.4 GR12 - "Item identification for identifier-3, identifier-4, identifier-6, identifier-7,
      *>   index-name-2, and index-name-4 is done each time the content of the data item referenced by the
      *>   identifier or the index referenced by the index-name is used in a setting or augmenting operation",
      *>   and GR13's closing paragraph - "all changes to the induction variable, the variables associated with
      *>   the augment value, and the variables associated with the initialization value have immediate effect".
      *>   So an AFTER level's initialization value is RE-READ at every reset, from the CURRENT contents.
      *>
      *> 14.9.28.4 GR13 e) 2, true branch, VERBATIM AND IN ITS ORDER:
      *>   a. "the induction variable associated with the current condition is set to its initialization value"
      *>   b. "the condition to the left of the current condition becomes the current condition"
      *>   c. "the induction variable associated with the new current condition is incremented by its
      *>      associated augment value"
      *>   => the INNER level RESETS FIRST and the OUTER level augments SECOND, so B is reset from the
      *>      PRE-augment A. (The opposite order gives 3+2+1 = 6 bodies; this order gives 3+3+2 = 8.)
      *>
      *> OUTLINE / INLINE (2 levels, TEST BEFORE), A 1..3 and B from A:
      *>   e) 1 A=1 false -> e) 2 B=1,2,3 run the body and reach 4; true -> a. B := A = 1, c. A := 2;
      *>   again B=1,2,3 -> B := A = 2, A := 3;  again B=2,3 -> B := A = 3, A := 4;  e) 1 A>3 -> end.
      *>   8 bodies (1,1)(1,2)(1,3)(2,1)(2,2)(2,3)(3,2)(3,3); A=4, B=3.
      *>   GR4 - "An inline PERFORM statement and an out-of-line PERFORM statement function identically" -
      *>   so the two spellings below shall print the same three values and the same trace.
      *>
      *> THREE LEVELS (TEST BEFORE), A 1..2, B from A, C from B: e) 2's true branch walks LEFTWARDS one level
      *>   per step, and e) 2's false branch a. moves RIGHT without resetting, so C keeps its value across an
      *>   augment of A.  7 bodies (111)(112)(121)(122)(212)(221)(222); A=3, B=2, C=2.
      *>
      *> INDEX-NAME LEVELS (TEST BEFORE): 14.9.28.4 GR13 is written on "induction variables", which GR12 defines
      *>   to include "the indexes referenced by index-name-1 and index-name-3", so an index-name nest takes the
      *>   same order; the occurrence numbers repeat the 2-level answer above: 8 bodies, IX=4, JX=3.
      *>
      *> TEST AFTER (2 levels) IS THE CONTRAST ARM AND IS PINNED HERE SO NEITHER CAN DRIFT.  GR13 c) 4 is the
      *>   ONE sub-step of GR13 that states the increment BEFORE the reset - "the induction variable associated
      *>   with that condition is incremented by the associated augment value, all induction variables to the
      *>   right of the false condition are set to their initialization values" - so J is reset from the
      *>   POST-augment I: 4+3+2+1 = 10 bodies (1,1)(1,2)(1,3)(1,4)(2,2)(2,3)(2,4)(3,3)(3,4)(4,4); I=4, J=4.
      *>
      *> NIST NC201A PFM-TEST-F4-23 ("ORDER OF INITIALISATION OF VARYING IDENTIFIERS") asserts 6 for the first
      *> program below.  Per CLAUDE.md rule 1 the ISO text is the oracle and the CCVS corpus is a regression
      *> net; the divergence is recorded in tests/nist/corpus.tsv, pinned in SpecPinnedNistTests and determined
      *> in docs/CONFORMANCE.md section 3.  GR13 e) 2 is worded identically in COBOL-2002/2014/2023; COBOL-85
      *> states the OTHER order (kb/Work PB5101, witness pb5101_varying_after_from_outer_1985); the inline arms need COBOL-2002 (an inline PERFORM's AFTER phrase is
      *> 2002 Annex F.2 item 91, kb/Work PB4305), so the witness runs from 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB436VARYAFTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-CELL PIC X OCCURS 5 TIMES INDEXED BY IX JX.
       01 A   PIC 9 VALUE 0.
       01 B   PIC 9 VALUE 0.
       01 C   PIC 9 VALUE 0.
       01 WI  PIC 9 VALUE 0.
       01 WJ  PIC 9 VALUE 0.
       01 N   PIC 99 VALUE 0.
      *> The trace fields are sized to the EXACT length the rule predicts (2 or 3 digits per body execution),
      *> so a short run leaves visible spaces and a long one is truncated by STRING: the width is part of the
      *> assertion, not padding.
       01 T2  PIC X(16) VALUE SPACES.
       01 T3  PIC X(21) VALUE SPACES.
       01 T5  PIC X(20) VALUE SPACES.
       01 P   PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
      *> --- GR13 e), two levels, OUT-OF-LINE ---
           MOVE SPACES TO T2
           MOVE 1 TO P
           MOVE 0 TO N
           PERFORM REC-AB VARYING A FROM 1 BY 1 UNTIL A > 3
                            AFTER B FROM A BY 1 UNTIL B > 3
           DISPLAY "OUTLINE-N=" N " A=" A " B=" B
           DISPLAY "OUTLINE-T=" T2
      *> --- GR13 e), two levels, INLINE (GR4: identical) ---
           MOVE SPACES TO T2
           MOVE 1 TO P
           MOVE 0 TO N
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM A BY 1 UNTIL B > 3
               ADD 1 TO N
               STRING A B DELIMITED BY SIZE INTO T2 WITH POINTER P
           END-PERFORM
           DISPLAY "INLINE -N=" N " A=" A " B=" B
           DISPLAY "INLINE -T=" T2
      *> --- GR13 e), three levels, each FROM the level to its left ---
           MOVE SPACES TO T3
           MOVE 1 TO P
           MOVE 0 TO N
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 2
                     AFTER B FROM A BY 1 UNTIL B > 2
                     AFTER C FROM B BY 1 UNTIL C > 2
               ADD 1 TO N
               STRING A B C DELIMITED BY SIZE INTO T3 WITH POINTER P
           END-PERFORM
           DISPLAY "LEVEL3 -N=" N " A=" A " B=" B " C=" C
           DISPLAY "LEVEL3 -T=" T3
      *> --- GR13 e), two INDEX-NAME levels (GR12: indexes are induction variables too) ---
           MOVE SPACES TO T2
           MOVE 1 TO P
           MOVE 0 TO N
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 3
                     AFTER JX FROM IX BY 1 UNTIL JX > 3
               ADD 1 TO N
               SET WI TO IX
               SET WJ TO JX
               STRING WI WJ DELIMITED BY SIZE INTO T2 WITH POINTER P
           END-PERFORM
           SET WI TO IX
           SET WJ TO JX
           DISPLAY "INDEXN -N=" N " I=" WI " J=" WJ
           DISPLAY "INDEXN -T=" T2
      *> --- GR13 c) 4, the CONTRAST arm: TEST AFTER increments BEFORE it resets ---
           MOVE SPACES TO T5
           MOVE 1 TO P
           MOVE 0 TO N
           PERFORM WITH TEST AFTER
                   VARYING WI FROM 1 BY 1 UNTIL WI > 3
                     AFTER WJ FROM WI BY 1 UNTIL WJ > 3
               ADD 1 TO N
               STRING WI WJ DELIMITED BY SIZE INTO T5 WITH POINTER P
           END-PERFORM
           DISPLAY "TSTAFT -N=" N " I=" WI " J=" WJ
           DISPLAY "TSTAFT -T=" T5
           GOBACK.
       REC-AB.
           ADD 1 TO N
           STRING A B DELIMITED BY SIZE INTO T2 WITH POINTER P.
       END PROGRAM PB436VARYAFTER.
      *>--- test
      *> id: pb5101_varying_after_from_outer_1985
      *> rules: [GR-14.9.28.4-13]
      *> accept: [85]
      *>---
      *> kb/Work PB5101 - PERFORM VARYING ... AFTER at COBOL-85: the ORDER of the two operations of an AFTER step.
      *>
      *> §1985:VI.6.21.4 GR10d 1 (checked with scripts/spec/cite.py --check): "the content of the data item
      *> referenced by identifier-2 is augmented by literal-2 or the content of the data item referenced by
      *> identifier-4" and THEN "the content of the data item referenced by identifier-5 is set to literal-3 or the
      *> current value of the data item referenced by identifier-6".  The OUTER variable augments FIRST, so an
      *> AFTER level whose FROM is the outer variable is reset from the POST-augment value.  (From COBOL-2002 the
      *> order is the other way round: see pb436_varying_after_from_outer, 8 bodies.)
      *>
      *> TEST BEFORE, A 1..3, AFTER B FROM A: B=1,2,3 run the body (3), then A:=2, B:=A=2; B=2,3 (2);
      *> then A:=3, B:=3; B=3 (1); then A:=4, B:=4; A>3 ends.   3+2+1 = 6 bodies (1,1)(1,2)(1,3)(2,2)(2,3)(3,3);
      *> A=4, B=4.  NIST NC201A PFM-TEST-F4-23 asserts the same 6.
      *>
      *> TEST AFTER (the arm that is in the same order from every edition): 4+3+2+1 = 10 bodies, I=4, J=4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5101VARY85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC 9 VALUE 0.
       01 B   PIC 9 VALUE 0.
       01 WI  PIC 9 VALUE 0.
       01 WJ  PIC 9 VALUE 0.
       01 N   PIC 99 VALUE 0.
       01 T2  PIC X(12) VALUE SPACES.
       01 T5  PIC X(20) VALUE SPACES.
       01 P   PIC 99 VALUE 1.
       01  N-E PIC Z9.
       01  A-E PIC X.
       01  B-E PIC X.
       01  WI-E PIC X.
       01  WJ-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO P
           MOVE 0 TO N
           PERFORM REC-AB VARYING A FROM 1 BY 1 UNTIL A > 3
                            AFTER B FROM A BY 1 UNTIL B > 3
           MOVE N TO N-E
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY "BEFORE-N=" N-E " A=" A-E " B=" B-E
           DISPLAY "BEFORE-T=" T2
           MOVE 1 TO P
           MOVE 0 TO N
           PERFORM REC-IJ WITH TEST AFTER
                   VARYING WI FROM 1 BY 1 UNTIL WI > 3
                     AFTER WJ FROM WI BY 1 UNTIL WJ > 3
           MOVE N TO N-E
           MOVE WI TO WI-E
           MOVE WJ TO WJ-E
           DISPLAY "TSTAFT-N=" N-E " I=" WI-E " J=" WJ-E
           DISPLAY "TSTAFT-T=" T5
           EXIT PROGRAM.
       REC-AB.
           ADD 1 TO N
           STRING A B DELIMITED BY SIZE INTO T2 WITH POINTER P.
       REC-IJ.
           ADD 1 TO N
           STRING WI WJ DELIMITED BY SIZE INTO T5 WITH POINTER P.
       END PROGRAM PB5101VARY85.
      *>--- test
      *> id: pb1066-perform-when-source-format-below-2023
      *> rules: [GR-14.9.28.4-14]
      *> portable: unverified
      *>---
      *> kb/Work PB1066 - the negative half of
      *> conformance:cases/14.9.28-PERFORM/pb1066_gr14_implicit_pop_all_source_format.
      *> The implicit PUSH ALL / POP ALL of ISO 14.9.28.4 GR14 belongs
      *> to the exception-checking (Format 3) PERFORM, which is new in
      *> COBOL-2023, so below 2023 the PERFORM ... WHEN statement that
      *> brackets the >>SOURCE FORMAT is rejected (COBOL0900, the
      *> edition gate); at 85 the >>SOURCE FORMAT directive itself is
      *> also unintroduced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1066SFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(3).
       PROCEDURE DIVISION.
           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
       >>SOURCE FORMAT IS FREE
               DISPLAY "H1"
           END-PERFORM
000100     DISPLAY "AFTER".
           STOP RUN.
      *>--- test
      *> id: pb1066_gr14_implicit_pop_all_source_format
      *> rules: [GR-14.9.28.4-14]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1066 (the SOURCE FORMAT half) - the implicit PUSH ALL
      *> and POP ALL that 14.9.28.4 GR14 places around an exception-
      *> checking PERFORM's handlers also save and restore the REFERENCE
      *> FORMAT. The format is the one directive state settled before
      *> every other stage (the 6.5 logical conversion reads physical
      *> lines with it as state), so the implicit ops used to reach only
      *> the states held after it: a >>SOURCE FORMAT written in a WHEN
      *> phrase outlived END-PERFORM and the fixed-form line after it
      *> was read as free form (COBOL0307: unexpected '000100').
      *>
      *> THE RULES:
      *>   14.9.28.4 GR14 - "An implicit PUSH ALL followed by TURN OFF
      *>     ALL is assumed at the end of imperative-statement-1.
      *>     Immediately preceding the END PERFORM phrase, there is an
      *>     implicit POP ALL"
      *>   7.3.22.4 GR2 - "If ALL is specified, the state of all of the
      *>     directives other than EVALUATE, IF, PAGE, POP, or PUSH are
      *>     saved." (SOURCE FORMAT is one of them.)
      *>   7.3.20.4 GR3 - "If ALL is specified, the state of all of the
      *>     directives that were previously stored by a PUSH directive
      *>     and were not removed by a POP directive shall be restored."
      *>   7.3.24.3 GR1 - the SOURCE FORMAT directive governs "the
      *>     source text or library text following the directive and
      *>     continuing through a subsequent SOURCE FORMAT directive".
      *>
      *> EXPECTED OUTPUT, DERIVED (each STRING into a 3-character item
      *> overflows, so every handler runs; FINALLY always runs):
      *>   H1, L1  the handler switches to FREE; the POP before
      *>           END-PERFORM restores FIXED, so the sequence-numbered
      *>           line 000100 is a fixed-form source line and prints.
      *>   H2, F2, L2  the same for a directive in a FINALLY phrase.
      *>   H3, L3  CONTROL: a >>SOURCE FORMAT FREE in imperative-
      *>           statement-1 is BEFORE the PUSH ALL, so it is part of
      *>           the saved state and survives the POP ALL: everything
      *>           after END-PERFORM, written at column 1 (legal only in
      *>           free form), is still free form. It goes last because
      *>           it changes the format for the rest of the file.
      *> (Every line of this file is within column 72 so that the
      *> --source-format auto detector, which the corpus runner uses,
      *> classifies it as fixed form from its comment indicators.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1066SF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(3).
       PROCEDURE DIVISION.
       M-1.
           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
       >>SOURCE FORMAT IS FREE
               DISPLAY "H1"
           END-PERFORM
000100     DISPLAY "L1 FIXED-AFTER".
           PERFORM
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
               DISPLAY "H2"
           FINALLY
       >>SOURCE FORMAT IS FREE
               DISPLAY "F2"
           END-PERFORM
000200     DISPLAY "L2 FIXED-AFTER".
           PERFORM
       >>SOURCE FORMAT IS FREE
STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
WHEN EC-OVERFLOW-STRING
DISPLAY "H3"
END-PERFORM
DISPLAY "L3 FREE-AFTER".
GOBACK.
       END PROGRAM PB1066SF1.
      *>--- test
      *> id: pb2723_when_exception_both_modes_open_mode_runs
      *> rules: [GR-14.9.28.4-17, GR-14.9.49.4-3, GR-14.9.49.4-6]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB2723 review finding R1-1. A WHEN EXCEPTION INPUT | OUTPUT | I-O | EXTEND
      *> phrase is matched by the rules of the USE statement (§2023:14.9.28.4 GR17: "The rules
      *> for determining a match are specified in General rules 3a to 3g of the USE statement"),
      *> and a mode's rule applies to a file open in the mode or in the process of being opened
      *> in it (§2023:14.9.49.4 GR6: "for any file open in the input mode or in the process of
      *> being opened in the input mode"; c) to e) the same for the other modes).
      *> DERIVATION. An OPEN refused '41' (§2023:9.1.13.7 GR1) on a file open in another mode
      *>   meets two modes. Where a phrase names each of the two, the text orders neither, and
      *>   the determination D-USE-OPEN-MODE-BOTH (docs/conformance/3) gives the mode the file
      *>   IS open in, as for a USE declarative, whatever order the phrases are written in:
      *>   A. F open INPUT, OPEN OUTPUT F: WHEN OUTPUT is written first, WHEN INPUT runs.
      *>   B. F open OUTPUT, OPEN EXTEND F: WHEN EXTEND is written first, WHEN OUTPUT runs.
      *>   C. F open INPUT, OPEN OUTPUT F, no WHEN INPUT: the being-opened mode's WHEN OUTPUT
      *>      runs (kb/Work PB5825: when one of the two modes has a phrase, it runs).
      *>   Each 41 is fatal; RESUME NEXT STATEMENT continues after the OPEN.
      *> EDITIONS: 2023 only; the exception-checking PERFORM is a 2023 facility.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2723WB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb2723wb.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
       >>TURN EC-ALL CHECKING ON
           PERFORM
               OPEN OUTPUT F
               DISPLAY "A-AFTER " F-ST
           WHEN EXCEPTION OUTPUT
               DISPLAY "A-OUTPUT " F-ST
               RESUME NEXT STATEMENT
           WHEN EXCEPTION INPUT
               DISPLAY "A-INPUT " F-ST
               RESUME NEXT STATEMENT
           END-PERFORM
           CLOSE F
           OPEN OUTPUT F
           PERFORM
               OPEN EXTEND F
               DISPLAY "B-AFTER " F-ST
           WHEN EXCEPTION EXTEND
               DISPLAY "B-EXTEND " F-ST
               RESUME NEXT STATEMENT
           WHEN EXCEPTION OUTPUT
               DISPLAY "B-OUTPUT " F-ST
               RESUME NEXT STATEMENT
           END-PERFORM
           CLOSE F
           OPEN INPUT F
           PERFORM
               OPEN OUTPUT F
               DISPLAY "C-AFTER " F-ST
           WHEN EXCEPTION OUTPUT
               DISPLAY "C-OUTPUT " F-ST
               RESUME NEXT STATEMENT
           WHEN EXCEPTION EXTEND
               DISPLAY "C-EXTEND " F-ST
               RESUME NEXT STATEMENT
           END-PERFORM
           CLOSE F
           GOBACK.
       END PROGRAM PB2723WB.
