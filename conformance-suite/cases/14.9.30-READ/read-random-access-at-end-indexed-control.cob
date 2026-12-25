      *>--- conformance-case
      *> id: read-random-access-at-end-indexed-control
      *> rules: [2002-SR-14.8.29.2-6, 2014-SR-14.9.29.2-5,
      *>    SR-14.9.30.3-6, 1985-SR-IX.4.5.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of read-random-access-at-end-indexed: the READ
      *> statement has the INVALID KEY phrase of format 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RAE-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RAE.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FK PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           MOVE "0001" TO FK.
           READ F INVALID KEY DISPLAY "NONE" END-READ.
           CLOSE F.
           STOP RUN.
