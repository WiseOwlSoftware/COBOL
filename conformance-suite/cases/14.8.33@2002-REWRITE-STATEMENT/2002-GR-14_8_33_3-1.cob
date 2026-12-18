      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-1
      *> rules: [2002-GR-14.8.33.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR1 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REWR01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "REWR01DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAAAAAAAAA" TO F1-REC
           WRITE F1-REC
           MOVE "BBBBBBBBBB" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1
           MOVE "CCCCCCCCCC" TO F1-REC
           REWRITE F1-REC
           READ F1
           MOVE "DDDDDDDDDD" TO WS-REC
           REWRITE FILE F1 FROM WS-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY F1-REC
           READ F1
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
