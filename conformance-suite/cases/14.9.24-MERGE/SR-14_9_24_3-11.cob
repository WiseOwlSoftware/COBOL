      *>--- conformance-case
      *> id: SR-14_9_24_3-11
      *> rules: [SR-14.9.24.3-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR11: "The only file-names in a MERGE statement that
      *> may be specified in the same SAME RECORD AREA clause are those
      *> associated with the GIVING phrase." OUT1 and OUT2 are.
      *> Fails if the compiler refuses the clause for two GIVING files, or if
      *> the shared area keeps the records from one of the files.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT".
           SELECT IN2 ASSIGN TO "MRGIN2.DAT".
           SELECT OUT1 ASSIGN TO "MRGOUT1.DAT".
           SELECT OUT2 ASSIGN TO "MRGOUT2.DAT".
           SELECT SW ASSIGN TO "MRGSW.DAT".
       I-O-CONTROL.
           SAME RECORD AREA FOR OUT1 OUT2.
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(3).
       FD  IN2.
       01  IN2-REC PIC X(3).
       FD  OUT1.
       01  OUT1-REC PIC X(3).
       FD  OUT2.
       01  OUT2-REC PIC X(3).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "AAA" TO IN1-REC
           WRITE IN1-REC
           MOVE "CCC" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "BBB" TO IN2-REC
           WRITE IN2-REC
           MOVE "DDD" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
               GIVING OUT1 OUT2
           OPEN INPUT OUT1
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "O1 " OUT1-REC
               END-READ
           END-PERFORM
           CLOSE OUT1
           OPEN INPUT OUT2
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "O2 " OUT2-REC
               END-READ
           END-PERFORM
           CLOSE OUT2
           STOP RUN.
