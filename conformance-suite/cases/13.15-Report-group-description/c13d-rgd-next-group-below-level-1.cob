      *>--- conformance-case
      *> id: c13d-rgd-next-group-below-level-1
      *> rules: [SR-13.15.3-6, 2014-SR-13.15.2-6, 2002-SR-13.13.2-6,
      *>     1985-FMT-XIII.3.9.2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-rgd-next-group-below-level-1-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR6: the NEXT GROUP clause may be specified
      *> only in a level 1 entry. A level 02 entry has it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D457.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d457.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
<<         02  LINE PLUS 1 NEXT GROUP PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
