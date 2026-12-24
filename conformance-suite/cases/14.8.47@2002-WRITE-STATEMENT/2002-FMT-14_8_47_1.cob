      *>--- conformance-case
      *> id: 2002-FMT-14_8_47_1
      *> rules: [2002-FMT-14.8.47.1, 2014-FMT-14.9.47.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.1 (WRITE statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "WTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01 W-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           WRITE FILE F1 FROM "ALPHA"
           END-WRITE
           WRITE R1 FROM "BRAVO"
           END-WRITE
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL W-EOF = "Y"
             READ F1
               AT END MOVE "Y" TO W-EOF
               NOT AT END DISPLAY R1
             END-READ
           END-PERFORM
           CLOSE F1
           STOP RUN.
