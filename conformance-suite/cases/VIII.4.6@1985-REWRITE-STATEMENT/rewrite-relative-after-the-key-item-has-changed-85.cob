      *>--- conformance-case
      *> id: rewrite-relative-after-the-key-item-has-changed-85
      *> rules: [1985-GR-VIII.4.6.4-2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.6.4 GR2: for a file in the sequential access mode
      *> the REWRITE statement "logically replaces the record that was
      *> accessed by the READ statement". The second READ accesses
      *> record 2, and the relative key item is then set to 1. The
      *> record replaced is record 2, and records 1 and 3 keep their
      *> content. Fails if a compiler replaces the record that the
      *> RELATIVE KEY item names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18RW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18RW.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS K
               FILE STATUS IS S.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  K PIC 9(4).
       01  S PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "ONE" TO R.
           WRITE R INVALID KEY DISPLAY "INVALID 1".
           MOVE "TWO" TO R.
           WRITE R INVALID KEY DISPLAY "INVALID 2".
           MOVE "THRE" TO R.
           WRITE R INVALID KEY DISPLAY "INVALID 3".
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "EARLY END".
           READ F AT END DISPLAY "EARLY END".
           DISPLAY "READ " R.
           MOVE 1 TO K.
           MOVE "NEW" TO R.
           REWRITE R.
           DISPLAY "REWRITE " S.
           CLOSE F.
           OPEN INPUT F.
           PERFORM READ-P 3 TIMES.
           CLOSE F.
           STOP RUN.
       READ-P.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY R.
