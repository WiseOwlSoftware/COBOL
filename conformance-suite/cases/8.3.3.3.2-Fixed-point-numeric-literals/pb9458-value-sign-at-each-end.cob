      *>--- conformance-case
      *> id: pb9458-value-sign-at-each-end
      *> rules: [SR-8.3.3.3.2-2, 2014-SR-8.3.1.2.2.1-2,
      *>    2002-SR-8.3.1.2.2.1-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb9458-value-sign-at-each-end-control
      *>---
      *> kb/Work PB9458 - §2023:8.3.3.3.2 SR2: "A literal shall not
      *> contain more than one sign character." -5- has two, and the
      *> second is not its leftmost character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9458L.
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
