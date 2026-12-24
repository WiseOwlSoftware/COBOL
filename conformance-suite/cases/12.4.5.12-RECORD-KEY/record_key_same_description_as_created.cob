      *>--- conformance-case
      *> id: record_key_same_description_as_created
      *> rules: [GR-12.4.5.12.4-3, 2002-GR-12.3.4.12.3-3,
      *>    2014-GR-12.4.4.11.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.11.3 GR3: "The data description of data-name-1 or
      *> data-name-2 as well as their relative location within a record
      *> shall be the same as that used when the file was created."
      *> A second file connector describes the file the first one
      *> created: its key has another name, the same description and
      *> the same place in the record, and the rest of the record is
      *> divided another way. The rule is met, so its OPEN succeeds and
      *> its key finds the records. What an OPEN does with a key
      *> described another way is not asked: the implementor chooses
      *> which attributes it validates (§2014:14.9.26.3 GR8).
      *> Fails if the names, or the items beside the key, are taken for
      *> its description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKSAME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MADE ASSIGN TO "rksame.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS M-KEY
               FILE STATUS IS ST.
           SELECT AGAIN ASSIGN TO "rksame.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS G-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  MADE.
       01  M-REC.
           05  M-HEAD  PIC X(2).
           05  M-KEY   PIC X(4).
           05  M-DATA  PIC X(6).
       FD  AGAIN.
       01  G-REC.
           05  G-ONE   PIC X.
           05  G-TWO   PIC X.
           05  G-KEY   PIC X(4).
           05  G-LEFT  PIC X(3).
           05  G-RIGHT PIC X(3).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT MADE.
           MOVE "XYK001ABCDEF" TO M-REC.
           WRITE M-REC INVALID KEY DISPLAY "INVALID 1".
           MOVE "ZWK002GHIJKL" TO M-REC.
           WRITE M-REC INVALID KEY DISPLAY "INVALID 2".
           CLOSE MADE.
           OPEN INPUT AGAIN.
           DISPLAY "OPEN " ST.
           MOVE "K002" TO G-KEY.
           READ AGAIN INVALID KEY DISPLAY "NOT FOUND".
           DISPLAY "K002 " ST " " G-ONE G-TWO " " G-LEFT " " G-RIGHT.
           MOVE "K001" TO G-KEY.
           READ AGAIN INVALID KEY DISPLAY "NOT FOUND".
           DISPLAY "K001 " ST " " G-ONE G-TWO " " G-LEFT " " G-RIGHT.
           CLOSE AGAIN.
           STOP RUN.
