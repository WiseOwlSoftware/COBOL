      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_4_3-3
      *> rules: [2002-GR-8.3.1.2.4.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.3 GR3 (National literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Runtime value is the national characters converted from
      *> character-1, so N"ABC" holds A,B,C, but the test DISPLAYs
      *> WS-LEN, an unedited numeric item the suite forbids; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"ABC" TO WS-N
           IF WS-N(1:1) = N"A" AND WS-N(2:1) = N"B"
              AND WS-N(3:1) = N"C"
               DISPLAY "CHARS OK"
           ELSE
               DISPLAY "CHARS BAD"
           END-IF
           IF WS-N = N"ABD"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF FUNCTION LENGTH(N"ABC") = 3
               DISPLAY "LENGTH 3"
           ELSE
               DISPLAY "LENGTH BAD"
           END-IF
           STOP RUN.
