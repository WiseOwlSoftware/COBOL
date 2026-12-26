      *>--- conformance-case
      *> id: r85-picture-one-minus-and-one-currency-control-at-2002
      *> rules: [2002-SR-13.16.38.2-9, 2014-SR-13.18.40.2-8]
      *> accept: [2002, 2014]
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
