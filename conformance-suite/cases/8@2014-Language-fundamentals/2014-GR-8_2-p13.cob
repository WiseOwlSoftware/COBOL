      *>--- conformance-case
      *> id: 2014-GR-8_2-p13
      *> rules: [2014-GR-8.2-p13]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.2 p13 (Language fundamentals). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> LC_NUMERIC and LC_MESSAGES are not used directly by COBOL:
      *> with both set to a German locale, whose decimal separator is
      *> a comma, editing and NUMVAL keep the period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCNUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4)V99 VALUE 1234.5.
       01 E PIC 9,999.99.
       PROCEDURE DIVISION.
       M-P.
           SET LOCALE LC_NUMERIC TO GER
           SET LOCALE LC_MESSAGES TO GER
           MOVE N TO E
           DISPLAY E
           COMPUTE E = FUNCTION NUMVAL("1234.25")
           DISPLAY E
           STOP RUN.
