      *>--- conformance-case
      *> id: 2002-GR-9_1_12-7
      *> rules: [2002-GR-9.1.12-7, 2014-GR-9.1.12-7,
      *>    2014-GR-12.4.4.8.3-4, 2002-GR-9.1.12.6-1,
      *>    2014-GR-9.1.12.6-1, 2002-GR-12.3.4.8.3-4]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12 GR7 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKT.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "LOCKT.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1 F2.
       D1-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           OPEN OUTPUT F1
           MOVE "AAAAAAAAAA" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O SHARING WITH ALL OTHER F1
           OPEN I-O SHARING WITH ALL OTHER F2
           READ F1
           DISPLAY FS1
           READ F2
           DISPLAY FS2
           CLOSE F1 F2
           STOP RUN.
