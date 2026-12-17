      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-10
      *> rules: [2002-GR-13.16.61.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR10 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99 VALUE 15.
           88  IN-RANGE VALUE 10 THROUGH 20.
       PROCEDURE DIVISION.
           IF IN-RANGE
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "OUT OF RANGE"
           END-IF
           MOVE 25 TO WS-NUM
           IF IN-RANGE
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "OUT OF RANGE"
           END-IF
           STOP RUN.
