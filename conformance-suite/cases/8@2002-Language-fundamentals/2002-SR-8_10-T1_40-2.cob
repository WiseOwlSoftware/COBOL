      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_40-2
      *> rules: [2002-SR-8.10-T1.40, 2014-SR-8.10-T1.53]
      *> accept: [2002, 2014]
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 40 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.10 Table 1 row 40: PREVIOUS is a keyword in the READ
      *> statement and a user-defined word elsewhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D40.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "sr810t140.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 K1 PIC X(2).
          05 V1 PIC X(2).
       WORKING-STORAGE SECTION.
       01 PREVIOUS PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "A1" TO K1
           MOVE "XA" TO V1
           WRITE R1
           MOVE "B2" TO K1
           MOVE "XB" TO V1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           MOVE "B2" TO K1
           START F1 KEY IS EQUAL TO K1
           READ F1 NEXT RECORD
           READ F1 PREVIOUS RECORD
           DISPLAY V1
           DISPLAY PREVIOUS
           CLOSE F1
           STOP RUN.
