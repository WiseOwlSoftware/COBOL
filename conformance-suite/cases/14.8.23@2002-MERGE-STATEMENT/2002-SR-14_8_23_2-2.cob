      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-2
      *> rules: [2002-SR-14.8.23.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.2 SR2 (MERGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR2:
      *> 'File-name-1 shall be described in a sort-merge file
      *> description entry'. SW is an SD, so the MERGE is valid, but
      *> DISPLAY SW-KEY shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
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
       01  IN1-REC PIC 9(3).
       FD  IN2.
       01  IN2-REC PIC 9(3).
       SD  SW.
       01  SW-REC.
           05  SW-KEY PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-ED PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE 1 TO IN1-REC
           WRITE IN1-REC
           MOVE 3 TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE 2 TO IN2-REC
           WRITE IN2-REC
           MOVE 4 TO IN2-REC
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
                   NOT AT END
                       MOVE SW-KEY TO WS-ED
                       DISPLAY WS-ED
               END-RETURN
           END-PERFORM.
