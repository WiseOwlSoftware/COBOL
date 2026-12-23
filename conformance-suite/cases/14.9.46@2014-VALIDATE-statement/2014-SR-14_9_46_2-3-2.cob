      *>--- conformance-case
      *> id: 2014-SR-14_9_46_2-3-2
      *> rules: [2014-SR-14.9.46.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.46.2 SR3 (VALIDATE statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL4779 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTOPD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A PIC 9.
           05  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR REC.
       PROCEDURE DIVISION.
       M1.
           VALIDATE REC
           STOP RUN.
