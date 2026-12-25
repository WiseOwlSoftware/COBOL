      *>--- conformance-case
      *> id: read-indexed-use-of-another-file-85-control
      *> rules: [1985-SR-IX.4.5.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of read-indexed-use-of-another-file-85: the USE
      *> procedure is that of F, so the READ statement needs no INVALID
      *> KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RUI-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RUIF.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS FK.
           SELECT G ASSIGN TO "A3RUIG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FK PIC X(4).
       FD  G.
       01  GR PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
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
           MOVE "AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "READ " FR.
           CLOSE F.
           STOP RUN.
