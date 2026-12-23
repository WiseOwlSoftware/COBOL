      *>--- conformance-case
      *> id: GR-14_9_27_4-5
      *> rules: [GR-14.9.27.4-5, 2014-GR-14.9.26.3-3, GR-14.9.27.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.4 GR5 (OPEN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "EXTF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT EXT-FILE
           MOVE "ALPHAREC01" TO EXT-REC
           WRITE EXT-REC
           MOVE "BETAREC002" TO EXT-REC
           WRITE EXT-REC
           CLOSE EXT-FILE
           OPEN INPUT EXT-FILE
           READ EXT-FILE
           DISPLAY "MAIN:" EXT-REC
           CALL "SUBP"
           READ EXT-FILE
           CALL "SUBP"
           CLOSE EXT-FILE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "EXTF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "SUB:" EXT-REC
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
