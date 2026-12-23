      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_107
      *> rules: [2014-GR-14.6.12.1.5-T14.107]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 107 (Exception conditions). A
      *> refusal: the rule forbids line 5 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1707 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r33 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCR107.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION. USE EC EC-SCREEN-LINE-NUMBER.
       D-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           DISPLAY "OK"
           STOP RUN.
