      *>--- conformance-case
      *> id: FMT-14_9_24_2
      *> rules: [FMT-14.9.24.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.2 (MERGE statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MW ASSIGN TO "MRGWRK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(2).
       FD IN2.
       01 IN2-REC PIC X(2).
       SD MW.
       01 MW-REC.
          05 MW-KEY PIC X.
          05 MW-SRC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M1.
           OPEN OUTPUT IN1
           WRITE IN1-REC FROM "1A"
           WRITE IN1-REC FROM "3A"
           WRITE IN1-REC FROM "5A"
           CLOSE IN1
           OPEN OUTPUT IN2
           WRITE IN2-REC FROM "2B"
           WRITE IN2-REC FROM "4B"
           WRITE IN2-REC FROM "6B"
           CLOSE IN2
           MERGE MW ON ASCENDING KEY MW-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       OUT-PROC SECTION.
       O1.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN MW
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY MW-REC
               END-RETURN
           END-PERFORM.
