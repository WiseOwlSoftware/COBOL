      *>--- conformance-case
      *> id: c13r-picture-editing-currency-letter-flagged
      *> rules: [SR-13.18.40.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13r-picture-currency-editing-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR8 "Character-1 shall be any basic letter in
      *> the COBOL character set except those specified in a
      *> CURRENCY-SIGN clause or a basic letter character A, B, C, D, E,
      *> N, P, R, S, V, X, Z or their lowercase equivalents."
      *> Character-1 is U, which the CURRENCY SIGN clause specifies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RCEDU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  C2 PIC 9999U EDITING U IS ":".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
