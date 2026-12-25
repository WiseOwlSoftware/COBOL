      *>--- conformance-case
      *> id: pb6827_alternate_key_past_odo_record_minimum_written_at_x
      *> rules: [1985-SR-IX.2.5.3-5]
      *> accept: [85]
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
           STOP RUN.
