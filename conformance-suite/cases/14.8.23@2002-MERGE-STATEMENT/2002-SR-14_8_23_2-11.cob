      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-11
      *> rules: [2002-SR-14.8.23.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR11 (MERGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSRA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT1 ASSIGN TO "MRGOUT1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT2 ASSIGN TO "MRGOUT2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGSW.TMP".
       I-O-CONTROL.
           SAME RECORD AREA FOR OUT1 OUT2.
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(2).
       FD IN2.
       01 IN2-REC PIC X(2).
       FD OUT1.
       01 OUT1-REC PIC X(2).
       FD OUT2.
       01 OUT2-REC PIC X(2).
       SD SW.
       01 SW-REC.
          05 SW-KEY PIC X.
          05 SW-DATA PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       01 WS-CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A1" TO IN1-REC
           WRITE IN1-REC
           MOVE "C3" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B2" TO IN2-REC
           WRITE IN2-REC
           MOVE "D4" TO IN2-REC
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
                   NOT AT END DISPLAY OUT1-REC
               END-READ
           END-PERFORM
           CLOSE OUT1
           OPEN INPUT OUT2
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END ADD 1 TO WS-CNT
               END-READ
           END-PERFORM
           CLOSE OUT2
           DISPLAY "OUT2 COUNT " WS-CNT
           STOP RUN.
