      *>--- conformance-case
      *> id: read_previous_after_start_sequential
      *> rules: [2014-GR-14.9.29.3-19, 2002-GR-14.8.29.3-18,
      *>    GR-14.9.30.4-21]
      *> accept: {from: 2002}
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2014:14.9.29.3 GR19c: after a START statement the record
      *> selected is, "If PREVIOUS is specified, the first existing
      *> record in the physical file whose record number or key value
      *> is less than or equal to the file position indicator". The
      *> file is sequential, and "Comparisons for records in sequential
      *> files relate to the record number".
      *> START LAST gives the record number of the last record, so READ
      *> PREVIOUS makes CCC available, and the next one BBB. START
      *> FIRST gives 1: AAA, and then the at end condition.
      *> Fails if READ PREVIOUS always steps back a record: BBB and AAA
      *> after START LAST, at end after START FIRST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDPSTSQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdpstsq.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAA" TO R
           WRITE R
           MOVE "BBB" TO R
           WRITE R
           MOVE "CCC" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           START F LAST
               INVALID KEY DISPLAY "LAST: WRONG"
           END-START
           PERFORM READ-ONE 2 TIMES
           START F FIRST
               INVALID KEY DISPLAY "FIRST: WRONG"
           END-START
           PERFORM READ-ONE 2 TIMES
           CLOSE F
           STOP RUN.
       READ-ONE.
           READ F PREVIOUS RECORD
               AT END DISPLAY "AT END " ST
               NOT AT END DISPLAY R " " ST
           END-READ.
