      *>--- conformance-case
      *> id: use-statement-outside-declaratives
      *> rules: [SR-14.9.49.3-1, 2014-SR-14.9.45.2-1,
      *>     2002-SR-14.8.45.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-declaratives-reference-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR1: "A USE statement, when present, shall
      *> immediately follow a section header in the declaratives
      *> portion of the procedure division and shall appear in a
      *> sentence by itself." The marked line breaks it: it stands
      *> outside the declaratives portion.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4USEOD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4USEODF1.dat".
           SELECT F2 ASSIGN TO "C4USEODF2.dat".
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
           PERFORM DP1.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM DP1.
<<         USE AFTER STANDARD ERROR PROCEDURE ON F2.
           DISPLAY "OK".
           STOP RUN.
       M-END.
           CONTINUE.
