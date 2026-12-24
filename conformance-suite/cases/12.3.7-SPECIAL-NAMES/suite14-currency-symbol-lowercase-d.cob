      *>--- conformance-case
      *> id: suite14-currency-symbol-lowercase-d
      *> rules: [SR-12.3.7.3-27, 2014-SR-12.3.6.2-27,
      *>    2002-SR-12.2.6.2-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_currency_string_with_symbol
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR27b: "or their lowercase equivalents; or the
      *> space"
      *> The currency symbol is one of the excluded characters:
      *> lowercase d.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1K8BSSK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "EU" PICTURE SYMBOL "d".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
