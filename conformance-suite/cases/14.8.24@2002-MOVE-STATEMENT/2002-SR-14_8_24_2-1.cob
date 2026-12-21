      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-1
      *> rules: [2002-SR-14.8.24.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR1 (MOVE statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0809 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.24.2 SR1: "The class of identifier-1 or identifier-2
      *> shall not be index, object, or pointer." O1 and O2 are
      *> universal object references (class object).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE.
       01 O2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           MOVE O1 TO O2
           IF O2 = NULL DISPLAY "O2 NULL" END-IF
           STOP RUN.
