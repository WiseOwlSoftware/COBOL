      *>--- conformance-case
      *> id: sort-input-procedure-in-the-declaratives
      *> rules: [SR-14.9.49.3-4, 2014-SR-14.9.45.2-4,
      *>     2002-SR-14.8.45.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort-input-procedure-in-the-declaratives-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR4: "Procedure-names within a declarative
      *> section may be referenced in a different declarative section or
      *> in a nondeclarative procedure only with a PERFORM statement."
      *> The marked line breaks it: the SORT statement of a
      *> nondeclarative procedure names the declarative paragraph DP1 as
      *> its input procedure.
      *> Fails if only the GO TO statement is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USESRTI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "USESRTIF1.dat".
           SELECT SW ASSIGN TO "USESRTISW.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC 9(4).
       SD SW.
       01 SW-R PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DP1.
           MOVE 2 TO SW-R.
           RELEASE SW-R.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
<<         SORT SW ON ASCENDING KEY SW-R INPUT PROCEDURE DP1
               GIVING F1.
           DISPLAY "OK".
           STOP RUN.
       M2 SECTION.
       MP1.
           MOVE 1 TO SW-R.
           RELEASE SW-R.
