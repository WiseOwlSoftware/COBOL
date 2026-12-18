      *>--- conformance-case
      *> id: 2002-GR-9_1_12_8-1
      *> rules: [2002-GR-9.1.12.8-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.8 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHR61.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A-FILE ASSIGN TO "SHRTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-STAT.
           SELECT B-FILE ASSIGN TO "SHRTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  A-FILE.
       01  A-REC PIC X(10).
       FD  B-FILE.
       01  B-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  A-STAT PIC XX.
       01  B-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       B-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON B-FILE.
       B-ERR-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT A-FILE
           MOVE "RECORD0001" TO A-REC
           WRITE A-REC
           CLOSE A-FILE
           OPEN INPUT SHARING WITH NO OTHER A-FILE
           OPEN INPUT SHARING WITH ALL OTHER B-FILE
           DISPLAY "CASE A " B-STAT
           CLOSE A-FILE
           OPEN INPUT SHARING WITH ALL OTHER A-FILE
           OPEN INPUT SHARING WITH ALL OTHER B-FILE
           DISPLAY "CASE OK " B-STAT
           CLOSE B-FILE
           CLOSE A-FILE
           OPEN INPUT SHARING WITH ALL OTHER A-FILE
           OPEN OUTPUT SHARING WITH ALL OTHER B-FILE
           DISPLAY "CASE E " B-STAT
           CLOSE A-FILE
           STOP RUN.
