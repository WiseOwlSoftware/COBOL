      *>--- conformance-case
      *> id: 2002-SR-A_2_3_2-1-2
      *> rules: [2002-SR-A.2.3.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3.2 SR1 (ENABLE statement). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL6170 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENBSR1.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           STATUS KEY IS IN-STAT.
       CD  CIO FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM
           STATUS KEY IS IO-STAT.
       CD  COUT FOR OUTPUT
           STATUS KEY IS O-STAT.
       PROCEDURE DIVISION.
       P1.
           ENABLE INPUT CIN.
           ENABLE INPUT COUT.
           STOP RUN.
