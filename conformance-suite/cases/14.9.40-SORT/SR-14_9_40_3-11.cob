      *>--- conformance-case
      *> id: SR-14_9_40_3-11
      *> rules: [SR-14.9.40.3-11, 2014-SR-14.9.36.2-11,
      *>    2002-SR-14.8.36.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR11 (§2014:14.9.36.2 SR11, §2002:14.8.36.2
      *> SR11), its fixed-length arm: "If the file description
      *> entry for file-name-3 describes fixed-length records, the file
      *> description entry for file-name-1 shall not describe a record that is
      *> larger than the record described for file-name-3." SORT-FILE's record
      *> is as large as OUT-FILE's and smaller than OUT-2's: both are legal.
      *> The variable-length arm is sort_merge_record_ranges_2023.
      *> Fails if the compiler refuses either file-name-3, or if a record of
      *> OUT-2 does not hold the eight characters and two spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTGIV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
           SELECT OUT-FILE ASSIGN TO "SORTOUT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT-2 ASSIGN TO "SORTOUT2"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-2.
       01  OUT-2-REC PIC X(10).
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY  PIC X(3).
           05 SORT-DATA PIC X(5).
       FD  OUT-FILE.
       01  OUT-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS FEED-PARA
               GIVING OUT-FILE OUT-2
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           OPEN INPUT OUT-2
           PERFORM 3 TIMES
               READ OUT-2
                   AT END DISPLAY "NO RECORD"
                   NOT AT END DISPLAY "[" OUT-2-REC "]"
               END-READ
           END-PERFORM
           CLOSE OUT-2
           STOP RUN.
       FEED-PARA.
           MOVE "CCCTHIRD" TO SORT-REC
           RELEASE SORT-REC
           MOVE "AAAFIRST" TO SORT-REC
           RELEASE SORT-REC
           MOVE "BBBSECND" TO SORT-REC
           RELEASE SORT-REC.
