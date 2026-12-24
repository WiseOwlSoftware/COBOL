      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_97
      *> rules: [2002-GR-14.5.12.1.5-T14.97]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 97 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSCOL.
       >>TURN EC-SCREEN-STARTING-COLUMN CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X(3) VALUE "NO ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SCR-COL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-STARTING-COLUMN.
       SCR-COL-PARA.
           MOVE "YES" TO WS-FLAG.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY "EC-SCREEN-STARTING-COLUMN RAISED: " WS-FLAG
           STOP RUN.
