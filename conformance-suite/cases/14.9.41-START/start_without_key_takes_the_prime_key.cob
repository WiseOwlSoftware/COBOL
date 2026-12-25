      *>--- conformance-case
      *> id: start_without_key_takes_the_prime_key
      *> rules: [GR-14.9.41.4-15, 2014-GR-14.9.37.3-15,
      *>    2002-GR-14.8.37.3-15, SR-14.9.41.3-2, 2014-SR-14.9.37.2-2,
      *>    2002-SR-14.8.37.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.4 GR15 (§2014:14.9.37.3 GR15, §2002:14.8.37.3
      *> GR15): without the KEY phrase the statement works with
      *> "data-name-1 or record-key-name-1 being the prime record key
      *> for the file". The READ statement has made the alternate key A
      *> the key of reference. START F positions by K, which is 2, and
      *> the records follow in the order of K: 22, 31. Fails if the key
      *> of reference stays A, which is 1: 31, 22.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STPRIME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "STPRIME.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS A.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X.
           05 A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "13" TO R
           PERFORM PUT-R
           MOVE "22" TO R
           PERFORM PUT-R
           MOVE "31" TO R
           PERFORM PUT-R
           CLOSE F
           OPEN INPUT F
           MOVE "03" TO R
           READ F KEY IS A
               INVALID KEY DISPLAY "NOT READ"
           END-READ
           DISPLAY R
           MOVE "21" TO R
           START F
               INVALID KEY DISPLAY "NOT STARTED"
           END-START
           PERFORM 2 TIMES
               READ F NEXT RECORD
                   AT END MOVE "--" TO R
               END-READ
               DISPLAY R
           END-PERFORM
           CLOSE F
           STOP RUN.
       PUT-R.
           WRITE R
               INVALID KEY DISPLAY "NOT WRITTEN"
           END-WRITE.
