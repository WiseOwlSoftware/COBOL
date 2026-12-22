      *>--- conformance-case
      *> id: 2002-GR-12_3_4_7_3-1
      *> rules: [2002-GR-12.3.4.7.3-1, 2014-GR-12.4.4.7.3-1,
      *>    2014-SR-12.4.4.7.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.7.3 GR1 (FILE STATUS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "XX".
       PROCEDURE DIVISION.
           DISPLAY WS-STAT
           OPEN OUTPUT F1
           DISPLAY WS-STAT
           MOVE "ABC" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           MOVE "XX" TO WS-STAT
           OPEN INPUT F1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY WS-STAT
           READ F1 AT END CONTINUE END-READ
           DISPLAY WS-STAT
           CLOSE F1
           DISPLAY WS-STAT
           STOP RUN.
