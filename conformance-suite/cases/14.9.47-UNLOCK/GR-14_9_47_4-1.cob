      *>--- conformance-case
      *> id: GR-14_9_47_4-1
      *> rules: [GR-14.9.47.4-1, GR-9.1.13.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.47.4 GR1 (UNLOCK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLKTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "UNLKDATA"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "RECORD-ONE" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1 WITH LOCK
               AT END DISPLAY "UNEXPECTED EOF"
           END-READ
           DISPLAY "READ " WS-FS " " F1-REC
           UNLOCK F1
           DISPLAY "UNLOCK WITH LOCK " WS-FS
           UNLOCK F1 RECORDS
           DISPLAY "UNLOCK NO LOCK " WS-FS
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
