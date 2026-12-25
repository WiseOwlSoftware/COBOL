      *>--- conformance-case
      *> id: c13d-rgd-column-without-line
      *> rules: [SR-13.15.3-9, 2014-SR-13.15.2-9, 2002-SR-13.13.2-9,
      *>     1985-SR-XIII.3.9.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-column-without-line-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR9: an elementary entry with a COLUMN clause
      *> and no LINE clause shall be subordinate to an entry with a
      *> LINE clause. None encloses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D460.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d460.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
<<         02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
