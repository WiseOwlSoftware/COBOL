      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-3
      *> rules: [2002-GR-14.8.29.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR3 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSHARE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "RDSHARE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  REC-A          PIC X(10).
       01  REC-B.
           05  B1         PIC X(5).
           05  B2         PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "ABCDEFGHIJ" TO REC-A
           WRITE REC-A
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY B1
           DISPLAY B2
           DISPLAY REC-A
           CLOSE TFILE
           STOP RUN.
