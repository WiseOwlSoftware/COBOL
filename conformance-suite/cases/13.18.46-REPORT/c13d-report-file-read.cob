      *>--- conformance-case
      *> id: c13d-report-file-read
      *> rules: [SR-13.18.46.3-3, 2014-SR-13.18.46.2-3,
      *>     2002-SR-13.16.44.2-3, 1985-SR-XIII.3.2.3-5,
      *>     1985-SR-XIII.3.3.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-report-file-read-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.46.3 SR3 (§1985:XIII.3.2.3 SR5): a report file is
      *> referenced only by USE, CLOSE, OPEN OUTPUT or EXTEND. A READ
      *> names it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D463.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d463.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           CLOSE PRT
<<         READ PRT AT END CONTINUE.
           DISPLAY "OK"
           STOP RUN.
