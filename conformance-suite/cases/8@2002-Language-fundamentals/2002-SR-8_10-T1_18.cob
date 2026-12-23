      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_18
      *> rules: [2002-SR-8.10-T1.18, 2014-SR-8.10-T1.24]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 18 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXFOREV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FOREVER PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY FOREVER.
           STOP RUN.
