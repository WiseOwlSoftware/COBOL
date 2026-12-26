      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-1
      *> rules: [2002-GR-14.8.33.3-1, 2014-GR-14.9.33.3-1,
      *>    2002-GR-14.8.33.3-4, 2014-GR-14.9.33.3-4, GR-14.9.35.4-5]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR1 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: GR1:
      *> the rewrite file connector is the file connector referenced by
      *> file-name-1 or the file-name associated with record-name-1. One
      *> file cannot show which connector is chosen; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REWR01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "REWR01A"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "REWR01B"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       FD  F2.
       01  F2-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAAAAAAAAA" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN OUTPUT F2
           MOVE "1111111111" TO F2-REC
           WRITE F2-REC
           CLOSE F2
           OPEN I-O F1
           OPEN I-O F2
           READ F2
           READ F1
           MOVE "CCCCCCCCCC" TO F2-REC
           REWRITE F2-REC
           MOVE "DDDDDDDDDD" TO WS-REC
           REWRITE FILE F1 FROM WS-REC
           CLOSE F1
           CLOSE F2
           OPEN INPUT F1
           READ F1
           DISPLAY F1-REC
           CLOSE F1
           OPEN INPUT F2
           READ F2
           DISPLAY F2-REC
           CLOSE F2
           STOP RUN.
