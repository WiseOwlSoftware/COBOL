      *>--- conformance-case
      *> id: read_previous_after_start
      *> rules: [2002-GR-14.8.29.3-18, 2014-GR-14.9.29.3-19,
      *>    GR-14.9.30.4-21]
      *> accept: {from: 2002}
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> The record that a READ PREVIOUS selects after a START
      *> statement: the first existing record whose relative record
      *> number is "less than or equal to the file position
      *> indicator" (§2002:14.8.29.3 GR18, §2014:14.9.29.3 GR19,
      *> §2023:14.9.30.4 GR21), and after a READ the one before.
      *> The file has the records 1, 2 and 4. START at 4 and READ
      *> PREVIOUS gives record 4 itself, then 2 and 1, and then the
      *> at end condition. After OPEN, READ NEXT gives record 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDPRVST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdprvst.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE 1 TO RK
           MOVE "ONE" TO F-R
           WRITE F-R
           MOVE 2 TO RK
           MOVE "TWO" TO F-R
           WRITE F-R
           MOVE 4 TO RK
           MOVE "FOUR" TO F-R
           WRITE F-R
           CLOSE F
           OPEN INPUT F
           READ F NEXT RECORD
           DISPLAY ST " " F-R
           MOVE 4 TO RK
           START F KEY IS EQUAL TO RK
           READ F PREVIOUS RECORD
           DISPLAY ST " " F-R
           READ F PREVIOUS RECORD
           DISPLAY ST " " F-R
           READ F PREVIOUS RECORD
           DISPLAY ST " " F-R
           READ F PREVIOUS RECORD
               AT END DISPLAY ST " AT END"
           END-READ
           CLOSE F
           STOP RUN.
