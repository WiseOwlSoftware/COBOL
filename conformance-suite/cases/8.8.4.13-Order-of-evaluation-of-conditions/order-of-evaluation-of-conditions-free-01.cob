*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1432_operand_eval_resume
*> rules: [GR-8.8.4.13-1, GR-14.9.33.4-2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1432 - a step that evaluates an OPERAND (a function activation, or the
      *> temporary a function-bearing subscript is stored in) belongs to the statement it was
      *> written in, wherever the short-circuit places it.
      *> ISO 1989:2023 8.8.4.13 GR1: "The constituent connected conditions within a hierarchical
      *> level are evaluated in order from left" and evaluation of the level "terminates as soon
      *> as a truth value for it is determined". 14.9.33.4 GR2 a) 1.: for a condition raised in a
      *> statement "the applicable statement is the one in which the exception condition was
      *> raised", and NOTE 1: "If an exception condition was raised during the evaluation of
      *> 'a', transfer would be after the END-IF".
      *> Before the fix every IF below whose second operand held a function-bearing subscript
      *> was rejected by the backend under EC-ALL checking (C# CS0159: the subscript temporary's
      *> size-error landing was a goto inside the short-circuit lambda), and the first-operand
      *> IF resumed back INTO itself (subscript 0 -> fatal EC-BOUND-SUBSCRIPT).
      *> Expected, derived:
      *>  OR-T        WS-A = 0 is true, so EL(TRC("C", 1)) is never evaluated: no ACT-C
      *>  ACT-D OR2-T WS-A = 1 is false, so the second operand is evaluated: TRC runs, EL(2) = 1
      *>  DECL-ZD AFTER-A  the second operand's ONE / Z raises EC-SIZE-ZERO-DIVIDE; RESUME AT
      *>              NEXT STATEMENT continues after the END-IF (neither A-T nor A-F)
      *>  DECL-ZD AFTER-B  the same with the subscript in the first (hoisted) operand
      *>  C-T AFTER-C the true first operand short-circuits the divide: no declarative
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRC-P1432.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-T PIC X.
       01 L-N PIC 9.
       01 L-R PIC 9.
       PROCEDURE DIVISION USING L-T L-N RETURNING L-R.
       F-P.
           DISPLAY "ACT-" L-T.
           MOVE L-N TO L-R.
           GOBACK.
       END FUNCTION TRC-P1432.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1432OER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRC-P1432.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 0.
       01 Z PIC 9 VALUE 0.
       01 ONE PIC 9 VALUE 1.
       01 TB.
          05 EL PIC 9 OCCURS 3 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-SZ-P.
           IF FUNCTION EXCEPTION-STATUS = "EC-SIZE-ZERO-DIVIDE"
               DISPLAY "DECL-ZD"
           ELSE
               DISPLAY "DECL-OTHER"
           END-IF.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           IF WS-A = 0 OR EL(FUNCTION TRC-P1432("C", 1)) = 1
               DISPLAY "OR-T" ELSE DISPLAY "OR-F" END-IF.
           IF WS-A = 1 OR EL(FUNCTION TRC-P1432("D", 2)) = 1
               DISPLAY "OR2-T" ELSE DISPLAY "OR2-F" END-IF.
           IF WS-A = 1 OR EL(FUNCTION INTEGER(ONE / Z)) = 1
               DISPLAY "A-T" ELSE DISPLAY "A-F" END-IF.
           DISPLAY "AFTER-A".
           IF EL(FUNCTION INTEGER(ONE / Z)) = 1
               DISPLAY "B-T" ELSE DISPLAY "B-F" END-IF.
           DISPLAY "AFTER-B".
           IF WS-A = 0 OR EL(FUNCTION INTEGER(ONE / Z)) = 1
               DISPLAY "C-T" ELSE DISPLAY "C-F" END-IF.
           DISPLAY "AFTER-C".
           STOP RUN.
       END PROGRAM PB1432OER.

*>--- test
*> id: udf_per_eval
*> rules: [GR-8.8.4.13-1, GR-8.8.4.13-2, GR-14.9.13.4-4, GR-14.9.13.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.4 GR1/GR2/GR6a - a function-identifier references a temporary whose value is
      *> determined WHEN THE REFERENCE IS EVALUATED: two references in one statement are two
      *> activations (GR2, left to right); a reference in a PERFORM UNTIL condition activates per
      *> iteration (14.9.28 GR6); a non-first AND/OR operand activates only when short-circuit
      *> evaluation reaches it (8.8.4.13 r1/r2 - "if and when the conditions containing them are
      *> evaluated"); an EVALUATE selection object activates only when its WHEN is considered
      *> (14.9.13.4 GR4); a SEARCH WHEN condition activates per scan pass (14.9.37.4 GR1/GR4). The
      *> activation counter is EXTERNAL data - last-used per run unit (14.6.2.3.3) - because a
      *> function's internal data is per-activation (functions are always recursive, 8.6.6).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SEQ-P10UV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTR-P10UV PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 1 TO CTR-P10UV.
           COMPUTE L-R = CTR-P10UV + L-X.
           GOBACK.
       END FUNCTION SEQ-P10UV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPEREVAL-P10UV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SEQ-P10UV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTR-P10UV PIC 9(4) EXTERNAL.
       01 WS-A PIC 9(4).
       01 WS-R PIC 9(8).
       01 TAB-P10UV VALUE "010203".
          05 ROWX PIC 9(2) OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
      *>   GR2: two references in ONE statement = two activations, left to right (1 + 2)
           COMPUTE WS-R = FUNCTION SEQ-P10UV(0) + FUNCTION SEQ-P10UV(0).
           DISPLAY "TWO=" WS-R.
           DISPLAY "C1=" CTR-P10UV.
      *>   per-iteration activation in the UNTIL condition: activations 3,4 run the body; 5 exits
           MOVE 0 TO WS-A.
           PERFORM UNTIL FUNCTION SEQ-P10UV(0) >= 5
               ADD 1 TO WS-A
           END-PERFORM.
           DISPLAY "LOOPS=" WS-A.
           DISPLAY "C2=" CTR-P10UV.
      *>   8.8.4.13 r1: the AND's right operand is skipped when the left is false
           MOVE 0 TO WS-A.
           IF WS-A = 1 AND FUNCTION SEQ-P10UV(0) = 999
               DISPLAY "NEVER-AND"
           END-IF.
           DISPLAY "C3=" CTR-P10UV.
      *>   the OR's right operand is skipped when the left is true
           IF WS-A = 0 OR FUNCTION SEQ-P10UV(0) = 999
               DISPLAY "OR-TAKEN"
           END-IF.
           DISPLAY "C4=" CTR-P10UV.
      *>   14.9.13.4 GR4: an object is evaluated only when its WHEN phrase is considered
           MOVE 77 TO WS-A.
           EVALUATE WS-A
               WHEN 1 DISPLAY "NEVER-W1"
               WHEN FUNCTION SEQ-P10UV(0) DISPLAY "NEVER-W2"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
           DISPLAY "C5=" CTR-P10UV.
      *>   14.9.37.4 GR1/GR4: the WHEN re-evaluates each pass; never true -> AT END after 3 passes
           SET IX TO 1.
           SEARCH ROWX
               AT END DISPLAY "AT-END"
               WHEN ROWX(IX) = FUNCTION SEQ-P10UV(0) DISPLAY "FOUND"
           END-SEARCH.
           DISPLAY "C6=" CTR-P10UV.
           GOBACK.
       END PROGRAM UPEREVAL-P10UV.

*>--- test
*> id: pb17_function_subscript
*> rules: [GR-8.8.4.13-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 8.4.2.3.2 / 8.4.3.3.3 SR4 - a FUNCTION-IDENTIFIER is legal in a
      *> SUBSCRIPT and in a REFERENCE-MODIFIER position (fix-queue PB17; design
      *> DATA_MODEL_DESIGN.md D18). The chain: 8.4.3.1.2 Format 1 makes a
      *> function-identifier an identifier -> 15.4 "the evaluation of a function
      *> produces a returned value in a temporary elementary data item" -> 15.2
      *> items 5-6 put integer and numeric functions "of the class and category
      *> numeric" -> 8.8.1.1 "an arithmetic expression may be an identifier
      *> referencing a numeric data item" -> 8.4.2.3.2 + 8.4.2.3.4 GR1b admit
      *> arithmetic-expression-1 as a subscript, and 8.4.3.3.3 SR4 as a
      *> leftmost-position/length.
      *>
      *> BOTH SHAPES COMPILED CLEAN AND THREW NotImplementedCobolFeatureException
      *> AT RUN TIME before D18 - the PB7/DA7 wrong-stage family. The segment now
      *> re-parses through the isolated subscriptExpressionFragment rule and binds
      *> through the ONE ExpressionBinder.BindExpr, so the nested and USER-DEFINED
      *> forms below fall out of the same change rather than needing their own arms.
      *>
      *> 8.4.3.2.3 SR11/SR12 do NOT bar this: they bar functions where an INTEGER
      *> or UNSIGNED INTEGER is required, and a subscript is neither - GR1b sets
      *> EC-BOUND-SUBSCRIPT for a non-integer RESULT, a run-time condition that
      *> would be pointless if the position required an integer syntactically.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB17PICK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           COMPUTE L-R = L-X + 2.
           GOBACK.
       END FUNCTION PB17PICK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB17FNSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB17PICK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
          05 W-E PIC 9(2) OCCURS 5 TIMES.
       01 W-H.
          05 W-F PIC 9(2) OCCURS 5 TIMES.
       01 W-A PIC X(9) VALUE "ABCDEFGHI".
       01 W-R PIC 9(2).
       01 W-T PIC X(2).
       01 W-X PIC 9(4) VALUE 1.
       01 W-I PIC 9 VALUE 1.
       01 W-K PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 11 TO W-E (1).
           MOVE 22 TO W-E (2).
           MOVE 33 TO W-E (3).
           MOVE 3 TO W-F (2).
      *> 1 - the SUBSCRIPT shape. FUNCTION INTEGER(3) = 3 -> W-E(3) = 33.
           MOVE W-E (FUNCTION INTEGER(3)) TO W-R.
           DISPLAY "SUB=" W-R.
      *> 2 - the REF-MOD leftmost-position shape. Position 3, length 2.
           MOVE W-A (FUNCTION INTEGER(3):2) TO W-T.
           DISPLAY "RM=[" W-T "]".
      *> 3 - NESTED. The inner segment's 15.4 temp must store BEFORE the outer
      *> one's, which is why the segment binds at RESOLVE time and not at the
      *> pending-list drain: W-F(2) = 3, so the outer names W-E(3) = 33.
           MOVE W-E (FUNCTION INTEGER(W-F (FUNCTION INTEGER(2)))) TO W-R.
           DISPLAY "NESTED=" W-R.
      *> 4 - a USER-DEFINED function as a subscript. The fragment binds through
      *> BindIntrinsicCore, which 12.3.8.4 GR12 dispatches to the REPOSITORY name.
           MOVE W-E (FUNCTION PB17PICK(W-X)) TO W-R.
           DISPLAY "UDFSUB=" W-R.
      *> 5 - THE 8.8.4.13 r2 PER-EVALUATION WINDOW, decisively. The subscript's
      *> OWN operand changes inside the loop, so a temp hoisted ONCE out of the
      *> PERFORM UNTIL condition would pin the subscript at 1 and W-E(1) = 11
      *> would never equal 33 - a non-terminating loop. Terminating with W-I = 3
      *> is what proves the store re-runs per condition evaluation.
           PERFORM UNTIL W-E (FUNCTION INTEGER(W-I)) = 33
               ADD 1 TO W-I
               ADD 1 TO W-K
               IF W-K > 8
                   DISPLAY "RUNAWAY"
                   GOBACK
               END-IF
           END-PERFORM.
           DISPLAY "PEREVAL=" W-I.
           GOBACK.
       END PROGRAM PB17FNSUB.
*>--- test
*> id: pb987-property-per-evaluation-below-2002
*> rules: [GR-8.8.4.13-2]
*> portable: unverified
*>---
      *> The REJECT half of conformance:cases/8.4.3.1-Identifier/pb987_property_per_evaluation
      *> (kb/Work PB987). An object property reference in a repeated
      *> condition (ISO 8.8.4.13 2)) needs the REPOSITORY paragraph's
      *> PROPERTY specifier, a class definition and object references -
      *> ISO/IEC 1989:2002 introductions. At COBOL-85 this source does not
      *> describe a program, so the compiler refuses the first construct
      *> the edition does not have with COBOL0900.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB987N85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB987N85C
           PROPERTY P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE PB987N85C.
       01 K PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM UNTIL P OF S > 3
               ADD 1 TO K
           END-PERFORM.
           STOP RUN.
       END PROGRAM PB987N85.
