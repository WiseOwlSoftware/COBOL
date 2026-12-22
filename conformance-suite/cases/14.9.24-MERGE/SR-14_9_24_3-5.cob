      *>--- conformance-case
      *> id: SR-14_9_24_3-5
      *> rules: [SR-14.9.24.3-5, GR-8.1.4-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR5 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "D" "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MRGIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MRGSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC         PIC X.
       FD  IN2.
       01  IN2-REC         PIC X.
       SD  SW.
       01  SW-REC.
           05 SW-KEY       PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF          PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "D" TO IN1-REC
           WRITE IN1-REC
           MOVE "B" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "C" TO IN2-REC
           WRITE IN2-REC
           MOVE "A" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW ON ASCENDING KEY SW-KEY
               COLLATING SEQUENCE IS REV-ALPHA
               USING IN1 IN2
               OUTPUT PROCEDURE IS SHOW-PARA
           STOP RUN.
       SHOW-PARA.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SW
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY SW-KEY
               END-RETURN
           END-PERFORM.
