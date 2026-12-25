      *>--- conformance-case
      *> id: columns-largest-present-when-past-the-page-width
      *> rules: [2002-SR-13.16.14.2-8, 2014-SR-13.18.14.2-8,
      *>    SR-13.18.14.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: columns-largest-present-when-past-the-page-width-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR8c (§2014:13.18.14.2 SR8c, §2002:13.16.14.2
      *> SR8c): "If the report line ends in a set of relative printable
      *> items or consists only of such, they shall not cause the page
      *> width to be exceeded unless each of them is subject to a
      *> different PRESENT WHEN clause, in which case this rule applies
      *> only to the largest of them."
      *> Each of the two relative items is subject to a PRESENT WHEN
      *> clause of its own. The larger one has 13 character positions in
      *> a page of 12 columns.
      *> In the control it has 12. The two items together need 17
      *> columns there, which the rule allows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLPWH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "clpwh.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN PLUS 1 PIC X(5) VALUE "A" PRESENT WHEN WN = 1.
<<         03  COLUMN PLUS 1 PIC X(13) VALUE "B" PRESENT WHEN WN = 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
