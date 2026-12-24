      *>--- conformance-case
      *> id: 2002-GR-9_1_4-p1
      *> rules: [2002-GR-9.1.4-p1, 2014-GR-9.1.4-p1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-18, 2014-A.3-28]
      *> source-format: fixed
      *>---
      *> §2002:9.1.4 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.12
      *> p3: status values beginning with 3 or 4 indicate fatal
      *> exception conditions. The test's every expected line follows a
      *> 41 or 42 status from a second OPEN or CLOSE; what the text
      *> leaves to the implementor, which this test does not show:
      *> 9.1.12 p3: 'the implementor determines what action is taken ...
      *> The implementor may either continue or terminate the execution
      *> of the run unit.' After 41 a compiler may stop, so no DISPLAY
      *> is portable; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FCDATA"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAAAA" TO F1-REC
           WRITE F1-REC
           DISPLAY "OUTPUT " WS-FS
           CLOSE F1
           OPEN EXTEND F1
           MOVE "BBBBB" TO F1-REC
           WRITE F1-REC
           DISPLAY "EXTEND " WS-FS
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF1"
           END-READ
           DISPLAY "READ1 " F1-REC
           READ F1
               AT END DISPLAY "EOF2"
           END-READ
           DISPLAY "READ2 " F1-REC
           READ F1
               AT END DISPLAY "AT END " WS-FS
           END-READ
           CLOSE F1
           DISPLAY "CLOSE " WS-FS
           STOP RUN.
