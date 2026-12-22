      *>--- conformance-case
      *> id: 2002-DOC-B_1-10
      *> rules: [2002-DOC-B.1-10, 2014-DOC-A.1-10]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.1 (ASSIGN clause, USING phrase (meaning and rules for
      *> operands; consistency rules)). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Its expected outcome
      *> rests on the implementor's determination DOC-A.1-10 (the
      *> content of the ASSIGN USING item names the file; a blank
      *> content is status 31 at OPEN), not on the rule alone. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASGUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN USING WS-NAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(20) VALUE SPACES.
       01  WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           DISPLAY "BLANK " WS-ST
           MOVE "ASGUSE.DAT" TO WS-NAME
           OPEN OUTPUT F
           DISPLAY "OPENA " WS-ST
           MOVE "HELLO" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           DISPLAY "OPENB " WS-ST
           READ F
           DISPLAY "READ " F-REC
           CLOSE F
           STOP RUN.
