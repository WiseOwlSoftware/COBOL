      *>--- conformance-case
      *> id: 2002-RV-15_78-T1_1
      *> rules: [2002-RV-15.78-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.78 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC A(3) VALUE "CAT".
       01 A2 PIC A(5) VALUE "HORSE".
       01 X1 PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION REVERSE(A1) TO X1
           DISPLAY "[" X1 "]"
           DISPLAY FUNCTION REVERSE(A2)
           DISPLAY FUNCTION LOWER-CASE(A1)
           DISPLAY FUNCTION REVERSE(A2)(2:3)
           STOP RUN.
