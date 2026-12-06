      *>--- conformance-case
      *> id: pb6770_prime_key_at_smallest_record_under_record_contains
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6770, the accepted side of
      *> pb6770_prime_key_past_smallest_record_under_record_contains.
      *> §1985:IX.2.7.3 SR4 (cite.py OK) measures the prime record key
      *> against the minimum record size specified for the file, and under
      *> §1985:VII.3.8.4 GR14 (cite.py OK) "the size of each data record is
      *> completely defined in the record description entry": the smaller of
      *> integer-4 (30) and the smallest record described (R1, 10), 10. FK at
      *> positions 6 to 10 ends exactly at it, so R1 written at its own 10
      *> characters and R2 at its 50 each hold their key, and a READ by
      *> either key finds its record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6770KW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB6770KW.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 30 TO 50 CHARACTERS.
       01  R1.
           05  R1A PIC X(5).
           05  R1K PIC X(5).
       01  R2.
           05  FILLER PIC X(5).
           05  FK PIC X(5).
           05  FT PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "SHORT" TO R1A.
           MOVE "KEY01" TO R1K.
           WRITE R1 INVALID KEY DISPLAY "WRITE 1 FAILED".
           MOVE ALL "Z" TO R2.
           MOVE "KEY02" TO FK.
           WRITE R2 INVALID KEY DISPLAY "WRITE 2 FAILED".
           CLOSE F.
           OPEN INPUT F.
           MOVE "KEY01" TO FK.
           READ F INVALID KEY DISPLAY "READ KEY01 FAILED".
           DISPLAY "KEY01 " R1.
           MOVE "KEY02" TO FK.
           READ F INVALID KEY DISPLAY "READ KEY02 FAILED".
           DISPLAY "KEY02 " R1.
           CLOSE F.
           STOP RUN.
