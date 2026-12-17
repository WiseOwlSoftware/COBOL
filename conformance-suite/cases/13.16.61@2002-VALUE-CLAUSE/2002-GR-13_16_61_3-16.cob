      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-16
      *> rules: [2002-GR-13.16.61.3-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR16 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNDCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 99 VALUE 0.
          88 NUM-MID VALUE 5 THRU 20.
       PROCEDURE DIVISION.
           MOVE 10 TO WS-NUM
           IF NUM-MID
               DISPLAY "IN"
           ELSE
               DISPLAY "OUT"
           END-IF
           STOP RUN.
