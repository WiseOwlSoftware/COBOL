      *>--- conformance-case
      *> id: item8_restores_the_file_status_without_a_use
      *> rules: [GR-14.6.13.1.3-8, GR-14.9.36.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.3 GR8: "However, if there is a fatal exception
      *> condition for a file subject to an active APPLY COMMIT clause,
      *> then a ROLLBACK statement is executed unconditionally."
      *> §2023:14.9.36.4 GR3: "It also includes the file status data
      *> items and data-items specified in the linage or record clauses
      *> of the file descriptions."
      *> F is closed at the COMMIT, and its FILE STATUS item holds '00'.
      *> The READ is of a file that is not open ('47') and so is the
      *> CLOSE ('42'): each is a fatal exception condition, checking is
      *> not enabled, and no USE procedure applies, so the run unit goes
      *> on (docs/conformance/7/DOC-A.1-103.md). Each ROLLBACK gives
      *> FS its '00' again and takes the MOVE to CNT back.
      *> Fails if FS keeps '47' or '42', or if CNT is NEW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. I8FSNU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "i8fsnu.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS K
               FILE STATUS IS FS.
       I-O-CONTROL.
           APPLY COMMIT ON F CNT.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(3).
           05 T PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  CNT PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "001AAAAA" TO R.
           WRITE R.
           CLOSE F.
           COMMIT.
           DISPLAY "COMMITTED " FS " " CNT.
           MOVE "NEW" TO CNT.
           READ F NEXT RECORD AT END DISPLAY "NOT REACHED".
           DISPLAY "READ " FS " " CNT.
           MOVE "NEW" TO CNT.
           CLOSE F.
           DISPLAY "CLOSE " FS " " CNT.
           STOP RUN.
