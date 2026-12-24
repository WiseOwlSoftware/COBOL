      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_31
      *> rules: [2002-SR-8.10-T1.31, 2014-SR-8.10-T1.40]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 31 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 8.10 Table 1 row 31 names the context-sensitive
      *> word LC_TIME (underscore) for the SET statement; the test
      *> writes LC-TIME, a word the 2002 text does not define as a
      *> keyword; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTIME1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LC_TIME  PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_TIME TO USER-DEFAULT
           DISPLAY "LC_TIME SET USER-DEFAULT"
           SET LOCALE LC_TIME TO SYSTEM-DEFAULT
           DISPLAY "LC_TIME SET SYSTEM-DEFAULT"
           DISPLAY LC_TIME
           STOP RUN.
