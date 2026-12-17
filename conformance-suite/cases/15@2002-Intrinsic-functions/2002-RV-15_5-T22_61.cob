      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_61
      *> rules: [2002-RV-15.5-T22.61]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 61 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NNEG PIC S9(3) VALUE -5.
       01 NZER PIC S9(3) VALUE 0.
       01 NPOS PIC S9(3) VALUE 7.
       01 R PIC +9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SIGN(NNEG)
           DISPLAY R
           COMPUTE R = FUNCTION SIGN(NZER)
           DISPLAY R
           COMPUTE R = FUNCTION SIGN(NPOS)
           DISPLAY R
           STOP RUN.
