      *>--- conformance-case
      *> id: use-indexed-file-named-twice-85
      *> rules: [1985-SR-IX.4.8.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: use-indexed-placement-refusal-control-85
      *> source-format: fixed
      *>---
      *> §1985:IX.4.8.3 SR3: "The same file-name must not appear in
      *> more than one USE AFTER EXCEPTION statement within the same
      *> Procedure Division." The marked statement names F1 again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U2D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5U2DF1.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1K.
           SELECT F2 ASSIGN TO "C5U2DF2.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F2K.
           SELECT F3 ASSIGN TO "C5U2DF3.dat"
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
<<         USE AFTER STANDARD ERROR PROCEDURE ON F1.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
