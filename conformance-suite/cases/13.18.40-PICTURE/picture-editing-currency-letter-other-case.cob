      *>--- conformance-case
      *> id: picture-editing-currency-letter-other-case
      *> rules: [SR-13.18.40.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13r-picture-currency-editing-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR8: "Character-1 shall be any basic
      *> letter in the COBOL character set except those specified
      *> in a CURRENCY-SIGN clause". The CURRENCY SIGN clause
      *> specifies U; character-1 is u, the same currency symbol
      *> (§2023:12.3.7.3 SR20). Fails if character-1 is compared
      *> with the letter as the clause writes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109D01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  C2 PIC 9999u EDITING u IS ":".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
