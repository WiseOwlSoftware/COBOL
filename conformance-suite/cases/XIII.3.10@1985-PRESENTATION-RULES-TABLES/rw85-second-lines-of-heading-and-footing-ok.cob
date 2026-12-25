      *>--- conformance-case
      *> id: rw85-second-lines-of-heading-and-footing-ok
      *> rules: [1985-GR-XIII.3.10.6-2, 1985-GR-XIII.3.10.10-2,
      *>    1985-SR-XIII.3.8.3-8]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> rw85-report-heading-second-line-on-first-detail and
      *> rw85-report-footing-second-line-past-the-page: the second
      *> line of the report heading is 7, the line before FIRST
      *> DETAIL, and that of the report footing is 20, the last line
      *> of the page. The detail is on line 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607RRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607RRC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  TYPE RH.
           02  LINE 6.
               03  COLUMN 1 PIC X VALUE "H".
           02  LINE 7.
               03  COLUMN 1 PIC X VALUE "I".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE RF.
           02  LINE 19.
               03  COLUMN 1 PIC X VALUE "F".
           02  LINE 20.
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
