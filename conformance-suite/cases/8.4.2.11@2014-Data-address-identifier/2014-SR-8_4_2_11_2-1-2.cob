      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-1-2
      *> rules: [SR-8.4.3.11.3-1, 2014-SR-8.4.2.11.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_4_2_11_2-1-2-control
      *>---
      *> §2014:8.4.2.11.2 SR1 (Data-address-identifier). A refusal: the
      *> rule forbids line 25 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2784 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1WM.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR1WM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSR1W INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OW PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LP USAGE POINTER.
       PROCEDURE DIVISION.
<<         SET LP TO ADDRESS OF OW.
       END METHOD M.
       END OBJECT.
       END CLASS PSR1W.
