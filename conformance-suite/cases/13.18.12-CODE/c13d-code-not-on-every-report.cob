      *>--- conformance-case
      *> id: c13d-code-not-on-every-report
      *> rules: [SR-13.18.12.3-3, 2014-SR-13.18.12.2-3,
      *>     2002-SR-13.16.12.2-3, 1985-SR-XIII.3.6.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-code-not-on-every-report-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.12.3 SR3: if the CODE clause is specified for any
      *> report of a report file, it shall be specified for each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D526.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d526.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       REPORT SECTION.
       RD  R1 CODE "AA".
       01  D1 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
<<     RD  R2.
       01  D2 TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
