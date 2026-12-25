      *>--- conformance-case
      *> id: commit_without_a_clause_keeps_record_locks
      *> rules: [GR-14.9.7.4-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-32, A.4.3, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.7.4 GR1: "If this statement is executed when there
      *> is no active APPLY COMMIT clause, then it has the same effect
      *> as a CONTINUE statement with no additional phrases." No unit
      *> of the run unit has the clause. F and G are two file
      *> connectors of one physical file, and F holds the lock of
      *> record 1, so the READ of G gives 51 (§2023:9.1.13.8). It gives
      *> 51 after the COMMIT too, and 00 only when F is closed. Fails
      *> if COMMIT releases the record locks of all open files.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMNOCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "comnocl.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KF
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "comnocl.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KG
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       FD G.
       01 G-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 KF PIC 9 VALUE 1.
       01 KG PIC 9 VALUE 1.
       01 FS PIC XX.
       01 GS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE F-REC FROM "ONE1"
           CLOSE F
           OPEN I-O F
           OPEN INPUT G
           READ F WITH LOCK
           DISPLAY "F " FS
           READ G
           DISPLAY "BEFORE " GS
           MOVE "XX" TO GS
           COMMIT
           READ G
           DISPLAY "AFTER " GS
           CLOSE F
           READ G
           DISPLAY "CLOSED " GS " " G-REC
           CLOSE G
           STOP RUN.
