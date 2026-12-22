      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-1-3
      *> rules: [2014-SR-8.4.2.11.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.11.2 SR1 (Data-address-identifier). A refusal: the
      *> rule forbids line 25 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2784 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1FM.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR1FM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSR1F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FW PIC X(4) VALUE "FACT".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LP USAGE POINTER.
       PROCEDURE DIVISION.
           SET LP TO ADDRESS OF FW.
       END METHOD FM.
       END FACTORY.
       END CLASS PSR1F.
