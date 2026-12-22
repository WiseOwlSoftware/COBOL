      *>--- conformance-case
      *> id: 2014-SR-13_10_2-9-3
      *> rules: [2014-SR-13.10.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.10.2 SR9 (Constant entry). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1547 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 Y PIC X(4).
       01 K CONSTANT AS BYTE-LENGTH OF X.
       01 K CONSTANT AS BYTE-LENGTH OF Y.
       PROCEDURE DIVISION.
       P1.
       DISPLAY "DONE"
       STOP RUN.
