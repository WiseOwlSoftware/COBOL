      *>--- conformance-case
      *> id: pb1285-report-in-two-clauses-ok
      *> rules: [SR-13.14.3-1, SR-13.18.46.3-2, 2014-SR-13.14.2-1,
      *>    2014-SR-13.18.46.2-2,
      *>    2002-SR-13.12.2-1, 1985-SR-XIII.3.3.3-2,
      *>    1985-SR-XIII.3.5.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb1285-report-in-two-clauses:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1285N2-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1285-n2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-A.
       REPORT SECTION.
       RD R-A.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-A
           GENERATE DET-A
           TERMINATE R-A
           CLOSE RPT
           STOP RUN.
