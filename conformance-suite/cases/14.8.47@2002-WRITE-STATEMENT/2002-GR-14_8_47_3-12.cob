      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-12
      *> rules: [2002-GR-14.8.47.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR12 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: When a 10-byte record-name-1 is written to a 20-byte
      *> fixed-length file, must bytes 11-20 hold anything (spaces,
      *> prior content)? Or can no program observe them in a defined
      *> way? Placed from the audit's draft, its confirmation UNDECIDED
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRGR12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "WRGR12.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 20 CHARACTERS.
       01  SHORT-REC PIC X(10).
       01  LONG-REC  PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJ" TO SHORT-REC
           WRITE SHORT-REC
           MOVE "KLMNOPQRSTUVWXYZ0123" TO LONG-REC
           WRITE LONG-REC
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL WS-EOF = "Y"
              READ F1
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END
                    ADD 1 TO WS-CNT
                    DISPLAY LONG-REC(1:10)
              END-READ
           END-PERFORM
           CLOSE F1
           DISPLAY WS-CNT
           STOP RUN.
