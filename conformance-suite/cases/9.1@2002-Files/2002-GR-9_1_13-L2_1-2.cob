      *>--- conformance-case
      *> id: 2002-GR-9_1_13-L2_1-2
      *> rules: [2002-GR-9.1.13-L2.1, 2014-GR-9.1.13-L2.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.13 GRL2.1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECLOG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ECLOG.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F.
       D1-P.
           DISPLAY "EC-ATEND " ST.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-INVALID-KEY FILE F.
       D2-P.
           DISPLAY "EC-INVKEY " ST.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PARA.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "AFTER " ST
           CLOSE F
           STOP RUN.
