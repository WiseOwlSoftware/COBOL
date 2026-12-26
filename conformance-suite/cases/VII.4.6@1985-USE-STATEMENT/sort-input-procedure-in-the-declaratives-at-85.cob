      *>--- conformance-case
      *> id: sort-input-procedure-in-the-declaratives-at-85
      *> rules: [1985-GR-VII.4.6.4-3, 1985-GR-VIII.4.8.4-3,
      *>    1985-GR-IX.4.8.4-3, 1985-GR-XIII.4.8.4-3]
      *> flag: {kind: syntax, at: [85], why: "the SORT names a paragraph of the declaratives"}
      *> control: sort-input-procedure-in-the-declaratives-control-at-85
      *> source-format: fixed
      *>---
      *> §1985:VII.4.6.4 GR3: "Procedure-names associated with a USE
      *> statement may be referenced in a different declarative section or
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
