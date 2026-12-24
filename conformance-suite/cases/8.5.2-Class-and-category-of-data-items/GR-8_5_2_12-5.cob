      *>--- conformance-case
      *> id: GR-8_5_2_12-5
      *> rules: [GR-8.5.2.12-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.12 GR5 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PCTEST.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 9(4).
       01  WS-NUM-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 60 LINES.
       01  DETL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE PAGE-COUNTER TO WS-NUM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           ADD 4 TO PAGE-COUNTER
           IF PAGE-COUNTER = 5
               DISPLAY "NUMERIC COMPARE OK"
           ELSE
               DISPLAY "NUMERIC COMPARE BAD"
           END-IF
           COMPUTE WS-NUM = PAGE-COUNTER * 2
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
