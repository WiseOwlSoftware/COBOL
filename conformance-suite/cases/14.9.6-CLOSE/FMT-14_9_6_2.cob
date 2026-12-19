      *>--- conformance-case
      *> id: FMT-14_9_6_2
      *> rules: [FMT-14.9.6.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.6.2 (CLOSE statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSEMUL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "CLOSEF1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "CLOSEF2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1 F2
           MOVE "ALPHA" TO R1
           WRITE R1
           MOVE "BRAVO" TO R2
           WRITE R2
           CLOSE F1 F2
           DISPLAY "CLOSE " S1 " " S2
           OPEN INPUT F1 F2
           READ F1
           READ F2
           DISPLAY R1 " " R2
           CLOSE F1 F2
           DISPLAY "CLOSE " S1 " " S2
           STOP RUN.
