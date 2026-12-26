      *>--- conformance-case
      *> id: r85-page-heading-above-the-heading-line
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.7-1,
      *>    1985-GR-XIII.3.8.4-1]
      *> flag: {kind: syntax, at: [85], why: "the clause and what it
      *>    conflicts with are written in the program"}
      *> control: r85-page-heading-above-the-heading-line-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.3 SR8 b: a page heading is in the part of the
      *> page "that extends from the line number specified by integer-2
      *> to the line number specified by integer-3 minus 1, inclusive".
      *> §1985:XIII.3.10.7 GR1: with no report heading on the page, "the
      *> first line number on which the page heading report group can be
      *> presented is the line number specified by the HEADING phrase".
      *> HEADING is 2 and the page heading is on line 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  KA PIC X VALUE "1".
       REPORT SECTION.
       RD  R1 CONTROL IS KA PAGE LIMIT 20 LINES HEADING 2
               FIRST DETAIL 5 LAST DETAIL 12 FOOTING 15.
       01  PH-1 TYPE PH.
<<         02  LINE 1 COLUMN 1 PIC X VALUE "P".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
