      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-11-2
      *> rules: [2002-SR-A.1.2.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR11 (Communication description entry). A
      *> refusal: the rule forbids line 11 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL2096 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSUB.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TERM1" TO SYM-DEST (1)
           DISPLAY "NOT REACHED"
           STOP RUN.
