      *>--- conformance-case
      *> id: 2002-GR-9_1_14-1
      *> rules: [2002-GR-9.1.14-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 GR1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRNO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS WS-ST1.
           SELECT F2 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST1 PIC XX.
       01  WS-ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       D2-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           OPEN OUTPUT F1
           IF WS-ST1(1:1) = "0"
               DISPLAY "OPEN1 OK"
           ELSE
               DISPLAY "OPEN1 FAILED"
           END-IF
           MOVE "ABCDEFGHIJ" TO R1
           WRITE R1
           OPEN INPUT F2
           IF WS-ST2(1:1) = "0"
               DISPLAY "OPEN2 OK"
               CLOSE F2
           ELSE
               DISPLAY "OPEN2 FAILED"
           END-IF
           CLOSE F1
           OPEN INPUT F2
           IF WS-ST2(1:1) = "0"
               DISPLAY "OPEN3 OK"
               CLOSE F2
           ELSE
               DISPLAY "OPEN3 FAILED"
           END-IF
           STOP RUN.
