      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-3-2
      *> rules: [2014-SR-8.4.2.11.2-3, SR-8.4.3.11.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_4_2_11_2-3-2-control
      *>---
      *> §2014:8.4.2.11.2 SR3 (Data-address-identifier). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2785 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR3B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CR CONSTANT RECORD.
           05 CR-A PIC X(4) VALUE "ABCD".
       01  OR1.
           05 OR-A PIC X(4).
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF CR-A
           STOP RUN.
       END PROGRAM PSR3B.
