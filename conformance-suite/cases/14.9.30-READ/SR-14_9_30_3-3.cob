      *>--- conformance-case
      *> id: SR-14_9_30_3-3
      *> rules: [SR-14.9.30.3-3, 2014-FMT-14.9.47.1,
      *>    2014-SR-14.9.29.2-3, SR-8.10-T2.10, 2014-SR-8.10-T1.29]
      *> accept: {from: 2014}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.3 SR3 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "RDLOCKF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "REC1" TO TREC
           WRITE TREC
           MOVE "REC2" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE IGNORING LOCK
               AT END DISPLAY "EOF1"
               NOT AT END DISPLAY TREC
           END-READ
           READ TFILE WITH NO LOCK
               AT END DISPLAY "EOF2"
               NOT AT END DISPLAY TREC
           END-READ
           READ TFILE IGNORING LOCK
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY TREC
           END-READ
           CLOSE TFILE
           STOP RUN.
