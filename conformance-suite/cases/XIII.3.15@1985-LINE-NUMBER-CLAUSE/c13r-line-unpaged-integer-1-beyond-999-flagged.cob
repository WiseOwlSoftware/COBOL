      *>--- conformance-case
      *> id: c13r-line-unpaged-integer-1-beyond-999-flagged
      *> rules: [1985-SR-XIII.3.15.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: c13r-line-clause-unpaged-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR1 "Integer-1 and integer-2 must not exceed
      *> three significant digits in length."
      *> Integer-1 is 1000, which has four significant digits. (No LINE
      *> 1000 is free of another rule: a page has 999 lines at most, and
      *> a report without pages has relative lines alone. The line is
      *> refused in any case.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLN34.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rlnu.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
<<         03  LINE 1000.
               05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
