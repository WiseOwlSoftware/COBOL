      *>--- conformance-case
      *> id: read_advancing_on_lock_without_sharing
      *> rules: [2002-GR-14.8.29.3-19, 2014-GR-14.9.29.3-20,
      *>    GR-14.9.30.4-22]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR22 (§2014:14.9.29.3 GR20, §2002:14.8.29.3
      *> GR19): "If the file is not open for file sharing, the
      *> ADVANCING ON LOCK phrase is ignored."
      *> F is open with sharing with no other, so no record is locked
      *> by another file connector: each READ gives the next record,
      *> and the third finds the end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDADVNS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdadvns.dat"
               SHARING WITH NO OTHER LOCK MODE IS AUTOMATIC
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ONE" TO F-R
           WRITE F-R
           MOVE "TWO" TO F-R
           WRITE F-R
           CLOSE F
           OPEN I-O F
           READ F NEXT RECORD ADVANCING ON LOCK
           DISPLAY ST " " F-R
           READ F NEXT RECORD ADVANCING ON LOCK
           DISPLAY ST " " F-R
           READ F NEXT RECORD ADVANCING ON LOCK
               AT END DISPLAY ST " AT END"
           END-READ
           CLOSE F
           STOP RUN.
