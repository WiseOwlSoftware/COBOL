      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-24
      *> rules: [2002-SR-13.16.61.2-24]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR24 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 99 VALUE 15.
          88 IN-RANGE VALUE 10 THROUGH 20.
       PROCEDURE DIVISION.
           IF IN-RANGE
               DISPLAY "15 IN"
           ELSE
               DISPLAY "15 OUT"
           END-IF
           MOVE 20 TO WS-NUM
           IF IN-RANGE
               DISPLAY "20 IN"
           ELSE
               DISPLAY "20 OUT"
           END-IF
           MOVE 10 TO WS-NUM
           IF IN-RANGE
               DISPLAY "10 IN"
           ELSE
               DISPLAY "10 OUT"
           END-IF
           MOVE 21 TO WS-NUM
           IF IN-RANGE
               DISPLAY "21 IN"
           ELSE
               DISPLAY "21 OUT"
           END-IF
           MOVE 9 TO WS-NUM
           IF IN-RANGE
               DISPLAY "09 IN"
           ELSE
               DISPLAY "09 OUT"
           END-IF
           STOP RUN.
