      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-13
      *> rules: [2002-GR-14.8.29.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR13 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: RF is a 2002 reserved word (report footing), so
      *> SELECT RF/FD RF is not valid. GR13: record read longer than
      *> maximum is truncated; READ successful; record length conflict
      *> status; what the text leaves to the implementor, which this
      *> test does not show: Which fixed file attributes (here maximum
      *> record size 20 vs 10) OPEN validates is left to the
      *> implementor. OPEN INPUT may fail with I-O status 39 instead of
      *> the READ giving 04. Draft keeps the RECORD clauses identical;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WFILE ASSIGN TO "RLENF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-WFS.
           SELECT RFILE ASSIGN TO "RLENF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-RFS.
       DATA DIVISION.
       FILE SECTION.
       FD  WFILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS.
       01  WREC5 PIC X(5).
       01  WREC20 PIC X(20).
       FD  RFILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS.
       01  RREC10 PIC X(10).
       01  RREC20 PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-WFS PIC XX VALUE SPACES.
       01  WS-RFS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WFILE
           MOVE "ABCDE" TO WREC5
           WRITE WREC5
           CLOSE WFILE
           OPEN INPUT RFILE
           READ RFILE
           DISPLAY WS-RFS " " RREC10(1:5)
           CLOSE RFILE
           STOP RUN.
