      *>--- conformance-case
      *> id: 2002-GR-9_1_14-1
      *> rules: [2002-GR-9.1.14-1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24]
      *> source-format: fixed
      *>---
      *> §2002:9.1.14 GR1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.14
      *> GR1: "Associating this file connector with the physical file
      *> will be unsuccessful if the physical file is currently open
      *> through other file connectors."; what the text leaves to the
      *> implementor, which this test does not show: B.3 item 24: "The
      *> SHARING clause in the file control entry and the SHARING phrase
      *> on the OPEN statement are dependent on the capabilities of the
      *> processor"; 9.1.14 p4 leaves which devices allow concurrent
      *> access to the implementor (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-24); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRNO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS WS-ST1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F1
           IF WS-ST1(1:1) = "0"
               DISPLAY "OPEN1 OK"
           ELSE
               DISPLAY "OPEN1 FAILED"
           END-IF
           MOVE "ABCDEFGHIJ" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY R1
           END-READ
           CLOSE F1
           STOP RUN.
