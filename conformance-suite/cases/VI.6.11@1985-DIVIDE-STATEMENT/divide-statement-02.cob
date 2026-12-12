      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_11_4-3
      *> rules: [1985-GR-VI.6.11.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.11.4 GR3 (THE DIVIDE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DIVTST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01 A PIC 9(3) VALUE 20.
000700 01 B PIC 9(3) VALUE 4.
000800 01 C PIC 9(3) VALUE 0.
       01  C-E PIC ZZ9.
000900 PROCEDURE DIVISION.
001000 P1.
001100     DIVIDE A BY B GIVING C.
           MOVE C TO C-E
001200     DISPLAY C-E.
001300     DIVIDE 60 BY 3 GIVING C.
           MOVE C TO C-E
001400     DISPLAY C-E.
001500     EXIT PROGRAM.
       END PROGRAM DIVTST.
      *>--- test
      *> id: 1985-GR-VI_6_11_4-5
      *> rules: [1985-GR-VI.6.11.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.11.4 GR5 (THE DIVIDE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVFIVE.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 17.
       01 B PIC 9 VALUE 5.
       01 Q PIC 99.
       01 R PIC 99.
       01  Q-E PIC Z9.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           DIVIDE A BY B GIVING Q REMAINDER R.
           MOVE Q TO Q-E
           DISPLAY Q-E.
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM DIVFIVE.
      *>--- test
      *> id: 1985-GR-VI_6_11_4-6
      *> rules: [1985-GR-VI.6.11.4-6]
      *> accept: [85]
      *>---
      *> §1985:VI.6.11.4 GR6 (THE DIVIDE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVREM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DIVIDEND PIC 99 VALUE 11.
       01  WS-DIVISOR  PIC 9  VALUE 3.
       01  WS-QUOT     PIC 9.
       01  WS-REM      PIC 9.
       01  WS-QUOT-E PIC X.
       01  WS-REM-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE WS-DIVISOR INTO WS-DIVIDEND
               GIVING WS-QUOT ROUNDED REMAINDER WS-REM.
           MOVE WS-QUOT TO WS-QUOT-E
           DISPLAY WS-QUOT-E.
           MOVE WS-REM TO WS-REM-E
           DISPLAY WS-REM-E.
           EXIT PROGRAM.
       END PROGRAM DIVREM.
      *>--- test
      *> id: pb5182-unsigned-quotient-remainder-1985
      *> rules: [1985-GR-VI.6.11.4-6]
      *> accept: [85]
      *>---
      *> §1985:VI.6.11.4 GR6: "This intermediate field is defined as a
      *> numeric field which contains the same number of digits, the same
      *> decimal point location, and the same presence or absence of a
      *> sign as the quotient (identifier-3)." The remainder is
      *> "the result of subtracting the product of the quotient
      *> (identifier-3) and the divisor from the dividend".
      *> An UNSIGNED identifier-3 holds the absolute value of a negative
      *> quotient (§1985:VI.6.19.4), so -11 / 3 into PIC 9 gives
      *> quotient 3 and remainder -11 - 3 x 3 = -20; the same into a
      *> signed or sign-bearing edited item gives quotient -3 and
      *> remainder -11 - (-3 x 3) = -2; ROUNDED does not change the
      *> intermediate field (quotient -3.67 truncated, 3 unsigned).
      *> Each leg fails if the subsidiary quotient is signed whatever
      *> identifier-3 is, as at 2002 and later.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5182A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DVD     PIC S99 VALUE -11.
       01  QU      PIC 9.
       01  QR      PIC 9.
       01  QE      PIC Z9.
       01  QS      PIC S9.
       01  QM      PIC -9.
       01  QD      PIC 9V9.
       01  RM      PIC S99.
       01  NQ      PIC S9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE DVD BY 3 GIVING QU REMAINDER RM.
           IF QU = 3 AND RM = -20
               DISPLAY "U OK"
           ELSE
               DISPLAY "U BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QR ROUNDED REMAINDER RM.
           IF QR = 4 AND RM = -20
               DISPLAY "UR OK"
           ELSE
               DISPLAY "UR BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QE REMAINDER RM.
           MOVE QE TO NQ
           IF NQ = 3 AND RM = -20
               DISPLAY "E OK"
           ELSE
               DISPLAY "E BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QS REMAINDER RM.
           IF QS = -3 AND RM = -2
               DISPLAY "S OK"
           ELSE
               DISPLAY "S BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QM REMAINDER RM.
           MOVE QM TO NQ
           IF NQ = -3 AND RM = -2
               DISPLAY "M OK"
           ELSE
               DISPLAY "M BAD"
           END-IF.
           DIVIDE DVD BY 3 GIVING QD REMAINDER RM.
           IF QD = 3.6 AND RM = -21
               DISPLAY "D OK"
           ELSE
               DISPLAY "D BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB5182A.
      *>--- test
      *> id: g85_f04_04
      *> rules: [1985-GR-VI.6.11.4-7, 1985-GR-VI.6.11.4-8]
      *> accept: [85]
      *>---
      *> §1985:VI.6.11.4 GR7 - "the accuracy of the REMAINDER data item
      *> (identifier-4) is defined by the calculation described above.
      *> Appropriate decimal alignment and truncation (not rounding) will
      *> be performed". GR6 defines the calculation: dividend minus
      *> quotient (identifier-3) times divisor, and with ROUNDED "the
      *> quotient used to calculate the remainder is an intermediate field
      *> which contains the quotient of the DIVIDE statement, truncated
      *> rather than rounded". A: 1 / 13 into 9V99 is 0.07 (truncated,
      *> §1985:VI.6.4.1), remainder 1 - 0.91 = 0.09; into 9V9 it truncates
      *> to 0.0 (rounding would give 0.1): "A 007 00". B: the same into
      *> 9V999 aligns with zero fill: "B 007 0090". C: Q ROUNDED is 0.08
      *> but the remainder uses 0.07, so 0.09: "C 008 009" (a remainder
      *> from the rounded quotient would be 1 - 1.04, negative).
      *> §1985:VI.6.11.4 GR8 - "If the size error occurs on the quotient,
      *> no remainder calculation is meaningful. Thus, the contents of the
      *> data items referenced by both identifier-3 and identifier-4 will
      *> remain unchanged." D: 500 / 2 = 250 into PIC 99; E: divide by
      *> zero (§1985:VI.6.4.2 GR2); both keep Q 11 and R 22 and run ON SIZE
      *> ERROR. "If the size error occurs in the remainder, the content of
      *> the data item referenced by identifier-4 remains unchanged" while
      *> the quotient is stored (GR4 stores it first; §1985:VI.6.4.2 p2
      *> unaffected resultants are stored): F: 99 / 50 is 1, remainder 49
      *> into PIC 9 is a size error, so Q4 is 1 and R4 keeps 3. Scaled
      *> items are shown through their groups (character positions only).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0404.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZR  PIC 9 VALUE 0.
       01  G-Q1.
           05  Q1  PIC 9V99 VALUE 0.
       01  G-R1.
           05  R1  PIC 9V9 VALUE 0.
       01  G-RB.
           05  RB  PIC 9V999 VALUE 0.
       01  G-R2.
           05  R2  PIC 9V99 VALUE 0.
       01  Q3  PIC 99 VALUE 11.
       01  R3  PIC 99 VALUE 22.
       01  Q4  PIC 9 VALUE 5.
       01  R4  PIC 9 VALUE 3.
       01  Q3-E PIC Z9.
       01  R3-E PIC Z9.
       01  Q4-E PIC X.
       01  R4-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE 13 INTO 1 GIVING Q1 REMAINDER R1.
           DISPLAY "A " G-Q1 " " G-R1.
           DIVIDE 13 INTO 1 GIVING Q1 REMAINDER RB.
           DISPLAY "B " G-Q1 " " G-RB.
           DIVIDE 13 INTO 1 GIVING Q1 ROUNDED REMAINDER R2.
           DISPLAY "C " G-Q1 " " G-R2.
           DIVIDE 2 INTO 500 GIVING Q3 REMAINDER R3
               ON SIZE ERROR DISPLAY "D SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "D NO SIZE ERROR"
           END-DIVIDE.
           MOVE Q3 TO Q3-E
           MOVE R3 TO R3-E
           DISPLAY "D " Q3-E " " R3-E.
           DIVIDE ZR INTO 5 GIVING Q3 REMAINDER R3
               ON SIZE ERROR DISPLAY "E SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "E NO SIZE ERROR"
           END-DIVIDE.
           MOVE Q3 TO Q3-E
           MOVE R3 TO R3-E
           DISPLAY "E " Q3-E " " R3-E.
           DIVIDE 50 INTO 99 GIVING Q4 REMAINDER R4
               ON SIZE ERROR DISPLAY "F SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F NO SIZE ERROR"
           END-DIVIDE.
           MOVE Q4 TO Q4-E
           MOVE R4 TO R4-E
           DISPLAY "F " Q4-E " " R4-E.
           EXIT PROGRAM.
       END PROGRAM G85F0404.
      *>--- test
      *> id: g85_f04_05
      *> rules: [1985-GR-VI.6.11.4-9]
      *> accept: [85]
      *>---
      *> §1985:VI.6.11.4 GR9 - "Additional rules and explanations relative
      *> to this statement are given under the appropriate paragraphs"
      *> (Scope of Statements, ROUNDED, ON SIZE ERROR, Multiple Results).
      *> Each referenced paragraph is exercised by a DIVIDE. M: format 1
      *> DIVIDE D INTO A B C ROUNDED, D = 0.3: A = 20 / 0.3 = 66.66..
      *> truncated to 66 (§1985:VI.6.4.1: truncation unless ROUNDED); B =
      *> 50 / 0.3 = 166.66.. exceeds PIC 99, a size error (§1985:VI.6.4.2
      *> GR3), so B keeps 50; C = 2 / 0.3 = 6.666.. ROUNDED into 999V9 is
      *> 6.7 ("increased by one in the low-order position whenever the most
      *> significant digit of the excess is greater than or equal to
      *> five"); the results for A and C are stored as if no size error
      *> occurred (§1985:VI.6.4.2 p2, §1985:VI.6.4.6 GR2 left to right)
      *> and the ON SIZE ERROR branch runs once after all are done. S1/S2:
      *> END-DIVIDE ends the statement inside an IF (Scope of Statements),
      *> so the DISPLAY after it belongs to the IF: S1 takes NOT ON SIZE
      *> ERROR, S2 takes ON SIZE ERROR, and both print their AFTER line. A
      *> compiler that made the trailing DISPLAY part of a phrase would drop
      *> one AFTER line. C is shown through its group G-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0405.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D   PIC 9V9 VALUE 0.3.
       01  ZR  PIC 9 VALUE 0.
       01  A   PIC 99 VALUE 20.
       01  B   PIC 99 VALUE 50.
       01  G-C.
           05  C   PIC 999V9 VALUE 2.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE D INTO A B C ROUNDED
               ON SIZE ERROR DISPLAY "M SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "M NO SIZE ERROR"
           END-DIVIDE.
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY "M " A-E " " B-E " " G-C.
           IF A > 0
               DIVIDE 2 INTO A
                   ON SIZE ERROR DISPLAY "S1 SIZE ERROR"
                   NOT ON SIZE ERROR DISPLAY "S1 NO SIZE ERROR"
               END-DIVIDE
               MOVE A TO A-E
               DISPLAY "S1 AFTER " A-E
           END-IF.
           IF A > 0
               DIVIDE ZR INTO A
                   ON SIZE ERROR DISPLAY "S2 SIZE ERROR"
                   NOT ON SIZE ERROR DISPLAY "S2 NO SIZE ERROR"
               END-DIVIDE
               MOVE A TO A-E
               DISPLAY "S2 AFTER " A-E
           END-IF.
           EXIT PROGRAM.
       END PROGRAM G85F0405.
      *>--- test
      *> id: 1985-SR-VI_6_11_3-3
      *> rules: [1985-SR-VI.6.11.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.11.3 SR3 (THE DIVIDE STATEMENT). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0805 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9(18) VALUE 10.
       01  C PIC V99 VALUE .50.
       PROCEDURE DIVISION.
       P1.
           DIVIDE A INTO B C.
           STOP RUN.
