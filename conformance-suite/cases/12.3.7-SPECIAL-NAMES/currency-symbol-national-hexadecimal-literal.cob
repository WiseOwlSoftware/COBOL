      *>--- conformance-case
      *> id: currency-symbol-national-hexadecimal-literal
      *> rules: [SR-12.3.7.3-26, 2014-SR-12.3.6.2-26]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: currency-symbol-national-and-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR26 (§2014:12.3.6.2 SR26): literal-8
      *> "shall be neither a figurative constant nor a hexadecimal
      *> literal". NX"0055" is a national literal in hexadecimal
      *> format; its character, U in the UTF-16 encoding, is one
      *> that SR27 allows. Fails if only the alphanumeric form
      *> X"..." is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL NX"0055".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
