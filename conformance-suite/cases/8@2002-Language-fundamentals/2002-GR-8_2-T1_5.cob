      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_5
      *> rules: [2002-GR-8.2-T1.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 Table 1 row 5 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Which 2002 feature, if any,
      *> observably uses the LC_NUMERIC category, and what output does
      *> it fix independently of the implementor-defined locale
      *> contents? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM   PIC 9(4)V99 VALUE 1234.50.
       01  WS-ED    PIC 9,999.99.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
