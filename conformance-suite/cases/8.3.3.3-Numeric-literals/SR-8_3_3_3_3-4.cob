      *>--- conformance-case
      *> id: SR-8_3_3_3_3-4
      *> rules: [SR-8.3.3.3.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.3.3 SR4 (Numeric literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 99 VALUE 77.
       01 WS-P PIC 99 VALUE 55.
       01 WS-M PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           MOVE 0.0E0 TO WS-N
           DISPLAY WS-N
           MOVE +0.0E+0 TO WS-P
           DISPLAY WS-P
           MOVE 1.5E+1 TO WS-M
           DISPLAY WS-M
           IF 0.0E0 = ZERO
               DISPLAY "ZERO"
           ELSE
               DISPLAY "NONZERO"
           END-IF
           STOP RUN.
