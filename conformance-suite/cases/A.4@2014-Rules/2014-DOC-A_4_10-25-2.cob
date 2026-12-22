      *>--- conformance-case
      *> id: 2014-DOC-A_4_10-25-2
      *> rules: [2014-DOC-A.4.10-25, 2014-SR-14.2.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.4.10 item 25 (?). A refusal: the rule forbids line 3 of
      *> the program below, and WiseOwl refuses it at 2014 with
      *> COBOL0858 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HDR1.
       PROCEDURE DIVISION RAISING EC-REPORT-ACTIVE.
       P.
           GOBACK.
