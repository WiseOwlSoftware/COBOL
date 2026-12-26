      *>--- conformance-case
      *> id: pb9458-value-sign-at-each-end-85
      *> rules: [1985-SR-IV.4.2.2.2.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb9458-value-sign-at-each-end-85-control
      *>---
      *> kb/Work PB9458 - §1985:IV.4.2.2.2.2 SR2: "A literal must not
      *> contain more than one sign character." -5- has two, and the
      *> second is not its leftmost character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9458E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  S PIC S9 VALUE -5-.
       PROCEDURE DIVISION.
       P1.
           IF S = -5
               DISPLAY "MINUS FIVE"
           ELSE
               DISPLAY "OTHER"
           END-IF.
           STOP RUN.
