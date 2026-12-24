      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_12_1
      *> rules: [2002-FMT-12.3.4.12.1]
      *> accept: [2002]
      *> requires: [2002-B.3-26]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.12.1 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: RECORD KEY IS record-key-name-1 SOURCE IS
      *> {data-name-2}...; GR2: record key is the concatenation of all
      *> occurrences of data-name-2 in the order specified; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 item 26: "The capability of specifying the SOURCE phrase of
      *> the RECORD KEY clause is dependent on an operating environment
      *> that supports this capability." Whether the SOURCE form is
      *> supported at all is left open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-26); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITKY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "SPLITKEY"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FULLKEY SOURCE IS REC-B REC-A.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  IDX-REC.
           05 REC-A      PIC X(3).
           05 REC-B      PIC X(3).
           05 REC-D      PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXF
           MOVE "AAA" TO REC-A
           MOVE "BBB" TO REC-B
           MOVE "SECOND" TO REC-D
           WRITE IDX-REC
               INVALID KEY DISPLAY "BAD WRITE 1"
           END-WRITE
           MOVE "ZZZ" TO REC-A
           MOVE "AAA" TO REC-B
           MOVE "FIRST" TO REC-D
           WRITE IDX-REC
               INVALID KEY DISPLAY "BAD WRITE 2"
           END-WRITE
           MOVE "AAA" TO REC-A
           MOVE "BBB" TO REC-B
           MOVE "DUP" TO REC-D
           WRITE IDX-REC
               INVALID KEY DISPLAY "DUPLICATE"
               NOT INVALID KEY DISPLAY "NO DUPLICATE"
           END-WRITE
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "BBB" TO REC-B
           MOVE "AAA" TO REC-A
           MOVE SPACES TO REC-D
           READ IDXF KEY IS FULLKEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY REC-D
           END-READ
           MOVE "AAA" TO REC-B
           MOVE "ZZZ" TO REC-A
           MOVE SPACES TO REC-D
           READ IDXF KEY IS FULLKEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY REC-D
           END-READ
           CLOSE IDXF
           STOP RUN.
