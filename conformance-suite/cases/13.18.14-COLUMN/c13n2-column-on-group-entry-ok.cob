      *>--- conformance-case
      *> id: c13n2-column-on-group-entry-ok
      *> rules: [SR-13.18.14.3-3, 2014-SR-13.18.14.2-3,
      *>    2002-SR-13.16.14.2-3, 1985-SR-XIII.3.11.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13n2-column-on-group-entry: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C29C5597BD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13n2col.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R1.
       REPORT SECTION.
       RD R1 PAGE LIMIT 20 LINES.
       01 D1 TYPE DE.
          03 LINE PLUS 1.
             05 COLUMN 5 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
