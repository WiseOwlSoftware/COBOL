      *>--- conformance-case
      *> id: 2014-RV-15_89-T1_1
      *> rules: [2014-RV-15.89-T1.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.89 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AL PIC A(3) VALUE "abc".
       01 N PIC 9(3).
       01 X PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION TRIM(AL) TO N
           MOVE FUNCTION TRIM(AL) TO X
           DISPLAY "[" X "]"
           STOP RUN.
