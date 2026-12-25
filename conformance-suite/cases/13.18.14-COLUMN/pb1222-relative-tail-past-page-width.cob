*>--- conformance-case
*> id: pb1222-relative-tail-past-page-width
*> rules: [SR-13.18.14.3-8, 2014-SR-13.18.14.2-8,
*>    2002-SR-13.16.14.2-8]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1222-relative-tail-past-page-width-ok
*> requires: [A.4.11]
*> source-format: free
*>---
      *> §2023:13.18.14.3 SR8: "The set of printable items within a given
      *> report line is subject to the following rules: a) If any two or
      *> more items overlap each other, they shall each be subject to a
      *> different PRESENT WHEN clause. b) The rightmost column positions
      *> of all absolute items shall not exceed the page width. c) If the
      *> report line ends in a set of relative printable items or consists
      *> only of such, they shall not cause the page width to be exceeded
      *> unless each of them is subject to a different PRESENT WHEN clause,
      *> in which case this rule applies only to the largest of them."
      *> (§2002:13.16.14.2 SR8 and §2014:13.18.14.2 SR8 say the same.)
      *> This leg (c): the relative item at the end of the line ends in
      *> column 13 of a 12-column page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222RELATIVETAILPA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222RELATIVETAILPA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(6) VALUE "ABCDEF".
           03  COLUMN PLUS 3 PIC X(5) VALUE "VWXYZ". *> <<
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
