      *>--- conformance-case
      *> id: use-before-reporting-performs-terminate-85
      *> rules: [1985-SR-XIII.4.9.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the PERFORM and the report statement in its
      *>    range"}
      *> control: use-before-reporting-perform-range-refusal-control-85
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.3 SR3: "A PERFORM statement in a USE BEFORE
      *> REPORTING procedure must not have GENERATE, INITIATE, or
      *> TERMINATE statements in its range." The second marked
      *> statement is in the range of the PERFORM of D1. DP2 stands in
      *> a USE AFTER section, so no other sentence of the rule is
      *> broken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5PR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5PR2F1.rpt".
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
<<         PERFORM DP2.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       DP2.
<<         TERMINATE R1.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
