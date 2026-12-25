      *>--- conformance-case
      *> id: c13d-rgd-source-without-picture
      *> rules: [SR-13.15.3-12, 2014-SR-13.15.2-12,
      *>     2002-SR-13.13.2-12, 1985-SR-XIII.3.9.3-11]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-source-without-picture-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR12: a PICTURE clause shall be specified in
      *> every elementary entry with a SOURCE or SUM clause. The
      *> SOURCE entry has none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D462.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d462.prt".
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
<<             03  COLUMN 1 SOURCE N.
               03  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
