      *>--- conformance-case
      *> id: GR-15_2-3
      *> rules: [GR-15.2-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.2 GR3 (Intrinsic functions). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF("ABC") TO WS-N
           IF WS-N = N"ABC"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF FUNCTION NATIONAL-OF("ABC") = N"ABC"
               DISPLAY "DIRECT EQUAL"
           ELSE
               DISPLAY "DIRECT NOT EQUAL"
           END-IF
           IF FUNCTION LENGTH(FUNCTION NATIONAL-OF("ABC")) = 3
               DISPLAY "LENGTH 3"
           ELSE
               DISPLAY "LENGTH OTHER"
           END-IF
           DISPLAY FUNCTION DISPLAY-OF(WS-N)
           STOP RUN.
