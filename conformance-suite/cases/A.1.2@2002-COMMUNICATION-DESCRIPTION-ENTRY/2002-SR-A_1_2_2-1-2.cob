      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-1-2
      *> rules: [2002-SR-A.1.2.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR1 (Communication description entry). A refusal:
      *> the rule forbids line 5 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL0001 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2002
      *> w3 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       CD CD-IN FOR INPUT.
       01 CD-REC PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED"
           STOP RUN.
