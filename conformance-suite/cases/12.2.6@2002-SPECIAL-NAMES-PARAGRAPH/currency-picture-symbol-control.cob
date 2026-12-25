      *>--- conformance-case
      *> id: currency-picture-symbol-control
      *> rules: [2002-SR-12.2.6.2-22]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR22: "Literal-8 shall be an alphanumeric
      *> literal consisting of a single character."
      *> The control of currency-symbol-national-literal and
      *> currency-symbol-twice-same-string: one CURRENCY SIGN clause
      *> with the alphanumeric symbol U. PIC U99 shows 12 as USD12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06CPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC U99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO E
           DISPLAY E
           STOP RUN.
