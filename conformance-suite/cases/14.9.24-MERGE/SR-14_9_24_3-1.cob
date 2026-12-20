      *>--- conformance-case
      *> id: SR-14_9_24_3-1
      *> rules: [SR-14.9.24.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR1 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1".
           SELECT IN2 ASSIGN TO "MRGIN2".
           SELECT SW ASSIGN TO "MRGSW".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(3).
       FD IN2.
       01 IN2-REC PIC X(3).
       SD SW.
       01 SW-REC.
          05 SW-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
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
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "DONE"
           STOP RUN.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
              RETURN SW
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY SW-KEY
              END-RETURN
           END-PERFORM.
