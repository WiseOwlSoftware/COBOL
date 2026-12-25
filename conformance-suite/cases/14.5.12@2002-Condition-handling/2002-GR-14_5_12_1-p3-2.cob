      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1-p3-2
      *> rules: [2002-GR-14.5.12.1-p3, 2014-GR-14.6.12.1-p3,
      *>    2014-GR-14.6.12.1.5-T14.34, 2002-GR-14.5.12.1.5-T14.24,
      *>    2002-GR-14.5.12.1-p2, 2014-GR-14.6.12.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1 p3 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "IOEN.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       01  WS-X PIC X(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY WS-ST
           MOVE FUNCTION EXCEPTION-STATUS TO WS-X
           DISPLAY WS-X
           CLOSE F
           STOP RUN.
