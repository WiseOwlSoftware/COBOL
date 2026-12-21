      *>--- conformance-case
      *> id: GR-14_9_24_4-13
      *> rules: [GR-14.9.24.4-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.4 GR13 (MERGE statement). An output test: the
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
           SELECT OUTF ASSIGN TO "MRGOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MWORK ASSIGN TO "MRGWRK.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1 RECORD CONTAINS 5 CHARACTERS.
       01  IN1-REC PIC X(5).
       FD  IN2 RECORD CONTAINS 5 CHARACTERS.
       01  IN2-REC PIC X(5).
       FD  OUTF RECORD CONTAINS 10 CHARACTERS.
       01  OUT-REC PIC X(10).
       SD  MWORK RECORD CONTAINS 5 CHARACTERS.
       01  M-REC.
           05 M-KEY PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "AAAAA" TO IN1-REC
           WRITE IN1-REC
           MOVE "CCCCC" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "BBBBB" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE MWORK ON ASCENDING KEY M-KEY
               USING IN1 IN2
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUTF
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF OUT-REC (6:5) = SPACES
                           DISPLAY OUT-REC (1:5) " PAD=SPACES"
                       ELSE
                           DISPLAY OUT-REC (1:5) " PAD=OTHER"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
