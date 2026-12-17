      *>--- conformance-case
      *> id: 2002-SR-14_5_12_1-p7
      *> rules: [2002-SR-14.5.12.1-p7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1 p7 (Condition handling). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2773 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           RAISE EXCEPTION EC-USER-BAD-.
           STOP RUN.
