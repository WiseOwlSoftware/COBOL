      *>--- conformance-case
      *> id: 2002-GR-14_6_8_2-1
      *> rules: [2002-GR-14.6.8.2-1, 2014-FMT-14.9.47.1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-28, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:14.6.8.2 GR1 (RETRY phrase). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETRYT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RETRYF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABC" TO F1-REC
           WRITE F1-REC RETRY N TIMES
           CLOSE F1
           OPEN INPUT F1
           READ F1 RETRY 0.5 TIMES
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F1-REC
           END-READ
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
