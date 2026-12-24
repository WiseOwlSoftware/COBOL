      *>--- conformance-case
      *> id: pb4596_relative_update_keeps_position
      *> rules: [GR-14.9.30.4-29, GR-14.9.10.4-9, GR-14.9.35.4-13,
      *>    GR-14.9.51.4-2, GR-14.9.30.4-21, GR-9.1.11-p1,
      *>    2014-GR-14.9.29.3-27, 2014-GR-14.9.33.3-12,
      *>    2014-GR-14.9.47.3-10, 2014-GR-9.1.11-p1,
      *>    2014-GR-14.9.9.3-9, 2014-GR-14.9.29.3-19]
      *> accept: {from: 2014}
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB4596, PB4613. Fails on the fault that record is of:
      *> RELATIVE file, DYNAMIC access: a successful random DELETE,
      *> REWRITE or WRITE moves the READ NEXT position (READ 1, DELETE
      *> 3, READ NEXT gives R005; ISO requires R002).
      *> Each READ NEXT line prints `00 R002 RK 02`.
      *> §2023:14.9.30.4 29): "For a relative file, execution of a READ
      *> statement sets the file position indicator to the value
      *> contained in the data item referenced by the RELATIVE KEY
      *> clause for the file". The random READ of record 1 sets the file
      *> position indicator to 1.
      *> §2023:14.9.10.4 9): "The file position indicator is not
      *> affected by the execution of a DELETE RECORD statement."
      *> §2023:14.9.35.4 13): "The file position indicator in the
      *> rewrite file connector is not affected by the execution of a
      *> REWRITE statement."
      *> §2023:14.9.51.4 2): "The file position indicator is not
      *> affected by the execution of a WRITE statement."
      *> §2023:9.1.11: "The setting of the file position indicator is
      *> affected only by the CLOSE, OPEN, READ, and START statements."
      *> §2023:14.9.30.4 21) c), for a relative file: "If the file
      *> position indicator was established by a prior successful READ
      *> statement, the first existing record in the physical file whose
      *> relative key number is greater than the file position indicator
      *> if NEXT is specified or implied" is selected. The indicator is
      *> still 1, so the record selected is 2 (record 2 exists in both
      *> passes).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4596FN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "relpos.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(2).
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE 1 TO RK MOVE "R001" TO REC WRITE REC
           MOVE 2 TO RK MOVE "R002" TO REC WRITE REC
           MOVE 3 TO RK MOVE "R003" TO REC WRITE REC
           MOVE 5 TO RK MOVE "R005" TO REC WRITE REC
           MOVE 6 TO RK MOVE "R006" TO REC WRITE REC
           CLOSE F
           OPEN I-O F
           MOVE 1 TO RK READ F
           DISPLAY "READ 1      " FS " " REC
           MOVE 3 TO RK DELETE F RECORD
           DISPLAY "DELETE 3    " FS
           READ F NEXT
           DISPLAY "READ NEXT   " FS " " REC " RK " RK
           CLOSE F
           OPEN I-O F
           MOVE 1 TO RK READ F
           DISPLAY "READ 1      " FS " " REC
           MOVE 5 TO RK MOVE "N005" TO REC REWRITE REC
           DISPLAY "REWRITE 5   " FS
           READ F NEXT
           DISPLAY "READ NEXT   " FS " " REC " RK " RK
           CLOSE F
           OPEN I-O F
           MOVE 1 TO RK READ F
           DISPLAY "READ 1      " FS " " REC
           MOVE 3 TO RK MOVE "N003" TO REC WRITE REC
           DISPLAY "WRITE 3     " FS
           READ F NEXT
           DISPLAY "READ NEXT   " FS " " REC " RK " RK
           CLOSE F
           STOP RUN.
