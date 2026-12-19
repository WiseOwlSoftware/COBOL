      *>--- conformance-case
      *> id: SR-12_4_5_2-1
      *> rules: [SR-12.4.5.2-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.2 SR1 (File control entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "FCORDER.DAT"
               FILE STATUS IS WS-STAT
               ACCESS MODE IS SEQUENTIAL
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD TFILE.
       01 TREC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT TFILE
           DISPLAY "OPEN " WS-STAT
           MOVE "ALPHA" TO TREC
           WRITE TREC
           MOVE "BRAVO" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY TREC
           READ TFILE
           DISPLAY TREC
           READ TFILE
               AT END DISPLAY "END " WS-STAT
           END-READ
           CLOSE TFILE
           STOP RUN.
