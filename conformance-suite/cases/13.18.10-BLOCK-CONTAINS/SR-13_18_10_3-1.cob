      *>--- conformance-case
      *> id: SR-13_18_10_3-1
      *> rules: [SR-13.18.10.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.10.3 SR1 (BLOCK CONTAINS clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKCTN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BLK-FILE ASSIGN TO "BLKTEST"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  BLK-FILE
           BLOCK CONTAINS 1 TO 10 RECORDS.
       01  BLK-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT BLK-FILE
           MOVE "REC1" TO BLK-REC
           WRITE BLK-REC
           MOVE "REC2" TO BLK-REC
           WRITE BLK-REC
           CLOSE BLK-FILE
           OPEN INPUT BLK-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ BLK-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY BLK-REC
               END-READ
           END-PERFORM
           CLOSE BLK-FILE
           DISPLAY "DONE"
           STOP RUN.
