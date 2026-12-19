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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> BX"A5" equals B"10100101" and BX"3C0F" equals
      *> B"0011110000001111" by GR4/GR5, but the test DISPLAYs boolean
      *> items, which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BXLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B1 PIC 1(8).
       01 WS-B2 PIC 1(16).
       PROCEDURE DIVISION.
           MOVE BX"A5" TO WS-B1
           IF WS-B1 = B"10100101"
               DISPLAY "A5 EQUAL"
           ELSE
               DISPLAY "A5 NOT EQUAL"
           END-IF
           IF WS-B1 = B"01011010"
               DISPLAY "A5 REVERSED"
           ELSE
               DISPLAY "A5 NOT REVERSED"
           END-IF
           MOVE BX"3C0F" TO WS-B2
           IF WS-B2 = B"0011110000001111"
               DISPLAY "3C0F EQUAL"
           ELSE
               DISPLAY "3C0F NOT EQUAL"
           END-IF
           STOP RUN.
