      *>--- conformance-case
      *> id: 2002-SR-13_15_2-3
      *> rules: [2002-SR-13.15.2-3]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.15.2 SR3: "Level-number shall be a number from 1
      *> through 48." The legal side: a group screen item has
      *> level-number 48. The test 2002-SR-13_15_2-3-2 holds the
      *> refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRLVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01 SCR-MAIN.
          48 SCR-GRP.
             49 SCR-LIT VALUE "NAME:" LINE 1 COLUMN 1.
             49 SCR-FLD PIC X(5) FROM WS-A LINE 1 COLUMN 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-A
           DISPLAY WS-A
           DISPLAY "LEVEL 48 GROUP ACCEPTED"
           STOP RUN.
