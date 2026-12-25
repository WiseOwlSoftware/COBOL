      *>--- conformance-case
      *> id: 2014-SR-13_18_14_2-5
      *> rules: [SR-13.18.14.3-5, 2014-SR-13.18.14.2-5,
      *>    2002-SR-13.16.14.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_14_2-5-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR5: "The keyword IS shall not be specified if
      *> COLUMNS, COLS, or NUMBERS is specified." (§2002:13.16.14.2 SR5 and
      *> §2014:13.18.14.2 SR5 say the same.)
      *> IS follows the keyword COLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
<<             05  COLS IS 3 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
