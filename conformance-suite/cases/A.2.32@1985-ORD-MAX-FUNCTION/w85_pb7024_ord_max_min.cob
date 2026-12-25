      *>--- conformance-case
      *> id: w85_pb7024_ord_max_min
      *> rules: [1989-GR-A.2.32.1-p1, 1989-AR-A.2.32.3-1,
      *>    1989-RV-A.2.32.4-1, 1989-RV-A.2.32.4-2, 1989-RV-A.2.32.4-3,
      *>    1989-GR-A.2.33.1-p1, 1989-AR-A.2.33.3-1,
      *>    1989-RV-A.2.33.4-1, 1989-RV-A.2.33.4-2, 1989-RV-A.2.33.4-3,
      *>    1989-RV-A.2.23.4-1, 1989-RV-A.2.27.4-1,
      *>    2014-RV-15.6-T22.60, 2014-RV-15.6-T22.61, 2014-RV-15.66.3-1,
      *>    2014-RV-15.66.3-3, 2014-RV-15.66.3-2, 2014-RV-15.67.3-1]
      *> accept: [85, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.32.1 p1, §1989:A.2.33.1 p1: ORD-MAX and ORD-MIN
      *> return "the ordinal number" of the greatest and the least
      *> argument; AR1 of each: the arguments are of one class; RV1
      *> its position "in the argument-1 series"; RV2 the comparisons
      *> follow "the rules for simple conditions"; RV3 a tie returns
      *> the leftmost. kb/Work PB7024: the portable form of g85_f33_04,
      *> g85_f33_05, g85_f37_05, g85_f37_06, g85_f38_06, g85_bf40_05,
      *> g85_bf40_06 and 1989-GR-A_2_32_1-p1, -A_2_33_1-p1. Numeric
      *> arguments compare by algebraic value (§1985:VI.6.3.1.1.1 p1),
      *> under any sequence. Alphanumeric literals compare in the
      *> program collating sequence, an alphabet of literals: Z is 1,
      *> Y 2, X 3 (§1985:VI.4.5.4 GR4d.2), and a character it does not
      *> list, the space among them, follows every listed one
      *> (GR4d.3); the shorter operand is extended with spaces
      *> (§1985:VI.6.3.1.1.2 GRL2.2), so "Z" is greater than "ZY".
      *> §1989:A.2.23.4 RV1, §1989:A.2.27.4 RV1: MAX and MIN compare by
      *> the same rules, so MAX of the three letters is X and MIN is Z;
      *> a comparison of native character codes gives Z and X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85ORDMM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS MY-SEQ.
       SPECIAL-NAMES.
           ALPHABET MY-SEQ IS "Z" "Y" "X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N   PIC S9(9).
       01 OK  PIC 9 VALUE 1.
       01 X1  PIC X.
       PROCEDURE DIVISION.
       P0.
           COMPUTE N = FUNCTION ORD-MAX (1, 9, 3).
           IF N = 2 DISPLAY "OK   ORD-MAX numeric"
           ELSE MOVE 0 TO OK DISPLAY "FAIL ORD-MAX numeric".
           COMPUTE N = FUNCTION ORD-MAX (-5, -2.5, -7).
           IF N = 2 DISPLAY "OK   ORD-MAX algebraic value"
           ELSE MOVE 0 TO OK DISPLAY "FAIL ORD-MAX algebraic value".
           COMPUTE N = FUNCTION ORD-MAX (3, 9, 9).
           IF N = 2 DISPLAY "OK   ORD-MAX tie is the leftmost"
           ELSE MOVE 0 TO OK
               DISPLAY "FAIL ORD-MAX tie is the leftmost".
           COMPUTE N = FUNCTION ORD-MAX ("Z" "X" "Y").
           IF N = 2 DISPLAY "OK   ORD-MAX program sequence"
           ELSE MOVE 0 TO OK DISPLAY "FAIL ORD-MAX program sequence".
           COMPUTE N = FUNCTION ORD-MAX ("Y" "X" "X").
           IF N = 2 DISPLAY "OK   ORD-MAX alphanumeric tie"
           ELSE MOVE 0 TO OK
               DISPLAY "FAIL ORD-MAX alphanumeric tie".
           COMPUTE N = FUNCTION ORD-MAX ("ZY" "Z").
           IF N = 2 DISPLAY "OK   ORD-MAX space-extended operand"
           ELSE MOVE 0 TO OK
               DISPLAY "FAIL ORD-MAX space-extended operand".
           COMPUTE N = FUNCTION ORD-MAX ("X").
           IF N = 1 DISPLAY "OK   ORD-MAX one argument"
           ELSE MOVE 0 TO OK DISPLAY "FAIL ORD-MAX one argument".
           COMPUTE N = FUNCTION ORD-MIN (4, 9, 3).
           IF N = 3 DISPLAY "OK   ORD-MIN numeric"
           ELSE MOVE 0 TO OK DISPLAY "FAIL ORD-MIN numeric".
           COMPUTE N = FUNCTION ORD-MIN (-5, -2.5, -7).
           IF N = 3 DISPLAY "OK   ORD-MIN algebraic value"
           ELSE MOVE 0 TO OK DISPLAY "FAIL ORD-MIN algebraic value".
           COMPUTE N = FUNCTION ORD-MIN (5, 1, 1).
           IF N = 2 DISPLAY "OK   ORD-MIN tie is the leftmost"
           ELSE MOVE 0 TO OK
               DISPLAY "FAIL ORD-MIN tie is the leftmost".
           COMPUTE N = FUNCTION ORD-MIN ("X" "Z" "Y").
           IF N = 2 DISPLAY "OK   ORD-MIN program sequence"
           ELSE MOVE 0 TO OK DISPLAY "FAIL ORD-MIN program sequence".
           COMPUTE N = FUNCTION ORD-MIN ("Y" "Z" "Z").
           IF N = 2 DISPLAY "OK   ORD-MIN alphanumeric tie"
           ELSE MOVE 0 TO OK
               DISPLAY "FAIL ORD-MIN alphanumeric tie".
           COMPUTE N = FUNCTION ORD-MIN ("Z" "ZY").
           IF N = 2 DISPLAY "OK   ORD-MIN space-extended operand"
           ELSE MOVE 0 TO OK
               DISPLAY "FAIL ORD-MIN space-extended operand".
           MOVE FUNCTION MAX ("Z" "X" "Y") TO X1.
           IF X1 = "X" DISPLAY "OK   MAX program sequence"
           ELSE MOVE 0 TO OK DISPLAY "FAIL MAX program sequence".
           MOVE FUNCTION MIN ("X" "Z" "Y") TO X1.
           IF X1 = "Z" DISPLAY "OK   MIN program sequence"
           ELSE MOVE 0 TO OK DISPLAY "FAIL MIN program sequence".
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           STOP RUN.
