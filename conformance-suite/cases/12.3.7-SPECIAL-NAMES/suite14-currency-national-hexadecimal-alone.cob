      *>--- conformance-case
      *> id: suite14-currency-national-hexadecimal-alone
      *> rules: [SR-12.3.7.3-19, 2014-SR-12.3.6.2-19]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_currency_strings_and_symbols
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR19: "If literal-7 is an alphanumeric or
      *> national literal in hexadecimal format, the PICTURE SYMBOL
      *> phrase shall be present"
      *> Literal-7 is a national hexadecimal literal and the PICTURE
      *> SYMBOL phrase is absent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WPCYJZ2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS NX"0024".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
