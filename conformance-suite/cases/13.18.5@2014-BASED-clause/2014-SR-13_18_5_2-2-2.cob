      *>--- conformance-case
      *> id: 2014-SR-13_18_5_2-2-2
      *> rules: [2014-SR-13.18.5.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.5.2 SR2 (BASED clause). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2560 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSTAB.
      * SR2: variable-length group by a dynamic-capacity table.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G BASED.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN C.
       PROCEDURE DIVISION.
           STOP RUN.
