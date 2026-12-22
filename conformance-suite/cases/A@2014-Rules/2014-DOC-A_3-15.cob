      *>--- conformance-case
      *> id: 2014-DOC-A_3-15
      *> rules: [2014-DOC-A.3-15, 2014-SR-11.9.8.2-1,
      *>    2014-SR-11.9.8.2-2, 2014-SR-11.9.8.2-3, 2014-SR-11.9.8.2-4,
      *>    2014-SR-11.9.8.2-5, 2014-SR-11.9.8.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.3 item 15 (?). A refusal: the rule forbids line 5 of
      *> the program below, and WiseOwl refuses it at 2014 with
      *> COBOL1564 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A315.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE FLOAT-DECIMAL-34 HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
           STOP RUN.
