      *>--- conformance-case
      *> id: declaratives-followed-by-a-section-header-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-declaratives-own-lines-85
      *> source-format: fixed
      *>---
      *> §1985:IV.7.5 p1: "The key word DECLARATIVES and the pair of
      *> key words END DECLARATIVES that precede and follow,
      *> respectively, the declaratives portion of the Procedure
      *> Division must each appear on a line by itself." DECLARATIVES
      *> begins the marked line in area A, as it must, and the header
      *> of the first section follows it on that line.
      *> Fails if DECLARATIVES is only asked to be the first word of
      *> its line.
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
<<     DECLARATIVES. D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "DECL".
           STOP RUN.
