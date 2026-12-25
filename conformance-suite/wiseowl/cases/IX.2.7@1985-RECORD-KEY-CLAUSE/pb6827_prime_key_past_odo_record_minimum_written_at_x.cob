      *>--- conformance-case
      *> id: pb6827_prime_key_past_odo_record_minimum_written_at_x
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE. The key lies in storage of the table elements above
      *> N, whose content is undefined (§1985:VI.5.8.4 GR2b), and the text
      *> does not say that a record of 12 characters carries them. WiseOwl
      *> sends such a record no shorter than the minimum record size, with
      *> the content of the record area (docs/conformance/3/
      *> D-85-FORMAT3-KEY-MINIMUM.md), so a key that its rule admits is
      *> always in the record.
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
           STOP RUN.
