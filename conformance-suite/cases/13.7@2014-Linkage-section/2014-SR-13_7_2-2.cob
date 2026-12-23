      *>--- conformance-case
      *> id: 2014-SR-13_7_2-2
      *> rules: [2014-SR-13.7.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.7.2 SR2 (Linkage section). A refusal: the rule forbids
      *> line 2 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1513 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END PROGRAM PX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
       P1.
           GOBACK.
       END PROGRAM PX.
