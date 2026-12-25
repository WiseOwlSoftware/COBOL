      *>--- conformance-case
      *> id: c13d-rgd-justified-without-column
      *> rules: [SR-13.15.3-15, 2014-SR-13.15.2-15]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-rgd-justified-without-column-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR15: where BLANK WHEN ZERO or JUSTIFIED is
      *> specified, a COLUMN clause shall also be specified. The
      *> JUSTIFIED entry has no COLUMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D468.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d468.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  X PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
<<             03  PIC X SOURCE X JUSTIFIED.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
