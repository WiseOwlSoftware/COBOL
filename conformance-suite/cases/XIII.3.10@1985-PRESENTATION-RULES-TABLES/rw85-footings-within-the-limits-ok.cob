      *>--- conformance-case
      *> id: rw85-footings-within-the-limits-ok
      *> rules: [1985-GR-XIII.3.10.10-1, 1985-GR-XIII.3.10.10-2,
      *>    GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of the rw85- tests of a footing on the wrong line:
      *> the page footing is after FOOTING 14, and the report footing
      *> is on the line after it (§1985:XIII.3.10.10 GR1 a.). The first
      *> detail is on line 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RE00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RE00.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  TYPE PF.
           02  LINE 16.
               03  COLUMN 1 PIC XX VALUE "PF".
       01  TYPE RF.
           02  LINE 17.
               03  COLUMN 1 PIC XX VALUE "RF".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
