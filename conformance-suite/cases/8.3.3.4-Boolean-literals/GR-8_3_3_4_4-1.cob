      *>--- conformance-case
      *> id: GR-8_3_3_4_4-1
      *> rules: [GR-8.3.3.4.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.4.4 GR1 (Boolean literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-B    PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01  WS-C    PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           DISPLAY WS-B
           MOVE B"0110" TO WS-C
           DISPLAY WS-C
           IF WS-C = B"0110"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
