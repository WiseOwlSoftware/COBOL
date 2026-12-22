      *>--- conformance-case
      *> id: 2002-GR-12_2_7_3-14
      *> rules: [2002-GR-12.2.7.3-14, 2014-FMT-8.4.2.2.1,
      *>    2014-GR-12.3.7.3-14]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.3 GR14 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 S PIC X(3).
       01  N-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE N = MAX (3 7 5)
           MOVE UPPER-CASE ("abc") TO S
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY S
           STOP RUN.
