      *>--- conformance-case
      *> id: 2014-SR-8_1_2-p1
      *> rules: [2014-SR-8.1.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.1.2 p1 (Character sets). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0808 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A picture symbol is a character of the COBOL character
      *> repertoire. The fullwidth letter X (U+FF38) is not in it:
      *> COBOL0808.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC Ｘ.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
