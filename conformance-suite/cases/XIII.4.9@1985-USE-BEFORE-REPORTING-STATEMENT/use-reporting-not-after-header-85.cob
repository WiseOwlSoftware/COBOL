      *>--- conformance-case
      *> id: use-reporting-not-after-header-85
      *> rules: [1985-SR-XIII.4.9.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: use-reporting-placement-refusal-control-85
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR1: "A USE statement, when present, must
      *> immediately follow a section header in the declaratives
      *> portion of the Procedure Division and must appear in a
      *> sentence by itself." The marked statement breaks it: it stands
      *> in a paragraph, not right after a section header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U4B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5U4BF1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD F1 REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 D-A TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       01 D-B TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "B".
       01 D-C TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION. USE BEFORE REPORTING D-A.
       DP1.
<<         USE BEFORE REPORTING D-C.
       D2 SECTION.
           USE BEFORE REPORTING D-B.
       DP2.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
