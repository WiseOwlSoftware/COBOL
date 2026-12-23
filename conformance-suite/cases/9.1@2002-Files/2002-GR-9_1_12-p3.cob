      *>--- conformance-case
      *> id: 2002-GR-9_1_12-p3
      *> rules: [2002-GR-9.1.12-p3, 2014-GR-9.1.12-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 p3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FATALIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FATALIO.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "START"
           READ F1
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END"
           END-READ
           STOP RUN.
