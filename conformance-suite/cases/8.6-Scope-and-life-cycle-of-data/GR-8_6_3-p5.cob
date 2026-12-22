      *>--- conformance-case
      *> id: GR-8_6_3-p5
      *> rules: [GR-8.6.3-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.3 (Scope and life cycle of data). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2023 with COBOL2404 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> refused: EXTERNAL in the linkage section (§2023:8.6.3), COBOL2404
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ITEM PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
