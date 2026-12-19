      *>--- conformance-case
      *> id: SR-14_9_24_3-12
      *> rules: [SR-14.9.24.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR12 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUTF ASSIGN TO "MRGOUT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGWRK".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(10).
       FD IN2.
       01 IN2-REC PIC X(10).
       FD OUTF.
       01 OUT-REC.
          05 OUT-KEY PIC X(2).
          05 OUT-DATA PIC X(8).
       SD SW.
       01 SW-REC.
          05 SW-KEY PIC X(2).
          05 SW-DATA PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       01 WS-CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A1FIRST" TO IN1-REC
           WRITE IN1-REC
           MOVE "C3THIRD" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B2SECOND" TO IN2-REC
           WRITE IN2-REC
           MOVE "D4FOURTH" TO IN2-REC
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
                    ADD 1 TO WS-CNT
                    DISPLAY OUT-KEY " " FUNCTION TRIM(OUT-DATA)
              END-READ
           END-PERFORM
           CLOSE OUTF
           DISPLAY "COUNT " WS-CNT
           STOP RUN.
