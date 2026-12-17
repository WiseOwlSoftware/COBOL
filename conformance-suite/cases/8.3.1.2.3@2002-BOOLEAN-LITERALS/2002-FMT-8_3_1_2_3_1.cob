      *>--- conformance-case
      *> id: 2002-FMT-8_3_1_2_3_1
      *> rules: [2002-FMT-8.3.1.2.3.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.1 (Boolean literals). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2630 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS PIC 1(8) VALUE BX"G1".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
