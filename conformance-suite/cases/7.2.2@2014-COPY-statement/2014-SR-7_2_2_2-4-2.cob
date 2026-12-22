      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-4-2
      *> rules: [2014-SR-7.2.2.2-4]
      *> files: [tx.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.2 SR4 (COPY statement). A refusal: the rule forbids
      *> line 4 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2450 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPL.
       PROCEDURE DIVISION.
           COPY "tx" OF "a" & "b".
           STOP RUN.
