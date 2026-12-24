      *>--- conformance-case
      *> id: suite14-currency-symbol-numeric-literal
      *> rules: [SR-12.3.7.3-26, 2014-SR-12.3.6.2-26,
      *>    2002-SR-12.2.6.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_currency_string_with_symbol
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR26: "Literal-8 shall be an alphanumeric or
      *> national literal"
      *> Literal-8 is a numeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1N334TG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "EU" PICTURE SYMBOL 5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
