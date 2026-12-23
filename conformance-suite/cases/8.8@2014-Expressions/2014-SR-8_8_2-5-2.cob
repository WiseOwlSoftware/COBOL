      *>--- conformance-case
      *> id: 2014-SR-8_8_2-5-2
      *> rules: [2014-SR-8.8.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.2 SR5 (Expressions). A refusal: the rule forbids line
      *> 8 of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL2269 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BT5L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B2 PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE BR = B"1100" (B2)
           DISPLAY "DONE"
           STOP RUN.
