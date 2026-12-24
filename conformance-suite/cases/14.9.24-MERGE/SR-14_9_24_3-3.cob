      *>--- conformance-case
      *> id: SR-14_9_24_3-3
      *> rules: [SR-14.9.24.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR3, its fixed-length arm: "If the file description
      *> entry for file-name-1 describes fixed-length records, the file
      *> description entry for file-name-2 or file-name-3 shall not describe
      *> a record that is larger than the record described for file-name-1."
      *> IN1's record is as large as SW's and IN2's is smaller: both legal.
      *> The variable-length arm is sort_merge_record_ranges_2023.
      *> Fails if the compiler refuses either file, or if a record of IN2,
      *> three characters shorter, does not reach OUT1 space filled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGFIX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1".
           SELECT IN2 ASSIGN TO "MRGIN2".
           SELECT OUT1 ASSIGN TO "MRGOUT".
           SELECT SW ASSIGN TO "MRGWRK".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(10).
       FD IN2.
       01 IN2-REC PIC X(7).
       FD OUT1.
       01 OUT1-REC PIC X(10).
       SD SW.
       01 SW-REC.
          05 SW-KEY PIC X(3).
          05 SW-DATA PIC X(7).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "001AAAAAAA" TO IN1-REC
           WRITE IN1-REC
           MOVE "003CCCCCCC" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "002BBBB" TO IN2-REC
           WRITE IN2-REC
           MOVE "004DDDD" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
               GIVING OUT1
           OPEN INPUT OUT1
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT1
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "[" OUT1-REC "]"
               END-READ
           END-PERFORM
           CLOSE OUT1
           STOP RUN.
