      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_3_3-5
      *> rules: [2002-GR-8.3.1.2.3.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.3 GR5 (Boolean literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BXLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B1 PIC 1(8).
       01 WS-B2 PIC 1(16).
       PROCEDURE DIVISION.
           MOVE BX"A5" TO WS-B1
           DISPLAY WS-B1
           MOVE BX"3C0F" TO WS-B2
           DISPLAY WS-B2
           IF WS-B1 = B"10100101"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
