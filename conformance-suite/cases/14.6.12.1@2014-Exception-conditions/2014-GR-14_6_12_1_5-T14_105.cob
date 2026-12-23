      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_105
      *> rules: [2014-GR-14.6.12.1.5-T14.105]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 105 (Exception conditions). A
      *> refusal: the rule forbids line 5 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1707 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r33 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCR105.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION. USE EC EC-SCREEN-IMP.
       D-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           DISPLAY "OK"
           STOP RUN.
