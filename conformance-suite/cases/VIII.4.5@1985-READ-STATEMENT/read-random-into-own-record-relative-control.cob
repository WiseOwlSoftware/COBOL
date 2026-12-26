      *>--- conformance-case
      *> id: read-random-into-own-record-relative-control
      *> rules: [1985-SR-VIII.4.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of read-random-into-own-record-relative:
      *> identifier-1 is an item of working storage and receives record
      *> 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRRELC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdrrel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  W PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE.
           CLOSE F.
           OPEN INPUT F.
           READ F INTO W INVALID KEY DISPLAY "NONE" END-READ.
           CLOSE F.
           DISPLAY "W=" W.
           STOP RUN.
