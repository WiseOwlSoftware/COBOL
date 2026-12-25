      *>--- conformance-case
      *> id: SR-14_9_24_3-1
      *> rules: [SR-14.9.24.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR1: "A MERGE statement may appear anywhere in the
      *> procedure division except in imperative-statement-1 of an
      *> exception-checking PERFORM statement", in the procedures of a file
      *> SORT or another MERGE, or in a declarative procedure. M1 stands in
      *> an IF statement of the main procedure, M2 in the WHEN phrase of an
      *> exception-checking PERFORM statement, which is not its
      *> imperative-statement-1. M3 stands in the body of an in-line
      *> PERFORM statement that is not an exception-checking one.
      *> Fails if the compiler refuses a MERGE statement in one of them, or
      *> runs it there without returning the four records in key order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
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
           IF WS-EOF = "N"
               DISPLAY "M1"
               MERGE SW ON ASCENDING KEY SW-KEY
                   USING IN1 IN2
                   OUTPUT PROCEDURE IS OUT-PROC
           END-IF
           MOVE "N" TO WS-EOF
           PERFORM
               RAISE EXCEPTION EC-USER-M

           WHEN EC-USER-M
               DISPLAY "M2"
               MERGE SW ON ASCENDING KEY SW-KEY
                   USING IN1 IN2
                   OUTPUT PROCEDURE IS OUT-PROC
           END-PERFORM
           MOVE "N" TO WS-EOF
           PERFORM 1 TIMES
               DISPLAY "M3"
               MERGE SW ON ASCENDING KEY SW-KEY
                   USING IN1 IN2
                   OUTPUT PROCEDURE IS OUT-PROC
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
              RETURN SW
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY SW-KEY
              END-RETURN
           END-PERFORM.
