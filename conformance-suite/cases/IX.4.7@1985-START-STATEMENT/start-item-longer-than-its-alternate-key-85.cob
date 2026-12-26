      *>--- conformance-case
      *> id: start-item-longer-than-its-alternate-key-85
      *> rules: [1985-SR-IX.4.7.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: start-item-longer-than-its-alternate-key-85-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.7.3 SR4 b.: data-name-1 may be an alphanumeric
      *> item that begins at a record key and "whose length is not
      *> greater than the length of that record key". F-L begins at
      *> the alternate key F-A, which has 2 characters, and has 4.
      *> The prime key F-K has 6. In the control F-L has 2. Fails if
      *> the length is compared with that of the prime key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133STRF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M133STRF.DAT"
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
           05  F-L PIC X(4).
           05  FILLER PIC X(2).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "KEY001BBDATA" TO F-R.
           WRITE F-R INVALID KEY DISPLAY "WRITE INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE "KEY009BBDATA" TO F-R.
<<         START F KEY IS EQUAL TO F-L
               INVALID KEY DISPLAY "START INVALID".
           READ F NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY F-K " " F-A.
           CLOSE F.
           STOP RUN.
