      *>--- conformance-case
      *> id: GR-14_9_27_4-22
      *> rules: [GR-14.9.27.4-22, DOC-A.4.7-6, SR-8.10-T3.2]
      *> accept: {from: 2023}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.4 GR22 (OPEN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.27.4 GR22) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "SHRTST2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT-A.
           SELECT FILE-B ASSIGN TO "SHRTST2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A.
       01  REC-A PIC X(10).
       FD  FILE-B.
       01  REC-B PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT-A PIC XX.
       01  WS-STAT-B PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT SHARING WITH NO OTHER FILE-A
           MOVE "SHARED-REC" TO REC-A
           WRITE REC-A
           CLOSE FILE-A
           OPEN INPUT SHARING WITH READ ONLY FILE-A
           DISPLAY "OPEN-A " WS-STAT-A
           OPEN INPUT SHARING WITH READ ONLY FILE-B
           DISPLAY "OPEN-B " WS-STAT-B
           READ FILE-A
           READ FILE-B
           DISPLAY REC-A
           DISPLAY REC-B
           CLOSE FILE-A
           CLOSE FILE-B
           STOP RUN.
