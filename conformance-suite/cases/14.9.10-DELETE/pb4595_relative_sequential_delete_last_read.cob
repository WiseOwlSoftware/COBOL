      *>--- conformance-case
      *> id: pb4595_relative_sequential_delete_last_read
      *> rules: [GR-14.9.10.4-2, GR-14.9.30.4-25, GR-12.4.5.13.4-2,
      *>    2014-GR-14.9.29.3-23, 2014-GR-12.4.4.12.3-2,
      *>    2014-GR-14.9.9.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB4595, PB4613. Fails on the fault that record is of:
      *> RELATIVE file, SEQUENTIAL access: DELETE removes the slot the
      *> RELATIVE KEY data item names, not the record the last READ
      *> returned: READ gives R002, MOVE 1 TO RK, DELETE gives 00 and
      *> R001 is gone (ISO requires R002 removed).
      *> The program prints `LEFT R001 RK 01` and `LEFT R003 RK 03`: the
      *> DELETE removes R002, the record the last READ returned,
      *> whatever the program has since moved to RK.
      *> §2023:14.9.10.4 2): "For a file that is in the sequential
      *> access mode, the last input-output statement executed for
      *> file-name-1 prior to the execution of the DELETE RECORD
      *> statement shall have been a successfully executed READ
      *> statement. The mass storage control system logically removes
      *> from the physical file the record that was accessed by that
      *> READ statement." The MOVE is not an input-output statement, so
      *> the last one is the successful `READ F NEXT` that returned
      *> R002.
      *> §2023:14.9.10.4 4): "If the file is relative and the access
      *> mode is random or dynamic, the mass storage control system
      *> logically removes from the physical file that record identified
      *> by the content of the relative key data item associated with
      *> file-name-1." Only random and dynamic access identify the
      *> record by the key's content; rule 2 governs sequential access.
      *> §2023:14.9.30.4 25): the READ "moves the relative record number
      *> of the record made available to the relative key data item" —
      *> the key is output from the READ, and §2023:12.4.5.13.4 2) says
      *> only that data-name-1 "is used to communicate a relative record
      *> number between the user and the mass storage control system";
      *> nothing forbids the program from changing it, or makes the
      *> DELETE read it, in sequential access.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4595FN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "relseq.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(2) VALUE 0.
       01 FS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "R001" TO REC WRITE REC
           MOVE "R002" TO REC WRITE REC
           MOVE "R003" TO REC WRITE REC
           CLOSE F
           OPEN I-O F
           READ F NEXT
           READ F NEXT
           DISPLAY "READ   " FS " " REC " RK " RK
           MOVE 1 TO RK
           DELETE F RECORD
           DISPLAY "DELETE " FS
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL FS NOT = "00"
               READ F NEXT
               IF FS = "00"
                   DISPLAY "LEFT   " REC " RK " RK
               END-IF
           END-PERFORM
           CLOSE F
           STOP RUN.
