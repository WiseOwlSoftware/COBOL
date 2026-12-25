      *>--- conformance-case
      *> id: suite85-page-footing-on-the-footing-line
      *> rules: [1985-GR-XIII.3.10.9-1]
      *> flag: {kind: syntax, at: [85], why: "the line number of
      *>    the page footing and the FOOTING phrase show it"}
      *> control: suite85_page_footing_on_the_last_line
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.9 GR1: "The first line number on which the
      *> page footing report group can be presented is the line
      *> number obtained by adding one to the value of integer-5 of
      *> the FOOTING phrase of the PAGE clause." FOOTING is 9 and
      *> the page footing is on line 9.
      *> A compiler that takes line 9 as part of the region of the
      *> page footing accepts the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85PFUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S85PFUPR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
<<     01  F1 TYPE PAGE FOOTING LINE 9.
           03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
