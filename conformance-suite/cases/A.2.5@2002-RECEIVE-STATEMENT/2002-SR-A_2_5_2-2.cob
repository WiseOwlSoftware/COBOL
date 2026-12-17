      *>--- conformance-case
      *> id: 2002-SR-A_2_5_2-2
      *> rules: [2002-SR-A.2.5.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.2 SR2 (RECEIVE statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL6171 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(5).
       01 WS-TEXT PIC X(80).
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT.
       01 CDIN-REC PIC X(87).
       PROCEDURE DIVISION.
           RECEIVE CDIN MESSAGE INTO WS-NUM
               NO DATA CONTINUE.
           STOP RUN.
