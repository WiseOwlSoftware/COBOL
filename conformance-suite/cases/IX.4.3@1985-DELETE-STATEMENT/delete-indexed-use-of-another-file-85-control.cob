      *>--- conformance-case
      *> id: delete-indexed-use-of-another-file-85-control
      *> rules: [1985-SR-IX.4.3.3-2]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> The control of delete-indexed-use-of-another-file-85: the USE
      *> procedure is that of F, so the DELETE statement needs no
      *> INVALID KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5DELI-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "X5DELIF.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS F-KEY.
           SELECT G ASSIGN TO "X5DELIG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05  F-KEY PIC X(2).
           05  F-TXT PIC X(4).
       FD  G.
       01  GR PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT G.
           CLOSE G.
           OPEN OUTPUT F.
           MOVE "K1AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN I-O F.
           MOVE "K1" TO F-KEY.
           DELETE F RECORD.
           MOVE "K1" TO F-KEY.
           READ F INVALID KEY DISPLAY "DELETED".
           CLOSE F.
           STOP RUN.
