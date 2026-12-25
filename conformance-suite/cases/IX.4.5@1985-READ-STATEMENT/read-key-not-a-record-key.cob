      *>--- conformance-case
      *> id: read-key-not-a-record-key
      *> rules: [2002-SR-14.8.29.2-10, 2014-SR-14.9.29.2-9,
      *>    SR-14.9.30.3-11, 1985-SR-IX.4.5.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: read-key-not-a-record-key-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDNKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdnkey.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
           05 V PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           MOVE "0001" TO K.
<<         READ F KEY IS V INVALID KEY CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
