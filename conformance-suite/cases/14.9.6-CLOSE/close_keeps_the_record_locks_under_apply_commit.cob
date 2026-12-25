      *>--- conformance-case
      *> id: close_keeps_the_record_locks_under_apply_commit
      *> rules: [GR-14.9.6.4-9]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-32, A.4.3, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.4 GR9: "Except when the file is specified in an
      *> APPLY COMMIT clause, the file lock and any record locks
      *> associated with the file connector referenced by file-name-1
      *> are released by the execution of the CLOSE statement." F is
      *> subject to APPLY COMMIT, so its READ locks record 1
      *> (§2023:9.1.16: "an implicit LOCK MODE IS AUTOMATIC WITH LOCK
      *> ON MULTIPLE RECORDS"). G is another file connector of the
      *> file: its READ has the status 51 while F is open and after the
      *> CLOSE of F; only the COMMIT releases the lock. Fails if CLOSE
      *> keeps the file lock and releases the record locks (00 in the
      *> second line).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16CKL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A16CKL.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KF
               SHARING WITH ALL OTHER.
           SELECT G ASSIGN TO "A16CKL.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KG
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS GS.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  G.
       01  G-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  KF PIC 9 VALUE 1.
       01  KG PIC 9 VALUE 1.
       01  GS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ONE1" TO F-REC
           WRITE F-REC
           CLOSE F
           COMMIT
           OPEN I-O F
           OPEN INPUT G
           READ F
           READ G
           DISPLAY "F OPEN " GS
           CLOSE F
           READ G
           DISPLAY "F CLOSED " GS
           COMMIT
           READ G
           DISPLAY "COMMITTED " GS " " G-REC
           CLOSE G
           STOP RUN.
