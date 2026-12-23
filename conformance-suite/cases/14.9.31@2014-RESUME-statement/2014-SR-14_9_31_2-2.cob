      *>--- conformance-case
      *> id: 2014-SR-14_9_31_2-2
      *> rules: [2014-SR-14.9.31.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.31.2 SR2 (RESUME statement). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0713 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR2RG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "SR2RG.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRF REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 DET TYPE DETAIL.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       DECLARATIVES.
       G SECTION.
           USE GLOBAL BEFORE REPORTING DET.
       G1.
           DISPLAY "G-START"
           RESUME AT NEXT STATEMENT
           DISPLAY "G-END".
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D1.
           DISPLAY "D-START"
           CONTINUE
           DISPLAY "D-END".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRF
           INITIATE R1
           GENERATE DET
           TERMINATE R1
           CLOSE PRF
           DISPLAY "MAIN-END"
           STOP RUN.
