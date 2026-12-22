      *>--- conformance-case
      *> id: 2014-GR-8_6_2-p5
      *> rules: [2014-GR-8.6.2-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.6.2 p5 (Scope and life cycle of data). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2404 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r1
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
