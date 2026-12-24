      *>--- conformance-case
      *> id: 2002-GR-12_3_4_8_3-2
      *> rules: [2002-GR-12.3.4.8.3-2]
      *> accept: [2002]
      *> requires: [2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.8.3 GR2 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text require or let a conforming
      *> processor support record locking, and what single-run-unit
      *> output differs when locks have no effect versus when they do?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKMD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "LOCKMDF"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "ALPHA" TO TREC
           WRITE TREC
           MOVE "BETA" TO TREC
           WRITE TREC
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
           DISPLAY "EOF=" WS-EOF
           CLOSE TFILE
           STOP RUN.
