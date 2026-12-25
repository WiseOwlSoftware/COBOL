      *>--- conformance-case
      *> id: rw85-body-and-footing-next-group-ok
      *> rules: [1985-GR-XIII.3.10.8-5, 1985-GR-XIII.3.10.9-4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of the rw85-body-next-group- and rw85-page-
      *> footing-next-group- tests: the integers of the absolute NEXT
      *> GROUP clauses of the details are FIRST DETAIL and FOOTING
      *> (§1985:XIII.3.10.8 GR5), and that of the page footing is the
      *> page limit (§1985:XIII.3.10.9 GR4 a.). After the first detail,
      *> on line 8, LINE-COUNTER is 14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RC00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RC00.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  DE-1 TYPE DE LINE PLUS 1
           NEXT GROUP 14.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  DE-2 TYPE DE LINE PLUS 1
           NEXT GROUP 8.
           02  COLUMN 1 PIC XX VALUE "D2".
       01  TYPE PF LINE 16
           NEXT GROUP 20.
           02  COLUMN 1 PIC XX VALUE "PF".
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
