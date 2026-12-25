      *>--- conformance-case
      *> id: currency-symbol-twice-same-string
      *> rules: [2002-SR-12.2.6.2-22]
      *> flag: {kind: syntax, at: [2002]}
      *> control: currency-picture-symbol-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR22: "No two occurrences of literal-8 may be
      *> the same value."
      *> Both clauses give the symbol U and the same currency string.
      *> §2014:12.3.6.2 SR21 admits that; a compiler that applies that
      *> rule at 2002 accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06CPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U"
<<         CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC U99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO E
           DISPLAY E
           STOP RUN.
