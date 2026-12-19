      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-8
      *> rules: [2002-SR-14.8.23.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR8 (MERGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR5b: with no COLLATING SEQUENCE phrase, alphanumeric keys
      *> compare by the program collating sequence; the test sets none,
      *> so the order of SW-KEY values rests on the native one; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTHRU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-ALPHA.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MTIN1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN2 ASSIGN TO "MTIN2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "MTSW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC XX.
       FD  IN2.
       01  IN2-REC PIC XX.
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC XX.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "A1" TO IN1-REC
           WRITE IN1-REC
           MOVE "C1" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "B2" TO IN2-REC
           WRITE IN2-REC
           MOVE "D2" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS P-START THRU P-END
           DISPLAY "AFTER"
           STOP RUN.
       P-START.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SW
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SW-KEY
               END-RETURN
           END-PERFORM.
       P-MID.
           DISPLAY "MID".
       P-END.
           DISPLAY "END".
