      *>--- conformance-case
      *> id: 1985-SR-VI_6_20_3-3-control
      *> rules: [1985-SR-VI.6.20.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-VI_6_20_3-3: the second item after
      *> GIVING is an integer of nine digits, so the composite has 10
      *> digits. Both items receive 2 * 3 = 6.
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
           MULTIPLY A BY B GIVING C E.
           MOVE C TO C-E.
           MOVE E TO E-E.
           DISPLAY C-E E-E.
           STOP RUN.
