      *>--- conformance-case
      *> id: use-goto-across-declarative-sections
      *> rules: [SR-14.9.49.3-4, 2014-SR-14.9.45.2-4,
      *>     2002-SR-14.8.45.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-declaratives-reference-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR4: "Procedure-names within a declarative
      *> section may be referenced in a different declarative section
      *> or in a nondeclarative procedure only with a PERFORM
      *> statement." The marked line breaks it: a different declarative
      *> section refers to DP1 by GO TO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4USEGD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4USEGDF1.dat".
           SELECT F2 ASSIGN TO "C4USEGDF2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F1.
           DISPLAY "D1".
       DP1.
           CONTINUE.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DP2.
<<         GO TO DP1.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM DP1.
           CONTINUE.
           DISPLAY "OK".
           STOP RUN.
       M-END.
           CONTINUE.
