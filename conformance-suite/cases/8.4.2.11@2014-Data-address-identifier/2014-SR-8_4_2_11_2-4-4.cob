      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-4-4
      *> rules: [2014-SR-8.4.2.11.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.11.2 SR4 (Data-address-identifier). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2786 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR4E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BX PIC 1(16) USAGE BIT.
       01  N PIC 9 VALUE 1.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF BX(N:8)
           STOP RUN.
       END PROGRAM PSR4E.
