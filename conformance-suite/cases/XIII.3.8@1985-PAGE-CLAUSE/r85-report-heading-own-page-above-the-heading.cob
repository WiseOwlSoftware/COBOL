      *>--- conformance-case
      *> id: r85-report-heading-own-page-above-the-heading
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.6-1]
      *> flag: {kind: syntax, at: [85], why: "the LINE NUMBER clause and
      *>    the HEADING phrase are in the source"}
      *> control: r85-report-heading-own-page-above-the-heading-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.3 SR8 a: a report heading "that is to be
      *> presented on a page by itself" is in the part of the page
      *> "that extends from the line number specified by integer-2 to
      *> the line number specified by integer-1, inclusive". HEADING is
      *> 3 and the report heading, on its own page by NEXT GROUP NEXT
      *> PAGE, is on line 2. Fails if only the page limit is checked
      *> for such a heading.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RHOP2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RHOP2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 3 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  TYPE RH NEXT GROUP NEXT PAGE.
<<         02  LINE 2.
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
