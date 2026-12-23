      *>--- conformance-case
      *> id: pb8254_checked_range_is_size_error
      *> rules: [GR-14.7.5-5, DOC-A.1-179]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8254. The control of pb8254_exact_past_the_carrier:
      *> with a SIZE ERROR phrase the range of the native intermediate
      *> is checked (DOC-A.1-179), so the operation that leaves it is
      *> the size error condition and R keeps 7. The smallest value,
      *> the negative of 2 to the power 127, is inside the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8254CK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(31) COMP-5.
       01 M PIC S9(31) COMP-5.
       01 Q PIC S9(31) COMP-5.
       01 R PIC S9(5) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (X) TO X.
           MOVE FUNCTION LOWEST-ALGEBRAIC (M) TO M.
           COMPUTE R = X + 1
             ON SIZE ERROR DISPLAY "C+    SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "C+    STORED " R.
           COMPUTE R = M - 1
             ON SIZE ERROR DISPLAY "C-    SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "C-    STORED " R.
           COMPUTE R = - M
             ON SIZE ERROR DISPLAY "NEG   SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "NEG   STORED " R.
           ADD 1 X GIVING R
             ON SIZE ERROR DISPLAY "ADDG  SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "ADDG  STORED " R.
           ADD X 1 TO R
             ON SIZE ERROR DISPLAY "ADDT  SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "ADDT  STORED " R.
           SUBTRACT 1 FROM M GIVING R
             ON SIZE ERROR DISPLAY "SUBG  SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "SUBG  STORED " R.
           COMPUTE R = FUNCTION ABS (M)
             ON SIZE ERROR DISPLAY "ABS   SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "ABS   STORED " R.
           COMPUTE R = FUNCTION SUM (X 1)
             ON SIZE ERROR DISPLAY "SUM   SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "SUM   STORED " R.
           COMPUTE R = FUNCTION RANGE (X M)
             ON SIZE ERROR DISPLAY "RANGE SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "RANGE STORED " R.
           COMPUTE Q = 0 - X - 1
             ON SIZE ERROR DISPLAY "LOW   SIZE ERROR"
             NOT ON SIZE ERROR DISPLAY "LOW   " Q.
           COMPUTE Q = M + X
             ON SIZE ERROR DISPLAY "IN    SIZE ERROR"
             NOT ON SIZE ERROR DISPLAY "IN    " Q.
           STOP RUN.
