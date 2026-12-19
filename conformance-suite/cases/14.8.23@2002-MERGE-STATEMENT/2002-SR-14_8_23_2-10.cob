      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-10
      *> rules: [2002-SR-14.8.23.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR10 (MERGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> SR10: first data-name-1 ASCENDING, same bytes as prime key.
      *> MERGE on PIC X key orders by program collating sequence (GR5b),
      *> which the program leaves native; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGIDX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUTF ASSIGN TO "MRGOUT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OUT-KEY.
           SELECT SW ASSIGN TO "MRGSW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC.
           05 IN1-KEY  PIC X(3).
           05 IN1-DATA PIC X(5).
       FD  IN2.
       01  IN2-REC.
           05 IN2-KEY  PIC X(3).
           05 IN2-DATA PIC X(5).
       FD  OUTF.
       01  OUT-REC.
           05 OUT-KEY  PIC X(3).
           05 OUT-DATA PIC X(5).
       SD  SW.
       01  SW-REC.
           05 SW-KEY   PIC X(3).
           05 SW-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A01ALPHA" TO IN1-REC
           WRITE IN1-REC
           MOVE "C03CHARL" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B02BRAVO" TO IN2-REC
           WRITE IN2-REC
           MOVE "D04DELTA" TO IN2-REC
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
