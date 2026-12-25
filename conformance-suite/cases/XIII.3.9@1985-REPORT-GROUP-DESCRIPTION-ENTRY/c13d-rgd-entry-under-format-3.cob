      *>--- conformance-case
      *> id: c13d-rgd-entry-under-format-3
      *> rules: [1985-SR-XIII.3.9.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-entry-under-format-3-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR4: format 3 entries must define elementary
      *> items. An entry is subordinate to a complete format 3 entry.
      *> The group has three levels, which the rule permits. Fails if
      *> only the number of levels is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D473.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d473.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE LINE PLUS 1.
<<         02  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
