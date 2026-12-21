      *>--- conformance-case
      *> id: SR-14_9_30_3-8
      *> rules: [SR-14.9.30.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.30.3 SR8 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDNEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RDNEXT.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "AAAAA" TO F1-REC
           WRITE F1-REC
           MOVE "BBBBB" TO F1-REC
           WRITE F1-REC
           MOVE "CCCCC" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F1-REC
           END-READ
           READ F1
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F1-REC
           END-READ
           READ F1 NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F1-REC
           END-READ
           READ F1
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F1-REC
           END-READ
           CLOSE F1
           STOP RUN.
