      *>--- conformance-case
      *> id: smallest_record_entry_is_not_the_first
      *> rules: [GR-13.18.43.4-5, 2014-GR-13.18.43.3-5,
      *>    2002-GR-13.16.41.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR5 (§2014:13.18.43.3 GR5, §2002:13.16.41.3
      *> GR5): a file with no RECORD clause has an implicit one. If
      *> format 2 is implied, "integer-2 shall be the record size of
      *> the smallest record description entry in this file description
      *> entry", and integer-3 that of the largest; if format 1 is
      *> implied, integer-1 is the size of the largest.
      *> The entries have 6, 3 and 9 characters. The records of 3 and
      *> of 9 characters are written and read back, each with the I-O
      *> status 00, under either format.
      *> Fails if the smallest size is that of the first entry, 6: the
      *> WRITE of 3 characters is unsuccessful.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECIMPL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECIMPL.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-6 PIC X(6).
       01  F-3 PIC X(3).
       01  F-9 PIC X(9).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABC" TO F-3
           WRITE F-3
           DISPLAY "WRITE 3 " FS
           MOVE "DEFGHIJKL" TO F-9
           WRITE F-9
           DISPLAY "WRITE 9 " FS
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "READ " FS " " F-3
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "READ " FS " " F-9
           CLOSE F
           STOP RUN.
