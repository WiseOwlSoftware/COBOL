      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_24
      *> rules: [2002-SR-8.10-T1.24, 2014-SR-8.10-T1.33]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 24 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXINT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  INTRINSIC PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY INTRINSIC
           DISPLAY UPPER-CASE("xy")
           STOP RUN.
