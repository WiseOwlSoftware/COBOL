      *>--- conformance-case
      *> id: GR-13_18_43_4-10
      *> rules: [GR-13.18.43.4-10, 2014-GR-13.18.43.3-10,
      *>    FMT-13.18.43.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR10 (RECORD clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECMAX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "RECMAXF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD IS VARYING IN SIZE FROM 1
               DEPENDING ON WS-LEN.
       01  REC-A PIC X(10).
       01  REC-B PIC X(25).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99 VALUE 0.
       01  WS-FS  PIC XX.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "ABCDEFGHIJKLMNOPQRSTUVWXY" TO REC-B
           MOVE 25 TO WS-LEN
           WRITE REC-B
           MOVE "HELLO" TO REC-A
           MOVE 5 TO WS-LEN
           WRITE REC-A
           CLOSE VFILE
           OPEN INPUT VFILE
           MOVE 0 TO WS-LEN
           READ VFILE
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY REC-B
           MOVE 0 TO WS-LEN
           READ VFILE
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY REC-A(1:5)
           CLOSE VFILE
           STOP RUN.
