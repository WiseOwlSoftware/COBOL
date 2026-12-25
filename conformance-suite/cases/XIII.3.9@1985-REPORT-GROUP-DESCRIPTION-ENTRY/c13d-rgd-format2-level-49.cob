      *>--- conformance-case
      *> id: c13d-rgd-format2-level-49
      *> rules: [1985-SR-XIII.3.9.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-format2-level-49-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR4c: "At least one format 3 entry must be
      *> immediately subordinate to a format 2 entry". The marked line
      *> entry has level 49, so no level-number is left for an entry
      *> subordinate to it, and none is written. SR3 forbids the level
      *> of the same entry, so the refusal does not show SR3 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D471.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d471.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
<<         49  LINE PLUS 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
