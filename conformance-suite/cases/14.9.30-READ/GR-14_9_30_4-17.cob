      *>--- conformance-case
      *> id: GR-14_9_30_4-17
      *> rules: [GR-14.9.30.4-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.30.4 GR17 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RDTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO F1-REC
           WRITE F1-REC
           MOVE "BRAVO" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF1"
               NOT AT END DISPLAY "NAE " F1-REC
           END-READ
           READ F1
               AT END DISPLAY "EOF2"
           END-READ
           DISPLAY "AFT " F1-REC
           READ F1
               AT END DISPLAY "EOF3"
           END-READ
           CLOSE F1
           STOP RUN.
