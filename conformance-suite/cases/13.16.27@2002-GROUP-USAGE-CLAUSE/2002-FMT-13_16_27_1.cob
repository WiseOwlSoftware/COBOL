      *>--- conformance-case
      *> id: 2002-FMT-13_16_27_1
      *> rules: [2002-FMT-13.16.27.1, 2014-FMT-13.18.29.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.27.1 (GROUP-USAGE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GU1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE IS DISPLAY.
          05 F PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
