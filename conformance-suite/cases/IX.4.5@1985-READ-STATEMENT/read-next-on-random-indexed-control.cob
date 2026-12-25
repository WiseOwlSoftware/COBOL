      *>--- conformance-case
      *> id: read-next-on-random-indexed-control
      *> rules: [1985-SR-IX.4.5.3-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR6: "Format 2 is used for files in random
      *> access mode". The control of read-next-on-random-indexed: the
      *> READ statement has no NEXT phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610R3C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M610R3.DAT"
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
           DISPLAY "USE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "0001REC1" TO R.
           WRITE R.
           CLOSE F.
           OPEN INPUT F.
           MOVE "0001" TO K.
           READ F RECORD.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
