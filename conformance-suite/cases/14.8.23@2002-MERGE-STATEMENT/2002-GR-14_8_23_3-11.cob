      *>--- conformance-case
      *> id: 2002-GR-14_8_23_3-11
      *> rules: [2002-GR-14.8.23.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.3 GR11 (MERGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR3a
      *> orders the merge by 'the rules for comparison of operands in a
      *> relation condition', and for the alphanumeric key SW-KEY GR5b
      *> applies 'the program collating sequences'; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-ALPHA.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT1 ASSIGN TO "MRGOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGWRK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(3).
       FD IN2.
       01 IN2-REC PIC X(3).
       FD OUT1.
       01 OUT1-REC PIC X(3).
       SD SW.
       01 SW-REC.
          05 SW-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IN1 IN2 OUT1.
       ERR-PARA.
           MOVE "Y" TO WS-FLAG.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A01" TO IN1-REC
           WRITE IN1-REC
           MOVE "C03" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B02" TO IN2-REC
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
                       DISPLAY OUT1-REC
               END-READ
           END-PERFORM
           CLOSE OUT1
           DISPLAY "FLAG " WS-FLAG
           STOP RUN.
