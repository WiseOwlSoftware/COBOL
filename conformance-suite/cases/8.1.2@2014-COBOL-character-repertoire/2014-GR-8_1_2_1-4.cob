      *>--- conformance-case
      *> id: 2014-GR-8_1_2_1-4
      *> rules: [2014-GR-8.1.2.1-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.1.2.1 GR4 (COBOL character repertoire). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2773 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r1
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Aका PIC X VALUE "k".
       PROCEDURE DIVISION.
       P1.
           DISPLAY Aका.
           STOP RUN.
