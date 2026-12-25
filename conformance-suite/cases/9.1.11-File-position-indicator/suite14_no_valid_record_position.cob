      *>--- conformance-case
      *> id: suite14_no_valid_record_position
      *> rules: [GR-9.1.11-1, 2014-GR-9.1.11-1, 2002-GR-9.1.11-1,
      *>    2002-GR-9.1.11-p1, 2014-GR-9.1.11-p1, GR-9.1.11-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.1.11 GR1: the file position indicator holds the
      *> position of a record, or indicates that "No valid record
      *> position has been established."
      *> A relative file holds the records 1 and 2. A START statement
      *> for record 2 sets the position, and the next READ statement
      *> gets that record. A START statement for record 9, which is not
      *> in the file, is unsuccessful, and then "the file position
      *> indicator is set to indicate that no valid record position has
      *> been established" (§2014:14.9.37.3 GR7). With that indication
      *> "execution of the READ statement is unsuccessful"
      *> (§2014:14.9.29.3 GR19a), although record 1 is in the file: the
      *> I-O status is 46 (§2014:9.1.12.6 GR6a).
      *> 46 is a fatal status, after whose USE procedure the
      *> implementor may continue or terminate the run unit, so the
      *> procedure itself ends it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NOPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14nopos.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(5).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(2).
       01  ST PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           DISPLAY "READ " ST
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE 1 TO RK
           MOVE "FIRST" TO R
           WRITE R INVALID KEY DISPLAY "?" END-WRITE
           MOVE 2 TO RK
           MOVE "SECND" TO R
           WRITE R INVALID KEY DISPLAY "?" END-WRITE
           CLOSE F
           OPEN INPUT F
           MOVE 2 TO RK
           START F KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "?"
           END-START
           READ F NEXT RECORD AT END DISPLAY "?" END-READ
           DISPLAY "READ " ST " " R
           MOVE 9 TO RK
           START F KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "START " ST
           END-START
           READ F NEXT RECORD AT END DISPLAY "AT END" END-READ
           DISPLAY "NOT REACHED"
           STOP RUN.
