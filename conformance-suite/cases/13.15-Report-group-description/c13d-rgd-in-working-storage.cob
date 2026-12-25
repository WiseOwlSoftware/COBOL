      *>--- conformance-case
      *> id: c13d-rgd-in-working-storage
      *> rules: [SR-13.15.3-1, 2014-SR-13.15.2-1, 2002-SR-13.13.2-1,
      *>     1985-SR-XIII.3.9.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-in-working-storage-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR1: report group description entries may
      *> appear only in the report section. The marked entry, a detail
      *> report group, stands in the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D451.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d451.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
<<     01  WX TYPE DE. 02 LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       01  N PIC 9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
