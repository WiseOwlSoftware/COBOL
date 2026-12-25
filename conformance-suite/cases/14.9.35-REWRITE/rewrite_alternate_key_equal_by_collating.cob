      *>--- conformance-case
      *> id: rewrite_alternate_key_equal_by_collating
      *> rules: [GR-14.9.35.4-24]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.3-41]
      *> source-format: fixed
      *>---
      *> Fails if a key that is equal by the collating sequence counts
      *> as changed, which puts the record last among the duplicates.
      *> §2023:14.9.35.4 GR24: "The comparison used for determining
      *> changes to the key is based on the collating sequence for the
      *> file according to the rules for a relation condition." In EQ
      *> the letters A and a are one position.
      *> Records 01 and 02 have the alternate key A. The REWRITE of 01
      *> writes a, which is not a change (GR24 a): 01 is still read
      *> first. The REWRITE of 03 changes B to a, so 03 is the last
      *> duplicate (GR24 b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWALTEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET EQ IS "A" ALSO "a".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwalteq.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS A1 WITH DUPLICATES
               COLLATING SEQUENCE IS EQ.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC XX.
          05 A1 PIC X.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F
           MOVE "01A" TO R
           WRITE R
           MOVE "02A" TO R
           WRITE R
           MOVE "03B" TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           MOVE "01a" TO R
           REWRITE R
           PERFORM SHOW
           MOVE "03a" TO R
           REWRITE R
           PERFORM SHOW
           CLOSE F
           STOP RUN.
       SHOW.
           MOVE "A" TO A1
           START F KEY IS EQUAL TO A1
           READ F NEXT RECORD
           DISPLAY "FIRST " R
           READ F NEXT RECORD
           DISPLAY "SECOND " R
           READ F NEXT RECORD
           DISPLAY "THIRD " R.
