      *>--- conformance-case
      *> id: 2014-SR-13_15_2-8
      *> rules: [2014-SR-13.15.2-8, SR-13.15.3-8, 2002-SR-13.13.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_15_2-8-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.15.2 SR8 (§2002:13.13.2 SR8, §2023:13.15.3 SR8): "No
      *> report group description entry with a LINE clause shall be
      *> subordinate to another entry with a LINE clause."
      *> GRP, which has no LINE clause, stands between the two entries
      *> that have one. Fails if only the entry immediately above is
      *> examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R08DEEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r08deep.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DL TYPE DE.
           05  LINE PLUS 1.
               10  GRP.
<<                 15  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
