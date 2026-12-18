      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-8
      *> rules: [2002-GR-14.8.29.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR8 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK1
               LOCK MODE IS MANUAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "LOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK2
               LOCK MODE IS MANUAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  RK1 PIC 9(4).
       01  RK2 PIC 9(4).
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           CONTINUE.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       D2-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT F1
           MOVE 1 TO RK1
           MOVE "RECORD-ONE" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O SHARING WITH ALL OTHER F1
           OPEN I-O SHARING WITH ALL OTHER F2
           MOVE 1 TO RK1
           READ F1 WITH LOCK
           IF FS1 = "00"
               DISPLAY "FIRST READ OK"
           ELSE
               DISPLAY "FIRST READ FAILED"
           END-IF
           MOVE 1 TO RK2
           READ F2 WITH LOCK
           IF FS2 (1:1) NOT = "0"
               DISPLAY "SECOND READ CONFLICT"
           ELSE
               DISPLAY "SECOND READ SUCCEEDED"
           END-IF
           CLOSE F2
           CLOSE F1
           STOP RUN.
