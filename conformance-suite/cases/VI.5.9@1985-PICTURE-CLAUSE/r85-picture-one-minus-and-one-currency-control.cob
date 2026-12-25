      *>--- conformance-case
      *> id: r85-picture-one-minus-and-one-currency-control
      *> rules: [1985-SR-VI.5.9.6-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-one-minus-and-one-currency: two
      *> occurrences of the currency symbol, a floating string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MCSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC -$$.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
