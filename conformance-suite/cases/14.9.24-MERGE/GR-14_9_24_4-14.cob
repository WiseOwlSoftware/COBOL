      *>--- conformance-case
      *> id: GR-14_9_24_4-14
      *> rules: [GR-14.9.24.4-14, 2014-GR-14.9.23.3-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR14 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.24.4 GR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUTF ASSIGN TO "MRGOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(3).
       FD  IN2.
       01  IN2-REC PIC X(3).
       FD  OUTF.
       01  OUT-REC PIC X(3).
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
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUTF
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
