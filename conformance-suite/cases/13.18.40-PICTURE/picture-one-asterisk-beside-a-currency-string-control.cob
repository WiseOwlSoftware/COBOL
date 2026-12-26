      *>--- conformance-case
      *> id: picture-one-asterisk-beside-a-currency-string-control
      *> rules: [2002-SR-13.16.38.2-24, 2014-SR-13.18.40.2-25,
      *>    SR-13.18.40.3-27]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of picture-one-asterisk-beside-a-currency-string:
      *> one currency symbol is no string of two or more, so only the
      *> string of one asterisk is left. 5 in $*9 is the currency sign,
      *> an asterisk for the leading zero and the digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310ASC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC $*9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E.
           DISPLAY "[" E "]".
           STOP RUN.
