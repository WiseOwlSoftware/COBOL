      *>--- conformance-case
      *> id: pb1221-column-are-singular-ok
      *> rules: [SR-13.18.14.3-4, 2014-SR-13.18.14.2-4,
      *>    2002-SR-13.16.14.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb1221-column-are-singular: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C24BD51F80.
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
             03 COLUMN 5 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
