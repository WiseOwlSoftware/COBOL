      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_3_3-3
      *> rules: [2002-GR-8.3.1.2.3.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.3 GR3 (Boolean literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-B1  PIC 1(4) VALUE B"1010".
       01  WS-B2  PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-B1
           MOVE B"0011" TO WS-B2
           DISPLAY WS-B2
           IF WS-B1 = B"1010"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF WS-B2 = B"1100"
               DISPLAY "REVERSED"
           ELSE
               DISPLAY "IN ORDER"
           END-IF
           STOP RUN.
