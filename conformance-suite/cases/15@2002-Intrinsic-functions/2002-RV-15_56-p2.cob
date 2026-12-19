      *>--- conformance-case
      *> id: 2002-RV-15_56-p2
      *> rules: [2002-RV-15.56-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.56 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION NUMVAL-F("2.5E+01") + 1
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
