      *>--- conformance-case
      *> id: read_previous_of_a_relative_file
      *> rules: [GR-14.9.30.4-21, 2014-GR-14.9.29.3-19,
      *>    2002-GR-14.8.29.3-18]
      *> accept: {from: 2002}
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.3 GR18 (§2014:14.9.29.3 GR19, §2023:14.9.30.4
      *> GR21): the record a READ makes available. After an OPEN or
      *> START, with PREVIOUS, the first existing record "whose record
      *> number or key value is less than or equal to the file position
      *> indicator"; after a READ, the one below it.
      *> The file is a relative one with the records 1, 2 and 4. OPEN
      *> sets the file position indicator to 1, so READ PREVIOUS gives
      *> record 1, and in 2023 too, whose rule is the first existing
      *> record for either direction. The next one is at end. START
      *> gives the indicator 4: record 4 itself, then 2 and 1 across the
      *> empty position 3, then the at end condition.
      *> Fails if the backward read leaves out the record that START
      *> found, gives a record again, or stops at the empty position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031RPR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1031rpr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(5).
       WORKING-STORAGE SECTION.
       01 RK PIC 9.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE 1 TO RK
           MOVE "ONE" TO R
           WRITE R
           MOVE 2 TO RK
           MOVE "TWO" TO R
           WRITE R
           MOVE 4 TO RK
           MOVE "FOUR" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           DISPLAY "AFTER OPEN"
           PERFORM READ-BACK 2 TIMES
           CLOSE F
           OPEN INPUT F
           MOVE 4 TO RK
           START F KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "NO RECORD 4"
           END-START
           DISPLAY "AFTER START"
           PERFORM READ-BACK 4 TIMES
           CLOSE F
           STOP RUN.
       READ-BACK.
           READ F PREVIOUS RECORD
               AT END DISPLAY "AT END " FS
               NOT AT END DISPLAY R " " FS
           END-READ.
