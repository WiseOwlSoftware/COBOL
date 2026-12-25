      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-8-4
      *> rules: [2014-SR-13.18.14.2-8, 2002-SR-13.16.14.2-8,
      *>    SR-13.18.14.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: column_items_under_one_present_when
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.2 SR8 (§2002:13.16.14.2 SR8, §2023:13.18.14.3
      *> SR8): "c) If the report line ends in a set of relative
      *> printable items or consists only of such, they shall not cause
      *> the page width to be exceeded unless each of them is subject
      *> to a different PRESENT WHEN clause, in which case this rule
      *> applies only to the largest of them."
      *> The two relative items end in column 24 of a page of 20
      *> columns. Both are subject to one and the same PRESENT WHEN
      *> clause, that of the LINE entry. So the exemption does not
      *> hold.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLREL1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colrel1.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1 PRESENT WHEN WS-ON = 1.
               05  COLUMN PLUS 1 PIC X(12) VALUE "A".
<<             05  COLUMN PLUS 1 PIC X(12) VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
