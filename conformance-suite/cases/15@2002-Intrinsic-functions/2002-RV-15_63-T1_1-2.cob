      *>--- conformance-case
      *> id: 2002-RV-15_63-T1_1-2
      *> rules: [2002-RV-15.63-T1.1, 2014-RV-15.6-T22.65,
      *>    2014-RV-15.71-T1.1, 2002-RV-15.5-T22.58]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.63 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.63 Table 1 row 1: all arguments integer, function type integer.
      *> FACTORIAL and MOD take integer arguments (§2002:15.2 type 5), so the
      *> RANGE reference is legal there only if its type is integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A   PIC 9(4) VALUE 7.
       01 W-B   PIC 9(4) VALUE 9.
       01 R1    PIC 9(4).
       01 R2    PIC 9(4).
       01 E1    PIC ZZZ9.
       01 E2    PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION FACTORIAL (FUNCTION RANGE (2 5 3))
           COMPUTE R2 = FUNCTION MOD (FUNCTION RANGE (W-A W-B 8) 5)
           MOVE R1 TO E1
           MOVE R2 TO E2
           DISPLAY E1
           DISPLAY E2
           STOP RUN.
