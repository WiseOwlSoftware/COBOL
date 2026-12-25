      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-8
      *> rules: [2014-SR-13.18.14.2-8, 2002-SR-13.16.14.2-8,
      *>    SR-13.18.14.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: column_items_under_one_present_when
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.2 SR8 (§2002:13.16.14.2 SR8, §2023:13.18.14.3
      *> SR8): "a) If any two or more items overlap each other, they
      *> shall each be subject to a different PRESENT WHEN clause."
      *> The first item covers the columns 3 to 6 and the second stands
      *> in column 5. Both are subject to one and the same PRESENT WHEN
      *> clause, that of the LINE entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLOVL1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colovl1.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1 PRESENT WHEN WS-ON = 1.
               05  COLUMN 3 PIC X(4) VALUE "AAAA".
<<             05  COLUMN 5 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
