      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_7_1
      *> rules: [2002-FMT-12.3.4.7.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.7.1 (FILE STATUS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: FILE
      *> STATUS IS data-name-1; GR1: data-name-1 is updated to contain
      *> the value of the I-O status for the file connector when that
      *> status is updated by an input-output statement; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FSTAT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX VALUE "99".
       PROCEDURE DIVISION.
           DISPLAY "BEFORE " WS-FS
           OPEN OUTPUT F
           DISPLAY "OPEN " WS-FS
           MOVE "ABCDEFGHIJ" TO F-REC
           WRITE F-REC
           DISPLAY "WRITE " WS-FS
           CLOSE F
           DISPLAY "CLOSE " WS-FS
           CLOSE F
           DISPLAY "RECLOSE " WS-FS
           STOP RUN.
