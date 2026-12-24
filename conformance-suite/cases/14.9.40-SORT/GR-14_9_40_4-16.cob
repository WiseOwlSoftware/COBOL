      *>--- conformance-case
      *> id: GR-14_9_40_4-16
      *> rules: [GR-14.9.40.4-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.4 GR16 c): a record shorter than the fixed length of
      *> file-name-3 "is space filled with alphanumeric space characters"
      *> when no national record is concerned. Arm a), a national record, is
      *> sort_merge_national_fill_2023; arm b) needs the SELECT WHEN clause,
      *> an optional element (§2023:A.4.8).
      *> Fails if characters 6 to 10 of a record are anything but spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTPAD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SRTWRK".
           SELECT OUT-FILE ASSIGN TO "SRTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(5).
       FD  OUT-FILE
           RECORD CONTAINS 10 CHARACTERS.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               INPUT PROCEDURE IS LOAD-PARA
               GIVING OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
             READ OUT-FILE
               AT END MOVE "Y" TO WS-EOF
               NOT AT END DISPLAY "[" OUT-REC "]"
             END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
       LOAD-PARA.
           MOVE "BBBBB" TO SORT-REC
           RELEASE SORT-REC
           MOVE "AAAAA" TO SORT-REC
           RELEASE SORT-REC.
