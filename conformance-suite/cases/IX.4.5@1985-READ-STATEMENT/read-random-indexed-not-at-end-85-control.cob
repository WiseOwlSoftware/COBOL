      *>--- conformance-case
      *> id: read-random-indexed-not-at-end-85-control
      *> rules: [1985-SR-IX.4.5.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of read-random-indexed-not-at-end-85: the READ has
      *> the NOT INVALID KEY phrase of format 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18RBC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18RBC.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  K PIC X(4).
           05  D PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           DISPLAY "FILE ERROR".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "0001" TO K.
           MOVE "REC1" TO D.
           WRITE R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE "0001" TO K.
           READ F NOT INVALID KEY DISPLAY "FOUND" END-READ.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
