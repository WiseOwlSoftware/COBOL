      *>--- conformance-case
      *> id: 2014-SR-13_18_27_2-4
      *> rules: [SR-13.18.27.3-4, 2014-SR-13.18.27.2-4,
      *>    2002-SR-13.16.25.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: item_without_global_in_a_factory_definition
      *> source-format: fixed
      *>---
      *> §2014:13.18.27.2 SR4 (GLOBAL clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1520 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: GLOBAL in a factory definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5M002.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5M002.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 G PIC X IS GLOBAL.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS K1.
