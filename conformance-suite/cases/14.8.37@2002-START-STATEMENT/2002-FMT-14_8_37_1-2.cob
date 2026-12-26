      *>--- conformance-case
      *> id: 2002-FMT-14_8_37_1-2
      *> rules: [2002-FMT-14.8.37.1, SR-14.9.41.3-3,
      *>    2014-SR-14.9.37.2-3, 2002-SR-14.8.37.2-3,
      *>    2002-GR-14.8.37.3-17, 2014-GR-14.9.37.3-17,
      *>    GR-14.9.41.4-17]
      *> accept: {from: 2002}
      *> requires: [A.3-39, A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.8.37.1: KEY relational-operator { data-name-1 |
      *> record-key-name-1 }. The prime record key is a
      *> record-key-name, SK, made of two items by the SOURCE phrase;
      *> the relational operators are those of a general relation but
      *> IS NOT EQUAL TO (§2002:14.8.37.2 SR3), in words and in
      *> signs. The keys are AA (record 1), BB (2) and CC (3) in
      *> STANDARD-1; SK gets its value from its two items. After an
      *> operator that looks up the file READ NEXT gives the first
      *> record that satisfies it, after one that looks down READ
      *> PREVIOUS the last. An equal START for AB finds none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTOPS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "strtops.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               COLLATING SEQUENCE IS ISO-SEQ
               RECORD KEY IS SK SOURCE IS F-K1 F-K2.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R.
          05 F-K1 PIC X.
          05 F-N PIC X.
          05 F-K2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "A1A" TO F-R
           WRITE F-R INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE "B2B" TO F-R
           WRITE F-R INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE "C3C" TO F-R
           WRITE F-R INVALID KEY DISPLAY "INVALID" END-WRITE
           CLOSE F
           OPEN INPUT F
           MOVE "B" TO F-K1
           MOVE "B" TO F-K2
           START F KEY IS EQUAL TO SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "EQUAL " F-N
           MOVE "B" TO F-K1
           MOVE "B" TO F-K2
           START F KEY = SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "= SIGN " F-N
           MOVE "B" TO F-K1
           MOVE "B" TO F-K2
           START F KEY IS GREATER THAN SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "GREATER " F-N
           MOVE "A" TO F-K1
           MOVE "B" TO F-K2
           START F KEY > SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "> SIGN " F-N
           MOVE "B" TO F-K1
           MOVE "B" TO F-K2
           START F KEY IS NOT LESS THAN SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "NOT LESS " F-N
           MOVE "A" TO F-K1
           MOVE "B" TO F-K2
           START F KEY NOT < SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "NOT < SIGN " F-N
           MOVE "C" TO F-K1
           MOVE "C" TO F-K2
           START F KEY IS GREATER THAN OR EQUAL TO SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "GREATER OR EQUAL " F-N
           MOVE "B" TO F-K1
           MOVE "C" TO F-K2
           START F KEY >= SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY ">= SIGN " F-N
           MOVE "B" TO F-K1
           MOVE "B" TO F-K2
           START F KEY IS LESS THAN SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F PREVIOUS RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "LESS " F-N
           MOVE "D" TO F-K1
           MOVE "D" TO F-K2
           START F KEY < SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F PREVIOUS RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "< SIGN " F-N
           MOVE "B" TO F-K1
           MOVE "B" TO F-K2
           START F KEY IS NOT GREATER THAN SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F PREVIOUS RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "NOT GREATER " F-N
           MOVE "B" TO F-K1
           MOVE "C" TO F-K2
           START F KEY NOT > SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F PREVIOUS RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "NOT > SIGN " F-N
           MOVE "A" TO F-K1
           MOVE "A" TO F-K2
           START F KEY IS LESS THAN OR EQUAL TO SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F PREVIOUS RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "LESS OR EQUAL " F-N
           MOVE "C" TO F-K1
           MOVE "D" TO F-K2
           START F KEY <= SK
               INVALID KEY DISPLAY "INVALID"
           END-START
           READ F PREVIOUS RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "<= SIGN " F-N
           MOVE "A" TO F-K1
           MOVE "B" TO F-K2
           START F KEY = SK
               INVALID KEY DISPLAY "NONE EQUAL"
               NOT INVALID KEY DISPLAY "FOUND"
           END-START
           CLOSE F
           STOP RUN.
