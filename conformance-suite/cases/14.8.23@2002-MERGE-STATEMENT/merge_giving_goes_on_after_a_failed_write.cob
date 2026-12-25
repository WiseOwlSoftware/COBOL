      *>--- conformance-case
      *> id: merge_giving_goes_on_after_a_failed_write
      *> rules: [2002-GR-14.8.23.3-12, 2014-GR-14.9.23.3-12,
      *>    GR-14.9.24.4-12]
      *> accept: {from: 2002}
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.3 GR12 b) (§2014:14.9.23.3 GR12,
      *> §2023:14.9.24.4 GR12): "If an exception condition exists as
      *> a result of this implicit WRITE statement and there is an
      *> applicable USE procedure that completes normally, the MERGE
      *> continues execution".
      *> FG is an indexed file, and two of the merged records have
      *> the key 1. The one of F1 is returned first; the one of F2
      *> cannot be written (an invalid key condition, I-O status 21
      *> or 22, which is not fatal). The USE procedure completes, and
      *> the record with the key 3 is written after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGFAILW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgfailw1.dat".
           SELECT F2 ASSIGN TO "mrgfailw2.dat".
           SELECT FG ASSIGN TO "mrgfailwg.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS FG-K FILE STATUS IS SG.
           SELECT FS ASSIGN TO "mrgfailws.tmp".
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
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FG.
       D-1-P.
           DISPLAY "USE, CLASS " SG (1:1).
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           MOVE "1ONE" TO F1-R
           WRITE F1-R
           MOVE "3TRE" TO F1-R
           WRITE F1-R
           MOVE "1TWO" TO F2-R
           WRITE F2-R
           CLOSE F1 F2
           MERGE FS ON ASCENDING KEY FS-K USING F1 F2 GIVING FG
           DISPLAY "MERGED"
           OPEN INPUT FG
           READ FG
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY FG-R
           END-READ
           READ FG
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY FG-R
           END-READ
           READ FG
               AT END DISPLAY "END"
               NOT AT END DISPLAY FG-R ": WRONG"
           END-READ
           CLOSE FG
           STOP RUN.
