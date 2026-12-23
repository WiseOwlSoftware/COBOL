      *>--- conformance-case
      *> id: 2014-SR-13_5_2-1
      *> rules: [2014-SR-13.5.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.5.2 SR1 (Working-storage section). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1519 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Draft witness for 2014-SR-13.5.2-1: WORKING-STORAGE in an interface; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DWSI.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM DWSI.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. DWSII.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END METHOD PING.
       END INTERFACE DWSII.
