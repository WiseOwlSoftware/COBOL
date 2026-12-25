      *>--- conformance-case
      *> id: SR-14_9_40_3-5
      *> rules: [SR-14.9.40.3-5, 2014-GR-14.9.36.3-9, GR-14.9.40.4-9,
      *>    2002-GR-14.8.36.3-8, 2002-SR-14.8.36.2-5, 2014-SR-14.9.36.2-5,
      *>    GR-14.9.40.4-12, 2014-GR-14.9.36.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR5, its fixed-length arm: "If the file description
      *> entry for file-name-1 describes fixed-length records, the file
      *> description entry for file-name-2 shall not describe a record that is
      *> larger than the record described for file-name-1." IN-FILE's record
      *> is as large as SORT-FILE's and IN-2's is smaller: both are legal.
      *> The variable-length arm is sort_merge_record_ranges_2023.
      *> Fails if the compiler refuses either file, or if a record of IN-2 is
      *> lost or not space filled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "SRTIN".
           SELECT IN-2 ASSIGN TO "SRTIN2".
           SELECT OUT-FILE ASSIGN TO "SRTOUT".
           SELECT SORT-FILE ASSIGN TO "SRTWK".
       DATA DIVISION.
       FILE SECTION.
       FD IN-FILE.
       01 IN-REC PIC X(10).
       FD IN-2.
       01 IN-2-REC PIC X(5).
       FD OUT-FILE.
       01 OUT-REC PIC X(10).
       SD SORT-FILE.
       01 SORT-REC.
          05 SORT-KEY PIC X(3).
          05 SORT-DATA PIC X(7).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE
           MOVE "BBB2222222" TO IN-REC
           WRITE IN-REC
           MOVE "CCC3333333" TO IN-REC
           WRITE IN-REC
           MOVE "AAA1111111" TO IN-REC
           WRITE IN-REC
           CLOSE IN-FILE
           OPEN OUTPUT IN-2
           MOVE "ABB44" TO IN-2-REC
           WRITE IN-2-REC
           CLOSE IN-2
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               USING IN-FILE IN-2 GIVING OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "[" OUT-REC "]"
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
