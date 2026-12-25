      *>--- conformance-case
      *> id: e85-idx-rewrite-creates-duplicate
      *> rules: [1985-GR-IX.1.3.4-L2.1, 1985-GR-IX.4.6.4-16]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.1.3.4 GRL2.1 b2, I-O status 02: "For a REWRITE or
      *> WRITE statement, the record just written created a duplicate
      *> key value for at least one alternate record key for which
      *> duplicates are allowed." The first REWRITE gives K2 the
      *> alternate key of K1: 02. The second gives K2 an alternate key
      *> no record has: 00. A compiler that reports only success gives
      *> 00 twice; one that refuses the duplicate gives 22.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "E85A03.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X-K
               ALTERNATE RECORD KEY IS X-A WITH DUPLICATES
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  X-R.
           05 X-K PIC X(2).
           05 X-A PIC X(2).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X.
           MOVE "K1A1" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K2A2" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W2 INVALID".
           CLOSE X.
           OPEN I-O X.
           MOVE "K2A1" TO X-R.
           REWRITE X-R INVALID KEY DISPLAY "RW1 INVALID".
           DISPLAY "DUPLICATE " ST.
           MOVE "K2A3" TO X-R.
           REWRITE X-R INVALID KEY DISPLAY "RW2 INVALID".
           DISPLAY "NO DUPLICATE " ST.
           CLOSE X.
           STOP RUN.
