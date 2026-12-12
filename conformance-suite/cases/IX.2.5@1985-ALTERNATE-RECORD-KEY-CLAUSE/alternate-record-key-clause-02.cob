      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-IX_2_5_3-4
      *> rules: [1985-SR-IX.2.5.3-4]
      *> portable: unverified
      *>---
      *> §1985:IX.2.5.3 SR4 (THE ALTERNATE RECORD KEY CLAUSE). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL0863 there; a compiler that
      *> accepts it fails. Placed from written and run by the triage of
      *> the drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO DISK1
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               ALTERNATE RECORD KEY IS ALT-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  REC-KEY PIC X(5).
           05  ALT-KEY REDEFINES REC-KEY PIC X(3).
           05  REC-DATA PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb6770_alternate_key_past_smallest_record_under_record_contains
      *> rules: [1985-SR-IX.2.5.3-5]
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
      *>--- test
      *> id: pb6827_alternate_key_past_odo_record_minimum_written_at_x
      *> rules: [1985-SR-IX.2.5.3-5]
      *> accept: [85]
      *>---
      *> kb/Work PB6827. RECORD CONTAINS 57 TO 60 over R1 (FK, N, a table
      *> OCCURS 1 TO 10 DEPENDING ON N) and R2 (the alternate keys AK, WITH
      *> DUPLICATES, at 20 to 24 and AU at 25 to 29). §1985:VII.3.8.4 GR15
      *> sizes R1 at 57 (kb/Work PB5731), so the minimum record size of
      *> §1985:IX.2.5.3 SR5 is 57 and both keys are legal. Every WRITE is at
      *> N = 1 (12 characters); §1985:IX.4.9.4 GR11 keys the record by "the
      *> contents of the record keys", so the WRITE sends it no shorter than
      *> 57 and the record carries the AK and AU the program set. No INVALID
      *> KEY phrase: the USE AFTER STANDARD EXCEPTION procedure runs
      *> (§1985:IX.1.3.5). All cite.py --check OK.
      *> DERIVATION: W1 00. W2 repeats AK ALT01 (duplicates allowed): 02
      *> (§1985:IX.1.3.4). W3 repeats AU UNI01 (no DUPLICATES): 22 through the
      *> USE procedure, nothing written (GR16). READ KEY IS AK ALT01 finds
      *> AAAAA, released first (GR16), with BBBBB next under ALT01: 02. READ
      *> NEXT gives BBBBB, no further ALT01: 00. READ KEY IS AU UNI02 finds
      *> BBBBB: 00. READ KEY IS AU UNI09: 23 through the USE procedure.
      *> Fails if: a READ by AK or AU answers 23 for a key that was written
      *> (the record keyed by spaces), or the program is refused with COBOL0863.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6827AK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB6827AK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK
               ALTERNATE RECORD KEY IS AK WITH DUPLICATES
               ALTERNATE RECORD KEY IS AU
               FILE STATUS IS FS.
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
           05  AU PIC X(5).
           05  FILLER PIC X(31).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       ERR-PARA.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE SPACES TO R2.
           MOVE "AAAAA" TO FK.
           MOVE 1 TO N.
           MOVE "XXXXX" TO T (1).
           MOVE "ALT01" TO AK.
           MOVE "UNI01" TO AU.
           WRITE R1.
           DISPLAY "W1 " FS.
           MOVE SPACES TO R2.
           MOVE "BBBBB" TO FK.
           MOVE 1 TO N.
           MOVE "YYYYY" TO T (1).
           MOVE "ALT01" TO AK.
           MOVE "UNI02" TO AU.
           WRITE R1.
           DISPLAY "W2 " FS.
           MOVE SPACES TO R2.
           MOVE "CCCCC" TO FK.
           MOVE 1 TO N.
           MOVE "ZZZZZ" TO T (1).
           MOVE "ALT02" TO AK.
           MOVE "UNI01" TO AU.
           WRITE R1.
           DISPLAY "W3 " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE "ALT01" TO AK.
           READ F KEY IS AK.
           DISPLAY "R1 " FS " " FK " " T (1) " " AK " " AU.
           READ F NEXT RECORD.
           DISPLAY "R2 " FS " " FK " " T (1) " " AK " " AU.
           MOVE "UNI02" TO AU.
           READ F KEY IS AU.
           DISPLAY "R3 " FS " " FK " " AK " " AU.
           MOVE "UNI09" TO AU.
           READ F KEY IS AU.
           DISPLAY "R4 " FS.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM PB6827AK.
