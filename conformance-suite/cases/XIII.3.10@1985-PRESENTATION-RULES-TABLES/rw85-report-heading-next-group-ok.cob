      *>--- conformance-case
      *> id: rw85-report-heading-next-group-ok
      *> rules: [1985-GR-XIII.3.10.6-4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of the rw85-report-heading-next-group- tests: the
      *> report heading ends on line 3 and its NEXT GROUP integer 7 is
      *> greater than 3 and less than FIRST DETAIL 8 (§1985:XIII.3.10.6
      *> GR4 a.). The first detail is on line 8. The flagged tests
      *> change the NEXT GROUP clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RA00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RA00.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  TYPE RH
           NEXT GROUP 7.
           02  LINE 2.
               03  COLUMN 1 PIC XX VALUE "RH".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC XX VALUE "R2".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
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
