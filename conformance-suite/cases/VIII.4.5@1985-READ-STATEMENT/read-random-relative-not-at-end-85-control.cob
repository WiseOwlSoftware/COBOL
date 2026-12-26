      *>--- conformance-case
      *> id: read-random-relative-not-at-end-85-control
      *> rules: [1985-SR-VIII.4.5.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of read-random-relative-not-at-end-85: the READ
      *> has the NOT INVALID KEY phrase of format 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18RAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18RAC.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  D PIC X(4).
       WORKING-STORAGE SECTION.
       01  K PIC 9(4).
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
           MOVE 1 TO K.
           MOVE "REC1" TO D.
           WRITE R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE 1 TO K.
           READ F NOT INVALID KEY DISPLAY "FOUND" END-READ.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
