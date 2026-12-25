      *>--- conformance-case
      *> id: write_with_lock_to_an_exclusive_file
      *> rules: [GR-14.9.51.4-11, 2014-GR-14.9.47.3-9,
      *>    2002-GR-14.8.47.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:14.9.47.3 GR9 (§2002:14.8.47.3 GR8, §2023:14.9.51.4
      *> GR11): "If record locks have an effect for the write file
      *> connector and the WITH LOCK phrase is specified, the record
      *> lock associated with the record written is set". The file is
      *> open SHARING WITH NO OTHER: there are no record locks, the
      *> phrase asks for nothing, and the WRITE is successful. The
      *> record is read back. Fails if a compiler reports an error for
      *> a lock on a file that is not shared, or does not write.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WLKEXCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "wlkexcl.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K
               LOCK MODE IS MANUAL
               FILE STATUS IS S.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  S PIC XX.
       01  K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SHARING WITH NO OTHER F
           DISPLAY "OPEN  " S
           MOVE 1 TO K
           MOVE "ONE " TO R
           WRITE R WITH LOCK
           DISPLAY "WRITE " S
           CLOSE F
           OPEN I-O SHARING WITH NO OTHER F
           MOVE 2 TO K
           MOVE "TWO " TO R
           WRITE R WITH LOCK
           DISPLAY "WRITE " S
           MOVE 1 TO K
           READ F
           DISPLAY "READ  " S " " R
           MOVE 2 TO K
           READ F
           DISPLAY "READ  " S " " R
           CLOSE F
           STOP RUN.
