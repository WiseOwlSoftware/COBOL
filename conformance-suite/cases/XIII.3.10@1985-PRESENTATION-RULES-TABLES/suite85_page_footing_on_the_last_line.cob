      *>--- conformance-case
      *> id: suite85_page_footing_on_the_last_line
      *> rules: [1985-GR-XIII.3.10.9-2,
      *>    1985-SR-XIII.3.8.3-8]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.9 GR2: "The last line number on which the
      *> page footing report group can be presented is the line
      *> number specified by integer-1 of the PAGE clause." The
      *> page has 12 lines and the page footing is on line 12. The
      *> control of suite85-page-footing-below-the-page and of
      *> suite85-page-footing-on-the-footing-line.
      *> A compiler that keeps the last line of the page free
      *> refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85PFOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S85PFOKR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       01  F1 TYPE PAGE FOOTING LINE 12.
           03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
