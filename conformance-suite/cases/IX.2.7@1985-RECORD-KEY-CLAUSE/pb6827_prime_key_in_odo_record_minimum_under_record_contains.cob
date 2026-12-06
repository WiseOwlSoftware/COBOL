      *>--- conformance-case
      *> id: pb6827_prime_key_in_odo_record_minimum_under_record_contains
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6827. RECORD CONTAINS 57 TO 60 over R1 (X(5), N, a table
      *> OCCURS 1 TO 10 DEPENDING ON N). §1985:VII.3.8.4 GR15 (cite.py OK)
      *> sizes R1 at 57 with the table at its maximum, but §1985:VII.3.8.4
      *> GR14 (cite.py OK) says "the size of each data record is completely
      *> defined in the record description entry", and §1985:II.2.1.4.2
      *> (cite.py OK) lets the DEPENDING phrase of an OCCURS clause affect the
      *> length of a record, so R1 is written at 12 characters when N is 1:
      *> the minimum record size specified for the file (§1985:IX.2.7.3 SR4) is 12.
      *> FK at positions 1 to 5 of both records lies within them, so R1
      *> written at its 12 characters holds its key: two different keys are two
      *> records, and a READ by either finds its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6827KW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB6827KW.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 57 TO 60 CHARACTERS.
       01  R1.
           05  FK PIC X(5).
           05  N PIC 99.
           05  T PIC X(5) OCCURS 1 TO 10 DEPENDING ON N.
       01  R2.
           05  FILLER PIC X(5).
           05  FILLER PIC X(55).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "AAAAA" TO FK.
           MOVE 1 TO N.
           MOVE "XXXXX" TO T (1).
           WRITE R1 INVALID KEY DISPLAY "WRITE 1 FAILED".
           MOVE "BBBBB" TO FK.
           MOVE "YYYYY" TO T (1).
           WRITE R1 INVALID KEY DISPLAY "WRITE 2 FAILED".
           CLOSE F.
           OPEN INPUT F.
           MOVE "AAAAA" TO FK.
           READ F INVALID KEY DISPLAY "READ AAAAA FAILED".
           DISPLAY "A " FK " " T (1).
           MOVE "BBBBB" TO FK.
           READ F INVALID KEY DISPLAY "READ BBBBB FAILED".
           DISPLAY "B " FK " " T (1).
           CLOSE F.
           STOP RUN.
