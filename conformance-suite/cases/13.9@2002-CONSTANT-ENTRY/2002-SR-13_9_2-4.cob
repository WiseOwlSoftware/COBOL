      *>--- conformance-case
      *> id: 2002-SR-13_9_2-4
      *> rules: [2002-SR-13.9.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR4 (Constant entry). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT AS LENGTH OF X.
       01 X.
          05 E PIC X OCCURS C TIMES.
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
