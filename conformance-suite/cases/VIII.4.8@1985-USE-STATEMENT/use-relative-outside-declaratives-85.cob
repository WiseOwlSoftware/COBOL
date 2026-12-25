      *>--- conformance-case
      *> id: use-relative-outside-declaratives-85
      *> rules: [1985-SR-VIII.4.8.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: use-relative-placement-refusal-control-85
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.8.3 SR1: "A USE statement, when present, must
      *> immediately follow a section header in the declaratives
      *> portion of the Procedure Division and must appear in a
      *> sentence by itself." The marked statement breaks it: it
      *> follows a section header that is outside the declaratives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U1A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5U1AF1.dat"
               ORGANIZATION IS RELATIVE.
           SELECT F2 ASSIGN TO "C5U1AF2.dat"
               ORGANIZATION IS RELATIVE.
           SELECT F3 ASSIGN TO "C5U1AF3.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R.
          05 F1K PIC X(4).
       FD F2.
       01 F2-R.
          05 F2K PIC X(4).
       FD F3.
       01 F3-R.
          05 F3K PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F1.
       DP1.
           CONTINUE.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       END DECLARATIVES.
       MAIN SECTION.
<<         USE AFTER STANDARD ERROR PROCEDURE ON F3.
       M1.
           DISPLAY "OK".
           STOP RUN.
