      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_49
      *> rules: [2002-RV-15.5-T22.49]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 49 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(8) VALUE "  12.5  ".
       01 Y PIC X(6) VALUE "3.25-".
       01 N PIC 99V9.
       01 D PIC 99.9.
       01 M PIC S9V99.
       01 E PIC -9.99.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION NUMVAL(X) + 1
           MOVE N TO D
           DISPLAY D
           COMPUTE M = FUNCTION NUMVAL(Y)
           MOVE M TO E
           DISPLAY E
           STOP RUN.
