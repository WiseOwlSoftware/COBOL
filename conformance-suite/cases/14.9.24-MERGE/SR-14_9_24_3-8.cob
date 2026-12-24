      *>--- conformance-case
      *> id: SR-14_9_24_3-8
      *> rules: [SR-14.9.24.3-8, 2014-SR-14.9.23.2-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR8: "The words THROUGH and THRU are equivalent."
      *> The output procedure's RETURN loop is in the second of the three
      *> paragraphs.
      *> Fails if either word is refused, or if either range ends before its
      *> last paragraph (no records, no END).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTHRU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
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
           CLOSE IN2
           DISPLAY "M1"
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-START THRU OUT-END
           DISPLAY "M2"
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-START THROUGH OUT-END
           STOP RUN.
       OUT-START.
           MOVE "N" TO WS-EOF.
       OUT-LOOP.
           PERFORM UNTIL WS-EOF = "Y"
              RETURN SW
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY SW-KEY
              END-RETURN
           END-PERFORM.
       OUT-END.
           DISPLAY "END".
