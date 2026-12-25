      *>--- conformance-case
      *> id: record_key_source_same_description_as_created
      *> rules: [GR-12.4.5.12.4-3, 2002-GR-12.3.4.12.3-3,
      *>    2014-GR-12.4.4.11.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.11.3 GR3: "The data description of data-name-1 or
      *> data-name-2 as well as their relative location within a record
      *> shall be the same as that used when the file was created."
      *> Here the key is made of two items named by data-name-2 in the
      *> SOURCE phrase, the later of the record first. The second file
      *> connector gives other names to the key and to its items, with
      *> the same descriptions, places and order. The rule is met, so
      *> the OPEN succeeds and each key finds its record. Two of the
      *> records differ in one item of the key, two in the other.
      *> Fails if the names of the items are taken for the description
      *> of the key, or if the key is recorded without one of its
      *> items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420RKS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MADE ASSIGN TO "m420rks.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS M-KEY SOURCE IS M-LAST M-FIRST
               FILE STATUS IS ST.
           SELECT AGAIN ASSIGN TO "m420rks.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS G-KEY SOURCE IS G-TWO G-ONE
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  MADE.
       01  M-REC.
           05  M-FIRST PIC X(2).
           05  M-MID   PIC X(3).
           05  M-LAST  PIC X(2).
           05  M-DATA  PIC X(4).
       FD  AGAIN.
       01  G-REC.
           05  G-ONE   PIC X(2).
           05  G-GAP   PIC X(3).
           05  G-TWO   PIC X(2).
           05  G-REST  PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT MADE.
           MOVE "AAxxx11FRST" TO M-REC.
           WRITE M-REC INVALID KEY DISPLAY "INVALID 1".
           MOVE "BBxxx11SCND" TO M-REC.
           WRITE M-REC INVALID KEY DISPLAY "INVALID 2".
           MOVE "AAxxx22THRD" TO M-REC.
           WRITE M-REC INVALID KEY DISPLAY "INVALID 3".
           CLOSE MADE.
           OPEN INPUT AGAIN.
           DISPLAY "OPEN " ST.
           MOVE "BB" TO G-ONE.
           MOVE "11" TO G-TWO.
           READ AGAIN INVALID KEY DISPLAY "NOT FOUND".
           DISPLAY "BB 11 " ST " " G-REST.
           MOVE "AA" TO G-ONE.
           MOVE "22" TO G-TWO.
           READ AGAIN INVALID KEY DISPLAY "NOT FOUND".
           DISPLAY "AA 22 " ST " " G-REST.
           MOVE "AA" TO G-ONE.
           MOVE "11" TO G-TWO.
           READ AGAIN INVALID KEY DISPLAY "NOT FOUND".
           DISPLAY "AA 11 " ST " " G-REST.
           CLOSE AGAIN.
           STOP RUN.
