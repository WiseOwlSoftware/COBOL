      *>--- conformance-case
      *> id: 2002-SR-A_2_5_2-1-2
      *> rules: [2002-SR-A.2.5.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.2 SR1 (RECEIVE statement). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL6170 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVSR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF PIC X(10).
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           STATUS KEY IS IN-STAT.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       P1.
           MOVE "Q1" TO IN-Q.
           RECEIVE CIN MESSAGE INTO BUF NO DATA DISPLAY "ND".
           RECEIVE COUT MESSAGE INTO BUF NO DATA DISPLAY "ND".
           STOP RUN.
