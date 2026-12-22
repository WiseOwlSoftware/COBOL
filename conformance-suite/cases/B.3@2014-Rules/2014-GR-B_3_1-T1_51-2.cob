      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_51-2
      *> rules: [2014-GR-B.3.1-T1.51]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 51 (?). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2773 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R51N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BゕC PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           DISPLAY BゕC.
           STOP RUN.
