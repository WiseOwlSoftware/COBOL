      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_45-2
      *> rules: [2002-SR-8.10-T1.45, 2014-SR-8.10-T1.60,
      *>    2002-SR-8.10-T1.33, 2014-SR-8.10-T1.42]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 45 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.10 Table 1 row 45: SECONDS is a keyword in the RETRY phrase
      *> and a user-defined word elsewhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D45.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "sr810t145.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K1
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 K1 PIC X(2).
          05 V1 PIC X(2).
       WORKING-STORAGE SECTION.
       01 SECONDS PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "A1" TO K1
           MOVE "XY" TO V1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           MOVE "A1" TO K1
           READ F1 RETRY FOR 1 SECONDS KEY IS K1
           DISPLAY V1
           DISPLAY SECONDS
           CLOSE F1
           STOP RUN.
