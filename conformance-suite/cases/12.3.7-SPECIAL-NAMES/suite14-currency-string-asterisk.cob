      *>--- conformance-case
      *> id: suite14-currency-string-asterisk
      *> rules: [SR-12.3.7.3-23, 2014-SR-12.3.6.2-23,
      *>    2002-SR-12.2.6.2-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_currency_string_with_symbol
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR23b: "except for the digits 0 through 9 and
      *> the characters"
      *> The currency string contains the character *
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1AQ9GCQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "E*" PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
