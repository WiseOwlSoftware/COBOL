      *>--- conformance-case
      *> id: SR-14_9_24_3-3
      *> rules: [SR-14.9.24.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR3 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGFIX.
       ENVIRONMENT DIVISION.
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
       01 IN2-REC PIC X(10).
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
           MOVE "002BBBBBBB" TO IN2-REC
           WRITE IN2-REC
           MOVE "004DDDDDDD" TO IN2-REC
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
           STOP RUN.
