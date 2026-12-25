      *>--- conformance-case
      *> id: columns-second-operand-beyond-the-page-width
      *> rules: [SR-13.18.14.3-6, 2014-SR-13.18.14.2-6,
      *>    2002-SR-13.16.14.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: columns-second-operand-beyond-the-page-width-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR6: "Neither integer-1 nor integer-2 shall
      *> exceed the page width." §2002:13.16.14.2 SR6 and
      *> §2014:13.18.14.2 SR6 say the same.
      *> The page has 20 columns. The first integer of the clause, 1,
      *> complies; the second, 25, does not. (An item that starts past
      *> the page width also ends past it, SR8 b; no program breaks the
      *> one rule and not the other.) A compiler that compares the
      *> first integer only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "colsec.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
<<         03  COLUMNS 1 25 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
