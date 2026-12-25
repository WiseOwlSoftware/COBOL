      *>--- conformance-case
      *> id: r85_divide_composite_without_remainder
      *> rules: [1985-SR-VI.6.11.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.11.3 SR3: "The composite of operands, which is the
      *> hypothetical data item resulting from the superimposition of
      *> all receiving data items (except the REMAINDER data item) of a
      *> given statement aligned on their decimal points, must not
      *> contain more than 18 digits." The quotient Q has 18 integer
      *> places and the remainder R 2 decimal places: with R they
      *> would give 20 digits, without it they give 18.
      *> 10 / 3 = 3, and 10 - 3 * 3 = 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85DIVR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Q PIC 9(18) VALUE 0.
       01  R PIC 9V99 VALUE 0.
       01  Q-E PIC Z9.
       01  R-E PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           DIVIDE 3 INTO 10 GIVING Q REMAINDER R.
           MOVE Q TO Q-E.
           MOVE R TO R-E.
           DISPLAY "[" Q-E "][" R-E "]".
           STOP RUN.
