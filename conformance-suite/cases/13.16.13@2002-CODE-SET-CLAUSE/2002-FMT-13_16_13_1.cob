      *>--- conformance-case
      *> id: 2002-FMT-13_16_13_1
      *> rules: [2002-FMT-13.16.13.1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.13.1 (CODE-SET clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASCII-SET IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "CSETDATA"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE
           CODE-SET IS ASCII-SET.
       01  DATA-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DATA-FILE
           MOVE "HELLO" TO DATA-REC
           WRITE DATA-REC
           CLOSE DATA-FILE
           OPEN INPUT DATA-FILE
           READ DATA-FILE
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY DATA-REC
           CLOSE DATA-FILE
           STOP RUN.
