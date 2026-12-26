      *>--- conformance-case
      *> id: picture_one_z_beside_one_currency_symbol
      *> rules: [2002-SR-13.16.38.2-24, 2014-SR-13.18.40.2-25,
      *>    SR-13.18.40.3-27]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of picture-one-z-beside-a-currency-string: one
      *> currency symbol is no string of two or more, so only the
      *> string of one Z is left. 5 in $Z9 is the currency sign, a
      *> space for the leading zero and the digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICONEZC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC $Z9.
       PROCEDURE DIVISION.
       M-P.
           MOVE 5 TO E
           DISPLAY "[" E "]"
           STOP RUN.
