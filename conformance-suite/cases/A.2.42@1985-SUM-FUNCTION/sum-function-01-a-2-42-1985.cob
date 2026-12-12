      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f33_08
      *> rules: [1989-AR-A.2.42.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.42.3 AR1 - argument-1 of class numeric: integer literals
      *> (line 1), numeric data items with a non-integer literal (line 2),
      *> a numeric table referenced with ALL (line 3) and arithmetic
      *> expressions (line 4), each accepted and summed (RV1). A refusal
      *> of any numeric form, or a wrong sum, fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3308.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-I1 PIC 9(2) VALUE 17.
       01 W-N1 PIC 9V9 VALUE 4.5.
       01 W-TBL VALUE "1234".
          05 W-EL PIC 9 OCCURS 4 TIMES.
       01 W-R PIC 9(2)V99.
       01 W-E PIC Z9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R = FUNCTION SUM (1 2 3).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R = FUNCTION SUM (W-N1 W-I1 2.25).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R = FUNCTION SUM (W-EL (ALL)).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R = FUNCTION SUM (W-I1 * 2, W-I1 / 4).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           EXIT PROGRAM.
       END PROGRAM G85F3308.
      *>--- test
      *> id: g85_bf05_09
      *> rules: [1989-FMT-A.2.42.2]
      *> accept: [85]
      *>---
      * §1989:A.2.42.2 - FUNCTION SUM ( { argument-1 } ... ) accepted
      *    with one, two and three arguments, an ALL subscript, and an
      *    ALL subscript beside a written argument; values from
      *    §1989:A.2.42.4 RV1 "The returned value is the sum of the
      *    arguments":
      * SUM1 (7) = 7; SUM2 (1.5 2.25) = 3.75; SUM3 (1 2 3) = 6;
      * SUM4 T (ALL) = 2.5 + 8 + 1 = 11.5; SUM5 (T (ALL) 10) = 21.5.
      * §1989:A.2.2 AR4 - the repeated argument as T (ALL): T = 2.50
      *    8.00 1.00, "as if each table element ... were specified".
      * Results are COMPUTEd into ZZZ9.9999, so a value shows as 4
      *    integer and 4 fraction positions with leading zeros as
      *    spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0509.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-TBL.
           02  T           PIC 9(2)V99 OCCURS 3 TIMES.
       01  E               PIC ZZZ9.9999.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE 2.50 TO T (1).
           MOVE 8.00 TO T (2).
           MOVE 1.00 TO T (3).
           COMPUTE E = FUNCTION SUM (7).
           DISPLAY "SUM1=" E.
           COMPUTE E = FUNCTION SUM (1.5 2.25).
           DISPLAY "SUM2=" E.
           COMPUTE E = FUNCTION SUM (1 2 3).
           DISPLAY "SUM3=" E.
           COMPUTE E = FUNCTION SUM (T (ALL)).
           DISPLAY "SUM4=" E.
           COMPUTE E = FUNCTION SUM (T (ALL) 10).
           DISPLAY "SUM5=" E.
           EXIT PROGRAM.
       END PROGRAM G85BF0509.
      *>--- test
      *> id: g85_bf40_08
      *> rules: [1989-RV-A.2.42.4-1, 1989-RV-A.2.42.4-2, 1989-RV-A.2.42.4-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.42.4 RV1 - the sum of the arguments (SUM1, SUM4,
      *> SUM5); §1989:A.2.42.4 RV2 - all-integer arguments give an
      *> integer, which §1989:A.2.3 lets stand where an integer operand
      *> is required: MOD takes integers only (§1989:A.2.28.3 AR1), and
      *> MOD(SUM(7 3) 4) is 10 mod 4 = 2 (SUM2; refusing it, or a
      *> non-integer, fails); §1989:A.2.42.4 RV3 - mixed arguments give
      *> a numeric value that keeps its fraction: 1.5 + 2.25 = 3.75
      *> (SUM3). SUM4 -5 + 3.5 + 2 = 0.5; SUM5 TE(ALL) 1+2+3+6 = 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4008.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEG20 PIC S9(2) VALUE -20.
       01 N1 PIC S9(3) VALUE -5.
       01 N2 PIC S9(3)V9 VALUE +3.5.
       01 N3 PIC 9(1) VALUE 2.
       01 R PIC -9(3).9(3).
       01 I PIC 9.
       01 TV PIC X(8) VALUE "01020306".
       01 T REDEFINES TV.
           05 TE PIC 99 OCCURS 4 TIMES.
       01  I-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION SUM (1 2 3).
           DISPLAY "SUM1 " R.
           COMPUTE I = FUNCTION MOD (FUNCTION SUM (7 3) 4).
           MOVE I TO I-E
           DISPLAY "SUM2 " I-E.
           COMPUTE R = FUNCTION SUM (1.5 2.25).
           DISPLAY "SUM3 " R.
           COMPUTE R = FUNCTION SUM (N1 N2 N3).
           DISPLAY "SUM4 " R.
           COMPUTE R = FUNCTION SUM (TE (ALL)).
           DISPLAY "SUM5 " R.
           EXIT PROGRAM.
       END PROGRAM G85BF4008.
      *>--- test
      *> id: 1989-RV-A_2_42_4-3
      *> rules: [1989-RV-A.2.42.4-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.42.4 RV3 (THE SUM FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION SUM (1.5 2.25).
           DISPLAY R.
           EXIT PROGRAM.
       END PROGRAM SUMT.
