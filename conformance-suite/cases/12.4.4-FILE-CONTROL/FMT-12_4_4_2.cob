      *>--- conformance-case
      *> id: FMT-12_4_4_2
      *> rules: [FMT-12.4.4.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.4.2 (FILE-CONTROL paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:12.4.4.1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCTEST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A-FILE ASSIGN TO "FCA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B-FILE ASSIGN TO "FCB.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  A-FILE.
       01  A-REC PIC X(3).
       FD  B-FILE.
       01  B-REC PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT A-FILE B-FILE
           MOVE "AAA" TO A-REC
           MOVE "BBB" TO B-REC
           WRITE A-REC
           WRITE B-REC
           CLOSE A-FILE B-FILE
           OPEN INPUT A-FILE B-FILE
           READ A-FILE
               AT END DISPLAY "EOF-A"
               NOT AT END DISPLAY A-REC
           END-READ
           READ B-FILE
               AT END DISPLAY "EOF-B"
               NOT AT END DISPLAY B-REC
           END-READ
           CLOSE A-FILE B-FILE
           STOP RUN.
