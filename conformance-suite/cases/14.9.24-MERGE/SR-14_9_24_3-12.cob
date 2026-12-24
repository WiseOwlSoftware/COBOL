      *>--- conformance-case
      *> id: SR-14_9_24_3-12
      *> rules: [SR-14.9.24.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR12, its fixed-length arm: "If the file description
      *> entry for file-name-4 describes fixed-length records, the file
      *> description entry for file-name-1 shall not describe a record that is
      *> larger than the record described for file-name-4." SW's record is as
      *> large as OUTF's in the first MERGE and smaller than OUT2's in the
      *> second. The variable-length arm is sort_merge_record_ranges_2023.
      *> Fails if the compiler refuses either file-name-4, or if a record of
      *> OUT2 does not hold SW's ten characters and two spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUTF ASSIGN TO "MRGOUT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT2 ASSIGN TO "MRGOUT2"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGWRK".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(10).
       FD IN2.
       01 IN2-REC PIC X(10).
       FD OUTF.
       01 OUT-REC.
          05 OUT-KEY PIC X(2).
          05 OUT-DATA PIC X(8).
       FD OUT2.
       01 OUT2-REC PIC X(12).
       SD SW.
       01 SW-REC.
          05 SW-KEY PIC X(2).
          05 SW-DATA PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       01 WS-CNT PIC 9 VALUE 0.
       01 WS-CNT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A1FIRST" TO IN1-REC
           WRITE IN1-REC
           MOVE "C3THIRD" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B2SECOND" TO IN2-REC
           WRITE IN2-REC
           MOVE "D4FOURTH" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
              READ OUTF
                 AT END
                    MOVE "Y" TO WS-EOF
                 NOT AT END
                    ADD 1 TO WS-CNT
                    DISPLAY OUT-KEY " " FUNCTION TRIM(OUT-DATA)
              END-READ
           END-PERFORM
           CLOSE OUTF
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT " WS-CNT-E
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
               GIVING OUT2
           OPEN INPUT OUT2
           PERFORM 4 TIMES
              READ OUT2
                 AT END
                    DISPLAY "NO RECORD"
                 NOT AT END
                    DISPLAY "[" OUT2-REC "]"
              END-READ
           END-PERFORM
           CLOSE OUT2
           STOP RUN.
