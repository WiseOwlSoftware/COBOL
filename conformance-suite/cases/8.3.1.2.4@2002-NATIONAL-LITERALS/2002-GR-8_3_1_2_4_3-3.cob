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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3).
       01 WS-LEN PIC 9.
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
           MOVE FUNCTION LENGTH(N"ABC") TO WS-LEN
           DISPLAY WS-LEN
           STOP RUN.
