      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p3
      *> rules: [2002-GR-9.1.15-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.15 p3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKMAN2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AFILE ASSIGN TO "LOCKTST"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-STA.
           SELECT BFILE ASSIGN TO "LOCKTST"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-STB.
       DATA DIVISION.
       FILE SECTION.
       FD  AFILE.
       01  AREC PIC X(5).
       FD  BFILE.
       01  BREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STA PIC XX.
       01  WS-STB PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT AFILE
           MOVE "ALPHA" TO AREC
           WRITE AREC
           CLOSE AFILE
           OPEN I-O AFILE
           READ AFILE WITH LOCK
           DISPLAY WS-STA
           OPEN INPUT BFILE
           READ BFILE
           DISPLAY WS-STB
           UNLOCK AFILE RECORD
           CLOSE BFILE
           OPEN INPUT BFILE
           READ BFILE
           DISPLAY WS-STB
           DISPLAY BREC
           CLOSE BFILE
           CLOSE AFILE
           STOP RUN.
