      *>--- conformance-case
      *> id: 2002-GR-9_1_12_2-1
      *> rules: [2002-GR-9.1.12.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.2 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSTAT0X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "IOST0X"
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
           DISPLAY "OPEN OUTPUT " WS-STAT(1:1)
           MOVE "ABCDEFGHIJ" TO F1-REC
           WRITE F1-REC
           DISPLAY "WRITE " WS-STAT(1:1)
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "UNEXPECTED END"
               NOT AT END DISPLAY "READ " WS-STAT(1:1)
           END-READ
           READ F1
               AT END DISPLAY "READ AT END " WS-STAT
               NOT AT END DISPLAY "UNEXPECTED RECORD"
           END-READ
           CLOSE F1
           STOP RUN.
