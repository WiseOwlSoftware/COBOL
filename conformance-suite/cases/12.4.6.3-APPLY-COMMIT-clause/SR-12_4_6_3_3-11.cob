      *>--- conformance-case
      *> id: SR-12_4_6_3_3-11
      *> rules: [SR-12.4.6.3.3-11]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.3.3 SR11 (APPLY COMMIT clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "APCMTF"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON F1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 GLOBAL.
       01  R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO R1
           WRITE R1
           CLOSE F1
           COMMIT
           OPEN INPUT F1
           READ F1
               AT END MOVE "Y" TO WS-EOF
           END-READ
           IF WS-EOF = "N"
               DISPLAY R1
           ELSE
               DISPLAY "EMPTY"
           END-IF
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM APCMT.
