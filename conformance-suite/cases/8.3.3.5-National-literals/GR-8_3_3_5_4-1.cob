      *>--- conformance-case
      *> id: GR-8_3_3_5_4-1
      *> rules: [GR-8.3.3.5.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.5.4 GR1 (National literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC N(5).
       01 WS-LEN PIC 9.
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE N"AB" TO WS-N
           IF WS-N = N"AB   "
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           COMPUTE WS-LEN = FUNCTION LENGTH(N"ABC")
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
