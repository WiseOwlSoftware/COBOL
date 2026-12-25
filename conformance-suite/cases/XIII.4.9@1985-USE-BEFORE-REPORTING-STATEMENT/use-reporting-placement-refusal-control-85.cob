      *>--- conformance-case
      *> id: use-reporting-placement-refusal-control-85
      *> rules: [1985-SR-XIII.4.9.3-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR1: a USE BEFORE REPORTING statement follows
      *> the header of a section of the declaratives, in a sentence by
      *> itself, and the rest of the section consists of zero, one or
      *> more paragraphs: section D1 has one and section D2 none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5U4F1.rpt".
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
           CONTINUE.
       D2 SECTION.
           USE BEFORE REPORTING D-B.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
