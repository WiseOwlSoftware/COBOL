      *>--- conformance-case
      *> id: 2002-GR-9_1_12-p1
      *> rules: [2002-GR-9.1.12-p1, 2014-GR-9.1.12.1-1,
      *>    2014-GR-9.1.12-p1, 2002-GR-9.1.12.1-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "IOSTATF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           DISPLAY "OPEN " WS-STAT
           MOVE "ABC" TO F1-REC
           WRITE F1-REC
           DISPLAY "WRITE " WS-STAT
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "AT END " WS-STAT
               NOT AT END DISPLAY "READ " WS-STAT
           END-READ
           READ F1
               AT END DISPLAY "AT END " WS-STAT
               NOT AT END DISPLAY "READ " WS-STAT
           END-READ
           CLOSE F1
           DISPLAY "CLOSE " WS-STAT
           STOP RUN.
