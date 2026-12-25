      *>--- conformance-case
      *> id: use-indexed-placement-refusal-control-85
      *> rules: [1985-SR-IX.4.8.3-1, 1985-SR-IX.4.8.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused USE statements of
      *> §1985:IX.4.8.3: each follows the header of a section of the
      *> declaratives, in a sentence by itself, and the two name two
      *> files.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5U2F1.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1K.
           SELECT F2 ASSIGN TO "C5U2F2.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F2K.
           SELECT F3 ASSIGN TO "C5U2F3.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F3K.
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
