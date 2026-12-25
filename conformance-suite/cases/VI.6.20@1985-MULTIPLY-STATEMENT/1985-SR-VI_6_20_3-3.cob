      *>--- conformance-case
      *> id: 1985-SR-VI_6_20_3-3
      *> rules: [1985-SR-VI.6.20.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_20_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.20.3 SR3: the composite, "the superimposition of all
      *> receiving data items of a given statement aligned on their
      *> decimal points, must not contain more than 18 digits." The
      *> marked statement is of format 2: after GIVING, C has 10 integer
      *> places and D 9 decimal places, 19 together. Fails if the limit
      *> is checked in format 1 only, or for each item alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT18.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9 VALUE 3.
       01  C PIC 9(10).
       01  D PIC V9(9).
       01  E PIC 9(9).
       01  C-E PIC Z9.
       01  E-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
<<         MULTIPLY A BY B GIVING C D.
           MOVE C TO C-E.
           MOVE E TO E-E.
           DISPLAY C-E E-E.
           STOP RUN.
