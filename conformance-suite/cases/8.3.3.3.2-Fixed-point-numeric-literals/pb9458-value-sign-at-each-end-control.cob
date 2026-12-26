      *>--- conformance-case
      *> id: pb9458-value-sign-at-each-end-control
      *> rules: [SR-8.3.3.3.2-2, 2014-SR-8.3.1.2.2.1-2,
      *>    2002-SR-8.3.1.2.2.1-2]
      *> source-format: fixed
      *> accept: {from: 2002}
      *>---
      *> The control of pb9458-value-sign-at-each-end: the one
      *> sign is the leftmost character of the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9458LC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC S9 VALUE -5.
       PROCEDURE DIVISION.
       P1.
           IF S = -5
               DISPLAY "MINUS FIVE"
           ELSE
               DISPLAY "OTHER"
           END-IF.
           STOP RUN.
