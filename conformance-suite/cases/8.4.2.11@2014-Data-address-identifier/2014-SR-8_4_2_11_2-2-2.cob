      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-2-2
      *> rules: [SR-8.4.3.11.3-2, 2014-SR-8.4.2.11.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_4_2_11_2-2-2-control
      *>---
      *> §2014:8.4.2.11.2 SR2 (Data-address-identifier). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2785 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR2B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       01  T-REC IS TYPEDEF STRONG.
           05 T-A PIC X(4).
       01  S TYPE T-REC.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF T-A OF S
           STOP RUN.
       END PROGRAM PSR2B.
