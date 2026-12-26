      *>--- conformance-case
      *> id: lock_mode_omitted_write_and_rewrite_with_lock
      *> rules: [GR-12.4.5.9.4-1, 2002-GR-12.3.4.8.3-1,
      *>    2014-GR-12.4.4.8.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.9.4 GR1 (§2014:12.4.4.8.3 GR1, §2002:12.3.4.8.3
      *> GR1): the LOCK MODE clause is omitted. a) With a SHARING
      *> clause "no record locks are set by the execution of I-O
      *> statements through the associated file connector". b) 1.
      *> Without it, and with a SHARING phrase of the OPEN statement,
      *> none is set "for that opening of the associated file
      *> connector".
      *> FA has the SHARING clause, FB gets the READ ONLY mode from the
      *> OPEN statement. Each is open I-O, rewrites record 1 and writes
      *> a new record, both WITH LOCK. FE is open INPUT at the same
      *> time, SHARING WITH ALL OTHER, which Table 19 of the OPEN
      *> statement allows, and has LOCK MODE MANUAL, so a record that
      *> another file connector has locked gives it the I-O status 51.
      *> FE reads both records with status 00.
      *> Each file has one record in a block, so a lock is a lock of
      *> that record.
      *> Fails if a WRITE or REWRITE statement WITH LOCK locks its
      *> record though the LOCK MODE clause is omitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7B3LCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "p7b3lck.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT FA ASSIGN TO "p7b3lck.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KA
               FILE STATUS IS STA
               SHARING WITH READ ONLY.
           SELECT FB ASSIGN TO "p7b3lck.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KB
               FILE STATUS IS STB.
           SELECT FE ASSIGN TO "p7b3lck.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KE
               FILE STATUS IS STE
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD FS BLOCK CONTAINS 1 RECORDS.
       01 S-REC PIC X(4).
       FD FA BLOCK CONTAINS 1 RECORDS.
       01 A-REC PIC X(4).
       FD FB BLOCK CONTAINS 1 RECORDS.
       01 B-REC PIC X(4).
       FD FE BLOCK CONTAINS 1 RECORDS.
       01 E-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 STA PIC XX.
       01 STB PIC XX.
       01 STE PIC XX.
       01 KA  PIC 9(4).
       01 KB  PIC 9(4).
       01 KE  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FS
           MOVE "R001" TO S-REC
           WRITE S-REC
           CLOSE FS
           OPEN I-O FA
           OPEN INPUT FE
           MOVE 1 TO KA
           MOVE "A001" TO A-REC
           REWRITE A-REC WITH LOCK
           DISPLAY "CLAUSE REWRITE " STA
           MOVE 1 TO KE
           READ FE
           DISPLAY "CLAUSE READ 1  " STE " " E-REC
           MOVE 2 TO KA
           MOVE "A002" TO A-REC
           WRITE A-REC WITH LOCK
           DISPLAY "CLAUSE WRITE   " STA
           MOVE 2 TO KE
           READ FE
           DISPLAY "CLAUSE READ 2  " STE " " E-REC
           CLOSE FA
           CLOSE FE
           OPEN I-O SHARING WITH READ ONLY FB
           OPEN INPUT FE
           MOVE 1 TO KB
           MOVE "B001" TO B-REC
           REWRITE B-REC WITH LOCK
           DISPLAY "PHRASE REWRITE " STB
           MOVE 1 TO KE
           READ FE
           DISPLAY "PHRASE READ 1  " STE " " E-REC
           MOVE 3 TO KB
           MOVE "B003" TO B-REC
           WRITE B-REC WITH LOCK
           DISPLAY "PHRASE WRITE   " STB
           MOVE 3 TO KE
           READ FE
           DISPLAY "PHRASE READ 3  " STE " " E-REC
           CLOSE FB
           CLOSE FE
           STOP RUN.
