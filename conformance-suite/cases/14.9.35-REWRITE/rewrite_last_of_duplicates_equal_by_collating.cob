      *>--- conformance-case
      *> id: rewrite_last_of_duplicates_equal_by_collating
      *> rules: [GR-14.9.35.4-24, 2014-GR-14.9.33.3-23,
      *>    2002-GR-14.8.33.3-23]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.3-41]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR23 b) (§2014:14.9.33.3 GR23 b),
      *> §2023:14.9.35.4 GR24 b)): "When duplicate key values are
      *> permitted, the record is logically positioned last within the
      *> set of duplicate records where the alternate record key value
      *> is equal to the same alternate key value in one or more
      *> records in the file based on the collating sequence for the
      *> file." In EQ the letters A and a are one position.
      *> The records 01, 02 and 03 have the alternate keys B, A and a.
      *> The REWRITE changes the key of 01 to A, so 01 is last in the
      *> set of 02 and 03: 02, 03, 01. Fails if the set is the records
      *> of the same characters: then 01 follows 02 at once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWDUPEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET EQ IS "A" ALSO "a".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwdupeq.dat"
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
           MOVE "01B" TO R
           WRITE R
           MOVE "02A" TO R
           WRITE R
           MOVE "03a" TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           MOVE "01" TO K
           READ F KEY IS K
           MOVE "A" TO A1
           REWRITE R
           MOVE "A" TO A1
           START F KEY IS EQUAL TO A1
           READ F NEXT RECORD
           DISPLAY "FIRST  " R
           READ F NEXT RECORD
           DISPLAY "SECOND " R
           READ F NEXT RECORD
           DISPLAY "THIRD  " R
           CLOSE F
           STOP RUN.
