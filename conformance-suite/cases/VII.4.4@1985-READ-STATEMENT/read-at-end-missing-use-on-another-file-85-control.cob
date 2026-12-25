      *>--- conformance-case
      *> id: read-at-end-missing-use-on-another-file-85-control
      *> rules: [1985-SR-VII.4.4.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of read-at-end-missing-use-on-another-file-85: the
      *> USE procedure is that of F, so the READ statement needs no AT
      *> END phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RDU-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RDUF.DAT".
           SELECT G ASSIGN TO "A3RDUG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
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
           MOVE "AAAA" TO FR.
           WRITE FR.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "READ " FR.
           CLOSE F.
           STOP RUN.
