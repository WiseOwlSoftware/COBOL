      *>--- conformance-case
      *> id: 2002-GR-9_1_12-p5
      *> rules: [2002-GR-9.1.12-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 p5 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATEND1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "ATEND1F"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-USE PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           MOVE "Y" TO WS-USE.
       END DECLARATIVES.
       MAIN-S SECTION.
       M1.
           OPEN OUTPUT F1
           MOVE "REC1" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EARLY END"
           END-READ
           DISPLAY F1-REC
           READ F1
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END"
           END-READ
           DISPLAY "STATUS " WS-STAT
           DISPLAY "USE " WS-USE
           CLOSE F1
           STOP RUN.
