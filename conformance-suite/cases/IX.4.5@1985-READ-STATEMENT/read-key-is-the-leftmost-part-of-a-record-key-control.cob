      *>--- conformance-case
      *> id: read-key-is-the-leftmost-part-of-a-record-key-control
      *> rules: [1985-SR-IX.4.5.3-2, 2002-SR-14.8.29.2-10,
      *>    2014-SR-14.9.29.2-9, SR-14.9.30.3-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of read-key-is-the-leftmost-part-of-a-record-key:
      *> the KEY phrase names the record key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18REC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18REC.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  K.
               10  K1 PIC X(2).
               10  K2 PIC X(2).
           05  D PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AABBREC1" TO R.
           WRITE R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE "AABB" TO K.
           READ F KEY IS K INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
