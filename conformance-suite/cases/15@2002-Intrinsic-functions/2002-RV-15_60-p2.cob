      *>--- conformance-case
      *> id: 2002-RV-15_60-p2
      *> rules: [2002-RV-15.60-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.60 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REMTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES PIC 99.
       01  RES-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE RES = FUNCTION REM (11 4) + 1
           MOVE RES TO RES-E
           DISPLAY RES-E
           IF FUNCTION REM (11 4) = 3
               DISPLAY "NUMERIC"
           END-IF
           STOP RUN.
