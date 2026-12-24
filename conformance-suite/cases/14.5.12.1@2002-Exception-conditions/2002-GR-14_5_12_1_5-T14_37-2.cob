      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_37-2
      *> rules: [2002-GR-14.5.12.1.5-T14.37, 2014-GR-14.6.12.1.5-T14.47,
      *>    2014-GR-14.6.12.1.5-T14.53]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 37 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S7 PIC ZZZZZZ9.99 LOCALE IS US SIZE IS 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE.
       H-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 1234.50 TO S7
           DISPLAY "CONTINUED"
           STOP RUN.
