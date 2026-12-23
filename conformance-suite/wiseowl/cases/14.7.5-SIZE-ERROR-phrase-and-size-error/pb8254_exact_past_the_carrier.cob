      *>--- conformance-case
      *> id: pb8254_exact_past_the_carrier
      *> rules: [GR-14.7.5-5, DOC-A.1-179, DOC-A.1-123, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8254. X and M hold the largest and the smallest
      *> value of a 16-byte binary item, 2 to the power 127 less 1 and
      *> the negative of 2 to the power 127. With size error checking
      *> off a sum, a difference, a negation or the value of a function
      *> that leaves that range is its exact value (DOC-A.1-179): a
      *> relation orders it, and a receiver that is too short holds its
      *> low-order digits (DOC-A.1-70). 2 to the power 127 is
      *> 170141183460469231731687303715884105728.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8254EX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(31) COMP-5.
       01 M PIC S9(31) COMP-5.
       01 R PIC S9(5).
       01 E PIC Z(9)9.
       01 T.
          05 TX PIC S9(31) COMP-5 OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (X) TO X.
           MOVE FUNCTION LOWEST-ALGEBRAIC (M) TO M.
           MOVE X TO TX (1) TX (2).
           COMPUTE R = X + 1.
           DISPLAY "C+    " R.
           COMPUTE R = M - 1.
           DISPLAY "C-    " R.
           COMPUTE R = - M.
           DISPLAY "NEG   " R.
           COMPUTE R = (X + 1) - X.
           DISPLAY "BACK  " R.
           ADD 1 X GIVING R.
           DISPLAY "ADDG  " R.
           MOVE 0 TO R.
           ADD X X X TO R.
           DISPLAY "ADDT  " R.
           SUBTRACT X FROM M GIVING R.
           DISPLAY "SUBG  " R.
           MOVE 0 TO R.
           SUBTRACT X X FROM R.
           DISPLAY "SUBF  " R.
           COMPUTE R = FUNCTION ABS (M).
           DISPLAY "ABS   " R.
           COMPUTE R = FUNCTION SUM (X 1).
           DISPLAY "SUM   " R.
           COMPUTE R = FUNCTION SUM (TX (ALL)).
           DISPLAY "SUMT  " R.
           COMPUTE R = FUNCTION RANGE (X M).
           DISPLAY "RANGE " R.
           COMPUTE R = FUNCTION MEDIAN (X X).
           DISPLAY "MEDIA " R.
           COMPUTE R = FUNCTION MIDRANGE (X X).
           DISPLAY "MIDRA " R.
           COMPUTE R = FUNCTION MOD (X + 1, 1000).
           DISPLAY "MOD   " R.
           COMPUTE R = FUNCTION REM (M - 1, 1000).
           DISPLAY "REM   " R.
           COMPUTE R = FUNCTION MAX (X, X + 1).
           DISPLAY "MAX   " R.
           MOVE FUNCTION ABS (M) TO R.
           DISPLAY "MOVE  " R.
           COMPUTE E = X + 1.
           DISPLAY "EDIT  " E.
           DISPLAY "SHOW  " FUNCTION ABS (M).
           IF X + 1 > 0
             DISPLAY "POS   TRUE"
           ELSE
             DISPLAY "POS   FALSE"
           END-IF.
           IF X + 1 > X
             DISPLAY "GT    TRUE"
           ELSE
             DISPLAY "GT    FALSE"
           END-IF.
           IF - M > 0
             DISPLAY "NEGP  TRUE"
           ELSE
             DISPLAY "NEGP  FALSE"
           END-IF.
           IF M - 1 < M
             DISPLAY "LT    TRUE"
           ELSE
             DISPLAY "LT    FALSE"
           END-IF.
           IF FUNCTION ABS (M) > X
             DISPLAY "ABSGT TRUE"
           ELSE
             DISPLAY "ABSGT FALSE"
           END-IF.
           IF X + 1 IS POSITIVE
             DISPLAY "SIGN  TRUE"
           ELSE
             DISPLAY "SIGN  FALSE"
           END-IF.
           EVALUATE X + 1
             WHEN 0 THRU X DISPLAY "EVAL  WITHIN"
             WHEN X + 1 DISPLAY "EVAL  EXACT"
             WHEN OTHER DISPLAY "EVAL  OTHER"
           END-EVALUATE.
           STOP RUN.
