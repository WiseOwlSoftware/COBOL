      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p2
      *> rules: [2002-GR-9.1.14-p2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24]
      *> source-format: fixed
      *>---
      *> §2002:9.1.14 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: The
      *> SHARING phrase on an OPEN statement overrides the SHARING
      *> clause in the file control entry for establishing the sharing
      *> mode; what the text leaves to the implementor, which this test
      *> does not show: B.3: 'The SHARING clause in the file control
      *> entry and the SHARING phrase on the OPEN statement are
      *> dependent on the capabilities of the processor'; 9.1.14 p4 lets
      *> the implementor say which devices allow concurrent access.
      *> Whether OPEN2 succeeds is open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-24); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF1 ASSIGN TO "SHRTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS WS-ST1.
       DATA DIVISION.
       FILE SECTION.
       FD  SF1.
       01  SF1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF1
           MOVE "ABCDEFGHIJ" TO SF1-REC
           WRITE SF1-REC
           CLOSE SF1
           OPEN INPUT SHARING WITH READ ONLY SF1
           CLOSE SF1
           DISPLAY "SHARING ACCEPTED"
           STOP RUN.
