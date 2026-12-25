      *>--- conformance-case
      *> id: read-random-into-beside-numeric-record-control
      *> rules: [2002-SR-14.8.29.2-1, 2014-SR-14.9.29.2-1,
      *>    SR-14.9.30.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of read-random-into-beside-numeric-record: both
      *> records of the file are alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RIN-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RIN.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       01  FN PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  W PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
           READ F INTO W INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY "READ " W.
           CLOSE F.
           STOP RUN.
