      *>--- conformance-case
      *> id: columns-relative-only-past-the-page-width
      *> rules: [2002-SR-13.16.14.2-8, 2014-SR-13.18.14.2-8,
      *>    SR-13.18.14.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: columns-relative-only-past-the-page-width-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR8c (§2014:13.18.14.2 SR8c, §2002:13.16.14.2
      *> SR8c): "If the report line ends in a set of relative printable
      *> items or consists only of such, they shall not cause the page
      *> width to be exceeded unless each of them is subject to a
      *> different PRESENT WHEN clause, in which case this rule applies
      *> only to the largest of them."
      *> The line consists only of two relative items without a PRESENT
      *> WHEN clause. They end in column 13 of a page of 12 columns,
      *> those of the control in column 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "clrel.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN PLUS 1 PIC X(7) VALUE "A".
<<         03  COLUMN PLUS 1 PIC X(6) VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
