      *>--- conformance-case
      *> id: suite14_record_format_3
      *> rules: [GR-13.18.43.4-17, GR-13.18.43.4-18,
      *>    2014-GR-13.18.43.3-17, 2014-GR-13.18.43.3-18,
      *>    2014-FMT-13.18.43.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Format 3 of the RECORD clause: 5 and 10 are the sizes of the
      *> smallest and the largest record, and each record description
      *> defines the size of its own record (§2014:13.18.43.3 GR18,
      *> §2023:13.18.43.4 GR18).
      *> Whether the records are fixed-length or variable-length is the
      *> implementor's (GR17). A record of 5 characters and one of 10 are
      *> read back in order; of the first, only the five characters
      *> written are shown.
      *> Fails if either of the two kinds of record loses what both
      *> have: each record read back with its own characters, in order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RFM3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F3 ASSIGN TO "s14rf3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F3
           RECORD CONTAINS 5 TO 10 CHARACTERS.
       01  R3A PIC X(5).
       01  R3B PIC X(10).
       WORKING-STORAGE SECTION.
       01  E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F3.
           MOVE "ABCDE" TO R3A.
           WRITE R3A.
           MOVE "FGHIJKLMNO" TO R3B.
           WRITE R3B.
           CLOSE F3.
           OPEN INPUT F3.
           READ F3 AT END MOVE "Y" TO E.
           DISPLAY "1 [" R3A "] " E.
           READ F3 AT END MOVE "Y" TO E.
           DISPLAY "2 [" R3B "] " E.
           READ F3 AT END MOVE "Y" TO E.
           DISPLAY "END " E.
           CLOSE F3.
           STOP RUN.
