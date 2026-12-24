      *>--- conformance-case
      *> id: 2014-SR-8_10-T1_15
      *> rules: [2014-SR-8.10-T1.15]
      *> accept: [2014]
      *> requires: [2014-A.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.10 Table 1 row 15 (Language fundamentals). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r2 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECENC.
       OPTIONS.
           FLOAT-DECIMAL DEFAULT IS DECIMAL-ENCODING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DECIMAL-ENCODING PIC X(4) VALUE "USER".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "CLAUSE READ " DECIMAL-ENCODING
           STOP RUN.
