      *>--- conformance-case
      *> id: read-key-of-another-file-control
      *> rules: [2002-SR-14.8.29.2-10, 2014-SR-14.9.29.2-9,
      *>    SR-14.9.30.3-11, 1985-SR-IX.4.5.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of read-key-of-another-file: the KEY phrase names
      *> the record key of F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RKO-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RKOF.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS FK.
           SELECT G ASSIGN TO "A3RKOG.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS GK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FK PIC X(4).
           05 FV PIC X(4).
       FD  G.
       01  GR.
           05 GK PIC X(4).
           05 GV PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT G.
           CLOSE G.
           OPEN OUTPUT F.
           MOVE "0001AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F G.
           MOVE "0001" TO FK.
           MOVE "0001" TO GK.
           READ F KEY IS FK INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY "READ " FV.
           CLOSE F G.
           STOP RUN.
