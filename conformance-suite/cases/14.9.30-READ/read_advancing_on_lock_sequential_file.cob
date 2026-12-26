      *>--- conformance-case
      *> id: read_advancing_on_lock_sequential_file
      *> rules: [2002-GR-14.8.29.3-19, 2014-GR-14.9.29.3-20,
      *>    GR-14.9.30.4-22]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR22 (§2014:14.9.29.3 GR20, §2002:14.8.29.3
      *> GR19): with ADVANCING ON LOCK, when the record is locked by
      *> another file connector, "the result of this READ statement is
      *> as if the locked record were read and then the same READ
      *> statement were executed", and "A record operation conflict
      *> condition does not exist."
      *> The file is a sequential one. A holds the lock of its first
      *> record. The READ of B passes over it and gives the second
      *> record with a successful status.
      *> Fails if the phrase has its effect on relative and indexed
      *> files alone: the READ then gives 51 or the locked record. The
      *> file has one record in a block, so no other record is locked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031RAS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "m1031ras.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS A-ST.
           SELECT B ASSIGN TO "m1031ras.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD A BLOCK CONTAINS 1 RECORDS.
       01 A-R PIC X(3).
       FD B BLOCK CONTAINS 1 RECORDS.
       01 B-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 A-ST PIC XX.
       01 B-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT A
           MOVE "ONE" TO A-R
           WRITE A-R
           MOVE "TWO" TO A-R
           WRITE A-R
           CLOSE A
           OPEN I-O A
           OPEN I-O B
           READ A NEXT RECORD WITH LOCK
               AT END DISPLAY "A AT END"
           END-READ
           DISPLAY "A " A-ST " " A-R
           READ B NEXT RECORD ADVANCING ON LOCK
               AT END DISPLAY "B AT END"
           END-READ
           DISPLAY "B " B-ST " " B-R
           CLOSE A B
           STOP RUN.
