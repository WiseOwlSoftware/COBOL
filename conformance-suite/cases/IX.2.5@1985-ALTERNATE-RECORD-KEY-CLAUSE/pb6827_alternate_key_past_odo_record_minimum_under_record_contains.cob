      *>--- conformance-case
      *> id: pb6827_alternate_key_past_odo_record_minimum_under_record_contains
      *> rules: [1985-SR-IX.2.5.3-5]
      *> source-format: fixed
      *>---
      *> kb/Work PB6827. RECORD CONTAINS 57 TO 60 over R1 (X(5), N, a table
      *> OCCURS 1 TO 10 DEPENDING ON N). §1985:VII.3.8.4 GR15 (cite.py OK)
      *> sizes R1 at 57 with the table at its maximum, but §1985:VII.3.8.4
      *> GR14 (cite.py OK) says "the size of each data record is completely
      *> defined in the record description entry", and §1985:II.2.1.4.2
      *> (cite.py OK) lets the DEPENDING phrase of an OCCURS clause affect the
      *> length of a record, so R1 is written at 12 characters when N is 1:
      *> the minimum record size specified for the file (§1985:IX.2.5.3 SR5) is 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6827AK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB6827AK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK
               ALTERNATE RECORD KEY IS AK WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 57 TO 60 CHARACTERS.
       01  R1.
           05  FK PIC X(5).
           05  N PIC 99.
           05  T PIC X(5) OCCURS 1 TO 10 DEPENDING ON N.
       01  R2.
           05  FILLER PIC X(19).
           05  AK PIC X(5).
           05  FILLER PIC X(36).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           STOP RUN.
