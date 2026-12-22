      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p3
      *> rules: [2002-SR-8.4.5.4-p3, 2014-SR-8.4.5.4-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.4 p3 (Scope of names). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0822 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * INTERFACE WHOSE TWO METHODS SHARE ONE NAME
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE1.
       PROCEDURE DIVISION.
       METHOD-ID. MTH1. PROCEDURE DIVISION. END METHOD MTH1.
       METHOD-ID. MTH1. PROCEDURE DIVISION. END METHOD MTH1.
       END INTERFACE IFACE1.
