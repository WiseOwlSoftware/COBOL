      *>--- conformance-case
      *> id: start-item-longer-than-its-alternate-key-85-control
      *> rules: [1985-SR-IX.4.7.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of start-item-longer-than-its-alternate-key-85:
      *> the item F-L is as long as the alternate key it begins at.
      *> The START finds the one record, whose alternate key is BB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133STRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M133STRC.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               ALTERNATE RECORD KEY IS F-A.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R.
           05  F-K PIC X(6).
           05  F-A PIC X(2).
           05  F-D PIC X(4).
       01  F-R2.
           05  FILLER PIC X(6).
           05  F-L PIC X(2).
           05  FILLER PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "KEY001BBDATA" TO F-R.
           WRITE F-R INVALID KEY DISPLAY "WRITE INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE "KEY009BBDATA" TO F-R.
           START F KEY IS EQUAL TO F-L
               INVALID KEY DISPLAY "START INVALID".
           READ F NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY F-K " " F-A.
           CLOSE F.
           STOP RUN.
