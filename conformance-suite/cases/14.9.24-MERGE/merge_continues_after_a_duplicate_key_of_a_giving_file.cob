      *>--- conformance-case
      *> id: merge_continues_after_a_duplicate_key_of_a_giving_file
      *> rules: [2014-GR-14.9.23.3-12, GR-14.9.24.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR12 b: each merged record is written "as if a
      *> WRITE statement without any optional phrases had been
      *> executed", and "If an exception condition exists as a result
      *> of this implicit WRITE statement and there is an applicable
      *> USE procedure that completes normally, the MERGE continues
      *> execution". IX is indexed, and BB2 would create a duplicate
      *> prime record key: I-O status 22 (§2023:9.1.13.5), which is not
      *> fatal. The USE procedure is executed once and completes
      *> normally, and CC2, which follows, is written as well.
      *> The access mode is dynamic, so the records need not be in the
      *> ascending order whose violation is status 21.
      *> A MERGE that ends at the exception writes no CC2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGDUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgdup1.dat".
           SELECT IN2 ASSIGN TO "mrgdup2.dat".
           SELECT IX ASSIGN TO "mrgdup3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-K
               FILE STATUS IS S1.
           SELECT SW ASSIGN TO "mrgdup.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-R PIC X(3).
       FD  IN2.
       01  IN2-R PIC X(3).
       FD  IX.
       01  IX-R.
           05  IX-K PIC X(2).
           05  IX-D PIC X.
       SD  SW.
       01  SW-R.
           05  SW-K PIC X(2).
           05  SW-D PIC X.
       WORKING-STORAGE SECTION.
       01  S1 PIC X(2).
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX.
       U-P.
           DISPLAY "USE " S1.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IN1 IN2
           MOVE "AA1" TO IN1-R
           WRITE IN1-R
           MOVE "BB1" TO IN1-R
           WRITE IN1-R
           MOVE "BB2" TO IN2-R
           WRITE IN2-R
           MOVE "CC2" TO IN2-R
           WRITE IN2-R
           CLOSE IN1 IN2
           MERGE SW ON ASCENDING KEY SW-K
               USING IN1 IN2 GIVING IX
           DISPLAY "AFTER THE MERGE " S1
           OPEN INPUT IX
           PERFORM UNTIL EOF-SW = "Y"
               READ IX NEXT RECORD
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY IX-R
               END-READ
           END-PERFORM
           CLOSE IX
           STOP RUN.
