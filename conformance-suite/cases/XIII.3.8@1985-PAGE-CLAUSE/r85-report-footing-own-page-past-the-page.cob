      *>--- conformance-case
      *> id: r85-report-footing-own-page-past-the-page
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.10-2]
      *> flag: {kind: syntax, at: [85], why: "the LINE NUMBER clause and
      *>    the page limit are in the source"}
      *> control: r85-report-footing-own-page-past-the-page-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.3 SR8 f: a report footing "that is to be
      *> presented on a page by itself" is in the part of the page
      *> "that extends from the line number specified by integer-2 to
      *> the line number specified by integer-1, inclusive". The page
      *> limit is 20 and the report footing is on line 21 of its own
      *> page. Fails if only the HEADING line is checked for such a
      *> footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RFOP1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  PG   PIC 9.
       01  PG-X REDEFINES PG PIC X.
       01  LN   PIC 99.
       01  LN-X REDEFINES LN PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 3 FIRST DETAIL 5
               LAST DETAIL 12 FOOTING 15.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  RF-1 TYPE RF.
<<         02  LINE 21 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "R".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "END PAGE " PG-X " LINE " LN-X.
           CLOSE PRT.
           STOP RUN.
