      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p8
      *> rules: [2002-GR-9.1.14-p8]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24]
      *> source-format: fixed
      *>---
      *> §2002:9.1.14 p8 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.14
      *> p8: The setting of a file lock is part of the atomic operation
      *> of an I-O statement. 9.1.14 GR1: sharing with no other ... open
      *> through other file connectors ... unsuccessful; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 24: SHARING clause and SHARING phrase 'are dependent on
      *> the capabilities of the processor'; 9.1.14 p4 'implementor
      *> shall specify which devices allow concurrent access'. A second
      *> connector's status 61 is not portable (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-24); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKATOM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "LOCKTST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FSA.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FA-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FSA PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA
           MOVE "ABCDEFGHIJ" TO FA-REC
           WRITE FA-REC
           CLOSE FA
           OPEN INPUT SHARING WITH NO OTHER FA
           READ FA
           DISPLAY "READ " WS-FSA " " FA-REC
           CLOSE FA
           STOP RUN.
