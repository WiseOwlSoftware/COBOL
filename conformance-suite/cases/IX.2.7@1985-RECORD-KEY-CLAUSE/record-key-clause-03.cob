      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6682_prime_key_within_record_contains_minimum
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB6682, the accepted side of pb6682_prime_key_past_record_contains_minimum.
      *> §1985:IX.2.7.3 SR4 (cite.py OK) measures the prime record key against the minimum
      *> record size specified for the file, and §1985:VII.3.8.4 GR14 (cite.py OK) makes that
      *> integer-4 of RECORD CONTAINS integer-4 TO integer-5: here 6. The key KK at positions
      *> 3 to 4 is within it, so a record of 6 characters (R1 with N = 1, written at its own
      *> size, DOC-A.1-148) and one of 14 (N = 9) each hold their key, and a READ by either key
      *> finds its record. Written KE with N = 1 and LF with N = 9, read back by key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6682KW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS KK.
       DATA DIVISION.
       FILE SECTION.
       FD  IX RECORD CONTAINS 6 TO 14 CHARACTERS.
       01  R1.
           05  A  PIC XX.
           05  KK PIC XX.
           05  N  PIC 9.
           05  T  PIC X OCCURS 1 TO 9 TIMES DEPENDING ON N.
       WORKING-STORAGE SECTION.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX.
           MOVE "AB" TO A.
           MOVE "KE" TO KK.
           MOVE 1 TO N.
           MOVE "X" TO T (1).
           WRITE R1 INVALID KEY DISPLAY "WRITE 1 FAILED".
           MOVE "CD" TO A.
           MOVE "LF" TO KK.
           MOVE 9 TO N.
           MOVE "Y" TO T (1).
           MOVE "Z" TO T (9).
           WRITE R1 INVALID KEY DISPLAY "WRITE 2 FAILED".
           CLOSE IX.
           OPEN INPUT IX.
           MOVE "KE" TO KK.
           READ IX INVALID KEY DISPLAY "READ KE FAILED".
           MOVE N TO N-E
           DISPLAY "KE " A " " KK " " N-E " " T (1).
           MOVE "LF" TO KK.
           READ IX INVALID KEY DISPLAY "READ LF FAILED".
           MOVE N TO N-E
           DISPLAY "LF " A " " KK " " N-E " " T (1) T (9).
           CLOSE IX.
           EXIT PROGRAM.
       END PROGRAM PB6682KW.
      *>--- test
      *> id: pb6770_prime_key_at_smallest_record_under_record_contains
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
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
           EXIT PROGRAM.
       END PROGRAM PB6770KW.
      *>--- test
      *> id: pb6770_prime_key_past_smallest_record_under_record_contains
      *> rules: [1985-SR-IX.2.7.3-4]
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
      *>--- test
      *> id: pb6827_prime_key_in_odo_record_minimum_under_record_contains
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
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
           EXIT PROGRAM.
       END PROGRAM PB6827KW.
      *>--- test
      *> id: pb6827_prime_key_past_odo_record_minimum_written_at_x
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB6827. RECORD CONTAINS 57 TO 60 over R1 (X(5), N, a table
      *> OCCURS 1 TO 10 DEPENDING ON N) and R2 (60, the prime key FK at
      *> positions 20 to 24). §1985:VII.3.8.4 GR15 sizes R1 at 57 (its table
      *> at its maximum, kb/Work PB5731), so the minimum record size of
      *> §1985:IX.2.7.3 SR4 is 57 and FK is legal. R1 at N = 1 has 12
      *> characters, yet §1985:IX.4.9.4 GR11 keys the record by "the contents
      *> of the record keys", which GR13 has the program set before the WRITE:
      *> the WRITE sends R1 no shorter than 57, the record area's content past
      *> its 12 characters (FK among it), so every WRITE is keyed by the FK
      *> the program set. All cite.py --check OK.
      *> DERIVATION: KEY01 and KEY02 are distinct prime keys, both 00 (GR12);
      *> a third WRITE of KEY01 is the invalid key condition, 22
      *> (§1985:IX.1.3.4, the INVALID KEY phrase runs after the status is set,
      *> §1985:IX.1.3.5). READ KEY02 finds BBBBB  1 YYYYY. A REWRITE of it
      *> at N = 1 (FK still KEY02) is 00; a REWRITE and a READ of the absent
      *> KEY09 are 23. READ KEY01 and KEY02 give their own records.
      *> Fails if: W2 answers 22 or a READ answers 23 for KEY01 or KEY02 (the
      *> record keyed by spaces), or the program is refused with COBOL0863.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6827PK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB6827PK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 57 TO 60 CHARACTERS.
       01  R1.
           05  XX PIC X(5).
           05  N PIC 99.
           05  T PIC X(5) OCCURS 1 TO 10 DEPENDING ON N.
       01  R2.
           05  FILLER PIC X(19).
           05  FK PIC X(5).
           05  FILLER PIC X(36).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE SPACES TO R2.
           MOVE "KEY01" TO FK.
           MOVE "AAAAA" TO XX.
           MOVE 1 TO N.
           MOVE "XXXXX" TO T (1).
           WRITE R1 INVALID KEY DISPLAY "W1 INVALID".
           DISPLAY "W1 " FS.
           MOVE SPACES TO R2.
           MOVE "KEY02" TO FK.
           MOVE "BBBBB" TO XX.
           MOVE 1 TO N.
           MOVE "YYYYY" TO T (1).
           WRITE R1 INVALID KEY DISPLAY "W2 INVALID".
           DISPLAY "W2 " FS.
           MOVE SPACES TO R2.
           MOVE "KEY01" TO FK.
           MOVE "CCCCC" TO XX.
           MOVE 1 TO N.
           MOVE "ZZZZZ" TO T (1).
           WRITE R1 INVALID KEY DISPLAY "W3 INVALID " FS.
           CLOSE F.
           OPEN I-O F.
           MOVE "KEY02" TO FK.
           READ F INVALID KEY DISPLAY "R1 INVALID".
           MOVE N TO N-E
           DISPLAY "R1 " FS " " XX " " N-E " " T (1) " " FK.
           MOVE "DDDDD" TO XX.
           MOVE 1 TO N.
           REWRITE R1 INVALID KEY DISPLAY "RW1 INVALID".
           DISPLAY "RW1 " FS.
           MOVE "KEY09" TO FK.
           REWRITE R1 INVALID KEY DISPLAY "RW2 INVALID " FS.
           MOVE "KEY09" TO FK.
           READ F INVALID KEY DISPLAY "R2 INVALID " FS.
           MOVE "KEY01" TO FK.
           READ F INVALID KEY DISPLAY "R3 INVALID".
           DISPLAY "R3 " FS " " XX " " T (1) " " FK.
           MOVE "KEY02" TO FK.
           READ F INVALID KEY DISPLAY "R4 INVALID".
           DISPLAY "R4 " FS " " XX " " T (1) " " FK.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM PB6827PK.
