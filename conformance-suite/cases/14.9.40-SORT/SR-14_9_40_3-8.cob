      *>--- conformance-case
      *> id: SR-14_9_40_3-8
      *> rules: [SR-14.9.40.3-8, 2014-SR-14.9.36.2-8,
      *>    2002-SR-14.8.36.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR8: "File-name-2 and file-name-3 shall be described
      *> in a file description entry that is not for a report file and is not
      *> a sort-merge file description entry." IN-FILE and OUT-FILE have FD
      *> entries without a REPORT clause.
      *> Fails if the compiler refuses one of them, or if the sorted records
      *> do not reach OUT-FILE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTFD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "SORTIN.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT-FILE ASSIGN TO "SORTOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT WORK-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       FD IN-FILE.
       01 IN-REC PIC X(3).
       FD OUT-FILE.
       01 OUT-REC PIC X(3).
       SD WORK-FILE.
       01 WORK-REC.
          05 WORK-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE
           MOVE "BBB" TO IN-REC
           WRITE IN-REC
           MOVE "CCC" TO IN-REC
           WRITE IN-REC
           MOVE "AAA" TO IN-REC
           WRITE IN-REC
           CLOSE IN-FILE
           SORT WORK-FILE ON ASCENDING KEY WORK-KEY
               USING IN-FILE GIVING OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
              READ OUT-FILE
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY OUT-REC
              END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
