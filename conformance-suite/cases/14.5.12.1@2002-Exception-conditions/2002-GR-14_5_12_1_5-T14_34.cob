      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_34
      *> rules: [2002-GR-14.5.12.1.5-T14.34]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 34 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 14 row 34: EC-I-O-RECORD-OPERATION | NF
      *> | I-O status "5x"; the test can only reach a 5x status through
      *> a record-lock conflict between two connectors; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 28: "The LOCK MODE clause ... and all of the record
      *> locking phrases ... are dependent on the capability of the
      *> processor"; item 24 makes SHARING the same. Whether READ F2
      *> meets a lock (status 5x) is open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-RECORD-OPERATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECREC5X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "RECORD-ONE" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "S1=" S1
           DISPLAY "R1=" R1
           CLOSE F1
           DISPLAY "CONTINUED"
           STOP RUN.
