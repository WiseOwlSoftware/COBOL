      *>--- conformance-case
      *> id: 2002-GR-13_16_39_3-1
      *> rules: [2002-GR-13.16.39.3-1, 2014-GR-13.18.41.3-1,
      *>    2014-GR-13.18.41.3-2, 2002-GR-13.16.39.3-2, GR-13.18.41.4-2,
      *>    GR-13.18.41.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.3 GR1 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: DISPLAY never an unedited numeric item. The
      *> program DISPLAYs WS-I (PIC 9), whose device form 14.9.11.4 GR1
      *> leaves to the implementor; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWHEN1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-FLAG    PIC 9 VALUE 0.
       01  WS-I       PIC 9 VALUE 0.
       01  WS-N       PIC X VALUE SPACE.
       01  WS-BEFORE  PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT 60 LINES
           HEADING 1
           FIRST DETAIL 1
           LAST DETAIL 60.
       01  DET TYPE DETAIL LINE PLUS 1
           PRESENT WHEN WS-FLAG = 1.
           05  COLUMN 1 PIC 9 SOURCE WS-I.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
               IF WS-I = 2 OR WS-I = 4
                   MOVE 0 TO WS-FLAG
               ELSE
                   MOVE 1 TO WS-FLAG
               END-IF
               MOVE WS-I TO WS-N
               MOVE LINE-COUNTER TO WS-BEFORE
               GENERATE DET
               IF LINE-COUNTER NOT = WS-BEFORE
                   DISPLAY "PRESENTED " WS-N
               ELSE
                   DISPLAY "ABSENT " WS-N
               END-IF
           END-PERFORM
           TERMINATE R1
           CLOSE RPT-FILE
           STOP RUN.
