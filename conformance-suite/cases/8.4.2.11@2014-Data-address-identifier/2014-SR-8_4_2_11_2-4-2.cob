      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-4-2
      *> rules: [SR-8.4.3.11.3-4, 2014-SR-8.4.2.11.2-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_4_2_11_2-4-2-control
      *>---
      *> §2014:8.4.2.11.2 SR4 (Data-address-identifier). A refusal: the
      *> rule forbids line 14 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2786 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR4B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BR.
           05 B1 PIC 1(3) USAGE BIT.
           05 B2 PIC 1(5) USAGE BIT.
       01  BT.
           05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01  I PIC 9 VALUE 1.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF BX(I)
           STOP RUN.
       END PROGRAM PSR4B.
