      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-4
      *> rules: [2002-GR-14.8.29.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR4 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RDINTO.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-AREA PIC X(8) VALUE "XXXXXXXX".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1 INTO W-AREA
               AT END DISPLAY "EOF1"
           END-READ
           DISPLAY "[" W-AREA "]"
           DISPLAY "[" F1-REC "]"
           MOVE "ZZZZZZZZ" TO W-AREA
           READ F1 INTO W-AREA
               AT END DISPLAY "EOF2"
           END-READ
           DISPLAY "[" W-AREA "]"
           CLOSE F1
           STOP RUN.
