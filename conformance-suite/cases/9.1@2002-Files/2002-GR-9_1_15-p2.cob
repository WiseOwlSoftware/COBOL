      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p2
      *> rules: [2002-GR-9.1.15-p2]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:9.1.15 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.15
      *> p2: for automatic multiple-record locking the runtime system
      *> sets locks and the application releases them by an explicit
      *> UNLOCK statement; what the text leaves to the implementor,
      *> which this test does not show: B.3 item 28: 'The LOCK MODE
      *> clause ... and all of the record locking phrases ... are
      *> dependent on the capability of the processor'; item 24 says the
      *> same of SHARING. Whether FB sees status 51 or 00 is left open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-28); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> UNLOCK after the first READ: a file connector's maximum of
      *> record locks is the implementor's and need be only one
      *> (§2002:12.3.4.8.3 GR7), so the test never holds two at once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKMR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "LCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KA
               LOCK MODE IS AUTOMATIC
                   WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS WS-FA.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FA-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FA PIC XX.
       01  WS-KA PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA
           MOVE 1 TO WS-KA
           MOVE "AAAAAAAAAA" TO FA-REC
           WRITE FA-REC
           MOVE 2 TO WS-KA
           MOVE "BBBBBBBBBB" TO FA-REC
           WRITE FA-REC
           CLOSE FA
           OPEN I-O FA
           READ FA NEXT RECORD
           DISPLAY FA-REC
           UNLOCK FA
           READ FA NEXT RECORD
           DISPLAY FA-REC
           UNLOCK FA
           MOVE 1 TO WS-KA
           READ FA
           DISPLAY FA-REC
           CLOSE FA
           STOP RUN.
