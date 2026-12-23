      *>--- conformance-case
      *> id: GR-14_9_24_4-2
      *> rules: [GR-14.9.24.4-2, GR-9.1.20-p1, SR-9.1.20-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.4 GR2 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGPAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MW ASSIGN TO "MRGWK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(5).
       FD IN2.
       01 IN2-REC PIC X(5).
       SD MW.
       01 MW-REC.
          05 MW-KEY PIC X(3).
          05 MW-REST PIC X(7).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "AAA11" TO IN1-REC
           WRITE IN1-REC
           MOVE "CCC33" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "BBB22" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE MW ON ASCENDING KEY MW-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN MW
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "[" MW-REC "]"
                       IF MW-REST(3:5) = SPACES
                           DISPLAY "PADDED"
                       ELSE
                           DISPLAY "NOT PADDED"
                       END-IF
               END-RETURN
           END-PERFORM.
