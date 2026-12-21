      *>--- conformance-case
      *> id: GR-14_9_24_4-3
      *> rules: [GR-14.9.24.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.4 GR3 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MF ASSIGN TO "MRGWK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(3).
       FD IN2.
       01 IN2-REC PIC X(3).
       SD MF.
       01 MF-REC.
          05 MK1 PIC X.
          05 MK2 PIC 9.
          05 MK3 PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A3Q" TO IN1-REC
           WRITE IN1-REC
           MOVE "A1M" TO IN1-REC
           WRITE IN1-REC
           MOVE "B2K" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "A3R" TO IN2-REC
           WRITE IN2-REC
           MOVE "A1N" TO IN2-REC
           WRITE IN2-REC
           MOVE "B2L" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE MF ON ASCENDING KEY MK1
                    ON DESCENDING KEY MK2 MK3
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
              RETURN MF
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY MF-REC
              END-RETURN
           END-PERFORM.
