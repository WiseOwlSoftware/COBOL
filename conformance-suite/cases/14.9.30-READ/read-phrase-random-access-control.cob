*>--- conformance-case
*> id: read-phrase-random-access-control
*> rules: [SR-14.9.30.3-6, 2014-SR-14.9.29.2-5, 2002-SR-14.8.29.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> read-phrase-random-access:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB144N4-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "n4.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD X.
       01 X-R.
          05 X-KEY PIC X(3).
          05 X-VAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT X
           CLOSE X
           OPEN INPUT X
           MOVE "K01" TO X-KEY
           READ X INVALID KEY DISPLAY "NONE"
           END-READ
           STOP RUN.
