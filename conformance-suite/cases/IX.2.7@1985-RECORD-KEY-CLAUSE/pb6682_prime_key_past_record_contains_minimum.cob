      *>--- conformance-case
      *> id: pb6682_prime_key_past_record_contains_minimum
      *> rules: [1985-SR-IX.2.7.3-4]
      *> source-format: fixed
      *>---
      *> kb/Work PB6682. §1985:IX.2.7.3 SR4 (cite.py OK): "If the indexed file
      *> contains variable length records, the prime record key must be
      *> contained within the first x character positions of the record,
      *> where x equals the minimum record size specified for the file."
      *> §1985:VII.3.8.4 GR14 (cite.py OK): for format 3 "integer-4 and
      *> integer-5 refer to the minimum number of characters in the smallest
      *> size data record and the maximum number of characters in the
      *> largest size data record", so x is integer-4 = 6 and the key K2 at
      *> positions 7 to 10 of R2 is past it: a WRITE of R1 with N = 1 is 6
      *> characters, holds no K2 and would be lost to a READ by its key.
      *> Refused with COBOL0863 at every edition (the 2023 arm, 12.4.5.12.3
      *> SR4, reads the same integer).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6682KP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K2.
       DATA DIVISION.
       FILE SECTION.
       FD  IX RECORD CONTAINS 6 TO 14 CHARACTERS.
       01  R1.
           05  K1 PIC X(4).
           05  N  PIC 9.
           05  T  PIC X OCCURS 1 TO 9 TIMES DEPENDING ON N.
       01  R2.
           05  FILLER PIC XX.
           05  K3 PIC X(4).
           05  K2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX.
           CLOSE IX.
           STOP RUN.
