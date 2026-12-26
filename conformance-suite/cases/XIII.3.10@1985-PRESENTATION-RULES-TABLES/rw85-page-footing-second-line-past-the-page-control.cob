      *>--- conformance-case
      *> id: rw85-page-footing-second-line-past-the-page-control
      *> rules: [1985-GR-XIII.3.10.9-2, 1985-GR-XIII.3.10.9-5]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of rw85-page-footing-second-line-past-the-page:
      *> the second line of the page footing is 11 + 1 = 12, the last
      *> line of the page. The detail is on line 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607PFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607PFC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE PF.
           02  LINE 11.
               03  COLUMN 1 PIC X VALUE "F".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "G".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "AT THE END " WS-LC-X.
           CLOSE PRT.
           STOP RUN.
