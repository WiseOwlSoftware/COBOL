      *>--- conformance-case
      *> id: 2002-GR-8_5_2-p2-2
      *> rules: [2002-GR-8.5.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 p2 (Data description and representation). A
      *> refusal: the rule forbids line 11 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL1626 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STGINS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 TA PIC X(3).
       01 R TYPE T.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           MOVE "AXA" TO TA OF R
           INSPECT R TALLYING N FOR ALL "A"
           DISPLAY N
           STOP RUN.
