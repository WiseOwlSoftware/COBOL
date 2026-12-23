      *>--- conformance-case
      *> id: 2014-GR-14_4_2-p1
      *> rules: [2014-GR-14.4.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.4.2 p1 (Procedures). A refusal: the rule forbids line
      *> 7 of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL0307 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNNP.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "M".
       N-P
           DISPLAY "N".
           STOP RUN.
