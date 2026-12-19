      *>--- conformance-case
      *> id: 2002-GR-9_1_12_8-1
      *> rules: [2002-GR-9.1.12.8-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.8 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> 9.1.12.8: status 61 exists when an OPEN conflicts with another
      *> file connector's sharing mode; B.3 item 24 leaves sharing to
      *> the processor; what the text leaves to the implementor, which
      *> this test does not show: B.3 24: 'The SHARING clause in the
      *> file control entry and the SHARING phrase on the OPEN statement
      *> are dependent on the capabilities of the processor.' Whether
      *> sharing conflicts are detected and 61 is returned is left open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-24); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHR61.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A-FILE ASSIGN TO "SHRTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  A-FILE.
       01  A-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  A-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT A-FILE
           MOVE "RECORD0001" TO A-REC
           WRITE A-REC
           CLOSE A-FILE
           OPEN INPUT A-FILE
           DISPLAY "OPEN " A-STAT
           READ A-FILE
           DISPLAY "READ " A-STAT " " A-REC
           CLOSE A-FILE
           STOP RUN.
