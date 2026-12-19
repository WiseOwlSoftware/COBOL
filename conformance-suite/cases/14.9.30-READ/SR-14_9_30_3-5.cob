      *>--- conformance-case
      *> id: SR-14_9_30_3-5
      *> rules: [SR-14.9.30.3-5]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.30.3 SR5 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDCOMMIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON TFILE.
       DATA DIVISION.
       FILE SECTION.
       FD TFILE.
       01 TREC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT TFILE
           MOVE "ALPHA" TO TREC
           WRITE TREC
           MOVE "GAMMA" TO TREC
           WRITE TREC
           COMMIT
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY TREC
           READ TFILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY TREC
           READ TFILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY WS-EOF
           COMMIT
           CLOSE TFILE
           STOP RUN.
