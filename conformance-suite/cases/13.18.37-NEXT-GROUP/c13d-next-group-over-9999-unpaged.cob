      *>--- conformance-case
      *> id: c13d-next-group-over-9999-unpaged
      *> rules: [SR-13.18.37.3-1, 2014-SR-13.18.37.2-1,
      *>     2002-SR-13.16.35.2-1, 1985-SR-XIII.3.16.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-next-group-over-9999-unpaged-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR1: where the report is not divided into
      *> pages, integer-2 shall not exceed 9999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D492.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d492.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DE
<<         NEXT GROUP PLUS 10000.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
