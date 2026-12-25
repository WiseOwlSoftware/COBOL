      *>--- conformance-case
      *> id: currency-symbol-national-literal
      *> rules: [2002-SR-12.2.6.2-22]
      *> flag: {kind: syntax, at: [2002]}
      *> control: currency-picture-symbol-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR22: "Literal-8 shall be an alphanumeric
      *> literal consisting of a single character."
      *> N"U" is a national literal. §2014:12.3.6.2 SR26 admits one; a
      *> compiler that applies that rule at 2002 accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06CPN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL N"U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC U99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO E
           DISPLAY E
           STOP RUN.
