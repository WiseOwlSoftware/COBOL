      *>--- conformance-case
      *> id: strong02_merge_ends_after_a_failed_write_without_use
      *> rules: [2002-GR-14.8.23.3-12, 2014-GR-14.9.23.3-12,
      *>    GR-14.9.24.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.3 GR12 b) (§2014:14.9.23.3 GR12, §2023:14.9.24.4
      *> GR12): "If an exception condition exists as a result of this
      *> implicit WRITE statement and there is an applicable USE
      *> procedure that completes normally, the MERGE continues
      *> execution, otherwise the MERGE statement is terminated."
      *> FG is an indexed file, and two of the merged records have the
      *> key 1. The one of F1 is returned first; the one of F2 cannot be
      *> written (an invalid key condition, I-O status 21 or 22, which
      *> is not fatal). There is no USE procedure, so the MERGE ends
      *> there and the record with the key 3 is not written. CANCEL
      *> closes FG if the MERGE left it open, and the main program reads
      *> the file through a file description of its own.
      *> Fails if the MERGE goes on: 3TRE is displayed.
       PROGRAM-ID. S02MNUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "s02mnug.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS FR-K.
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 FR-R.
          02 FR-K PIC X.
          02 FILLER PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S02MNUS"
           CANCEL "S02MNUS"
           OPEN INPUT FR
           READ FR
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY FR-R
           END-READ
           READ FR
               AT END DISPLAY "END"
               NOT AT END DISPLAY FR-R
           END-READ
           CLOSE FR
           STOP RUN.
       END PROGRAM S02MNUM.
       PROGRAM-ID. S02MNUS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s02mnu1.dat".
           SELECT F2 ASSIGN TO "s02mnu2.dat".
           SELECT FG ASSIGN TO "s02mnug.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS FG-K FILE STATUS IS SG.
           SELECT FS ASSIGN TO "s02mnus.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD FG.
       01 FG-R.
          02 FG-K PIC X.
          02 FILLER PIC X(3).
       SD FS.
       01 FS-R.
          02 FS-K PIC 9.
          02 FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01 SG PIC XX.
       PROCEDURE DIVISION.
       SUB-P.
           OPEN OUTPUT F1 F2
           MOVE "1ONE" TO F1-R
           WRITE F1-R
           MOVE "3TRE" TO F1-R
           WRITE F1-R
           MOVE "1TWO" TO F2-R
           WRITE F2-R
           CLOSE F1 F2
           MERGE FS ON ASCENDING KEY FS-K USING F1 F2 GIVING FG
           DISPLAY "AFTER THE MERGE"
           GOBACK.
       END PROGRAM S02MNUS.
