      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-2
      *> rules: [2002-GR-13.16.41.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR2 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: The implicit or explicit RECORD clause specifies
      *> the size of records in the record area. … The implementor shall
      *> specify the calculations … for records on the storage medium;
      *> what the text leaves to the implementor, which this test does
      *> not show: "The size of records on physical storage media may be
      *> different due to control information required by the operating
      *> environment": the size on the medium is the implementor's; only
      *> the record-area size (8) is portable (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.1-114); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSZ2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECSZDT2"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD CONTAINS 8 CHARACTERS.
       01  F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(8) VALUE SPACES.
       01  WS-LEN PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "ABCDEFGH" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F INTO WS-REC
           MOVE FUNCTION LENGTH(F-REC) TO WS-LEN
           DISPLAY WS-REC
           DISPLAY WS-LEN
           CLOSE F
           STOP RUN.
