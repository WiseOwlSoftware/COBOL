      *>--- conformance-case
      *> id: suite14_value_of_character_items
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR4: "If the item is of class alphabetic or
      *> alphanumeric, literals in the VALUE clause shall be
      *> alphanumeric literals."
      *> The VALUE clauses of an alphabetic and an alphanumeric item
      *> have alphanumeric literals no longer than the items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1O1VXIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1 PIC A(3) VALUE "ABC".
       01 X2 PIC X(3) VALUE "D1".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X1 X2 "."
           STOP RUN.
