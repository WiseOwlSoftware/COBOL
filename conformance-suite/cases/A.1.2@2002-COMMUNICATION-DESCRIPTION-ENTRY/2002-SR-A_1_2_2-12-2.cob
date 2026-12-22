      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-12-2
      *> rules: [2002-SR-A.1.2.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR12 (Communication description entry). A
      *> refusal: the rule forbids line 12 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL2270 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDUNSUB.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "0" TO ERR-KEY
           DISPLAY "NOT REACHED"
           STOP RUN.
