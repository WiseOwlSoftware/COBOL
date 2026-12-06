      *>--- conformance-case
      *> id: pb6827_prime_key_in_odo_record_minimum_under_record_contains
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6827. RECORD CONTAINS 57 TO 60 over R1 (X(5), N, a table
      *> OCCURS 1 TO 10 DEPENDING ON N). §1985:VII.3.8.4 GR15 (cite.py OK)
      *> sizes R1 at 57 with the table at its maximum (kb/Work PB5731), so the
      *> minimum record size of §1985:IX.2.7.3 SR4 is 57. FK at positions 1
      *> to 5 lies within every record, also within R1 at N = 1: two
      *> different keys are two records, and a READ by either finds its own.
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
