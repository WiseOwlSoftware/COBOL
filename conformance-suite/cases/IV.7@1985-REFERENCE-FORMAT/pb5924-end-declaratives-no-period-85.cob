      *>--- conformance-case
      *> id: pb5924-end-declaratives-no-period-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-declaratives-own-lines-85
      *>---
      *> §1985:IV.7.5 p1: "Each must begin in area A and be followed by
      *> the separator period."
      *> No period follows END DECLARATIVES. The section header after
      *> it, the marked line, stands where the period is due.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924D".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES
<<     M SECTION.
       M-P.
           DISPLAY "DECL".
           STOP RUN.
