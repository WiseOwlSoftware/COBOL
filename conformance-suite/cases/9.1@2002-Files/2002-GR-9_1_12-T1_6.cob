      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_6
      *> rules: [2002-GR-9.1.12-T1.6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 Table 1 row 6 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> 9.1.14 GR1: with sharing with no other, later requests to open
      *> the physical file through other file connectors before this one
      *> is closed will be unsuccessful; what the text leaves to the
      *> implementor, which this test does not show: B.3 item 24:
      *> SHARING phrase on OPEN 'dependent on the capabilities of the
      *> processor'. 9.1.14 p4: implementor specifies which devices
      *> allow concurrent access. Whether OPEN of F2 is refused with 6x
      *> is open (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-24); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRW.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJ" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT SHARING WITH NO OTHER F1
           READ F1
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY R1
           END-READ
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
