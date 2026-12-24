      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-17
      *> rules: [2002-GR-14.8.29.3-17]
      *> accept: [2002]
      *> requires: [2002-B.3-25]
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.3 GR17 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR17: if PREVIOUS is specified the file shall be a
      *> single reel/unit mass storage file; GR18d: PREVIOUS selects the
      *> record less than the file position indicator; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 25: 'The PREVIOUS phrase of the READ statement ... are
      *> dependent on the capability of the operating environment to
      *> access records in a reverse order.' Whether READ PREVIOUS can
      *> work at all is left to the processor (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-25); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDPREV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RDPREVF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           MOVE 1 TO WS-KEY
           MOVE "AAAAA" TO RREC
           WRITE RREC
           MOVE 2 TO WS-KEY
           MOVE "BBBBB" TO RREC
           WRITE RREC
           MOVE 3 TO WS-KEY
           MOVE "CCCCC" TO RREC
           WRITE RREC
           CLOSE RFILE
           OPEN INPUT RFILE
           READ RFILE NEXT
           DISPLAY RREC
           READ RFILE NEXT
           DISPLAY RREC
           READ RFILE PREVIOUS
           END-READ
           DISPLAY "PREVIOUS ACCEPTED"
           CLOSE RFILE
           STOP RUN.
