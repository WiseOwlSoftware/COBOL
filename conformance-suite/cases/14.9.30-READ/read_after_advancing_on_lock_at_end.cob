      *>--- conformance-case
      *> id: read_after_advancing_on_lock_at_end
      *> rules: [2002-GR-14.8.29.3-19, 2014-GR-14.9.29.3-20,
      *>    GR-14.9.30.4-22]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR22 (§2014:14.9.29.3 GR20, §2002:14.8.29.3
      *> GR19), of ADVANCING ON LOCK: "If the end of the file or
      *> beginning of the file is encountered, the file position
      *> indicator is set to indicate that no next or previous logical
      *> record exists".
      *> A holds the lock of the only record, so the first READ of B is
      *> at end, status 10. A then releases the lock. The next READ of B
      *> finds no valid next record: status 46, and the USE procedure
      *> runs, though the record is free.
      *> Fails if the file position indicator stays at the record that
      *> was passed over: the second READ then gives that record or the
      *> at end condition again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031RAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "m1031rae.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS A-K
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS A-ST.
           SELECT B ASSIGN TO "m1031rae.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS B-K
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD A BLOCK CONTAINS 1 RECORDS.
       01 A-R PIC X(3).
       FD B BLOCK CONTAINS 1 RECORDS.
       01 B-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 A-K PIC 9(4).
       01 B-K PIC 9(4).
       01 A-ST PIC XX.
       01 B-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON B.
       D-P.
           DISPLAY "USE " B-ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT A
           MOVE 1 TO A-K
           MOVE "ONE" TO A-R
           WRITE A-R
           CLOSE A
           OPEN I-O A
           OPEN I-O B
           READ A WITH LOCK
               INVALID KEY DISPLAY "A NOT FOUND"
           END-READ
           DISPLAY "A " A-ST " " A-R
           READ B NEXT RECORD ADVANCING ON LOCK
               AT END DISPLAY "B AT END " B-ST
               NOT AT END DISPLAY "B " B-ST " " B-R
           END-READ
           UNLOCK A RECORDS
           DISPLAY "UNLOCKED " A-ST
           READ B NEXT RECORD
               AT END DISPLAY "B AT END AGAIN " B-ST
               NOT AT END DISPLAY "B READ " B-ST " " B-R
           END-READ
           CLOSE A B
           STOP RUN.
