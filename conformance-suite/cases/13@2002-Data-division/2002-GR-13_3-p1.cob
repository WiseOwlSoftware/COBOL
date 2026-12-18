      *>--- conformance-case
      *> id: 2002-GR-13_3-p1
      *> rules: [2002-GR-13.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3 p1 (Data division). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "FSTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE.
       01  DATA-REC.
           05  REC-NAME     PIC X(5).
           05  REC-NUM      PIC 9(3).
       01  DATA-ALL         PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-EOF           PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DATA-FILE
           MOVE "ALPHA" TO REC-NAME
           MOVE 123 TO REC-NUM
           WRITE DATA-REC
           CLOSE DATA-FILE
           OPEN INPUT DATA-FILE
           READ DATA-FILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           IF WS-EOF = "Y"
               DISPLAY "EOF"
           ELSE
               DISPLAY REC-NAME
               DISPLAY REC-NUM
               DISPLAY DATA-ALL
           END-IF
           CLOSE DATA-FILE
           STOP RUN.
