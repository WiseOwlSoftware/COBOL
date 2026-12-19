      *>--- conformance-case
      *> id: GR-8_8_3_3-1
      *> rules: [GR-8.8.3.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.3.3 GR1 (Concatenation expressions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "AB" & SPACE.
       01 WS-N PIC N(4) VALUE N"CD" & SPACE.
       PROCEDURE DIVISION.
           DISPLAY "[" WS-A "]"
           IF WS-N = N"CD  "
              DISPLAY "NATIONAL OK"
           ELSE
              DISPLAY "NATIONAL BAD"
           END-IF
           STOP RUN.
