      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p7
      *> rules: [2002-GR-9.1.14-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p7 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULTIPATH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "SHAREDAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT-A.
           SELECT FILE-B ASSIGN TO "SHAREDAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A.
       01  REC-A PIC X(5).
       FD  FILE-B.
       01  REC-B PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT-A PIC XX.
       01  WS-STAT-B PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A
           MOVE "ALPHA" TO REC-A
           WRITE REC-A
           MOVE "BRAVO" TO REC-A
           WRITE REC-A
           CLOSE FILE-A
           OPEN INPUT SHARING WITH READ ONLY FILE-A
           OPEN INPUT SHARING WITH READ ONLY FILE-B
           READ FILE-A
           DISPLAY "A1 " REC-A
           READ FILE-B
           DISPLAY "B1 " REC-B
           READ FILE-A
           DISPLAY "A2 " REC-A
           CLOSE FILE-A
           CLOSE FILE-B
           STOP RUN.
