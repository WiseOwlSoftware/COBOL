      *>--- conformance-case
      *> id: pb9458-value-sign-at-each-end-85-control
      *> rules: [1985-SR-IV.4.2.2.2.2-2]
      *> source-format: fixed
      *> accept: [85]
      *>---
      *> The control of pb9458-value-sign-at-each-end-85: the one
      *> sign is the leftmost character of the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9458EC.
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
