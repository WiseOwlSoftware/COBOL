      *>--- conformance-case
      *> id: pb6770_prime_key_past_smallest_record_under_record_contains
      *> rules: [1985-SR-IX.2.7.3-4]
      *> source-format: fixed
      *>---
      *> kb/Work PB6770. §1985:IX.2.7.3 SR4 (cite.py OK): "where x equals
      *> the minimum record size specified for the file". §1985:VII.3.8.4
      *> GR14 (cite.py OK): "the size of each data record is completely
      *> defined in the record description entry", and no 1985 rule refuses
      *> a WRITE shorter than integer-4, so R1 is written at its own 10
      *> characters: the minimum specified for the file is the smaller of
      *> integer-4 (30) and the smallest record described (10), 10. FK at
      *> positions 21 to 25 of R2 is past it (two different R1 records
      *> would carry no key, the second a duplicate of the first). Refused
      *> with COBOL0863 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6770PK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB6770PK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 30 TO 50 CHARACTERS.
       01  R1 PIC X(10).
       01  R2.
           05  FILLER PIC X(20).
           05  FK PIC X(5).
           05  FT PIC X(25).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           STOP RUN.
