      *>--- conformance-case
      *> id: c13d-rgd-format2-childless
      *> rules: [1985-SR-XIII.3.9.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-format2-childless-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR4: at least one format 3 entry must be
      *> immediately subordinate to a format 2 entry. The marked entry
      *> has none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D472.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d472.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
<<         02  LINE PLUS 1.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
