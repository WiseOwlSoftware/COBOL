      *>--- conformance-case
      *> id: picture-two-different-currency-symbols-control
      *> rules: [2002-SR-13.16.38.2-20, 2014-SR-13.18.40.2-21]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of picture-two-different-currency-symbols: the
      *> character-string of A has the symbol $ alone. The item with
      *> the symbol U gets the currency string EUR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310CSC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           CURRENCY SIGN IS "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC $99.
       01  B PIC U99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO A B.
           DISPLAY "[" A "]".
           DISPLAY "[" B "]".
           STOP RUN.
