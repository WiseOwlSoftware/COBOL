      *>--- conformance-case
      *> id: column-is-after-numbers
      *> rules: [2002-SR-13.16.14.2-5, 2014-SR-13.18.14.2-5,
      *>    SR-13.18.14.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: column-is-after-numbers-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR5 (§2014:13.18.14.2 SR5, §2002:13.16.14.2
      *> SR5): "The keyword IS shall not be specified if COLUMNS, COLS,
      *> or NUMBERS is specified."
      *> IS follows NUMBERS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLISNB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "clisnb.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
<<         03  COLUMN NUMBERS IS 3 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
