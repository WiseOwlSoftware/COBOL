      *>--- conformance-case
      *> id: read-key-is-the-leftmost-part-of-a-record-key
      *> rules: [1985-SR-IX.4.5.3-2, 2002-SR-14.8.29.2-10,
      *>    2014-SR-14.9.29.2-9, SR-14.9.30.3-11]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: read-key-is-the-leftmost-part-of-a-record-key-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR2: "Data-name-1 must be the name of a data
      *> item specified as a record key associated with file-name-1."
      *> §2023:14.9.30.3 SR11: it "shall be specified in the RECORD KEY
      *> clause or an ALTERNATE RECORD KEY clause associated with
      *> file-name-1". K1 begins where the record key K begins and is
      *> shorter. START may name such an item (§1985:IX.4.7.3 SR4),
      *> READ may not. Fails if a compiler shares the operand check of
      *> START.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18RE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18RE.DAT"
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
<<         READ F KEY IS K1 INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
