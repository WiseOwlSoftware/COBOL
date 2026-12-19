      *>--- conformance-case
      *> id: SR-14_9_24_3-7
      *> rules: [SR-14.9.24.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR7 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.24.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGWIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "MRGIN1.DAT".
           SELECT IN2 ASSIGN TO "MRGIN2.DAT".
           SELECT OUTF ASSIGN TO "MRGOUT.DAT".
           SELECT SRT ASSIGN TO "MRGWRK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 IN1-REC PIC X(4).
       FD IN2.
       01 IN2-REC PIC X(4).
       FD OUTF.
       01 OUT-REC PIC X(4).
       SD SRT.
       01 SRT-REC.
          05 SRT-KEY PIC 9.
          05 SRT-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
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
           MERGE SRT ON ASCENDING KEY SRT-KEY
               USING IN1 IN2
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
              READ OUTF
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY OUT-REC
              END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
