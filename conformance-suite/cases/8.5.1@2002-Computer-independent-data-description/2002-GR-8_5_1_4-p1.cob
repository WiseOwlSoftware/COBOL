      *>--- conformance-case
      *> id: 2002-GR-8_5_1_4-p1
      *> rules: [2002-GR-8.5.1.4-p1, 2014-GR-8.5.1.4-p1, GR-8.5.1.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.4 p1 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNWIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-S   PIC S99 VALUE -5.
       01  WS-U   PIC 99.
       01  WS-E   PIC -99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-S TO WS-E
           DISPLAY WS-E
           MOVE WS-S TO WS-U
           MOVE WS-U TO WS-E
           DISPLAY WS-E
           IF WS-S < 0
               DISPLAY "NEG"
           END-IF
           STOP RUN.
