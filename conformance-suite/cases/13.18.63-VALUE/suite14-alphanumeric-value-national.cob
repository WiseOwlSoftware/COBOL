      *>--- conformance-case
      *> id: suite14-alphanumeric-value-national
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_value_of_character_items
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR4: "If the item is of class alphabetic or
      *> alphanumeric, literals in the VALUE clause shall be
      *> alphanumeric literals."
      *> The literal of an alphanumeric item is national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W16VALJ7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 X1 PIC X(3) VALUE N"ABC".
       01 X2 PIC X(3) VALUE "D1".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X1 X2 "."
           STOP RUN.
