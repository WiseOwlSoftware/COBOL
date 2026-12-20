      *>--- conformance-case
      *> id: 2002-RV-15_54-p1
      *> rules: [2002-RV-15.54-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.54 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 999.
       01 E PIC -99.9.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION NUMVAL("  123  ")
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE E = FUNCTION NUMVAL(" -12.5 ")
           DISPLAY E
           STOP RUN.
