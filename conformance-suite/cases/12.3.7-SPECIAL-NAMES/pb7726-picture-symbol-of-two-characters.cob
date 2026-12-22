      *>--- conformance-case
      *> id: pb7726-picture-symbol-of-two-characters
      *> rules: [2002-SR-12.2.6.2-22, SR-12.3.7.3-26]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7726_conforming_twins
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR22: literal-8 "shall be an alphanumeric
      *> literal consisting of a single character"; §2014:12.3.6.2 SR26
      *> and §2023:12.3.7.3 SR26: "an alphanumeric or national literal
      *> consisting of a single character".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "EU".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END".
           STOP RUN.
