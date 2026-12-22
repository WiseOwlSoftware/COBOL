      *>--- conformance-case
      *> id: 2002-GR-A_1_1_1-p1-2
      *> rules: [2002-GR-A.1.1.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.1.1 p1 (Communication section). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDFIRST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       01 LOOSE-REC PIC X(87).
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED"
           STOP RUN.
