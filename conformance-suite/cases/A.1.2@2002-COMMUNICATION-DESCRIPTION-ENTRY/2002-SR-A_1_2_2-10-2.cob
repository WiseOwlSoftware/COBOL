      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-10-2
      *> rules: [2002-SR-A.1.2.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR10 (Communication description entry). A
      *> refusal: the rule forbids line 7 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL6169 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDDUP.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DUP-NAME
           TEXT LENGTH IS DUP-NAME
           STATUS KEY IS STAT-KEY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REACHED"
           STOP RUN.
