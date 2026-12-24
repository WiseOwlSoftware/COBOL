      *>--- conformance-case
      *> id: 2002-SR-13_16_31_2-6
      *> rules: [2002-SR-13.16.31.2-6]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.31.2 SR6: "Screen description entries shall have
      *> level-numbers 1 through 49." The legal side: the screen
      *> entries have the level-numbers 1, 5 and 49. The tests
      *> 2002-SR-13_16_31_2-6-2 and 2002-SR-13_16_31_2-6-3 hold the
      *> refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRLVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99 VALUE 42.
       SCREEN SECTION.
       1   MAIN-SCREEN.
           05  SCR-GRP.
               49  LINE 1 COLUMN 1 VALUE "HELLO".
               49  SCR-NUM LINE 2 COLUMN 1 PIC 99 FROM WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCREEN LEVELS 1 TO 49 OK"
           STOP RUN.
