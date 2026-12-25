      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-7-4
      *> rules: [2014-SR-8.4.2.11.2-7, SR-8.4.3.11.3-6]
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_4_2_11_2-7-4-control
      *>---
      *> §2014:8.4.2.11.2 SR7 (Data-address-identifier). A refusal: the
      *> rule forbids line 17 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2785 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR7D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DR.
           05 D1 PIC X DYNAMIC LENGTH.
           05 D2 PIC X(4).
       01  DT.
           05 TE PIC X(4) OCCURS DYNAMIC CAPACITY IN TC.
       01  GT.
           05 TG OCCURS DYNAMIC CAPACITY IN TGC.
              10 TG-A PIC X(4).
       01  F1 PIC X(4).
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF TG-A(1)
           STOP RUN.
       END PROGRAM PSR7D.
