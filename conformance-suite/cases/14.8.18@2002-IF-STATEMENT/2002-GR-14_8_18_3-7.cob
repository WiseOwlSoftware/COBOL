      *>--- conformance-case
      *> id: 2002-GR-14_8_18_3-7
      *> rules: [2002-GR-14.8.18.3-7, 2002-GR-14.8.18.3-1,
      *>    2014-GR-14.9.18.3-1, GR-14.9.19.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.18.3 GR7 (IF statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       01 WS-B PIC 9 VALUE 0.
       01  WS-B-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A = 2 THEN
               DISPLAY "THEN EXECUTED"
               MOVE 5 TO WS-B
           END-IF
           DISPLAY "AFTER IF"
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           IF WS-A = 1 THEN
               DISPLAY "TRUE BRANCH"
           END-IF
           STOP RUN.
