      *>--- conformance-case
      *> id: 2002-GR-12_3_4_8_3-4
      *> rules: [2002-GR-12.3.4.8.3-4, 2014-GR-12.4.4.8.3-4,
      *>    2002-DOC-B.1-122]
      *> accept: [2002, 2014]
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> Each file has one record in a block: a record can be locked
      *> because it is in the block of a locked one (§2002:9.1.15, NOTE).
      *> §2002:12.3.4.8.3 GR4 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR4AUTO.
      *> §2002:12.3.4.8.3 GR4: under LOCK MODE IS AUTOMATIC "Records
      *> are locked when any READ statement is executed." F3 and F4 are
      *> two connectors to one physical file, both SHARING WITH ALL
      *> OTHER (so GR3's "otherwise" arm applies). F3's plain READ of
      *> record 1 locks it, so F4's READ of record 1 is refused with
      *> 51 (§2002:9.1.12 record operation conflict); F4's READ of
      *> record 2 succeeds. Control leg: F5/F6 under LOCK MODE IS
      *> MANUAL (GR5): the plain READ locks nothing, F6 reads it.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "GR4AUTO.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT F3 ASSIGN TO "GR4AUTO.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K3
               FILE STATUS IS ST3
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
           SELECT F4 ASSIGN TO "GR4AUTO.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K4
               FILE STATUS IS ST4
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
           SELECT F5 ASSIGN TO "GR4AUTO.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K5
               FILE STATUS IS ST5
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F6 ASSIGN TO "GR4AUTO.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K6
               FILE STATUS IS ST6
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD FS BLOCK CONTAINS 1 RECORDS.
       01 S-REC PIC X(4).
       FD F3 BLOCK CONTAINS 1 RECORDS.
       01 R3-REC PIC X(4).
       FD F4 BLOCK CONTAINS 1 RECORDS.
       01 R4-REC PIC X(4).
       FD F5 BLOCK CONTAINS 1 RECORDS.
       01 R5-REC PIC X(4).
       FD F6 BLOCK CONTAINS 1 RECORDS.
       01 R6-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 ST3 PIC XX.
       01 ST4 PIC XX.
       01 ST5 PIC XX.
       01 ST6 PIC XX.
       01 K3  PIC 9(4).
       01 K4  PIC 9(4).
       01 K5  PIC 9(4).
       01 K6  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FS.
           MOVE "R001" TO S-REC.
           WRITE S-REC.
           MOVE "R002" TO S-REC.
           WRITE S-REC.
           CLOSE FS.
           OPEN INPUT F3.
           OPEN INPUT F4.
           MOVE 1 TO K3.
           READ F3.
           DISPLAY "A3=" ST3 " " R3-REC.
           MOVE 1 TO K4.
           READ F4.
           DISPLAY "A4=" ST4.
           MOVE 2 TO K4.
           READ F4.
           DISPLAY "A4B=" ST4 " " R4-REC.
           CLOSE F3.
           CLOSE F4.
           OPEN INPUT F5.
           OPEN INPUT F6.
           MOVE 1 TO K5.
           READ F5.
           DISPLAY "M5=" ST5 " " R5-REC.
           MOVE 1 TO K6.
           READ F6.
           DISPLAY "M6=" ST6 " " R6-REC.
           CLOSE F5.
           CLOSE F6.
           STOP RUN.
