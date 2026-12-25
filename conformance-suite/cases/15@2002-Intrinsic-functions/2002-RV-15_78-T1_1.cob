      *>--- conformance-case
      *> id: 2002-RV-15_78-T1_1
      *> rules: [2002-RV-15.78-T1.1, 2014-RV-15.90-T1.1,
      *>    2002-RV-15.5-T22.73]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.78 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WEAK: 15.78 is UPPER-CASE (Table 22 row 73 → 15.78): an
      *> alphabetic argument gives an alphanumeric function. The test
      *> never references UPPER-CASE; only REVERSE and LOWER-CASE; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC A(3) VALUE "cat".
       01 A2 PIC A(5) VALUE "hOrse".
       01 X1 PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE(A1) TO X1
           DISPLAY "[" X1 "]"
           DISPLAY FUNCTION UPPER-CASE(A2)
           DISPLAY FUNCTION UPPER-CASE(A2)(2:3)
           IF FUNCTION UPPER-CASE(A1) = "CAT"
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           STOP RUN.
