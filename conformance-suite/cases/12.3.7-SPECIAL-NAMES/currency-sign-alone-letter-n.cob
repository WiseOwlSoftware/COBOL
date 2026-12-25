      *>--- conformance-case
      *> id: currency-sign-alone-letter-n
      *> rules: [SR-12.3.7.3-22]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: currency-sign-alone-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR22: without the PICTURE SYMBOL phrase
      *> literal-7 is a single character that is none of the letters
      *> listed in b). Literal-7 is the letter N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BCLN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "N".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
