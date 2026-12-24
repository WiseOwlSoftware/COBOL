      *>--- conformance-case
      *> id: 2014-GR-12_4_4_11_3-4
      *> rules: [2014-GR-12.4.4.11.3-4]
      *> accept: [2014]
      *> requires: [2014-A.3-34]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.11.3 GR4 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D341.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d34.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS B-K C-K
               ALTERNATE RECORD KEY IS B-ALT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  A-R PIC X(6).
       01  B-R.
           05 B-K PIC X(2).
           05 B-ALT PIC X(2).
           05 FILLER PIC X(2).
       01  C-R.
           05 FILLER PIC X(4).
           05 C-K PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "BByy22" TO A-R  WRITE A-R
           MOVE "AAzz11" TO A-R  WRITE A-R
           CLOSE F
           OPEN INPUT F
           READ F NEXT RECORD
           DISPLAY "P " A-R
           MOVE "BB" TO B-K
           MOVE "22" TO C-K
           READ F KEY IS PK INVALID KEY DISPLAY "NO" END-READ
           DISPLAY "K " A-R
           MOVE "zz" TO B-ALT
           READ F KEY IS B-ALT INVALID KEY DISPLAY "NO" END-READ
           DISPLAY "A " A-R
           CLOSE F
           STOP RUN.
