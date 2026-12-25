      *>--- conformance-case
      *> id: pb6682_prime_key_past_record_contains_minimum-control
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb6682_prime_key_past_record_contains_minimum.
      *> §1985:IX.2.7.3 SR4: "If the indexed file contains variable
      *> length records, the prime record key must be contained within
      *> the first x character positions of the record, where x equals
      *> the minimum record size specified for the file."
      *> §1985:VII.3.8.4 GR14: for format 3 "integer-4 and integer-5
      *> refer to the minimum number of characters in the smallest
      *> size data record and the maximum number of characters in the
      *> largest size data record", so x is integer-4 = 6.
      *> The key K3 is at positions 3 to 6 of R2, the last of them the
      *> sixth character position of the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6682KC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K3.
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
           DISPLAY "OPENED".
           STOP RUN.
