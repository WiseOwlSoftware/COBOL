      *>--- conformance-case
      *> id: read_next_with_lock_and_no_lock
      *> rules: [2002-FMT-14.8.29.1, 2014-FMT-14.9.29.1,
      *>    FMT-14.9.30.2, 2002-GR-14.8.29.3-10, 2014-GR-14.9.29.3-11, GR-14.9.30.4-11]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.2 format 1 (§2014:14.9.29.1, §2002:14.8.29.1):
      *> READ file-name-1 NEXT RECORD WITH LOCK, and WITH NO LOCK.
      *> FA and FB are two connectors of one relative file, both with
      *> manual locking. A record that FA read WITH LOCK is locked
      *> for FB (I-O status 51, a condition that is not fatal), one
      *> that it read WITH NO LOCK is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDNXLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "rdnxlock.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RA SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL FILE STATUS IS SA.
           SELECT FB ASSIGN TO "rdnxlock.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RB SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 FA-R PIC X(3).
       FD FB.
       01 FB-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 RA PIC 9.
       01 RB PIC 9.
       01 SA PIC XX.
       01 SB PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE 1 TO RA
           MOVE "ONE" TO FA-R
           WRITE FA-R
           MOVE 2 TO RA
           MOVE "TWO" TO FA-R
           WRITE FA-R
           CLOSE FA
           OPEN I-O FA FB
           READ FA NEXT RECORD WITH LOCK
           DISPLAY "FA " SA " " FA-R
           MOVE 1 TO RB
           READ FB WITH LOCK
           DISPLAY "FB " SB
           READ FA NEXT RECORD WITH NO LOCK
           DISPLAY "FA " SA " " FA-R
           MOVE 2 TO RB
           READ FB WITH LOCK
           DISPLAY "FB " SB " " FB-R
           MOVE 1 TO RB
           READ FB NO LOCK
           DISPLAY "FB " SB " " FB-R
           MOVE 2 TO RB
           READ FB LOCK
           DISPLAY "FB " SB " " FB-R
           MOVE 2 TO RA
           READ FA
           DISPLAY "FA " SA
           CLOSE FA FB
           STOP RUN.
