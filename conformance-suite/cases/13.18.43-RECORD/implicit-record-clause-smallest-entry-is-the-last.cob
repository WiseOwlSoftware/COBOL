      *>--- conformance-case
      *> id: implicit-record-clause-smallest-entry-is-the-last
      *> rules: [GR-13.18.43.4-5, 2014-GR-13.18.43.3-5,
      *>    2002-GR-13.16.41.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR5 (§2014:13.18.43.3 GR5, §2002:13.16.41.3
      *> GR5 the same): F has no RECORD clause, so an implicit one is
      *> assumed. If it is of format 2, "integer-2 shall be the record
      *> size of the smallest record description entry in this file
      *> description entry"; if it is of format 1, every record has the
      *> size of the largest one. Either way each of the three records
      *> may be written, status 00, and its characters come back.
      *> The entries stand in the order 7, 5 and 3 characters: the
      *> smallest is the last. Fails if the least size is taken from
      *> the first entry or the second: a WRITE of R3 is then
      *> unsuccessful with status 44.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S1MIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P7S1MIN.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R7 PIC X(7).
       01  R5 PIC X(5).
       01  R3 PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABC" TO R3
           WRITE R3
           DISPLAY "WRITE 3 " FS
           MOVE "FIFTH" TO R5
           WRITE R5
           DISPLAY "WRITE 5 " FS
           MOVE "SEVENTH" TO R7
           WRITE R7
           DISPLAY "WRITE 7 " FS
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY R3
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY R5
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY R7
           CLOSE F
           STOP RUN.
