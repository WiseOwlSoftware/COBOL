      *>--- conformance-case
      *> id: pb1221-column-are-singular
      *> rules: [SR-13.18.14.3-4, 2014-SR-13.18.14.2-4,
      *>    2002-SR-13.16.14.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1221-column-are-singular-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR4: "The keyword ARE may be specified only if
      *> COLUMNS, COLS, or NUMBERS is specified." (§2002:13.16.14.2 SR4 and
      *> §2014:13.18.14.2 SR4 say the same.)
      *> ARE follows the keyword COLUMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1221NC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1221nc.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 DET-A TYPE DE.
          02 LINE PLUS 1.
<<           03 COLUMN ARE 5 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
