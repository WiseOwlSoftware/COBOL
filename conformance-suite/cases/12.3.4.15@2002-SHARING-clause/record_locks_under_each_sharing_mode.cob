      *>--- conformance-case
      *> id: record_locks_under_each_sharing_mode
      *> rules: [2002-GR-12.3.4.15.2-1, 2002-GR-9.1.14-2,
      *>    2002-GR-9.1.14-3, 2014-GR-12.4.4.14.2-1,
      *>    2014-GR-9.1.14-2, 2014-GR-9.1.14-3, GR-12.4.5.15.3-1,
      *>    GR-9.1.15-2, GR-9.1.15-3, 2002-GR-12.3.4.8.3-3,
      *>    2014-GR-12.4.4.8.3-3, GR-12.4.5.9.4-3]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.15.2 GR1: the clause "also specifies whether
      *> record locks have an effect". §2002:9.1.14: with READ ONLY
      *> and with ALL OTHER "Record locks are in effect".
      *> The lock mode is manual, so a READ WITH LOCK locks its
      *> record (§2002:12.3.4.8.3 GR5), which is then "not
      *> accessible to another file connector" but by IGNORING LOCK
      *> (§2002:9.1.15). A READ of it gets a status of the record
      *> operation conflict, 51 (§2002:9.1.12.7).
      *> RO reads the record with a lock, and AL, open for input
      *> beside it, gets 51, then the record with IGNORING LOCK.
      *> After RO is closed its lock is gone. Then AL and AM, both
      *> sharing with all other, do the same; AL is open I-O and AM
      *> input. AM's READ succeeds when AL is closed.
      *> The USE procedure ends with RESUME AT NEXT STATEMENT,
      *> whose transfer §2002:14.8.31.3 GR2 defines.
      *> With NO OTHER record locks are ignored, which no second
      *> connector can see, since none can be open; that form is in
      *> sharing_clause_sets_the_mode. Fails if a lock has no
      *> effect in one of the two modes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRLCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEED ASSIGN TO "SHRLCK.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT RO ASSIGN TO "SHRLCK.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS
               LOCK MODE IS MANUAL SHARING WITH READ ONLY.
           SELECT AL ASSIGN TO "SHRLCK.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS
               LOCK MODE IS MANUAL SHARING WITH ALL OTHER.
           SELECT AM ASSIGN TO "SHRLCK.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS
               LOCK MODE IS MANUAL SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD  SEED.
       01  SEED-REC PIC X(5).
       FD  RO.
       01  RO-REC PIC X(5).
       FD  AL.
       01  AL-REC PIC X(5).
       FD  AM.
       01  AM-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       LCK-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON AL AM.
       LCK-PARA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT SEED
           MOVE "FIRST" TO SEED-REC
           WRITE SEED-REC
           CLOSE SEED
           OPEN INPUT RO AL
           READ RO WITH LOCK
           DISPLAY "READ ONLY, LOCKED " FS
           READ AL
           DISPLAY "BESIDE IT " FS
           READ AL IGNORING LOCK
           DISPLAY "IGNORING THE LOCK " FS " " AL-REC
           CLOSE RO AL
           OPEN I-O AL
           OPEN INPUT AM
           READ AL WITH LOCK
           DISPLAY "ALL OTHER, LOCKED " FS
           READ AM
           DISPLAY "BESIDE IT " FS
           CLOSE AL
           READ AM
           DISPLAY "LOCK RELEASED " FS " " AM-REC
           CLOSE AM
           STOP RUN.
