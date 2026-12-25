      *>--- conformance-case
      *> id: use-report-not-after-header-85
      *> rules: [1985-SR-XIII.4.8.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: use-report-placement-refusal-control-85
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.8.3 SR1: "A USE statement, when present, must
      *> immediately follow a section header in the declaratives
      *> portion of the Procedure Division and must appear in a
      *> sentence by itself." The marked statement breaks it: it stands
      *> in a paragraph, not right after a section header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U3B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5U3BF1.dat".
           SELECT F2 ASSIGN TO "C5U3BF2.dat".
           SELECT F3 ASSIGN TO "C5U3BF3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 REPORT IS F1R.
       FD F2 REPORT IS F2R.
       FD F3 REPORT IS F3R.
       REPORT SECTION.
       RD F1R.
       01 F1-D TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       RD F2R.
       01 F2-D TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       RD F3R.
       01 F3-D TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F1.
       DP1.
<<         USE AFTER STANDARD ERROR PROCEDURE ON F3.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
