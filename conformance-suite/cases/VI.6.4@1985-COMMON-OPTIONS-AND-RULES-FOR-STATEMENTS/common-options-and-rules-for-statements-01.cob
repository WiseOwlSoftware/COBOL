      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_4_1-p1
      *> rules: [1985-GR-VI.6.4.1-p1, 1985-GR-VI.6.4.1-p2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.1 p1; §1985:VI.6.4.1 p2 (COMMON OPTIONS AND RULES
      *> FOR STATEMENTS). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-11.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-11 probe a1-round-trunc (PB5453), fixed form, --std 85.
      * VI.6.4.1 p1: excess fraction digits are truncated; ROUNDED
      * increases the ABSOLUTE value by one in the low-order position
      * when the most significant excess digit is >= 5.
      * VI.6.4.1 p2: with P in the PICTURE, rounding or truncation is
      * relative to the rightmost integer position allocated.
      * Expected:
      *   T1  1.23  -1.23   R1  1.24  -1.24   R2  1.23  -1.23
      *   P1 12300  P2 12400  P3 12300  P4 00500
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1RND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U       PIC S9V99.
       01  V       PIC S9V99.
       01  EU      PIC -9.99.
       01  EV      PIC -9.99.
       01  PP      PIC 999PP.
       01  N5      PIC 9(5).
       01  N5B     PIC 9(5).
       01  N5C     PIC 9(5).
       01  N5D     PIC 9(5).
       01  N5-E PIC ZZZZ9.
       01  N5B-E PIC ZZZZ9.
       01  N5C-E PIC ZZZZ9.
       01  N5D-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE U = 1.2389.
           COMPUTE V = -1.2389.
           MOVE U TO EU. MOVE V TO EV.
           DISPLAY "T1 " EU " " EV.
           COMPUTE U ROUNDED = 1.235.
           COMPUTE V ROUNDED = -1.235.
           MOVE U TO EU. MOVE V TO EV.
           DISPLAY "R1 " EU " " EV.
           COMPUTE U ROUNDED = 1.2349.
           COMPUTE V ROUNDED = -1.2349.
           MOVE U TO EU. MOVE V TO EV.
           DISPLAY "R2 " EU " " EV.
           COMPUTE PP = 12399.
           MOVE PP TO N5.
           COMPUTE PP ROUNDED = 12350.
           MOVE PP TO N5B.
           COMPUTE PP ROUNDED = 12349.
           MOVE PP TO N5C.
           ADD 450 TO ZERO GIVING PP ROUNDED.
           MOVE PP TO N5D.
           MOVE N5 TO N5-E
           MOVE N5B TO N5B-E
           MOVE N5C TO N5C-E
           MOVE N5D TO N5D-E
           DISPLAY "P1 " N5-E "  P2 " N5B-E "  P3 " N5C-E "  P4 " N5D-E.
           EXIT PROGRAM.
       END PROGRAM A1RND.
      *>--- test
      *> id: g85_f04_03
      *> rules: [1985-GR-VI.6.4.2-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.2 GR1 - "Violation of the rules for evaluation of
      *> exponentiation always terminates the arithmetic operation and
      *> always causes a size error condition." The rules are
      *> §1985:VI.6.2.3 GR5: "If the value of an expression to be raised
      *> to a power is zero, the exponent must have a value greater than
      *> zero" (legs L1: 0 ** 0 and L2: 0 ** -2) and "If no real number
      *> exists as the result of the evaluation, the size error condition
      *> exists" (L3: -4 ** 0.5). §1985:VI.6.4.2 p2: with ON SIZE ERROR
      *> "the values of the affected resultant identifiers remain unchanged
      *> from the values they had before execution of the arithmetic
      *> statement", so R stays 12.34 (shown 1234) on L1..L3 and the ON SIZE
      *> ERROR branch runs. L4 (0 ** 2, legal) is the control: NOT ON SIZE
      *> ERROR runs and R becomes 0. L5 puts the violation inside a larger
      *> expression (1 + 0 ** 0): the operation is terminated, so R2 keeps
      *> 77. A compiler that computed 0 ** 0 as 1, returned a NaN or a
      *> complex value, or stored anything, fails a line. R is shown
      *> through its group G-R (its character positions, no conversion).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0403.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZR    PIC 9 VALUE 0.
       01  E0    PIC S9 VALUE 0.
       01  EM    PIC S9 VALUE -2.
       01  NEG4  PIC S9 VALUE -4.
       01  HALF  PIC 9V9 VALUE 0.5.
       01  G-R.
           05  R PIC 99V99 VALUE 12.34.
       01  R2    PIC 99 VALUE 77.
       01  R2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = ZR ** E0
               ON SIZE ERROR DISPLAY "L1 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L1 NO SIZE ERROR"
           END-COMPUTE.
           DISPLAY "L1 R " G-R.
           COMPUTE R = ZR ** EM
               ON SIZE ERROR DISPLAY "L2 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L2 NO SIZE ERROR"
           END-COMPUTE.
           DISPLAY "L2 R " G-R.
           COMPUTE R = NEG4 ** HALF
               ON SIZE ERROR DISPLAY "L3 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L3 NO SIZE ERROR"
           END-COMPUTE.
           DISPLAY "L3 R " G-R.
           COMPUTE R = ZR ** 2
               ON SIZE ERROR DISPLAY "L4 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L4 NO SIZE ERROR"
           END-COMPUTE.
           DISPLAY "L4 R " G-R.
           COMPUTE R2 = 1 + ZR ** E0
               ON SIZE ERROR DISPLAY "L5 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L5 NO SIZE ERROR"
           END-COMPUTE.
           MOVE R2 TO R2-E
           DISPLAY "L5 R2 " R2-E.
           EXIT PROGRAM.
       END PROGRAM G85F0403.
      *>--- test
      *> id: g85_bf14_02
      *> rules: [1985-GR-VI.6.4.2-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.2 GR2 - division by zero terminates the arithmetic
      *> operation and causes a size error condition, in every DIVIDE
      *> format and in a COMPUTE expression; under ON SIZE ERROR the
      *> affected resultants keep their values. L1/L3/L5/L7 fail if no size
      *> error is raised; L2/L4/L6/L8 if any resultant is changed; L9/L10
      *> are the control (a non-zero divisor raises none and stores 06).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1402.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 12.
       01 B PIC 99 VALUE 30.
       01 Z PIC 9 VALUE 0.
       01 C PIC 99 VALUE 77.
       01 D PIC 99 VALUE 88.
       01 Q PIC 99 VALUE 11.
       01 R PIC 99 VALUE 22.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  D-E PIC Z9.
       01  Q-E PIC Z9.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           DIVIDE Z INTO A B
               ON SIZE ERROR DISPLAY "L1 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L1 NO SIZE ERROR"
           END-DIVIDE.
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY "L2 " A-E " " B-E.
           DIVIDE 60 BY Z GIVING C D
               ON SIZE ERROR DISPLAY "L3 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L3 NO SIZE ERROR"
           END-DIVIDE.
           MOVE C TO C-E
           MOVE D TO D-E
           DISPLAY "L4 " C-E " " D-E.
           DIVIDE Z INTO 60 GIVING Q REMAINDER R
               ON SIZE ERROR DISPLAY "L5 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L5 NO SIZE ERROR"
           END-DIVIDE.
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY "L6 " Q-E " " R-E.
           COMPUTE C = A + 60 / Z
               ON SIZE ERROR DISPLAY "L7 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L7 NO SIZE ERROR"
           END-COMPUTE.
           MOVE C TO C-E
           DISPLAY "L8 " C-E.
           DIVIDE 2 INTO A
               ON SIZE ERROR DISPLAY "L9 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L9 NO SIZE ERROR"
           END-DIVIDE.
           MOVE A TO A-E
           DISPLAY "L10 " A-E.
           EXIT PROGRAM.
       END PROGRAM G85BF1402.
      *>--- test
      *> id: 1985-GR-VI_6_4_2-3
      *> rules: [1985-GR-VI.6.4.2-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.2 GR3 (COMMON OPTIONS AND RULES FOR STATEMENTS).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 90.
       01 E PIC 99 VALUE 10.
       01 B PIC 99 USAGE BINARY VALUE 50.
       01 C PIC 99 VALUE 99.
       01 D PIC 99.
       01 G1.
           05 X PIC 99 VALUE 60.
           05 Y PIC 99 VALUE 10.
       01 G2.
           05 X PIC 99 VALUE 50.
           05 Y PIC 99 VALUE 20.
       01  A-E PIC Z9.
       01  E-E PIC Z9.
       01  D-E PIC Z9.
       01  C-E PIC Z9.
       01  X-E1 PIC Z9.
       01  Y-E1 PIC Z9.
       PROCEDURE DIVISION.
       P1.
           ADD 20 TO A E
               ON SIZE ERROR
               DISPLAY "SIZE ERROR 1"
               NOT ON SIZE ERROR
               DISPLAY "NO SIZE ERROR 1"
           END-ADD.
           MOVE A TO A-E
           DISPLAY A-E.
           MOVE E TO E-E
           DISPLAY E-E.
           ADD 60 TO B
               ON SIZE ERROR
               DISPLAY "SIZE ERROR 2"
           END-ADD.
           MOVE B TO D.
           MOVE D TO D-E
           DISPLAY D-E.
           ADD 0.6 TO C ROUNDED
               ON SIZE ERROR
               DISPLAY "SIZE ERROR 3"
           END-ADD.
           MOVE C TO C-E
           DISPLAY C-E.
           ADD 1 TO D
               ON SIZE ERROR
               DISPLAY "SIZE ERROR 4"
               NOT ON SIZE ERROR
               DISPLAY "NO SIZE ERROR 4"
           END-ADD.
           MOVE D TO D-E
           DISPLAY D-E.
           ADD CORRESPONDING G1 TO G2
               ON SIZE ERROR
                   MOVE X OF G2 TO X-E1
                   MOVE Y OF G2 TO Y-E1
                   DISPLAY "SIZE ERROR 5 " X-E1 " " Y-E1
           END-ADD.
           EXIT PROGRAM.
       END PROGRAM SZERR.
      *>--- test
      *> id: pb5484_no_phrase_size_error_continues
      *> rules: [1985-GR-VI.6.4.2-3, 1985-GR-VI.6.4.2-1, 1985-GR-VI.6.4.2-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5484. §1985:VI.6.4.2 p3: "If the ON SIZE ERROR
      *> phrase is not specified and a size error condition exists
      *> after the execution of the arithmetic operations specified by
      *> an arithmetic statement, the values of the affected resultant
      *> identifiers are undefined. The values of resultant
      *> identifiers for which no size error condition exists are the
      *> same as they would have been if the size error condition had
      *> not resulted for any of the resultant identifiers. After
      *> completion of the arithmetic operations, control is
      *> transferred to the end of the arithmetic statement". A zero
      *> divisor (GR2: "Division by zero always terminates the
      *> arithmetic operation and always causes a size error
      *> condition") and an exponentiation-rule violation (GR1) are
      *> size error conditions like any other, and §1985:B.2.2 item
      *> 45 says what follows: "the program will continue and the
      *> value of any affected resultant identifier is undefined".
      *> Its explanation (paragraph 2.2B item 8) is this program's
      *> STATEMENT-1 and STATEMENT-2: DIGIT2 is defined as 10 after
      *> STATEMENT-1, and the program continues after both.
      *>
      *> Only DEFINED values are displayed: an affected resultant's
      *> value is undefined, so it is never shown. Each leg fails if
      *> the size error ends the run unit (every line after it is
      *> missing; before kb/Work PB5484 the zero divisor and the
      *> exponentiation violation ended it, EC-SIZE-...  fatal, as the
      *> 2002+ fatal exception condition does), if control leaves the
      *> statement for anything but its end (the sentence's next
      *> statement, the IF's next statement, the next paragraph), or
      *> if an unaffected resultant is not stored (DIGIT2 = 10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5484A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DIGIT1      PIC 9  VALUE 9.
       01  DIGIT2      PIC 99 VALUE 9.
       01  VALUE-ZERO  PIC 9  VALUE 0.
       01  NEG4        PIC S9 VALUE -4.
       01  HALF        PIC 9V9 VALUE 0.5.
       01  R1          PIC S99V99 VALUE 0.
       01  R2          PIC 99 VALUE 0.
       01  FLAG        PIC 9 VALUE 1.
       01  DIGIT2-E PIC Z9.
       01  R2-E PIC Z9.
       PROCEDURE DIVISION.
       STATEMENT-1.
           ADD +1 TO DIGIT1 DIGIT2.
           MOVE DIGIT2 TO DIGIT2-E
           DISPLAY "DIGIT2 " DIGIT2-E.
       STATEMENT-2.
           DIVIDE VALUE-ZERO INTO DIGIT1 DIGIT2.
           DISPLAY "AFTER STATEMENT-2".
       ZERO-BASE.
           COMPUTE R1 = VALUE-ZERO ** 0 DISPLAY "SAME SENTENCE".
       NO-REAL-RESULT.
           IF FLAG = 1
               COMPUTE R1 = NEG4 ** HALF
               DISPLAY "INSIDE THE IF".
       NESTED-QUOTIENT.
           COMPUTE R1 = 1 + 5 / VALUE-ZERO.
           DISPLAY "AFTER NESTED QUOTIENT".
       DIVIDE-REMAINDER.
           DIVIDE 7 BY VALUE-ZERO GIVING R1 REMAINDER R2.
           DISPLAY "AFTER REMAINDER".
       NEXT-STATEMENT.
           MOVE 0 TO R2.
           ADD 3 TO R2.
           MOVE R2 TO R2-E
           DISPLAY "R2 " R2-E.
           EXIT PROGRAM.
       END PROGRAM PB5484A.
      *>--- test
      *> id: pb5501_size_error_in_condition_continues
      *> rules: [1985-GR-VI.6.4.2-3, 1985-GR-VI.6.4.2-2, 1985-GR-VI.6.4.2-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5501. A size error in a CONDITION: an arithmetic
      *> expression in a relation or a sign condition whose evaluation
      *> divides by zero (§1985:VI.6.4.2 GR2: "Division by zero always
      *> terminates the arithmetic operation and always causes a size
      *> error condition") or violates the exponentiation rules (GR1).
      *> The condition has no resultant identifier and no ON SIZE
      *> ERROR phrase, and §1985:B.2.2 item 45 says what follows: "If
      *> a size error condition occurs and an ON SIZE ERROR phrase has
      *> not been specified, the program will continue". The 1985 text
      *> gives the relation no truth value, which is the implementor's
      *> to choose (docs/conformance DOC-A.1-70): a relation or sign
      *> condition whose expression cannot be evaluated is false, and a
      *> logical NOT outside it inverts that.
      *>
      *> Only the program's continuing is the standard's: the truth
      *> values below are this implementation's determination, and a
      *> condition with no size error (IF 7) keeps its true value. The
      *> expression may sit inside a function argument (IF 8; the 1989
      *> intrinsic function module).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5501A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B    PIC 9 VALUE 5.
       01  Z    PIC 9 VALUE 0.
       01  N    PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF B / Z > 1 DISPLAY "1 T" ELSE DISPLAY "1 F".
           IF B / Z NOT > 1 DISPLAY "2 T" ELSE DISPLAY "2 F".
           IF NOT B / Z > 1 DISPLAY "3 T" ELSE DISPLAY "3 F".
           IF B / Z IS POSITIVE DISPLAY "4 T" ELSE DISPLAY "4 F".
           IF Z ** 0 = 1 DISPLAY "5 T" ELSE DISPLAY "5 F".
           IF B / Z > 1 OR B = 5 DISPLAY "6 T" ELSE DISPLAY "6 F".
           PERFORM UNTIL N > 2 OR B / Z > 1
              ADD 1 TO N
           END-PERFORM.
           MOVE N TO N-E
           DISPLAY "N " N-E.
           IF B / 1 > 1 DISPLAY "7 T" ELSE DISPLAY "7 F".
           IF FUNCTION INTEGER (B / Z) > 1 DISPLAY "8 T"
               ELSE DISPLAY "8 F".
           DISPLAY "AFTER".
           EXIT PROGRAM.
       END PROGRAM PB5501A.
      *>--- test
      *> id: 1985-GR-VI_6_4_2-p2
      *> rules: [1985-GR-VI.6.4.2-p2, 1985-GR-VI.6.4.2-p3, 1985-GR-VI.6.4.2-p4, 1985-GR-VI.6.4.2-p5, 1985-GR-VI.6.4.4-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.2 p2; §1985:VI.6.4.2 p3; §1985:VI.6.4.2 p4;
      *> §1985:VI.6.4.2 p5; §1985:VI.6.4.4 p1 (COMMON OPTIONS AND RULES
      *> FOR STATEMENTS). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-11.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-11 probe a2-size-error-control (PB5453), fixed, --std 85.
      * VI.6.4.2 p2: ON SIZE ERROR -> affected resultants unchanged,
      *   unaffected stored, handler runs after the operations, an
      *   explicit transfer (GO TO) in it is obeyed, otherwise control
      *   goes to the end and NOT ON SIZE ERROR is ignored.
      * VI.6.4.2 p3: no ON SIZE ERROR -> unaffected stored, control to
      *   the end, NOT ON SIZE ERROR ignored (affected value undefined,
      *   so never shown).
      * VI.6.4.2 p4: no size error -> ON SIZE ERROR ignored; NOT ON
      *   SIZE ERROR runs (a GO TO in it is obeyed), else control to
      *   the end of the statement.
      * VI.6.4.2 p5: ADD/SUBTRACT CORRESPONDING -> the handler runs
      *   only after every individual operation.
      *   (L7: 10 - (-95) = 105 exceeds X OF G2; Y gets 10 - 5.)
      * VI.6.4.4 p1: ADD, COMPUTE, DIVIDE, MULTIPLY and SUBTRACT are
      *   the arithmetic statements: each takes ON SIZE ERROR.
      * Expected:
      *   L1 SE A=98 B=15
      *   L2 GOTO-SE
      *   L3 END B=20
      *   L4 NOSE A=99
      *   L5 GOTO-NOSE
      *   L6 END A=00
      *   L7 SE X=10 Y=05
      *   L8 SE-ADD SE-SUB SE-MUL SE-DIV SE-CMP
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A2SIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 99 VALUE 98.
       01  B       PIC 99 VALUE 10.
       01  M       PIC X(40) VALUE SPACES.
       01  G1.
           05  X   PIC S99 VALUE -95.
           05  Y   PIC 99 VALUE 05.
       01  G2.
           05  X   PIC 99 VALUE 10.
           05  Y   PIC 99 VALUE 10.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  X-E1 PIC Z9.
       01  Y-E1 PIC Z9.
       PROCEDURE DIVISION.
       L1-PARA.
           ADD 5 TO A B
               ON SIZE ERROR
               MOVE A TO A-E
               MOVE B TO B-E
               DISPLAY "L1 SE A=" A-E " B=" B-E
               NOT ON SIZE ERROR
               DISPLAY "L1 WRONG NOSE"
           END-ADD.
       L2-PARA.
           ADD 5 TO A
               ON SIZE ERROR GO TO L2-TARGET
           END-ADD.
           DISPLAY "L2 WRONG FELL THROUGH".
       L2-TARGET.
           DISPLAY "L2 GOTO-SE".
       L3-PARA.
           ADD 5 TO A B
               NOT ON SIZE ERROR
               DISPLAY "L3 WRONG NOSE"
           END-ADD.
           MOVE B TO B-E
           DISPLAY "L3 END B=" B-E.
       L4-PARA.
           MOVE 98 TO A.
           ADD 1 TO A
               ON SIZE ERROR
               DISPLAY "L4 WRONG SE"
               NOT ON SIZE ERROR
               MOVE A TO A-E
               DISPLAY "L4 NOSE A=" A-E
           END-ADD.
       L5-PARA.
           MOVE 0 TO A.
           ADD 1 TO A
               ON SIZE ERROR
               DISPLAY "L5 WRONG SE"
               NOT ON SIZE ERROR GO TO L5-TARGET
           END-ADD.
           DISPLAY "L5 WRONG FELL THROUGH".
       L5-TARGET.
           DISPLAY "L5 GOTO-NOSE".
       L6-PARA.
           MOVE 1 TO A.
           SUBTRACT 1 FROM A
               ON SIZE ERROR
               DISPLAY "L6 WRONG SE"
           END-SUBTRACT.
           MOVE A TO A-E
           DISPLAY "L6 END A=" A-E.
       L7-PARA.
           SUBTRACT CORRESPONDING G1 FROM G2
               ON SIZE ERROR
               MOVE X OF G2 TO X-E1
               MOVE Y OF G2 TO Y-E1
               DISPLAY "L7 SE X=" X-E1
                   " Y=" Y-E1
               NOT ON SIZE ERROR
               DISPLAY "L7 WRONG NOSE"
           END-SUBTRACT.
       L8-PARA.
           MOVE 99 TO A.
           ADD 1 TO A ON SIZE ERROR
               STRING M DELIMITED BY "  " " SE-ADD" DELIMITED BY SIZE
                   INTO M END-STRING
           END-ADD.
           MOVE 0 TO A.
           SUBTRACT 100 FROM A ON SIZE ERROR
               STRING M DELIMITED BY "  " " SE-SUB" DELIMITED BY SIZE
                   INTO M END-STRING
           END-SUBTRACT.
           MOVE 50 TO A.
           MULTIPLY 2 BY A ON SIZE ERROR
               STRING M DELIMITED BY "  " " SE-MUL" DELIMITED BY SIZE
                   INTO M END-STRING
           END-MULTIPLY.
           MOVE 0 TO B.
           DIVIDE B INTO A ON SIZE ERROR
               STRING M DELIMITED BY "  " " SE-DIV" DELIMITED BY SIZE
                   INTO M END-STRING
           END-DIVIDE.
           COMPUTE A = 99 + 1 ON SIZE ERROR
               STRING M DELIMITED BY "  " " SE-CMP" DELIMITED BY SIZE
                   INTO M END-STRING
           END-COMPUTE.
           DISPLAY "L8" M.
           EXIT PROGRAM.
       END PROGRAM A2SIZE.
      *>--- test
      *> id: 1985-GR-VI_6_4_3-3
      *> rules: [1985-GR-VI.6.4.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.4.3 GR3 (THE CORRESPONDING PHRASE): "The description of
      *> D1 and D2 must not contain level-number 66, 77, or 88 or the USAGE
      *> IS INDEX clause." The rule governs MOVE, ADD and SUBTRACT
      *> CORRESPONDING alike. This program MOVEs CORRESPONDING a level-66
      *> RENAMES (a group item, §1985:VI.5.11.4 GR1) to a group, which the
      *> rule forbids, and also MOVEs CORRESPONDING a group to a level-66
      *> receiver. WiseOwl refuses each at 85 with COBOL1757; a compiler
      *> that accepts either one fails. The control, G1 in place of R, is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORR66G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A PIC X VALUE "P".
           05  B PIC X VALUE "S".
       66  R RENAMES A OF G1 THRU B OF G1.
       01  G2.
           05  A PIC X VALUE "R".
       PROCEDURE DIVISION.
       P1.
           MOVE CORRESPONDING G1 TO G2.
           MOVE CORRESPONDING R TO G2.
           MOVE CORRESPONDING G2 TO R.
           DISPLAY A OF G2.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_6_4_3-3-usage-index
      *> rules: [1985-GR-VI.6.4.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.4.3 GR3 (THE CORRESPONDING PHRASE): "The description of
      *> D1 and D2 must not contain level-number 66, 77, or 88 or the USAGE
      *> IS INDEX clause." The group GI below is described USAGE IS INDEX
      *> (the clause on a group applies to every item under it), and it is
      *> the receiving group of an ADD CORRESPONDING and the sending group
      *> of a SUBTRACT CORRESPONDING, the two arithmetic spellings of the
      *> rule. WiseOwl refuses each at 85 with COBOL1757; a compiler that
      *> accepts either one fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRIXG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GI USAGE IS INDEX.
           05  X1.
       01  G2.
           05  X1 PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           ADD CORRESPONDING G2 TO GI.
           SUBTRACT CORRESPONDING GI FROM G2.
           STOP RUN.
      *>--- test
      *> id: pb5630-subordinate-group-of-index-group
      *> rules: [1985-GR-VI.6.4.3-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.3 GR3: "The description of D1 and D2 must not contain
      *> level-number 66, 77, or 88 or the USAGE IS INDEX clause." The USAGE
      *> clause written at a group level "applies to each elementary item in
      *> the group" (§1985:VI.5.14.4 GR1), not to a subordinate group: the
      *> entry of SUB below has no USAGE clause, so SUB is a legal operand of
      *> CORRESPONDING at 85 (kb/Work PB5630). No pair corresponds, so each
      *> statement transfers nothing and the program displays OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5630.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GI USAGE IS INDEX.
           05  SUB.
               10  Y1.
       01  G2.
           05  Z1 PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           ADD CORRESPONDING SUB OF GI TO G2.
           MOVE CORRESPONDING SUB OF GI TO G2.
           SUBTRACT CORRESPONDING G2 FROM SUB OF GI.
           DISPLAY "OK".
           EXIT PROGRAM.
       END PROGRAM PB5630.
      *>--- test
      *> id: 1985-GR-VI_6_4_3-4
      *> rules: [1985-GR-VI.6.4.3-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.3 GR4 (COMMON OPTIONS AND RULES FOR STATEMENTS).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 A PIC X(3) VALUE "AAA".
           05 B PIC X(3) VALUE "BBB".
           05 C REDEFINES B PIC X(3).
           05 D PIC X(3) OCCURS 2 TIMES.
           05 E.
               10 F PIC X(3) VALUE "FFF".
           05 H REDEFINES E.
               10 K PIC X(3).
           05 M OCCURS 2 TIMES.
               10 P PIC X(3).
           05 T PIC X(3) VALUE "TTT".
       66 S RENAMES A OF G1.
       01 G2.
           05 A PIC X(3) VALUE "ZZZ".
           05 C PIC X(3) VALUE "ZZZ".
           05 D PIC X(3) VALUE "ZZZ".
           05 H.
               10 K PIC X(3) VALUE "ZZZ".
           05 M.
               10 P PIC X(3) VALUE "ZZZ".
           05 S PIC X(3) VALUE "ZZZ".
           05 T PIC X(3) VALUE "ZZZ".
       PROCEDURE DIVISION.
       P1.
           MOVE "DDD" TO D OF G1 (1) D OF G1 (2).
           MOVE "PPP" TO P OF G1 (1) P OF G1 (2).
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY A OF G2.
           DISPLAY C OF G2.
           DISPLAY D OF G2.
           DISPLAY K OF G2.
           DISPLAY P OF G2.
           DISPLAY S OF G2.
           DISPLAY T OF G2.
           EXIT PROGRAM.
       END PROGRAM CORRTEST.
      *>--- test
      *> id: g85_bf04_05
      *> rules: [1985-GR-VI.6.4.3-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.4.3 GR4 - ADD and SUBTRACT CORRESPONDING ignore
      *> REDEFINES, RENAMES, OCCURS and USAGE INDEX subordinates
      * G1's subordinates C (REDEFINES), D (OCCURS), H/K (REDEFINES and
      * its subordinate), M/P (OCCURS and its subordinate), X1 (USAGE IS
      * INDEX) and the level-66 S (RENAMES) are "ignored, as well as
      * those data items subordinate to" them; A, E/F and T pair with
      * G2's (VI.6.4.3 GR1, GR2) and are added (VI.6.6.4 GR3). So ADD
      * gives A=1+100=101, F=3+100=103, T=4+100=104 and leaves C, D, K,
      * P, X1 and S at 100; SUBTRACT CORRESPONDING takes the same three
      * back to 100 and again leaves the ignored items alone. An
      * implementation that paired any ignored item answers other than
      * 100 for it (C 102, D 105, K 103, P 106, S 101).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0405.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 A PIC 9(3) VALUE 1.
           05 B PIC 9(3) VALUE 2.
           05 C REDEFINES B PIC 9(3).
           05 D PIC 9(3) OCCURS 2 TIMES.
           05 E.
               10 F PIC 9(3) VALUE 3.
           05 H REDEFINES E.
               10 K PIC 9(3).
           05 M OCCURS 2 TIMES.
               10 P PIC 9(3).
           05 X1 USAGE IS INDEX.
           05 T PIC 9(3) VALUE 4.
       66 S RENAMES A OF G1.
       01 G2.
           05 A PIC 9(3) VALUE 100.
           05 C PIC 9(3) VALUE 100.
           05 D PIC 9(3) VALUE 100.
           05 E.
               10 F PIC 9(3) VALUE 100.
           05 H.
               10 K PIC 9(3) VALUE 100.
           05 M.
               10 P PIC 9(3) VALUE 100.
           05 X1 PIC 9(3) VALUE 100.
           05 S PIC 9(3) VALUE 100.
           05 T PIC 9(3) VALUE 100.
       01  A-E1 PIC ZZ9.
       01  C-E1 PIC ZZ9.
       01  D-E1 PIC ZZ9.
       01  F-E1 PIC ZZ9.
       01  K-E1 PIC ZZ9.
       01  P-E1 PIC ZZ9.
       01  X1-E1 PIC ZZ9.
       01  S-E1 PIC ZZ9.
       01  T-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO D OF G1 (1) D OF G1 (2).
           MOVE 6 TO P OF G1 (1) P OF G1 (2).
           ADD CORRESPONDING G1 TO G2.
           MOVE A OF G2 TO A-E1
           MOVE C OF G2 TO C-E1
           MOVE D OF G2 TO D-E1
           MOVE F OF G2 TO F-E1
           MOVE K OF G2 TO K-E1
           DISPLAY "ADD A=" A-E1 " C=" C-E1 " D=" D-E1
               " F=" F-E1 " K=" K-E1.
           MOVE P OF G2 TO P-E1
           MOVE X1 OF G2 TO X1-E1
           MOVE S OF G2 TO S-E1
           MOVE T OF G2 TO T-E1
           DISPLAY "ADD P=" P-E1 " X1=" X1-E1 " S=" S-E1
               " T=" T-E1.
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE A OF G2 TO A-E1
           MOVE C OF G2 TO C-E1
           MOVE D OF G2 TO D-E1
           MOVE F OF G2 TO F-E1
           MOVE K OF G2 TO K-E1
           DISPLAY "SUB A=" A-E1 " C=" C-E1 " D=" D-E1
               " F=" F-E1 " K=" K-E1.
           MOVE P OF G2 TO P-E1
           MOVE X1 OF G2 TO X1-E1
           MOVE S OF G2 TO S-E1
           MOVE T OF G2 TO T-E1
           DISPLAY "SUB P=" P-E1 " X1=" X1-E1 " S=" S-E1
               " T=" T-E1.
           EXIT PROGRAM.
       END PROGRAM G85BF0405.
