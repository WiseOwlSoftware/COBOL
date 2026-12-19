      *>--- conformance-case
      *> id: SR-14_9_24_3-6
      *> rules: [SR-14.9.24.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR6 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT-SEQ FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(4).
       FD IN2.
       01 IN2-REC PIC X(4).
       SD SW.
       01 SW-REC.
          05 SW-KEY PIC 9.
          05 SW-TXT PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-LOGIC SECTION.
       M1.
           OPEN OUTPUT IN1
           MOVE "1AAA" TO IN1-REC
           WRITE IN1-REC
           MOVE "3CCC" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "2BBB" TO IN2-REC
           WRITE IN2-REC
           MOVE "4DDD" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW ON ASCENDING KEY SW-KEY
               COLLATING SEQUENCE FOR NATIONAL IS NAT-SEQ
               USING IN1 IN2
               OUTPUT PROCEDURE IS SHOW-IT
           STOP RUN.
       SHOW-IT SECTION.
       S1.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SW
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SW-REC
               END-RETURN
           END-PERFORM.
