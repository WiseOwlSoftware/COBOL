      *>--- conformance-case
      *> id: c13d-rgd-format2-level-48-childless
      *> rules: [1985-SR-XIII.3.9.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13d-rgd-format2-level-48-childless-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR4c: "At least one format 3 entry must be
      *> immediately subordinate to a format 2 entry". The marked entry
      *> has level 48, the last one SR3 allows in format 2, and is the
      *> last entry of its group: nothing is subordinate to it, and no
      *> later entry shows that. In c13d-rgd-format2-childless another
      *> line entry follows. Fails if the group is accepted.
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
<<         48  LINE PLUS 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
