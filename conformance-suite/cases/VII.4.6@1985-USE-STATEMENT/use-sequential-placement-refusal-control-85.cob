      *>--- conformance-case
      *> id: use-sequential-placement-refusal-control-85
      *> rules: [1985-SR-VII.4.6.3-1, 1985-SR-VII.4.6.3-3,
      *>    1985-SR-IV.6.4.1.1-p1, 1985-SR-IV.6.4.1.4.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused USE statements of
      *> §1985:VII.4.6.3: each follows the header of a section of the
      *> declaratives, in a sentence by itself, and the two name two
      *> files.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U0.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5U0F1.dat".
           SELECT F2 ASSIGN TO "C5U0F2.dat".
           SELECT F3 ASSIGN TO "C5U0F3.dat".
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
       M1.
           DISPLAY "OK".
           STOP RUN.
