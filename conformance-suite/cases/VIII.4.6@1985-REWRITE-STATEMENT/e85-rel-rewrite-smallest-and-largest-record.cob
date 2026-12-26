      *>--- conformance-case
      *> id: e85-rel-rewrite-smallest-and-largest-record
      *> rules: [1985-GR-VIII.4.6.4-12, 1985-GR-VII.3.8.4-10]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.6.4 GR12: the number of character positions of the
      *> record "must not be larger than the largest or smaller than the
      *> smallest number of character positions allowed by the RECORD IS
      *> VARYING clause". The numbers 5 and 20 themselves are allowed:
      *> record 1, written with 10 positions, is rewritten with 5, record
      *> 2 with 20, and a READ gives the new lengths and the new
      *> contents.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DRLM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DRLM.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON N.
       01  F-R PIC X(20).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  K PIC 9(2).
       01  N PIC 9(2).
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "OLD-OLD-OLD-OLD-OLD-" TO F-R.
           MOVE 10 TO N.
           MOVE 1 TO K.
           WRITE F-R INVALID KEY DISPLAY "W1 INVALID".
           MOVE "OLD-OLD-OLD-OLD-OLD-" TO F-R.
           MOVE 2 TO K.
           WRITE F-R INVALID KEY DISPLAY "W2 INVALID".
           CLOSE F.
           OPEN I-O F.
           MOVE "ABCDEFGHIJKLMNOPQRST" TO F-R.
           MOVE 5 TO N.
           MOVE 1 TO K.
           REWRITE F-R INVALID KEY DISPLAY "R1 INVALID".
           DISPLAY "REWRITE 5 " ST.
           MOVE "ABCDEFGHIJKLMNOPQRST" TO F-R.
           MOVE 20 TO N.
           MOVE 2 TO K.
           REWRITE F-R INVALID KEY DISPLAY "R2 INVALID".
           DISPLAY "REWRITE 20 " ST.
           MOVE 1 TO K.
           PERFORM P2.
           MOVE 2 TO K.
           PERFORM P2.
           CLOSE F.
           STOP RUN.
       P2.
           MOVE 0 TO N.
           READ F INVALID KEY DISPLAY "READ INVALID".
           MOVE N TO N-E.
           DISPLAY N-E " " F-R (1:N).
