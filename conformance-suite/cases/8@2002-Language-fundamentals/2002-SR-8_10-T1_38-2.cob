      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_38-2
      *> rules: [2002-SR-8.10-T1.38, 2014-SR-8.10-T1.50]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 38 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.10 Table 1 row 38: ONLY is a keyword in the SHARING clause
      *> and a user-defined word elsewhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D38.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F2 ASSIGN TO "sr810t138.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH READ ONLY.
       DATA DIVISION.
       FILE SECTION.
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 ONLY PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           OPEN OUTPUT F2
           MOVE "LINE" TO R2
           WRITE R2
           CLOSE F2
           OPEN INPUT F2
           READ F2
           DISPLAY R2
           DISPLAY ONLY
           CLOSE F2
           STOP RUN.
