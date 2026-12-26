      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_36
      *> rules: [2002-SR-8.10-T1.36, 2014-SR-8.10-T1.48,
      *>    2002-FMT-14.8.38.1, 2014-FMT-14.9.38.1,
      *>    FMT-14.9.42.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 36 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSWNORM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NORMAL PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY NORMAL
           STOP RUN WITH NORMAL STATUS.
