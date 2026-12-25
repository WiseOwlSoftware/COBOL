      *>--- conformance-case
      *> id: read-random-ignoring-with-lock-control
      *> rules: [2002-SR-14.8.29.2-4, 2014-SR-14.9.29.2-3,
      *>    SR-14.9.30.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> The control of read-random-ignoring-with-lock: the READ
      *> statement has the IGNORING LOCK phrase alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RIL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RIL.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
           READ F IGNORING LOCK INVALID KEY CONTINUE END-READ.
           DISPLAY "READ " FR.
           CLOSE F.
           STOP RUN.
