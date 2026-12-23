      *>--- conformance-case
      *> id: 2014-FMT-14_2_1
      *> rules: [2014-FMT-14.2.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.1 (Procedure division structure). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL5506 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4) COMP-5.
       PROCEDURE DIVISION USING BY VALUE OPTIONAL N.
           DISPLAY "OK".
           GOBACK.
