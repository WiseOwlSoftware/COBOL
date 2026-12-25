      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1-p3
      *> rules: [2002-GR-14.5.12.1-p3, 2014-GR-14.6.12.1-p3,
      *>    GR-14.9.30.4-24]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1 p3 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "IOSTAT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY WS-ST
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO EC"
           ELSE
               DISPLAY "EC RAISED"
           END-IF
           CLOSE F
           STOP RUN.
