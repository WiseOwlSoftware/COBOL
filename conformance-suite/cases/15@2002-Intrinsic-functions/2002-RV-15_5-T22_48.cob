      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_48
      *> rules: [2002-RV-15.5-T22.48]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 48 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF("ABC") TO WS-N
           IF WS-N = N"ABC"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
