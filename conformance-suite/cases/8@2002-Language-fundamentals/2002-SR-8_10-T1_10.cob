      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_10
      *> rules: [2002-SR-8.10-T1.10, 2014-SR-8.10-T1.13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 10 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXWORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CLASSIFICATION PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY CLASSIFICATION.
           STOP RUN.
