      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_50-2
      *> rules: [2002-SR-8.10-T1.50, 2014-SR-8.10-T1.68]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 50 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D50.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STRONG PIC X(3) VALUE "ABC".
       01 MONEY-T TYPEDEF STRONG.
          05 AMT PIC 9(3).
       01 M1 TYPE MONEY-T.
       PROCEDURE DIVISION.
           MOVE 42 TO AMT OF M1
           DISPLAY STRONG
           DISPLAY AMT OF M1
           STOP RUN.
