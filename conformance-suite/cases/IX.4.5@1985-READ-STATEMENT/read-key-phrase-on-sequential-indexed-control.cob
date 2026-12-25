      *>--- conformance-case
      *> id: read-key-phrase-on-sequential-indexed-control
      *> rules: [1985-SR-IX.4.5.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR4: "Format 1 must be used for all files in
      *> sequential access mode." The control of
      *> read-key-phrase-on-sequential-indexed: the READ statement has
      *> no KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610R1C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M610R1.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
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
           READ F.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
