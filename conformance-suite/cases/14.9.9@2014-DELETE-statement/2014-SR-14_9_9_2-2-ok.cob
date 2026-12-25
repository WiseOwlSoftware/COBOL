      *>--- conformance-case
      *> id: 2014-SR-14_9_9_2-2-ok
      *> rules: [2002-SR-14.8.9.2-2, 2014-SR-14.9.9.2-2,
      *>    SR-14.9.10.3-2, 1985-SR-IX.4.3.3-1, FMT-14.9.51.2]
      *> accept: {from: 85}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_9_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S50D2-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S50D2-C.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "AAAA" TO REC
           WRITE REC INVALID KEY CONTINUE END-WRITE
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           DELETE F RECORD END-DELETE
           DISPLAY "DONE"
           STOP RUN.
