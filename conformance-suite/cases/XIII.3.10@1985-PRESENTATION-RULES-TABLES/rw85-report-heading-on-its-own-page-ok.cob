      *>--- conformance-case
      *> id: rw85-report-heading-on-its-own-page-ok
      *> rules: [1985-GR-XIII.3.10.6-2, 1985-SR-XIII.3.8.3-8,
      *>    1985-GR-XIII.3.8.4-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of rw85-report-heading-past-the-page.
      *> §1985:XIII.3.10.6 GR2 b.: a report heading with NEXT GROUP
      *> NEXT PAGE may be on any line up to integer-1 of the PAGE
      *> clause, here line 20, after FIRST DETAIL 8 and after FOOTING
      *> 14. The detail is on page 2. Fails if the limit of a heading
      *> that shares the page is applied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RB20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RB20.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  TYPE RH NEXT GROUP NEXT PAGE.
           02  LINE 20.
               03  COLUMN 1 PIC XX VALUE "RH".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO WS-LC.
           DISPLAY "PAGE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
