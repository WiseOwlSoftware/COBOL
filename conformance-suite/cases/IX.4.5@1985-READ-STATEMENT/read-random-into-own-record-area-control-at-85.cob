      *>--- conformance-case
      *> id: read-random-into-own-record-area-control-at-85
      *> rules: [1985-SR-IX.4.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of read-random-into-own-record-area: the READ
      *> moves the record to an item of the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRND-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdrnd.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AAAA" TO K
           WRITE R INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE
           CLOSE F
           OPEN INPUT F
           MOVE "AAAA" TO K
           READ F INTO W INVALID KEY DISPLAY "NONE" END-READ
           CLOSE F
           DISPLAY "W=" W
           STOP RUN.
