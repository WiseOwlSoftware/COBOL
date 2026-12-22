      *>--- conformance-case
      *> id: 2014-SR-8_4_2_3_2-1-2
      *> rules: [2014-SR-8.4.2.3.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.3.2 SR1 (Reference-modification). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1647 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r2
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 H PIC X(2) VALUE "AB".
          05 D PIC X DYNAMIC LENGTH LIMIT 4.
       PROCEDURE DIVISION.
       P1.
           DISPLAY G(1:1)
           STOP RUN.
