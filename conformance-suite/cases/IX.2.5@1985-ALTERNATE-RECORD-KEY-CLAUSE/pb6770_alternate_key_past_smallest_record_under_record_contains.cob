      *>--- conformance-case
      *> id: pb6770_alternate_key_past_smallest_record_under_record_contains
      *> rules: [1985-SR-IX.2.5.3-5]
      *> source-format: fixed
      *>---
      *> kb/Work PB6770. §1985:IX.2.5.3 SR5 (cite.py OK): "each alternate
      *> record key must be contained within the first x character
      *> positions of the record, where x equals the minimum record size
      *> specified for the file." §1985:VII.3.8.4 GR14 (cite.py OK) names
      *> integer-4 the minimum number of characters in the smallest size
      *> data record, and goes on: "the size of each data record is
      *> completely defined in the record description entry". No 1985 rule
      *> refuses a WRITE shorter than integer-4, so R1 is written at its own
      *> 10 characters and the minimum specified for the file is the smaller
      *> of integer-4 (30) and the smallest record described (10): 10. FA at
      *> positions 21 to 25 of R2 is past it, and a READ by FA could never
      *> find R1. Refused with COBOL0863 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6770AK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB6770AK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FH
               ALTERNATE RECORD KEY IS FA WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 30 TO 50 CHARACTERS.
       01  R1.
           05  R1H PIC X(5).
           05  R1T PIC X(5).
       01  R2.
           05  FH PIC X(5).
           05  FILLER PIC X(15).
           05  FA PIC X(5).
           05  FT PIC X(25).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           STOP RUN.
